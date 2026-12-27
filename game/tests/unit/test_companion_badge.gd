extends GutTest
## companion-badge (specs/ui-shell "Companion badges", "The companion state contract", "What a
## companion needs"): the badges on the HUD of a run with exactly 1 player, offline, fed by a stub
## NPC that travels with the party, since no NPC follows a player yet.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)


# A stand-in for the follower a later change builds: in the group, answering the contract.
class StubCompanion:
	extends Node2D
	var state: Variant = null

	func _ready() -> void:
		add_to_group(CompanionState.GROUP)

	func companion_state() -> Variant:
		return state


var tuning: CompanionBadgeTuning
var session: CoopSession
var hud: RunHud
var npcs: Dictionary[StringName, NpcData] = {}


func before_each() -> void:
	NetManager.start_solo()
	tuning = load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning
	session = SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	hud.companion_badges.set_process(false)
	npcs.clear()
	hud.companion_badges.data_source = func(id: StringName) -> NpcData: return npcs.get(id)


# An NPC that can travel with the party, with an ankle status aloe cures and one that must be carried.
func _npc(id: StringName, shown_name: String) -> NpcData:
	var npc := NpcData.new()
	npc.id = id
	npc.name_es = shown_name
	npc.category = NpcData.Category.COMPANION
	npc.companion = CompanionData.new()
	npc.companion.max_health = 80.0
	var ankle := CompanionStatusData.new()
	ankle.id = &"tobillo"
	ankle.name_es = "Tobillo torcido"
	ankle.cure_item_ids = [&"aloe"]
	var carried := CompanionStatusData.new()
	carried.id = &"no_camina"
	carried.carried_on_crossings = true
	npc.companion.statuses = [ankle, carried]
	npcs[id] = npc
	return npc


func _join(npc: NpcData, into: Node = null) -> StubCompanion:
	var stub := StubCompanion.new()
	stub.state = CompanionState.starting(npc)
	(into if into != null else session.entities).add_child(stub)
	return stub


func _show() -> CompanionBadges:
	hud.refresh()
	hud.companion_badges.refresh()
	return hud.companion_badges


# --- the contract ----------------------------------------------------------------------------------

func test_the_tuning_loads_with_every_word_in_both_languages() -> void:
	assert_eq(tuning.problems(), PackedStringArray())


func test_a_state_starts_from_the_npcs_companion_block_and_round_trips() -> void:
	var npc := _npc(&"dayana", "Dayana")
	npc.companion.initial_status_ids = [&"tobillo"]
	var state := CompanionState.starting(npc)
	assert_eq([state.npc_id, state.health, state.max_health, state.thirst, state.alive], [&"dayana", 80.0, 80.0, 100.0, true])
	assert_eq(state.statuses, [&"tobillo"] as Array[StringName])
	var copy := CompanionState.from_variant(state.to_dict())
	assert_eq(copy.to_dict(), state.to_dict())
	assert_eq(state.to_dict().keys(), CompanionState.KEYS)
	assert_null(CompanionState.starting(NpcData.new()), "an NPC with no companion block cannot travel")


func test_a_bad_answer_is_no_companion() -> void:
	assert_null(CompanionState.from_variant(null))
	assert_null(CompanionState.from_variant("dayana"))
	assert_null(CompanionState.from_variant({}), "no id")
	assert_null(CompanionState.from_variant({"npc_id": &"x", "health": "plenty"}))
	assert_null(CompanionState.from_variant({"npc_id": &"x", "health": NAN}))
	assert_null(CompanionState.from_variant({"npc_id": &"x", "alive": 1}))
	assert_null(CompanionState.from_variant({"npc_id": &"x", "statuses": [3]}))
	var clamped := CompanionState.from_variant({"npc_id": "x", "health": 500.0, "max_health": 80.0, "thirst": -5.0})
	assert_eq([clamped.health, clamped.thirst], [80.0, 0.0], "numbers are kept inside their range")
	assert_null(CompanionState.of_node(Node.new() if false else null), "no node")


func test_ramon_is_a_trader_and_nobody_travels_with_the_party_yet() -> void:
	# What is missing today, pinned so the day it changes this test says so: no NPC of the game is
	# in the companions' group, so a real run shows no badge.
	var ramon := GameState.content.get_entry(&"npcs", &"ramon") as NpcData
	assert_not_null(ramon)
	assert_eq(_show().badge_count(), 0)
	assert_false(hud.companion_badges.visible)
	assert_eq(get_tree().get_nodes_in_group(CompanionState.GROUP).size(), 0)


# --- needs -----------------------------------------------------------------------------------------

func test_the_need_is_the_most_urgent_one() -> void:
	var npc := _npc(&"dayana", "Dayana")
	var state := CompanionState.starting(npc)
	assert_eq(CompanionNeed.of(state, npc.companion, tuning), CompanionNeed.Kind.NONE)
	assert_eq(CompanionNeed.line(state, npc.companion, tuning), "")
	state.health = npc.companion.max_health * tuning.health_need_at / 100.0
	assert_eq(CompanionNeed.of(state, npc.companion, tuning), CompanionNeed.Kind.HURT)
	state.thirst = tuning.thirst_need_at
	assert_eq(CompanionNeed.of(state, npc.companion, tuning), CompanionNeed.Kind.WATER, "thirst before wounds")
	assert_eq(CompanionNeed.line(state, npc.companion, tuning), "Tiene sed")
	state.statuses = [&"tobillo"]
	assert_eq(CompanionNeed.of(state, npc.companion, tuning), CompanionNeed.Kind.CURE)
	assert_eq(CompanionNeed.line(state, npc.companion, tuning), "Pide %s" % HudText.item_name(&"aloe", "es").to_lower())
	assert_eq(CompanionNeed.line(state, npc.companion, tuning, "en"), "Needs %s" % HudText.item_name(&"aloe", "en").to_lower())
	state.statuses = [&"tobillo", &"no_camina"]
	# hasta-en-balsa: what nothing cures comes first; what something cures asks for the cure (Dayana's ankle).
	assert_eq(CompanionNeed.of(state, npc.companion, tuning), CompanionNeed.Kind.CARRY)
	assert_eq(CompanionNeed.line(state, npc.companion, tuning), "No puede nadar")
	assert_eq(CompanionNeed.line(state, npc.companion, tuning, "en"), "Can't swim")
	state.alive = false
	assert_eq(CompanionNeed.of(state, npc.companion, tuning), CompanionNeed.Kind.GONE)
	assert_eq(CompanionNeed.line(state, npc.companion, tuning), "Ya no 'tá")


func test_a_companion_with_no_meters_never_asks_for_water() -> void:
	var npc := _npc(&"vieja", "La vieja")
	npc.companion.has_meters = false
	var state := CompanionState.starting(npc)
	state.thirst = 0.0
	state.health = 0.0
	assert_eq(CompanionNeed.of(state, npc.companion, tuning), CompanionNeed.Kind.NONE)
	assert_eq(CompanionNeed.of(state, null, tuning), CompanionNeed.Kind.NONE, "no block, no statuses")


# --- on the HUD, one player ------------------------------------------------------------------------

func test_a_solo_player_sees_a_badge_for_the_npc_travelling_with_them() -> void:
	assert_eq(session.peer_ids().size(), 1, "one offline player")
	var stub := _join(_npc(&"dayana", "Dayana"))
	var badges := _show()
	assert_true(badges.visible)
	assert_eq(badges.badge_count(), 1)
	assert_eq(badges.badge(0).summary(), "Dayana 100 100")
	assert_eq(badges.badge(0).panel.theme_type_variation, &"HudPanelTight", "a HUD window of the kit")
	(stub.state as CompanionState).thirst = 20.0
	(stub.state as CompanionState).health = 40.0
	badges.refresh()
	assert_eq(badges.badge(0).summary(), "Dayana 50 20 Tiene sed")
	assert_eq(badges.badge(0).need_kind, CompanionNeed.Kind.WATER)
	assert_eq(badges.badge(0).need_label.get_theme_color(&"font_color"), tuning.need_color)
	(stub.state as CompanionState).alive = false
	badges.refresh()
	assert_eq(badges.badge(0).summary(), "Dayana - Ya no 'tá", "no bars for one who is gone")
	assert_eq(badges.badge(0).name_label.get_theme_color(&"font_color"), tuning.gone_color)


func test_the_badge_takes_the_dictionary_form_too() -> void:
	var stub := _join(_npc(&"dayana", "Dayana"))
	stub.state = {"npc_id": &"dayana", "health": 20.0, "max_health": 80.0, "thirst": 90.0}
	assert_eq(_show().badge(0).summary(), "Dayana 25 90 'Tá mal")
	stub.state = {"health": 20.0}
	hud.companion_badges.refresh()
	assert_eq(hud.companion_badges.badge_count(), 0, "a bad answer shows nothing")


func test_badges_stack_under_the_raft_chip_in_the_left_column_clear_of_everything() -> void:
	for id: StringName in [&"dayana", &"tomas", &"marisol", &"yunior"]:
		_join(_npc(id, String(id).capitalize()))
	var badges := _show()
	assert_eq(badges.badge_count(), tuning.max_badges, "never more than the budget")
	var meters_rect: Rect2 = hud.meters.panel_rect()
	var rect: Rect2 = badges.badges_rect()
	assert_true(VIEW.encloses(rect), "inside 640x360")
	assert_eq(rect.position.x, meters_rect.position.x, "the meters window's column")
	assert_eq(rect.size.x, meters_rect.size.x)
	assert_true(rect.position.y >= meters_rect.end.y, "under the meters, never over them")
	assert_false(rect.intersects(meters_rect))
	if hud.raft_chip.visible:
		assert_false(rect.intersects(hud.raft_chip.get_global_rect()))
	assert_false(rect.intersects(hud.strip.strip_rect()))
	assert_false(rect.intersects(hud.get_node(^"PhasePanel").get_global_rect()))
	assert_false(rect.intersects(hud.strip.notice.panel.get_global_rect()))
	assert_gt(badges.badge(1).get_global_rect().position.y, badges.badge(0).get_global_rect().end.y, "one under the other")
	assert_true(hud.panel_rects().has(badges.badge(0).panel.get_global_rect()), "the prompt keeps clear of a badge like any HUD window")
	for i: int in badges.badge_count():
		var badge: CompanionBadge = badges.badge(i)
		for bar: Rect2 in badge.bar_rects():
			assert_true(Rect2(Vector2.ZERO, badge.size).encloses(bar), "the bars are inside the badge")


func test_the_badges_follow_the_raft_chip_when_it_shows() -> void:
	_join(_npc(&"dayana", "Dayana"))
	var badges := _show()
	var meters_rect: Rect2 = hud.meters.panel_rect()
	hud.raft_chip.visible = false
	hud.companion_badges.place(Vector2(meters_rect.position.x, meters_rect.end.y + RunHud.RAFT_CHIP_GAP_PX), meters_rect.size.x)
	assert_eq(badges.badges_rect().position.y, meters_rect.end.y + RunHud.RAFT_CHIP_GAP_PX)


func test_only_this_runs_companions_count_and_a_freed_one_goes() -> void:
	var npc := _npc(&"dayana", "Dayana")
	var outsider := _join(npc, self)
	assert_eq(_show().badge_count(), 0, "a node outside the session is somebody else's")
	outsider.free()
	var stub := _join(npc)
	assert_eq(_show().badge_count(), 1)
	stub.free()
	hud.companion_badges.refresh()
	assert_eq(hud.companion_badges.badge_count(), 0)
	assert_false(hud.companion_badges.visible)
	# The session itself goes (the run ends) while the HUD still stands.
	_join(npc)
	hud.companion_badges.refresh()
	session.free()
	hud.companion_badges.refresh()
	assert_eq(hud.companion_badges.badge_count(), 0, "no session, no badge, no error")


func test_badges_hide_under_a_screen_and_read_nothing_into_the_run() -> void:
	var stub := _join(_npc(&"dayana", "Dayana"))
	var before: Dictionary = (stub.state as CompanionState).to_dict()
	var badges := _show()
	hud.set_screen_shown(true)
	assert_false(badges.visible)
	assert_eq(badges.badges_rect(), Rect2())
	hud.set_screen_shown(false)
	assert_true(badges.visible)
	for i: int in 20:
		badges._process(tuning.refresh_s)
	assert_eq((stub.state as CompanionState).to_dict(), before, "the badge only reads")


func test_an_unknown_npc_still_gets_a_name() -> void:
	var stub := _join(_npc(&"dayana", "Dayana"))
	stub.state = {"npc_id": &"el_primo"}
	assert_eq(_show().badge(0).shown_name, "El Primo")


# --- lo-chiquito ------------------------------------------------------------------------------------

func test_the_bars_and_the_head_are_drawn_over_the_window() -> void:
	_join(_npc(&"dayana", "Dayana"))
	var badge: CompanionBadge = _show().badge(0)
	assert_gt(badge.art.get_index(), badge.panel.get_index(), "a parent's own drawing lies under its window")
	assert_true(badge.art.is_visible_in_tree())
	assert_eq(badge.art.size, badge.size)
	assert_false(badge.art.draw.get_connections().is_empty())


func test_every_companion_of_the_game_shows_their_own_head_and_whole_words() -> void:
	var badges := CompanionBadges.new()
	badges.tuning = tuning
	add_child_autofree(badges)
	var met: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc == null or npc.companion == null:
			continue
		met += 1
		for locale_at: int in 2:
			var badge := CompanionBadge.new()
			badge.tuning = tuning
			add_child_autofree(badge)
			badge.figure = NpcBody.portrait_of(npc)
			assert_not_null(badge.figure, "%s has a figure" % npc.id)
			for key: StringName in tuning.words:
				var need: String = tuning.words[key][locale_at]
				if need.contains("%s"):
					need = need % "0:59"
				badge.show_state(CompanionState.starting(npc), npc.get_display_name("en" if locale_at == 1 else "es"), CompanionNeed.Kind.WATER, need)
				assert_lte(badge.wanted_width(), CompanionBadges.MAX_WIDTH_PX, "%s: %s" % [npc.id, need])
			badge.size = Vector2(badge.wanted_width(), tuning.badge_height_px)
			badge.place()
			var head: Rect2 = badge.head_rect()
			assert_true(Rect2(Vector2.ZERO, badge.size).encloses(head), "%s: the head is inside" % npc.id)
			assert_lte(head.end.x, badge.name_label.position.x, "beside the name")
			for bar: Rect2 in badge.bar_rects():
				assert_lte(head.end.x, bar.position.x, "and beside the bars")
				assert_true(Rect2(Vector2.ZERO, badge.size).encloses(bar))
			var frame: Image = badge.figure.get_image()
			var cut := Rect2i(Vector2i(CompanionBadge.head_of(badge.figure)), Vector2i(CompanionBadge.HEAD_PX))
			assert_true(Rect2i(Vector2i.ZERO, frame.get_size()).encloses(cut), "%s: cut from inside the figure's frame" % npc.id)
			assert_gt(frame.get_region(cut).get_used_rect().get_area(), 100, "%s: with a head in it" % npc.id)
	assert_gt(met, 3)


func test_with_no_figure_the_words_take_the_heads_room() -> void:
	var stub := _join(_npc(&"dayana", "Dayana"))
	stub.state = {"npc_id": &"el_primo"}
	var badge: CompanionBadge = _show().badge(0)
	assert_null(badge.figure)
	assert_eq(badge.head_rect(), Rect2())
	assert_eq(badge.name_label.position.x, CompanionBadge.PAD.x)

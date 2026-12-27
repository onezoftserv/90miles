extends GutTest
## anima (coop-networking "Ánima"; ui-shell "Ánima marks", "Ánima keys"): a dead co-op player may
## still point, warn of a real threat and nudge a small loose item, each on a cooldown, each
## decided by the host. Nothing they do harms, blocks or takes. The host's rules in one session
## with no network; the two-peer case is in test_anima_net.gd. Solo: a dead solo player's run is
## over, so every ask is refused and nothing changes.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const A := Anima.Act
const TITA: int = 9
const HOST: int = CoopSession.HOST_ID
const HOME: Vector2 = Vector2(200.0, 200.0)

var tuning: AnimaTuning
var session: CoopSession
var now_s: float = 100.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = AnimaTuning.standard()
	now_s = 100.0


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A session with `others` more players, every body still; the session's clock is `now_s`.
func _party(others: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.clock = func() -> float: return now_s
	session.start()
	for peer_id: int in others:
		session._add_player(peer_id)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.player_input.enabled = false
		body.auto_advance = false
		body.position = HOME


# Tita is dead; the host's player lives at HOME.
func _tita_dead() -> void:
	_party([TITA])
	session.body(TITA).meters._die(DeathCause.OTHER)


func _ask(act: int, at: Vector2) -> Dictionary:
	return session.anima.answer(session, TITA, act, at, now_s)


func _creature(id: StringName, at: Vector2) -> Creature:
	return session.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, at)


# --- the data -------------------------------------------------------------------------------------

func test_the_limits_are_data() -> void:
	assert_eq(tuning.cooldown_s.size(), A.size(), "a cooldown for each thing an ánima does")
	for act: int in A.size():
		assert_gt(tuning.cooldown_for(act), 0.0)
	assert_gt(tuning.min_gap_s, 0.0)
	assert_gt(tuning.reach_tiles, 0.0)
	assert_gt(tuning.warn_radius_tiles, 0.0)
	assert_gt(tuning.nudge_px, 0.0)
	assert_lt(tuning.nudge_px, Anima.TILE_PX, "a short way: under a tile")
	assert_gt(tuning.mark_s, 0.0)
	assert_lt(tuning.mark_alpha, 1.0, "a faint mark")
	assert_eq(tuning.hint("es").count("%s"), 3)
	assert_eq(tuning.hint("en").count("%s"), 3)


# --- who may ask ----------------------------------------------------------------------------------

func test_a_dead_solo_player_can_do_nothing() -> void:
	# Exactly 1 player, offline: the run is over with them; there is nobody to help.
	_party([])
	session.body(HOST).meters._die(DeathCause.OTHER)
	watch_signals(session)
	for act: int in A.size():
		assert_true(session.anima.answer(session, HOST, act, HOME, now_s).is_empty())
		session.ask_anima(act, HOME)
	assert_signal_not_emitted(session, "anima_shown")


func test_the_living_and_the_absent_are_refused() -> void:
	_party([TITA])
	assert_true(_ask(A.POINT, HOME).is_empty(), "Tita is alive")
	assert_true(session.anima.answer(session, 77, A.POINT, HOME, now_s).is_empty(), "nobody's peer")
	session.body(TITA).meters._die(DeathCause.OTHER)
	assert_true(_ask(7, HOME).is_empty(), "not a thing an ánima does")
	assert_true(_ask(A.POINT, Vector2(INF, 0.0)).is_empty())
	assert_false(_ask(A.POINT, HOME).is_empty())


func test_the_spot_must_be_near_a_living_teammate() -> void:
	_tita_dead()
	var reach_px: float = tuning.reach_tiles * Anima.TILE_PX
	assert_true(_ask(A.POINT, HOME + Vector2(reach_px + 8.0, 0.0)).is_empty(), "too far from anyone alive")
	assert_false(_ask(A.POINT, HOME + Vector2(reach_px - 8.0, 0.0)).is_empty())
	# A teammate waiting on the shore is not in play.
	now_s += 100.0
	session.body(HOST).left_island = true
	assert_true(_ask(A.POINT, HOME).is_empty())


# --- point ----------------------------------------------------------------------------------------

func test_a_point_is_a_mark_on_a_cooldown() -> void:
	_tita_dead()
	var at := HOME + Vector2(20.0, -10.0)
	var shown: Dictionary = _ask(A.POINT, at)
	assert_eq(shown.get("at"), at)
	assert_eq(shown.get("to"), at)
	assert_true(_ask(A.POINT, at).is_empty(), "again at once: refused")
	assert_almost_eq(session.anima.ready_in(TITA, A.POINT, now_s), tuning.cooldown_for(A.POINT), 0.001)
	now_s += tuning.cooldown_for(A.POINT) - 0.5
	assert_true(_ask(A.POINT, at).is_empty())
	now_s += 1.0
	assert_false(_ask(A.POINT, at).is_empty(), "after the cooldown")


func test_two_different_things_keep_a_gap() -> void:
	_tita_dead()
	_creature(&"raid_crab", HOME + Vector2(30.0, 0.0))
	assert_false(_ask(A.POINT, HOME).is_empty())
	now_s += tuning.min_gap_s * 0.5
	assert_true(_ask(A.WARN, HOME).is_empty(), "too soon after the point")
	now_s += tuning.min_gap_s
	assert_false(_ask(A.WARN, HOME).is_empty())


# --- warn -----------------------------------------------------------------------------------------

func test_a_warning_only_comes_when_a_threat_is_really_near() -> void:
	_tita_dead()
	assert_true(_ask(A.WARN, HOME).is_empty(), "no threat: no cue")
	assert_eq(session.anima.ready_in(TITA, A.WARN, now_s), 0.0, "and it cost nothing")
	var radius_px: float = tuning.warn_radius_tiles * Anima.TILE_PX
	var gull := _creature(&"seagull", HOME + Vector2(16.0, 0.0))
	assert_true(_ask(A.WARN, HOME).is_empty(), "a gull is no threat")
	var crab := _creature(&"raid_crab", HOME + Vector2(radius_px + 16.0, 0.0))
	assert_true(_ask(A.WARN, HOME).is_empty(), "a threat too far from the spot")
	crab.position = HOME + Vector2(radius_px - 16.0, 0.0)
	var shown: Dictionary = _ask(A.WARN, HOME)
	assert_eq(shown.get("to"), crab.position, "the gust blows from where the threat is")
	assert_gt(session.anima.ready_in(TITA, A.WARN, now_s), 0.0)
	assert_not_null(gull)


# --- nudge ----------------------------------------------------------------------------------------

func test_a_nudge_moves_a_small_loose_item_a_short_way_toward_the_living() -> void:
	_tita_dead()
	var at := HOME + Vector2(48.0, 0.0)
	var item := session.spawn_pickup(&"coco", 1, at)
	var before: int = session.pickups.get_child_count()
	var shown: Dictionary = _ask(A.NUDGE, at + Vector2(4.0, 2.0))
	assert_false(shown.is_empty())
	var to: Vector2 = shown["to"]
	assert_almost_eq(to.distance_to(at), tuning.nudge_px, 0.01, "a short way")
	assert_lt(to.distance_to(HOME), at.distance_to(HOME), "toward the living teammate")
	assert_true(item.is_queued_for_deletion(), "the pick-up was laid again at its new spot")
	await wait_process_frames(2)
	assert_eq(session.pickups.get_child_count(), before, "one item, never two")
	var moved := session.pickups.get_child(session.pickups.get_child_count() - 1) as WorldItem
	assert_eq(moved.item_id, &"coco")
	assert_eq(moved.count, 1)
	assert_eq(moved.position, to)
	# The teammate's inventory, Salud and place are untouched.
	assert_eq(session.body(HOST).position, HOME)
	assert_eq(session.body(HOST).meters.health, 100.0)


func test_a_nudge_leaves_what_is_heavy_stacked_held_or_already_at_hand() -> void:
	_tita_dead()
	var at := HOME + Vector2(48.0, 0.0)
	var heavy := session.spawn_pickup(&"driftwood", 1, at)
	assert_true(_ask(A.NUDGE, at).is_empty(), "too heavy")
	heavy.free()
	var pile := session.spawn_pickup(&"coco", tuning.nudge_max_count + 1, at)
	assert_true(_ask(A.NUDGE, at).is_empty(), "too many")
	pile.free()
	var held := session.spawn_pickup(&"coco", 1, at, 2.0)
	assert_true(_ask(A.NUDGE, at).is_empty(), "something that takes a hold is not loose")
	held.free()
	var near := session.spawn_pickup(&"coco", 1, HOME + Vector2(4.0, 0.0))
	assert_true(_ask(A.NUDGE, near.position).is_empty(), "already at the teammate's feet")
	assert_true(_ask(A.NUDGE, HOME + Vector2(100.0, 0.0)).is_empty(), "nothing there")
	assert_eq(session.anima.ready_in(TITA, A.NUDGE, now_s), 0.0, "a nudge that moved nothing cost nothing")


func test_a_nudge_never_puts_an_item_in_the_water() -> void:
	_tita_dead()
	var at := HOME + Vector2(48.0, 0.0)
	session.spawn_pickup(&"coco", 1, at)
	var sea := GridTerrain.new()
	sea.default_terrain = DataEnums.Terrain.DEEP
	session.body(HOST).terrain = sea
	assert_true(_ask(A.NUDGE, at).is_empty())


# --- the wire and the view ------------------------------------------------------------------------

func test_the_host_answers_an_ask_and_every_peer_draws_it() -> void:
	_tita_dead()
	watch_signals(session)
	var view := AnimaView.of(session)
	assert_eq(AnimaView.of(session), view, "one view a session")
	# The host's own player is alive: its ask is refused.
	session.ask_anima(A.POINT, HOME)
	assert_signal_not_emitted(session, "anima_shown")
	var shown: Dictionary = _ask(A.POINT, HOME)
	session.show_anima(TITA, A.POINT, shown["at"], shown["to"])
	assert_signal_emitted_with_parameters(session, "anima_shown", [TITA, A.POINT, HOME, HOME])
	assert_eq(view.marks.size(), 1)
	assert_almost_eq(view.alpha_at(0.0), tuning.mark_alpha, 0.001)
	view.step(tuning.mark_s * 0.5)
	assert_eq(view.marks.size(), 1)
	assert_lt(view.alpha_at(view.marks[0]["age_s"]), tuning.mark_alpha, "it fades")
	view.step(tuning.mark_s)
	assert_eq(view.marks.size(), 0, "and goes")
	session.show_anima(TITA, 9, HOME, HOME)
	assert_eq(view.marks.size(), 0, "a made-up act draws nothing")


func test_the_keys_are_only_for_a_dead_coop_player_who_watches() -> void:
	_party([TITA])
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, false)
	hud.refresh()
	var keys := hud.get_node_or_null(NodePath(AnimaControl.NODE_NAME)) as AnimaControl
	assert_not_null(keys, "a co-op HUD has the ánima's keys")
	if keys == null:
		return
	assert_false(keys.active(), "alive: no ánima")
	assert_false(keys.ask(A.POINT))
	session.body(HOST).meters._die(DeathCause.OTHER)
	# The HUD rests on the fallen body for a beat (body-tells) before it watches; the view itself is asked here.
	hud.spectate.update()
	assert_true(keys.active(), "dead and watching Tita")
	assert_true(keys.ask(A.POINT))
	assert_eq(keys.asked.size(), 1)
	var at: Vector2 = keys.asked[0][1]
	assert_lte(at.distance_to(session.body(TITA).position), (tuning.reach_tiles - 0.4) * Anima.TILE_PX, "the spot keeps well within reach of the watched")
	var line: String = keys.hint_text(InputLabels.Device.KEYBOARD, HudText.load_default(), "es")
	assert_true(line.begins_with("Ánima:"))
	assert_false(line.contains("%s"))
	var press := InputEventAction.new()
	press.action = &"use_item"
	press.pressed = true
	assert_eq(AnimaControl.act_of(press), A.WARN)


# con-nombre-y-apellido: the two lines hung over the sea as bare words, the keys among them as letters.
func test_what_a_dead_player_reads_stands_in_a_window() -> void:
	_party([TITA])
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, false)
	hud.refresh()
	var keys := hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl
	session.body(HOST).meters._die(DeathCause.OTHER)
	hud.spectate.update()
	keys._process(0.0)
	assert_true(keys.hint_shown())
	assert_eq(keys.panel.theme_type_variation, &"HudPanelThin")
	assert_string_contains(keys.hint_text(InputLabels.Device.KEYBOARD, HudText.load_default(), "es"), "[E] Señalar  [F] Avisar  [G] Arrimar")
	var window: Rect2 = keys.panel.get_rect()
	assert_lte(window.end.y, hud.watching_panel.position.y - 1.0, "over the watching line")
	assert_almost_eq(window.get_center().x, hud.watching_panel.get_rect().get_center().x, 1.0)
	# las-teclas-del-anima: in both languages inside the screen, and marks of the world keep off it.
	for locale: String in ["es", "en"]:
		session.locale = locale
		keys._process(0.0)
		window = keys.panel.get_global_rect()
		assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(window), "%s: %s" % [locale, window])
		assert_true(hud.panel_rects().any(func(rect: Rect2) -> bool: return rect.encloses(window)), locale)
	session.locale = "es"
	hud.notice.show_line("Se acabó el agua.", 5.0, HudNotice.Priority.ALERT)
	hud.body_tells.watch()
	hud.body_tells.step(60.0)
	hud.refresh_watching()
	hud.strip.refresh()
	keys._process(0.0)
	hud.notice._process(0.2)
	assert_false(hud.strip.is_visible_in_tree(), "their own bag is away")
	assert_true(hud.notice.panel.is_visible_in_tree(), "what everybody is told, they are told too")
	assert_eq(hud.notice.shown_text(), "Se acabó el agua.")
	assert_eq(hud.notice.panel.get_rect().end.y, keys.panel.position.y - AnimaControl.NOTICE_GAP_PX, "over the window, not on it")
	hud.set_screen_shown(true)
	assert_false(hud.notice.is_visible_in_tree(), "but not over a page")
	hud.set_screen_shown(false)
	session.body(HOST).meters.dead = false
	hud.spectate.update()
	keys._process(0.0)
	assert_false(keys.hint_shown())
	assert_eq(hud.notice.top_y(), HudNotice.ROW_Y)


# quien-mira-se-entera: what their last drink would have done is no news to a dead player.
func test_a_dead_player_reads_no_line_about_their_own_bag() -> void:
	_party([TITA])
	var own: PlayerBody = session.body(HOST)
	own.inventory.add(&"coco", 1)
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, false)
	hud.refresh()
	hud.strip.refresh()
	assert_ne(hud.notice.rest_text(), "", "what the coconut in hand does")
	own.meters._die(DeathCause.OTHER)
	hud.body_tells.watch()
	hud.body_tells.step(60.0)
	hud.refresh_watching()
	hud.strip._process(0.0)
	assert_eq(hud.notice.rest_text(), "")
	assert_true(hud.notice.visible)


# quien-mira-se-entera: "off with the hat or the wind has it" to somebody with no hands. One who is down still hears it.
func test_a_dead_player_reads_nothing_of_the_hat_they_wore() -> void:
	_party([TITA])
	var own: PlayerBody = session.body(HOST)
	own.inventory.add(&"straw_hat", 1)
	var slot: InventorySlot = own.inventory.slots.filter(func(s: InventorySlot) -> bool: return s.item_id == &"straw_hat")[0]
	slot.worn = true
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, false)
	hud.refresh()
	var watch: WornWatch = hud.worn_watch
	assert_false(ConditionCheck.can_speak(own) and own.meters.dead)
	own.meters.dead = true
	watch._say(own, "Viene la turbonada.")
	assert_eq(watch.last_line, "")
	assert_eq(hud.notice.shown_text(), "")
	own.meters.dead = false
	own.meters.downed = true
	watch._say(own, "Viene la turbonada.")
	assert_eq(watch.last_line, "Viene la turbonada.")


# Exactly 1 player, offline: the row goes with the bag, as it always did.
func test_a_solo_player_who_left_the_island_reads_no_notice() -> void:
	_party([])
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, true)
	hud.refresh()
	hud.notice.show_line("Se acabó el agua.", 5.0, HudNotice.Priority.ALERT)
	hud.strip.refresh()
	assert_true(hud.notice.panel.is_visible_in_tree())
	session.body(HOST).left_island = true
	hud.strip.refresh()
	assert_false(hud.notice.panel.is_visible_in_tree())


func test_a_solo_hud_has_no_anima_keys() -> void:
	# Exactly 1 player, offline: nothing changes for them.
	_party([])
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, true)
	assert_null(hud.get_node_or_null(NodePath(AnimaControl.NODE_NAME)))
	assert_null(session.get_node_or_null(NodePath(AnimaView.NODE_NAME)))


# --- desde-la-otra-orilla -------------------------------------------------------------------------

func test_whoever_waits_alive_on_the_next_shore_has_the_same_three() -> void:
	_party([TITA])
	var tita := session.body(TITA)
	assert_true(_ask(A.POINT, HOME).is_empty(), "ashore with the rest: her own hands do")
	IslandArrival.hold(tita)
	assert_false(_ask(A.POINT, HOME).is_empty())
	assert_true(_ask(A.POINT, HOME).is_empty(), "the same cooldowns")
	now_s += 100.0
	assert_true(_ask(A.WARN, HOME).is_empty(), "and no false warning")
	var at := HOME + Vector2(48.0, 0.0)
	session.spawn_pickup(&"coco", 1, at)
	assert_almost_eq((_ask(A.NUDGE, at)["to"] as Vector2).distance_to(at), tuning.nudge_px, 0.01, "no more than an ánima's")


func test_whoever_the_guard_rowed_away_has_no_hands_free() -> void:
	_party([TITA])
	IslandArrival.hold(session.body(TITA))
	session.body(TITA).taken = true
	assert_true(_ask(A.POINT, HOME).is_empty())


func test_the_keys_from_the_next_shore() -> void:
	_party([TITA])
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, false)
	hud.refresh()
	var keys := hud.get_node(NodePath(AnimaControl.NODE_NAME)) as AnimaControl
	IslandArrival.hold(session.body(HOST))
	hud.spectate.update()
	assert_true(keys.active())
	assert_true(keys.from_afar())
	assert_true(keys.ask(A.POINT))
	keys._process(0.0)
	assert_true(keys.hint_shown())
	assert_false(keys._returns.visible, "nobody died: nothing about coming back")
	assert_false(keys._hint.text.contains("Ánima"), "alive: no ghost")
	assert_false(Cangrejos.of(session).may_come(HOST), "and no crab")
	assert_eq(tuning.hint("es", true).count("%s"), 3)
	assert_eq(tuning.hint("en", true).count("%s"), 3)


func test_a_solo_player_on_the_next_shore_has_nobody_to_help() -> void:
	# Exactly 1 player, offline: the island goes as they leave it, and every ask is refused.
	_party([])
	IslandArrival.hold(session.body(HOST))
	for act: int in A.size():
		assert_true(session.anima.answer(session, HOST, act, HOME, now_s).is_empty())


func test_the_goal_across_says_who_is_still_on_the_way() -> void:
	_party([TITA])
	var text: HudText = HudText.load_default()
	IslandArrival.hold(session.body(HOST))
	var goal: Objective.Goal = Objective.from(session, HOST, null, text, "es")
	assert_eq(goal.step, Objective.Step.AHEAD)
	assert_eq(goal.line, "En la orilla. Esperando a: %s" % session.player_name(TITA))
	IslandArrival.hold(session.body(TITA))
	assert_eq(Objective.from(session, HOST, null, text, "es").step, Objective.Step.NONE, "all across: nobody to name")

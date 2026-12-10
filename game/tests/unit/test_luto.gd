extends GutTest
## luto (survival-meters "Luto", "The rite"): a teammate's death lowers the survivors' Ánimo
## ceiling until a rite on a later island; the rite is a driftwood cross or a flower cast to the
## sea, lifts the weight of everyone standing in it, and writes a line in la libreta. The host's
## side of each rule in one session with no network; the two-peer cases are in test_duelo_net.gd.
## With exactly 1 player there is no luto: the rite beside a memorial is an optional comfort.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const COAST: StringName = &"coast_cay"
const M := DataEnums.Meter
const FRAME_S: float = 1.0 / 60.0
const PAPO: int = 7
const TITA: int = 9

var settings_path: String = UserTmp.path("test_luto_settings.cfg")
var tuning: DueloTuning
var session: CoopSession
var keeper: AnimoPlaces


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = DueloTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A session with `others` more players, every body still, and the keeper of island `index`.
func _party(others: Array[int], index: int) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer_id: int in others:
		session._add_player(peer_id)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.player_input.enabled = false
		body.auto_advance = false
		for slot: InventorySlot in body.inventory.slots:
			slot.clear()
	_island(index)


# The party is on island `index` of the coast cay's layout: the old keeper goes, as on a travel.
func _island(index: int) -> void:
	if keeper != null and is_instance_valid(keeper):
		session.remove_child(keeper)
		keeper.free()
	keeper = AnimoPlaces.furnish(session, IslandLayout.build(COAST_CAY), COAST_CAY, index)


func _body(peer_id: int) -> PlayerBody:
	return session.body(peer_id)


func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


func _wreck() -> SetPieceData:
	return GameState.content.get_entry(&"set_pieces", &"balsa_rota") as SetPieceData


# --- the rules ------------------------------------------------------------------------------------

func test_the_ceiling_drops_per_death_carried_and_never_past_the_most() -> void:
	assert_eq(Luto.ceiling(0, tuning), SurvivalMeters.MAX_VALUE)
	assert_eq(Luto.ceiling(1, tuning), SurvivalMeters.MAX_VALUE - tuning.ceiling_drop)
	assert_eq(Luto.ceiling(2, tuning), SurvivalMeters.MAX_VALUE - 2.0 * tuning.ceiling_drop)
	assert_eq(Luto.ceiling(99, tuning), SurvivalMeters.MAX_VALUE - tuning.max_drop)
	assert_gt(tuning.ceiling_drop, 0.0)
	assert_gte(tuning.max_drop, tuning.ceiling_drop)
	assert_false(tuning.luto_es.is_empty())
	assert_false(tuning.luto_en.is_empty())


func test_the_ceiling_holds_animo_down_and_lets_it_back() -> void:
	var meters := SurvivalMeters.new()
	autofree(meters)
	assert_false(Luto.carries(meters))
	Luto.weigh(meters, 2, tuning)
	assert_true(Luto.carries(meters))
	assert_eq(meters.morale, 85.0, "Ánimo comes down to the ceiling at once")
	meters.add(M.MORALE, 50.0)
	assert_eq(meters.morale, 85.0, "and nothing takes it past")
	meters.add(M.MORALE, -40.0)
	assert_eq(meters.morale, 45.0, "it still falls as before")
	assert_false(Luto.can_lift(meters, 2), "the island of the death is too soon")
	assert_false(Luto.lift(meters, 2, tuning))
	assert_true(Luto.can_lift(meters, 3))
	Luto.weigh(meters, 3, tuning)
	assert_eq(meters.morale_ceiling, 70.0)
	assert_true(Luto.lift(meters, 3, tuning), "the rite on island 3 lifts island 2's")
	assert_eq(meters.morale_ceiling, 85.0, "island 3's own stays for the next island")
	assert_true(Luto.lift(meters, 4, tuning))
	assert_eq(meters.morale_ceiling, SurvivalMeters.MAX_VALUE)
	meters.add(M.MORALE, 100.0)
	assert_eq(meters.morale, 100.0)


# --- a death in the party -------------------------------------------------------------------------

func test_a_teammates_death_weighs_on_everyone_still_alive() -> void:
	_party([PAPO, TITA], 2)
	var blow: float = _body(1).meters.tuning.morale_ally_died
	_body(TITA).meters.morale = 60.0
	_body(PAPO).meters._die(DeathCause.THIRST)
	assert_eq(_body(1).meters.morale_ceiling, 85.0)
	assert_eq(_body(1).meters.morale, 100.0 + blow, "the survival tuning's blow for an ally's death")
	assert_eq(_body(TITA).meters.morale, 60.0 + blow)
	assert_eq(_body(TITA).meters.luto_marks, PackedInt32Array([2]))
	assert_eq(_body(PAPO).meters.morale_ceiling, SurvivalMeters.MAX_VALUE, "the dead carry nothing")
	_body(TITA).meters._die(DeathCause.THIRST)
	assert_eq(_body(1).meters.morale_ceiling, 70.0, "a second death weighs more")


func test_the_rite_waits_for_the_next_island_and_for_someone_who_carries() -> void:
	_party([PAPO], 2)
	var shore: RitePoint = keeper.points[0]
	assert_null(shore.memorial, "the shore's point")
	assert_false(keeper.can_hold_rite(_body(1), shore), "nobody carries anything")
	_body(PAPO).meters._die(DeathCause.THIRST)
	assert_false(keeper.can_hold_rite(_body(1), shore), "not on the island of the death")
	assert_false(keeper.can_hold_rite(_body(PAPO), shore), "and never the dead")
	_island(3)
	assert_true(keeper.can_hold_rite(_body(1), keeper.points[0]), "on the next island, yes")


func test_two_driftwood_plant_a_cross_and_lift_the_weight() -> void:
	_party([PAPO], 2)
	_body(PAPO).meters._die(DeathCause.THIRST)
	_island(3)
	var me := _body(1)
	var shore: RitePoint = keeper.points[0]
	me.inventory.add(tuning.cross_item_id, tuning.cross_item_count + 1)
	me.global_position = shore.global_position + Vector2(4.0, 0.0)
	me.meters.morale = 50.0
	assert_eq(shore.prompt_id_for(me), RitePoint.PROMPT_CROSS)
	assert_eq(shore.hold_time_for(me), tuning.rite_hold_s)
	watch_signals(keeper)
	_hold(me, tuning.rite_hold_s - 0.5)
	assert_true(Luto.carries(me.meters), "a short hold changes nothing")
	_hold(me, tuning.rite_hold_s + 0.2)
	assert_false(Luto.carries(me.meters), "the weight is lifted")
	assert_eq(me.meters.morale_ceiling, SurvivalMeters.MAX_VALUE)
	assert_eq(me.meters.morale, 50.0 + tuning.rite_morale)
	assert_eq(me.inventory.count_id(tuning.cross_item_id), 1, "the cross took its two")
	assert_signal_emitted_with_parameters(keeper, "rite_held", [0, AnimoPlaces.Form.CROSS])
	assert_eq(keeper.crosses.size(), 1, "and it stands by the water")
	var cross: AnimoPlace = keeper.crosses[0]
	assert_eq(cross.animo_aura_id, tuning.rite_aura_id)
	assert_eq(cross.look, tuning.cruz_look)
	assert_false(cross.line().is_empty())
	assert_true(cross.visit_pool.is_empty(), "it is nobody's grave: reading it writes nothing")
	assert_true(AnimoAuras.around(me).has(tuning.rite_aura_id), "it is a place now")
	assert_false(keeper.can_hold_rite(me, shore), "nothing left to lift")
	assert_eq(keeper.sent_count, 0, "one peer: nothing is sent")


func test_with_no_wood_a_flower_goes_to_the_sea() -> void:
	_party([PAPO], 2)
	_body(PAPO).meters._die(DeathCause.THIRST)
	_island(3)
	var me := _body(1)
	var shore: RitePoint = keeper.points[0]
	me.inventory.add(tuning.cross_item_id, tuning.cross_item_count - 1)
	me.global_position = shore.global_position + Vector2(4.0, 0.0)
	assert_eq(shore.prompt_id_for(me), RitePoint.PROMPT_FLOWER)
	_hold(me, tuning.rite_hold_s + 0.2)
	assert_false(Luto.carries(me.meters))
	assert_eq(me.inventory.count_id(tuning.cross_item_id), tuning.cross_item_count - 1, "it costs nothing")
	assert_eq(shore.flowers, 1)
	assert_true(keeper.crosses.is_empty())


func test_whoever_stands_in_the_rite_is_part_of_it() -> void:
	_party([PAPO, TITA, 11], 2)
	_body(PAPO).meters._die(DeathCause.THIRST)
	_island(3)
	var shore: RitePoint = keeper.points[0]
	var reach: float = tuning.attend_radius_tiles * 16.0
	_body(1).global_position = shore.global_position + Vector2(4.0, 0.0)
	_body(TITA).global_position = shore.global_position + Vector2(reach - 8.0, 0.0)
	_body(11).global_position = shore.global_position + Vector2(reach + 32.0, 0.0)
	_hold(_body(1), tuning.rite_hold_s + 0.2)
	assert_false(Luto.carries(_body(1).meters))
	assert_false(Luto.carries(_body(TITA).meters), "close enough to be in it")
	assert_true(Luto.carries(_body(11).meters), "too far: theirs is still to hold")
	assert_true(keeper.can_hold_rite(_body(11), shore), "and the shore still takes it")


func test_a_memorial_is_tended_once_and_changes_what_it_gives() -> void:
	_party([PAPO], 3)
	var memorial := keeper.stand(_wreck(), Vector2(200.0, 200.0)) if keeper.place == null else keeper.place
	if memorial.piece_id != &"balsa_rota":
		pass_test("this island rolled the Virgencita; the wreck is covered solo")
		return
	var point: RitePoint = keeper.points[-1]
	assert_eq(point.memorial, memorial)
	var me := _body(1)
	me.global_position = point.global_position
	assert_true(keeper.can_hold_rite(me, point), "anyone may tend it, carrying or not")
	assert_true(AnimoAuras.around(me).has(&"balsa_rota"), "it weighs before")
	me.meters.morale = 40.0
	_hold(me, tuning.rite_hold_s + 0.2)
	assert_true(memorial.tended)
	assert_eq(memorial.animo_aura_id, tuning.rite_aura_id, "it rests now")
	assert_false(AnimoAuras.around(me).has(&"balsa_rota"))
	assert_almost_eq(me.meters.morale, 40.0 + tuning.rite_morale, 0.5)
	assert_false(keeper.can_hold_rite(me, point), "once")
	_body(PAPO).global_position = point.global_position
	assert_false(keeper.can_hold_rite(_body(PAPO), point))


# --- exactly 1 player, offline --------------------------------------------------------------------

func test_solo_there_is_no_luto_and_the_shore_offers_nothing() -> void:
	_party([], 3)
	var me := _body(1)
	assert_false(Luto.carries(me.meters))
	assert_false(keeper.points.is_empty())
	assert_false(keeper.points[0].usable_by(me), "the shore's flowers are only flowers")
	me.global_position = keeper.points[0].global_position
	_hold(me, tuning.rite_hold_s + 0.2)
	assert_eq(keeper.points[0].flowers, 0)
	assert_eq(me.meters.morale_ceiling, SurvivalMeters.MAX_VALUE)


func test_solo_the_rite_beside_a_wreck_is_a_comfort_and_a_line_in_the_libreta() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var me := shell.session.body(1)
	me.player_input.enabled = false
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	var places := AnimoPlaces.of(shell.session)
	assert_not_null(places, "the island has its keeper")
	if places.place != null:
		places.place.free()
		for point: RitePoint in places.points.slice(1):
			point.free()
		places.points.resize(1)
	var wreck := places.stand(_wreck(), places.points[0].position + Vector2(64.0, 0.0))
	var point: RitePoint = places.points[-1]
	var libreta := LibretaKeeper.of(shell.session)
	var before: int = libreta.book().entries.size()
	libreta.card.clear()
	me.auto_advance = false
	me.global_position = point.global_position
	me.meters.morale = 40.0
	assert_eq(point.prompt_id_for(me), RitePoint.PROMPT_FLOWER)
	_hold(me, tuning.rite_hold_s + 0.2)
	assert_true(wreck.tended)
	assert_almost_eq(me.meters.morale, 40.0 + tuning.rite_morale, 0.5)
	assert_eq(libreta.book().entries.size(), before + 1, "one line more")
	var entry: Dictionary = libreta.book().entries[-1]
	var pool := DeathLines.from_catalog(GameState.content, tuning.lines_id)
	var texts: Array[String] = []
	for nth: int in pool.count(AnimoPlaces.MEMORIAL_RITE):
		texts.append(pool.line_for(AnimoPlaces.MEMORIAL_RITE, nth, 0).text_es)
	assert_true(texts.has(entry["es"]), "from the memorial's pool")
	assert_eq(libreta.card.text_shown(), entry["es"], "and it shows")
	assert_eq(places.sent_count, 0, "nothing is sent")
	assert_false(get_tree().paused)


# --- the HUD --------------------------------------------------------------------------------------

func test_the_animo_row_names_the_weight_and_stays_on_show() -> void:
	_party([PAPO], 2)
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, false)
	var me := _body(1)
	hud.meters.step(0.1)
	assert_false(hud.meters.row_shown(M.MORALE), "at rest the row hides")
	Luto.weigh(me.meters, 2, tuning)
	hud.meters.step(0.1)
	assert_true(hud.meters.row_shown(M.MORALE), "in mourning it shows")
	assert_eq(hud.meters.animo_veil().mark_text(), tuning.luto_es)
	assert_eq(hud.meters.bar_for(M.MORALE).bar.value, 85.0)
	Luto.lift(me.meters, 3, tuning)
	hud.meters.step(0.1)
	assert_eq(hud.meters.animo_veil().mark_text(), "", "the word goes with the weight")


# --- the words ------------------------------------------------------------------------------------

func test_the_lines_of_mourning_are_there_in_both_languages_and_keep_their_tone() -> void:
	var pool := DeathLines.from_catalog(GameState.content, tuning.lines_id)
	for state: StringName in AnimoPlaces.POOLS:
		assert_gt(pool.count(state), 0, String(state))
		for nth: int in pool.count(state):
			var line := pool.line_for(state, nth, 0)
			assert_false(line.text_es.is_empty(), String(line.id))
			assert_false(line.text_en.is_empty(), String(line.id))
			assert_lte(SignNote.wrap_count(line.text_es), SignNote.MAX_LINES, String(line.id))
			assert_lte(SignNote.wrap_count(line.text_en), SignNote.MAX_LINES, String(line.id))
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.contains("!") or text.contains("¡"), "%s: no shouting" % line.id)
				var regex := RegEx.create_from_string("[0-9]")
				assert_null(regex.search(text), "%s: never a number, never a count" % line.id)
	var words := HudText.load_default()
	for id: StringName in [RitePoint.PROMPT_CROSS, RitePoint.PROMPT_FLOWER]:
		for locale: String in ["es", "en"]:
			assert_false(words.prompt_verb(id, locale).is_empty(), "%s %s" % [id, locale])
			assert_false(words.prompt_label(id, locale).is_empty(), "%s %s" % [id, locale])

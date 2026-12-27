extends GutTest
## el-dron (island-generation "The drone over the far islands"; content-data "The drone's data", "A set
## piece's place filters", "Flag lines", "The Strait's fisherman data"; crossing "The Miami fisherman on
## the Strait"; audio "The drone's buzz"): the drone's data and place filters, its dice, its flight, the
## wave's rules and the flag, its look and its buzz, on a started solo session with the drone's keeper
## stood in it by hand and stepped by the test.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTE_SCENE: PackedScene = preload("res://scenes/ui/note_label.tscn")
const K := CrossingBeat.Kind
const BAND := DataEnums.DistanceBand
const FAMILY := DataEnums.ChainFamily
const PIECE: StringName = &"the_drone"
const FLAG: StringName = &"pescador_dron"
const RADIO_FLAG: StringName = &"pescador_radio"
const LAMP_FLAG: StringName = &"pescador_farol"
const PROMPT: StringName = &"wave_drone"
const STORM: StringName = &"storm_family"
const FINAL: StringName = &"final_sandbar"
const REEF: StringName = &"reef_traps"
const LIGHTHOUSE: StringName = &"lighthouse_caridad"
const SIZE := Vector2i(60, 40)
const INDEX: int = 5
const RUN_SEED: int = 7
const TILE: float = 16.0
const STEP_S: float = 0.1

## Records what the drone's view asks of the audio service.
class AudioStub extends Node:
	var levels: Array[float] = []
	var pans: Array[float] = []

	func set_loop_level(id: StringName, level: float) -> void:
		if id == DroneView.BUZZ:
			levels.append(level)

	func set_loop_pan(id: StringName, pan: float) -> void:
		if id == DroneView.BUZZ:
			pans.append(pan)


var catalog: ContentCatalog
var tuning: DroneTuning
var piece: SetPieceData
var session: CoopSession
var me: PlayerBody


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = DroneTuning.standard()
	piece = catalog.get_entry(&"set_pieces", PIECE) as SetPieceData


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


# A started solo session at run seed RUN_SEED, the lone player's input and frames off.
func _session() -> CoopSession:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.world_state["run_seed"] = RUN_SEED
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	return session


# The drone's keeper of island INDEX in a solo session, its frames off (the test steps it), its view's
# sound going to `audio` when given.
func _keeper(audio: Node = null) -> DroneKeeper:
	_session()
	var keeper := DroneKeeper.new()
	keeper.name = DroneKeeper.NAME
	session.add_child(keeper)
	if audio != null:
		add_child_autofree(audio)
	keeper.setup(session, SIZE, INDEX, RUN_SEED)
	keeper.set_physics_process(false)
	keeper.view.set_process(false)
	keeper.view.audio = audio
	return keeper


func _chain(id: StringName) -> ChainData:
	return catalog.get_entry(&"chains", id) as ChainData


# Steps `keeper` `seconds` on in steps of STEP_S.
static func _fly(keeper: DroneKeeper, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0:
		var step: float = minf(left, STEP_S)
		keeper.step(step)
		left -= step


# --- data ----------------------------------------------------------------------------------------

func test_the_drones_data_loads() -> void:
	assert_not_null(piece, "the drone's set piece")
	if piece == null:
		return
	assert_eq(piece.distance_bands, [BAND.FAR, BAND.FINAL] as Array[DataEnums.DistanceBand], "the far and final bands")
	assert_true(piece.chain_families.is_empty() and piece.chain_ids.is_empty(), "no other filter")
	assert_almost_eq(piece.chance, 0.1, 0.0001)
	assert_false(piece.once_per_run, "rolled again on every far stay")
	assert_eq(piece.context, DataEnums.SceneContext.ISLAND)
	assert_true(piece.animo_aura_id.is_empty(), "no aura: the ánimo places never pick it")
	assert_true(piece.spawns.is_empty() and piece.contents.is_empty() and piece.choices.is_empty() and piece.on_start_effects.is_empty(), "it lays nothing")
	for text: String in [piece.name_es, piece.name_en, piece.description_es, piece.description_en]:
		assert_false(text.strip_edges().is_empty(), "named and described in both languages")
	assert_eq(tuning.piece_id, PIECE, "the tuning flies for it")
	assert_eq(tuning.flag, FLAG)
	assert_eq(tuning.after_landing_s, Vector2(40.0, 100.0))
	assert_almost_eq(tuning.speed_tiles_s, 2.5, 0.0001)
	assert_almost_eq(tuning.leg_tiles, 28.0, 0.0001)
	assert_almost_eq(tuning.circle_tiles, 5.0, 0.0001)
	assert_almost_eq(tuning.circle_s, 18.0, 0.0001)
	assert_almost_eq(tuning.sight_tiles, 9.0, 0.0001)
	assert_almost_eq(tuning.wave_hold_s, 1.5, 0.0001)
	assert_gt(tuning.sight_tiles, tuning.circle_tiles, "a player under its circle can always wave")
	for value: float in [tuning.altitude_px, tuning.blink_s, tuning.seen_dip_px, tuning.seen_dip_s, tuning.buzz_near_tiles]:
		assert_gt(value, 0.0, "a positive number")
	assert_gt(tuning.buzz_far_tiles, tuning.buzz_near_tiles)
	assert_not_null(tuning.sprite, "its sprite")
	assert_not_null(tuning.shadow, "its shadow")
	if tuning.sprite != null:
		assert_eq(Vector2i(tuning.sprite.get_size()), Vector2i(DroneView.FRAME.x * DroneView.FRAMES, DroneView.FRAME.y), "two frames side by side")
	assert_eq(DroneKeeper.piece_of(tuning, catalog), piece, "the keeper finds its piece")


func test_its_prompt_and_lines_are_hud_text() -> void:
	var words := HudText.load_default()
	for locale: String in ["es", "en"]:
		assert_false(words.prompt_verb(PROMPT, locale).is_empty(), "the wave's verb (%s)" % locale)
		assert_false(words.prompt_label(PROMPT, locale).is_empty(), "the wave's label (%s)" % locale)
		assert_false(words.line(DroneKeeper.CAME_LINE, locale).is_empty(), "it came (%s)" % locale)
		assert_false(words.line(DroneKeeper.GONE_LINE, locale).is_empty(), "it went north (%s)" % locale)
		assert_false(words.flag_line(FLAG, locale).is_empty(), "the flag's line (%s)" % locale)
	assert_eq(words.prompt_verb(PROMPT, "es"), "Saludar")
	assert_eq(words.prompt_label(PROMPT, "es"), "al dron")
	assert_string_contains(words.line(DroneKeeper.CAME_LINE, "es"), "¿Lo saludas o te escondes?", "the question")


func test_the_straits_fisherman_names_the_three_flags_and_the_drone_brings_him() -> void:
	var strait := EstrechoTuning.standard()
	# 2026-12-15, change el-concurso: re-pinned on purpose, the radio contest won is the fourth way.
	assert_eq(strait.fisherman_flags, [RADIO_FLAG, LAMP_FLAG, FLAG, &"pescador_concurso"] as Array[StringName], "the radio, the lamp, the drone or the contest")
	var record := RunRecord.new()
	assert_false(strait.met_by(record))
	record.set_flag(FLAG)
	assert_true(strait.met_by(record), "a wave the drone saw is enough")


func test_the_drones_wave_brings_him_to_the_last_stretch() -> void:
	var crossing_tuning := CrossingTuning.standard()
	var record := RunRecord.new()
	record.set_flag(FLAG)
	var plan := _rolled(120.0, crossing_tuning)
	var with_him := EstrechoPass.applied(plan, true, crossing_tuning, null, null, EstrechoTuning.standard().met_by(record))
	assert_almost_eq(with_him.length_s, 130.0, 0.001, "120 + 30 - 20: his tow")
	assert_null(CutterPass.beat_of(with_him), "no last cutter")
	assert_eq(EstrechoPass.count_of(with_him, K.FISHERMAN), 1, "his beat")


# A rolled crossing of `length_s` with flotsam every 8 s and the reef line at its end.
static func _rolled(length_s: float, crossing_tuning: CrossingTuning) -> CrossingPlan:
	var beats: Array[RefCounted] = []
	var reef: float = length_s - crossing_tuning.reef_before_end_s
	var at: float = 8.0
	while at < reef - crossing_tuning.min_gap_s:
		beats.append(CrossingBeat.create(at, K.FLOTSAM, 3, 1))
		at += 8.0
	beats.append(CrossingBeat.create(reef, K.ROCK, -5))
	beats.append(CrossingBeat.create(reef, K.ROCK, 5))
	return CrossingPlan.create(length_s, beats)


# --- where and how often --------------------------------------------------------------------------

func test_the_drone_fits_the_far_islands_only() -> void:
	assert_true(SetPieceSites.fits(piece, _chain(STORM)), "the storm key (far)")
	assert_true(SetPieceSites.fits(piece, _chain(FINAL)), "the last bar (final)")
	assert_false(SetPieceSites.fits(piece, _chain(REEF)), "not the reef (mid)")
	assert_false(SetPieceSites.fits(piece, _chain(&"sandbar")), "not the sandbar")
	assert_false(SetPieceSites.fits(piece, null), "not a drawn island with no chain")
	assert_false(SetPieceSites.fits(null, _chain(STORM)), "no piece fits nothing")


func test_a_set_piece_fits_by_family_or_id() -> void:
	var listed := SetPieceData.new()
	listed.chain_families = [FAMILY.REEF] as Array[DataEnums.ChainFamily]
	listed.chain_ids = [LIGHTHOUSE] as Array[StringName]
	assert_true(SetPieceSites.fits(listed, _chain(REEF)), "the reef's family")
	assert_true(SetPieceSites.fits(listed, _chain(LIGHTHOUSE)), "the lighthouse by its id")
	assert_false(SetPieceSites.fits(listed, _chain(STORM)), "not the storm key")
	assert_false(SetPieceSites.fits(listed, null), "a filtered piece never fits a drawn island")
	var open := SetPieceData.new()
	assert_true(SetPieceSites.fits(open, _chain(STORM)) and SetPieceSites.fits(open, null), "no filter fits anything")


func test_one_far_stay_in_ten_and_never_at_seed_zero() -> void:
	SetPieceSites.unpin_all()
	var held: int = 0
	for seed_value: int in range(1, 2001):
		if DroneKeeper.stands(piece, _chain(STORM), seed_value, INDEX):
			held += 1
	assert_between(held, 160, 240, "8 to 12%% of 2,000 seeds (%d)" % held)
	for index: int in range(1, 7):
		assert_false(DroneKeeper.stands(piece, _chain(STORM), 0, index), "never at run seed 0 (island %d)" % index)
	for seed_value: int in range(1, 201):
		assert_false(DroneKeeper.stands(piece, _chain(REEF), seed_value, INDEX), "never over a reef (seed %d)" % seed_value)
	var same: int = 0
	for seed_value: int in range(1, 201):
		if DroneKeeper.stands(piece, _chain(STORM), seed_value, INDEX) == SetPieceSites.rolled(piece, seed_value, INDEX):
			same += 1
	assert_eq(same, 200, "the piece's own dice decide where it fits")


func test_only_the_far_islands_are_furnished_with_it() -> void:
	SetPieceSites.pin(PIECE, true)
	_session()
	assert_null(DroneKeeper.furnish(session, SIZE, INDEX, _chain(REEF)), "no drone over the reef")
	assert_null(DroneKeeper.of(session))
	var keeper := DroneKeeper.furnish(session, SIZE, 6, _chain(FINAL))
	assert_not_null(keeper, "the drone over the last bar")
	assert_eq(DroneKeeper.of(session), keeper, "at its path in the session")
	SetPieceSites.pin(PIECE, false)
	keeper.free()
	assert_null(DroneKeeper.furnish(session, SIZE, 6, _chain(FINAL)), "pinned off, none")


func test_it_comes_at_a_moment_of_its_own_within_the_window() -> void:
	var moments: Dictionary[float, bool] = {}
	for seed_value: int in range(1, 101):
		var at: float = DroneKeeper.come_after_s(tuning, seed_value, INDEX)
		assert_between(at, 40.0, 100.0, "seed %d" % seed_value)
		assert_eq(DroneKeeper.come_after_s(tuning, seed_value, INDEX), at, "the same on every peer")
		moments[snappedf(at, 0.01)] = true
	assert_gt(moments.size(), 50, "the moment differs from run to run")


func test_nothing_else_of_the_island_moves() -> void:
	var chain := _chain(STORM)
	SetPieceSites.pin(PIECE, true)
	var with_it := IslandSource.reef_island(chain, INDEX, RUN_SEED, catalog)
	SetPieceSites.pin(PIECE, false)
	var without := IslandSource.reef_island(chain, INDEX, RUN_SEED, catalog)
	assert_eq(with_it.island_hash, without.island_hash, "the same island")
	assert_eq(with_it.pois, without.pois, "the same places")
	assert_eq(IslandLayoutWriter.write(with_it.layout), IslandLayoutWriter.write(without.layout), "the same rows")


# --- its flight ----------------------------------------------------------------------------------

func test_its_flight_comes_in_circles_and_flies_off() -> void:
	var point := Vector2(400.0, 300.0)
	var flight := DroneFlight.make(point, 0.7, 1, tuning)
	var leg: float = tuning.leg_tiles * TILE
	var radius: float = tuning.circle_tiles * TILE
	assert_gte(flight.ground_at(0.0).distance_to(point), leg, "it starts 28 tiles out")
	assert_almost_eq(flight.in_s(), leg / (tuning.speed_tiles_s * TILE), 0.0001)
	var t: float = flight.in_s()
	while t <= flight.circle_end_s():
		assert_almost_eq(flight.ground_at(t).distance_to(point), radius, 0.01, "on its circle at %.1f s" % t)
		assert_true(flight.circling(t) or is_equal_approx(t, flight.circle_end_s()))
		t += 0.5
	assert_almost_eq(flight.circle_end_s() - flight.in_s(), 18.0, 0.0001, "18 s round")
	assert_gte(flight.ground_at(flight.duration_s()).distance_to(point), leg, "it ends 28 tiles out")
	assert_false(flight.over(flight.duration_s() - 0.01))
	assert_true(flight.over(flight.duration_s()), "over after its last second")
	var last: Vector2 = flight.ground_at(0.0)
	var most: float = 0.0
	t = 0.05
	while t <= flight.duration_s():
		var now: Vector2 = flight.ground_at(t)
		most = maxf(most, now.distance_to(last))
		last = now
		t += 0.05
	assert_lte(most, tuning.speed_tiles_s * TILE * 0.05 + 0.01, "no jump: 2.5 tiles a second throughout")


func test_the_same_three_values_fly_the_same_path_and_the_turn_goes_round_either_way() -> void:
	var point := Vector2(200.0, 160.0)
	var one := DroneFlight.make(point, 2.0, 1, tuning)
	var again := DroneFlight.make(point, 2.0, 1, tuning)
	var other := DroneFlight.make(point, 2.0, -1, tuning)
	for t: float in [0.0, 5.0, 12.0, 20.0, 30.0, 40.0]:
		assert_eq(one.ground_at(t), again.ground_at(t), "the same at %.0f s" % t)
	var mid: float = one.in_s() + 2.0
	var a: Vector2 = one.ground_at(mid) - point
	var b: Vector2 = other.ground_at(mid) - point
	var start: Vector2 = one.ground_at(one.in_s()) - point
	assert_gt(start.cross(a) * start.cross(b) * -1.0, 0.0, "the two turns go opposite ways round")
	assert_eq(DroneFlight.make(point, 2.0, 7, tuning).turn, 1, "anything else reads as 1")


# --- the pass and the wave -----------------------------------------------------------------------

func test_solo_the_pass_comes_over_the_player_out_on_the_island() -> void:
	var keeper := _keeper()
	me.global_position = Vector2(300.0, 200.0)
	assert_false(keeper.flying(), "not before its moment")
	assert_eq(keeper.ground(), Vector2.INF)
	assert_false(keeper.can_wave(me), "nothing to wave at")
	var moment: float = DroneKeeper.come_after_s(tuning, RUN_SEED, INDEX)
	_fly(keeper, moment - 0.5)
	assert_false(keeper.flying(), "still waiting")
	_fly(keeper, 1.0)
	assert_true(keeper.flying(), "it came")
	assert_eq(keeper.passes, 1)
	assert_eq(keeper.flight.point, me.position, "over the lone player")
	assert_eq(keeper.said, [DroneKeeper.CAME_LINE] as Array[StringName], "they read that it came")
	assert_eq(keeper.sent_count, 0, "solo: nothing sent")
	assert_false(multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_middle_of_the_island_with_nobody_out() -> void:
	var keeper := _keeper()
	me.downed = true
	keeper.start_pass()
	assert_true(keeper.flying())
	assert_eq(keeper.flight.point, IslandLayout.cell_center(SIZE / 2), "the island's middle")


func test_a_player_out_in_the_open_within_sight_may_wave_and_others_may_not() -> void:
	var keeper := _keeper()
	me.global_position = Vector2(300.0, 200.0)
	keeper.start_pass()
	_fly(keeper, keeper.flight.in_s() + 1.0)
	assert_true(keeper.flight.circling(keeper.flown_s))
	assert_true(keeper.can_wave(me), "under the circle")
	var wave := keeper.wave_of(CoopSession.HOST_ID)
	assert_not_null(wave, "a wave point on the lone player")
	if wave != null:
		assert_eq(wave.global_position, me.global_position, "on their body")
		assert_true(wave.usable_by(me))
		assert_eq(wave.priority, -1, "anything else in reach comes first")
		assert_almost_eq(wave.hold_time_s, 1.5, 0.0001, "held 1.5 s")
		assert_eq(wave.prompt_id_for(me), PROMPT)
	me.movement_state = MovementStep.Move.SWIM
	assert_false(keeper.can_wave(me), "not swimming")
	me.movement_state = MovementStep.Move.DIVE
	assert_false(keeper.can_wave(me), "not diving")
	me.movement_state = MovementStep.Move.WALK
	me.downed = true
	assert_false(keeper.can_wave(me), "not down")
	me.downed = false
	me.global_position = keeper.ground() + Vector2(tuning.sight_tiles * TILE + 2.0, 0.0)
	assert_false(keeper.can_wave(me), "not beyond 9 tiles of the point under it")
	me.global_position = keeper.ground() + Vector2(tuning.sight_tiles * TILE - 2.0, 0.0)
	assert_true(keeper.can_wave(me), "within 9 tiles")


func test_anything_else_in_reach_comes_before_the_wave() -> void:
	var keeper := _keeper()
	keeper.start_pass()
	_fly(keeper, keeper.flight.in_s() + 1.0)
	var wave := keeper.wave_of(CoopSession.HOST_ID)
	var thing := Interactable.new()
	add_child_autofree(thing)
	thing.global_position = me.global_position + Vector2(8.0, 0.0)
	var nearby: Array[Interactable] = [wave, thing]
	assert_eq(InteractionPicker.pick(me.global_position, nearby, me), thing, "a thing within reach wins")
	thing.global_position = me.global_position + Vector2(40.0, 0.0)
	assert_eq(InteractionPicker.pick(me.global_position, nearby, me), wave, "with nothing in reach, the wave")


func test_solo_a_wave_held_to_its_end_is_seen_once_and_sets_the_flag() -> void:
	var keeper := _keeper()
	var note := NOTE_SCENE.instantiate() as NoteLabel
	add_child_autofree(note)
	note.bind(session)
	watch_signals(keeper)
	keeper.start_pass()
	_fly(keeper, keeper.flight.in_s() + 2.0)
	var wave := keeper.wave_of(CoopSession.HOST_ID)
	me.global_position = wave.global_position
	# The lone player holds interact: the body's hold picks the wave and runs for its 1.5 s.
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 14:
		me.advance(STEP_S)
		keeper.step(STEP_S)
	assert_false(keeper.answered, "not before the hold's end (1.4 s)")
	for i: int in 3:
		me.advance(STEP_S)
		keeper.step(STEP_S)
	assert_true(keeper.answered, "seen")
	assert_signal_emit_count(keeper, "seen", 1)
	assert_true(session.run_record.has_flag(FLAG), "the run flag")
	assert_eq(note.shown_text(), HudText.load_default().flag_line(FLAG, "es"), "the lone player reads its line")
	assert_false(keeper.can_wave(me), "nothing more is offered")
	keeper.waved(me)
	assert_eq(keeper.waves_seen, 1, "a later wave does nothing")
	_fly(keeper, keeper.flight.duration_s())
	assert_true(keeper.over, "it flew off")
	assert_false(keeper.said.has(DroneKeeper.GONE_LINE), "no line that it went north once seen")
	assert_null(keeper.wave_of(CoopSession.HOST_ID), "the wave point gone with it")


func test_hiding_changes_nothing_and_it_goes_north() -> void:
	var keeper := _keeper()
	watch_signals(keeper)
	keeper.start_pass()
	_fly(keeper, keeper.flight.duration_s() + 1.0)
	assert_true(keeper.over)
	assert_false(keeper.flying())
	assert_false(session.run_record.has_flag(FLAG), "no flag")
	assert_eq(keeper.said, [DroneKeeper.CAME_LINE, DroneKeeper.GONE_LINE] as Array[StringName], "it came, it went north")
	assert_signal_emit_count(keeper, "pass_over", 1)
	_fly(keeper, 200.0)
	assert_eq(keeper.passes, 1, "once in the stay")


func test_it_waits_for_a_party_gone_to_sea_and_a_player_away_reads_no_line() -> void:
	var keeper := _keeper()
	me.left_island = true
	_fly(keeper, DroneKeeper.come_after_s(tuning, RUN_SEED, INDEX) + 5.0)
	assert_false(keeper.flying(), "nobody on the island: its moment waits")
	assert_true(keeper.said.is_empty(), "and nothing is read")
	me.left_island = false
	keeper.step(STEP_S)
	assert_true(keeper.flying(), "it comes once somebody is there")
	assert_eq(keeper.said, [DroneKeeper.CAME_LINE] as Array[StringName])
	me.left_island = true
	_fly(keeper, keeper.flight.duration_s() + 1.0)
	assert_true(keeper.over, "it flew off")
	assert_eq(keeper.said, [DroneKeeper.CAME_LINE] as Array[StringName], "away from the island, no line that it went north")


# --- its look and its buzz -----------------------------------------------------------------------

func test_its_view_draws_it_high_blinks_and_dips_when_seen() -> void:
	var keeper := _keeper()
	var view := keeper.view
	assert_not_null(view, "a view on every peer")
	assert_eq(view.get_node(^"Body").z_index, DroneView.BODY_Z, "over the island but under the rain")
	assert_eq(view.get_node(^"Sky").layer, DroneView.SKY_LAYER, "its light on the sky layer")
	assert_almost_eq(view.altitude_now(), tuning.altitude_px, 0.0001)
	view.clock_s = 0.0
	assert_true(view.light_on())
	view.clock_s = tuning.blink_s * 0.75
	assert_false(view.light_on(), "it blinks")
	assert_eq(view.lamps().size(), 1, "one lamp while it looks")
	keeper.start_pass()
	_fly(keeper, keeper.flight.in_s() + 1.0)
	keeper.waved(me)
	assert_true(keeper.answered)
	assert_true(view.light_on(), "sin-fiarse-del-color: no blink once it has seen the wave")
	assert_eq(view.lamps().size(), 2, "and two lamps, whatever their colour")
	view.step(tuning.seen_dip_s * 0.5)
	assert_almost_eq(view.altitude_now(), tuning.altitude_px - tuning.seen_dip_px, 0.01, "it dips")
	view.step(tuning.seen_dip_s)
	assert_almost_eq(view.altitude_now(), tuning.altitude_px, 0.0001, "and comes back up")


func test_solo_the_buzz_is_full_near_half_halfway_and_none_once_it_has_flown_off() -> void:
	var stub := AudioStub.new()
	var keeper := _keeper(stub)
	var view := keeper.view
	assert_almost_eq(view.buzz_level_at(4.0), 1.0, 0.0001)
	assert_almost_eq(view.buzz_level_at(18.0), 0.5, 0.0001)
	assert_almost_eq(view.buzz_level_at(40.0), 0.0, 0.0001)
	me.global_position = Vector2(500.0, 400.0)
	keeper.start_pass()
	_fly(keeper, keeper.flight.in_s() + 3.0)
	view.step(0.0)
	assert_almost_eq(view.buzz_level, 1.0, 0.0001, "circling 5 tiles from them: full")
	while keeper.flying() and keeper.ground().distance_to(me.position) < 18.0 * TILE:
		keeper.step(STEP_S)
	view.step(0.0)
	assert_almost_eq(view.buzz_level, 0.5, 0.05, "18 tiles off: half")
	assert_ne(view.buzz_side, 0.0, "from its side")
	_fly(keeper, keeper.flight.duration_s())
	view.step(0.0)
	assert_almost_eq(view.buzz_level, 0.0, 0.0001, "flown off: none")
	assert_true(stub.levels.size() >= 3, "asked of the audio service")
	if stub.levels.size() >= 1:
		assert_almost_eq(stub.levels[0], 1.0, 0.0001)
		assert_almost_eq(stub.levels[-1], 0.0, 0.0001)

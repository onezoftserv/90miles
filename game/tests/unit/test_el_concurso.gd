extends GutTest
## el-concurso (island-generation "The radio contest at El Loco's cave"; content-data "The radio contest's
## data", "Flag lines", "The Strait's fisherman data"; crossing "The Miami fisherman on the Strait";
## audio "The radio contest's music"): the contest's data, where and how often it stands, its night
## window, the call's rules and the prize, its lines, its drawing and its music, on a started solo
## session with the contest's keeper stood in it by hand and stepped by the test, its clock handed in.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTE_SCENE: PackedScene = preload("res://scenes/ui/note_label.tscn")
const K := CrossingBeat.Kind
const PHASE := DataEnums.DayPhase
const PIECE: StringName = &"radio_contest"
const CHOICE: StringName = &"llamar"
const FLAG: StringName = &"pescador_concurso"
const VHF: StringName = &"vhf"
const CAVE: StringName = &"cueva_de_la_radio"
const PROMPT: StringName = &"call_station"
const ROCK: StringName = &"rock_colony"
const REEF: StringName = &"reef_traps"
const STORM: StringName = &"storm_family"
const LOOP: StringName = &"radio_concurso"
const CELL := Vector2i(20, 14)
const INDEX: int = 4
const RUN_SEED: int = 7
const TILE: float = 16.0
const STEP_S: float = 0.1

## Records what the contest's view asks of the audio service.
class AudioStub extends Node:
	var levels: Array[float] = []
	var pans: Array[float] = []

	func set_loop_level(id: StringName, level: float) -> void:
		if id == LOOP:
			levels.append(level)

	func set_loop_pan(id: StringName, pan: float) -> void:
		if id == LOOP:
			pans.append(pan)


var catalog: ContentCatalog
var tuning: ConcursoTuning
var piece: SetPieceData
var session: CoopSession
var me: PlayerBody
var clock: ClimateState


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = ConcursoTuning.standard()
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


# The contest's keeper in a solo session, its radio on CELL, its frames off (the test steps it), its
# clock the test's (noon of day 1), its view's music going to `audio` when given.
func _keeper(audio: Node = null) -> ConcursoKeeper:
	_session()
	var keeper := ConcursoKeeper.new()
	keeper.name = ConcursoKeeper.NAME
	session.add_child(keeper)
	if audio != null:
		add_child_autofree(audio)
	clock = ClimateState.new()
	_set_clock(240.0)
	keeper.climate = clock
	keeper.setup(session, CELL)
	keeper.set_physics_process(false)
	keeper.view.set_process(false)
	keeper.view.audio = audio
	me.global_position = _radio_at(keeper)
	return keeper


# The test's clock at `seconds` since dawn.
func _set_clock(seconds: float) -> void:
	clock.time_of_day_s = fposmod(seconds, DayClock.DAY_S)
	clock.phase = DayClock.phase_at(clock.time_of_day_s)


static func _radio_at(keeper: ConcursoKeeper) -> Vector2:
	return keeper.radio.global_position


# Steps `keeper` `seconds` on in steps of STEP_S, the test's clock running with it.
func _run(keeper: ConcursoKeeper, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0:
		var step: float = minf(left, STEP_S)
		_set_clock(clock.time_of_day_s + step)
		keeper.step(step)
		keeper.view.step(step)
		left -= step


# The keeper on the air: the clock put at 21:00 and one step.
func _on_the_air(keeper: ConcursoKeeper) -> void:
	_set_clock(DayClock.NIGHT_START_S + 30.0)
	keeper.step(STEP_S)


func _chain(id: StringName) -> ChainData:
	return catalog.get_entry(&"chains", id) as ChainData


# --- data ----------------------------------------------------------------------------------------

func test_the_contests_data_loads() -> void:
	assert_not_null(piece, "the contest's set piece")
	if piece == null:
		return
	assert_eq(piece.chain_ids, [ROCK] as Array[StringName], "the rocky key, in both its looks")
	assert_true(piece.chain_families.is_empty() and piece.distance_bands.is_empty(), "no other filter")
	assert_eq(piece.required_poi_ids, [CAVE] as Array[StringName], "at the radio cave")
	assert_almost_eq(piece.chance, 0.5, 0.0001)
	assert_true(piece.once_per_run, "won once a run")
	assert_almost_eq(piece.duration_s, 150.0, 0.0001, "150 s on the air")
	assert_eq(piece.context, DataEnums.SceneContext.ISLAND)
	assert_eq(piece.trigger_conditions.size(), 1)
	var night: ConditionData = piece.trigger_conditions[0]
	assert_eq(night.kind, ConditionData.Kind.TIME_IN_PHASE)
	assert_eq(night.phase, PHASE.NIGHT)
	assert_eq(night.window_s, Vector2(30.0, 150.0), "from 21:00 to 01:00")
	var call := ConcursoKeeper.choice_of(piece, CHOICE)
	assert_not_null(call, "its one choice")
	if call == null:
		return
	assert_eq(piece.choices.size(), 1)
	assert_eq(call.needs.size(), 1)
	assert_eq(call.needs[0].kind, ConditionData.Kind.HAS_ITEM)
	assert_eq(call.needs[0].ref_id, VHF, "the VHF carried")
	assert_eq(call.needs[0].scope, ConditionData.Scope.ACTOR)
	assert_eq(call.effects.size(), 3)
	var spent: EffectData = call.effects[0]
	assert_true(spent.kind == EffectData.Kind.TAKE_ITEM and spent.ref_id == VHF and spent.count == 1 and spent.target == EffectData.Target.ACTOR, "its one call spent")
	var flag: EffectData = call.effects[1]
	assert_true(flag.kind == EffectData.Kind.SET_FLAG and flag.ref_id == FLAG, "the fisherman's flag")
	var cheer: EffectData = call.effects[2]
	assert_true(cheer.kind == EffectData.Kind.METER_ADD and cheer.target == EffectData.Target.NEARBY_PLAYERS and cheer.meter == DataEnums.Meter.MORALE, "Ánimo for the players near")
	assert_almost_eq(cheer.amount, 15.0, 0.0001)
	assert_almost_eq(cheer.radius_tiles, 6.0, 0.0001)
	assert_true(catalog.has_entry(&"items", VHF) and catalog.has_entry(&"pois", CAVE) and catalog.has_entry(&"chains", ROCK), "what it names exists")


func test_its_tuning_names_the_piece_and_its_sounds() -> void:
	assert_eq(tuning.piece_id, PIECE)
	assert_eq(tuning.choice_id, CHOICE)
	assert_almost_eq(tuning.call_hold_s, 3.0, 0.0001, "the VHF's own call time")
	var vhf := catalog.get_entry(&"items", VHF) as ItemData
	assert_almost_eq(tuning.call_hold_s, vhf.uses[0].time_s, 0.0001, "as long as the VHF's call")
	assert_eq(tuning.loop_id, LOOP)
	var bank := load("res://resources/sound_bank.tres") as SoundBank
	var sound: SoundData = bank.entry(LOOP)
	assert_not_null(sound, "the loop is in the bank")
	if sound != null:
		assert_true(sound.loop, "a loop")
		assert_eq(sound.bus, SoundData.Bus.MUSIC, "on the music bus, like the songs")
	assert_gt(tuning.hear_far_tiles, tuning.hear_near_tiles)
	assert_gt(tuning.hear_near_tiles, 0.0)
	assert_true(tuning.note_every_s > 0.0 and tuning.note_rise_px > 0.0 and tuning.note_life_s > 0.0, "its notes")


func test_its_prompt_and_lines_in_both_languages() -> void:
	var words := HudText.load_default()
	for locale: String in ["es", "en"]:
		assert_false(words.prompt_verb(PROMPT, locale).is_empty(), "the verb (%s)" % locale)
		assert_false(words.prompt_label(PROMPT, locale).is_empty(), "the label (%s)" % locale)
		assert_false(words.line(ConcursoKeeper.ON_AIR_LINE, locale).is_empty(), "on the air (%s)" % locale)
		assert_false(words.line(ConcursoKeeper.LOST_LINE, locale).is_empty(), "somebody else won (%s)" % locale)
		assert_false(words.flag_line(FLAG, locale).is_empty(), "the flag's line (%s)" % locale)
	assert_eq(words.prompt_verb(PROMPT, "es"), "Llamar")
	assert_eq(words.prompt_label(PROMPT, "es"), "a la emisora (gastas el radio de mano)", "and its price")
	assert_string_contains(words.line(ConcursoKeeper.ON_AIR_LINE, "es"), "primer balsero que llame", "the doc's prize")
	assert_string_contains(words.flag_line(FLAG, "es"), "canal 68", "the boats on his channel")


func test_the_straits_fisherman_names_the_four_flags_and_the_contest_brings_him() -> void:
	var strait := EstrechoTuning.standard()
	assert_true(strait.fisherman_flags.has(FLAG), "the contest's flag is his")
	var record := RunRecord.new()
	assert_false(strait.met_by(record))
	record.set_flag(FLAG)
	assert_true(strait.met_by(record), "a contest won is enough")
	var crossing_tuning := CrossingTuning.standard()
	var plan := _rolled(120.0, crossing_tuning)
	var with_him := EstrechoPass.applied(plan, true, crossing_tuning, null, null, strait.met_by(record))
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

func test_the_contest_fits_the_rocky_key_only() -> void:
	assert_true(SetPieceSites.fits(piece, _chain(ROCK)), "the rocky key")
	for id: StringName in [REEF, STORM, &"lighthouse_caridad", &"mangrove_maze", &"final_sandbar"]:
		assert_false(SetPieceSites.fits(piece, _chain(id)), "not %s" % id)
	assert_false(SetPieceSites.fits(piece, null), "not a drawn island")


func test_one_stay_in_two_and_never_at_seed_zero() -> void:
	SetPieceSites.unpin_all()
	var held: int = 0
	for seed_value: int in range(1, 2001):
		if ConcursoKeeper.stands(piece, _chain(ROCK), seed_value, INDEX):
			held += 1
	assert_between(held, 900, 1100, "45 to 55%% of 2,000 seeds (%d)" % held)
	for index: int in range(1, 7):
		assert_false(ConcursoKeeper.stands(piece, _chain(ROCK), 0, index), "never at run seed 0 (island %d)" % index)
	for seed_value: int in range(1, 201):
		assert_false(ConcursoKeeper.stands(piece, _chain(REEF), seed_value, INDEX), "never on a reef (seed %d)" % seed_value)


func test_only_a_rocky_key_with_its_cave_is_furnished_with_it_and_never_after_a_win() -> void:
	SetPieceSites.pin(PIECE, true)
	_session()
	var reef := IslandLayout.build(IslandSource.reef_island(_chain(REEF), INDEX, RUN_SEED, catalog).layout)
	assert_null(ConcursoKeeper.furnish(session, reef, INDEX, _chain(REEF)), "no contest on the reef")
	ChainVariants.pin(ROCK, &"")
	var rock := IslandLayout.build(IslandSource.reef_island(_chain(ROCK), INDEX, RUN_SEED, catalog).layout)
	assert_true(rock.poi_cells.has(CAVE), "the colony stands its cave")
	var keeper := ConcursoKeeper.furnish(session, rock, INDEX, _chain(ROCK))
	assert_not_null(keeper, "the contest on the rocky key")
	if keeper == null:
		return
	assert_eq(ConcursoKeeper.of(session), keeper, "at its path in the session")
	assert_eq(keeper.cell, rock.poi_cells[CAVE], "its radio at the cave mouth")
	assert_eq(keeper.radio.global_position, IslandLayout.cell_center(rock.poi_cells[CAVE]))
	keeper.free()
	ChainVariants.pin(ROCK, &"cantera")
	var quarry := IslandLayout.build(IslandSource.reef_island(_chain(ROCK), INDEX, RUN_SEED, catalog).layout)
	assert_true(quarry.poi_cells.has(CAVE), "the quarry keeps the cave")
	keeper = ConcursoKeeper.furnish(session, quarry, INDEX, _chain(ROCK))
	assert_not_null(keeper, "and the contest")
	if keeper != null:
		keeper.free()
	session.run_record.set_flag(SetPieceSites.flag_of(PIECE, CHOICE))
	assert_null(ConcursoKeeper.furnish(session, rock, INDEX, _chain(ROCK)), "a run that won it never hears it again")
	SetPieceSites.pin(PIECE, false)
	assert_null(ConcursoKeeper.furnish(session, rock, INDEX, _chain(ROCK)), "pinned off, none")


func test_nothing_else_of_the_island_moves() -> void:
	var chain := _chain(ROCK)
	ChainVariants.pin(ROCK, &"")
	SetPieceSites.pin(PIECE, true)
	var with_it := IslandSource.reef_island(chain, INDEX, RUN_SEED, catalog)
	SetPieceSites.pin(PIECE, false)
	var without := IslandSource.reef_island(chain, INDEX, RUN_SEED, catalog)
	assert_eq(with_it.island_hash, without.island_hash, "the same island")
	assert_eq(with_it.pois, without.pois, "the same places")
	assert_eq(IslandLayoutWriter.write(with_it.layout), IslandLayoutWriter.write(without.layout), "the same rows")


# --- when it airs --------------------------------------------------------------------------------

func test_solo_only_at_night_from_21_00_for_150_s() -> void:
	var keeper := _keeper()
	watch_signals(keeper)
	assert_false(keeper.on_air(), "not at noon")
	_run(keeper, DayClock.NIGHT_START_S + 29.0 - clock.time_of_day_s)
	assert_eq(keeper.state, ConcursoKeeper.State.WAITING, "not at 20:58")
	assert_true(keeper.said.is_empty())
	_run(keeper, 1.5)
	assert_true(keeper.on_air(), "on the air from 21:00")
	assert_eq(keeper.shows, 1)
	assert_signal_emitted_with_parameters(keeper, "on_air_started", [true])
	assert_eq(keeper.said, [ConcursoKeeper.ON_AIR_LINE] as Array[StringName], "the lone player reads it")
	assert_true(keeper.radio.enabled, "the radio is offered")
	assert_eq(keeper.sent_count, 0, "solo: nothing sent")
	_run(keeper, 149.0)
	assert_true(keeper.on_air(), "still on the air at 149 s")
	_run(keeper, 1.5)
	assert_eq(keeper.state, ConcursoKeeper.State.LOST, "off the air after 150 s")
	assert_false(keeper.radio.enabled)
	assert_signal_emitted_with_parameters(keeper, "show_over", [false])
	assert_false(multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_too_late_in_the_night_it_waits_for_the_next() -> void:
	var keeper := _keeper()
	_set_clock(DayClock.NIGHT_START_S + 180.0)
	keeper.step(STEP_S)
	assert_eq(keeper.state, ConcursoKeeper.State.WAITING, "not at 02:00")
	_run(keeper, DayClock.DAY_S - clock.time_of_day_s + DayClock.NIGHT_START_S + 29.0)
	assert_eq(keeper.state, ConcursoKeeper.State.WAITING, "nor through the next day")
	_run(keeper, 1.5)
	assert_true(keeper.on_air(), "the next night at 21:00")


func test_once_a_stay() -> void:
	var keeper := _keeper()
	_on_the_air(keeper)
	_run(keeper, 151.0)
	assert_eq(keeper.state, ConcursoKeeper.State.LOST)
	_run(keeper, DayClock.DAY_S)
	assert_eq(keeper.state, ConcursoKeeper.State.LOST, "not again on the next night")
	assert_eq(keeper.shows, 1)
	assert_eq(keeper.said, [ConcursoKeeper.ON_AIR_LINE, ConcursoKeeper.LOST_LINE] as Array[StringName])


func test_the_party_gone_first_hears_nothing() -> void:
	var keeper := _keeper()
	me.left_island = true
	_on_the_air(keeper)
	_run(keeper, 120.0)
	assert_eq(keeper.state, ConcursoKeeper.State.WAITING, "nobody on the island: it waits")
	assert_true(keeper.said.is_empty(), "and nothing is read")


# --- the call ------------------------------------------------------------------------------------

func test_a_player_carrying_the_vhf_may_call_and_others_may_not() -> void:
	var keeper := _keeper()
	me.inventory.add(VHF, 1)
	assert_false(keeper.can_call(me), "not before the show")
	assert_false(keeper.radio.enabled)
	_on_the_air(keeper)
	assert_true(keeper.can_call(me), "on the air, with the VHF")
	assert_true(keeper.radio.usable_by(me))
	assert_eq(keeper.radio.priority, 1, "before the things beside it")
	assert_almost_eq(keeper.radio.hold_time_for(me), 3.0, 0.0001, "held 3 s")
	assert_eq(keeper.radio.prompt_id_for(me), PROMPT)
	assert_eq(keeper.radio.global_position, IslandLayout.cell_center(CELL), "in the cave mouth")
	me.downed = true
	assert_false(keeper.can_call(me), "not down")
	me.downed = false
	me.captive = true
	assert_false(keeper.can_call(me), "not a captive")
	me.captive = false
	me.inventory.remove_id(VHF, 1)
	assert_false(keeper.can_call(me), "not without the VHF")
	assert_false(keeper.radio.usable_by(me))
	assert_false(keeper.radio.usable_by(null))


func test_the_call_comes_before_el_locos_talk_and_a_player_without_the_radio_talks() -> void:
	var keeper := _keeper()
	_on_the_air(keeper)
	var talk := Interactable.new()
	add_child_autofree(talk)
	talk.global_position = keeper.radio.global_position + Vector2(10.0, 0.0)
	me.global_position = keeper.radio.global_position + Vector2(6.0, 0.0)
	var nearby: Array[Interactable] = [keeper.radio, talk]
	assert_eq(InteractionPicker.pick(me.global_position, nearby, me), talk, "no VHF: El Loco's talk")
	me.inventory.add(VHF, 1)
	assert_eq(InteractionPicker.pick(me.global_position, nearby, me), keeper.radio, "with the VHF: the call, though he is nearer")


func test_solo_a_call_held_to_its_end_wins_once() -> void:
	var stub := AudioStub.new()
	var keeper := _keeper(stub)
	var note := NOTE_SCENE.instantiate() as NoteLabel
	add_child_autofree(note)
	note.bind(session)
	watch_signals(keeper)
	me.inventory.add(VHF, 1)
	var animo: float = 50.0
	me.meters.set_value(DataEnums.Meter.MORALE, animo)
	_on_the_air(keeper)
	# The lone player holds interact at the radio: the body's hold picks it and runs for its 3 s.
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 29:
		me.advance(STEP_S)
		_run(keeper, STEP_S)
	assert_true(keeper.on_air(), "not before the hold's end (2.9 s)")
	assert_eq(me.inventory.count_id(VHF), 1)
	for i: int in 3:
		me.advance(STEP_S)
		_run(keeper, STEP_S)
	assert_eq(keeper.state, ConcursoKeeper.State.WON, "won")
	assert_eq(keeper.calls_won, 1)
	assert_signal_emitted_with_parameters(keeper, "show_over", [true])
	assert_eq(me.inventory.count_id(VHF), 0, "its one call spent")
	assert_almost_eq(me.meters.value(DataEnums.Meter.MORALE), animo + 15.0, 0.01, "their names on the radio")
	assert_true(session.run_record.has_flag(FLAG), "the fisherman's flag")
	assert_true(session.run_record.has_flag(SetPieceSites.flag_of(PIECE, CHOICE)), "the contest won this run")
	assert_eq(note.shown_text(), HudText.load_default().flag_line(FLAG, "es"), "the win's line is the flag's")
	assert_false(keeper.said.has(ConcursoKeeper.LOST_LINE), "no line that somebody else won")
	assert_false(keeper.radio.enabled, "the radio goes quiet")
	me.inventory.add(VHF, 1)
	assert_false(keeper.can_call(me), "nothing more is offered")
	keeper.called(me)
	assert_eq(keeper.calls_won, 1, "a later call does nothing")
	assert_eq(me.inventory.count_id(VHF), 1, "and spends nothing")
	assert_eq(stub.levels.back(), 0.0, "the music stops")


func test_no_radio_no_call_and_a_lady_from_hialeah_wins() -> void:
	var keeper := _keeper()
	var note := NOTE_SCENE.instantiate() as NoteLabel
	add_child_autofree(note)
	note.bind(session)
	_on_the_air(keeper)
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 40:
		me.advance(STEP_S)
		_run(keeper, STEP_S)
	assert_true(keeper.on_air(), "a hold without the VHF calls nobody")
	_run(keeper, 150.0)
	assert_eq(keeper.state, ConcursoKeeper.State.LOST)
	assert_false(session.run_record.has_flag(FLAG), "no flag")
	assert_eq(note.shown_text(), HudText.load_default().line(ConcursoKeeper.LOST_LINE, "es"), "the lady from Hialeah")


# --- drawn and heard -----------------------------------------------------------------------------

func test_the_music_by_distance_and_side() -> void:
	var stub := AudioStub.new()
	var keeper := _keeper(stub)
	var radio: Vector2 = keeper.radio.global_position
	keeper.view.step(STEP_S)
	assert_true(stub.levels.is_empty() or stub.levels.back() == 0.0, "silent off the air")
	_on_the_air(keeper)
	me.global_position = radio + Vector2(2.0 * TILE, 0.0)
	keeper.view.step(STEP_S)
	assert_almost_eq(stub.levels.back(), 1.0, 0.0001, "full 2 tiles away")
	me.global_position = radio + Vector2(12.0 * TILE, 0.0)
	keeper.view.step(STEP_S)
	assert_almost_eq(stub.levels.back(), 0.5, 0.0001, "half 12 tiles away")
	assert_lt(stub.pans.back(), 0.0, "from its side: the radio is to the left")
	me.global_position = radio + Vector2(25.0 * TILE, 0.0)
	keeper.view.step(STEP_S)
	assert_almost_eq(stub.levels.back(), 0.0, 0.0001, "none past 20 tiles")
	me.global_position = radio
	keeper.view.step(STEP_S)
	_run(keeper, 151.0)
	assert_almost_eq(stub.levels.back(), 0.0, 0.0001, "none once the show is over")


func test_the_notes_rise_from_the_radio_while_on_the_air() -> void:
	var keeper := _keeper()
	keeper.view.step(2.0)
	assert_true(keeper.view.notes().is_empty(), "none off the air")
	_on_the_air(keeper)
	keeper.view.step(2.0)
	var notes: Array[Vector3] = keeper.view.notes()
	assert_gt(notes.size(), 1, "a few rising at once")
	var radio: Vector2 = keeper.view.radio_point()
	for note: Vector3 in notes:
		assert_lte(note.y, radio.y, "above the radio")
		assert_gte(note.y, radio.y + ConcursoView.NOTE_FROM.y - tuning.note_rise_px - 0.01, "no higher than its rise")
		assert_lte(absf(note.x - radio.x - ConcursoView.NOTE_FROM.x), ConcursoView.NOTE_SIDE_PX + 1.01, "beside its aerial")
		assert_true(note.z > 0.0 and note.z <= 1.0, "fading as it goes")
	_run(keeper, 151.0)
	assert_true(keeper.view.notes().is_empty(), "none once the show is over")

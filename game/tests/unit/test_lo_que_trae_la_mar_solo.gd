extends GutTest
## lo-que-trae-la-mar (audio "What to dodge is heard coming", "Fins, mats and the current are heard", "Whoever
## comes by is heard", "The stern line is heard", "The night, the fog and the last lights") with exactly 1 player,
## offline, on hand-written crossings: each sign once and from its side, the loops that grow and stop, nothing
## old for a crossing joined, and nothing changed by listening. Sound only.

const K := CrossingBeat.Kind
const TUNING: SeaSoundTuning = preload("res://resources/sea_sounds.tres")

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var levels: Dictionary[StringName, float] = {}
	var pans: Dictionary[StringName, float] = {}
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []

	func set_loop_level(id: StringName, level: float) -> void:
		levels[id] = level

	func set_loop_pan(id: StringName, pan: float) -> void:
		pans[id] = pan

	func loop_pan(id: StringName) -> float:
		return pans.get(id, 0.0)

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan, pitch])

	func ids() -> Array[StringName]:
		var list: Array[StringName] = []
		for shot: Array in shots:
			list.append(shot[0])
		return list


var ear: Ear
var signs: SeaSigns


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()
	NetManager.leave()


func _listen(crossing: Crossing) -> void:
	signs = SeaSigns.new()
	signs.out.audio = ear
	add_child_autofree(signs)
	signs.set_process(false)
	signs.bind(crossing.session(), 1)


# `seconds` of the crossing, heard at every step.
func _ride(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		signs.step(CrossingRig.STEP_S)


func _raft(beats: Array[RefCounted] = [], length_s: float = 60.0) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 400.0, length_s, beats)
	_listen(crossing)
	return crossing


func _level(id: StringName) -> float:
	return ear.levels.get(id, 0.0)


# --- what to dodge --------------------------------------------------------------------------------

func test_a_waterspout_grows_from_its_side_and_is_gone_once_past() -> void:
	var crossing := _raft([CrossingBeat.create(25.0, K.ROCK, 5, CrossingBeat.WATERSPOUT)])
	_ride(crossing, 4.0)
	assert_eq(_level(&"tromba"), 0.0, "not called yet")
	_ride(crossing, 3.0)
	var first: float = _level(&"tromba")
	assert_gt(first, 0.0)
	assert_gt(float(ear.pans[&"tromba"]), 0.3, "from the east")
	_ride(crossing, 15.0)
	assert_gt(_level(&"tromba"), first + 0.4, "nearer and louder")
	_ride(crossing, 4.0)
	assert_eq(_level(&"tromba"), 0.0, "it went by")
	assert_eq(_level(&"rompe_cerca"), 0.0, "and it is no rock")


func test_water_breaks_on_the_rock_ahead_until_the_vessel_is_clear() -> void:
	var crossing := _raft([CrossingBeat.create(20.0, K.ROCK, 1)])
	_ride(crossing, 14.0)
	assert_eq(_level(&"rompe_cerca"), 0.0, "not on the sea yet")
	_ride(crossing, 3.0)
	var there: float = _level(&"rompe_cerca")
	assert_gt(there, TUNING.rock_from)
	assert_gt(float(ear.pans[&"rompe_cerca"]), 0.0)
	crossing.steer.position = -4.0
	signs.step(0.1)
	assert_eq(_level(&"rompe_cerca"), 0.0, "clear of it, there is nothing to hear")
	crossing.steer.position = 0.0
	signs.step(0.1)
	assert_gte(_level(&"rompe_cerca"), there)
	_ride(crossing, 4.0)
	assert_eq(_level(&"rompe_cerca"), 0.0, "past")


func test_a_rock_that_misses_is_not_heard() -> void:
	var crossing := _raft([CrossingBeat.create(10.0, K.ROCK, 7)])
	for i: int in 11:
		_ride(crossing, 1.0)
		assert_eq(_level(&"rompe_cerca"), 0.0)


# --- fins, the lookout, the mats and the current --------------------------------------------------

func test_a_fin_comes_up_and_lunges() -> void:
	var crossing := _raft([CrossingBeat.create(10.0, K.SHARK_PASS, 0, CrossingBeat.Side.EAST)])
	_ride(crossing, 6.0)
	assert_eq(ear.ids(), [&"fin_rise"] as Array[StringName], "once, with five seconds to shoo it")
	assert_gt(float(ear.shots[0][2]), 0.0, "from the east")
	_ride(crossing, 5.0)
	assert_eq(ear.ids(), [&"fin_rise", &"shark_lunge"] as Array[StringName])


func test_a_shooed_fin_leaves_and_never_lunges() -> void:
	var crossing := _raft([CrossingBeat.create(10.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)])
	_ride(crossing, 7.0)
	assert_true(crossing.shoo_shark(0))
	_ride(crossing, 6.0)
	assert_eq(ear.ids(), [&"fin_rise", &"shark_off"] as Array[StringName])


func test_the_tiger_has_her_own_sting_and_a_pass_put_off_is_silent() -> void:
	var crossing := _raft([CrossingBeat.create(10.0, K.SHARK_PASS), CrossingBeat.create(30.0, K.SHARK_PASS)])
	crossing.boss_pass = 0
	crossing.shooed[1] = true
	_ride(crossing, 6.0)
	assert_eq(ear.ids(), [&"boss_sting"] as Array[StringName])


func test_the_lookout_whistles_for_what_they_see_first() -> void:
	var crossing := _raft([CrossingBeat.create(20.0, K.ROCK, 7)])
	crossing.body_of(1).global_position = crossing.bow_spot(1)
	_ride(crossing, 15.5)
	assert_ne(crossing.lookout, 0)
	assert_eq(ear.ids(), [&"silbido"] as Array[StringName])
	assert_almost_eq(float(ear.shots[0][3]), TUNING.watch_pitch, 0.001)


func test_a_mat_takes_hold_only_of_a_vessel_it_catches() -> void:
	var crossing := _raft([CrossingBeat.create(5.0, K.DEBRIS, 1, CrossingBeat.SARGASSUM), CrossingBeat.create(20.0, K.DEBRIS, 9, CrossingBeat.SARGASSUM)])
	_ride(crossing, 22.0)
	assert_true(crossing.fished > 0 or crossing.tangled_until_s > 0.0, "the first one caught it")
	assert_eq(ear.ids(), [&"sargassum_grab"] as Array[StringName])


func test_the_current_is_heard_as_it_starts_to_take_the_vessel() -> void:
	var crossing := CrossingRig.make(self, &"gulf_stream", 1, 100.0, 60.0)
	_listen(crossing)
	while not crossing.drift.warning(crossing.route) and crossing.elapsed_s < 59.0:
		assert_eq(ear.ids().count(&"current_pull"), 0, "not yet")
		_ride(crossing, 0.5)
	_ride(crossing, 1.0)
	assert_eq(ear.ids().count(&"current_pull"), 1, "once")
	assert_gt(float(ear.shots[ear.ids().find(&"current_pull")][2]), 0.0, "to the east")


# --- who comes by ---------------------------------------------------------------------------------

func _meet(id: StringName, lane: int = 3) -> Crossing:
	ear.shots.clear()
	return _raft([CrossingBeat.create(10.0, K.FLOTSAM, lane, CrossingTuning.standard().flotsam_items.find(id))])


func test_whoever_comes_by_is_heard_from_where_they_are() -> void:
	for id: StringName in [&"naufrago", &"cardumen", &"tortuga_enredada"]:
		var met: EncounterTuning = EncounterTuning.of(CrossingTuning.standard(), id)
		var crossing := _meet(id)
		_ride(crossing, 8.0)
		assert_eq(ear.ids(), [met.sight_sound_id] as Array[StringName], "%s, once" % id)
		assert_gt(float(ear.shots[0][2]), 0.0, "from the east")
		assert_true(crossing.take_flotsam(0, 1))
		_ride(crossing, 0.2)
		assert_eq(ear.ids(), [met.sight_sound_id, met.taken_sound_id] as Array[StringName], String(id))
		signs.free()


func test_the_other_raft_says_hello_and_rows_on() -> void:
	var crossing := _meet(&"otra_balsa", 6)
	_ride(crossing, 20.0)
	assert_eq(ear.ids(), [&"balsa_saluda", &"oar_pull"] as Array[StringName], "nobody raised a hand")
	assert_almost_eq(float(ear.shots[1][1]), TUNING.away_db, 0.001)
	signs.free()
	crossing = _meet(&"otra_balsa", 6)
	crossing.session().run_record.set_flag(&"balseros_robados")
	_ride(crossing, 8.0)
	assert_eq(ear.ids(), [&"oar_pull"] as Array[StringName], "the ones you robbed just row")


func test_a_crossing_joined_under_way_plays_nothing_old() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(5.0, K.SHARK_PASS), CrossingBeat.create(10.0, K.FLOTSAM, 3, CrossingTuning.standard().flotsam_items.find(&"naufrago"))]
	var crossing := CrossingRig.make(self, &"raft", 1, 400.0, 60.0, beats)
	CrossingRig.run(crossing, 8.0)
	_listen(crossing)
	_ride(crossing, 0.5)
	assert_eq(ear.ids(), [] as Array[StringName])


# --- the stern line and what falls in --------------------------------------------------------------

func test_the_stern_line_from_the_throw_to_the_one_that_got_away() -> void:
	var tuning := TrollTuning.standard()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	var body := crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"fishing_line", 1)
	body.held_slot = ToolVerbs.NO_SLOT
	body.global_position = crossing.troll.point.global_position
	crossing.troll.bites = [8.0, 60.0] as Array[float]
	_listen(crossing)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	_ride(crossing, tuning.cast_hold_s + 0.1)
	body.intent = MoveIntent.new()
	_ride(crossing, 0.1)
	assert_eq(crossing.troll.state, CrossingTroll.State.OUT)
	assert_eq(ear.ids(), [&"line_throw"] as Array[StringName])
	_ride(crossing, 8.5 - crossing.elapsed_s)
	assert_eq(crossing.troll.state, CrossingTroll.State.BITE)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var ran: bool = false
	for i: int in 300:
		_ride(crossing, 0.1)
		ran = ran or _level(&"line_run") > 0.0
		if crossing.troll.state != CrossingTroll.State.FIGHT:
			break
	assert_true(ran, "the line whirrs as the fish runs")
	assert_eq(crossing.troll.outcome, CrossingTroll.Outcome.SNAPPED, "held through its run")
	assert_gt(ear.ids().count(&"line_creak"), 1, "it creaked before it parted")
	assert_eq(_level(&"line_run"), 0.0)
	body.intent = MoveIntent.new()
	ear.shots.clear()
	crossing.troll.state = CrossingTroll.State.BITE
	crossing.troll.bite_at_s = crossing.elapsed_s
	_ride(crossing, tuning.bite_window_s + 0.3)
	assert_eq(ear.ids(), [&"line_away"] as Array[StringName], "nobody took it")


func test_what_a_rider_held_falls_in_and_sinks() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"rope", 1)
	body.held_slot = 0
	crossing.throw_in(1)
	assert_true(crossing.overboard.dropped_at.has(1), "the rope left their hand")
	body.global_position = crossing.deck_center() + Vector2(120.0, -120.0)
	_ride(crossing, 0.2)
	assert_eq(ear.ids(), [] as Array[StringName], "their own splash comes first")
	_ride(crossing, 0.5)
	assert_eq(ear.ids(), [&"drop_plop"] as Array[StringName])
	crossing.overboard.adrift[0]["until_s"] = crossing.elapsed_s
	_ride(crossing, 0.2)
	assert_eq(ear.ids(), [&"drop_plop", &"sink_glug"] as Array[StringName])


func test_a_bottle_the_stove_put_out_and_a_plate() -> void:
	var crossing := _raft()
	crossing.bottle.taker = 1
	signs.step(0.1)
	crossing.stove.doused_at_s = crossing.elapsed_s + 1.0
	signs.step(0.1)
	crossing.stove.eater = 1
	crossing.stove.eaten_at_s = crossing.elapsed_s + 1.0
	signs.step(0.1)
	signs.step(0.1)
	assert_eq(ear.ids(), [&"cork_pop", &"stove_hiss", &"munch"] as Array[StringName])


# --- the last lights, the night and the fog -------------------------------------------------------

func test_florida_comes_nearer_and_the_false_lights_buzz_for_a_believer() -> void:
	var crossing := _raft([], 100.0)
	crossing.fe.set_final(true)
	var body := crossing.body_of(1)
	body.meters.morale = 100.0
	var window: Vector2 = crossing.fe.window(crossing)
	_ride(crossing, window.x - 1.0)
	assert_eq(_level(&"florida_lejos"), 0.0)
	_ride(crossing, 2.0)
	var first: float = _level(&"florida_lejos")
	assert_gt(first, 0.0)
	assert_true(crossing.fe.believes(body.meters))
	assert_eq(_level(&"neon_buzz"), 1.0)
	assert_eq(signf(float(ear.pans[&"neon_buzz"])), float(crossing.fe.side(crossing)), "from the false side")
	body.meters.morale = 0.0
	signs.step(0.1)
	assert_eq(_level(&"neon_buzz"), 0.0, "somebody with no hope left sees no such lights")
	_ride(crossing, 95.0 - crossing.elapsed_s)
	assert_gt(_level(&"florida_lejos"), first + 0.4)


func test_the_night_laps_at_a_vessel_and_fog_hushes_the_sea() -> void:
	var bank: SoundBank = ear.bank
	assert_eq(RunAmbience.levels(true, DataEnums.DayPhase.NIGHT, false, bank)[&"sea_laps"], bank.laps_night_level)
	assert_eq(RunAmbience.levels(true, DataEnums.DayPhase.DAY, false, bank)[&"sea_laps"], 0.0)
	assert_eq(RunAmbience.levels(true, DataEnums.DayPhase.NIGHT, true, bank)[&"sea_laps"], 0.0, "not in a squall")
	assert_eq(RunAmbience.levels(false, DataEnums.DayPhase.NIGHT, false, bank)[&"sea_laps"], 0.0, "ashore")
	assert_lt(RunAmbience.levels(true, DataEnums.DayPhase.DAY, false, bank, false, true)[&"sea"], bank.sea_crossing)


func _run_sounds(crossing: Crossing, weather: StringName) -> RunSounds:
	var run := RunSounds.new()
	run.audio = ear
	run.weather_source = func() -> StringName: return weather
	run.pending_source = func() -> StringName: return &""
	add_child_autofree(run)
	run.set_process(false)
	run.bind(crossing.session(), 1)
	return run


func test_a_lost_ship_calls_in_the_fog_only() -> void:
	var bank: SoundBank = ear.bank
	for pair: Array in [[&"neblina", true], [&"clear", false]]:
		ear.shots.clear()
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 300.0)
		var run := _run_sounds(crossing, pair[0])
		for i: int in 1200:
			run.step(0.1)
		var calls: int = ear.ids().count(bank.fog_horn_id)
		if pair[1]:
			assert_between(calls, 2, 6, "now and then in two minutes")
		else:
			assert_eq(calls, 0, "a clear day")


func test_the_american_cutter_has_an_engine_and_a_siren_of_its_own() -> void:
	var us := load(CutterTuning.AMERICAN_PATH) as CutterTuning
	var own := load(CutterTuning.PATH) as CutterTuning
	assert_ne(us.motor_sound_id, own.motor_sound_id)
	var side: int = CrossingBeat.CUTTER_AMERICAN + CrossingBeat.Side.EAST
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(20.0, K.CUTTER, 0, side)])
	var run := _run_sounds(crossing, &"clear")
	var heard: float = 0.0
	for i: int in 260:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		run.step(CrossingRig.STEP_S)
		heard = maxf(heard, _level(us.motor_sound_id))
		assert_eq(_level(own.motor_sound_id), 0.0)
	assert_gt(heard, 0.5)
	assert_gt(float(ear.pans[us.motor_sound_id]), 0.0, "from its side")
	assert_gt(ear.ids().count(&"gringo_siren"), 0, "it lights an idle raft up")
	assert_eq(ear.ids().count(&"cutter_siren"), 0)


# --- the data, and nothing changed ----------------------------------------------------------------

func test_every_sound_named_is_in_the_bank() -> void:
	assert_eq(TUNING.problems(), PackedStringArray())
	for property: Dictionary in TUNING.get_property_list():
		if (property["name"] as String).ends_with("_id") and property["type"] == TYPE_STRING_NAME:
			assert_not_null(ear.bank.entry(TUNING.get(property["name"])), property["name"])
	for encounter: EncounterTuning in CrossingTuning.standard().encounters:
		assert_not_null(ear.bank.entry(encounter.sight_sound_id), "%s comes by in silence" % encounter.piece_id)
		assert_not_null(ear.bank.entry(encounter.taken_sound_id), String(encounter.piece_id))


func test_listening_changes_nothing() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(5.0, K.SHARK_PASS), CrossingBeat.create(9.0, K.ROCK, 1), CrossingBeat.create(14.0, K.DEBRIS, 0, CrossingBeat.SARGASSUM)]
	var ends: Array[Array] = []
	for listening: bool in [false, true]:
		var crossing := CrossingRig.make(self, &"raft", 1, 400.0, 60.0, beats.duplicate())
		if listening:
			_listen(crossing)
		for i: int in 200:
			CrossingRig.run(crossing, CrossingRig.STEP_S)
			if listening:
				signs.step(CrossingRig.STEP_S)
		ends.append([crossing.elapsed_s, crossing.integrity.value, crossing.steer.position, crossing.play_state()])
	assert_eq(ends[0], ends[1])


# bota-algo: a stack thrown over the side falls in the water for everybody aboard; nothing is laid on sand.
func test_a_stack_thrown_over_splashes() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	body.inventory.add(&"rope", 1)
	_ride(crossing, 0.2)
	ear.shots.clear()
	crossing.session().set_down_for(1, 0)
	# 2026-12-27, change cuando-toca-el-agua: as it is seen to land (AdriftPoint.FLY_S, 0.36 s) and no longer as it leaves the hand.
	_ride(crossing, 0.2)
	assert_eq(ear.ids(), [] as Array[StringName], "in the air")
	_ride(crossing, 0.3)
	assert_eq(ear.ids(), [&"drop_plop"] as Array[StringName], "once, as it goes in")
	crossing.overboard.take(crossing, int(crossing.overboard.adrift[0]["id"]), 1)
	crossing.session().set_down_for(1, 0)
	_ride(crossing, 0.5)
	assert_eq(ear.ids(), [&"drop_plop", &"drop_plop"] as Array[StringName])

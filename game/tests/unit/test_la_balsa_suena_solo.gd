extends GutTest
## la-balsa-suena (audio "The vessel is heard", "Leaks are heard", "Riders are heard", "Raft hit and
## arrival") with exactly 1 player, offline: the raft leaving, what strikes it told apart, a leak that is
## heard once and then runs, the raft coming apart, the rider falling in, climbing back and tied, each
## stroke from its side, a boat's motor, and the steps on a deck. Sound only.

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
var sounds: SeaSounds


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _listen(crossing: Crossing) -> void:
	sounds = SeaSounds.new()
	sounds.out.audio = ear
	add_child_autofree(sounds)
	sounds.set_process(false)
	sounds.bind(crossing.session(), 1)


# `seconds` of the crossing, heard at every step.
func _ride(crossing: Crossing, seconds: float) -> void:
	for i: int in roundi(seconds / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		sounds.step(CrossingRig.STEP_S)


func _struck(route_id: StringName, beat: CrossingBeat) -> Array[StringName]:
	ear.shots.clear()
	var crossing := CrossingRig.make(self, route_id, 1, 200.0, 60.0, [beat])
	_listen(crossing)
	_ride(crossing, 6.0)
	var heard: Array[StringName] = ear.ids()
	sounds.free()
	return heard


func test_the_raft_is_heard_leaving_and_a_crossing_joined_is_not() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	_listen(crossing)
	_ride(crossing, 2.0)
	assert_eq(ear.ids(), [&"launch_raft"] as Array[StringName], "once, as it leaves")
	ear.shots.clear()
	sounds.free()
	_ride_on(crossing, 10.0)
	_listen(crossing)
	_ride(crossing, 1.0)
	assert_eq(ear.ids(), [] as Array[StringName], "a crossing already under way")


func _ride_on(crossing: Crossing, seconds: float) -> void:
	CrossingRig.run(crossing, seconds)


func test_what_strikes_it_is_told_apart() -> void:
	assert_eq(_struck(&"raft", CrossingBeat.create(5.0, K.ROCK)), [&"launch_raft", &"hit_rock"] as Array[StringName])
	assert_eq(_struck(&"raft", CrossingBeat.create(5.0, K.ROCK, 0, CrossingBeat.WATERSPOUT)), [&"launch_raft", &"hit_big"] as Array[StringName])
	assert_true(_struck(&"raft", CrossingBeat.create(5.0, K.SQUALL)).has(&"hit_big"), "the squall slams it")
	assert_eq(_struck(&"raft", CrossingBeat.create(5.0, K.SHARK_PASS)), [&"launch_raft", &"raft_hit"] as Array[StringName])
	assert_eq(_struck(&"almendron", CrossingBeat.create(5.0, K.ROCK)), [&"almendron_start", &"hit_metal"] as Array[StringName], "a car is tin")
	assert_eq(_struck(&"almendron", CrossingBeat.create(5.0, K.ROCK, 0, CrossingBeat.WATERSPOUT)), [&"almendron_start", &"hit_big"] as Array[StringName])
	assert_eq(_struck(&"raft", CrossingBeat.create(5.0, K.DEBRIS, 0, CrossingBeat.SARGASSUM)), [&"launch_raft"] as Array[StringName], "a mat strikes nothing")


func test_a_leak_is_one_knock_then_runs_until_it_is_plugged() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(5.0, K.DEBRIS, 1), CrossingBeat.create(8.0, K.DEBRIS, 1)])
	_listen(crossing)
	_ride(crossing, 5.2)
	assert_eq(ear.ids(), [&"launch_raft", &"hit_palos", &"leak_spurt"] as Array[StringName])
	assert_almost_eq(float(ear.levels[&"leak_run"]), TUNING.leak_level, 0.001)
	assert_gt(float(ear.pans[&"leak_run"]), 0.0, "from the east half, where the hole is")
	_ride(crossing, 7.0)
	assert_eq(ear.ids().count(&"hit_palos"), 2)
	assert_eq(ear.ids().count(&"raft_hit"), 0, "what a leak drains is no hit")
	assert_almost_eq(float(ear.levels[&"leak_run"]), TUNING.leak_level + TUNING.leak_more, 0.001, "two holes")
	var body := crossing.body_of(1)
	for i: int in 2:
		body.global_position = crossing.leak_position(crossing.leaks.list[0])
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		_ride(crossing, 2.2)
		body.intent = MoveIntent.new()
		_ride(crossing, 0.2)
	assert_eq(crossing.leaks.list.size(), 0)
	assert_eq(ear.ids().count(&"plug_pop"), 2)
	assert_eq(ear.levels[&"leak_run"], 0.0, "and it is quiet again")


func test_a_client_hears_a_second_of_leaks_as_no_hit() -> void:
	# A client's clock runs every frame and it holds the host's integrity once a second: three leaks' worth at once.
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	for i: int in 3:
		crossing.leaks.open(0, false, 3)
	_listen(crossing)
	ear.shots.clear()
	for second: int in 3:
		for frame: int in 60:
			crossing.elapsed_s += 1.0 / 60.0
			sounds.step(1.0 / 60.0)
		crossing.integrity.value -= 1.5
		sounds.step(1.0 / 60.0)
	assert_eq(ear.ids(), [] as Array[StringName])
	crossing.integrity.value -= 3.0
	sounds.step(0.1)
	assert_eq(ear.ids(), [&"raft_hit"] as Array[StringName], "and a small hit is a hit")


func test_sticks_that_open_the_first_leak_after_a_calm_are_a_hit() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	_listen(crossing)
	for frame: int in 300:
		crossing.elapsed_s += 0.1
		sounds.step(0.1)
	ear.shots.clear()
	crossing.leaks.open(0, false, 3)
	crossing.integrity.value -= 6.0
	sounds.step(0.1)
	assert_true(ear.ids().has(&"raft_hit"), "the calm owes nothing: %s" % [ear.ids()])


func test_it_comes_apart_floats_again_and_is_mended() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	_listen(crossing)
	ear.shots.clear()
	crossing.hit_vessel(100.0)
	_ride(crossing, 0.2)
	assert_eq(ear.ids(), [&"raft_break"] as Array[StringName], "one crash: everybody's splash is in it")
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	var body := crossing.body_of(1)
	body.inventory.add(crossing.tuning.refloat_item, crossing.tuning.refloat_count)
	assert_true(crossing.refloat_by(1))
	sounds.step(0.1)
	assert_eq(ear.ids().back(), &"raft_refloat")
	crossing.bring_aboard(1)
	sounds.step(0.1)
	assert_eq(ear.ids().back(), &"climb_aboard")
	crossing.integrity.repair(10.0)
	sounds.step(0.1)
	assert_eq(ear.ids().back(), &"lash_plank")


# palabra-de-balsero: La Vieja dives, she does not come apart.
func test_solo_the_turtle_dives_with_a_splash() -> void:
	var crossing := CrossingRig.make(self, &"turtle", 1, 80.0, 60.0)
	_listen(crossing)
	ear.shots.clear()
	crossing.hit_vessel(100.0)
	_ride(crossing, 0.2)
	assert_true(crossing.vessel_of(1).broken)
	assert_true(ear.ids().has(&"big_splash"))
	assert_false(ear.ids().has(&"raft_break"))


# a-su-tiempo: the weed that lets go and the water that closes over a wreck, as their drawings tell it.
func test_the_weed_lets_go_and_the_wreck_goes_under_when_they_are_seen_to() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	_listen(crossing)
	ear.shots.clear()
	var weed := crossing.get_node(^"Weed") as CrossingWeed
	var wreck := crossing.get_node(^"Wreck") as CrossingWreck
	weed.loosened.emit(crossing.deck_center())
	assert_eq(ear.ids(), [&"weed_off"] as Array[StringName])
	wreck.went_under.emit(crossing.deck_center())
	assert_eq(ear.ids(), [&"weed_off", &"wreck_under"] as Array[StringName], "each once")
	assert_almost_eq(float(ear.shots[1][2]), 0.0, 0.2, "from under one's feet")
	sounds.step(0.1)
	ear.shots.clear()
	sounds.session = null
	weed.loosened.emit(crossing.deck_center())
	assert_eq(ear.ids(), [] as Array[StringName], "nobody rides it any more")


func test_the_rider_falls_in_climbs_back_and_ties_themselves_down() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	_listen(crossing)
	ear.shots.clear()
	crossing.throw_in(1)
	# 2026-12-27, change cuando-toca-el-agua: the splash is heard as they reach the water. No figure is stepped here, so it
	# comes by itself splash_late_s after, and they climb back when they are in it.
	for i: int in 8:
		sounds.step(0.1)
	crossing.bring_aboard(1)
	sounds.step(0.1)
	crossing.tie(1)
	sounds.step(0.1)
	crossing.untie(1)
	sounds.step(0.1)
	sounds.step(0.1)
	assert_eq(ear.ids(), [&"fall_in", &"climb_aboard", &"rope_tie", &"rope_slack"] as Array[StringName])


func test_each_stroke_is_heard_from_its_side() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	_listen(crossing)
	var body := crossing.body_of(1)
	var look := body.get_node(^"Look") as PlayerLook
	look.set_process(false)
	var deck := crossing.deck_rect()
	for side: int in [CrossingSteer.EAST, CrossingSteer.WEST]:
		body.global_position = Vector2(deck.end.x - 6.0 if side == CrossingSteer.EAST else deck.position.x + 6.0, deck.get_center().y)
		ear.shots.clear()
		CrossingRig.hold(crossing, body, 0.3)
		for i: int in 40:
			look.step(0.05)
		assert_eq(ear.ids().count(&"paddle_dip"), ear.shots.size(), "nothing but strokes")
		assert_between(ear.shots.size(), 2, 3, "one a stroke, not one a frame, in 2 s")
		for shot: Array in ear.shots:
			assert_eq(signf(float(shot[2])), float(side), "from the side they paddle on")
		CrossingRig.release(crossing, body)
	ear.shots.clear()
	for i: int in 40:
		look.step(0.05)
	assert_eq(ear.shots.size(), 0, "hands off the paddle")


func test_a_boat_has_a_motor_until_it_lands() -> void:
	var crossing := CrossingRig.make(self, &"esperanza_ii", 1, 200.0, 20.0)
	_listen(crossing)
	assert_eq(ear.ids(), [&"motor_catch"] as Array[StringName])
	_ride(crossing, 5.0)
	assert_eq(float(ear.levels[&"lancha_motor"]), 1.0)
	_ride(crossing, 16.0)
	assert_true(crossing.finished)
	assert_eq(float(ear.levels[&"lancha_motor"]), 0.0, "ashore")


func test_whoever_carries_you_is_heard_now_and_then() -> void:
	for route_id: StringName in [&"dolphins", &"turtle", &"bote_remos"]:
		ear.shots.clear()
		var crossing := CrossingRig.make(self, route_id, 1, 80.0, 60.0)
		_listen(crossing)
		var voice: PlaceVoice = crossing.route.ride_voice
		_ride(crossing, 40.0)
		var times: int = ear.ids().count(voice.sound_id)
		assert_between(times, floori(40.0 / voice.gap_max_s) - 1, ceili(40.0 / voice.gap_min_s) + 1, "%s: %s" % [route_id, voice.sound_id])
		sounds.free()


func test_every_route_leaves_with_a_sound_and_has_one_for_its_deck() -> void:
	var bank: SoundBank = ear.bank
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		assert_not_null(bank.entry(route.launch_sound_id), "%s leaves in silence" % id)
		assert_not_null(bank.entry(route.deck_step_id), "%s's deck" % id)
		assert_not_null(bank.entry(route.paddle_sound_id), "%s's paddle" % id)


func test_steps_aboard_are_on_planks_and_on_the_cars_tin() -> void:
	for pair: Array in [[&"raft", &"step_wood"], [&"almendron", &"step_steel"]]:
		ear.shots.clear()
		var crossing := CrossingRig.make(self, pair[0], 1, 200.0, 60.0)
		var cues := PatrolCues.new()
		cues.audio = ear
		add_child_autofree(cues)
		cues.set_process(false)
		cues.bind(crossing.session(), 1)
		var body := crossing.body_of(1)
		body.movement_state = MovementStep.Move.WALK
		for i: int in 6:
			body.global_position.x += 8.0 if i % 2 == 0 else -8.0
			cues.step(0.1)
		assert_gt(ear.shots.size(), 0)
		assert_eq(ear.ids().count(pair[1]), ear.shots.size(), "%s: %s" % [pair[0], ear.ids()])
		cues.free()


func test_listening_changes_nothing() -> void:
	var ends: Array[Array] = []
	for listened: bool in [false, true]:
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 40.0, [CrossingBeat.create(5.0, K.DEBRIS, 1), CrossingBeat.create(12.0, K.ROCK), CrossingBeat.create(20.0, K.SQUALL)])
		if listened:
			_listen(crossing)
			_ride(crossing, 30.0)
		else:
			CrossingRig.run(crossing, 30.0)
		var body := crossing.body_of(1)
		ends.append([crossing.integrity.value, crossing.elapsed_s, crossing.steer.position, crossing.rider_state(1), body.global_position - crossing.origin, body.meters.energy, crossing.leaks.list.size()])
	assert_eq(ends[0], ends[1])

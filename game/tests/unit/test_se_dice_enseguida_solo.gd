extends GutTest
## crossing "Crossing play state on every peer", offline with exactly 1 player: whatever changes on a crossing goes
## out to whoever watches it on that very step, and with nothing new it goes out once a second and no more. Alone
## nobody is listening, so this looks at when the next word is due: each one sent starts a new second.

const ROCK := CrossingBeat.Kind.ROCK
const DEBRIS := CrossingBeat.Kind.DEBRIS
const FLOTSAM := CrossingBeat.Kind.FLOTSAM
const SHARK := CrossingBeat.Kind.SHARK_PASS
const NEVER_S: float = 500.0

var tuning: CrossingTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	FixtureRoutes.put_in()
	tuning = CrossingTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	FixtureRoutes.take_out()


func _raft(beats: Array[RefCounted] = [], fitted: Array[StringName] = []) -> Crossing:
	return CrossingRig.make(self, &"raft", 1, 90.0, 120.0, beats, fitted)


func _board() -> Crossing:
	return CrossingRig.make(self, &"test_board", 1, 0.0, 120.0)


# Whether the step after `act` tells the others, on a crossing that had nothing to tell.
func _told(crossing: Crossing, act: Callable) -> bool:
	CrossingRig.run(crossing, 0.2)
	crossing._resync_left_s = NEVER_S
	CrossingRig.run(crossing, 0.1)
	assert_gt(crossing._resync_left_s, NEVER_S - 1.0, "nothing new, nothing said")
	act.call()
	CrossingRig.run(crossing, 0.1)
	return crossing._resync_left_s < NEVER_S - 1.0


func _plank(at_s: float) -> CrossingBeat:
	return CrossingBeat.create(at_s, FLOTSAM, 9, tuning.flotsam_items.find(CrossingTuning.PLANK_ID))


func test_with_nothing_new_it_is_said_once_a_second() -> void:
	var crossing := _raft()
	CrossingRig.run(crossing, 0.2)
	var words: int = 0
	var left_s: float = crossing._resync_left_s
	for step: int in 50:
		CrossingRig.run(crossing, 0.1)
		if crossing._resync_left_s > left_s:
			words += 1
		left_s = crossing._resync_left_s
	assert_between(words, 4, 5, "five seconds, a word in each")


func test_what_the_raft_goes_through() -> void:
	var crossing := _raft()
	assert_true(_told(crossing, func() -> void: crossing.hit_vessel(5.0)), "a hit")
	assert_true(_told(crossing, func() -> void: crossing.hit_every_vessel(5.0)), "a squall")
	assert_true(_told(crossing, func() -> void: crossing.hole_vessel(CrossingBeat.create(50.0, DEBRIS))), "a leak")
	assert_true(_told(crossing, func() -> void: crossing.touch()), "the sail")
	assert_true(_told(crossing, func() -> void: crossing.integrity.hit(500.0)), "and its end")


func test_what_a_board_goes_through() -> void:
	var crossing := _board()
	assert_true(_told(crossing, func() -> void: crossing.hit_vessel(5.0)), "a hit")
	assert_true(_told(crossing, func() -> void: crossing.boards[1].hit(500.0)), "and its end")


func test_what_the_rider_does() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(6.0, SHARK, 0, 1), _plank(60.0)]
	var crossing := _raft(beats)
	assert_true(_told(crossing, func() -> void: crossing.tie(1)), "ties down")
	assert_true(_told(crossing, func() -> void: crossing.untie(1)), "unties")
	assert_true(_told(crossing, func() -> void: crossing.tangle_in(CrossingBeat.create(50.0, DEBRIS, 0, 1))), "pulls a fish from the weed")
	assert_true(_told(crossing, func() -> void: assert_true(crossing.take_flotsam(1, 1))), "takes a plank")
	CrossingRig.run(crossing, 6.0 - tuning.shark_lead_s - crossing.elapsed_s + 0.2)
	assert_eq(crossing.fins.size(), 1)
	assert_true(_told(crossing, func() -> void: assert_true(crossing.shoo_shark(0))), "shoos the shark")


func test_the_paddle_is_said_once_and_so_is_letting_go() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	var paddles: Array[RescuePoint] = crossing._paddles
	body.global_position = paddles[0].global_position
	assert_true(_told(crossing, func() -> void: paddles[0].interacted.emit(body)), "takes the paddle")
	assert_eq(crossing.steer.paddlers.get(1, 0), paddles[0].side)
	assert_false(_told(crossing, func() -> void: paddles[0].interacted.emit(body)), "the same side again is no news")
	body.global_position = paddles[1].global_position
	assert_true(_told(crossing, func() -> void: paddles[1].interacted.emit(body)), "the other side is")
	assert_true(_told(crossing, func() -> void: crossing.stop_paddling(1)), "and so is letting go")
	assert_false(crossing.steer.paddlers.has(1))
	assert_false(_told(crossing, func() -> void: crossing.stop_paddling(1)), "nobody at the paddle, nothing to say")


func test_a_plug_is_said() -> void:
	var crossing := _raft()
	crossing.hole_vessel(CrossingBeat.create(50.0, DEBRIS))
	var id: int = crossing.leaks.list[0]["id"]
	var point: RescuePoint = crossing._plug_points[id]
	assert_true(_told(crossing, func() -> void: point.interacted.emit(crossing.body_of(1))))
	assert_true(crossing.leaks.list.is_empty())
	assert_true(crossing._plug_points.is_empty(), "and its point goes with it")


func test_a_raft_that_floats_again_is_said() -> void:
	var crossing := _raft()
	crossing.integrity.hit(500.0)
	crossing.body_of(1).inventory.add(tuning.refloat_item, tuning.refloat_count)
	assert_true(_told(crossing, func() -> void: assert_true(crossing.refloat_by(1))))


# What a step finds out by itself: `ready_s` before the moment, quiet; the step that crosses it, said.
func _said_at(crossing: Crossing, at_s: float) -> bool:
	CrossingRig.run(crossing, at_s - crossing.elapsed_s - 0.2)
	crossing._resync_left_s = NEVER_S
	CrossingRig.run(crossing, 0.1)
	assert_gt(crossing._resync_left_s, NEVER_S - 1.0, "quiet until then")
	CrossingRig.run(crossing, 0.3)
	return crossing._resync_left_s < NEVER_S - 1.0


func test_a_fin_is_said_as_it_comes() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, SHARK, 0, 1)]
	var crossing := _raft(beats)
	assert_true(_said_at(crossing, 20.0 - tuning.shark_lead_s))
	assert_eq(crossing.fins.size(), 1)


func test_the_watch_and_what_it_calls_are_said() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(40.0, ROCK)]
	var crossing := _raft(beats)
	crossing.body_of(1).global_position = crossing.bow_spot(1)
	assert_true(_said_at(crossing, tuning.vigia_stand_s), "who stands watch")
	assert_eq(crossing.lookout, 1)
	assert_true(_said_at(crossing, 40.0 - tuning.hazard_lead_s - tuning.vigia_lead_s), "the rock they see before its time")
	assert_true(crossing.warned_early(0))


func test_the_wood_of_whoever_is_in_the_water_is_said() -> void:
	var crossing := _raft()
	crossing.integrity.hit(500.0)
	assert_true(_told(crossing, func() -> void: crossing.body_of(1).inventory.add(tuning.refloat_item, 1)))
	assert_eq(crossing.wood_shared, 1)


func test_why_the_vessel_drifts_is_said() -> void:
	var crossing := CrossingRig.make(self, &"gulf_stream", 1, 90.0, 120.0)
	var was: CrossingDrift.Mode = crossing.drift.mode
	assert_true(_told(crossing, func() -> void: crossing.drift.fixed = true))
	assert_ne(crossing.drift.mode, was)


func test_where_the_raft_goes_is_sent_while_it_moves_and_no_more() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 0.3)
	crossing._resync_left_s = NEVER_S
	body.global_position = crossing._paddles[1].global_position
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	crossing.steer.start(1, crossing._paddles[1].side)
	var sent: int = 0
	var was: float = crossing._steer_sent
	for step: int in 40:
		crossing.advance(0.025)
		if crossing._steer_sent != was:
			sent += 1
		was = crossing._steer_sent
	assert_ne(crossing.steer.position, 0.0)
	assert_almost_eq(crossing._steer_sent, crossing.steer.position, 0.2, "the others have it where it is")
	assert_between(sent, 7, 11, "one second of it: a word each STEER_SEND_S, not one a step")

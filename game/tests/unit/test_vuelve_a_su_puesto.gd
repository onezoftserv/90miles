extends GutTest
## coop-reconnect with crossing and coop-hands: a rider who drops at sea and comes back is at the job they had. The
## paddle they hold goes on pulling, the watch at the bow stays theirs, the quick hands of whoever has just bailed stay
## quick, and their own board's leak is still theirs to plug. Offline: peer 2 comes back as peer 9. (Solo nobody comes
## back: the first test has the same paddle with 1 player.)

const K := CrossingBeat.Kind
const FIRST_PEER: int = 2
const REJOINED: int = 9


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	FixtureRoutes.take_out()
	WeatherManager.stop()
	NetManager.leave()


func _comes_back(crossing: Crossing) -> void:
	(crossing.get_parent() as CoopSession)._rebind_body(FIRST_PEER, REJOINED)


# `body` holds the paddle on the east side.
func _takes_the_paddle(crossing: Crossing, body: PlayerBody) -> void:
	var deck := crossing.deck_rect()
	body.global_position = Vector2(deck.end.x - Crossing.PADDLE_INSET_PX, deck.get_center().y)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)


func test_solo_a_held_paddle_goes_on_pulling() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	_takes_the_paddle(crossing, crossing.body_of(1))
	CrossingRig.run(crossing, 1.0)
	var before: float = crossing.steer.position
	assert_gt(before, 1.0)
	CrossingRig.run(crossing, 1.0)
	assert_gt(crossing.steer.position, before + 1.0)


func test_the_paddle_they_hold_goes_on_pulling() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	_takes_the_paddle(crossing, crossing.body_of(FIRST_PEER))
	CrossingRig.run(crossing, 1.0)
	var before: float = crossing.steer.position
	assert_gt(before, 1.0)
	_comes_back(crossing)
	assert_eq(crossing.steer.paddlers.keys(), [REJOINED], "one paddler, under the new peer")
	CrossingRig.run(crossing, 1.0)
	assert_gt(crossing.steer.position, before + 1.0, "the raft still goes their way")
	crossing.body_of(REJOINED).intent = MoveIntent.new()
	CrossingRig.run(crossing, 1.0)
	assert_true(crossing.steer.paddlers.is_empty(), "and it ends as they let go")


func test_the_watch_stays_theirs() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0)
	crossing.body_of(FIRST_PEER).global_position = crossing.bow_spot(FIRST_PEER)
	CrossingRig.run(crossing, 2.2)
	assert_eq(crossing.lookout, FIRST_PEER)
	# A friend comes to stand beside them: the watch is of whoever had it first.
	crossing.body_of(1).global_position = crossing.bow_spot(1)
	CrossingRig.run(crossing, 2.5)
	assert_eq(crossing.lookout, FIRST_PEER)
	_comes_back(crossing)
	CrossingRig.run(crossing, 0.2)
	assert_eq(crossing.lookout, REJOINED)


func test_quick_hands_stay_quick() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, [CrossingBeat.create(5.0, K.DEBRIS, 1)])
	var body := crossing.body_of(FIRST_PEER)
	CrossingRig.run(crossing, 6.0)
	body.global_position = crossing.leak_position(crossing.leaks.list[0])
	CrossingRig.hold(crossing, body, 2.1)
	CrossingRig.release(crossing, body)
	assert_true(crossing.is_bailing(FIRST_PEER))
	_comes_back(crossing)
	assert_true(crossing.is_bailing(REJOINED), "their next plug is quick too")
	assert_false(crossing.is_bailing(FIRST_PEER), "and nothing is left under the old peer")
	assert_false(crossing.is_bailing(1))


func test_the_leak_of_their_board_is_still_theirs() -> void:
	FixtureRoutes.put_in()
	var crossing := CrossingRig.make(self, &"test_board", 2, 60.0, 60.0)
	CrossingRig.run(crossing, 1.0)
	var id: int = crossing.leaks.open(FIRST_PEER, true, crossing.tuning.max_leaks)
	crossing._sync_plug_points()
	_comes_back(crossing)
	assert_eq(crossing.leaks.count_on(REJOINED), 1)
	var body := crossing.body_of(REJOINED)
	body.global_position = crossing.leak_position(crossing.leaks.get_leak(id))
	CrossingRig.hold(crossing, body, 2.1)
	CrossingRig.release(crossing, body)
	assert_eq(crossing.leaks.count_on(REJOINED), 0, "plugged by its rider")

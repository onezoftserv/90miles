extends GutTest
## crossing "The raft's ropes" (jalen-parejo): with exactly 1 player, offline, unless a test says more.

const K := CrossingBeat.Kind


var tuning: RopesTuning = RopesTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _raft(players: int = 1, beats: Array[RefCounted] = []) -> Crossing:
	return CrossingRig.make(self, &"raft", players, 100.0, 90.0, beats)


# The rider `peer` walks to rope `index` and holds interact there.
func _take(crossing: Crossing, peer: int, index: int) -> void:
	var body := crossing.body_of(peer)
	body.global_position = crossing.ropes.spot_of(crossing, index)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	crossing.ropes.pull(crossing, peer, index)


func test_solo_a_rope_comes_tight_in_eight_seconds() -> void:
	var crossing := _raft()
	assert_eq(crossing.ropes.tight_count(), 0, "slack when it leaves the island")
	_take(crossing, 1, 0)
	CrossingRig.run(crossing, tuning.alone_s - 0.3)
	assert_eq(crossing.ropes.tight_count(), 0)
	CrossingRig.run(crossing, 0.5)
	assert_eq(crossing.ropes.tight_count(), 1)
	assert_false(crossing.ropes.hands.has(1), "and their hands are free")
	assert_eq(Fechorias.of(crossing.body_of(1)).count(Fechorias.Deed.ROPED), 1, "and it counts for a nickname")


func test_solo_what_was_pulled_stays_pulled() -> void:
	var crossing := _raft()
	_take(crossing, 1, 0)
	CrossingRig.run(crossing, tuning.alone_s * 0.5)
	crossing.body_of(1).intent = MoveIntent.new()
	CrossingRig.run(crossing, 5.0)
	assert_almost_eq(crossing.ropes.pulled[0], 0.5, 0.03)
	assert_eq(Fechorias.of(crossing.body_of(1)).count(Fechorias.Deed.ROPED), 0, "half a rope is no rope")


func test_two_on_one_rope_pull_much_faster() -> void:
	var crossing := _raft(2)
	for peer: int in crossing.peers():
		_take(crossing, peer, 0)
	CrossingRig.run(crossing, tuning.together_s + 0.2)
	assert_true(crossing.ropes.is_tight(0))


func test_solo_a_tight_rope_takes_its_share_of_a_squall_once() -> void:
	var crossing := _raft(1, [CrossingBeat.create(12.0, K.SQUALL)])
	_take(crossing, 1, 0)
	CrossingRig.run(crossing, tuning.alone_s + 0.5)
	crossing.body_of(1).intent = MoveIntent.new()
	crossing.tie(1)
	CrossingRig.run(crossing, 4.5)
	assert_almost_eq(crossing.integrity.value, 100.0 - crossing.tuning.squall_hit * (1.0 - tuning.hold_share), 0.01)
	assert_eq(crossing.ropes.tight_count(), 0, "it is slack again")
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.held_es[0])
	crossing.hit_vessel(10.0)
	assert_almost_eq(crossing.integrity.value, 90.0 - crossing.tuning.squall_hit * (1.0 - tuning.hold_share), 0.01)


func test_four_tight_ropes_take_four_shares() -> void:
	var crossing := _raft(4)
	crossing.ropes.pulled.fill(1.0)
	crossing.hit_vessel(20.0)
	assert_almost_eq(crossing.integrity.value, 100.0 - 20.0 * (1.0 - 4.0 * tuning.hold_share), 0.01)


func test_solo_slack_ropes_change_nothing() -> void:
	var crossing := _raft()
	crossing.ropes.pulled.fill(0.9)
	crossing.hit_vessel(30.0)
	assert_eq(crossing.integrity.value, 70.0)
	assert_eq(crossing.ropes.held, 0)
	assert_almost_eq(crossing.ropes.pulled[0], 0.9, 0.001, "and what was pulled is kept")


func test_solo_a_tied_rider_or_one_who_walks_off_does_not_pull() -> void:
	var crossing := _raft()
	_take(crossing, 1, 3)
	crossing.tie(1)
	CrossingRig.run(crossing, 1.0)
	assert_false(crossing.ropes.hands.has(1))
	crossing.untie(1)
	_take(crossing, 1, 3)
	crossing.body_of(1).global_position = crossing.ropes.spot_of(crossing, 0)
	CrossingRig.run(crossing, 0.2)
	assert_false(crossing.ropes.hands.has(1))


func test_solo_the_press_at_a_corner_takes_the_rope_and_at_the_side_the_paddle() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	var points: Array[RopePoint] = []
	var paddles: Array[RescuePoint] = []
	for child: Node in crossing.get_children():
		if child is RopePoint:
			points.append(child)
		elif child is RescuePoint and (child as RescuePoint).kind == RescuePoint.Kind.PADDLE:
			paddles.append(child)
	assert_eq(points.size(), 4)
	for point: RopePoint in points:
		body.global_position = point.global_position
		assert_true(point.usable_by(body))
		for paddle: RescuePoint in paddles:
			assert_gt(body.global_position.distance_to(paddle.global_position), 8.0)
	for paddle: RescuePoint in paddles:
		for point: RopePoint in points:
			assert_gt(paddle.global_position.distance_to(point.global_position), 8.0)


func test_a_board_has_no_ropes() -> void:
	FixtureRoutes.put_in()
	var crossing := CrossingRig.make(self, &"test_board", 1, 0.0, 30.0)
	assert_false(crossing.ropes.any_slack(crossing))
	CrossingRig.run(crossing, 0.2)
	crossing.hit_vessel(5.0)
	assert_eq(crossing.ropes.held, 0)
	FixtureRoutes.take_out()


func test_a_broken_raft_has_no_tight_rope() -> void:
	var crossing := _raft(2)
	crossing.ropes.pulled.fill(1.0)
	crossing.hit_vessel(1000.0)
	assert_true(crossing.integrity.broken)
	assert_eq(crossing.ropes.tight_count(), 0)


func test_the_state_travels_and_bad_data_changes_nothing() -> void:
	var host := _raft(2)
	host.ropes.pulled[1] = 0.5
	host.ropes.pulled[2] = 1.0
	host.ropes.hands[host.peers()[1]] = 1
	var other := _raft(2)
	other.ropes.read(host.ropes.to_array(), other)
	assert_eq(other.ropes.to_array(), host.ropes.to_array())
	for bad: Variant in [null, [], [[1.0], {}, 0, -1.0], [[0.0, 0.0, 0.0, NAN], {}, 0, -1.0], [[0.0, 0.0, 0.0, 0.0], {99: 1}, 0, -1.0], [[0.0, 0.0, 0.0, 0.0], {1: 7}, 0, -1.0], [[0.0, 0.0, 0.0, 0.0], {}, -3, -1.0]]:
		other.ropes.read(bad, other)
		assert_eq(other.ropes.to_array(), host.ropes.to_array(), str(bad))


func test_the_lines_are_paired() -> void:
	assert_gt(tuning.held_es.size(), 2)
	assert_eq(tuning.held_es.size(), tuning.held_en.size())

extends GutTest
## sin-brincos, coop-networking "What the host moves is drawn by the host's clock": a dog that runs, drawn
## on a client from states that come over a line with delay, jitter and losses. And "What stands still
## costs little": how often it is sent.

const TILE: float = 16.0
const FRAME_S: float = 1.0 / 60.0
const EVERY_S: float = 0.05
## A dog at 5 tiles a second.
const PACE: float = 5.0 * TILE

var clock: HostClock
var motion: NetMotion


func before_each() -> void:
	clock = HostClock.new()
	motion = NetMotion.new()


# Draws `seconds` of a thing that is at `path.call(host_s)`, its states `late.call(i)` s on the way (NAN:
# lost), a frame at a time from host time 0; each frame's place.
func _play(seconds: float, path: Callable, late: Callable) -> PackedVector2Array:
	var coming: Array[Array] = []
	for i: int in roundi(seconds / EVERY_S):
		var took_s: float = late.call(i)
		if not is_nan(took_s):
			coming.append([i * EVERY_S + took_s, i * EVERY_S])
	coming.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var drawn: PackedVector2Array = []
	for frame: int in roundi(seconds / FRAME_S):
		var now: float = frame * FRAME_S
		while not coming.is_empty() and float(coming[0][0]) <= now:
			var state: Array = coming.pop_front()
			clock.hear(1, state[1], now)
			motion.take(state[1], path.call(state[1]))
		drawn.append(motion.drawn(clock, now, Vector2.ZERO))
	return drawn


func _biggest_step(drawn: PackedVector2Array, from_frame: int = 60) -> float:
	var most: float = 0.0
	for i: int in range(from_frame + 1, drawn.size()):
		most = maxf(most, drawn[i].distance_to(drawn[i - 1]))
	return most


func _smallest_step(drawn: PackedVector2Array, from_frame: int = 60) -> float:
	var least: float = INF
	for i: int in range(from_frame + 1, drawn.size()):
		least = minf(least, drawn[i].distance_to(drawn[i - 1]))
	return least


func _straight(host_s: float) -> Vector2:
	return Vector2(PACE * host_s, 0.0)


func test_it_runs_evenly_on_a_good_line() -> void:
	var drawn := _play(6.0, _straight, func(_i: int) -> float: return 0.03)
	assert_almost_eq(_biggest_step(drawn), PACE * FRAME_S, 0.05)
	assert_almost_eq(_smallest_step(drawn), PACE * FRAME_S, 0.05)


func test_it_runs_evenly_on_a_phone() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 4
	var drawn := _play(20.0, _straight, func(_i: int) -> float:
		return NAN if dice.randf() < 0.02 else dice.randf_range(0.0, 0.06) + 0.03)
	var even: float = PACE * FRAME_S
	assert_lt(_biggest_step(drawn, 300), even * 1.5, "no jump: a step is %.2f px" % even)
	assert_gt(_smallest_step(drawn, 300), even * 0.5, "and no stop")


func test_two_lost_in_a_row_do_not_stop_it() -> void:
	var drawn := _play(6.0, _straight, func(i: int) -> float: return NAN if i in [80, 81] else 0.03)
	assert_almost_eq(_biggest_step(drawn), PACE * FRAME_S, 0.1)
	assert_almost_eq(_smallest_step(drawn), PACE * FRAME_S, 0.1)


func test_a_turn_it_did_not_hear_of_is_set_right_in_a_few_frames() -> void:
	# It turns back at 4 s, and the three states after that are lost.
	var there_and_back := func(host_s: float) -> Vector2:
		return Vector2(PACE * (host_s if host_s < 4.0 else 8.0 - host_s), 0.0)
	var drawn := _play(6.0, there_and_back, func(i: int) -> float: return NAN if i in [81, 82, 83] else 0.03)
	assert_lt(_biggest_step(drawn), 5.0, "set right over some frames, not in one")
	var last: int = drawn.size() - 1
	assert_almost_eq(drawn[last].x, there_and_back.call(last * FRAME_S - 0.03 - clock.delay_s()).x, 1.5, "and it is where it should be")


func test_a_landing_is_seen_at_once() -> void:
	var landing := func(host_s: float) -> Vector2:
		return Vector2(10.0, 0.0) if host_s < 3.0 else Vector2(500.0, 200.0)
	var drawn := _play(4.0, landing, func(_i: int) -> float: return 0.03)
	for at: Vector2 in drawn.slice(60):
		assert_true(at == Vector2(10.0, 0.0) or at == Vector2(500.0, 200.0), "nowhere in between: %s" % at)


func test_after_the_host_stood_still_it_goes_on_from_where_it_was_drawn() -> void:
	# The host's steps stand still for 3 s after 2 s: its states come 3 s later from then on.
	var drawn := _play(8.0, _straight, func(i: int) -> float: return 0.03 if i < 40 else 3.03)
	assert_lt(_biggest_step(drawn), 6.0, "no throw forth nor back")


func test_it_goes_from_where_something_else_had_it() -> void:
	_play(2.0, _straight, func(_i: int) -> float: return 0.03)
	var from := Vector2(motion.drawn(clock, 2.0, Vector2.ZERO).x + 12.0, 6.0)
	motion.settle_from(clock, 2.0, from)
	assert_almost_eq(motion.drawn(clock, 2.0, Vector2.ZERO).distance_to(from), 0.0, 0.01, "not at once")
	assert_lt(absf(motion.drawn(clock, 2.5, Vector2.ZERO).y), 0.1, "and then on its way")


func test_without_a_clock_it_stands_at_its_newest_state() -> void:
	motion.take(3.0, Vector2(5.0, 6.0))
	assert_eq(motion.drawn(clock, 50.0, Vector2.ZERO), Vector2(5.0, 6.0))
	assert_eq(NetMotion.new().drawn(clock, 50.0, Vector2(1.0, 2.0)), Vector2(1.0, 2.0), "and with no state, where it is")


func test_another_hosts_time_starts_a_new_path() -> void:
	motion.take(500.0, Vector2(5.0, 6.0))
	motion.take(2.0, Vector2(50.0, 60.0))
	assert_eq(motion.states.size(), 1)
	assert_eq(motion.drawn(clock, 1.0, Vector2.ZERO), Vector2(50.0, 60.0))


# --- how often it is sent ----------------------------------------------------------------

func test_what_moves_is_sent_twenty_times_a_second_and_what_rests_twice() -> void:
	var pace := SyncPace.new()
	assert_eq(pace.step([Vector2.ZERO, 0], FRAME_S), SyncPace.FAST_S, "a new one")
	for i: int in 60:
		assert_eq(pace.step([Vector2(i + 1.0, 0.0), 0], FRAME_S), SyncPace.FAST_S)
	for i: int in ceili(SyncPace.REST_S / FRAME_S) + 1:
		pace.step([Vector2(60.0, 0.0), 0], FRAME_S)
	assert_eq(pace.step([Vector2(60.0, 0.0), 0], FRAME_S), SyncPace.SLOW_S)
	assert_eq(pace.step([Vector2(60.0, 0.0), 1], FRAME_S), SyncPace.FAST_S, "a change is said at once")


func test_the_end_of_a_walk_is_said_several_times() -> void:
	assert_gte(SyncPace.REST_S / SyncPace.FAST_S, 6.0, "so losing a few in a row does not leave it a step short")

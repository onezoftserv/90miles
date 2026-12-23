extends GutTest
## sin-brincos, coop-networking "What the host moves is drawn by the host's clock": a client's idea of
## the host's time, fed by hand with states that come the way a line brings them.

const EVERY_S: float = 0.05
const FRAME_S: float = 1.0 / 60.0
const DAYANA: int = 7
const PAPO: int = 9

var clock: HostClock


func before_each() -> void:
	clock = HostClock.new()


# A state every 0.05 s from `from_s` on for `seconds`, each `late.call(index)` seconds after the host
# sent it (NAN: lost). Peer's and host's times start 100 s apart.
func _hear(from_s: float, seconds: float, late: Callable, source: int = DAYANA) -> void:
	for i: int in roundi(seconds / EVERY_S):
		var took_s: float = late.call(i)
		if not is_nan(took_s):
			clock.hear(source, from_s + i * EVERY_S, 100.0 + from_s + i * EVERY_S + took_s)


func test_before_the_first_state_there_is_no_time() -> void:
	assert_false(clock.known())
	assert_true(is_nan(clock.drawn_s(5.0)))


func test_a_steady_line_is_drawn_as_little_behind_as_can_be() -> void:
	_hear(0.0, 5.0, func(_i: int) -> float: return 0.04)
	assert_almost_eq(clock.quickest_s(), 100.04, 0.0001)
	assert_almost_eq(clock.delay_s(), HostClock.DELAY_MIN_S, 0.0001)
	assert_almost_eq(clock.drawn_s(105.0), 5.0 - 0.04 - 0.075, 0.0001)


func test_the_length_of_the_line_alone_does_not_change_the_delay() -> void:
	_hear(0.0, 5.0, func(_i: int) -> float: return 0.4)
	assert_almost_eq(clock.delay_s(), HostClock.DELAY_MIN_S, 0.0001)


func test_an_uneven_line_is_drawn_farther_behind_and_no_farther_than_it_needs() -> void:
	# Every other state comes 0.08 s late: the drawing needs 0.05 + 0.08 s to have it in hand.
	_hear(0.0, 12.0, func(i: int) -> float: return 0.12 if i % 2 == 0 else 0.04)
	assert_almost_eq(clock.delay_s(), 0.13, 0.002)


func test_a_line_that_loses_many_is_drawn_farther_behind() -> void:
	_hear(0.0, 12.0, func(i: int) -> float: return NAN if i % 3 == 1 else 0.04)
	assert_almost_eq(clock.delay_s(), 0.1, 0.002, "one lost: the next one comes 0.1 s after the last")
	_hear(12.0, 12.0, func(i: int) -> float: return NAN if i % 4 in [1, 2] else 0.04)
	assert_almost_eq(clock.delay_s(), 0.15, 0.002, "two in a row: 0.15 s")


func test_a_few_losses_do_not_move_it() -> void:
	_hear(0.0, 20.0, func(i: int) -> float: return NAN if i % 20 in [3, 4] else 0.04)
	assert_almost_eq(clock.delay_s(), HostClock.DELAY_MIN_S, 0.0001)


func test_the_worst_line_is_drawn_no_more_than_the_most_behind() -> void:
	_hear(0.0, 12.0, func(i: int) -> float: return 0.5 if i % 2 == 0 else 0.04)
	assert_almost_eq(clock.delay_s(), HostClock.DELAY_MAX_S, 0.0001)


func test_two_teammates_states_are_each_measured_against_their_own() -> void:
	for i: int in 200:
		clock.hear(DAYANA, i * EVERY_S, 100.0 + i * EVERY_S + (0.12 if i % 2 == 0 else 0.04))
		clock.hear(PAPO, i * EVERY_S + 0.025, 100.025 + i * EVERY_S + (0.12 if i % 2 == 0 else 0.04))
	assert_almost_eq(clock.delay_s(), 0.13, 0.002, "not the 0.025 s between one's state and the other's")


func test_the_drawn_time_never_stops_nor_runs_while_the_delay_grows() -> void:
	_hear(0.0, 5.0, func(_i: int) -> float: return 0.04)
	var last: float = clock.drawn_s(105.0)
	var now: float = 105.0
	for i: int in 240:
		now += FRAME_S
		if i % 3 == 0:
			clock.hear(DAYANA, now - 100.0 - 0.04, now + (0.08 if i % 2 == 0 else 0.0))
		var drawn: float = clock.drawn_s(now)
		assert_between(drawn - last, FRAME_S * (1.0 - HostClock.SLEW) - 0.0001, FRAME_S * (1.0 + HostClock.SLEW) + 0.0001, "frame %d" % i)
		last = drawn
	assert_gt(clock.delay_s(), 0.1)


func test_asked_twice_in_a_frame_it_says_the_same() -> void:
	_hear(0.0, 1.0, func(_i: int) -> float: return 0.04)
	assert_eq(clock.drawn_s(101.0), clock.drawn_s(101.0))


func test_a_host_that_stood_still_starts_the_time_again() -> void:
	_hear(0.0, 5.0, func(i: int) -> float: return 0.12 if i % 2 == 0 else 0.04)
	var delay: float = clock.delay_s()
	# Its steps stood still for 3 s: the next state is of the step after the last one, 3 s later.
	_hear(5.0, 1.0, func(_i: int) -> float: return 3.04)
	assert_almost_eq(clock.quickest_s(), 103.04, 0.0001)
	assert_almost_eq(clock.drawn_s(109.0), 109.0 - 103.04 - clock.delay_s(), 0.0001)
	assert_almost_eq(clock.delay_s(), delay, 0.03, "what it knew of the line stays")


func test_a_line_that_held_everything_back_is_drawn_as_before_once_it_lets_go() -> void:
	_hear(0.0, 10.0, func(_i: int) -> float: return 0.04)
	# Nothing comes for a second and a half (or this game stood still), and then all of it at once.
	for i: int in 30:
		clock.hear(DAYANA, 10.0 + i * EVERY_S, 100.0 + 11.5 + 0.04)
	assert_almost_eq(clock.quickest_s(), 100.09, 0.0001, "the last of them came as quickly as any")
	_hear(11.5, 0.5, func(_i: int) -> float: return 0.04)
	assert_almost_eq(clock.delay_s(), HostClock.DELAY_MIN_S, 0.0001, "an even line is drawn as an even line, not seconds later")


func test_a_line_that_gets_longer_is_taken_as_it_is_now() -> void:
	_hear(0.0, 5.0, func(_i: int) -> float: return 0.04)
	_hear(5.0, 15.0, func(_i: int) -> float: return 0.24)
	assert_almost_eq(clock.quickest_s(), 100.24, 0.0001)
	assert_almost_eq(clock.delay_s(), HostClock.DELAY_MIN_S, 0.0001)


func test_a_repeated_or_older_state_changes_nothing() -> void:
	_hear(0.0, 1.0, func(_i: int) -> float: return 0.04)
	var quickest: float = clock.quickest_s()
	clock.hear(DAYANA, 0.5, 100.52)
	clock.hear(DAYANA, NAN, 101.0)
	assert_eq(clock.quickest_s(), quickest)


func test_the_hosts_steps_are_the_engines() -> void:
	assert_eq(HostClock.step_now(), Engine.get_physics_frames())
	assert_almost_eq(HostClock.seconds(90), 1.5, 0.0001)

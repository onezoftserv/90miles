extends GutTest
## coop-networking "Host authority" and "What the host moves is drawn by the host's clock": between
## two host states it is drawn between them, past the newest it carries on for a moment, and a landing
## is a jump.

const TILE: float = 16.0

var interp: SnapshotInterpolator


func before_each() -> void:
	interp = SnapshotInterpolator.new()


func test_teammate_drawn_between_host_states() -> void:
	interp.push(0.0, Vector2(0.0, 0.0))
	interp.push(0.05, Vector2(1.0 * TILE, 0.0))
	var drawn := interp.sample(0.025)
	assert_almost_eq(drawn.x / TILE, 0.5, 0.0001)
	assert_almost_eq(drawn.y, 0.0, 0.0001)


func test_before_the_first_state_it_holds_the_first() -> void:
	interp.push(1.0, Vector2(10.0, 0.0))
	interp.push(1.05, Vector2(20.0, 0.0))
	assert_eq(interp.sample(0.5), Vector2(10.0, 0.0))


func test_past_the_newest_state_it_carries_on_for_a_moment_and_holds() -> void:
	interp.push(1.0, Vector2(10.0, 0.0))
	interp.push(1.05, Vector2(13.0, 0.0))
	assert_almost_eq(interp.sample(1.10).x, 16.0, 0.0001, "on along its way: 3 px every 0.05 s")
	assert_almost_eq(interp.sample(1.15).x, 19.0, 0.0001)
	assert_almost_eq(interp.sample(3.0).x, 22.0, 0.0001, "three states of it, then it waits for the host")


func test_what_had_stopped_does_not_carry_on() -> void:
	interp.push(1.0, Vector2(10.0, 0.0))
	interp.push(1.05, Vector2(13.0, 0.0))
	interp.push(1.10, Vector2(13.0, 0.0))
	assert_eq(interp.sample(1.18), Vector2(13.0, 0.0))


func test_two_states_far_apart_in_time_say_nothing_of_its_pace() -> void:
	interp.push(1.0, Vector2(10.0, 0.0))
	interp.push(1.5, Vector2(30.0, 0.0))
	assert_eq(interp.sample(1.55), Vector2(30.0, 0.0))


func test_a_landing_is_a_jump_and_not_a_glide() -> void:
	interp.push(1.0, Vector2(10.0, 0.0))
	interp.push(1.05, Vector2(400.0, 0.0))
	assert_eq(interp.sample(1.04), Vector2(10.0, 0.0), "still where it was")
	assert_eq(interp.sample(1.05), Vector2(400.0, 0.0), "and then where it landed")
	assert_eq(interp.sample(1.10), Vector2(400.0, 0.0), "a jump is no pace to carry on at")


func test_a_long_silence_walked_through_is_no_jump() -> void:
	interp.push(1.0, Vector2(0.0, 0.0))
	interp.push(2.0, Vector2(64.0, 0.0))
	assert_almost_eq(interp.sample(1.5).x, 32.0, 0.0001, "4 tiles in a second is a walk")


func test_picks_the_bracketing_pair_among_several() -> void:
	interp.push(0.0, Vector2(0.0, 0.0))
	interp.push(0.05, Vector2(16.0, 0.0))
	interp.push(0.10, Vector2(16.0, 32.0))
	var drawn := interp.sample(0.075)
	assert_almost_eq(drawn.x, 16.0, 0.0001)
	assert_almost_eq(drawn.y, 16.0, 0.0001)


func test_a_state_older_than_the_newest_is_ignored() -> void:
	interp.push(0.0, Vector2(0.0, 0.0))
	interp.push(0.10, Vector2(10.0, 0.0))
	interp.push(0.05, Vector2(99.0, 0.0))
	assert_eq(interp.size(), 2)
	assert_almost_eq(interp.sample(0.05).x, 5.0, 0.0001)


func test_keeps_at_most_max_states() -> void:
	for i: int in SnapshotInterpolator.MAX_STATES + 5:
		interp.push(float(i) * 0.05, Vector2(float(i), 0.0))
	assert_eq(interp.size(), SnapshotInterpolator.MAX_STATES)


func test_empty_returns_the_fallback() -> void:
	assert_true(interp.is_empty())
	assert_eq(interp.sample(1.0, Vector2(3.0, 4.0)), Vector2(3.0, 4.0))
	assert_eq(interp.newest_s(), -INF)


func test_a_place_or_a_time_that_is_no_number_is_ignored() -> void:
	interp.push(NAN, Vector2.ONE)
	interp.push(1.0, Vector2(NAN, 0.0))
	assert_true(interp.is_empty())


func test_clear_forgets_every_state() -> void:
	interp.push(0.0, Vector2.ONE)
	interp.clear()
	assert_true(interp.is_empty())

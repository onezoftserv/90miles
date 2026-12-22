extends GutTest
## la-travesia "The journey": the run's stops, miles and acts read from journey.tres.


func after_each() -> void:
	Journey.use(null)


func test_the_shipped_journey_is_six_islands_to_ninety_miles() -> void:
	assert_eq(Journey.island_count(), 6)
	assert_eq(Journey.total_miles(), 90)
	assert_eq(Journey.island_id(1), &"sandbar")
	assert_eq(Journey.island_id(2), &"coast_cay")
	assert_eq(Journey.island_id(3), &"reef_traps")
	assert_eq(Journey.island_id(7), &"")


func test_miles_rise_and_the_last_leg_is_the_longest() -> void:
	var last: int = -1
	var longest: int = 0
	for index: int in range(1, Journey.island_count() + 1):
		assert_gt(Journey.mile_at(index), last, "island %d" % index)
		last = Journey.mile_at(index)
		if index < Journey.island_count():
			longest = maxi(longest, Journey.leg_miles(index))
	assert_lt(last, Journey.total_miles())
	assert_gt(Journey.leg_miles(Journey.island_count()), longest)
	assert_eq(Journey.mile_at(Journey.island_count() + 1), 90)


func test_next_island_ends_after_the_last() -> void:
	assert_eq(Journey.next_island(1), &"coast_cay")
	assert_eq(Journey.next_island(5), &"final_sandbar", "las-noventa-millas: the final bar")
	assert_eq(Journey.next_island(6), &"")
	assert_true(Journey.is_last(6))
	assert_false(Journey.is_last(5))


func test_mile_between_interpolates_a_crossing() -> void:
	assert_eq(Journey.mile_between(1, 0.0), 0)
	assert_eq(Journey.mile_between(1, 1.0), 6)
	assert_eq(Journey.mile_between(6, 0.5), 80)


func test_stage_ramps_from_the_third_island() -> void:
	assert_eq(Journey.stage(1), 0)
	assert_eq(Journey.stage(2), 0)
	assert_eq(Journey.stage(3), 1)
	assert_eq(Journey.stage(6), 4)


func test_acts() -> void:
	assert_eq(Journey.act(1), 0)
	assert_eq(Journey.act(2), 0)
	assert_eq(Journey.act(3), 1)
	assert_eq(Journey.act(5), 1)
	assert_eq(Journey.act(6), 2)
	assert_eq(Journey.act_name(2), "La corriente")
	assert_eq(Journey.act_name(1, true), "The cays")

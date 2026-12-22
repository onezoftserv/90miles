extends GutTest
## MeterOverTime: a change spread evenly over time on one meter. SurvivalMeters' own tests play it
## through; here are its sums. No players involved.

const M := DataEnums.Meter


func test_it_is_taken_evenly() -> void:
	var change := MeterOverTime.new(M.THIRST, -30.0, 120.0)
	assert_eq(change.meter, M.THIRST)
	assert_almost_eq(change.take(4.0), -1.0, 0.0001)
	assert_almost_eq(change.take(60.0), -15.0, 0.0001)
	assert_almost_eq(change.left(), -14.0, 0.0001)
	assert_false(change.finished())


func test_it_never_goes_past_its_end() -> void:
	var change := MeterOverTime.new(M.HEALTH, 20.0, 10.0)
	change.take(8.0)
	assert_almost_eq(change.take(8.0), 4.0, 0.0001, "only the 2 s left")
	assert_true(change.finished())
	assert_eq(change.left(), 0.0)
	assert_eq(change.take(8.0), 0.0)


func test_the_steps_add_up_to_the_total() -> void:
	var change := MeterOverTime.new(M.HEALTH, -20.0, 3.0)
	var total: float = 0.0
	for i: int in 100:
		total += change.take(0.07)
	assert_almost_eq(total, -20.0, 0.0001)


func test_it_keeps_the_cause_it_was_given() -> void:
	assert_eq(MeterOverTime.new(M.HEALTH, -1.0, 1.0).cause, &"")
	assert_eq(MeterOverTime.new(M.HEALTH, -1.0, 1.0, DeathCause.LIGHTNING).cause, DeathCause.LIGHTNING)

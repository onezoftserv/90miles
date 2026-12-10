extends GutTest
## la-travesia, ui-shell "Trend marks on the meters": MeterTrend reads a meter's recent rate from the
## values a HUD already holds, with thresholds taken from the survival tuning. Pure logic, no session:
## the same on a solo player's HUD and on a client's.

const M := DataEnums.Meter
const MARK := MeterTrend.Mark
const FRAME_S: float = 1.0 / 30.0


func _tuning() -> SurvivalTuning:
	return load("res://resources/survival_tuning.tres") as SurvivalTuning


# Feeds `trend` a value moving at `per_s` for `seconds`, from `start`.
func _run(trend: MeterTrend, start: float, per_s: float, seconds: float) -> float:
	var value: float = start
	trend.observe(value, 0.0)
	for i: int in int(seconds / FRAME_S):
		value += per_s * FRAME_S
		trend.observe(value, FRAME_S)
	return value


func test_a_steady_meter_shows_nothing() -> void:
	var trend := MeterTrend.for_meter(M.THIRST, _tuning())
	_run(trend, 80.0, 0.0, 5.0)
	assert_eq(trend.mark(), MARK.NONE)
	assert_almost_eq(trend.rate(), 0.0, 0.0001)


func test_thirst_steps_at_the_resting_and_the_sun_rates() -> void:
	var tuning := _tuning()
	var night := MeterTrend.for_meter(M.THIRST, tuning)
	_run(night, 80.0, -tuning.thirst_per_s * tuning.thirst_night_factor, 5.0)
	assert_eq(night.mark(), MARK.NONE, "slower than resting (the night): no mark")
	var resting := MeterTrend.for_meter(M.THIRST, tuning)
	_run(resting, 80.0, -tuning.thirst_per_s, 5.0)
	assert_eq(resting.mark(), MARK.DOWN, "the resting drain: one arrow")
	var sun := MeterTrend.for_meter(M.THIRST, tuning)
	_run(sun, 80.0, -tuning.thirst_per_s * tuning.thirst_sun_factor, 5.0)
	assert_eq(sun.mark(), MARK.DOWN_FAST, "in the sun: two")
	var swim := MeterTrend.for_meter(M.THIRST, tuning)
	_run(swim, 80.0, -tuning.thirst_per_s * tuning.thirst_swim_factor, 5.0)
	assert_eq(swim.mark(), MARK.DOWN_FAST, "swimming: two")


func test_hunger_and_health_take_their_own_rates() -> void:
	var tuning := _tuning()
	var hunger := MeterTrend.for_meter(M.HUNGER, tuning)
	_run(hunger, 80.0, -tuning.hunger_per_s, 5.0)
	assert_eq(hunger.mark(), MARK.DOWN)
	var working := MeterTrend.for_meter(M.HUNGER, tuning)
	_run(working, 80.0, -tuning.hunger_per_s * tuning.hunger_work_factor, 5.0)
	assert_eq(working.mark(), MARK.DOWN_FAST)
	var bleeding := MeterTrend.for_meter(M.HEALTH, tuning)
	_run(bleeding, 80.0, -tuning.bleeding_health_per_s, 5.0)
	assert_eq(bleeding.mark(), MARK.DOWN, "a bleed: one arrow")
	var dry := MeterTrend.for_meter(M.HEALTH, tuning)
	_run(dry, 80.0, -tuning.dry_health_per_s, 5.0)
	assert_eq(dry.mark(), MARK.DOWN_FAST, "dying of thirst: two")


func test_a_rise_points_up_and_a_drink_points_up_for_the_window() -> void:
	var tuning := _tuning()
	var trend := MeterTrend.for_meter(M.THIRST, tuning)
	var value: float = _run(trend, 40.0, -tuning.thirst_per_s, 4.0)
	assert_eq(trend.mark(), MARK.DOWN)
	trend.observe(value + 30.0, FRAME_S)
	assert_eq(trend.mark(), MARK.UP, "a drink at once")
	_run(trend, value + 30.0, -tuning.thirst_per_s, MeterTrend.WINDOW_S + 0.5)
	assert_eq(trend.mark(), MARK.DOWN, "and the drain again once the drink leaves the window")


func test_heat_points_up_while_it_rises_and_never_twice() -> void:
	var tuning := _tuning()
	var rising := MeterTrend.for_meter(M.HEAT, tuning)
	_run(rising, 0.0, tuning.heat_rise_per_s, 5.0)
	assert_eq(rising.mark(), MARK.UP)
	assert_true(rising.rising())
	var cooling := MeterTrend.for_meter(M.HEAT, tuning)
	_run(cooling, 60.0, -tuning.heat_fall_per_s * 4.0, 5.0)
	assert_eq(cooling.mark(), MARK.DOWN, "cooling is one arrow however fast")


func test_too_little_history_and_a_reset_say_nothing() -> void:
	var trend := MeterTrend.for_meter(M.THIRST, _tuning())
	trend.observe(80.0, 0.0)
	trend.observe(60.0, 0.1)
	assert_eq(trend.mark(), MARK.NONE, "0.1 s is not a trend")
	_run(trend, 60.0, -1.0, 3.0)
	assert_eq(trend.mark(), MARK.DOWN_FAST)
	trend.reset()
	trend.observe(10.0, FRAME_S)
	assert_eq(trend.mark(), MARK.NONE, "a rebind starts over")


func test_a_client_reading_synced_steps_gets_the_same_mark() -> void:
	# A client's value moves in steps, several frames apart; the window smooths them.
	var tuning := _tuning()
	var trend := MeterTrend.for_meter(M.THIRST, tuning)
	var value: float = 80.0
	trend.observe(value, 0.0)
	for step: int in 20:
		value -= tuning.thirst_per_s * tuning.thirst_sun_factor * 0.25
		for frame: int in 15:
			trend.observe(value, 0.25 / 15.0)
	assert_eq(trend.mark(), MARK.DOWN_FAST)

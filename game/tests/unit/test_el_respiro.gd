extends GutTest
## el-respiro (survival-meters "Catching your breath"): hands off the controls for 5 s starts a
## breather that gives energy back at 0.5 a second up to 25; effort starts the wait again; it runs
## standing or floating, never swimming, crafting, on a crossing, down or captive. The meter cases
## step SurvivalMeters by hand with a MeterContext; the last ones use the real body of exactly
## 1 player, offline (no hosting, no port, no second peer).

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const STEP_S: float = 0.1

var meters: SurvivalMeters
var tuning: SurvivalTuning


func before_each() -> void:
	meters = SurvivalMeters.new()
	add_child_autofree(meters)
	tuning = meters.tuning
	# Night in shade: no heat, and the drains that do not matter here stay small.
	meters.energy = 0.0


func after_each() -> void:
	NetManager.leave()


func _still() -> MeterContext:
	var context := MeterContext.new()
	context.phase = DataEnums.DayPhase.NIGHT
	context.shaded = true
	context.still = true
	return context


func _run(seconds: float, context: MeterContext) -> void:
	for i: int in roundi(seconds / STEP_S):
		meters.tick(STEP_S, context)


func test_the_shipped_numbers() -> void:
	assert_eq(tuning.breather_delay_s, 5.0)
	assert_eq(tuning.breather_energy_per_s, 0.5)
	assert_eq(tuning.breather_energy_cap, 25.0)


func test_nothing_for_the_wait_then_half_a_point_a_second() -> void:
	_run(4.9, _still())
	assert_eq(meters.energy, 0.0, "the wait")
	assert_false(meters.breathing())
	_run(20.1, _still())
	assert_almost_eq(meters.energy, 10.0, 0.11)
	assert_true(meters.breathing())


func test_it_stops_at_the_cap() -> void:
	meters.energy = 24.0
	_run(60.0, _still())
	assert_almost_eq(meters.energy, 25.0, 0.0001)
	assert_false(meters.breathing(), "nothing more to give")


func test_it_never_lowers_energy_above_the_cap() -> void:
	meters.energy = 60.0
	_run(60.0, _still())
	assert_eq(meters.energy, 60.0)


func test_effort_starts_the_wait_again() -> void:
	_run(4.0, _still())
	var moving := _still()
	moving.still = false
	_run(0.1, moving)
	_run(4.0, _still())
	assert_eq(meters.energy, 0.0)


func test_energy_spent_starts_the_wait_again() -> void:
	meters.energy = 5.0
	_run(4.0, _still())
	meters.spend_energy(1.0)
	_run(4.0, _still())
	assert_almost_eq(meters.energy, 4.0, 0.0001)


func test_a_float_counts_and_a_swim_does_not() -> void:
	var floating := _still()
	floating.in_water = true
	_run(15.0, floating)
	assert_almost_eq(meters.energy, 5.0, 0.11, "floating")
	meters.energy = 0.0
	# float-breather: a stroke is a move direction (not `still`); the swim state alone is a float.
	var swimming := _still()
	swimming.in_water = true
	swimming.swimming = true
	swimming.still = false
	_run(30.0, swimming)
	assert_eq(meters.energy, 0.0, "swimming")


func test_not_on_a_crossing_and_not_while_crafting() -> void:
	var riding := _still()
	riding.at_sea = true
	_run(30.0, riding)
	assert_eq(meters.energy, 0.0, "at sea")
	var crafting := _still()
	crafting.crafting = true
	_run(30.0, crafting)
	assert_eq(meters.energy, 0.0, "crafting")


func test_a_starving_player_still_gets_the_breather() -> void:
	meters.hunger = 0.0
	_run(120.0, _still())
	assert_almost_eq(meters.energy, 25.0, 0.0001)


func test_a_tuning_without_the_rule_gives_nothing() -> void:
	meters.tuning = tuning.duplicate() as SurvivalTuning
	meters.tuning.breather_delay_s = 0.0
	_run(60.0, _still())
	assert_eq(meters.energy, 0.0)
	assert_false(meters.breathing())


# The real body, 1 player, offline.
func _solo_body() -> PlayerBody:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	session.climate.phase = DataEnums.DayPhase.NIGHT
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	return body


func test_solo_a_player_with_no_strength_stands_still_and_walks_again() -> void:
	var body: PlayerBody = await _solo_body()
	body.meters.energy = 0.0
	body.intent = MoveIntent.new()
	assert_true(body._meter_context().still, "hands off")
	for i: int in 250:
		body._tick_meters(STEP_S)
	assert_almost_eq(body.meters.energy, 10.0, 0.11, "5 s of wait, 20 s of breath")


func test_solo_a_direction_or_a_held_interact_is_not_still() -> void:
	var body: PlayerBody = await _solo_body()
	body.intent = MoveIntent.create(Vector2.RIGHT)
	assert_false(body._meter_context().still, "walking")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_false(body._meter_context().still, "working")
	body.intent = MoveIntent.new()
	body.captive = true
	assert_false(body._meter_context().still, "captive")
	body.captive = false
	body.rest_state = 1
	assert_false(body._meter_context().still, "a siesta has its own rate")


# float-breather: the real body in deep water, moved by the real movement step. Energy above 0 puts a
# body in the water in its swim state even with hands off, which must not end the breather.
# la-orilla: a body that ran dry in the water is winded: it gets its breath back at the winded rate
# (1.5 a second) and its strokes are ignored until it reaches the breather's cap.
func test_solo_a_float_gets_its_breath_back_on_the_real_body() -> void:
	var body: PlayerBody = await _solo_body()
	(body.terrain as GridTerrain).fill_rect(Rect2i(-50, -50, 100, 100), DataEnums.Terrain.DEEP)
	body.meters.energy = 0.0
	body.intent = MoveIntent.new()
	for i: int in 150:
		body.advance(STEP_S)
		body._tick_meters(STEP_S)
	assert_almost_eq(body.meters.energy, 15.0, 0.2, "5 s of wait, 10 s of breath afloat, winded")
	body.intent = MoveIntent.create(Vector2.RIGHT)
	for i: int in 10:
		body.advance(STEP_S)
		body._tick_meters(STEP_S)
	assert_true(body.meters.breathing(), "winded: a stroke does not end it")
	for i: int in 80:
		body.advance(STEP_S)
		body._tick_meters(STEP_S)
	assert_false(body.winded, "breath back at the cap")
	assert_lt(body.meters.energy, 25.0, "and the next strokes cost energy")

extends GutTest
## la-travesia "The sea stops paying" and "The ramp" (crossing): the flotsam table's coconut and plank
## weights, and a crossing's length, beat weights and shark chance by Journey.stage. Every roll here
## is for exactly 1 rider.

const K := CrossingBeat.Kind
const COAST := DataEnums.DistanceBand.COAST

var tuning: CrossingTuning
var route: RouteData


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = CrossingTuning.standard()
	route = GameState.content.get_entry(&"routes", &"raft") as RouteData


func after_each() -> void:
	WeatherManager.stop()


func _roll(seed_value: int, stage: int, final: bool = false) -> CrossingPlan:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return CrossingPlan.roll(route, COAST, WeatherManager.sky, rng, tuning, 1, stage, final)


func _count(plan: CrossingPlan, kind: CrossingBeat.Kind) -> int:
	var found: int = 0
	for item: RefCounted in plan.events:
		if (item as CrossingBeat).kind == kind:
			found += 1
	return found


func test_the_sea_stops_paying() -> void:
	var weights: Dictionary[StringName, float] = {}
	for i: int in tuning.flotsam_items.size():
		weights[tuning.flotsam_items[i]] = tuning.flotsam_weights[i]
	assert_eq(weights[&"coco"], 1.0, "a coconut drifts by a third as often (was 3)")
	assert_eq(weights[CrossingTuning.PLANK_ID], 0.5, "a plank a quarter as often (was 2)")
	assert_eq(weights[&"driftwood"], 3.0, "the rest is as it was")
	assert_eq(weights[&"rope"], 2.0)


func test_the_weights_and_the_shark_step_with_the_stage() -> void:
	var flotsam: Array[float] = [0.68, 0.62, 0.56, 0.50, 0.44]
	var rock: Array[float] = [0.12, 0.15, 0.18, 0.21, 0.24]
	var debris: Array[float] = [0.20, 0.23, 0.26, 0.29, 0.32]
	var shark: Array[float] = [0.5, 0.6, 0.7, 0.8, 0.9]
	for stage: int in 5:
		assert_almost_eq(tuning.beat_weight(K.FLOTSAM, COAST, stage), flotsam[stage], 0.0001, "flotsam at stage %d" % stage)
		assert_almost_eq(tuning.beat_weight(K.ROCK, COAST, stage), rock[stage], 0.0001, "rock at stage %d" % stage)
		assert_almost_eq(tuning.beat_weight(K.DEBRIS, COAST, stage), debris[stage], 0.0001, "debris at stage %d" % stage)
		assert_almost_eq(tuning.shark_chance_at(COAST, stage), shark[stage], 0.0001, "shark at stage %d" % stage)
	assert_eq(tuning.shark_chance_at(COAST, 9), 1.0, "never past 1")
	assert_eq(tuning.beat_weight(K.FLOTSAM, COAST, 40), 0.0, "never below 0")
	assert_eq(tuning.beat_weight(K.FLOTSAM, COAST), 0.68, "no stage is stage 0")


func test_the_length_grows_8_s_a_stage_up_to_120() -> void:
	assert_eq(tuning.length_at(75.0, 0), 75.0)
	assert_eq(tuning.length_at(75.0, 1), 83.0)
	assert_eq(tuning.length_at(75.0, 4), 107.0)
	assert_eq(tuning.length_at(90.0, 4), 120.0, "122 is held to the spec's 120")
	assert_eq(tuning.length_at(61.0, 4, true, 90.0), 120.0, "the final crossing runs the top")
	assert_eq(tuning.length_at(61.0, 0, true, 90.0), 90.0, "a journey with no ramp still ends on the route's longest")


func test_stage_0_rolls_the_same_plan_as_before() -> void:
	for seed_value: int in range(1, 6):
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var before := CrossingPlan.roll(route, COAST, WeatherManager.sky, rng, tuning)
		assert_eq(_roll(seed_value, 0).to_array(), before.to_array(), "seed %d" % seed_value)


func test_a_solo_crossing_gets_longer_and_meaner_by_stage() -> void:
	var flotsam: Array[int] = [0, 0]
	var hazards: Array[int] = [0, 0]
	var sharks: Array[int] = [0, 0]
	for seed_value: int in range(1, 201):
		var early := _roll(seed_value, 0)
		var late := _roll(seed_value, 4)
		assert_between(early.length_s, 60.0, 90.0, "stage 0 keeps the route's 60–90 s")
		assert_between(late.length_s, 92.0, 120.0, "stage 4 is 32 s longer, inside 120")
		var plans: Array[CrossingPlan] = [early, late]
		for i: int in 2:
			flotsam[i] += _count(plans[i], K.FLOTSAM)
			# The reef line's two rocks close every crossing; they are not rolled beats.
			hazards[i] += _count(plans[i], K.ROCK) + _count(plans[i], K.DEBRIS) - 2
			sharks[i] += _count(plans[i], K.SHARK_PASS)
	assert_gt(hazards[1], hazards[0] * 2, "more than twice the rocks and debris over 200 crossings (%d, %d)" % [hazards[0], hazards[1]])
	assert_gt(sharks[1], sharks[0] + 40, "0.9 against 0.5 over 200 crossings (%d, %d)" % [sharks[0], sharks[1]])
	assert_lt(float(flotsam[1]) / float(flotsam[1] + hazards[1]), float(flotsam[0]) / float(flotsam[0] + hazards[0]) - 0.15, "a smaller share of the beats is flotsam")


func test_the_final_crossing_is_120_s_for_one_rider() -> void:
	for seed_value: int in range(1, 21):
		assert_eq(_roll(seed_value, 4, true).length_s, 120.0, "seed %d" % seed_value)

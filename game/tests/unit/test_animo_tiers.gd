extends GutTest
## animo-tiers, survival-meters "Ánimo tiers", "The lowest tier wears you out" and "Forced visions":
## the tiers' data and hysteresis, the hundío tier's energy drain and its floor, and the visions the
## mushroom's dose, rum's second swig and sunstroke force at any Ánimo. Plain meters, ticked by hand.

const STEP_S: float = 0.5
const HALLUCINATING := DataEnums.Status.HALLUCINATING

var tuning: AnimoTuning
var meters: SurvivalMeters
var rest: MeterContext


func before_each() -> void:
	tuning = AnimoTuning.load_default()
	meters = SurvivalMeters.new()
	add_child_autofree(meters)
	rest = MeterContext.new()


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		meters.tick(STEP_S, rest)


func test_three_tiers_from_rest_down_each_with_a_gap() -> void:
	var ids: Array[String] = []
	for tier: AnimoTier in tuning.tiers:
		ids.append(String(tier.id))
	assert_eq(ids, ["entero", "bajon", "hundio"])
	for index: int in range(1, tuning.tiers.size()):
		var tier: AnimoTier = tuning.tiers[index]
		assert_gte(tier.leave_at - tier.enter_below, 3.0, "%s leaves a few points above where it enters" % tier.id)
		assert_false(tier.name_es.is_empty() or tier.name_en.is_empty(), "%s is named in both languages" % tier.id)
		if index > 1:
			assert_lt(tier.leave_at, tuning.tiers[index - 1].enter_below, "%s's band sits under the tier above" % tier.id)
	assert_false(tuning.tiers[0].phantoms)
	assert_false(tuning.tiers[1].phantoms)
	assert_true(tuning.tiers[2].phantoms, "only the lowest tier sees things")


# One number in two files, kept equal here: the phantoms' tier starts where survival_tuning says.
func test_the_lowest_tier_starts_at_hallucinate_below() -> void:
	assert_eq(tuning.tiers[2].enter_below, meters.tuning.hallucinate_below)


func test_the_tiers_shipped_numbers() -> void:
	assert_eq(tuning.tiers[1].enter_below, 50.0)
	assert_eq(tuning.tiers[1].leave_at, 55.0)
	assert_eq(tuning.tiers[2].enter_below, 20.0)
	assert_eq(tuning.tiers[2].leave_at, 25.0)
	assert_eq(tuning.forced_vision_s, 60.0)


func test_a_tier_is_entered_below_its_line_and_left_at_the_higher_one() -> void:
	assert_eq(tuning.next_tier(0, 50.0), 0, "50 is not below 50")
	assert_eq(tuning.next_tier(0, 49.9), 1)
	assert_eq(tuning.next_tier(1, 54.9), 1, "still low at 54.9")
	assert_eq(tuning.next_tier(1, 55.0), 0)
	assert_eq(tuning.next_tier(1, 19.9), 2)
	assert_eq(tuning.next_tier(2, 24.9), 2, "still sunk at 24.9")
	assert_eq(tuning.next_tier(2, 25.0), 1)
	assert_eq(tuning.next_tier(0, 5.0), 2, "a long fall crosses both")
	assert_eq(tuning.next_tier(2, 80.0), 0, "and a long rise too")


func test_morale_wobbling_on_a_line_changes_the_tier_once() -> void:
	watch_signals(meters)
	for i: int in 20:
		meters.morale = 49.0 if i % 2 == 0 else 51.0
	assert_signal_emit_count(meters, "animo_tier_changed", 1)
	assert_eq(meters.animo_tier, 1)


func test_the_tier_follows_a_replicated_morale_with_no_tick() -> void:
	meters.set_value(DataEnums.Meter.MORALE, 10.0)
	assert_eq(meters.animo_tier, 2, "a client's copy reads its tier from the synced morale")
	assert_false(meters.hallucinating, "the flag itself is the host's to derive and sync")


func test_sunk_starts_below_20_and_ends_at_25() -> void:
	meters.morale = 19.0
	_run(STEP_S)
	assert_true(meters.hallucinating)
	meters.morale = 24.0
	_run(STEP_S)
	assert_true(meters.hallucinating, "24 is inside the band")
	meters.morale = 25.0
	_run(STEP_S)
	assert_false(meters.hallucinating)
	assert_eq(meters.animo_tier, 1)


func test_the_lowest_tier_drains_energy_slowly() -> void:
	meters.morale = 10.0
	_run(10.0)
	assert_almost_eq(meters.energy, 99.0, 0.001, "0.1 per second")


func test_the_drain_stops_at_its_floor_and_never_lowers_energy_under_it() -> void:
	meters.morale = 10.0
	meters.energy = 25.5
	_run(30.0)
	assert_almost_eq(meters.energy, 25.0, 0.001)
	meters.energy = 12.0
	_run(30.0)
	assert_eq(meters.energy, 12.0, "energy already under the floor is left alone")


func test_bajon_costs_no_energy() -> void:
	meters.morale = 40.0
	_run(60.0)
	assert_eq(meters.energy, SurvivalMeters.MAX_ENERGY)
	assert_false(meters.hallucinating)


func test_forced_visions_last_60_s_at_full_animo() -> void:
	meters.force_vision()
	assert_true(meters.hallucinating, "at once, at morale 100")
	assert_true(meters.has_status(HALLUCINATING))
	_run(59.5)
	assert_true(meters.hallucinating)
	_run(0.5)
	assert_false(meters.hallucinating)
	assert_false(meters.has_status(HALLUCINATING))
	assert_eq(meters.animo_tier, 0, "the tier never moved")
	assert_eq(meters.energy, SurvivalMeters.MAX_ENERGY, "forced visions carry no energy cost")


func test_a_cure_ends_forced_visions() -> void:
	meters.force_vision()
	_run(5.0)
	meters.set_status(HALLUCINATING, false)
	_run(STEP_S)
	assert_false(meters.hallucinating)
	assert_eq(meters.vision_left_s, 0.0)


func test_a_longer_vision_is_not_cut_short_by_a_shorter_one() -> void:
	meters.force_vision(120.0)
	meters.force_vision(60.0)
	assert_eq(meters.vision_left_s, 120.0)


func test_sunstroke_starts_visions_once() -> void:
	var sun := MeterContext.new()
	sun.phase = DataEnums.DayPhase.DAY
	sun.midday = true
	meters.heat = 99.9
	meters.tick(STEP_S, sun)
	assert_true(meters.sunstroke)
	assert_true(meters.hallucinating)
	assert_almost_eq(meters.vision_left_s, 60.0, 0.001, "started this tick")
	_run(30.0)
	assert_true(meters.sunstroke, "still above 60 heat")
	assert_almost_eq(meters.vision_left_s, 30.0, 0.001, "sunstroke going on does not start them again")
	_run(30.0)
	assert_false(meters.hallucinating)


func test_one_dose_of_two_does_nothing_and_the_second_in_time_does() -> void:
	assert_false(meters.take_vision_dose(2, 60.0))
	assert_false(meters.hallucinating)
	_run(100.0)
	assert_true(meters.take_vision_dose(2, 60.0))
	assert_true(meters.hallucinating)


func test_a_dose_is_forgotten_after_the_window() -> void:
	meters.take_vision_dose(2, 60.0)
	_run(tuning.dose_window_s)
	assert_false(meters.take_vision_dose(2, 60.0), "120 s later it is the first dose again")
	assert_false(meters.hallucinating)


func test_the_dead_see_nothing() -> void:
	meters.dead = true
	meters.force_vision()
	assert_false(meters.hallucinating)
	assert_false(meters.take_vision_dose(1, 60.0))

extends GutTest
## survival-meters with exactly 1 player, offline: rules of the body that a change could have broken with no test the
## wiser. What runs for a time ends when its time is up; what a night in the bed or a second life wipes is all of it;
## and each wound, drain and dose counts only what is its own.

const M := DataEnums.Meter
const S := DataEnums.Status
const STEP_S: float = 0.1

var meters: SurvivalMeters
var here: MeterContext


func before_each() -> void:
	meters = _a_body()
	# Ashore in the shade by day, with nothing going on.
	here = MeterContext.new()
	here.phase = DataEnums.DayPhase.DAY
	here.shaded = true


func _a_body(tuning: SurvivalTuning = null) -> SurvivalMeters:
	var body := SurvivalMeters.new()
	body.solo = true
	if tuning != null:
		body.tuning = tuning
	add_child_autofree(body)
	return body


func _go_by(seconds: float) -> void:
	for step: int in roundi(seconds / STEP_S):
		meters.tick(STEP_S, here)


func _thirst_in(seconds: float) -> float:
	var before: float = meters.thirst
	_go_by(seconds)
	return before - meters.thirst


# --- what runs for a time ----------------------------------------------------------------------------

func test_solo_what_comes_later_comes_once_and_in_its_own_time() -> void:
	var came: Array[EffectData] = []
	meters.effect_due.connect(func(effect: EffectData) -> void: came.append(effect))
	var late := EffectData.new()
	var soon := EffectData.new()
	meters.delay_effect(late, 2.0)
	meters.delay_effect(soon, 1.0)
	_go_by(0.8)
	assert_eq(came.size(), 0)
	_go_by(0.4)
	assert_eq(came, [soon] as Array[EffectData], "the one whose time came, though it was the second")
	_go_by(3.0)
	assert_eq(came, [soon, late] as Array[EffectData], "each of them once")


func test_solo_a_thirst_that_races_goes_back_to_its_pace() -> void:
	var usual: float = _thirst_in(2.0)
	assert_gt(usual, 0.0)
	meters.boost_drain(M.THIRST, 3.0, 2.0)
	assert_almost_eq(_thirst_in(2.0), usual * 3.0, 0.001)
	assert_almost_eq(_thirst_in(2.0), usual, 0.001)
	assert_eq(meters.boosts_now(M.THIRST).size(), 0)


func test_solo_the_sea_wets_and_the_shade_dries() -> void:
	here.in_water = true
	here.swimming = true
	_go_by(1.0)
	assert_gt(meters.wetness, 0.0, "a dry player gets wet as they swim")
	assert_true(meters.has_status(S.SOAKED))
	here.in_water = false
	here.swimming = false
	meters.set_wetness(meters.soak.dry_per_s * 0.5)
	_go_by(2.0)
	assert_eq(meters.wetness, 0.0)
	assert_false(meters.has_status(S.SOAKED))


func test_solo_the_breath_comes_after_standing_still() -> void:
	meters.energy = 5.0
	here.still = true
	_go_by(meters.tuning.breather_delay_s - 0.5)
	assert_eq(meters.energy, 5.0, "not yet")
	# One step taken, and the wait begins again.
	here.still = false
	_go_by(STEP_S)
	here.still = true
	_go_by(meters.tuning.breather_delay_s - 0.5)
	assert_eq(meters.energy, 5.0, "a step starts the wait again")
	_go_by(2.5)
	assert_almost_eq(meters.energy, 5.0 + 2.0 * meters.tuning.breather_energy_per_s, 2.0 * STEP_S)


func test_solo_the_photo_slows_what_is_lost_and_not_what_is_won() -> void:
	meters.morale = 50.0
	meters.morale_drain_factor = 0.5
	here.aura_morale_per_s = 1.0
	_go_by(2.0)
	assert_almost_eq(meters.morale, 52.0, 0.01)
	here.aura_morale_per_s = -1.0
	_go_by(2.0)
	assert_almost_eq(meters.morale, 51.0, 0.01)


# --- a body that mends -------------------------------------------------------------------------------

func test_solo_a_fed_body_mends_unless_something_still_hurts_it() -> void:
	meters.health = 50.0
	_go_by(5.0)
	assert_almost_eq(meters.health, 50.0 + 5.0 * meters.tuning.mend_health_per_s, 0.01)
	var before: float = meters.health
	# A burn that takes 1 of Salud over 10 s: nothing comes back meanwhile.
	meters.start_draining_status(S.SUNBURN, 10.0, 1.0)
	_go_by(5.0)
	assert_almost_eq(meters.health, before - 0.5, 0.01)
	assert_true(meters.wounded())
	_go_by(6.0)
	assert_false(meters.wounded(), "over with its last second")


func test_solo_with_a_grief_there_is_less_room_for_animo() -> void:
	meters.morale_ceiling = 80.0
	meters.morale = 70.0
	assert_eq(meters.room_for(M.MORALE), 10.0)


func test_solo_in_a_bed_the_bed_does_the_mending() -> void:
	meters.health = 50.0
	here.cared_for = true
	_go_by(5.0)
	assert_eq(meters.health, 50.0)


func test_solo_food_heals_nobody_on_the_ground() -> void:
	meters.health = 40.0
	meters.downed = true
	meters.heal_from_food(5.0)
	assert_eq(meters.health, 40.0)
	meters.downed = false
	meters.last_stand = true
	meters.heal_from_food(5.0)
	assert_eq(meters.health, 40.0)
	meters.last_stand = false
	meters.heal_from_food(-5.0)
	assert_eq(meters.health, 40.0, "and nothing takes health by feeding")
	meters.heal_from_food(5.0)
	assert_eq(meters.health, 45.0)


func test_solo_the_most_salud_is_the_tunings() -> void:
	var weaker := meters.tuning.duplicate() as SurvivalTuning
	weaker.max_health = 80.0
	# The body takes it as it is made, before it stands anywhere.
	var body := SurvivalMeters.new()
	body.tuning = weaker
	autofree(body)
	body._init()
	assert_eq(body.health_max, 80.0)
	assert_eq(body.health, 80.0)
	assert_eq(body.room_for(M.HEALTH), 0.0)


# --- wounds, each its own ----------------------------------------------------------------------------

func test_solo_a_second_burn_with_no_wound_keeps_the_first_ones() -> void:
	meters.start_draining_status(S.SUNBURN, 10.0, 5.0)
	var pace: float = meters.status_drain_per_s(S.SUNBURN)
	assert_almost_eq(pace, 0.5, 0.0001)
	meters.start_draining_status(S.SUNBURN, 60.0)
	assert_almost_eq(meters.status_drain_per_s(S.SUNBURN), pace, 0.0001)


func test_solo_what_is_owed_stops_at_the_floor_and_counts_only_salud() -> void:
	meters.health = 10.0
	# 12 of Salud over two minutes, but it never takes the last point.
	meters.set_status(S.BLEEDING, true)
	assert_eq(meters.health_owed, 10.0 - meters.tuning.bleeding_floor)
	meters.set_status(S.BLEEDING, false)
	assert_eq(meters.health_owed, 0.0)
	# Sea water takes thirst, not Salud.
	meters.add_over_time(M.THIRST, -20.0, 10.0)
	_go_by(STEP_S)
	assert_eq(meters.health_owed, 0.0)


func test_solo_the_bars_of_a_sting_and_a_poison() -> void:
	meters.set_status(S.STUNG, true)
	assert_eq(meters.stung_left_s, meters.tuning.stung_s)
	_go_by(1.0)
	assert_almost_eq(meters.stung_left_s, meters.tuning.stung_s - 1.0, 0.01)
	meters.start_draining_status(S.POISON, 40.0)
	assert_eq(meters.poison_span_s, 40.0)
	meters.set_status(S.POISON, false)
	assert_eq(meters.poison_span_s, 0.0, "the noni empties it")


func test_solo_only_the_sun_burns() -> void:
	meters.heat = meters.tuning.sunstroke_at
	_go_by(STEP_S)
	assert_false(meters.has_status(S.SUNBURN), "as hot, but in the shade")
	here.shaded = false
	here.midday = true
	meters.heat = meters.tuning.sunstroke_at
	_go_by(STEP_S)
	assert_true(meters.has_status(S.SUNBURN))


# --- doses, and what is had once a day ---------------------------------------------------------------

func test_solo_the_swig_after_the_visions_is_the_first_again() -> void:
	assert_false(meters.take_vision_dose(2, 5.0))
	assert_true(meters.take_vision_dose(2, 5.0))
	assert_false(meters.take_vision_dose(2, 5.0), "the third is the first of the next two")
	assert_true(meters.take_vision_dose(2, 5.0))


func test_solo_a_gain_of_yesterday_is_forgotten_and_one_of_the_run_is_not() -> void:
	meters.note_gain(1, 3)
	meters.note_gain(2, SurvivalMeters.FOR_THE_RUN)
	meters.note_gain(3, 4)
	assert_eq(meters.gains_taken, PackedInt32Array([2, SurvivalMeters.FOR_THE_RUN, 3, 4]))
	assert_false(meters.had_gain(1, 4))
	assert_true(meters.had_gain(2, 9))


# --- everything wiped --------------------------------------------------------------------------------

# Hot, seeing things, poisoned, burnt, one swig in, and with more to come.
func _in_a_bad_way() -> void:
	meters.start_draining_status(S.SUNBURN, 60.0, 6.0)
	meters.boost_drain(M.THIRST, 2.0, 60.0, DeathCause.POISON)
	meters.delay_effect(EffectData.new(), 1.0)
	meters.take_vision_dose(2)
	meters.energy = 30.0
	meters.add(M.HEAT, meters.tuning.sunstroke_at)
	assert_true(meters.sunstroke and meters.hallucinating)
	assert_gt(meters.health_owed, 0.0)


func _assert_clean(why: String) -> void:
	assert_false(meters.sunstroke, why)
	assert_false(meters.hallucinating, why)
	assert_eq(meters.health_owed, 0.0, why)
	assert_eq(meters.boosts_now(M.THIRST).size(), 0, why)
	assert_eq(meters.wounds_now().size(), 0, why)
	assert_false(meters.take_vision_dose(2), "%s: a swig is the first one" % why)
	var came: Array[int] = [0]
	meters.effect_due.connect(func(_effect: EffectData) -> void: came[0] += 1)
	_go_by(2.0)
	assert_eq(came[0], 0, why)
	# The burn is over: the next one, of the sun alone, takes nothing.
	meters.set_status(S.SUNBURN, true)
	assert_eq(meters.status_drain_per_s(S.SUNBURN), 0.0, why)
	# And what is put off from now on is itself, not something from before.
	var mine := EffectData.new()
	var next: Array[EffectData] = []
	meters.effect_due.connect(func(effect: EffectData) -> void: next.append(effect))
	meters.delay_effect(mine, 1.0)
	_go_by(1.5)
	assert_eq(next, [mine] as Array[EffectData], why)


func test_solo_a_day_in_the_bed_wipes_it_all() -> void:
	_in_a_bad_way()
	var slept: float = meters.rested
	var energy: float = meters.energy
	meters.restore_all()
	assert_almost_eq(meters.rested - slept, SurvivalMeters.MAX_ENERGY - energy, 0.001, "what the bed gave counts as rest")
	_assert_clean("after the bed")


func test_solo_whoever_comes_back_brings_nothing_of_it() -> void:
	_in_a_bad_way()
	meters.last_stand = true
	meters.downed_time_left_s = 9.0
	meters.harm(1.0, DeathCause.DROWNING)
	meters._die(DeathCause.DROWNING)
	assert_true(meters.dead)
	_go_by(1.0)
	var thirst: float = meters.thirst
	_go_by(1.0)
	assert_eq(meters.thirst, thirst, "nothing goes on in the dead")
	assert_true(meters.come_back(30.0, 40.0))
	assert_false(meters.last_stand)
	assert_eq(meters.downed_time_left_s, 0.0)
	assert_eq(meters.death_cause, &"")
	_assert_clean("after coming back")


func test_solo_up_again_the_count_is_gone() -> void:
	meters.harm(500.0, DeathCause.DROWNING)
	assert_true(meters.last_stand)
	assert_gt(meters.downed_time_left_s, 0.0)
	assert_false(meters.can_promise(10.0), "nobody promises with their last breath")
	assert_true(meters.revive())
	assert_eq(meters.downed_time_left_s, 0.0)
	meters.promise = SurvivalMeters.Promise.NONE
	assert_true(meters.make_promise(10.0, 25.0))
	assert_false(meters.make_promise(10.0, 25.0), "one promise a run")


func test_solo_a_promise_kept_leaves_no_count() -> void:
	assert_true(meters.make_promise(10.0, 25.0))
	meters.harm(500.0, DeathCause.DROWNING)
	assert_false(meters.last_stand)
	assert_eq(meters.downed_time_left_s, 0.0)
	assert_eq(meters.health, 25.0)

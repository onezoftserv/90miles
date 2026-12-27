extends GutTest
## flecha-firme (ui-shell "Trend marks on the meters", "Rows that rest hide"): an arrow does not flicker when
## the drain it stands for sits on a threshold and the frames are uneven; company, a cross and a fire lift
## Ánimo with an arrow up; the Ánimo row does not come up at 100 for a wear too slow to see, and does not go
## while the meter climbs. Pure logic and the HUD alone, one player's meters.

const M := DataEnums.Meter
const MARK := MeterTrend.Mark
const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")


# How many times the mark changes in `seconds` of `per_s`, drawn at `fps` with frames `jitter` uneven, while the
# meter itself moves in physics steps of a sixtieth.
func _changes(meter: DataEnums.Meter, per_s: float, fps: float, ends: MeterTrend.Mark, jitter: float = 0.03) -> int:
	var trend := MeterTrend.for_meter(meter, load("res://resources/survival_tuning.tres") as SurvivalTuning)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var now: float = 0.0
	var steps: int = 0
	var value: float = 80.0
	var changes: int = 0
	var last: MeterTrend.Mark = MARK.NONE
	trend.observe(value, 0.0)
	while now < 12.0:
		var frame: float = (1.0 / fps) * (1.0 + rng.randf_range(-jitter, jitter))
		now += frame
		while float(steps + 1) / 60.0 <= now:
			steps += 1
			value += per_s / 60.0
		trend.observe(value, frame)
		if now > 4.0 and trend.mark() != last:
			changes += 1
		last = trend.mark()
	assert_eq(last, ends, "%s at %s a second" % [DataEnums.Meter.find_key(meter), per_s])
	return changes


func test_a_drain_on_a_threshold_keeps_its_arrow() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	var mending: float = tuning.hunger_per_s + tuning.mend_health_per_s * tuning.heal_hunger_per_point
	for fps: float in [60.0, 75.0, 144.0]:
		assert_eq(_changes(M.ENERGY, -1.0, fps, MARK.DOWN_FAST), 0, "the raft's work at %d" % fps)
		assert_eq(_changes(M.HUNGER, -mending, fps, MARK.DOWN_FAST), 0, "a body that mends at %d" % fps)
		assert_eq(_changes(M.THIRST, -tuning.thirst_per_s * tuning.thirst_swim_factor * tuning.thirst_night_factor, fps, MARK.DOWN_FAST), 0, "a swim by night at %d" % fps)
		assert_eq(_changes(M.ENERGY, -0.1, fps, MARK.DOWN), 0, "Hundío at %d" % fps)
		# And one that falls right on what it takes to show two arrows.
		assert_eq(_changes(M.ENERGY, -MeterTrend.DEFAULT_FAST_PER_S * 1.001, fps, MARK.DOWN_FAST), 0, "on the threshold at %d" % fps)


func test_the_arrows_of_a_job_go_with_it_for_the_maestro_too() -> void:
	# He is hungrier than most at rest, close under what it takes to show two arrows.
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	var maestro := GameState.content.get_entry(&"backgrounds", &"maestro") as BackgroundData
	assert_not_null(maestro)
	var rest: float = tuning.hunger_per_s + maestro.meter_drain_per_min[M.HUNGER] / 60.0
	assert_almost_eq(rest, 0.0583, 0.0001)
	var trend := MeterTrend.for_meter(M.HUNGER, tuning)
	var value: float = 80.0
	for i: int in 300:
		value -= tuning.hunger_per_s * tuning.hunger_work_factor / 30.0
		trend.observe(value, 1.0 / 30.0)
	assert_eq(trend.mark(), MARK.DOWN_FAST, "at work")
	for i: int in 300:
		value -= rest / 30.0
		trend.observe(value, 1.0 / 30.0)
	assert_eq(trend.mark(), MARK.DOWN, "and back to his own")


# a-solas: with nobody else in the run one rests a fifth thirstier, and the Mecánico a little more yet. Measured against
# a party's rest that is close enough under two arrows to keep them for good.
func test_the_arrows_of_the_sun_go_with_it_for_whoever_is_alone_too() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	var lone_per_s: float = tuning.thirst_per_s * tuning.thirst_lone_factor
	for background_id: StringName in [&"medico", &"mecanico", &"el_recomendado"]:
		var background := GameState.content.get_entry(&"backgrounds", background_id) as BackgroundData
		var rest: float = lone_per_s + float(background.meter_drain_per_min.get(M.THIRST, 0.0)) / 60.0
		for fps: float in [5.0, 30.0, 60.0, 144.0]:
			var trend := MeterTrend.for_meter(M.THIRST, tuning)
			trend.pace_thirst(tuning, true)
			var why: String = "%s at %d" % [background_id, fps]
			var value: float = 90.0
			for i: int in int(10.0 * fps):
				value -= lone_per_s * tuning.thirst_sun_factor / fps
				trend.observe(value, 1.0 / fps)
			assert_eq(trend.mark(), MARK.DOWN_FAST, "in the sun: " + why)
			var fast: int = 0
			for i: int in int(20.0 * fps):
				value -= rest / fps
				trend.observe(value, 1.0 / fps)
				fast += int(i > int(4.0 * fps) and trend.mark() != MARK.DOWN)
			assert_eq(fast, 0, "and one arrow back at rest: " + why)


func test_what_lifts_animo_shows_that_it_does() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	for aura_id: StringName in [&"company", &"cruz", &"virgen"]:
		var trend := MeterTrend.for_meter(M.MORALE, tuning)
		var per_s: float = AnimoAuraTable.standard().aura(aura_id).morale_per_s
		var value: float = 60.0
		for i: int in 150:
			value += per_s / 30.0
			trend.observe(value, 1.0 / 30.0)
		assert_eq(trend.mark(), MARK.UP, String(aura_id))


func test_animo_stays_while_it_climbs_and_never_shows_for_a_wear_at_100() -> void:
	var hud := HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	hud.bind(meters)
	var row := hud.bar_for(M.MORALE)
	# The Pescador far from the water: half a point a minute.
	var shown: bool = false
	for i: int in 300:
		meters.morale -= 0.5 / 60.0 / 30.0
		hud.step(1.0 / 30.0)
		shown = shown or row.visible
	assert_false(shown, "too slow to be news")
	meters.morale = 78.0
	for i: int in 30:
		hud.step(1.0 / 30.0)
	assert_true(row.visible)
	for i: int in 30 * 100:
		meters.morale += 0.0333 / 30.0
		hud.step(1.0 / 30.0)
	assert_gt(meters.morale, MetersHud.MORALE_REST)
	assert_true(row.visible, "it does not go just as it gets better")
	for i: int in int(30.0 * (MeterTrend.WINDOW_S + MetersHud.MORALE_LINGER_S + 1.0)):
		hud.step(1.0 / 30.0)
	assert_false(row.visible, "at rest, it goes")

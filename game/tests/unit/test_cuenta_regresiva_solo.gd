extends GutTest
## cuenta-regresiva, one player offline (no hosting, no port, no second peer): the "Picao" and "Envenenao"
## rows empty with their time left, as "Sangrando" and "Quemao" already did. A sting counts down over
## the tuned sting time; poison over the time its dose left, a new dose filling the bar again; poison
## with no time (until cured) keeps a full bar. The times the HUD reads are the synced fields.

const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const ST := DataEnums.Status


func _solo() -> Array:
	var meters := SurvivalMeters.new()
	meters.solo = true
	add_child_autofree(meters)
	var hud := METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(meters)
	return [meters, hud]


func test_time_fill_is_full_with_no_time_to_count() -> void:
	assert_eq(MetersHud.time_fill(0.0, 30.0), 1.0, "no time synced yet")
	assert_eq(MetersHud.time_fill(10.0, 0.0), 1.0, "no length to count against")
	assert_almost_eq(MetersHud.time_fill(15.0, 30.0), 0.5, 0.0001)
	assert_eq(MetersHud.time_fill(45.0, 30.0), 1.0, "never past full")


func test_solo_picao_empties_over_the_sting_time() -> void:
	var made := _solo()
	var meters := made[0] as SurvivalMeters
	var hud := made[1] as MetersHud
	var row := hud.status_row(&"stung")
	var context := MeterContext.new()
	meters.set_status(ST.STUNG, true)
	assert_almost_eq(meters.stung_left_s, meters.tuning.stung_s, 0.001, "the synced time starts full")
	hud.step(0.0)
	assert_true(row.visible, "Picao")
	assert_almost_eq(row.fill_ratio(), 1.0, 0.001, "a whole bar")
	var half: int = int(meters.tuning.stung_s / 2.0)
	for second: int in half:
		meters.tick(1.0, context)
	hud.step(0.0)
	assert_almost_eq(meters.stung_left_s, meters.tuning.stung_s - half, 0.01)
	assert_almost_eq(row.fill_ratio(), (meters.tuning.stung_s - half) / meters.tuning.stung_s, 0.01, "half a bar halfway")
	for second: int in int(meters.tuning.stung_s) - half + 1:
		meters.tick(1.0, context)
	hud.step(0.0)
	assert_false(meters.has_status(ST.STUNG), "the sting wears off")
	assert_eq(meters.stung_left_s, 0.0)
	assert_false(row.visible)


func test_solo_envenenao_empties_over_its_dose_and_a_new_dose_fills_it() -> void:
	var made := _solo()
	var meters := made[0] as SurvivalMeters
	var hud := made[1] as MetersHud
	var row := hud.status_row(&"poisoned")
	var context := MeterContext.new()
	meters.start_draining_status(ST.POISON, 40.0, 20.0)
	assert_almost_eq(meters.poison_left_s, 40.0, 0.001)
	assert_almost_eq(meters.poison_span_s, 40.0, 0.001, "the bar's length is the dose's time")
	hud.step(0.0)
	assert_true(row.visible, "Envenenao")
	assert_almost_eq(row.fill_ratio(), 1.0, 0.001)
	for second: int in 30:
		meters.tick(1.0, context)
	hud.step(0.0)
	assert_almost_eq(row.fill_ratio(), 0.25, 0.01, "10 s of 40 left")
	# A second dose of 30 s: the bar fills again to the 30 s it leaves.
	meters.start_draining_status(ST.POISON, 30.0, 10.0)
	hud.step(0.0)
	assert_almost_eq(meters.poison_span_s, 30.0, 0.001)
	assert_almost_eq(row.fill_ratio(), 1.0, 0.001, "full again")
	for second: int in 31:
		meters.tick(1.0, context)
	hud.step(0.0)
	assert_false(meters.has_status(ST.POISON), "it wears off")
	assert_eq(meters.poison_left_s, 0.0)
	assert_eq(meters.poison_span_s, 0.0, "the length goes with it")
	assert_false(row.visible)


func test_solo_poison_until_cured_keeps_a_full_bar() -> void:
	var made := _solo()
	var meters := made[0] as SurvivalMeters
	var hud := made[1] as MetersHud
	var row := hud.status_row(&"poisoned")
	meters.set_status(ST.POISON, true)
	meters.tick(5.0, MeterContext.new())
	hud.step(0.0)
	assert_true(row.visible)
	assert_eq(meters.poison_left_s, 0.0, "no time to count")
	assert_almost_eq(row.fill_ratio(), 1.0, 0.001, "a full bar until the cure")
	meters.set_status(ST.POISON, false)
	hud.step(0.0)
	assert_false(row.visible, "gone with the cure")


func test_solo_a_cure_clears_the_times() -> void:
	var made := _solo()
	var meters := made[0] as SurvivalMeters
	meters.set_status(ST.STUNG, true)
	meters.start_draining_status(ST.POISON, 20.0, 5.0)
	meters.set_status(ST.STUNG, false)
	meters.set_status(ST.POISON, false)
	assert_eq(meters.stung_left_s, 0.0)
	assert_eq(meters.poison_left_s, 0.0)
	assert_eq(meters.poison_span_s, 0.0)

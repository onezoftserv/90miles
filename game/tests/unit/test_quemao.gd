extends GutTest
## quemao (survival-meters "Sunburn from the sun", "Burnt heat", "A status started again keeps the
## longer time", "A burn's time on every peer", "A burn is said"): Calor at the sunstroke mark in direct
## sun burns a player for a day of the clock; burnt, a rise in Calor is 1.5 times itself; a drain runs
## for its own seconds and a restart keeps the longer time; the HUD's "Quemao" bar empties with the
## synced time. Exactly 1 player, offline: the meters are ticked by hand.

const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SUNBURN := DataEnums.Status.SUNBURN
const DAY := DataEnums.DayPhase.DAY
const NIGHT := DataEnums.DayPhase.NIGHT

var meters: SurvivalMeters


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	meters = SurvivalMeters.new()
	meters.solo = true
	add_child_autofree(meters)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _noon() -> MeterContext:
	var context := MeterContext.new()
	context.phase = DAY
	context.midday = true
	return context


func _shade() -> MeterContext:
	var context := _noon()
	context.shaded = true
	return context


func _tick(seconds: float, context: MeterContext) -> void:
	var left: float = seconds
	while left > 0.0001:
		var step: float = minf(left, 0.5)
		meters.tick(step, context)
		left -= step


func test_the_numbers_are_data() -> void:
	var tuning := load("res://resources/survival_tuning.tres") as SurvivalTuning
	assert_eq(tuning.sunburn_s, 720.0, "a day of the clock")
	assert_eq(tuning.sunburn_heat_rise_factor, 1.5)
	assert_eq(meters.status_duration_s(SUNBURN), tuning.sunburn_s, "the status's tuned time")


func test_a_noon_in_the_sun_burns_and_holds_the_day() -> void:
	_tick(130.0, _noon())
	assert_false(meters.sunstroke)
	assert_false(meters.has_status(SUNBURN), "no burn before the mark")
	_tick(10.0, _noon())
	assert_true(meters.sunstroke, "sunstroke after 134 s")
	assert_true(meters.has_status(SUNBURN), "and the sun burns")
	assert_almost_eq(meters.status_time_left(SUNBURN), meters.tuning.sunburn_s, 0.001, "held at full in the sun")
	assert_almost_eq(meters.burn_left_s, meters.tuning.sunburn_s, 0.001, "the synced time with it")
	_tick(30.0, _noon())
	assert_almost_eq(meters.burn_left_s, meters.tuning.sunburn_s, 0.001, "still held while they stay")


func test_shade_water_and_night_never_burn() -> void:
	meters.heat = 100.0
	meters.tick(0.5, _shade())
	assert_false(meters.has_status(SUNBURN), "shade")
	var wet := _noon()
	wet.in_water = true
	meters.heat = 100.0
	meters.tick(0.5, wet)
	assert_false(meters.has_status(SUNBURN), "water")
	var night := MeterContext.new()
	night.phase = NIGHT
	meters.heat = 100.0
	meters.tick(0.5, night)
	assert_false(meters.has_status(SUNBURN), "night")


func test_the_burn_wears_off_after_a_day() -> void:
	meters.heat = 100.0
	meters.tick(0.5, _noon())
	assert_true(meters.has_status(SUNBURN))
	_tick(360.0, _shade())
	assert_true(meters.has_status(SUNBURN), "half a day on")
	assert_almost_eq(meters.burn_left_s, meters.tuning.sunburn_s - 360.0, 0.01)
	_tick(361.0, _shade())
	assert_false(meters.has_status(SUNBURN), "a day later it is gone")
	assert_eq(meters.burn_left_s, 0.0)


func test_burnt_the_rise_is_half_again_and_the_fall_the_same() -> void:
	meters.tick(1.0, _noon())
	var plain_rise: float = meters.heat
	assert_gt(plain_rise, 0.0)
	meters.heat = 0.0
	meters.set_status(SUNBURN, true)
	meters.tick(1.0, _noon())
	assert_almost_eq(meters.heat, plain_rise * meters.tuning.sunburn_heat_rise_factor, 0.0001, "the rise times 1.5")
	meters.heat = 50.0
	var health: float = meters.health
	meters.tick(1.0, _shade())
	assert_almost_eq(meters.heat, 50.0 - meters.tuning.heat_fall_per_s, 0.0001, "the fall is untouched")
	assert_eq(meters.health, health, "the burn takes no health")


func test_soaked_and_burnt_both_apply() -> void:
	meters.tick(1.0, _noon())
	var plain_rise: float = meters.heat
	meters.heat = 0.0
	meters.set_status(SUNBURN, true)
	meters.set_wetness(meters.soak.wet_max)
	meters.tick(1.0, _noon())
	var expected: float = plain_rise * meters.soak.heat_rise_factor * meters.tuning.sunburn_heat_rise_factor
	assert_almost_eq(meters.heat, expected, 0.0001)


func test_the_next_noon_comes_sooner() -> void:
	meters.set_status(SUNBURN, true)
	_tick(90.0, _noon())
	assert_true(meters.sunstroke, "burnt, sunstroke by 90 s")
	var fresh := SurvivalMeters.new()
	fresh.solo = true
	add_child_autofree(fresh)
	for step: int in 180:
		fresh.tick(0.5, _noon())
	assert_false(fresh.sunstroke, "unburnt, not yet at 90 s")


func test_a_guao_touch_keeps_a_sun_burn_and_drains_only_its_own() -> void:
	# bien-comio-y-dormio: hungry, so nothing mends and the burn alone moves the health.
	meters.hunger = 40.0
	meters.heat = 100.0
	meters.tick(0.5, _noon())
	_tick(20.0, _shade())
	var left: float = meters.status_time_left(SUNBURN)
	assert_almost_eq(left, meters.tuning.sunburn_s - 20.0, 0.01)
	var health: float = meters.health
	meters.start_draining_status(SUNBURN, 20.0, -10.0)
	assert_almost_eq(meters.status_time_left(SUNBURN), left, 0.01, "a guao touch never shortens the burn")
	_tick(30.0, _shade())
	assert_almost_eq(meters.health, health - 10.0, 0.01, "its 10 health over its 20 s, and no more")
	assert_true(meters.has_status(SUNBURN), "the day goes on")
	_tick(30.0, _shade())
	assert_almost_eq(meters.health, health - 10.0, 0.01, "nothing more drains")


func test_the_sun_on_a_guao_burn_holds_a_day_and_stops_the_drain_at_twenty() -> void:
	# bien-comio-y-dormio: hungry, so nothing mends and the burn alone moves the health.
	meters.hunger = 40.0
	var health: float = meters.health
	meters.start_draining_status(SUNBURN, 20.0, -10.0)
	assert_almost_eq(meters.status_time_left(SUNBURN), 20.0, 0.001, "the guao's own time")
	meters.heat = 100.0
	meters.tick(0.5, _noon())
	assert_almost_eq(meters.status_time_left(SUNBURN), meters.tuning.sunburn_s, 0.001, "the sun holds a day")
	_tick(40.0, _shade())
	assert_almost_eq(meters.health, health - 10.0, 0.05, "the guao's drain still stops at its 20 s")
	assert_true(meters.has_status(SUNBURN))


func test_a_poison_restart_still_starts_its_time_again() -> void:
	meters.start_draining_status(DataEnums.Status.POISON, 30.0, -20.0)
	_tick(20.0, _shade())
	meters.start_draining_status(DataEnums.Status.POISON, 30.0, -20.0)
	assert_almost_eq(meters.status_time_left(DataEnums.Status.POISON), 30.0, 0.001, "the longer time is the new one")


func test_sabila_cures_the_burn() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	await wait_process_frames(1)
	body.meters.heat = 100.0
	body.meters.tick(0.5, _noon())
	assert_true(body.meters.has_status(SUNBURN))
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"aloe", 1)
	var slot: int = 0
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"aloe":
			slot = index
	# At full health, the burn alone is something to cure.
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK, "a burn is something to cure")
	assert_true(ItemUser.use(body, slot, 0))
	assert_false(body.meters.has_status(SUNBURN), "sábila ends it")
	assert_eq(body.meters.burn_left_s, 0.0)
	assert_eq(body.inventory.count_id(&"aloe"), 0, "one sábila spent")


func test_the_hud_bar_is_the_time_left() -> void:
	var hud := METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(meters)
	var row := hud.status_row(&"burnt")
	meters.heat = 100.0
	meters.tick(0.5, _noon())
	_tick(360.0, _shade())
	hud.step(0.1)
	assert_true(row.visible, "Quemao")
	assert_almost_eq(row.fill_ratio(), 0.5, 0.01, "half a day left, half a bar")
	meters.set_status(SUNBURN, false)
	hud.step(0.1)
	assert_false(row.visible, "gone with the cure")


func test_the_burn_time_is_synced() -> void:
	var player := PLAYER_SCENE.instantiate()
	autofree(player)
	var found: bool = false
	for node: Node in player.find_children("*", "MultiplayerSynchronizer", true, false):
		var config := (node as MultiplayerSynchronizer).replication_config
		for path: NodePath in config.get_properties():
			if String(path) == "SurvivalMeters:burn_left_s":
				found = true
				assert_true(config.property_get_spawn(path), "sent on spawn")
	assert_true(found, "SurvivalMeters:burn_left_s is synced")


func test_the_burnt_lines_are_content() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	assert_gte(lines.count(MeterVoices.BURNT_KEY), 2, "two lines or more")
	for nth: int in lines.count(MeterVoices.BURNT_KEY):
		var line := lines.line_for(MeterVoices.BURNT_KEY, 0, nth)
		assert_eq(line.speaker_id, &"player")
		assert_false(line.text_es.is_empty())
		assert_false(line.text_en.is_empty())
		assert_lte(line.text_es.length(), 80, "%s is short" % line.id)

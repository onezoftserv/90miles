extends GutTest
## el-caloron with exactly 1 player, offline: the heat dome is a clear reef morning that rolls by
## its own family weight (never on another chain, never at night, never at sea); while it holds,
## thirst runs at the weather's factor by day out of the water, in the shade too; and the player
## says so once when it starts.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const F := DataEnums.ChainFamily
const P := DataEnums.DayPhase


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _shipped() -> Array[WeatherData]:
	var states: Array[WeatherData] = []
	for id: StringName in GameState.content.list_ids(WorldSky.WEATHER_TYPE):
		var state := GameState.content.get_entry(WorldSky.WEATHER_TYPE, id) as WeatherData
		if state.trigger == WeatherData.Trigger.PHASE_ROLL:
			states.append(state)
	return states


func _solo() -> Array:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	return [session, body]


func test_the_heat_dome_is_data_and_rolls_only_on_reef_mornings() -> void:
	var caloron := GameState.content.get_entry(&"weather", &"caloron") as WeatherData
	assert_not_null(caloron)
	assert_eq(caloron.trigger, WeatherData.Trigger.PHASE_ROLL)
	assert_true(caloron.is_clear, "a clear sky")
	assert_gt(caloron.thirst_drain_mult, 1.0)
	assert_eq(caloron.heat_gain_mult, 2.0, "heat rises as in the calm")
	assert_eq(caloron.start_line.size(), 2, "Spanish then English")
	assert_lte(caloron.name_es.length(), 9)
	assert_lte(caloron.name_en.length(), 9)
	var states := _shipped()
	assert_almost_eq(WeatherCycle.chance_of(states, &"caloron", P.DAY, F.REEF), 0.4 / 4.4, 0.0001, "about 1 reef morning in 11")
	for family: int in [F.SANDBAR, F.COAST, F.MANGROVE, WeatherCycle.NO_FAMILY]:
		assert_eq(WeatherCycle.chance_of(states, &"caloron", P.DAY, family), 0.0, "never on chain %d" % family)
	for phase: DataEnums.DayPhase in [P.DAWN, P.DUSK, P.NIGHT]:
		assert_eq(WeatherCycle.chance_of(states, &"caloron", phase, F.REEF), 0.0, "never in phase %d" % phase)
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_thirst_runs_at_the_factor_by_day_out_of_the_water_only() -> void:
	var tuning: SurvivalTuning = load("res://resources/survival_tuning.tres")
	var context := MeterContext.new()
	context.phase = P.DAY
	context.shaded = true
	var plain: float = SurvivalRules.thirst_drain(context, tuning)
	context.thirst_factor = 2.0
	assert_almost_eq(SurvivalRules.thirst_drain(context, tuning), plain * 2.0, 0.00001, "twice as fast, in the shade too")
	context.swimming = true
	var swim_hot: float = SurvivalRules.thirst_drain(context, tuning)
	context.thirst_factor = 1.0
	assert_almost_eq(swim_hot, SurvivalRules.thirst_drain(context, tuning), 0.00001, "the water keeps a swimmer as before")
	context.swimming = false
	context.phase = P.NIGHT
	var night: float = SurvivalRules.thirst_drain(context, tuning)
	context.thirst_factor = 2.0
	assert_almost_eq(SurvivalRules.thirst_drain(context, tuning), night, 0.00001, "the night is as before")


func test_solo_the_sky_writes_the_factor_and_the_player_drinks_more() -> void:
	var parts: Array = await _solo()
	var body: PlayerBody = parts[1]
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.weather.start_weather(&"caloron")
	assert_eq(WeatherManager.sky.climate.thirst_factor, 2.0, "the sky writes the heat dome's thirst")
	body.climate = WeatherManager.sky.climate
	assert_eq(body._meter_context().thirst_factor, 2.0, "and the player's meters read it")
	WeatherManager.sky.weather.start_weather(&"calm")
	assert_eq(WeatherManager.sky.climate.thirst_factor, 1.0, "the calm puts it back")


func test_solo_the_player_says_it_once_when_it_starts() -> void:
	var parts: Array = await _solo()
	var session: CoopSession = parts[0]
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.weather.start_weather(&"calm")
	var watch := WeatherWatch.new()
	add_child_autofree(watch)
	watch.bind(session, CoopSession.HOST_ID, null)
	watch.step()
	assert_eq(watch.last_line, "", "nothing for the calm already falling")
	WeatherManager.sky.weather.start_weather(&"caloron")
	watch.step()
	var caloron := GameState.content.get_entry(&"weather", &"caloron") as WeatherData
	assert_eq(watch.last_line, caloron.start_line[0])
	watch.last_line = ""
	watch.step()
	assert_eq(watch.last_line, "", "said once")
	WeatherManager.sky.weather.start_weather(&"squall")
	watch.step()
	assert_eq(watch.last_line, "", "a weather with no line says nothing")

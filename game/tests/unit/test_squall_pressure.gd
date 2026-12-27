extends GutTest
## squall-pressure: the squall comes from a hidden pressure. One is certain, never two in a row,
## none at the start of a run, the same run seed gives the same squalls, later islands get them
## sooner, the forecast comes before the warning, and frozen weather stays frozen.

const TUNING: SquallPressureTuning = preload("res://resources/squall_pressure.tres")
const STEP_S: float = 0.5

var sky: WorldSky
var islands: int = 1


func before_each() -> void:
	islands = 1
	sky = WorldSky.from_catalog(GameState.content)
	sky.weather.islands_source = func() -> int: return islands


func _squall() -> WeatherData:
	return GameState.content.get_entry(&"weather", &"squall") as WeatherData


# Runs `total_s` of the sky and returns the seconds at which a squall was forecast, warned and
# started: {"forecast": [...], "warned": [...], "started": [...], "ended": [...]}.
func _run(total_s: float) -> Dictionary:
	var log: Dictionary = {"forecast": [] as Array[float], "warned": [] as Array[float], "started": [] as Array[float], "ended": [] as Array[float]}
	var elapsed: float = 0.0
	var was_forecast: bool = sky.weather.forecast
	var was_pending: bool = sky.weather.pending != null
	var was_squall: bool = sky.weather.current.id == &"squall"
	while elapsed < total_s:
		sky.advance(STEP_S)
		elapsed += STEP_S
		var is_forecast: bool = sky.weather.forecast
		var is_pending: bool = sky.weather.pending != null
		var is_squall: bool = sky.weather.current.id == &"squall"
		if is_forecast and not was_forecast:
			(log["forecast"] as Array[float]).append(elapsed)
		if is_pending and not was_pending:
			(log["warned"] as Array[float]).append(elapsed)
		if is_squall and not was_squall:
			(log["started"] as Array[float]).append(elapsed)
		if was_squall and not is_squall:
			(log["ended"] as Array[float]).append(elapsed)
		was_forecast = is_forecast
		was_pending = is_pending
		was_squall = is_squall
	return log


func test_the_data_makes_a_squall_certain() -> void:
	assert_eq(TUNING.weather_id, &"squall")
	assert_gt(TUNING.goal_min, 0.0)
	assert_gte(TUNING.goal_max, TUNING.goal_min)
	assert_gt(TUNING.grace_s, 0.0, "no squall opens a run")
	assert_gt(TUNING.rest_s, 0.0, "never two in a row")
	assert_gt(TUNING.forecast_lead_s, 0.0)
	assert_false(TUNING.rise_per_s.is_empty())
	var before: float = 0.0
	for rate: float in TUNING.rise_per_s:
		assert_gt(rate, 0.0, "every stage builds pressure")
		assert_gte(rate, before, "later islands never build slower")
		before = rate
	assert_eq(_squall().trigger, WeatherData.Trigger.PRESSURE)


func test_one_offline_player_always_gets_a_squall_and_never_at_the_start() -> void:
	# Exactly 1 player, offline: the sky alone, no session and no second peer.
	NetManager.start_solo()
	var latest_s: float = TUNING.grace_s + TUNING.goal_max / TUNING.rise_for(1) + _squall().warning_lead_s + 2.0 * STEP_S
	var earliest_s: float = TUNING.grace_s + TUNING.goal_min / TUNING.rise_for(1)
	for run_seed: int in [1, 2, 77, 90210, -5]:
		sky.start_at(0.0, run_seed)
		var log: Dictionary = _run(latest_s)
		var started: Array[float] = log["started"]
		assert_eq(started.size(), 1, "seed %d: a squall within %d s" % [run_seed, int(latest_s)])
		if started.is_empty():
			continue
		var warned: Array[float] = log["warned"]
		assert_gte(warned[0], earliest_s - STEP_S, "seed %d: none at the start" % run_seed)
		assert_almost_eq(started[0] - warned[0], _squall().warning_lead_s, 2.0 * STEP_S)


func test_the_forecast_comes_before_the_horizon_line() -> void:
	sky.start_at(0.0, 31)
	watch_signals(sky.weather)
	var log: Dictionary = _run(1500.0)
	var forecast: Array[float] = log["forecast"]
	var warned: Array[float] = log["warned"]
	assert_eq(forecast.size(), 1)
	assert_eq(warned.size(), 1)
	if forecast.is_empty() or warned.is_empty():
		return
	assert_almost_eq(warned[0] - forecast[0], TUNING.forecast_lead_s, 2.0 * STEP_S)
	assert_signal_emit_count(sky.weather, "weather_forecast", 1)
	assert_signal_emitted_with_parameters(sky.weather, "weather_forecast", [&"squall"])
	assert_false(sky.weather.forecast, "the forecast ends when the squall starts")


func test_the_forecast_holds_through_the_warning() -> void:
	sky.start_at(0.0, 31)
	while sky.weather.pending == null:
		sky.advance(STEP_S)
	assert_true(sky.weather.forecast)
	assert_true(sky.horizon_line_visible())
	assert_eq(sky.to_state()["forecast"], 1)
	sky.advance(_squall().warning_lead_s + STEP_S)
	assert_eq(sky.weather.current.id, &"squall")
	assert_eq(sky.to_state()["forecast"], 0)


func test_never_two_squalls_back_to_back() -> void:
	islands = 99
	var shortest_gap_s: float = TUNING.rest_s + TUNING.goal_min / TUNING.rise_for(99)
	for run_seed: int in [3, 4, 5]:
		sky.start_at(0.0, run_seed)
		var log: Dictionary = _run(6000.0)
		var warned: Array[float] = log["warned"]
		var ended: Array[float] = log["ended"]
		assert_gt(ended.size(), 3, "seed %d: squalls keep coming" % run_seed)
		for i: int in mini(ended.size(), warned.size() - 1):
			assert_gte(warned[i + 1] - ended[i], shortest_gap_s - 2.0 * STEP_S, "seed %d: squall %d waits" % [run_seed, i + 1])


func test_a_scripted_squall_also_sets_the_pressure_back() -> void:
	sky.start_at(0.0, 8)
	while not sky.weather.forecast:
		sky.advance(STEP_S)
	sky.weather.start_weather(&"squall")
	assert_false(sky.weather.forecast)
	assert_eq(sky.weather.pressure.value, 0.0)
	var log: Dictionary = _run(_squall().duration_s + TUNING.rest_s)
	assert_eq((log["warned"] as Array[float]).size(), 0, "nothing builds during the squall or the rest")
	assert_eq((log["ended"] as Array[float]).size(), 1)


func test_the_same_seed_gives_the_same_squalls() -> void:
	var runs: Array[Dictionary] = []
	for run_seed: int in [1234, 1234, 4321]:
		sky = WorldSky.from_catalog(GameState.content)
		sky.start_at(0.0, run_seed)
		runs.append(_run(5000.0))
	assert_eq(runs[0]["warned"], runs[1]["warned"])
	assert_eq(runs[0]["forecast"], runs[1]["forecast"])
	assert_ne(runs[0]["warned"], runs[2]["warned"], "another seed, other times")
	assert_gt((runs[0]["warned"] as Array[float]).size(), 2)


func test_a_restart_begins_again_from_nothing() -> void:
	sky.start_at(0.0, 55)
	var first: Dictionary = _run(1500.0)
	sky.weather.start_weather(&"squall")
	sky.start_at(0.0, 55)
	assert_eq(sky.weather.pressure.value, 0.0)
	assert_eq(sky.weather.pressure.broken, 0)
	assert_false(sky.weather.forecast)
	assert_eq(_run(1500.0)["warned"], first["warned"])


func test_later_islands_build_faster() -> void:
	var first_warning: Array[float] = []
	for reached: int in [1, 6]:
		islands = reached
		sky.start_at(0.0, 600)
		var warned: Array[float] = _run(2000.0)["warned"]
		assert_false(warned.is_empty())
		first_warning.append(warned[0] if not warned.is_empty() else 0.0)
	assert_lt(first_warning[1], first_warning[0])
	sky.weather.islands_source = Callable()
	assert_eq(sky.weather.islands_reached(), 1, "no journey to ask: the first island's pace")


func test_frozen_weather_builds_no_pressure() -> void:
	sky.start_at(0.0, 9)
	sky.weather.rolls_enabled = false
	watch_signals(sky.weather)
	var log: Dictionary = _run(4000.0)
	assert_eq((log["warned"] as Array[float]).size(), 0)
	assert_eq(sky.weather.pressure.value, 0.0)
	assert_signal_not_emitted(sky.weather, "weather_forecast")
	assert_eq(sky.weather.current.id, &"calm")


func test_a_cycle_with_no_pressure_still_works() -> void:
	var states: Array[WeatherData] = [GameState.content.get_entry(&"weather", &"calm") as WeatherData, _squall()]
	var bare := WeatherCycle.new(states)
	for i: int in 4000:
		bare.advance(1.0)
	assert_eq(bare.current.id, &"calm")
	assert_false(bare.forecast)
	assert_eq(bare.pressure_weather_id(), &"")


func test_a_client_takes_the_forecast_from_the_state() -> void:
	sky.start_at(0.0, 31)
	while not sky.weather.forecast:
		sky.advance(STEP_S)
	var client := WorldSky.from_catalog(GameState.content)
	client.weather.rolls_enabled = false
	watch_signals(client.weather)
	assert_true(client.apply_state(CoopSession.checked_world_state(sky.to_state())))
	assert_true(client.weather.forecast)
	assert_signal_emit_count(client.weather, "weather_forecast", 1)
	assert_eq(client.weather.pressure.value, 0.0, "the pressure itself stays on the host")
	var old: Dictionary = sky.to_state()
	old.erase("forecast")
	assert_true(client.apply_state(old), "a state with no forecast key is still good")
	assert_false(client.weather.forecast)
	var bad: Dictionary = sky.to_state()
	bad["forecast"] = "yes"
	assert_false(client.apply_state(bad))


func test_the_lines_are_handwritten_in_both_languages() -> void:
	assert_between(TUNING.line_count(), 4, 10)
	assert_eq(TUNING.lines_en.size(), TUNING.lines_es.size())
	var seen: Dictionary[String, bool] = {}
	for i: int in TUNING.line_count():
		var es: String = TUNING.line(i, "es")
		var en: String = TUNING.line(i, "en")
		assert_false(es.is_empty())
		assert_false(en.is_empty())
		assert_ne(es, en)
		assert_false(seen.has(es), "no line twice")
		seen[es] = true
		assert_lte(es.length(), 70, es)
		assert_lte(en.length(), 75, en)
	assert_eq(TUNING.line(TUNING.line_count(), "es"), TUNING.line(0, "es"), "the index wraps")
	assert_false(TUNING.hint("es").is_empty())
	assert_ne(TUNING.hint("en"), TUNING.hint("es"))

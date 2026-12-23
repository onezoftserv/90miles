class_name WorldSky
extends RefCounted
## The game's one sky (weather-daynight): the clock and the weather cycle together, the
## ClimateState the meters read (written after every change), the CanvasModulate tint and the
## state dictionary the host sends to clients. Pure logic; WeatherManager holds the shared one.

## The phase or the weather changed, or a weather was warned.
signal changed

const TUNING_PATH: String = "res://resources/day_cycle.tres"
const PRESSURE_PATH: String = "res://resources/squall_pressure.tres"
## Optional in a host state (squall-pressure): 1 while a squall is forecast.
const FORECAST_KEY: String = "forecast"
## Optional in a host state (el-norte): the norte level of the island the party is on (0 calm).
const NORTE_KEY: String = "norte"
## The highest norte level a host state may carry: a sanity bound, far above the data's levels.
const NORTE_MAX: int = 8
const WEATHER_TYPE: StringName = &"weather"
const STATE_KEYS: Array[String] = ["time_of_day_s", "day", "weather", "weather_left_s", "pending", "pending_in_s"]

var clock: DayClock = DayClock.new()
var weather: WeatherCycle
var climate: ClimateState = ClimateState.new()
var tuning: DayCycleTuning
## el-norte: how far the sea has built on the island the party is on (NorteTuning levels, 0 calm).
## The host writes it through `set_norte`; it travels to clients in the sky's state.
var norte: int = 0
## Client, de-a-dos: the weather the host last said is in, "" before its first word.
var told_weather: StringName = &""


func _init(states: Array[WeatherData], day_tuning: DayCycleTuning, rng: RandomNumberGenerator = null) -> void:
	weather = WeatherCycle.new(states, rng)
	tuning = day_tuning
	clock.phase_changed.connect(_on_phase_changed)
	weather.weather_changed.connect(_on_weather_changed)
	weather.weather_warned.connect(_on_weather_warned)
	weather.weather_forecast.connect(_on_weather_forecast)
	_write_climate()


## A sky from the weather folder of `catalog` and the day-cycle data file.
static func from_catalog(catalog: ContentCatalog, rng: RandomNumberGenerator = null) -> WorldSky:
	var states: Array[WeatherData] = []
	for id: StringName in catalog.list_ids(WEATHER_TYPE):
		states.append(catalog.get_entry(WEATHER_TYPE, id) as WeatherData)
	var sky := WorldSky.new(states, load(TUNING_PATH) as DayCycleTuning, rng)
	sky.weather.pressure = SquallPressure.new(load(PRESSURE_PATH) as SquallPressureTuning)
	return sky


## Starts a fresh day at `seconds` since dawn, calm, with the squall pressure of the run
## `run_seed` at zero and the phase rolls drawn from that seed (el-alisio).
func start_at(seconds: float, run_seed: int = 0) -> void:
	clock.set_time(seconds, 1)
	weather.apply(WeatherCycle.DEFAULT_ID, 0.0, &"", -1.0)
	weather.reset_pressure(run_seed)
	weather.seed_rolls(run_seed)
	_write_climate()
	changed.emit()


func advance(delta: float) -> void:
	clock.advance(delta)
	weather.advance(delta)
	_write_climate()


## el-norte: the island's norte level is now `level` (clamped to 0..NORTE_MAX). Returns true when it
## changed, and `changed` goes out so the HUD reads it.
func set_norte(level: int) -> bool:
	var clamped: int = clampi(level, 0, NORTE_MAX)
	if clamped == norte:
		return false
	norte = clamped
	changed.emit()
	return true


## The CanvasModulate colour: the phase's colour times the weather's.
func tint() -> Color:
	return phase_tint() * weather_tint()


## The day phase's colour now: blended in from the colour the phase before ended on over `blend_s`, and
## at dusk sliding on to `dusk_end` until night (el-tiempo-se-ve-venir). With `settled` the blend in is
## skipped, as behind a fade.
func phase_tint(settled: bool = false) -> Color:
	var phase: int = clock.phase()
	var elapsed_s: float = clock.phase_elapsed_s()
	var own: Color = tuning.phase_tints[phase]
	if phase == DataEnums.DayPhase.DUSK:
		var dusk_s: float = DayClock.NIGHT_START_S - DayClock.DUSK_START_S
		own = own.lerp(tuning.dusk_end, clampf((elapsed_s - tuning.blend_s) / maxf(dusk_s - tuning.blend_s, 0.001), 0.0, 1.0))
	if settled or tuning.blend_s <= 0.0:
		return own
	var previous: Color = tuning.dusk_end if phase == DataEnums.DayPhase.NIGHT else tuning.phase_tints[(phase + 3) % 4]
	return previous.lerp(own, clampf(elapsed_s / tuning.blend_s, 0.0, 1.0))


## The weather's colour: its data's tint and, el-norte, the norte's grey sky from its cloud level on.
## This is where the sky is, at once: what the screen shows eases to it (DayNightTint).
func weather_tint() -> Color:
	var colour: Color = weather.current.canvas_tint
	var norte_tuning: NorteTuning = NorteTuning.standard()
	if norte_tuning.clouds(norte):
		colour *= norte_tuning.cloud_tint
	return colour


## cada-cosa-con-su-tiempo: whether what flies can go up and see the island from there: not in what keeps the
## patrol boats in port (a squall, the hurricane), nor in what blinds a lookout (fog).
func clear_from_above() -> bool:
	if weather == null or weather.current == null:
		return true
	return not weather.current.patrols_in_port and SightCone.sight_works(weather.current.disabled_senses)


## The dark horizon line shows while a weather with that tell is warned.
func horizon_line_visible() -> bool:
	return weather.pending != null and weather.pending.tell == WeatherData.Tell.HORIZON_LINE


## What the host sends: time, day, weather and what is left of it, and the warned weather.
func to_state() -> Dictionary:
	return {
		"time_of_day_s": clock.time_of_day_s,
		"day": clock.day,
		"weather": weather.current.id,
		"weather_left_s": weather.current_left_s,
		"pending": weather.pending.id if weather.pending != null else &"",
		"pending_in_s": weather.pending_in_s,
		FORECAST_KEY: 1 if weather.forecast else 0,
		NORTE_KEY: norte,
	}


## Takes a host state. Returns false and changes nothing if a value is missing or out of range.
## no-ha-pasado: a phase or a weather that began here up to WeatherCycle.AHEAD_S before the host's stays.
func apply_state(state: Dictionary) -> bool:
	if not _state_is_valid(state):
		return false
	var before: DataEnums.DayPhase = clock.phase()
	_follow_clock(float(state["time_of_day_s"]), int(state["day"]))
	told_weather = StringName(state["weather"])
	weather.follow(StringName(state["weather"]), float(state["weather_left_s"]), StringName(state["pending"]), float(state["pending_in_s"]))
	weather.apply_forecast(int(state.get(FORECAST_KEY, 0)) != 0)
	norte = clampi(int(state.get(NORTE_KEY, 0)), 0, NORTE_MAX)
	_write_climate()
	if clock.phase() != before:
		clock.phase_changed.emit(clock.phase())
	changed.emit()
	return true


# The host's time, but never back over the start of the phase this clock is in already, when it is only
# moments behind it: no second dawn.
func _follow_clock(time_s: float, day: int) -> void:
	var began_s: float = DayClock.DAY_S * clock.day + clock.time_of_day_s - clock.phase_elapsed_s()
	var short_s: float = began_s - (DayClock.DAY_S * day + time_s)
	if short_s > 0.0 and short_s <= WeatherCycle.AHEAD_S:
		clock.set_time(clock.time_of_day_s - clock.phase_elapsed_s(), clock.day)
		return
	clock.set_time(time_s, day)


func _state_is_valid(state: Dictionary) -> bool:
	for key: String in STATE_KEYS:
		if not state.has(key):
			return false
	if not _is_number(state["time_of_day_s"]) or float(state["time_of_day_s"]) < 0.0 or float(state["time_of_day_s"]) >= DayClock.DAY_S:
		return false
	if not state["day"] is int or int(state["day"]) < 1:
		return false
	if state.has(FORECAST_KEY) and not state[FORECAST_KEY] is int:
		return false
	if state.has(NORTE_KEY) and not state[NORTE_KEY] is int:
		return false
	if not (state["weather"] is StringName or state["weather"] is String) or not weather.knows(StringName(state["weather"])):
		return false
	if not (state["pending"] is StringName or state["pending"] is String):
		return false
	var pending_id: StringName = StringName(state["pending"])
	if not pending_id.is_empty() and not weather.knows(pending_id):
		return false
	return _is_number(state["weather_left_s"]) and _is_number(state["pending_in_s"])


static func _is_number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))


func _write_climate() -> void:
	climate.phase = clock.phase()
	climate.midday = clock.is_midday()
	climate.time_of_day_s = clock.time_of_day_s
	climate.day = clock.day
	climate.heat_factor = weather.current.heat_gain_mult
	climate.thirst_factor = weather.current.thirst_drain_mult
	climate.weather_id = weather.current.id
	climate.pending_weather_id = weather.pending.id if weather.pending != null else &""
	climate.rain = weather.current.rain
	climate.direct_sun = weather.current.direct_sun
	climate.wind_push = weather.current.wind_push
	climate.exposed_damage_per_s = weather.current.exposed_damage_per_s


func _on_phase_changed(phase: DataEnums.DayPhase) -> void:
	weather.on_phase_started(phase, clock.day)
	_write_climate()
	changed.emit()


func _on_weather_changed(_weather_id: StringName) -> void:
	_write_climate()
	changed.emit()


func _on_weather_warned(_weather_id: StringName, _starts_in_s: float) -> void:
	_write_climate()
	changed.emit()


func _on_weather_forecast(_weather_id: StringName) -> void:
	changed.emit()

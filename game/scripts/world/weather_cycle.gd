class_name WeatherCycle
extends RefCounted
## Calm or squall (weather-daynight "Weather states"): when a phase begins and nothing is warned
## or running, the host rolls the next weather by roll weight among the states allowed in that
## phase. A weather with a warning lead is announced first (weather_warned), then starts that
## many seconds later; one with a duration hands over to its followed-by weather when it ends.
## Clients set rolls_enabled to false and take the host's state instead.
## squall-pressure: a weather whose trigger is PRESSURE is never rolled. While the sky is open (no
## weather warned, that weather not falling) the host's SquallPressure rises, and when it breaks
## the weather is announced like a rolled one. Shortly before that the forecast flag goes up
## (weather_forecast) and stays up until the weather starts. With rolls_enabled false the pressure
## stands still too.
## el-alisio: the roll weighs each state by the chain family of the island the run is on
## (family_source; WeatherData.chain_families and family_weights), and once a run seed is set
## (seed_rolls) each roll draws from dice of its own, seeded by the run seed and the roll's place,
## so a run's weather repeats with its seed.

## `weather_id` was rolled and will start in `starts_in_s`.
signal weather_warned(weather_id: StringName, starts_in_s: float)
signal weather_changed(weather_id: StringName)
## `weather_id` is on its way: felt before it is warned (squall-pressure).
signal weather_forecast(weather_id: StringName)

const DEFAULT_ID: StringName = &"calm"
## el-alisio: no chain family known (no family source, or one that answers none).
const NO_FAMILY: int = -1
## no-ha-pasado: a client counts the weather down on its own, and may get to its next change this much
## before the host does (WorldSky, for the hours too). Its own change stands then: nothing goes back.
const AHEAD_S: float = 3.0
## Float slack when a countdown reaches zero.
const EPSILON_S: float = 0.000001

var rolls_enabled: bool = true
var current: WeatherData
## Seconds before the current weather ends; 0 means until the next roll.
var current_left_s: float = 0.0
## The warned weather, or null.
var pending: WeatherData = null
var pending_in_s: float = -1.0
## The pressure behind the squalls, or null (a cycle built with no pressure only rolls).
var pressure: SquallPressure = null
## True from the forecast until the pressure's weather starts. Clients take it from the host.
var forecast: bool = false
## Host: islands reached so far (1 on the first), which sets how fast the pressure rises. Unset
## or no longer valid, the run counts as on its first island.
var islands_source: Callable = Callable()
## Host (el-alisio): the chain family (a DataEnums.ChainFamily) of the island the run is on, which
## weighs the phase roll. Unset, no longer valid or answering no family, the cycle knows none and
## every state rolls at its roll_weight.
var family_source: Callable = Callable()

var _states: Dictionary[StringName, WeatherData] = {}
var _rolled: Array[WeatherData] = []
var _rng: RandomNumberGenerator
# el-alisio: the run seed the phase rolls draw from, and whether one was set (seed_rolls).
var _run_seed: int = 0
var _seeded: bool = false


func _init(states: Array[WeatherData], rng: RandomNumberGenerator = null) -> void:
	_rng = rng if rng != null else RandomNumberGenerator.new()
	for state: WeatherData in states:
		_states[state.id] = state
		if state.trigger == WeatherData.Trigger.PHASE_ROLL:
			_rolled.append(state)
	current = _states.get(DEFAULT_ID)


## Whether the weather with `id` is one this cycle knows.
func knows(id: StringName) -> bool:
	return _states.has(id)


## Host: a phase began on `day`, so roll unless a weather is warned or running. The states are
## weighed for the chain family the run is on (chain_family); a seeded cycle draws from that roll's
## own dice (roll_seed), any other from its generator.
func on_phase_started(phase: DataEnums.DayPhase, day: int = 0) -> void:
	if not rolls_enabled or pending != null or current_left_s > 0.0:
		return
	var family: int = chain_family()
	var total: float = 0.0
	for state: WeatherData in _rolled:
		total += _weight(state, phase, family)
	if total <= 0.0:
		return
	var pick: float = _dice(phase, day).randf() * total
	for state: WeatherData in _rolled:
		pick -= _weight(state, phase, family)
		if pick < 0.0:
			_begin(state)
			return


## Host (el-alisio): from now on every phase roll draws from dice seeded by `run_seed` and the
## roll's place (roll_seed). WorldSky.start_at calls it when a run starts.
func seed_rolls(run_seed: int) -> void:
	_run_seed = run_seed
	_seeded = true


## Whether the phase rolls draw from seeded dice (seed_rolls was called).
func is_seeded() -> bool:
	return _seeded


## el-alisio: the seed of the phase roll of `phase` on `day` with `islands` reached, in the run
## `run_seed`: the integer of the first 15 hex digits of the SHA-256 of their text, as IslandSeeds
## does (never the engine's own hashing), so it is the same on every platform.
static func roll_seed(run_seed: int, day: int, phase: DataEnums.DayPhase, islands: int) -> int:
	return ("%d|%d|%d|%d|tiempo" % [run_seed, day, phase, islands]).sha256_text().substr(0, 15).hex_to_int()


## The chain family the roll weighs by: family_source's answer when it is a family, else NO_FAMILY.
func chain_family() -> int:
	if not family_source.is_valid():
		return NO_FAMILY
	var value: Variant = family_source.call()
	if not value is int or int(value) < 0:
		return NO_FAMILY
	return int(value)


## Announces `id` now (or starts it at once when it has no warning lead).
func warn_weather(id: StringName) -> void:
	if _states.has(id):
		_begin(_states[id])


## Starts `id` at once, with its duration.
func start_weather(id: StringName) -> void:
	if _states.has(id):
		_start(_states[id])


## el-ciclon, host: takes `id` off the sky (its island went while it was warned or blowing): a
## warned `id` is dropped, so what was running blows on; a running one gives way at once to what
## follows it.
func call_off(id: StringName) -> void:
	if pending != null and pending.id == id:
		pending = null
		pending_in_s = -1.0
	elif current != null and current.id == id:
		_start(_follower(current))


func advance(delta: float) -> void:
	if pending != null:
		pending_in_s -= delta
		if pending_in_s <= EPSILON_S:
			_start(pending)
		return
	if current_left_s > 0.0:
		current_left_s -= delta
		if current_left_s <= EPSILON_S:
			_start(_follower(current))
	_advance_pressure(delta)


## Host: a new run under `run_seed`: no pressure, no forecast, the opening grace ahead.
func reset_pressure(run_seed: int) -> void:
	forecast = false
	if pressure != null:
		pressure.reset(run_seed)


## The id of the weather the pressure breaks into, or empty with no pressure.
func pressure_weather_id() -> StringName:
	return pressure.tuning.weather_id if pressure != null else &""


## Takes the host's forecast flag. de-a-dos: never while a storm falls here: on a client a moment
## ahead of the host the rain that was forecast is in already.
func apply_forecast(on: bool) -> void:
	_set_forecast(on and not (current.is_storm or current.id == pressure_weather_id()))


## Islands reached, as the pressure reads it.
func islands_reached() -> int:
	if not islands_source.is_valid():
		return 1
	var value: Variant = islands_source.call()
	return maxi(int(value), 1) if value is int or value is float else 1


## Takes the host's state without rolling or announcing anything.
func apply(weather_id: StringName, left_s: float, pending_id: StringName, pending_left_s: float) -> void:
	var changed: bool = current == null or current.id != weather_id
	current = _states[weather_id]
	current_left_s = maxf(left_s, 0.0)
	pending = _states.get(pending_id)
	pending_in_s = pending_left_s if pending != null else -1.0
	if changed:
		weather_changed.emit(weather_id)


## no-ha-pasado, client: takes the host's state as `apply` does, but keeps a change that came here a moment
## (AHEAD_S) before the host's: the warned weather that is in already, or the one that follows a weather in
## its last seconds. Without it the sky went back to the old weather, and what waits for a storm to pass
## took that for its end.
func follow(weather_id: StringName, left_s: float, pending_id: StringName, pending_left_s: float) -> void:
	if current != null and current.id != weather_id:
		if pending_id == current.id and pending_left_s <= AHEAD_S:
			var left_here: float = current.duration_s + maxf(pending_left_s, 0.0) if current.duration_s > 0.0 else 0.0
			apply(pending_id, left_here, &"", -1.0)
			return
		if pending_id.is_empty() and pending == null and left_s > 0.0 and left_s <= AHEAD_S and _follower(_states[weather_id]) == current:
			return
	apply(weather_id, left_s, pending_id, pending_left_s)


# The weather that comes in when `state` has blown its time.
func _follower(state: WeatherData) -> WeatherData:
	return _states.get(state.followed_by_weather_id, _states[DEFAULT_ID])


## Chance in 0..1 that `id` is the roll among `states` in `phase` on an island of chain `family`
## (NO_FAMILY: none known).
static func chance_of(states: Array[WeatherData], id: StringName, phase: DataEnums.DayPhase, family: int = NO_FAMILY) -> float:
	var total: float = 0.0
	var mine: float = 0.0
	for state: WeatherData in states:
		var weight: float = _weight(state, phase, family)
		total += weight
		if state.id == id:
			mine = weight
	return mine / total if total > 0.0 else 0.0


## el-alisio: a state's weight in `phase` on chain `family`: none outside its allowed phases; none on
## a family its chain_families leave out (with no family known, none for a state that lists any);
## else its family weight where its data names the family, its roll_weight otherwise.
static func _weight(state: WeatherData, phase: DataEnums.DayPhase, family: int = NO_FAMILY) -> float:
	if not state.allowed_phases.is_empty() and not state.allowed_phases.has(phase):
		return 0.0
	if not state.chain_families.is_empty() and (family < 0 or not state.chain_families.has(family)):
		return 0.0
	if family >= 0 and state.family_weights.has(family):
		return maxf(float(state.family_weights[family]), 0.0)
	return maxf(state.roll_weight, 0.0)


# The generator a phase roll draws from: dice of its own when the cycle is seeded, else the cycle's.
func _dice(phase: DataEnums.DayPhase, day: int) -> RandomNumberGenerator:
	if not _seeded:
		return _rng
	var dice := RandomNumberGenerator.new()
	dice.seed = roll_seed(_run_seed, day, phase, islands_reached())
	return dice


func _advance_pressure(delta: float) -> void:
	if not rolls_enabled or pressure == null or pending != null:
		return
	var id: StringName = pressure.tuning.weather_id
	# el-ciclon: no pressure builds while any storm falls (the squall, or the storm key's hurricane).
	if not _states.has(id) or current.id == id or current.is_storm:
		return
	var islands: int = islands_reached()
	if pressure.advance(delta, islands):
		_set_forecast(true)
		_begin(_states[id])
	elif pressure.is_forecast(islands):
		_set_forecast(true)


func _set_forecast(on: bool) -> void:
	if forecast == on:
		return
	forecast = on
	if on:
		weather_forecast.emit(pressure_weather_id())


func _begin(state: WeatherData) -> void:
	if state.warning_lead_s > 0.0:
		pending = state
		pending_in_s = state.warning_lead_s
		weather_warned.emit(state.id, state.warning_lead_s)
		return
	_start(state)


func _start(state: WeatherData) -> void:
	pending = null
	pending_in_s = -1.0
	var changed: bool = current.id != state.id
	current = state
	current_left_s = state.duration_s
	if pressure != null and (state.id == pressure.tuning.weather_id or state.is_storm):
		# Any squall, rolled, scripted or broken, sets the pressure back: never two in a row.
		# el-ciclon: so does any other storm (the hurricane), so no squall follows on its heels.
		pressure.rest()
		forecast = false
	if changed:
		weather_changed.emit(state.id)

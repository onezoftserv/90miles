class_name StormRamp
extends RefCounted
## storm-overlay-ramp: how far along a storm (the squall, the hurricane) is, as every peer can read it from the sky it already
## has (the forecast flag, the warned weather and its countdown, the weather falling), and how
## strong the overlay is for it, in whole steps. Pure and client-side: it reads the cycle and never
## writes it. Never instantiated.

enum Stage {
	## Open sky.
	CLEAR,
	## The squall is felt but not yet warned.
	FORECAST,
	## The dark line is on the horizon.
	WARNING,
	## It is falling.
	BLOW,
	## It has just ended (the overlay's own clock: the sky does not say so).
	PASSING,
	## el-tiempo-se-ve-venir: the last seconds of a warning whose storm comes on at the end (the hurricane):
	## the dread before it is WARNING.
	ARRIVAL,
}


## The stage `cycle` is in for the weather `weather_id`, whose storm comes on over the last `arrive_s`
## seconds of its warning (0: over the whole of it). PASSING is never returned: only the overlay, which
## saw the blow end, knows it.
static func stage_of(cycle: WeatherCycle, weather_id: StringName, arrive_s: float = 0.0) -> Stage:
	if cycle == null or cycle.current == null:
		return Stage.CLEAR
	if cycle.current.id == weather_id:
		return Stage.BLOW
	if cycle.pending != null and cycle.pending.id == weather_id:
		return Stage.ARRIVAL if cycle.pending_in_s < arrive_s else Stage.WARNING
	if cycle.forecast and cycle.pressure_weather_id() == weather_id:
		return Stage.FORECAST
	return Stage.CLEAR


## The share of the warning already gone, 0 to 1 (1 with no lead), up to its last `arrive_s` seconds.
static func warning_share(cycle: WeatherCycle, arrive_s: float = 0.0) -> float:
	if cycle == null or cycle.pending == null or cycle.pending.warning_lead_s - arrive_s <= 0.0:
		return 1.0
	return 1.0 - clampf((cycle.pending_in_s - arrive_s) / (cycle.pending.warning_lead_s - arrive_s), 0.0, 1.0)


## The share of the arrival already gone, 0 to 1 (1 with no arrival).
static func arrival_share(cycle: WeatherCycle, arrive_s: float) -> float:
	if cycle == null or cycle.pending == null or arrive_s <= 0.0:
		return 1.0
	return 1.0 - clampf(cycle.pending_in_s / arrive_s, 0.0, 1.0)


## la-hija-del-diablo: whether the light rain of the storm `cycle` warns of is seen falling already, over a
## player in the open (StormOverlay.rain_alpha). It wets nobody and hides no sun: the storm's own rain does.
static func first_drops(cycle: WeatherCycle) -> bool:
	if cycle == null or cycle.pending == null:
		return false
	var ramp: StormRampTuning = StormRampTuning.for_weather(cycle.pending.id)
	if ramp == null:
		return false
	var stage: Stage = stage_of(cycle, ramp.weather_id, ramp.arrive_s)
	var share: float = arrival_share(cycle, ramp.arrive_s) if stage == Stage.ARRIVAL else warning_share(cycle, ramp.arrive_s)
	return strength(stage, share, ramp) >= ramp.rain_from


## The ramp of the storm `cycle` holds, warns of or forecasts, in that order, or null.
static func tuning_of(cycle: WeatherCycle) -> StormRampTuning:
	if cycle == null:
		return null
	var found: StormRampTuning = StormRampTuning.for_weather(cycle.current.id) if cycle.current != null else null
	if found == null and cycle.pending != null:
		found = StormRampTuning.for_weather(cycle.pending.id)
	if found == null and cycle.forecast:
		found = StormRampTuning.for_weather(cycle.pressure_weather_id())
	return found


## How hard the storm's own wind blows on what it bends, 0 to 1 at its height: up through the last
## `wind_lead_s` of the warning, eased in and out over `ease_s`, all of it while the storm falls. Without
## steps, for a palm leans as the wind does. It is read from the sky, so every peer has the same wind.
static func wind(cycle: WeatherCycle, tuning: StormRampTuning, ease_s: float) -> float:
	if cycle == null or tuning == null:
		return 0.0
	var ease_in: float = maxf(ease_s, 0.001)
	if cycle.current != null and cycle.current.id == tuning.weather_id:
		if cycle.current.duration_s <= 0.0:
			return 1.0
		var risen: float = clampf((cycle.current.duration_s - cycle.current_left_s) / ease_in, 0.0, 1.0)
		return lerpf(tuning.wind_to, 1.0, risen) * clampf(cycle.current_left_s / ease_in, 0.0, 1.0)
	if cycle.pending == null or cycle.pending.id != tuning.weather_id or tuning.wind_lead_s <= 0.0:
		return 0.0
	var gone_s: float = clampf(tuning.wind_lead_s - cycle.pending_in_s, 0.0, tuning.wind_lead_s)
	return lerpf(tuning.wind_from, tuning.wind_to, gone_s / tuning.wind_lead_s) * clampf(gone_s / ease_in, 0.0, 1.0)


## The overlay's strength, 0 to 1: `stage` with `share` of it gone (the warning's, the arrival's or the passing's).
## It only ever changes in whole steps.
static func strength(stage: Stage, share: float, tuning: StormRampTuning) -> float:
	if tuning == null:
		return 0.0
	match stage:
		Stage.FORECAST:
			return clampf(tuning.forecast_strength, 0.0, 1.0)
		Stage.WARNING:
			return clampf(stepped(tuning.warning_from, tuning.warning_to, share, tuning.warning_steps), 0.0, 1.0)
		Stage.ARRIVAL:
			return clampf(stepped(tuning.arrive_from, tuning.arrive_to, share, tuning.arrive_steps), 0.0, 1.0)
		Stage.BLOW:
			return 1.0
		Stage.PASSING:
			var steps: int = maxi(tuning.passing_steps, 1)
			var left: int = steps - mini(floori(clampf(share, 0.0, 1.0) * steps), steps)
			return clampf(tuning.passing_from * float(left) / float(steps), 0.0, 1.0)
	return 0.0


## `from` to `to` in `steps` whole steps as `share` goes 0 to 1: `from` on the first step, `to` on
## the last.
static func stepped(from: float, to: float, share: float, steps: int) -> float:
	var count: int = maxi(steps, 1)
	if count == 1:
		return to
	var step: int = mini(floori(clampf(share, 0.0, 1.0) * count), count - 1)
	return lerpf(from, to, float(step) / float(count - 1))

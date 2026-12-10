class_name StormRamp
extends RefCounted
## storm-overlay-ramp: how far along a squall is, as every peer can read it from the sky it already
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
}


## The stage `cycle` is in for the weather `weather_id`. PASSING is never returned: only the
## overlay, which saw the blow end, knows it.
static func stage_of(cycle: WeatherCycle, weather_id: StringName) -> Stage:
	if cycle == null or cycle.current == null:
		return Stage.CLEAR
	if cycle.current.id == weather_id:
		return Stage.BLOW
	if cycle.pending != null and cycle.pending.id == weather_id:
		return Stage.WARNING
	if cycle.forecast and cycle.pressure_weather_id() == weather_id:
		return Stage.FORECAST
	return Stage.CLEAR


## The share of the warning already gone, 0 to 1 (1 with no lead).
static func warning_share(cycle: WeatherCycle) -> float:
	if cycle == null or cycle.pending == null or cycle.pending.warning_lead_s <= 0.0:
		return 1.0
	return 1.0 - clampf(cycle.pending_in_s / cycle.pending.warning_lead_s, 0.0, 1.0)


## The overlay's strength, 0 to 1: `stage` with `share` of it gone (the warning's or the passing's).
## It only ever changes in whole steps.
static func strength(stage: Stage, share: float, tuning: StormRampTuning) -> float:
	if tuning == null:
		return 0.0
	match stage:
		Stage.FORECAST:
			return clampf(tuning.forecast_strength, 0.0, 1.0)
		Stage.WARNING:
			return clampf(stepped(tuning.warning_from, tuning.warning_to, share, tuning.warning_steps), 0.0, 1.0)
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

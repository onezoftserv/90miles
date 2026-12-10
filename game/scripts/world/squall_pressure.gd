class_name SquallPressure
extends RefCounted
## The hidden pressure behind the squalls (squall-pressure): a host-side value that rises every
## second of open sky, faster the further the journey has come, and breaks into a squall when it
## reaches a goal picked from the run seed. It then starts again from zero after a rest, so a
## squall is certain sooner or later, never follows another at once, and never opens a run.
## Pure logic: WeatherCycle owns one and decides when it runs.

const SEED_SALT: String = "squall-pressure"

var tuning: SquallPressureTuning
var run_seed: int = 0
var value: float = 0.0
## Squalls this pressure has broken into since the run began.
var broken: int = 0
## The pressure the next squall breaks at.
var goal: float = 0.0
## Seconds left in which the pressure does not rise (the run's first minutes, or after a squall).
var dry_left_s: float = 0.0


func _init(pressure_tuning: SquallPressureTuning) -> void:
	tuning = pressure_tuning
	reset(0)


## A new run under `seed_value`: no pressure, the opening grace ahead.
func reset(seed_value: int) -> void:
	run_seed = seed_value
	value = 0.0
	broken = 0
	dry_left_s = tuning.grace_s
	goal = goal_for(tuning, run_seed, broken)


## The goal of squall number `nth` (from 0) of the run `seed_value`: the same on every machine.
static func goal_for(pressure_tuning: SquallPressureTuning, seed_value: int, nth: int) -> float:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([seed_value, SEED_SALT, nth])
	var low: float = minf(pressure_tuning.goal_min, pressure_tuning.goal_max)
	var high: float = maxf(pressure_tuning.goal_min, pressure_tuning.goal_max)
	return dice.randf_range(low, high)


## `delta` seconds of open sky with `islands_reached` islands reached. Returns true when the
## pressure breaks: the count goes up, the value starts over and the rest begins.
func advance(delta: float, islands_reached: int) -> bool:
	var step: float = maxf(delta, 0.0)
	if dry_left_s > 0.0:
		var waited: float = minf(dry_left_s, step)
		dry_left_s -= waited
		step -= waited
	value += tuning.rise_for(islands_reached) * step
	if value < goal:
		return false
	broken += 1
	goal = goal_for(tuning, run_seed, broken)
	rest()
	return true


## A squall started (this pressure's or any other): nothing builds until the rest is over.
func rest() -> void:
	value = 0.0
	dry_left_s = maxf(dry_left_s, tuning.rest_s)


## Seconds of open sky until the pressure breaks at this pace; INF when it never would.
func breaks_in_s(islands_reached: int) -> float:
	var rate: float = tuning.rise_for(islands_reached)
	if rate <= 0.0:
		return INF
	return dry_left_s + maxf(goal - value, 0.0) / rate


## Whether the break is near enough to feel.
func is_forecast(islands_reached: int) -> bool:
	return breaks_in_s(islands_reached) <= tuning.forecast_lead_s

class_name Tide
extends RefCounted
## The tide as a pure reading of the one clock (mareas, weather-daynight "Tides"): low or high at a
## time of day, and how long until it turns. The host owns the clock and every client's follows it
## (the same resync as the weather and the phase), so the tide is the same on every peer with
## nothing of its own sent. Deterministic: the same time of day is the same tide on every day.


## Whether the tide is low at `time_s` seconds since dawn.
static func is_low(tuning: TideTuning, time_s: float) -> bool:
	var at: float = fposmod(time_s, DayClock.DAY_S)
	var turned: int = 0
	for turn: float in tuning.turns_s:
		if turn <= at:
			turned += 1
	return tuning.low_at_dawn != (turned % 2 == 1)


## Seconds from `time_s` to the next turn; INF with no turns.
static func next_turn_in_s(tuning: TideTuning, time_s: float) -> float:
	if tuning.turns_s.is_empty():
		return INF
	var at: float = fposmod(time_s, DayClock.DAY_S)
	for turn: float in tuning.turns_s:
		if turn > at:
			return turn - at
	return tuning.turns_s[0] + DayClock.DAY_S - at


## How near the next turn is, in steps: 0 until `warn_s` before it, then 1 up to `warn_steps` as it
## comes (the water's visible steps and the mark's ticks).
static func warn_step(tuning: TideTuning, time_s: float) -> int:
	var left: float = next_turn_in_s(tuning, time_s)
	if tuning.warn_s <= 0.0 or tuning.warn_steps <= 0 or left > tuning.warn_s:
		return 0
	return clampi(tuning.warn_steps - floori(left / tuning.warn_s * float(tuning.warn_steps)), 1, tuning.warn_steps)


## Seconds since the last turn before `time_s`; INF with no turns.
static func since_turn_s(tuning: TideTuning, time_s: float) -> float:
	if tuning.turns_s.is_empty():
		return INF
	var at: float = fposmod(time_s, DayClock.DAY_S)
	var before: float = tuning.turns_s[tuning.turns_s.size() - 1] - DayClock.DAY_S
	for turn: float in tuning.turns_s:
		if turn <= at:
			before = turn
	return at - before


## How much of the current stretch (turn to turn) has run, 0 to 1.
static func stretch_fraction(tuning: TideTuning, time_s: float) -> float:
	if tuning.turns_s.is_empty():
		return 0.0
	var gone: float = since_turn_s(tuning, time_s)
	var whole: float = gone + next_turn_in_s(tuning, time_s)
	return clampf(gone / whole, 0.0, 1.0) if whole > 0.0 else 0.0

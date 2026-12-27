class_name DangerState
extends RefCounted
## danger-music "The danger state holds": the two-state machine behind the music, pure and clocked
## only by the seconds it is handed. CALM turns to DANGER once a threat has lasted
## `enter_after_s` (and the calm has lasted `min_calm_s`); DANGER turns back once it has played
## `min_danger_s` and no threat has been seen for `calm_after_s`. A threat that comes back during
## the wait starts the wait again, so the music never flickers at the edge of a chase.
## con-otra-melodia: at sea a danger is a fin, and one sees it go: `sea_calm_after_s` stands for both.

var danger: bool = false
# Seconds in the current state; the threat's unbroken run; seconds since the last threat.
var _in_state_s: float = INF
var _threat_s: float = 0.0
var _quiet_s: float = 0.0


## One step of `delta` seconds in which a threat is (`threat`) or is not engaged, on a crossing (`at_sea`) or ashore.
## True when the state changed.
func step(threat: bool, delta: float, tuning: DangerMusicTuning, at_sea: bool = false) -> bool:
	var dt: float = maxf(delta, 0.0)
	_in_state_s += dt
	if threat:
		_threat_s += dt
		_quiet_s = 0.0
	else:
		_threat_s = 0.0
		_quiet_s += dt
	if not danger:
		if threat and _threat_s >= tuning.enter_after_s and _in_state_s >= tuning.min_calm_s:
			_enter(true)
			return true
		return false
	var least_s: float = 0.0 if at_sea else tuning.min_danger_s
	if not threat and _in_state_s >= least_s and _quiet_s >= (tuning.sea_calm_after_s if at_sea else tuning.calm_after_s):
		_enter(false)
		return true
	return false


## Seconds the current state has lasted (INF before the first change).
func held_s() -> float:
	return _in_state_s


## Back to calm, as at the start of a run.
func reset() -> void:
	danger = false
	_in_state_s = INF
	_threat_s = 0.0
	_quiet_s = 0.0


func _enter(value: bool) -> void:
	danger = value
	_in_state_s = 0.0

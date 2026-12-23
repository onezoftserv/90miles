class_name LossTrail
extends RefCounted
## la-pantalla-responde (design D4): the lost part of a bar, held and then drained, for the bars that
## are not a MeterBar (the raft's chip, a boss's bar), with MeterBar's own times from HurtCueTuning.
## The bar's true value never waits for it: only this part trails. In the bar's own points.

const EPSILON: float = 0.001

var _top: float = -1.0
var _hold_s: float = 0.0
var _speed: float = 0.0


## The bar fell from `old`. A blow holds the part again from the start; a slow loss only trails.
func lose(old: float, blow: bool = true) -> void:
	var fresh: bool = _top < 0.0
	_top = maxf(_top, old)
	if blow or fresh:
		_hold_s = HurtCues.tuning().loss_hold_s
		_speed = 0.0


func clear() -> void:
	_top = -1.0


## Where the lost part ends over `value`, or `value` with none.
func top(value: float) -> float:
	return maxf(_top, value)


func is_running() -> bool:
	return _top >= 0.0


## One frame over a bar at `value`: true while the part moves or has just gone, to draw it again.
func step(delta: float, value: float) -> bool:
	if _top < 0.0:
		return false
	if _top <= value + EPSILON:
		_top = -1.0
		return true
	if _hold_s > 0.0:
		_hold_s -= delta
		if _hold_s > 0.0:
			return false
		_speed = (_top - value) / HurtCues.tuning().loss_drain_s
	_top -= maxf(_speed, (_top - value) / HurtCues.tuning().loss_drain_s) * delta
	if _top <= value + EPSILON:
		_top = -1.0
	return true

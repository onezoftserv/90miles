class_name SkyEase
extends RefCounted
## el-tiempo-se-ve-venir: a colour on its way to another in a straight line over a number of seconds, so
## the weather's tint never jumps. It always ends exactly on the colour it was sent to. Drawing only.

## The colour now.
var now: Color = Color.WHITE

var _from: Color = Color.WHITE
var _to: Color = Color.WHITE
var _seconds: float = 0.0
var _age_s: float = 0.0


## Sends the colour to `target` over `seconds` from where it is; the same target again changes nothing.
func aim(target: Color, seconds: float) -> void:
	if target == _to:
		return
	_from = now
	_to = target
	_seconds = maxf(seconds, 0.0)
	_age_s = 0.0


## The colour is `target` at once.
func settle(target: Color) -> void:
	_from = target
	_to = target
	_age_s = _seconds
	now = target


func step(delta: float) -> void:
	_age_s = minf(_age_s + maxf(delta, 0.0), _seconds)
	now = _to if share() >= 1.0 else _from.lerp(_to, share())


## How much of the way is done, 0 to 1 (1 with nowhere to go).
func share() -> float:
	return clampf(_age_s / _seconds, 0.0, 1.0) if _seconds > 0.0 else 1.0

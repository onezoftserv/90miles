class_name SunstrokeSight
extends ColorRect
## lo-que-pide-el-cuerpo, art-pass "Sunstroke sees double": what somebody with sunstroke sees. The world is there
## twice, the second picture a few whole pixels off and drifting, its rows swim, and the light is warm. It comes
## and goes in a few steps, never in one frame. With "Reducir destellos" on it is double and stands still.
## MetersHud (the owner of the clear rects) turns it on and off. Drawing only.

## Where the second picture is, one after another, and how many a second.
const DRIFT: Array[Vector2] = [Vector2(4.0, 0.0), Vector2(6.0, -1.0), Vector2(5.0, -1.0), Vector2(3.0, 0.0), Vector2(5.0, 1.0), Vector2(6.0, 1.0)]
const DRIFT_FPS: float = 2.5
## The rows' wave: radians a second, taken in this many steps a second.
const ROLL: float = 2.2
const ROLL_FPS: float = 10.0
const SWIM_PX: float = 1.4
const GHOST: float = 0.42
const HAZE: float = 0.12
## The steps it comes and goes in, and how long that takes.
const STEPS: int = 4
const TURN_S: float = 0.6

## Whether whoever is watched has sunstroke now; what is drawn follows it.
var on: bool = false

var _level: float = 0.0
var _time_s: float = 0.0


## At once: whoever is bound now has it, or not.
func settle(struck: bool) -> void:
	on = struck
	_level = 1.0 if struck else 0.0
	_write()


## It begins, or goes; `step` does the rest.
func turn(struck: bool) -> void:
	on = struck
	if struck:
		# Its first step shows in the very frame.
		_level = maxf(_level, 0.01)
	_write()


func step(delta: float) -> void:
	if not visible and not on:
		return
	_level = move_toward(_level, 1.0 if on else 0.0, delta / TURN_S)
	if not HurtCues.reduce_flashes:
		_time_s += delta
	_write()


## How far it has come, 0 to 1, in STEPS.
func shown() -> float:
	return ceilf(_level * float(STEPS)) / float(STEPS)


## Where the second picture is drawn now, in whole pixels.
func second_px() -> Vector2:
	return (DRIFT[posmod(floori(_time_s * DRIFT_FPS), DRIFT.size())] * shown()).round()


func _write() -> void:
	var level: float = shown()
	visible = level > 0.0
	var look := material as ShaderMaterial
	if look == null:
		return
	look.set_shader_parameter(&"ghost_px", second_px())
	look.set_shader_parameter(&"ghost", GHOST * level)
	look.set_shader_parameter(&"swim_px", SWIM_PX * level)
	look.set_shader_parameter(&"roll", floorf(_time_s * ROLL_FPS) / ROLL_FPS * ROLL)
	look.set_shader_parameter(&"haze", HAZE * level)

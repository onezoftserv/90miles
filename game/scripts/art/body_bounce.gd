class_name BodyBounce
extends RefCounted
## el-rebote (Don't Starve Together's squash and stretch): a damped spring on one squash share that
## a drawn body's sprite is scaled by, pivoting on its feet. `kick` adds to it (a hit, a take, a
## start or a stop), `step` moves it on, and `scale()` says how the sprite is drawn now. A body that
## stands still breathes: a stepped one-pixel rise and fall of its height. Pure drawing: it is
## kept by the look and never read by the simulation, so every peer may differ.

## por-encima-de-lo-dicho: the spring is worked out in steps no longer than this. In one step of a long frame it
## throws the body further than it was, every frame more, until there is no number left to draw it at.
const STEP_S: float = 1.0 / 60.0
## After this long the spring is at rest whatever the kick.
const REST_S: float = 1.0

var tuning: BounceTuning = null
## The squash share now: positive is shorter and wider, negative taller and thinner.
var share: float = 0.0
var _speed: float = 0.0
var _still_s: float = 0.0
## la-gente-tambien: a hop under way: its height, how long it takes and how long it has lasted.
var _hop_px: float = 0.0
var _hop_s: float = 0.0
var _hop_age_s: float = 0.0


func _init(with: BounceTuning = null) -> void:
	tuning = with if with != null else BounceTuning.standard()


## Adds `amount` of squash at once (negative stretches).
func kick(amount: float) -> void:
	share = clampf(share + amount, -tuning.max_share, tuning.max_share)


## la-gente-tambien: starts the breath `seconds` along, so two bodies that stand up together do not breathe
## together.
func head_start(seconds: float) -> void:
	_still_s = tuning.breath_after_s + maxf(seconds, 0.0)


## la-gente-tambien: the body hops `height_px` off the ground and is back on it after `seconds`, landing on
## bent knees.
func hop(height_px: float, seconds: float) -> void:
	_hop_px = height_px
	_hop_s = maxf(seconds, 0.001)
	_hop_age_s = 0.0


## How far off the ground a hop holds the body now, in whole pixels.
func hop_px() -> float:
	if _hop_px <= 0.0:
		return 0.0
	var t: float = clampf(_hop_age_s / _hop_s, 0.0, 1.0)
	return roundf(_hop_px * 4.0 * t * (1.0 - t))


## Moves the spring on by `delta` seconds; `still` says whether the body stood still this frame
## (only a standing body breathes).
func step(delta: float, still: bool) -> void:
	var left_s: float = delta
	if left_s >= REST_S:
		share = 0.0
		_speed = 0.0
	while left_s > 0.0 and (share != 0.0 or _speed != 0.0):
		var step_s: float = minf(left_s, STEP_S)
		left_s -= step_s
		_speed += (-tuning.stiffness * share - tuning.damping * _speed) * step_s
		share = clampf(share + _speed * step_s, -tuning.max_share, tuning.max_share)
	if absf(share) < 0.002 and absf(_speed) < 0.02:
		share = 0.0
		_speed = 0.0
	_still_s = _still_s + delta if still else 0.0
	if _hop_px > 0.0:
		_hop_age_s += delta
		if _hop_age_s >= _hop_s:
			_hop_px = 0.0
			kick(tuning.stop_kick)


## Drops every kick and the breath: the body is drawn at its own size.
func reset() -> void:
	share = 0.0
	_speed = 0.0
	_still_s = 0.0
	_hop_px = 0.0


## Pixels the idle breath adds to the height now: 0 or `breath_px`, stepped.
func breath_px() -> float:
	if _still_s < tuning.breath_after_s or tuning.breath_half_s <= 0.0:
		return 0.0
	var phase: int = floori((_still_s - tuning.breath_after_s) / tuning.breath_half_s)
	return tuning.breath_px if phase % 2 == 0 else 0.0


## The sprite's scale now for a figure `height_px` tall: the squash, and the breath on top.
func scale(height_px: float) -> Vector2:
	var y: float = 1.0 - share
	if share == 0.0 and height_px > 0.0:
		y += breath_px() / height_px
	return Vector2(1.0 + share * tuning.width_share, y)

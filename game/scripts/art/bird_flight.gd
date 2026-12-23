class_name BirdFlight
extends RefCounted
## los-bichos-vivos: how high a flying creature is drawn (art-pass "Birds take off, land and dive"). It is told
## the height its state calls for and gets there as a bird does: a crouch and a climb, a descent and a
## settling pixel, and the dive its state tells: wings folded, down, the splash on the ground, up out of
## it. One that holds its place in the air goes round it in a slow oval, and holds its wings out between
## flaps. Pure drawing, from the synced state and place: the first state seen is taken as it is.

## The dive's parts, in order: a sheet's `dive` pictures are shared out over them.
enum Dive {FOLD, PLUNGE, SPLASH, OUT}

## Pixels its feet are above the ground now, how low its body crouches, and what it drifts by.
var height_px: float = 0.0
var low_px: float = 0.0
var drift: Vector2 = Vector2.ZERO
## The way it goes round its place (zero while it does not).
var heading: Vector2 = Vector2.ZERO
## The one frame its breast meets the water (or the sand) of a dive, its feet leave the ground or touch it.
var splashed: bool = false
var took_off: bool = false
var landed: bool = false

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _pace: CreaturePace = null
var _target: float = -1.0
var _from: float = 0.0
var _since_s: float = 0.0
var _dive_s: float = -1.0
# It is on its way to another height, and has not been told to have touched yet.
var _under_way: bool = false
var _still_s: float = 0.0
var _around_s: float = 0.0
var _hover: float = 0.0
var _wing_s: float = 0.0
var _wings: int = 0


func _init(pace: CreaturePace) -> void:
	_pace = pace


## One frame: `target` is the height the state calls for, `diving` whether the state is the dive,
## `moved` whether its synced place changed lately, `windup` its warning (it comes lower as it fills),
## `settles` whether it stands on what is at that height (the ground, a perch).
func step(delta: float, target: float, diving: bool, moved: bool, windup: float, settles: bool = true) -> void:
	splashed = false
	took_off = false
	landed = false
	low_px = 0.0
	if _target < 0.0:
		_target = target
		_from = target
		_since_s = INF
		height_px = target
		_dive_s = INF if diving else -1.0
		return
	if diving:
		_dive(delta, target)
	else:
		if _dive_s >= 0.0:
			_dive_s = -1.0
			_leave(target)
		elif target != _target:
			_leave(target)
		_since_s += delta
		_climb(target, settles)
	_drift(delta, target > 0.0 and not diving and not moved, windup)
	if windup > 0.0 and target > 0.0 and not diving:
		height_px -= roundf(_tuning.stoop_px * ceilf(clampf(windup, 0.0, 1.0) * 3.0) / 3.0)


## Whether it is off the ground it stood on, or on its way down to it.
func flying() -> bool:
	return height_px > 0.5


## Crouched on the ground, about to go up.
func crouching() -> bool:
	return _dive_s < 0.0 and _from <= 0.0 and _target > 0.0 and _since_s < _tuning.crouch_s


## Going up or coming down, not cruising: its wings beat as fast as they may.
func beating() -> bool:
	return _dive_s < 0.0 and height_px != _target and not crouching()


## Which part of a dive it is in, or -1.
func dive_part() -> int:
	if _dive_s < 0.0:
		return -1
	if _dive_s < _tuning.dive_fold_s:
		return Dive.FOLD
	if _dive_s < _tuning.dive_down_s:
		return Dive.PLUNGE
	return Dive.SPLASH if _dive_s < _tuning.dive_splash_s else Dive.OUT


## Whether it holds its wings out now, between two spells of flapping.
func gliding(delta: float) -> bool:
	if beating() or _dive_s >= 0.0 or not flying():
		_wing_s = 0.0
		return false
	_wing_s -= delta
	if _wing_s <= 0.0:
		_wings += 1
		var span: Vector2 = _tuning.glide_hold_s if _wings % 2 == 0 else _tuning.flap_s
		_wing_s = lerpf(span.x, span.y, _pace.part(_wings))
	return _wings % 2 == 0


## Starts it from `at` px: where it stood on something else than the ground (a head).
func from_height(at: float) -> void:
	height_px = at
	_from = at
	_target = at
	_since_s = 0.0


func _leave(target: float) -> void:
	_from = height_px
	_target = target
	_since_s = 0.0
	_under_way = true


func _climb(target: float, settles: bool) -> void:
	var before: float = height_px
	if _since_s == INF:
		height_px = target
		return
	var t: float = 0.0
	if _from <= 0.0 and target > 0.0:
		var up: float = _since_s - _tuning.crouch_s
		if up < 0.0:
			height_px = 0.0
			low_px = 2.0
			return
		t = clampf(up / _tuning.take_off_s, 0.0, 1.0)
		height_px = roundf(target * (1.0 - (1.0 - t) * (1.0 - t)))
		took_off = before <= 0.0 and height_px > 0.0
	elif target > _from:
		t = clampf(_since_s / _tuning.take_off_s, 0.0, 1.0)
		height_px = roundf(lerpf(_from, target, 1.0 - (1.0 - t) * (1.0 - t)))
	else:
		t = clampf(_since_s / _tuning.land_s, 0.0, 1.0)
		height_px = roundf(lerpf(_from, target, t * t * (3.0 - 2.0 * t)))
		# The settling pixel, on the ground or on its perch.
		if t >= 1.0 and settles and _since_s < _tuning.land_s + _tuning.crouch_s:
			low_px = 1.0
	if t >= 1.0:
		# On the ground or its perch, not at another height in the air. Told by the clock: the rounded height is there
		# some frames before.
		landed = _under_way and settles
		_under_way = false


func _dive(delta: float, target: float) -> void:
	var before_s: float = _dive_s
	if _dive_s < 0.0:
		_dive_s = 0.0
		_from = height_px
	else:
		_dive_s += delta
	_target = target
	var fold: float = _tuning.dive_fold_s
	var down: float = _tuning.dive_down_s
	var splash: float = _tuning.dive_splash_s
	splashed = before_s < down and _dive_s >= down
	if _dive_s < fold:
		height_px = _from + _tuning.dive_fold_px
	elif _dive_s < down:
		var t: float = (_dive_s - fold) / (down - fold)
		height_px = roundf((_from + _tuning.dive_fold_px) * (1.0 - t * t))
	elif _dive_s < splash:
		height_px = 0.0
	else:
		var t: float = clampf((_dive_s - splash) / maxf(_tuning.dive_up_s - splash, 0.001), 0.0, 1.0)
		height_px = roundf(minf(_tuning.dive_out_px, target) * t)


# The slow oval round a place it holds; it fades in and out, and stops while it stoops.
func _drift(delta: float, holds: bool, windup: float) -> void:
	_still_s = _still_s + delta if holds else 0.0
	var on: bool = _still_s >= _tuning.hover_after_s and windup <= 0.0 and _since_s > _tuning.take_off_s
	_hover = move_toward(_hover, 1.0 if on else 0.0, delta / maxf(_tuning.hover_after_s, 0.001))
	if _hover <= 0.0:
		_around_s = 0.0
		drift = Vector2.ZERO
		heading = Vector2.ZERO
		return
	_around_s += delta
	var angle: float = TAU * (_around_s / _tuning.hover_s + _pace.phase)
	drift = (Vector2(cos(angle) * _tuning.hover_px.x, sin(angle) * _tuning.hover_px.y) * _hover).round()
	drift.y += roundf(sin(angle * 2.0)) * floorf(_hover)
	heading = Vector2(-signf(sin(angle)), 0.0) if on else Vector2.ZERO

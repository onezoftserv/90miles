class_name HeavyLook
extends Node2D
## la-gente-tambien (art-pass "What is dragged has weight"): how a heavy find is drawn while it is carried, a
## child of its HeavyLoad on every peer, from who carries it: alone, one carrier hauls it over the ground on a
## line, in tugs, with furrows and dust behind it; two hold it up between them, and it rises and sinks with
## their steps; let go, it drops and the sand jumps. It moves only the icon and draws the shadow and the line:
## the find itself is where its keeper has it.

## It touches the ground: the sound's moment.
signal set_down

const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")
## On the ground the icon stands this much lower than where the find lies ready to take.
const LOW_PX: float = 2.0
const BOB_S: float = 0.3
const DROP_S: float = 0.12
const SHADOW_Y: float = 0.0
## Its dust rises behind it, never over it, and at every third tug.
const BEHIND_PX: float = 8.0
const PUFF_TUGS: float = 3.0
const HANDS: Vector2 = Vector2(0.0, -7.0)
const SAG_PX: float = 2.0
## Two frames of its place this close: it is not being moved.
const STILL_PX: float = 0.05

var trail: DragTrail = null
var _shadow: DropShadow = null
var _load: HeavyLoad = null
var _was: int = 0
var _last: Vector2 = Vector2.INF
var _moving_s: float = INF
var _tug_s: float = 0.0
var _clock_s: float = 0.0
var _drop_s: float = INF
var _drop_px: float = 0.0
var _carrier: PlayerBody = null
var _way: Vector2 = Vector2.ZERO


func _init(of_load: HeavyLoad) -> void:
	name = &"HeavyLook"
	_load = of_load
	add_to_group(&"art_view")
	# The line goes under the find it is tied to.
	show_behind_parent = true


func _ready() -> void:
	_shadow = SHADOW.instantiate() as DropShadow
	_shadow.size = DropShadow.Size.LARGE
	_shadow.position = Vector2(0.0, SHADOW_Y)
	add_child(_shadow)


func _process(delta: float) -> void:
	step(delta)


## One frame of the find as it is carried now.
func step(delta: float) -> void:
	if _load == null or _load.icon == null or not _load.is_visible_in_tree():
		return
	# camina-parejo: on the host it goes with its carriers' figures.
	position = _load.drawn_off
	var here: Vector2 = _load.global_position + _load.drawn_off
	var gone: Vector2 = here - _last if _last != Vector2.INF else Vector2.ZERO
	_last = here
	# On a client its place comes in steps, so it still moves for a moment after each.
	_moving_s = 0.0 if gone.length() > STILL_PX else _moving_s + delta
	var hands: int = _load.carriers.size()
	if hands == 0 and _was > 0:
		_drop_s = 0.0
		# Two held it up; alone it was on the ground already, and only settles.
		_drop_px = HeavyLoad.LIFT_PX if _was >= 2 else -LOW_PX
	_drop_s += delta
	var moving: bool = _moving_s < 0.15
	if hands == 0 and _drop_s - delta >= DROP_S and not _needs_trail():
		return
	_clock_s += delta
	var base: Vector2 = HeavyLoad.ICON_OFFSET
	var at: Vector2 = base
	if hands >= 2:
		at.y -= HeavyLoad.LIFT_PX - (1.0 if moving and fmod(_clock_s, BOB_S * 2.0) < BOB_S else 0.0)
	elif hands == 1:
		at.y += LOW_PX
		if moving:
			at += _tug(delta, gone)
	elif _drop_s < DROP_S:
		at.y -= _drop_px * (1.0 - _drop_s / DROP_S)
	elif _drop_s - delta < DROP_S:
		set_down.emit()
		if GroundLook.is_dry(_load, here):
			for side: float in [-9.0, 9.0]:
				BeastFx.stamp(_load, _load.position + _load.drawn_off + Vector2(side, 3.0), BeastFx.Kind.PUFF, BEHIND_PX)
	_load.icon.position = at.round() + _load.drawn_off
	_was = hands
	if hands == 1 and moving and trail == null:
		trail = DragTrail.new()
		add_child(trail)
	if trail != null:
		trail.step(delta, here + Vector2(0.0, 3.0), hands == 1)
	var carrier: PlayerBody = _carrier_of() if hands == 1 else null
	if carrier != null or _carrier != null:
		queue_redraw()
	_carrier = carrier


func _draw() -> void:
	if _carrier != null and is_instance_valid(_carrier):
		RopeLine.draw(self, Vector2(0.0, -4.0), (_carrier.global_position + _carrier.drawn_off + HANDS - global_position).round(), SAG_PX)


# It hangs back a pixel, then comes, with a puff now and then.
func _tug(delta: float, gone: Vector2) -> Vector2:
	var before: float = _tug_s
	_tug_s = fmod(_tug_s + delta, DragLook.TUG_S * PUFF_TUGS)
	if gone.length() > STILL_PX:
		_way = gone.normalized()
	if _tug_s < before and GroundLook.is_dry(_load, _load.global_position):
		BeastFx.stamp(_load, _load.position + _load.drawn_off - _way * 7.0 + Vector2(0.0, 3.0), BeastFx.Kind.PUFF, BEHIND_PX)
	if gone.length() > STILL_PX and fmod(_tug_s, DragLook.TUG_S) < DragLook.TUG_S / 2.0:
		return (-gone.normalized() * DragLook.TUG_PX).round()
	return Vector2.ZERO


func _carrier_of() -> PlayerBody:
	var session := CoopSession.of(_load)
	return session.body(_load.carriers[0]) if session != null and not _load.carriers.is_empty() else null


func _needs_trail() -> bool:
	return trail != null and not trail.marks.is_empty()

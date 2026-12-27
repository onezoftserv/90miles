class_name DragTrail
extends Node2D
## la-gente-tambien (art-pass "What is dragged has weight"): the two furrows a dragged body or a heavy find
## leaves behind it on dry ground. One node for each thing dragged, with a ring of short marks; it is redrawn
## only while there are marks, stays on the ground while the thing goes on, and does nothing once they are gone.

## A pair of marks every so many pixels, this far apart, this many marks at most.
const EVERY_PX: float = 3.0
const APART_PX: float = 3.0
const MOST: int = 48
const LIFE_S: float = 2.5
## Three steps of fading.
const ALPHAS: PackedFloat32Array = [0.75, 0.5, 0.25]
const COLOUR: Color = Color("c08a5a")
## A jump this long between two frames drags nothing.
const LEAP_PX: float = 24.0
const GROUND_Z: int = -1

## Each mark: its place and its age.
var marks: Array[Vector3] = []
var _last: Vector2 = Vector2.INF
var _gone_px: float = 0.0


func _init() -> void:
	name = &"DragTrail"
	# On the ground, not on the body: it neither follows it nor is drawn with it.
	top_level = true
	z_as_relative = false
	z_index = GROUND_Z


## One frame of a thing whose lowest edge is at `at`, dragged or not.
func step(delta: float, at: Vector2, dragged: bool) -> void:
	if not marks.is_empty():
		for index: int in marks.size():
			marks[index].z += delta
		while not marks.is_empty() and marks[0].z >= LIFE_S:
			marks.remove_at(0)
		queue_redraw()
	var gone: Vector2 = at - _last if _last != Vector2.INF else Vector2.ZERO
	_last = at
	if not dragged or gone == Vector2.ZERO or gone.length() > LEAP_PX:
		_gone_px = 0.0 if not dragged else _gone_px
		return
	_gone_px += gone.length()
	if _gone_px < EVERY_PX or not GroundLook.is_dry(self, at):
		return
	_gone_px = 0.0
	var side: Vector2 = gone.normalized().orthogonal() * APART_PX
	for way: float in [-1.0, 1.0]:
		var place: Vector2 = (at + side * way).round()
		marks.append(Vector3(place.x, place.y, 0.0))
	while marks.size() > MOST:
		marks.remove_at(0)
	queue_redraw()


func _draw() -> void:
	for mark: Vector3 in marks:
		var step_now: int = mini(floori(mark.z / LIFE_S * ALPHAS.size()), ALPHAS.size() - 1)
		draw_rect(Rect2(Vector2(mark.x, mark.y) - global_position, Vector2(2.0, 1.0)), Color(COLOUR, ALPHAS[step_now]))

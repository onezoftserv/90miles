class_name HandsArt
extends RefCounted
## las-manos-en-la-obra (art-pass "A swing, then its blow", "Fishing is seen"): the small pictures of what the
## hands leave in the air and on the water, and the exact turns an item's icon is drawn in when a hand holds it.
## The pictures are frames of fx/hands_frames.tres, built by tools/art/hands.py: 40x40 cells whose anchor is
## the middle. Drawing only.

const FRAMES: SpriteFrames = preload("res://assets/art/fx/hands_frames.tres")
const HALF_CELL: Vector2 = Vector2(20.0, 20.0)
## How far from an icon's middle a hand holds it, along each axis it points.
const GRIP_PX: int = 5


## Draws frame `index` of `name` on `canvas` with its anchor at `at`, mirrored by `flip` (-1 on an axis); an
## index past the last draws nothing.
static func draw(canvas: CanvasItem, name: StringName, index: int, at: Vector2, flip: Vector2 = Vector2.ONE) -> void:
	if index < 0 or index >= FRAMES.get_frame_count(name):
		return
	canvas.draw_set_transform(at.round(), 0.0, flip)
	canvas.draw_texture(FRAMES.get_frame_texture(name, index), -HALF_CELL)
	canvas.draw_set_transform(Vector2.ZERO)


static func frame_count(name: StringName) -> int:
	return FRAMES.get_frame_count(name)


## The quarter turn that takes a picture whose working end is at `tip` (a corner or a side of it, x to the
## right and y down) to point `to`: whole numbers only, so not a pixel is blurred. A mirror is used where a
## turn alone cannot (never for the corners).
static func turned(tip: Vector2i, to: Vector2i) -> Transform2D:
	for quarters: int in 4:
		var x := Vector2i.RIGHT
		var y := Vector2i.DOWN
		for i: int in quarters:
			x = Vector2i(-x.y, x.x)
			y = Vector2i(-y.y, y.x)
		if x * tip.x + y * tip.y == to:
			return Transform2D(Vector2(x), Vector2(y), Vector2.ZERO)
	return Transform2D.IDENTITY


## Draws frame `index` of `name`, drawn pointing right, at `at` pointing `way`: left is its mirror, down and up
## its quarter turns.
static func draw_turned(canvas: CanvasItem, name: StringName, index: int, at: Vector2, way: Vector2i) -> void:
	if index < 0 or index >= FRAMES.get_frame_count(name):
		return
	var turn := Transform2D(Vector2(way), Vector2.DOWN if way.x != 0 else Vector2.RIGHT, at.round())
	canvas.draw_set_transform_matrix(turn)
	canvas.draw_texture(FRAMES.get_frame_texture(name, index), -HALF_CELL)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Draws `icon` held at `hand`, its working end (`tip`, ItemData.tip) towards `to`: the hand closes on the end
## opposite, GRIP_PX from the icon's middle on each axis it points along.
static func draw_held(canvas: CanvasItem, icon: Texture2D, tip: Vector2i, hand: Vector2, to: Vector2i) -> void:
	if icon == null:
		return
	var turn: Transform2D = turned(tip, to)
	turn.origin = (hand + Vector2(to * GRIP_PX)).round()
	canvas.draw_set_transform_matrix(turn)
	canvas.draw_texture(icon, (-icon.get_size() / 2.0).round())
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)

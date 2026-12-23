class_name ThrowStreak
extends Node2D
## las-manos-en-la-obra D2: two short strokes of air behind a weapon thrown from a hand, while it flies: a
## child of the thing's look, so it goes where the look is drawn and is hidden with it. Drawing only;
## `WorldItem` frees it as the thing lands.

const COLOUR: Color = Color8(0xcb, 0xdb, 0xfc)
## Where each stroke starts behind the thing, and how long it is, in px; and how high the thing's middle is.
const STROKES: Array[Vector2] = [Vector2(9.0, 4.0), Vector2(15.0, 3.0)]
const MIDDLE: Vector2 = Vector2(0.0, -4.0)

## The way back to the hand it left.
var back: Vector2 = Vector2.ZERO


## Hangs one behind what `look` draws, thrown from `gap` px away.
static func trail(look: Node2D, gap: Vector2) -> ThrowStreak:
	var streak := ThrowStreak.new()
	streak.back = gap.normalized()
	look.add_child(streak)
	return streak


func _draw() -> void:
	for stroke: Vector2 in STROKES:
		for px: int in int(stroke.y):
			draw_rect(Rect2((MIDDLE + back * (stroke.x + px)).floor(), Vector2.ONE), COLOUR)

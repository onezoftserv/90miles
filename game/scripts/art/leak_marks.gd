class_name LeakMarks
extends RefCounted
## body-tells "Leak drip": the drop glyph an open leak is marked with, over the leak on the deck
## and beside the raft chip, so the two read as the same thing. 5×6 px, drawn from rects.

const SIZE: Vector2 = Vector2(5.0, 6.0)
## The pixels between two drops in a row.
const GAP_PX: float = 2.0
const ROWS: Array[Rect2] = [
	Rect2(2.0, 0.0, 1.0, 1.0), Rect2(1.0, 1.0, 3.0, 1.0), Rect2(0.0, 2.0, 5.0, 3.0), Rect2(1.0, 5.0, 3.0, 1.0),
]


## Draws one drop on `canvas` with its top left at `at`, in `colour` on the HUD's dark outline.
static func draw_drop(canvas: CanvasItem, at: Vector2, colour: Color) -> void:
	for row: Rect2 in ROWS:
		canvas.draw_rect(Rect2(at + row.position - Vector2.ONE, row.size + Vector2(2.0, 2.0)), HudStyle.OUTLINE)
	for row: Rect2 in ROWS:
		canvas.draw_rect(Rect2(at + row.position, row.size), colour)
	# The glint.
	canvas.draw_rect(Rect2(at + Vector2(1.0, 2.0), Vector2.ONE), HudStyle.CREAM)


## How many drops a row beside the chip shows for `open` leaks, at most `most`.
static func shown_count(open: int, most: int) -> int:
	return clampi(open, 0, maxi(most, 0))


## The top left of drop `index` in a row that starts at `start`.
static func place(start: Vector2, index: int) -> Vector2:
	return start + Vector2(float(index) * (SIZE.x + GAP_PX), 0.0)

class_name PhotoMount
extends Control
## la-vitrina: the four paper corners that hold a picture on the page, over the picture's own; with nothing to
## hold, `empty`, also the dashes of the place it will have. Drawing only, over its whole rect. The same with
## exactly one player offline.

const CORNER_PX: int = 11
const EDGE: Color = Color("#45283c")
const PAPER: Color = Color("#d9a066")
const LIGHT: Color = Color("#eec39a")
const DASH: Color = Color("#c08a5a")
const DASH_PX: float = 6.0
const INSET_PX: float = 7.0

var empty: bool = false:
	set(value):
		empty = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if empty:
		_draw_place(Rect2(Vector2.ZERO, size).grow(-INSET_PX))
	for corner: int in 4:
		var right: bool = corner % 2 == 1
		var low: bool = corner >= 2
		for row: int in CORNER_PX:
			var long: float = float(CORNER_PX - row)
			var y: float = size.y - 1.0 - row if low else float(row)
			_dash(right, y, long, PAPER)
			# Every corner has its dark edge to the page and to the picture, and the fold takes the light at the top.
			if row == 0:
				_dash(right, y, long, EDGE)
			elif row == 1 and not low:
				_dash(right, y, long, LIGHT)
			var last: float = size.x - long if right else long - 1.0
			draw_rect(Rect2(last, y, 1.0, 1.0), EDGE)
			draw_rect(Rect2(size.x - 1.0 if right else 0.0, y, 1.0, 1.0), EDGE)


func _dash(right: bool, y: float, long: float, colour: Color) -> void:
	draw_rect(Rect2(size.x - long if right else 0.0, y, long, 1.0), colour)


func _draw_place(place: Rect2) -> void:
	var x: float = place.position.x
	while x < place.end.x:
		var long: float = minf(DASH_PX, place.end.x - x)
		draw_rect(Rect2(x, place.position.y, long, 1.0), DASH)
		draw_rect(Rect2(x, place.end.y - 1.0, long, 1.0), DASH)
		x += DASH_PX * 2.0
	var y: float = place.position.y
	while y < place.end.y:
		var tall: float = minf(DASH_PX, place.end.y - y)
		draw_rect(Rect2(place.position.x, y, 1.0, tall), DASH)
		draw_rect(Rect2(place.end.x - 1.0, y, 1.0, tall), DASH)
		y += DASH_PX * 2.0

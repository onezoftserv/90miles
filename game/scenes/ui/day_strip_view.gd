class_name DayStripView
extends Control
## hud-clarity, ui-shell "Clock strip": the day drawn as a 74×7 box, a 1 px dark outline round the
## DayStrip parts, with a 2×7 sun-yellow marker at the time of day that stands over the outline at
## top and bottom, edged in the outline colour so it reads on the sand and the sun-orange.
## que-se-vea-de-lejos: where it is given more room (large letters) the day is drawn twice as wide, and the marker with it.

const BOX_SIZE: Vector2i = Vector2i(DayStrip.STRIP_PX + 2, 7)
const MARKER_WIDTH: int = 2
## How tall it is along the foot of a window.
const LARGE_PX: float = 5.0

## The marker's column inside the strip (DayStrip.marker_px).
var marker_px: int = 0
var _parts: Array[DayStrip.Part] = DayStrip.parts()
var _wide: bool = false


func _ready() -> void:
	custom_minimum_size = Vector2(BOX_SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Moves the marker to `seconds` since dawn; redraws only when its column changes.
func show_time(seconds: float) -> void:
	var px: int = DayStrip.marker_px(seconds)
	if px == marker_px:
		return
	marker_px = px
	queue_redraw()


## Lies along the foot of a window (`wide`), twice as wide and LARGE_PX tall, or in its row.
func lie(wide: bool) -> void:
	_wide = wide
	custom_minimum_size = Vector2(DayStrip.STRIP_PX * 2 + 2, LARGE_PX) if wide else Vector2(BOX_SIZE)
	queue_redraw()


func _draw() -> void:
	var by: float = 2.0 if _wide else 1.0
	var from: float = floorf((size.x - DayStrip.STRIP_PX * by - 2.0) / 2.0) if _wide else 0.0
	var tall: float = LARGE_PX if _wide else float(BOX_SIZE.y)
	var top: float = 0.0 if _wide else floorf((size.y - tall) / 2.0)
	# At the window's foot its own dark is the outline under the strip.
	var inner: float = tall - (1.0 if _wide else 2.0)
	draw_rect(Rect2(from, top, DayStrip.STRIP_PX * by + 2.0, tall), HudStyle.OUTLINE)
	for part: DayStrip.Part in _parts:
		draw_rect(Rect2(from + 1.0 + part.from_px * by, top + 1.0, (part.to_px - part.from_px) * by, inner), DayStrip.COLORS[part.key])
	var wide: float = MARKER_WIDTH * by
	var x: float = from + 1.0 + minf(marker_px * by, DayStrip.STRIP_PX * by - wide)
	draw_rect(Rect2(x - 1.0, top + 1.0, wide + 2.0, inner), HudStyle.OUTLINE)
	draw_rect(Rect2(x, top, wide, tall), HudStyle.SUN)

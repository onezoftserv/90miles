class_name HudRing
extends Control
## The interact prompt's 10×10 px hold ring (inventory-hud "Hold ring", design D1): a faint circle
## that fills clockwise from the top, in the HUD's sun yellow, as a held press counts down. It takes
## neither clicks nor focus.
## la-pantalla-responde: a hold let go before its end drains in DRAIN_S on the drawing; `value` is the
## true one at once.
## faena-ajena: BodyMarks draws the same ring over a teammate who holds (`draw_on`).

const SIZE: Vector2 = Vector2(10.0, 10.0)
const WIDTH: float = 2.0
const POINTS: int = 24
const FILL_COLOR: Color = HudStyle.SUN
const TRACK_COLOR: Color = HudStyle.TRACK
const DRAIN_S: float = 0.1

## How much of the hold has passed, 0 to 1.
var value: float = 0.0
# What a hold let go still shows of itself, and how much of it goes in a second.
var _draining: float = 0.0
var _drain_per_s: float = 0.0


func _init() -> void:
	size = SIZE
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	set_process(false)


func set_value(next: float) -> void:
	var clamped: float = clampf(next, 0.0, 1.0)
	if clamped == value:
		return
	_draining = value if clamped == 0.0 and value < 1.0 and is_visible_in_tree() else 0.0
	_drain_per_s = _draining / DRAIN_S
	set_process(_draining > 0.0)
	value = clamped
	queue_redraw()


func _process(delta: float) -> void:
	_draining = maxf(_draining - delta * _drain_per_s, 0.0)
	set_process(_draining > 0.0)
	queue_redraw()


func _draw() -> void:
	draw_on(self, Vector2.ZERO, maxf(value, _draining))


## Draws a ring `fill` full (0 to 1) on `canvas`, its SIZE box's top-left corner at `corner`.
static func draw_on(canvas: CanvasItem, corner: Vector2, fill: float) -> void:
	var center: Vector2 = corner + SIZE / 2.0
	var radius: float = (SIZE.x - WIDTH) / 2.0
	canvas.draw_arc(center, radius, 0.0, TAU, POINTS, TRACK_COLOR, WIDTH)
	var amount: float = clampf(fill, 0.0, 1.0)
	if amount > 0.0:
		var start: float = -PI / 2.0
		canvas.draw_arc(center, radius, start, start + TAU * amount, POINTS, FILL_COLOR, WIDTH)

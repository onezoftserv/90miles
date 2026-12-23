class_name StillDrip
extends Node2D
## la-candela-viva (art-pass "What cooks shows its heat"): the drop of a solar still at work, a child of
## it: it swells under the sheet, falls into the jug and leaves a ring, once every EVERY_S, only while the still
## counts sun. Drawing only.

## The drop has reached the cup.
signal dropped

const EVERY_S: float = 2.0
const SWELL_S: float = 0.35
const FALL_S: float = 0.3
const RING_S: float = 0.25
const FPS: float = 12.0
## Where the drop hangs and where the water is, from the still.
const FROM: Vector2 = Vector2(0.0, -10.0)
const TO_Y: float = -3.0
const WATER: Color = Color("#5fcde4")
const DEEP_WATER: Color = Color("#639bff")
const GLINT: Color = Color("#ffffff")

var _clock_s: float = 0.0
var _step: int = -1


func _init() -> void:
	name = &"Drip"
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	var dripping: bool = get_parent().get(&"dripping") == true
	if not dripping and _step == -1:
		return
	var before: int = floori((_clock_s - SWELL_S - FALL_S) / EVERY_S)
	_clock_s = _clock_s + delta if dripping else 0.0
	if dripping and floori((_clock_s - SWELL_S - FALL_S) / EVERY_S) > before:
		dropped.emit()
	var now: int = floori(_clock_s * FPS) if dripping else -1
	if now != _step:
		_step = now
		queue_redraw()


func _draw() -> void:
	if _step < 0:
		return
	var t: float = fposmod(_clock_s, EVERY_S)
	if t < SWELL_S:
		draw_rect(Rect2(FROM, Vector2(1.0, 1.0 if t < SWELL_S / 2.0 else 2.0)), WATER)
	elif t < SWELL_S + FALL_S:
		var share: float = (t - SWELL_S) / FALL_S
		var y: float = roundf(lerpf(FROM.y + 1.0, TO_Y - 1.0, share * share))
		draw_rect(Rect2(FROM.x, y, 1.0, 1.0), WATER)
		draw_rect(Rect2(FROM.x, y + 1.0, 1.0, 1.0), DEEP_WATER)
	elif t < SWELL_S + FALL_S + RING_S:
		var wide: float = 1.0 if t < SWELL_S + FALL_S + RING_S / 2.0 else 2.0
		for side: float in [-wide, wide]:
			draw_rect(Rect2(FROM.x + side, TO_Y, 1.0, 1.0), GLINT)

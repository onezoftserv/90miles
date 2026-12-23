class_name CandleFlame
extends Node2D
## la-candela-viva (art-pass "Flames are the brightest thing at night"): the flame of a candle's own
## picture, drawn over it in its own colours whatever the night is: three pixels, whose tip leaps and leans, and
## the little of the night a candle opens. It is no light: it holds nothing back and shows nobody. A child of the
## prop, its origin the foot of the flame. Drawing only.

## A step of the night's own edge (NightDarkness) round the flame: less, and even the flame stays under it.
const GLOW_PX: float = 24.0
const FPS: float = 6.0
## Where the tip is at each step: to its side, and whether it leaps over the flame's own three pixels.
const TIPS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 0), Vector2i(-1, 1), Vector2i(0, 1)]

var lit: bool = false:
	set(value):
		if value == lit:
			return
		lit = value
		visible = value
		set_process(value)
		queue_redraw()
var _clock_s: float = 0.0
var _shown: int = -1


func _init() -> void:
	name = &"CandleFlame"
	add_to_group(&"art_view")
	add_to_group(WindowLights.GROUP)
	material = CandelaArt.bright()
	visible = false
	set_process(false)


func _process(delta: float) -> void:
	_clock_s += delta
	if beat() != _shown:
		_shown = beat()
		queue_redraw()


## Which of the tips it shows now; with "Reducir destellos" the leaning goes on and only its pace drops.
func beat() -> int:
	return posmod(floori(_clock_s * (FPS / 3.0 if HurtCues.reduce_flashes else FPS)), TIPS.size())


func glints() -> Array[Vector3]:
	var found: Array[Vector3] = []
	if lit and is_visible_in_tree():
		found.append(Vector3(global_position.x, global_position.y, GLOW_PX))
	return found


func _draw() -> void:
	draw_rect(Rect2(0.0, -1.0, 1.0, 1.0), CandelaArt.FLAME)
	draw_rect(Rect2(0.0, -3.0, 1.0, 2.0), CandelaArt.HEART)
	var tip: Vector2i = TIPS[beat()]
	if tip.y > 0:
		draw_rect(Rect2(float(tip.x), -4.0, 1.0, 1.0), CandelaArt.FLAME)

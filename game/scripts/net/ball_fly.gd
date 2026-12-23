class_name BallFly
extends Node2D
## al-bate: a pitched or batted ball in the air, with its shadow under it. A pitch draws a ring that closes
## on its batter as it arrives; a batted ball marks where it will come down, for whoever runs to catch it.
## Drawing only, in the session's own coordinates; it frees itself.

const HANDS_PX: float = 12.0
const RING_FROM_PX: float = 22.0
const RING_TO_PX: float = 7.0
const RING: Color = Color(1.0, 0.95, 0.6, 0.9)
const RING_EDGE: Color = Color(0.12, 0.08, 0.1, 0.8)
const SHADOW: Color = Color(0.0, 0.0, 0.0, 0.35)

var from: Vector2 = Vector2.ZERO
var to: Vector2 = Vector2.ZERO
var life_s: float = 1.0
var hop_px: float = 0.0
var texture: Texture2D = null
## The batter a pitch's ring closes on, or null.
var closes_on: Node2D = null
var marks_spot: bool = false

var _age_s: float = 0.0


func _init() -> void:
	z_index = 3


func _ready() -> void:
	position = from


func _process(delta: float) -> void:
	step(delta)


## One frame of `delta` seconds of the flight.
func step(delta: float) -> void:
	_age_s += delta
	if _age_s >= life_s:
		queue_free()
		return
	position = from.lerp(to, progress())
	queue_redraw()


## The share of its flight done, 0 to 1.
func progress() -> float:
	return clampf(_age_s / maxf(life_s, 0.001), 0.0, 1.0)


func _draw() -> void:
	var t: float = progress()
	draw_circle(Vector2.ZERO, 3.0, SHADOW)
	if marks_spot:
		_draw_ring(to - position, RING_TO_PX)
	if is_instance_valid(closes_on):
		_draw_ring(closes_on.position - position - Vector2(0.0, HANDS_PX), lerpf(RING_FROM_PX, RING_TO_PX, t))
	var up := Vector2(0.0, -HANDS_PX * (1.0 if not marks_spot else 1.0 - t) - sin(PI * t) * hop_px)
	if texture != null:
		draw_texture(texture, up - texture.get_size() / 2.0)
	else:
		draw_rect(Rect2(up - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), Color(0.95, 0.92, 0.84))


# Light on a dark edge, so that it reads on sand, on grass and at night.
func _draw_ring(at: Vector2, radius: float) -> void:
	draw_arc(at, radius, 0.0, TAU, 28, RING_EDGE, 3.0)
	draw_arc(at, radius, 0.0, TAU, 28, RING, 1.0)

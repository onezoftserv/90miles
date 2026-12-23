class_name TakeFly
extends Node2D
## el-recogido (Don't Starve Together's pick-up, where the thing flies into the hands): where an
## item was taken, its icon flies to the player who took it and shrinks into them, on every peer.
## Drawing only; it frees itself.

const LIFE_S: float = 0.22
## Where on the body it ends (the hands), from the body's feet.
const HANDS: Vector2 = Vector2(0.0, -12.0)
const END_SCALE: float = 0.4
const HOP_PX: float = 6.0

var from: Vector2 = Vector2.ZERO
var target: Node2D = null
var texture: Texture2D = null
## ahi-te-va: a throw is longer in the air and goes higher.
var life_s: float = LIFE_S
var hop_px: float = HOP_PX

var _age_s: float = 0.0


func _init() -> void:
	z_index = 3


func _ready() -> void:
	global_position = from


func _process(delta: float) -> void:
	step(delta)


## One frame of `delta` seconds of the flight.
func step(delta: float) -> void:
	_age_s += delta
	if _age_s >= life_s or target == null or not is_instance_valid(target):
		# el-rebote: the hands close on it, the body dips.
		if _age_s >= life_s and is_instance_valid(target):
			var look := target.get_node_or_null(^"Look")
			if look != null and look.has_method(&"bounce_take"):
				look.call(&"bounce_take")
		queue_free()
		return
	var t: float = clampf(_age_s / life_s, 0.0, 1.0)
	var to: Vector2 = target.global_position + HANDS
	global_position = from.lerp(to, t * t) + Vector2(0.0, -sin(PI * t) * hop_px)
	scale = Vector2.ONE * lerpf(1.0, END_SCALE, t)
	queue_redraw()


## The share of its flight done, 0 to 1.
func progress() -> float:
	return clampf(_age_s / life_s, 0.0, 1.0)


func _draw() -> void:
	if texture != null:
		draw_texture(texture, -texture.get_size() / 2.0)
	else:
		draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), Color(0.95, 0.92, 0.84))

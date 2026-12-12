class_name BuildPuff
extends Node2D
## el-polvo (Don't Starve Together's build puff): where a build finishes, a ring of sand-coloured
## dust opens and fades, and the new structure's look lands with a squash that springs back
## (BodyBounce), on every peer that saw the work. Drawing only: it scales the look, never the
## structure, and frees itself.

const LIFE_S: float = 0.55
const COLOR: Color = Color(0.93, 0.85, 0.66, 0.9)
const RADIUS_PX: Vector2 = Vector2(4.0, 18.0)
const PUFFS: int = 8
## The landing's squash share (a spring kick).
const LAND_KICK: float = 0.3

## The new structure's look, which lands; null for a puff alone (a client before the spawner
## brings the structure).
var look: Node2D = null
var bounce: BodyBounce = BodyBounce.new()
var _age_s: float = 0.0


func _init() -> void:
	z_index = 2


func _ready() -> void:
	if is_instance_valid(look):
		bounce.kick(LAND_KICK)
		look.scale = bounce.scale(0.0)


func _process(delta: float) -> void:
	step(delta)


## One frame of `delta` seconds.
func step(delta: float) -> void:
	_age_s += delta
	bounce.step(delta, false)
	if is_instance_valid(look):
		look.scale = bounce.scale(0.0) if _age_s < LIFE_S else Vector2.ONE
	if _age_s >= LIFE_S:
		queue_free()
		return
	queue_redraw()


## The share of its life gone, 0 to 1.
func progress() -> float:
	return clampf(_age_s / LIFE_S, 0.0, 1.0)


func _draw() -> void:
	var t: float = progress()
	var radius: float = lerpf(RADIUS_PX.x, RADIUS_PX.y, 1.0 - (1.0 - t) * (1.0 - t))
	var color := COLOR
	color.a *= 1.0 - t
	for i: int in PUFFS:
		var angle: float = TAU * (float(i) + 0.5) / float(PUFFS)
		draw_circle((Vector2(cos(angle), sin(angle) * 0.5) * radius).round(), roundf(2.5 * (1.0 - t)) + 1.0, color)

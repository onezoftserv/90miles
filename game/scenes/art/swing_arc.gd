class_name SwingArc
extends Node2D
## la-pelea: a swing drawn on every peer, a short white arc from the swinger towards what it swung
## at (or the way it faces on a miss), with an anticipation lean before it. Drawing only; it frees
## itself.

const COLOR: Color = Color(1.0, 1.0, 0.95, 0.95)
const MISS_COLOR: Color = Color(0.85, 0.85, 0.85, 0.6)
const RADIUS_PX: float = 11.0
const SPREAD: float = 1.6

## el-golpe: the icon of what was swung (null: a bare hand), drawn in the hand at the arc's leading
## edge so the tool itself sweeps through the swing.
const WEAPON_SCALE: float = 0.75
## How far from the shoulder the tool's middle is drawn, as a share of the arc's radius.
const WEAPON_REACH: float = 0.7

var direction: Vector2 = Vector2.RIGHT
var landed: bool = false
var weapon: Texture2D = null
var life_s: float = PeleaTuning.standard().swing_s
var _age_s: float = 0.0


func _init() -> void:
	z_index = 3


func _ready() -> void:
	# el-rebote: the swinger lunges into the swing (a stretch on its drawn body).
	var look := get_parent().get_node_or_null(^"Look") if get_parent() != null else null
	# la-gente-se-mueve: a miss has nobody to point at, so it goes the way the body is drawn facing.
	if direction == Vector2.ZERO:
		direction = look.call(&"facing_way") as Vector2 if look != null and look.has_method(&"facing_way") else Vector2.DOWN
	if look != null and look.has_method(&"bounce_swing"):
		look.call(&"bounce_swing", direction.normalized())


func _process(delta: float) -> void:
	_age_s += delta
	if _age_s >= life_s:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t: float = clampf(_age_s / life_s, 0.0, 1.0)
	var mid: float = direction.angle()
	var sweep: float = lerpf(-SPREAD / 2.0, SPREAD / 2.0, t)
	var color := COLOR if landed else MISS_COLOR
	color.a *= 1.0 - t * 0.6
	draw_arc(Vector2(0, -8), RADIUS_PX, mid - SPREAD / 2.0, mid + sweep, 8, color, 2.0)
	if weapon != null:
		var at: float = mid + sweep
		draw_set_transform(Vector2(0, -8) + Vector2.from_angle(at) * RADIUS_PX * WEAPON_REACH, at + PI / 4.0, Vector2.ONE * WEAPON_SCALE)
		draw_texture(weapon, -weapon.get_size() / 2.0)
		draw_set_transform(Vector2.ZERO)


## el-golpe: where the swung tool is drawn now, relative to the swinger (tests read it), or null with
## a bare hand.
func weapon_point() -> Variant:
	if weapon == null:
		return null
	var t: float = clampf(_age_s / life_s, 0.0, 1.0)
	var at: float = direction.angle() + lerpf(-SPREAD / 2.0, SPREAD / 2.0, t)
	return Vector2(0, -8) + Vector2.from_angle(at) * RADIUS_PX * WEAPON_REACH

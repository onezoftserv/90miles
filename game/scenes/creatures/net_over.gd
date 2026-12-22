class_name NetOver
extends Node2D
## enredado: the thrown net drawn over a tangled creature, on every peer (its parent's synced
## `tangled`). Drawing only: it reads the creature and changes nothing.

const NODE_NAME: StringName = &"NetOver"
const SIZE: Vector2 = Vector2(18, 12)
const STEP_PX: float = 4.0
const CORD: Color = Color(0.93, 0.89, 0.74, 0.9)
const KNOT: Color = Color(0.35, 0.27, 0.2, 0.9)


func _init() -> void:
	name = NODE_NAME
	z_index = 1
	visible = false


func _process(_delta: float) -> void:
	var creature := get_parent()
	var shown: bool = is_instance_valid(creature) and creature.get(&"tangled") == true
	if shown:
		position = CreatureLook.offset_of(creature)
	if shown != visible:
		visible = shown
		queue_redraw()


func _draw() -> void:
	var top_left: Vector2 = Vector2(-SIZE.x / 2.0, -SIZE.y + 2.0)
	var x: float = 0.0
	while x <= SIZE.x:
		draw_line(top_left + Vector2(x, 0), top_left + Vector2(x, SIZE.y), CORD, 1.0)
		x += STEP_PX
	var y: float = 0.0
	while y <= SIZE.y:
		draw_line(top_left + Vector2(0, y), top_left + Vector2(SIZE.x, y), CORD, 1.0)
		y += STEP_PX
	for corner: Vector2 in [Vector2.ZERO, Vector2(SIZE.x, 0), Vector2(0, SIZE.y), SIZE]:
		draw_rect(Rect2(top_left + corner - Vector2.ONE, Vector2(2, 2)), KNOT)

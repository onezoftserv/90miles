class_name TendMark
extends Node2D
## la-gente-tambien (art-pass "What a companion gives is seen"): a small green cross that goes up beside whoever a
## companion's care does good to, and is gone. A child of the player's body, in whole pixels, twelve pictures a second
## at most. Drawing only.

const NODE_NAME: StringName = &"TendMark"
const HZ: float = 8.0
const PICTURES: int = 9
## Beside the shoulder, clear of the name and of what hangs over the head.
const FROM: Vector2 = Vector2(8.0, -14.0)
const INK: Color = Color("222034")
const GREEN: Color = Color("6abe30")
const PALE: Color = Color("99e550")

var _age_s: float = 0.0


## A cross from `body`; the one it already has begins again.
static func over(body: Node2D) -> TendMark:
	var made := body.get_node_or_null(NodePath(NODE_NAME)) as TendMark
	if made == null or made.is_queued_for_deletion():
		made = TendMark.new()
		made.name = NODE_NAME
		body.add_child(made)
	made._age_s = 0.0
	made._show()
	return made


func _init() -> void:
	z_index = 1
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	var before: int = picture()
	_age_s += delta
	if picture() >= PICTURES:
		queue_free()
		return
	_place()
	if picture() != before:
		queue_redraw()


## Which picture shows now.
func picture() -> int:
	return floori(_age_s * HZ)


func _show() -> void:
	_place()
	queue_redraw()


# cada-nombre-se-lee: beside the figure wherever it is drawn, in every frame: between two of its pictures it was at the
# feet, and so it blinked from the one to the other.
func _place() -> void:
	var body := get_parent() as PlayerBody
	position = FROM - Vector2(0.0, float(picture())) + (DragLook.off_of(body).round() if body != null else Vector2.ZERO)


func _draw() -> void:
	# Its last pictures are smaller: it does not fade.
	var arm: float = 2.0 if picture() < PICTURES - 3 else 1.0
	for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN] as Array[Vector2]:
		var half: Vector2 = way * arm
		draw_rect(Rect2(-half - Vector2.ONE, half * 2.0 + Vector2.ONE * 3.0), INK)
	for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN] as Array[Vector2]:
		var half: Vector2 = way * arm
		draw_rect(Rect2(-half, half * 2.0 + Vector2.ONE), GREEN)
	draw_rect(Rect2(Vector2.ZERO, Vector2.ONE), PALE)

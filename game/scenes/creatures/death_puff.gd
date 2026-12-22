class_name DeathPuff
extends Node2D
## la-pelea: where a creature died, a short ring of dust that opens and fades on every peer. Drawing
## only; it frees itself. las-manos-en-la-obra D1: a creature killed by a swing is freed on the tick of the hit,
## before the stroke is seen, so its last frame stands here until the blow lands, and the dust opens then.

const LIFE_S: float = 0.45
const COLOR: Color = Color(0.95, 0.92, 0.84, 0.9)
const RADIUS_PX: Vector2 = Vector2(3.0, 12.0)
## The dead creature is the one of its kind this near the place.
const NEAR_PX: float = 12.0

var _age_s: float = 0.0
var _body: AtlasTexture = null
var _body_rect: Rect2 = Rect2()
var _waits: bool = true
var _waited: bool = false


func _init() -> void:
	z_index = 2


## Keeps the last frame of the creature of `id` that died at `at` (global pixels), from `creatures`' children.
func stand(creatures: Node, at: Vector2, id: StringName) -> void:
	for node: Node in creatures.get_children():
		var creature := node as Creature
		if creature == null or creature.data == null or not (creature.slain or creature.data.id == id) or creature.global_position.distance_to(at) > NEAR_PX:
			continue
		var look := creature.get_node_or_null(^"Look") as CreatureLook
		if look == null or not look.sprite.visible or look.sprite.sprite_frames == null:
			return
		_body = look.sprite.sprite_frames.get_frame_texture(look.sprite.animation, look.sprite.frame) as AtlasTexture
		if _body == null:
			return
		var size: Vector2 = _body.get_size()
		_body_rect = Rect2((look.sprite.global_position - at - size / 2.0).round(), Vector2(-size.x if look.sprite.flip_h else size.x, size.y))
		return


func _process(delta: float) -> void:
	if _waits:
		_waits = SwingArc.until_blow(self, global_position) > 0.0
		queue_redraw()
		if _waits:
			_waited = true
			return
		if _waited and get_parent() is Node2D:
			# Its own spark (HitFlash) went with it.
			var spark := HitSpark.new()
			get_parent().add_child(spark)
			spark.global_position = global_position + spark.position
	_age_s += delta
	if _age_s >= LIFE_S:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if _waits:
		if _body != null:
			draw_texture_rect(_body, _body_rect, false)
		return
	var t: float = clampf(_age_s / LIFE_S, 0.0, 1.0)
	var radius: float = lerpf(RADIUS_PX.x, RADIUS_PX.y, t)
	var color := COLOR
	color.a *= 1.0 - t
	for i: int in 6:
		var angle: float = TAU * float(i) / 6.0
		draw_circle(Vector2(cos(angle), sin(angle) * 0.6) * radius + Vector2(0, -4), 2.0 * (1.0 - t) + 0.5, color)

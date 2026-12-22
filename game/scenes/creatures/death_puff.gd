class_name DeathPuff
extends Node2D
## la-pelea: where a creature died, a short ring of dust that opens and fades on every peer. Drawing
## only; it frees itself.

const LIFE_S: float = 0.45
const COLOR: Color = Color(0.95, 0.92, 0.84, 0.9)
const RADIUS_PX: Vector2 = Vector2(3.0, 12.0)

## los-rincones: it was a thing that came apart (a camp piece taken down, or taken by the storm), not an animal.
var of_thing: bool = false

var _age_s: float = 0.0


func _init() -> void:
	z_index = 2


func _process(delta: float) -> void:
	_age_s += delta
	if _age_s >= LIFE_S:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t: float = clampf(_age_s / LIFE_S, 0.0, 1.0)
	var radius: float = lerpf(RADIUS_PX.x, RADIUS_PX.y, t)
	var color := COLOR
	color.a *= 1.0 - t
	for i: int in 6:
		var angle: float = TAU * float(i) / 6.0
		draw_circle(Vector2(cos(angle), sin(angle) * 0.6) * radius + Vector2(0, -4), 2.0 * (1.0 - t) + 0.5, color)

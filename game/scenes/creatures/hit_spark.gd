class_name HitSpark
extends Node2D
## el-chispazo (Don't Starve Together's hit sparks): a struck creature shows a small four-ray star
## over its body for an instant, big for the first half and small for the second, then frees itself.
## It is made beside the creature (in its parent), so the creature's white flash leaves it alone.
## Made by HitFlash from the synced `hit_serial`, so every peer draws it. Drawing only.

const LIFE_S: float = 0.14
## Over the body: this far above the creature's origin (its feet), and to one side by turns.
const RISE_PX: float = 7.0
const SIDE_PX: float = 3.0
const RAY_BIG_PX: int = 4
const RAY_SMALL_PX: int = 2
const CORE: Color = Color(1.0, 0.98, 0.85)
const EDGE: Color = Color(0.13, 0.11, 0.18)
## Drawn over sprites, under the HUD.
const Z: int = 30

var age_s: float = 0.0


func _init(side: float = 1.0) -> void:
	position = Vector2(SIDE_PX * side, -RISE_PX)
	z_index = Z


func _process(delta: float) -> void:
	step(delta)


## Ages the spark; it frees itself at LIFE_S.
func step(delta: float) -> void:
	age_s += delta
	if age_s >= LIFE_S:
		queue_free()
	else:
		queue_redraw()


## The length of each ray now, in whole pixels.
func ray_px() -> int:
	return RAY_BIG_PX if age_s < LIFE_S / 2.0 else RAY_SMALL_PX


func _draw() -> void:
	var ray: int = ray_px()
	# A dark 1 px edge round a cream plus, as the outlines of the art direction.
	draw_rect(Rect2(-ray - 1, -2, ray * 2 + 3, 3), EDGE)
	draw_rect(Rect2(-2, -ray - 1, 3, ray * 2 + 3), EDGE)
	draw_rect(Rect2(-ray, -1, ray * 2 + 1, 1), CORE)
	draw_rect(Rect2(-1, -ray, 1, ray * 2 + 1), CORE)

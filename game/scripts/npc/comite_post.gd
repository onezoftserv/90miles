class_name ComitePost
extends Node2D
## comite-del-cayo: the post beside its keeper, drawn on every peer (a child of the keeper's
## body, so it goes with it): a porch post with a lamp and, while the lamp is lit, the pool of
## light on the ground. Drawing only: the host's rule reads the data and the clock, never this.

const NODE_NAME: StringName = &"ComitePost"
const WOOD: Color = Color("#663931")
const ROOF: Color = Color("#8f563b")
const BOARD: Color = Color("#eec39a")
const LAMP_OFF: Color = Color("#847e87")
const LAMP_ON: Color = Color("#fbf236")

var data: ComiteData
## The sky the lamp follows; null in a bare rig (the lamp stays off).
var sky: WorldSky
## Somebody was seen in the light (the keeper's state as the host said).
var alarmed: bool = false:
	set(value):
		alarmed = value
		queue_redraw()
var _lit: bool = false


func _init() -> void:
	name = NODE_NAME
	# The pool lies on the ground, under the people.
	z_index = -1


func _process(_delta: float) -> void:
	var now: bool = is_lit()
	if now != _lit:
		_lit = now
		queue_redraw()


## Whether the lamp is lit now.
func is_lit() -> bool:
	return data != null and sky != null and sky.clock != null and data.lit(sky.clock.phase())


func _draw() -> void:
	if data == null:
		return
	var lamp: Vector2 = data.lamp_offset_tiles * float(IslandLayout.TILE)
	if _lit:
		var reach: float = data.light_tiles(sky.clock.phase()) * float(IslandLayout.TILE)
		var tint: Color = data.alarm_color if alarmed else data.light_color
		draw_circle(lamp, reach, tint)
		draw_circle(lamp, reach * 0.55, tint)
		draw_arc(lamp, reach, 0.0, TAU, 48, Color(tint, minf(tint.a * 2.5, 1.0)), 1.0)
	# The porch: two posts, a plank roof, the board, the lamp under the eave.
	draw_rect(Rect2(lamp + Vector2(-7.0, -22.0), Vector2(2.0, 22.0)), WOOD)
	draw_rect(Rect2(lamp + Vector2(5.0, -22.0), Vector2(2.0, 22.0)), WOOD)
	draw_rect(Rect2(lamp + Vector2(-9.0, -25.0), Vector2(18.0, 4.0)), ROOF)
	draw_rect(Rect2(lamp + Vector2(-5.0, -19.0), Vector2(10.0, 5.0)), BOARD)
	draw_rect(Rect2(lamp + Vector2(-1.0, -13.0), Vector2(3.0, 3.0)), LAMP_ON if _lit else LAMP_OFF)

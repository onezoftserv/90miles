class_name ComitePost
extends Node2D
## comite-del-cayo: the post beside its keeper, drawn on every peer (a child of the keeper's
## body, so it goes with it): a porch post with a lamp and, while the lamp is lit, the pool of
## light on the ground. The porch is its own frame (art-objetos: `dark`, `lit`), standing on the
## lamp's place. Drawing only: the host's rule reads the data and the clock, never this.

const NODE_NAME: StringName = &"ComitePost"
const ART: SpriteFrames = preload("res://assets/art/structures/comite_post_frames.tres")
const ART_FOOT_PX: float = 0.0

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
	# The porch: two posts, a plank roof, the board, the bulb under the eave.
	PropLook.draw(self, ART, look(), ART_FOOT_PX, lamp)


## art-objetos: the porch's frame, its bulb `lit` while the lamp is, else `dark`.
func look() -> StringName:
	return &"lit" if _lit else &"dark"

class_name ComitePost
extends Node2D
## comite-del-cayo: the post beside its keeper, drawn on every peer (a child of the keeper's
## body, so it goes with it): a porch post with a lamp and, while the lamp is lit, the pool of
## light on the ground. The porch is its own frame (art-objetos: `dark`, `lit`), standing on the
## lamp's place. los-trastos-del-monte: the pool lies on the ground under the people (`Pool`); the porch is two
## people tall, sorts with them on its keeper's row, behind its keeper, and opens round whoever stands behind it
## (`Porch`). Drawing only: the host's rule reads the data and the clock, never this.

const NODE_NAME: StringName = &"ComitePost"
const ART: SpriteFrames = preload("res://assets/art/structures/comite_post_frames.tres")
const ART_FOOT_PX: float = 0.0
## The edge of the light, as parts of its reach: one ring, and two while somebody was seen in it (sin-fiarse-del-color:
## the light only turns from yellow to orange, which not every eye sees).
const CALM_RINGS: Array[float] = [1.0]
const ALARM_RINGS: Array[float] = [1.0, 0.86]
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"

var data: ComiteData
## The sky the lamp follows; null in a bare rig (the lamp stays off).
var sky: WorldSky
## Somebody was seen in the light (the keeper's state as the host said).
var alarmed: bool = false:
	set(value):
		alarmed = value
		pool.queue_redraw()
var pool: Node2D = Node2D.new()
var porch: Sprite2D = Sprite2D.new()
var _lit: bool = false


func _init() -> void:
	name = NODE_NAME
	pool.name = &"Pool"
	pool.z_index = -1
	pool.draw.connect(_draw_pool)
	add_child(pool)
	porch.name = &"Porch"
	porch.centered = false
	porch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	porch.add_to_group(&"art_view")
	add_child(porch)


func _ready() -> void:
	_show()
	# Loaded and not named: SeeThrough knows the players, whose scripts reach this one.
	(load(SEE_THROUGH_PATH) as GDScript).call(&"over", porch)


func _process(_delta: float) -> void:
	var now: bool = is_lit()
	if now != _lit:
		_lit = now
		_show()


## Whether the lamp is lit now.
func is_lit() -> bool:
	return data != null and sky != null and sky.clock != null and data.lit(sky.clock.phase())


# The porch as it is now (two posts, a tin roof, the board, the bulb under the eave), on the lamp's place.
func _show() -> void:
	pool.queue_redraw()
	if data == null:
		return
	porch.texture = PropLook.frame_of(ART, look())
	porch.position = data.lamp_offset_tiles * float(IslandLayout.TILE)
	porch.offset = PropLook.rect_of(ART, look(), ART_FOOT_PX).position


func _draw_pool() -> void:
	if data == null or not _lit:
		return
	var lamp: Vector2 = data.lamp_offset_tiles * float(IslandLayout.TILE)
	var reach: float = data.light_tiles(sky.clock.phase()) * float(IslandLayout.TILE)
	var tint: Color = data.alarm_color if alarmed else data.light_color
	pool.draw_circle(lamp, reach, tint)
	pool.draw_circle(lamp, reach * 0.55, tint)
	for ring: float in rings():
		pool.draw_arc(lamp, reach * ring, 0.0, TAU, 48, Color(tint, minf(tint.a * 2.5, 1.0)), 1.0)


## The rings drawn round the light now, as parts of its reach.
func rings() -> Array[float]:
	return ALARM_RINGS if alarmed else CALM_RINGS


## art-objetos: the porch's frame, its bulb `lit` while the lamp is, else `dark`.
func look() -> StringName:
	return &"lit" if _lit else &"dark"

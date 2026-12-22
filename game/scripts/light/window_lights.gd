class_name WindowLights
extends Node2D
## hay-gente (art-pass "Somebody's home"): the lit windows of a house where people live, a child of its
## building: warm panes and a small pool on the wall and the ground before them, as strong as the sky is
## dark, and a hole of the same size in this peer's night (NightDarkness, `glints`). A house nobody
## lives in has none. It gives no shelter, holds no crab back and shows nobody to a patrol: no rule
## reads it. Drawing only.

const GROUP: StringName = &"night_glints"
const TILE: float = 16.0
const RINGS: PackedFloat32Array = [0.75, 0.5, 0.25]
const ENERGY: float = 0.75
## Under this much dark (StructureLook.darkness, 0 to 1) nobody has lit the lamp yet.
const LIT_FROM: float = 0.45
## Master palette: the lamp behind the glass, and its brighter lower half.
const PANE: Color = Color("#d9a066")
const PANE_BRIGHT: Color = Color("#fbf236")
## What it throws on the wall: a deep orange, so a white wall turns warm instead of burning out.
const GLOW: Color = Color("#df7126")

## The panes, in pixels from the building's origin (its foot, at the middle). Only their glass is lit:
## what a set piece's picture of the same house puts before a window stays before it.
@export var panes: Array[Rect2i] = []
## The colour of the building's dark glass.
@export var glass: Color = Color("#3f3f74")
## The middle of the pool, and how far it reaches.
@export var pool_at: Vector2 = Vector2(0.0, -6.0)
@export_range(0.0, 8.0) var pool_tiles: float = 2.5

## The sky it follows: the game's one unless a test hands its own.
var sky: WorldSky = null
var _pool: PointLight2D = null
var _lit: bool = false
# The building's picture the panes were drawn for.
var _drawn_on: Texture2D = null


func _init() -> void:
	add_to_group(GROUP)
	add_to_group(&"art_view")
	# The panes are lamps: the night's tint does not darken them.
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = bright


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	_pool = PointLight2D.new()
	_pool.name = &"Pool"
	_pool.blend_mode = Light2D.BLEND_MODE_ADD
	_pool.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pool.texture = FireGlow.texture(FireGlow.radius_px(maxf(pool_tiles, 0.5)), RINGS)
	_pool.color = GLOW
	_pool.position = pool_at
	_pool.visible = false
	add_child(_pool)


func _process(_delta: float) -> void:
	var dark: float = StructureLook.darkness(sky)
	var now: bool = dark >= LIT_FROM
	_pool.visible = now
	_pool.energy = ENERGY * dark
	if now != _lit or (now and _picture() != _drawn_on):
		_lit = now
		queue_redraw()


## Whether the lamp is lit now.
func is_lit() -> bool:
	return _lit


## What of the night this peer sees by it, as (x, y, radius) in world pixels: none while it is dark.
func glints() -> Array[Vector3]:
	var found: Array[Vector3] = []
	if _lit and is_visible_in_tree():
		var at: Vector2 = global_transform * pool_at
		found.append(Vector3(at.x, at.y, pool_tiles * TILE))
	return found


## The lit pixels, from the building's origin, each with whether it is of its pane's brighter lower half:
## the panes' own glass as the building's picture shows it now.
func lit_pixels() -> Dictionary[Vector2i, bool]:
	var found: Dictionary[Vector2i, bool] = {}
	var building := get_parent() as Sprite2D
	var picture: Texture2D = _picture()
	if picture == null:
		return found
	var image: Image = picture.get_image()
	var frame := Rect2i(Vector2i.ZERO, image.get_size())
	for pane: Rect2i in panes:
		for y: int in range(pane.position.y, pane.end.y):
			for x: int in range(pane.position.x, pane.end.x):
				var pixel: Vector2i = Vector2i(x, y) - Vector2i(building.offset)
				if frame.has_point(pixel) and image.get_pixelv(pixel).is_equal_approx(glass):
					found[Vector2i(x, y)] = pane.end.y - y <= maxi(pane.size.y / 2, 1)
	return found


func _picture() -> Texture2D:
	var building := get_parent() as Sprite2D
	return building.texture if building != null else null


func _draw() -> void:
	_drawn_on = _picture()
	if not _lit:
		return
	var pixels: Dictionary[Vector2i, bool] = lit_pixels()
	for at: Vector2i in pixels:
		draw_rect(Rect2(at, Vector2.ONE), PANE_BRIGHT.lerp(PANE, 0.35) if pixels[at] else PANE)

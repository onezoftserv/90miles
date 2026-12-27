class_name WindowLights
extends Node2D
## hay-gente (art-pass "Somebody's home"): the lit windows of a house where people live, a child of its
## building: warm panes and a small pool on the wall and the ground before them, as strong as the sky is
## dark, and a hole of the same size in this peer's night (NightDarkness, `glints`). A house nobody
## lives in has none. It gives no shelter, holds no crab back and shows nobody to a patrol: no rule
## reads it. Drawing only.
## la-candela-viva: the houses light one after another as the dark comes, a lamp catches in two steps and then
## breathes, and now and then somebody passes behind the glass.

const GROUP: StringName = &"night_glints"
const TILE: float = 16.0
const RINGS: PackedFloat32Array = [0.75, 0.5, 0.25]
const ENERGY: float = 0.75
## Under this much dark (StructureLook.darkness, 0 to 1) nobody has lit the lamp yet.
const LIT_FROM: float = 0.45
## la-candela-viva: and up to this much later, each house in its own moment.
const LIT_LATER: float = 0.2
## The lamp just lit: the panes are only its darker colour this long.
const CATCH_S: float = 0.15
## An oil lamp's breath, four steps a second; steady at its mean with "Reducir destellos".
const BREATH: PackedFloat32Array = [1.0, 0.96, 1.0, 0.92, 0.98]
const BREATH_FPS: float = 4.0
## Somebody home: a shape this wide crosses behind the panes at this speed, its own width at a time (eleven
## pictures a second), once in so many seconds.
const WHO: Color = Color("#45283c")
const WHO_PX: int = 3
const WHO_PX_S: float = 34.0
const WHO_EVERY_S: Vector2 = Vector2(9.0, 20.0)
const NOBODY: int = -10000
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
var _pixels: Dictionary[Vector2i, bool] = {}
# This house's own number, 0 to 1, from where it stands: every peer reads the same.
var _own: float = 0.0
var _clock_s: float = 0.0
var _lit_s: float = 0.0
# What was drawn last: (caught, where who passes).
var _shown: Vector2i = Vector2i(-1, -1)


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
	_own = float(posmod(hash(Vector2i((global_position / TILE).floor())), 1000)) / 1000.0


func _process(delta: float) -> void:
	var dark: float = StructureLook.darkness(sky)
	var now: bool = dark >= lit_from()
	_clock_s += delta
	_lit_s = _lit_s + delta if now and _lit else 0.0
	_pool.visible = now
	_pool.energy = ENERGY * dark * breath() * (1.0 if caught() else 0.5)
	var step := Vector2i(1 if caught() else 0, who_x())
	if now != _lit or (now and (_picture() != _drawn_on or step != _shown)):
		_lit = now
		_shown = step
		queue_redraw()


## How dark it is when this house's lamp is lit.
func lit_from() -> float:
	return LIT_FROM + LIT_LATER * _own


## The lamp has caught: its panes are whole.
func caught() -> bool:
	return _lit_s >= CATCH_S


## The lamp's strength now, of its whole.
func breath() -> float:
	if HurtCues.reduce_flashes:
		var sum: float = 0.0
		for share: float in BREATH:
			sum += share
		return sum / float(BREATH.size())
	return BREATH[posmod(floori(_clock_s * BREATH_FPS) + int(_own * 100.0), BREATH.size())]


## The left edge of whoever passes behind the panes now, in pixels from the building's origin, or NOBODY.
func who_x() -> int:
	if panes.is_empty() or not caught():
		return NOBODY
	var span: Rect2i = panes[0]
	for pane: Rect2i in panes:
		span = span.merge(pane)
	var every: float = lerpf(WHO_EVERY_S.x, WHO_EVERY_S.y, _own)
	var since: float = fposmod(_clock_s + every * _own, every)
	var gone: int = floori(since * WHO_PX_S / float(WHO_PX)) * WHO_PX
	if gone >= span.size.x + WHO_PX:
		return NOBODY
	var east: bool = posmod(floori((_clock_s + every * _own) / every), 2) == 0
	return span.position.x - WHO_PX + gone if east else span.end.x - gone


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
	if _picture() != _drawn_on or _pixels.is_empty():
		_drawn_on = _picture()
		_pixels = lit_pixels()
	if not _lit:
		return
	var who: int = who_x()
	for at: Vector2i in _pixels:
		var tone: Color = PANE_BRIGHT.lerp(PANE, 0.35) if _pixels[at] and caught() else PANE
		draw_rect(Rect2(at, Vector2.ONE), WHO if at.x >= who and at.x < who + WHO_PX else tone)

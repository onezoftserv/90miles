class_name FaroTower
extends Sprite2D
## hay-gente (art-pass "The lighthouse's lamp"): the lighthouse as this peer sees it. On the dark
## lighthouse (a chain variant) it is the tower nobody tends: panes out, rust, creeper. Once the lamp
## is lit, by Caridad or by whoever poured the fuel (the run flags that light the last crossing's
## beam, EstrechoTuning.lit_by), its glass burns and at night two beams turn over the key, over the
## night's dark and under the HUD, and the lantern itself is seen from anywhere it is on screen. Each
## peer turns the beams on its own clock: nothing is sent and no rule reads them. Drawing only.

const TILE: float = 16.0
## Above NightDarkness (1), below the run's HUD (3), like KeyWestGlow and the lightning.
const LAYER: int = 2
const BEAM_NODE: StringName = &"Beams"
## Master palette: the glass, its heart, the beam.
const GLASS: Color = Color("#fbf236")
const HEART: Color = Color("#ffffff")
const BEAM: Color = Color("#ffedde")
## The beam is wedges one inside the other: how far each goes and how wide it is, of the whole beam's.
## The narrowest goes farthest, so the light thins out in steps instead of ending in a wall.
const WEDGES: Array[Vector2] = [Vector2(0.45, 1.0), Vector2(0.7, 0.7), Vector2(1.0, 0.4)]

## The tower with nobody in it, and the chain variant it stands on.
@export var dark_texture: Texture2D = null
@export var dark_variant: StringName = &"apagado"
## The lantern's panes and its middle, in pixels of the texture.
@export var glass: Array[Rect2i] = []
@export var lamp: Vector2 = Vector2(28.0, 26.0)
@export_group("Beams")
@export var turn_s: float = 14.0
@export var reach_tiles: float = 21.0
@export_range(0.0, 45.0) var half_width_deg: float = 8.0
@export_range(0.0, 1.0) var alpha: float = 0.24
## How flat the circle they turn in is seen (the view is from above and in front).
@export_range(0.1, 1.0) var squash: float = 0.5
## How far round the lantern the night opens while it burns.
@export var glint_tiles: float = 2.5

var session: CoopSession = null
var sky: WorldSky = null
## Seconds the beams have turned.
var clock_s: float = 0.0

var _lit: bool = false
var _layer: CanvasLayer = null
var _beams: Node2D = null


func _init() -> void:
	add_to_group(WindowLights.GROUP)


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky


## The island it stands on (DecorView): which tower it is.
func stand_on(layout: IslandLayoutData) -> void:
	if dark_texture != null and layout != null and ChainVariants.variant_id(layout) == dark_variant:
		texture = dark_texture


## Follows the lamp's flags in `of_session`'s run.
func bind(of_session: CoopSession) -> void:
	session = of_session
	_follow()


func _process(delta: float) -> void:
	_follow()
	if not _lit:
		return
	clock_s += delta
	var dark: float = StructureLook.darkness(sky)
	_layer.visible = dark > 0.0 and is_visible_in_tree()
	if _layer.visible:
		_beams.position = lamp_point()
		_beams.modulate.a = dark
		_beams.queue_redraw()


## Whether the lamp burns.
func is_lit() -> bool:
	return _lit


## The lantern's middle, in world pixels.
func lamp_point() -> Vector2:
	return global_transform * (offset + lamp)


## Where a beam points now, as seen from above and in front, `side` 0 or 1 (they stand back to back).
func ray(side: int, off_deg: float = 0.0) -> Vector2:
	var angle: float = TAU * clock_s / maxf(turn_s, 0.1) + PI * side + deg_to_rad(off_deg)
	return Vector2(cos(angle), sin(angle) * squash) * reach_tiles * TILE


## What of the night this peer sees by it (WindowLights.GROUP), as (x, y, radius) in world pixels.
func glints() -> Array[Vector3]:
	var found: Array[Vector3] = []
	if _lit and is_visible_in_tree():
		var at: Vector2 = lamp_point()
		found.append(Vector3(at.x, at.y, glint_tiles * TILE))
	return found


func _follow() -> void:
	var now: bool = session != null and is_instance_valid(session) and EstrechoTuning.standard().lit_by(session.run_record)
	if now == _lit:
		return
	_lit = now
	if _layer == null:
		_layer = CanvasLayer.new()
		_layer.layer = LAYER
		_layer.follow_viewport_enabled = true
		add_child(_layer)
		_beams = Node2D.new()
		_beams.name = BEAM_NODE
		_beams.draw.connect(_draw_beams)
		_layer.add_child(_beams)
	_layer.visible = false
	queue_redraw()


# The burning glass, over the tower's own.
func _draw() -> void:
	if not _lit:
		return
	for pane: Rect2i in glass:
		draw_rect(Rect2(Vector2(pane.position) + offset, pane.size), GLASS)
		draw_rect(Rect2(Vector2(pane.position) + offset + Vector2(0.0, 1.0), Vector2(pane.size.x, 1.0)), HEART)


func _draw_beams() -> void:
	for side: int in 2:
		for wedge: Vector2 in WEDGES:
			var half: float = half_width_deg * wedge.y
			_beams.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, ray(side, -half) * wedge.x, ray(side, half) * wedge.x]), Color(BEAM, alpha / float(WEDGES.size())))
	# The glass again, over the dark: the night's tint does not reach this layer.
	for pane: Rect2i in glass:
		_beams.draw_rect(Rect2(Vector2(pane.position) - lamp, pane.size), GLASS)
	_beams.draw_rect(Rect2(-3.0, -1.0, 6.0, 2.0), HEART)
	_beams.draw_rect(Rect2(-1.0, -2.0, 2.0, 4.0), HEART)

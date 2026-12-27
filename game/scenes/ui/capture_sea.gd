class_name CaptureSea
extends Node2D
## en-alta-mar (ui-shell "Capture staging"): the open sea a capture scene stands before when a cutter
## rammed the vessel: the crossings' deep water, the cutter lying in the middle with everyone aboard, its
## lamp blinking and its searchlight on the empty water beside it, in the light of the hour. A child of
## CaptureStage, drawn behind its bars and fading in with them. Drawing only.

const VIEW: Vector2 = Vector2(640.0, 360.0)
## The middle of the open space between the top bar and the scene panel.
const HULL_AT: Vector2 = Vector2(320.0, 150.0)
## The searchlight's pool on the water, from the hull's middle, and its half size.
const POOL_AT: Vector2 = Vector2(-128.0, 58.0)
const POOL: Vector2 = Vector2(34.0, 11.0)
const BEAM: Color = Color(0.796, 0.859, 0.988, 0.26)
const POOL_POINTS: int = 20
## The hull rides the swell this many px, on this period.
const BOB_PX: float = 1.0
const BOB_S: float = 2.6

## A CaptureScene.Backdrop: whose cutter.
var cutter: int = CaptureScene.Backdrop.ISLAND
var hull: Sprite2D = null
var _water: Polygon2D = null
var _light: Node2D = null
var _art: GuardacostasArt = GuardacostasArt.standard()
var _t: float = 0.0


func _init() -> void:
	show_behind_parent = true
	# como-lo-traes: under what the friends say in the scene, which this HUD draws before the stage.
	z_index = -1
	visible = false


func _ready() -> void:
	_water = Polygon2D.new()
	_water.polygon = PackedVector2Array([Vector2.ZERO, Vector2(VIEW.x, 0.0), VIEW, Vector2(0.0, VIEW.y)])
	var cells := Vector2i((VIEW / Crossing.TILE_PX).ceil())
	var depths := PackedByteArray()
	depths.resize(cells.x * cells.y)
	depths.fill(TerrainArt.data().depth_steps[DataEnums.Terrain.DEEP])
	var sea := ShaderMaterial.new()
	sea.shader = CrossingSea.SEA_SHADER
	TerrainView.setup_sea(sea, depths, cells, Crossing.TILE_PX)
	_water.material = sea
	add_child(_water)
	_light = Node2D.new()
	_light.draw.connect(_draw_light)
	add_child(_light)
	hull = Sprite2D.new()
	hull.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var line := ShaderMaterial.new()
	line.shader = CrossingCutterLook.WATER_LINE_SHADER
	line.set_shader_parameter(&"foam_color", CrossingCutterLook.FOAM)
	if _art != null:
		# The sprite is centred: its rows count from its middle.
		line.set_shader_parameter(&"water_line_y", float(_art.cutter_water_row) - _art.cutter_cell.y * 0.5)
	hull.material = line
	# barcos-de-verdad: her bow to the west, so that the light on her bridge looks at the water it falls on.
	hull.flip_h = true
	add_child(hull)


## Shows the sea at `share` (0 to 1) of its fade; nothing on an island.
func show_share(share: float) -> void:
	visible = cutter != CaptureScene.Backdrop.ISLAND and share > 0.0
	if visible:
		# The HUD's layer is not tinted: the hour's light is put on here.
		modulate = Color(WeatherManager.sky.tint(), clampf(share, 0.0, 1.0))
		_dress()


func _process(delta: float) -> void:
	if visible:
		_t += delta
		_dress()


func _dress() -> void:
	var frames: SpriteFrames = _frames()
	hull.visible = frames != null and frames.has_animation(CrossingCutterLook.CALL)
	if hull.visible:
		var shown: int = CrossingCutterLook.frame_index(CrossingCutter.Phase.CALLED, _t)
		hull.texture = frames.get_frame_texture(CrossingCutterLook.CALL, mini(shown, frames.get_frame_count(CrossingCutterLook.CALL) - 1))
	hull.position = HULL_AT + Vector2(0.0, roundf(sin(_t * TAU / BOB_S) * BOB_PX))
	_light.queue_redraw()


func _frames() -> SpriteFrames:
	if _art == null:
		return null
	if cutter == CaptureScene.Backdrop.AMERICAN_CUTTER and _art.american_cutter_frames != null:
		return _art.american_cutter_frames
	return _art.cutter_frames


# The beam from the hull's lamp to a pool of light on the water.
func _draw_light() -> void:
	if _art == null or not hull.visible:
		return
	var lamp: Vector2 = hull.position - Vector2(_art.cutter_cell) * 0.5 + _art.cutter_lamp(hull.flip_h)
	var pool: Vector2 = HULL_AT + POOL_AT
	var ring := PackedVector2Array()
	for i: int in POOL_POINTS:
		var at: float = TAU * float(i) / float(POOL_POINTS)
		ring.append((pool + Vector2(cos(at), sin(at)) * POOL).round())
	# The beam runs down to the pool's near rim (the ring's first half); the pool, lit twice, is brighter.
	var beam := PackedVector2Array([lamp])
	beam.append_array(ring.slice(0, POOL_POINTS / 2 + 1))
	_light.draw_colored_polygon(beam, BEAM)
	_light.draw_colored_polygon(ring, BEAM)

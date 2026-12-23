class_name FogOverlay
extends Node2D
## la-neblina (weather-daynight "Fog on screen"): the grey that closes round the viewed player in a
## weather with a `visibility_tiles`. A child of WeatherVfx under the day-night tint, so the night
## darkens it and a fire lights it. While such a weather is warned (its tell is GRAY_EDGES) the grey
## creeps in from the screen's edges; while it holds only the ground within its tiles is seen; in its
## last `LIFT_S` it opens again. It draws at z 10, over the actors and under the name tags. Its edge is
## tongues of fog that drift across the ground, in whole dithered steps like the rest of the pixel art
## (fog.gdshader). Its state
## comes from the synced sky alone, so a peer that joins in the fog sees the same. Its process mode is
## ALWAYS, like the rain. Drawing only: it reads the sky and the viewed body and writes neither.

const NODE_NAME: StringName = &"FogOverlay"
const TILE_PX: float = 16.0
const FOG_SHADER: Shader = preload("res://scenes/art/weather/fog.gdshader")
## Seconds the fog takes to lift at its end.
const LIFT_S: float = 8.0
## How far out the grey starts while the fog is only coming, in tiles.
const OPEN_TILES: float = 24.0
const COLOR: Color = Color(0.74, 0.79, 0.82, 1.0)

## Defaults to the WeatherVfx's sky, else the game's one sky.
var sky: WorldSky = null
## The overlay's own clock (the drift).
var time_s: float = 0.0

var _strength: float = 0.0
var _tiles: float = 0.0


func _init() -> void:
	name = NODE_NAME
	add_to_group(&"art_view")
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 10
	var fog := ShaderMaterial.new()
	fog.shader = FOG_SHADER
	material = fog


func _process(delta: float) -> void:
	step(delta)


## One frame: follows the sky and redraws while there is fog to draw, and once after it is gone.
func step(delta: float) -> void:
	time_s += maxf(delta, 0.0)
	var cycle: WeatherCycle = _cycle()
	var before: float = _strength
	_strength = strength_of(cycle)
	if _strength > 0.0:
		_tiles = float(_foggy(cycle).visibility_tiles)
	if _strength > 0.0 or before > 0.0:
		queue_redraw()


## How closed in `cycle`'s fog is, 0 (none) to 1: it comes in through its warning, holds, and lifts
## over its last LIFT_S.
static func strength_of(cycle: WeatherCycle) -> float:
	if cycle == null:
		return 0.0
	var now: WeatherData = cycle.current
	if now != null and now.visibility_tiles > 0:
		# A weather warned while the fog holds stops the fog's own count: it stays closed till then.
		if now.duration_s <= 0.0 or cycle.pending != null:
			return 1.0
		return clampf(cycle.current_left_s / LIFT_S, 0.0, 1.0)
	var next: WeatherData = cycle.pending
	if next != null and next.visibility_tiles > 0 and next.tell == WeatherData.Tell.GRAY_EDGES and next.warning_lead_s > 0.0:
		return clampf(1.0 - cycle.pending_in_s / next.warning_lead_s, 0.0, 1.0)
	return 0.0


## cual-es-cual: whether `sky`'s fog hides who stands at `there` from somebody at `here` (world px).
static func hides(sky_now: WorldSky, here: Vector2, there: Vector2) -> bool:
	var cycle: WeatherCycle = sky_now.weather if sky_now != null else null
	var thick: float = strength_of(cycle)
	return thick > 0.0 and here.distance_to(there) > lerpf(OPEN_TILES, float(_foggy(cycle).visibility_tiles), thick) * TILE_PX


## The fog's strength now.
func strength() -> float:
	return _strength


## How far the viewer sees now, in tiles (0 while there is no fog).
func sight_tiles() -> float:
	return lerpf(OPEN_TILES, _tiles, _strength) if _strength > 0.0 else 0.0


## Where the clear ground lies, in this node's own coordinates: round the body the current camera
## follows, else the middle of `view`.
func eye(view: Rect2) -> Vector2:
	var camera: Camera2D = get_viewport().get_camera_2d() if is_inside_tree() else null
	var followed: Variant = camera.get_parent() if camera != null and is_instance_valid(camera) else null
	if is_instance_valid(followed) and followed is PlayerBody:
		return to_local((followed as PlayerBody).global_position)
	return view.get_center()


## The rect the camera shows, in this node's own coordinates.
func visible_rect() -> Rect2:
	if not is_inside_tree():
		return Rect2()
	return get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()


func _draw() -> void:
	if _strength <= 0.0:
		return
	var view: Rect2 = visible_rect()
	if not view.has_area():
		return
	var fog := material as ShaderMaterial
	fog.set_shader_parameter(&"eye", eye(view).round())
	fog.set_shader_parameter(&"radius", sight_tiles() * TILE_PX)
	fog.set_shader_parameter(&"time_s", time_s)
	draw_rect(view, COLOR)


func _cycle() -> WeatherCycle:
	var from: WorldSky = sky
	if from == null:
		var vfx := get_parent() as WeatherVfx
		from = vfx._sky() if vfx != null else WeatherManager.sky
	return from.weather if from != null else null


static func _foggy(cycle: WeatherCycle) -> WeatherData:
	return cycle.current if cycle.current != null and cycle.current.visibility_tiles > 0 else cycle.pending

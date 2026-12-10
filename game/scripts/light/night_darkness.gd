class_name NightDarkness
extends CanvasLayer
## la-chismosa (weather-daynight "Night darkness"): at night this peer's screen is dark away from
## light. Clear: a few tiles round the local player (eyes used to the dark), every lit fire's pool,
## every lit lamp, torch, raft lamp and flare (LightSpot). It sits above the world and below the
## HUD, reads positions this peer already has and writes nothing: the host's rules never ask what a
## player could see, so a player may still pick up what they cannot see. Drawing only.

const SHADER_PATH: String = "res://scripts/light/night_darkness.gdshader"
const MAX_LIGHTS: int = 24
const TILE: float = 16.0
## Above the world (0), below the run's HUD (3).
const LAYER: int = 1

var tuning: LightTuning = LightTuning.standard()
var session: CoopSession = null
var sky: WorldSky = null
## How dark the screen is now, 0 to `tuning.darkness`.
var level: float = 0.0

var _rect: ColorRect = ColorRect.new()
var _material: ShaderMaterial = ShaderMaterial.new()


static func make(for_session: CoopSession) -> NightDarkness:
	var made := NightDarkness.new()
	made.session = for_session
	return made


func _init() -> void:
	name = &"NightDarkness"
	layer = LAYER
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.color = Color.WHITE
	_rect.visible = false
	add_child(_rect)


func _ready() -> void:
	_material.shader = load(SHADER_PATH) as Shader
	_rect.material = _material
	if sky == null:
		sky = WeatherManager.sky


func _process(delta: float) -> void:
	var target: float = tuning.darkness if sky != null and tuning.dark_phases.has(sky.clock.phase()) else 0.0
	var body: PlayerBody = _local_body()
	if body == null:
		target = 0.0
	var rate: float = tuning.darkness / tuning.fade_s if tuning.fade_s > 0.0 else INF
	level = move_toward(level, target, rate * delta)
	_rect.visible = level > 0.0
	if not _rect.visible:
		return
	var lights: Array[Vector3] = world_lights(body)
	var to_screen: Transform2D = get_viewport().get_canvas_transform()
	var packed := PackedVector3Array()
	for light: Vector3 in lights.slice(0, MAX_LIGHTS):
		var at: Vector2 = to_screen * Vector2(light.x, light.y)
		packed.append(Vector3(at.x, at.y, light.z * to_screen.get_scale().x))
	var count: int = packed.size()
	packed.resize(MAX_LIGHTS)
	_material.set_shader_parameter(&"darkness", level)
	_material.set_shader_parameter(&"count", count)
	_material.set_shader_parameter(&"lights", packed)
	_material.set_shader_parameter(&"edge_px", tuning.edge_tiles * TILE * to_screen.get_scale().x)
	_material.set_shader_parameter(&"steps", float(maxi(tuning.edge_steps, 1)))
	_material.set_shader_parameter(&"view_size", get_viewport().get_visible_rect().size)


## What is clear now, in world pixels: (x, y, radius) for the local player's own night sight, each
## lit fire and each lit light of the session.
func world_lights(body: PlayerBody) -> Array[Vector3]:
	var found: Array[Vector3] = []
	if body != null and is_instance_valid(body):
		found.append(Vector3(body.global_position.x, body.global_position.y, tuning.night_sight_tiles * TILE))
	if not is_inside_tree():
		return found
	var fire_tiles: float = tuning.fire_light_tiles
	if fire_tiles <= 0.0 and body != null and is_instance_valid(body):
		fire_tiles = body.meters.tuning.company_radius_tiles
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		if not is_instance_valid(node) or not node is Node2D or node is SmoulderPatch:
			continue
		var at: Vector2 = (node as Node2D).global_position
		found.append(Vector3(at.x, at.y, fire_tiles * TILE))
	for spot: LightSpot in LightSpot.all(session):
		found.append(Vector3(spot.global_position.x, spot.global_position.y, spot.light_radius_tiles * TILE))
	return found


## How dark a world point is for `lights`, 0 (clear) to 1 (as dark as it gets): the shader's rule,
## for a test.
static func shade_at(point: Vector2, lights: Array[Vector3], edge_px: float, steps: int) -> float:
	var lit: float = 0.0
	for light: Vector3 in lights:
		lit = maxf(lit, clampf((light.z - point.distance_to(Vector2(light.x, light.y))) / maxf(edge_px, 0.001), 0.0, 1.0))
	var count: float = float(maxi(steps, 1))
	return 1.0 - ceilf(lit * count) / count


func _local_body() -> PlayerBody:
	if session == null or not is_instance_valid(session) or not session.is_inside_tree():
		return null
	var body := session.body(session.multiplayer.get_unique_id())
	return body if body != null and is_instance_valid(body) and not body.meters.dead else null

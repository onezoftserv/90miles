class_name LandWindDriver
extends Node
## la-tierra-viva: hands the wind over the ground (LandWind) to what grows on an island: the Growth layer's
## material and the Brush layer's (whose wind the bush front drawn over a body copies). A few steps a second it
## reads this peer's own copy of the sky and writes the wind of each column of the view; nothing is written
## between two steps, and in dead air nothing at all. Drawing only: it reads the sky and never writes it.

## The materials' parameters (land_wind.gdshaderinc).
const WIND: StringName = &"wind"
const WIND_FROM: StringName = &"wind_from"
const WIND_CLOCK: StringName = &"wind_clock"
const WIND_CALM_EYE: StringName = &"wind_calm_eye"
## Seconds the puffs take to come up or die down when the weather changes.
const EASE_S: float = 4.0

## The layers whose materials are written.
@export var layers: Array[NodePath] = [^"../Growth", ^"../Terrain/Brush"]

## Defaults to the game's one sky.
var sky: WorldSky = null
## How hard it puffs now, in the trade wind's measure.
var breathing: float = 0.0
## What was written last (tests read it).
var columns: PackedVector2Array = PackedVector2Array()
var from_x: float = 0.0

var _step: int = -1


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	breathing = LandWind.breath(sky.weather) if sky != null else 0.0


func _process(delta: float) -> void:
	step(delta)


# A material can be one for the whole game: it is left at rest for whoever draws with it next.
func _exit_tree() -> void:
	columns.clear()
	columns.resize(LandWind.COLUMNS)
	_write(0.0)


## `delta` seconds on: writes the wind when its step has changed.
func step(delta: float) -> void:
	if sky == null or sky.weather == null:
		return
	var wanted: float = LandWind.breath(sky.weather)
	breathing = move_toward(breathing, wanted, delta / EASE_S)
	var now: int = floori(sky.clock.time_of_day_s * LandWind.FPS)
	if now == _step:
		return
	_step = now
	var view: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	from_x = floorf(view.position.x / LandWind.EVERY_PX - 1.0) * LandWind.EVERY_PX
	var time_s: float = float(now) / LandWind.FPS
	columns = LandWind.columns(sky.weather, from_x, time_s, ArtTuning.standard(), breathing, HurtCues.reduce_flashes)
	_write(time_s)


## Hands the wind `from` has to `to`, a material of its own that must move with it (a bush front).
static func copy(from: ShaderMaterial, to: ShaderMaterial) -> void:
	for name: StringName in [WIND, WIND_FROM, WIND_CLOCK, WIND_CALM_EYE]:
		to.set_shader_parameter(name, from.get_shader_parameter(name))


func _write(time_s: float) -> void:
	for path: NodePath in layers:
		var layer := get_node_or_null(path) as CanvasItem
		var material := layer.material as ShaderMaterial if layer != null else null
		if material == null:
			continue
		material.set_shader_parameter(WIND, columns)
		material.set_shader_parameter(WIND_FROM, from_x)
		material.set_shader_parameter(WIND_CLOCK, time_s)
		material.set_shader_parameter(WIND_CALM_EYE, HurtCues.reduce_flashes)

class_name WeatherVfx
extends Node2D
## The weather's overlay inside the tinted world (art-mood-pass "Squall on screen", design D3): a
## child of DayNightTint, so every scene that tints its world also shows its weather. While the
## current weather has a `vfx_scene` it holds one instance of it (a squall: RainOverlay), and it
## lets that instance go when the weather changes away. A new overlay is then data only.
## The squall's build-up (StormOverlay) and the fog (FogOverlay) come and go by steps, so they are
## children of their own that read the sky. Rain that is over thins out for a moment beside them.
## Because the instance draws in the world's canvas, under the CanvasModulate, the sky's tint
## multiplies it and a fire's light lights it; it is never a CanvasLayer. Drawing only: it reads the
## sky and never writes it.

const STORM_SCENE: PackedScene = preload("res://scenes/art/weather/storm_overlay.tscn")

## Defaults to the tint's sky, else the game's one sky.
var sky: WorldSky
## The overlay it shows now, or null.
var shown: Node = null
## el-tiempo-se-ve-venir: the rain of a weather that is over, thinning out before it frees itself, or null.
var leaving: Node = null

var _shown_scene: PackedScene = null


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	# storm-overlay-ramp: the squall's build-up and the shelter's thinning, drawn beside the rain.
	if get_node_or_null(NodePath(StormOverlay.NODE_NAME)) == null:
		add_child(STORM_SCENE.instantiate())
	# la-neblina: the grey that closes round the viewer, through the fog's warning and its lifting too.
	if get_node_or_null(NodePath(FogOverlay.NODE_NAME)) == null:
		add_child(FogOverlay.new())
	follow()


func _process(_delta: float) -> void:
	follow()


## Shows the current weather's vfx scene, or nothing: a new instance only when the scene changes.
func follow() -> void:
	var from: WorldSky = _sky()
	var weather: WeatherData = from.weather.current if from != null and from.weather != null else null
	var scene: PackedScene = weather.vfx_scene if weather != null else null
	if scene == _shown_scene:
		return
	if shown != null:
		_let_go()
	_shown_scene = scene
	if scene == null:
		return
	shown = scene.instantiate()
	if &"sky" in shown:
		shown.set(&"sky", from)
	add_child(shown)


## Behind a fade (DayNightTint.snap) nothing is left on its way: the rain that is over is gone and the
## storm's veil is where it goes.
func settle() -> void:
	follow()
	if is_instance_valid(leaving):
		leaving.queue_free()
	leaving = null
	var storm := get_node_or_null(NodePath(StormOverlay.NODE_NAME)) as StormOverlay
	if storm != null:
		storm.settle()


# The weather's overlay goes: one that can thin out does (RainOverlay.leave), any other at once.
func _let_go() -> void:
	if is_instance_valid(leaving):
		leaving.queue_free()
	leaving = null
	if shown is RainOverlay:
		leaving = shown
		(shown as RainOverlay).leave()
	else:
		shown.queue_free()
	shown = null


func _sky() -> WorldSky:
	if sky != null:
		return sky
	var tint := get_parent() as DayNightTint
	if tint != null and tint.sky != null:
		return tint.sky
	return WeatherManager.sky

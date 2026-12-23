class_name HorizonLine
extends Control
## The clouds on the horizon that announce a squall 60 s early (weather-daynight "Weather states"):
## lo-que-viene, a bank of them along the top of the view, behind the windows, with the rain already under
## it. Lives in the HUD layer so the day tint does not darken it.

const BAND_HEIGHT: float = 18.0
const BAND_WIDTH: float = 640.0
const BANK: StringName = &"squall_bank"

## Defaults to the game's one sky.
var sky: WorldSky


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	size = Vector2(BAND_WIDTH, BAND_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = sky.horizon_line_visible()


func _process(_delta: float) -> void:
	visible = sky.horizon_line_visible()


func _draw() -> void:
	draw_texture_rect(get_theme_icon(BANK, PatrolHorizon.ICON_TYPE), Rect2(Vector2.ZERO, size), true)

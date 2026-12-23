class_name HorizonLine
extends Control
## The clouds on the horizon that announce a squall 60 s early (weather-daynight "Weather states"):
## lo-que-viene, a bank of them along the top of the view, behind the windows, with the rain already under
## it. Lives in the HUD layer so the day tint does not darken it.
## la-pantalla-responde: the bank comes down from over the view, moves west with the wind and lifts once the
## squall is here or gone.

const BAND_HEIGHT: float = 18.0
const BAND_WIDTH: float = 640.0
const BANK: StringName = &"squall_bank"
## How long the bank takes to come down and to lift, and how fast it goes west.
const COME_S: float = 2.5
const LIFT_S: float = 1.2
const WEST_PX_PER_S: float = 3.0

## Defaults to the game's one sky.
var sky: WorldSky
# How far down it is, 0 (over the view) to 1 (in its place), and how long it has moved.
var _down: float = 0.0
var _moved_s: float = 0.0
var _drawn_at: Vector2 = Vector2.INF


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	size = Vector2(BAND_WIDTH, BAND_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = sky.horizon_line_visible()
	# Whoever comes in with the warning already told finds it there.
	_down = 1.0 if visible else 0.0


func _process(delta: float) -> void:
	var warned: bool = sky.horizon_line_visible()
	var real_s: float = EarClock.s(delta)
	# A run gone on with has its sky after its HUD: until its first picture is seen nothing comes down.
	_down = float(warned) if ScreenFade.opens_over(self) else move_toward(_down, 1.0 if warned else 0.0, real_s / (COME_S if warned else LIFT_S))
	visible = warned or _down > 0.0
	if not visible:
		return
	_moved_s += real_s
	if bank_at() != _drawn_at:
		queue_redraw()


## Where the first of its pictures is drawn, in whole pixels.
func bank_at() -> Vector2:
	var wide: int = get_theme_icon(BANK, PatrolHorizon.ICON_TYPE).get_width()
	return Vector2(-float(int(_moved_s * WEST_PX_PER_S) % wide), -roundf(BAND_HEIGHT * pow(1.0 - _down, 2.0)))


func _draw() -> void:
	var bank: Texture2D = get_theme_icon(BANK, PatrolHorizon.ICON_TYPE)
	_drawn_at = bank_at()
	draw_texture_rect(bank, Rect2(_drawn_at, size + Vector2(bank.get_width(), 0.0)), true)

class_name DayNightTint
extends CanvasModulate
## Tints the scene by the day phase and the weather (weather-daynight "Day cycle"). The colours
## are data (resources/day_cycle.tres and the weather files). HUD CanvasLayers are not tinted.
## Its child WeatherVfx shows the weather's overlay inside the tinted world (art-mood-pass D3).

## Defaults to the game's one sky.
var sky: WorldSky
# The phase whose blend is skipped (see `snap`), or -1.
var _snapped_phase: int = -1


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	color = sky.tint()


func _process(_delta: float) -> void:
	color = shown_tint()


## travel-fade "No blend behind a fade": called while a fade covers the screen. For the rest of
## the day phase the sky is in now, the tint is that phase's own colour with no blend from the
## phase before, so a phase that changed (or was still blending) in the dark is never seen
## blending as the fade clears. Drawing only.
func snap() -> void:
	if sky != null:
		_snapped_phase = sky.clock.phase()


## The colour drawn now: the sky's tint, or the snapped phase's settled colour (see `snap`).
func shown_tint() -> Color:
	if _snapped_phase >= 0:
		if sky.clock.phase() == _snapped_phase:
			return sky.tuning.phase_tints[_snapped_phase] * sky.weather.current.canvas_tint
		_snapped_phase = -1
	return sky.tint()

class_name DayNightTint
extends CanvasModulate
## Tints the scene by the day phase and the weather (weather-daynight "Day cycle"). The colours
## are data (resources/day_cycle.tres and the weather files). HUD CanvasLayers are not tinted.
## Its child WeatherVfx shows the weather's overlay inside the tinted world (art-mood-pass D3).
## el-tiempo-se-ve-venir: a weather's colour comes over the screen in seconds, not in one frame
## (`SkyEase`): WorldSky.weather_tint() is where the sky is, this is how far the screen has got.

## Defaults to the game's one sky.
var sky: WorldSky
## The weather's part of the tint, on its way to the sky's.
var weather_ease: SkyEase = SkyEase.new()
# The phase whose blend is skipped (see `snap`), or -1.
var _snapped_phase: int = -1

# The tints in the tree now, for `drawn`.
static var _showing: Array[DayNightTint] = []


func _enter_tree() -> void:
	_showing.append(self)


func _exit_tree() -> void:
	_showing.erase(self)


func _ready() -> void:
	if sky == null:
		sky = WeatherManager.sky
	weather_ease.settle(sky.weather_tint())
	color = shown_tint()


func _process(delta: float) -> void:
	step(delta)


## One frame: the weather's colour goes on toward the sky's.
func step(delta: float) -> void:
	weather_ease.aim(sky.weather_tint(), sky.weather.current.tint_ease_s)
	weather_ease.step(delta)
	color = shown_tint()


## travel-fade "No blend behind a fade": called while a fade covers the screen. For the rest of
## the day phase the sky is in now, the tint is that phase's own colour with no blend from the
## phase before, so a phase that changed (or was still blending) in the dark is never seen
## blending as the fade clears. The weather's colour is the sky's at once too, and so is the night's dark. Drawing only.
func snap() -> void:
	if sky != null:
		_snapped_phase = sky.clock.phase()
		weather_ease.settle(sky.weather_tint())
		var vfx := get_node_or_null(^"WeatherVfx") as WeatherVfx
		if vfx != null:
			vfx.settle()
		var night := get_node_or_null(^"NightDarkness") as NightDarkness
		if night != null:
			night.settle()


## The colour drawn now: the phase's (settled once snapped, see `snap`) times the weather's so far.
func shown_tint() -> Color:
	if _snapped_phase >= 0 and sky.clock.phase() != _snapped_phase:
		_snapped_phase = -1
	return sky.phase_tint(_snapped_phase >= 0) * weather_ease.now


## The tint `sky` is drawn in now: what a tint in the tree shows of it, else the sky's own. For what is
## drawn to match the light on the screen (a fire's pool, a lit window); no rule reads it.
static func drawn(of_sky: WorldSky) -> Color:
	for tint: DayNightTint in _showing:
		if tint.sky == of_sky:
			return tint.shown_tint()
	return of_sky.tint()

extends GutTest
## weather-daynight: the CanvasModulate takes the sky's tint; the horizon line shows during a
## squall warning only.

var sky: WorldSky


func before_each() -> void:
	sky = WorldSky.from_catalog(GameState.content)


func test_the_tint_node_takes_night_times_calm() -> void:
	sky.start_at(440.1)
	var tint := DayNightTint.new()
	tint.sky = sky
	add_child_autofree(tint)
	tint._process(0.016)
	var expected: Color = sky.tuning.phase_tints[DataEnums.DayPhase.NIGHT] * sky.weather.current.canvas_tint
	assert_true(tint.color.is_equal_approx(expected))


func test_horizon_line_follows_the_warning() -> void:
	sky.start_at(200.0)
	var line := HorizonLine.new()
	line.sky = sky
	add_child_autofree(line)
	line._process(0.016)
	assert_false(line.visible)
	sky.weather.warn_weather(&"squall")
	line._process(0.016)
	assert_true(line.visible)
	var first: Vector2 = line.bank_at()
	assert_lt(first.y, 0.0, "la-pantalla-responde: it comes down from over the view")
	line._process(HorizonLine.COME_S)
	assert_eq(line.bank_at().y, 0.0)
	assert_lt(line.bank_at().x, first.x, "and goes west, in whole pixels")
	assert_eq(line.bank_at(), line.bank_at().round())
	sky.advance(59.9)
	line._process(0.016)
	assert_true(line.visible)
	sky.advance(0.2)
	line._process(HorizonLine.LIFT_S * 0.5)
	assert_true(line.visible, "it lifts")
	assert_lt(line.bank_at().y, 0.0)
	line._process(HorizonLine.LIFT_S)
	assert_false(line.visible)


func test_solo_a_warning_already_told_shows_its_clouds_at_once() -> void:
	sky.start_at(200.0)
	sky.weather.warn_weather(&"squall")
	var line := HorizonLine.new()
	line.sky = sky
	add_child_autofree(line)
	line._process(0.016)
	assert_true(line.visible)
	assert_eq(line.bank_at().y, 0.0)


# A run gone on with: its HUD is there first, and then the sky it had, under the page that opens on it.
func test_solo_a_sky_that_comes_under_the_page_is_there_when_it_opens() -> void:
	var fade := (load("res://scenes/shell/screen_fade.tscn") as PackedScene).instantiate() as ScreenFade
	add_child_autofree(fade)
	fade.set_process(false)
	fade.opening = true
	sky.start_at(200.0)
	var line := HorizonLine.new()
	line.sky = sky
	add_child_autofree(line)
	line._process(0.016)
	assert_false(line.visible)
	sky.weather.warn_weather(&"squall")
	line._process(0.016)
	assert_eq(line.bank_at().y, 0.0, "already down")


# --- art-mood-pass C33a ("A readable night and dusk", design D1): properties, not numbers, because
# the tints are provisional data (weather-daynight "Calm and squall data") ---

## The base (shade 1) of a sea ramp row, read from the art tuning's ramp texture.
func _ramp_base(row: int) -> Color:
	var ramps: Image = ArtChecks.read_png(ArtTuning.standard().sea_ramps.resource_path)
	return ramps.get_pixel(1, row)


func test_at_dusk_the_tinted_sea_stays_blue() -> void:
	var steps: Dictionary = TerrainArt.data().depth_steps
	# el-tiempo-se-ve-venir: at its first colour and at the one it slides to.
	for dusk: Color in [sky.tuning.phase_tints[DataEnums.DayPhase.DUSK], sky.tuning.dusk_end]:
		for kind: DataEnums.Terrain in [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS]:
			var tinted: Color = _ramp_base(int(steps[kind])) * dusk
			assert_gt(tinted.b, tinted.g, "%s at dusk: blue is its strongest channel, not teal (%s)" % [DataEnums.Terrain.keys()[kind], tinted])


func test_night_is_dark_but_readable() -> void:
	var night: Color = sky.tuning.phase_tints[DataEnums.DayPhase.NIGHT]
	assert_between(night.get_luminance(), 0.44, 0.52, "the night tint's luminance")


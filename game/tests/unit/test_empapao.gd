extends GutTest
## empapao (survival-meters "Mojao"): a swim or open rain soaks a player; soaked, Calor rises slower
## and lighting a fire takes longer; the noon sun dries faster than the night and a fire dries
## fastest; the HUD shows a "Mojao" row with the wetness as its bar. Exactly 1 player, offline: the
## meters are ticked by hand, and one test runs a solo sandbar through the game shell.

const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SOAKED := DataEnums.Status.SOAKED
const DAY := DataEnums.DayPhase.DAY
const NIGHT := DataEnums.DayPhase.NIGHT

var settings_path: String = UserTmp.path("test_empapao_settings.cfg")
var meters: SurvivalMeters
var soak: SoakTuning = SoakTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	meters = SurvivalMeters.new()
	meters.solo = true
	add_child_autofree(meters)


func after_each() -> void:
	HurtCues.reduce_flashes = false
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _context(phase: DataEnums.DayPhase = DataEnums.DayPhase.DUSK) -> MeterContext:
	var context := MeterContext.new()
	context.phase = phase
	return context


func _tick(seconds: float, context: MeterContext) -> void:
	var left: float = seconds
	while left > 0.0001:
		var step: float = minf(left, 0.5)
		meters.tick(step, context)
		left -= step


# Seconds of `context` it takes a fully soaked player to dry.
func _dry_time(context: MeterContext) -> float:
	meters.set_wetness(soak.wet_max)
	var spent: float = 0.0
	while meters.has_status(SOAKED) and spent < 1000.0:
		meters.tick(0.5, context)
		spent += 0.5
	return spent


func test_the_numbers_are_data() -> void:
	assert_not_null(soak, "soak_tuning.tres loads")
	assert_gt(soak.wet_max, 0.0)
	assert_gt(soak.swim_per_s, soak.rain_per_s, "a swim soaks faster than rain")
	assert_gt(soak.dry_noon_sun_factor, soak.dry_sun_factor, "the noon sun dries fastest")
	assert_lt(soak.dry_night_factor, 1.0, "the night dries slowest")
	assert_between(soak.heat_rise_factor, 0.0, 0.99, "Calor rises slower")
	assert_gt(soak.wet_hands_factor, 1.0, "wet hands are slower")
	for id: StringName in soak.slow_recipe_ids:
		assert_not_null(GameState.content.get_entry(&"recipes", id), "recipe %s exists" % id)
	assert_true(soak.slow_recipe_ids.has(&"fire") and soak.slow_recipe_ids.has(&"small_fire"))


func test_a_dry_player_has_no_status() -> void:
	_tick(5.0, _context())
	assert_eq(meters.wetness, 0.0)
	assert_false(meters.has_status(SOAKED))


func test_a_swim_soaks_at_once() -> void:
	var context := _context()
	context.in_water = true
	context.swimming = true
	_tick(1.0, context)
	assert_true(meters.has_status(SOAKED), "one second in the water")
	_tick(5.0, context)
	assert_eq(meters.wetness, soak.wet_max, "never past the most")
	assert_eq(meters.wetness_ratio(), 1.0)


func test_a_rider_on_the_deck_is_not_swimming() -> void:
	var context := _context()
	context.in_water = true
	context.at_sea = true
	_tick(3.0, context)
	assert_false(meters.has_status(SOAKED), "the sea under the raft soaks no one aboard")


func test_open_rain_soaks_and_a_roof_keeps_you_dry() -> void:
	var context := _context()
	context.raining = true
	context.shaded = true
	_tick(10.0, context)
	assert_false(meters.has_status(SOAKED), "dry under cover")
	context.shaded = false
	_tick(2.0, context)
	assert_true(meters.has_status(SOAKED), "soaked in the open")
	assert_almost_eq(meters.wetness, soak.rain_per_s * 2.0, 0.01)


func test_the_sky_tells_the_meters_when_it_rains() -> void:
	var sky: WorldSky = WeatherManager.sky
	assert_false(sky.climate.rain, "calm is dry")
	sky.weather.start_weather(&"squall")
	assert_true(sky.climate.rain, "a squall is rain")
	sky.weather.start_weather(&"calm")
	assert_false(sky.climate.rain)


func test_noon_sun_dries_faster_than_shade_and_night_slowest() -> void:
	var noon := _context(DAY)
	noon.midday = true
	var morning := _context(DAY)
	var shade := _context(DAY)
	shade.shaded = true
	var night := _context(NIGHT)
	var at_noon: float = _dry_time(noon)
	var in_the_morning: float = _dry_time(morning)
	var in_shade: float = _dry_time(shade)
	var at_night: float = _dry_time(night)
	assert_lt(at_noon, in_the_morning, "the noon sun beats the morning's")
	assert_lt(in_the_morning, in_shade, "any sun beats the shade")
	assert_lt(in_shade, at_night, "the night is slowest")
	assert_almost_eq(at_noon, soak.wet_max / (soak.dry_per_s * soak.dry_noon_sun_factor), 0.5)
	assert_almost_eq(at_night, soak.wet_max / (soak.dry_per_s * soak.dry_night_factor), 0.5)


func test_a_fire_dries_you_even_at_night() -> void:
	var night := _context(NIGHT)
	var by_fire := _context(NIGHT)
	by_fire.drying_fire = true
	var alone: float = _dry_time(night)
	var warm: float = _dry_time(by_fire)
	assert_lt(warm, alone / 3.0, "the fire dries far faster")
	assert_almost_eq(warm, soak.wet_max / (soak.dry_per_s * soak.dry_night_factor + soak.dry_fire_per_s), 0.5)


func test_calor_rises_slower_while_soaked_and_falls_the_same() -> void:
	var sun := _context(DAY)
	sun.midday = true
	meters.tick(1.0, sun)
	var dry_rise: float = meters.heat
	assert_gt(dry_rise, 0.0)
	meters.heat = 0.0
	meters.set_wetness(soak.wet_max)
	meters.tick(1.0, sun)
	assert_almost_eq(meters.heat, dry_rise * soak.heat_rise_factor, 0.0001, "the rise is the factor of itself")
	var shade := _context(DAY)
	shade.shaded = true
	meters.heat = 50.0
	meters.set_wetness(soak.wet_max)
	meters.tick(1.0, shade)
	assert_almost_eq(meters.heat, 50.0 - meters.tuning.heat_fall_per_s, 0.0001, "the fall is untouched")


func test_wet_hands_light_a_fire_slower() -> void:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	for id: StringName in [&"small_fire", &"fire"]:
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		body.meters.set_wetness(0.0)
		var dry: float = body.crafter.recipe_time(recipe)
		body.meters.set_wetness(soak.wet_max)
		assert_almost_eq(body.crafter.recipe_time(recipe), dry * soak.wet_hands_factor, 0.0001, "%s by friction" % id)
	var other := GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData
	if other != null:
		body.meters.set_wetness(0.0)
		var dry_other: float = body.crafter.recipe_time(other)
		body.meters.set_wetness(soak.wet_max)
		assert_eq(body.crafter.recipe_time(other), dry_other, "nothing else is slowed")
	assert_eq(soak.lighting_time(&"fire", 10.0, false), 10.0)
	assert_eq(soak.lighting_time(&"fire", 10.0, true), 10.0 * soak.wet_hands_factor)


func test_the_hud_shows_mojao_with_the_wetness_as_its_bar() -> void:
	var hud := METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(meters)
	var row: StatusRow = hud.status_row(&"soaked")
	assert_not_null(row)
	assert_false(row.visible, "dry: no row")
	meters.set_wetness(soak.wet_max / 2.0)
	assert_true(row.visible, "soaked: the row shows")
	assert_eq(row.word.text, "Mojao")
	assert_not_null(row.icon.texture, "with its drop")
	assert_eq(row.icon.texture.get_size(), Vector2(7.0, 7.0))
	hud.step(0.1)
	assert_almost_eq(row.fill_ratio(), 0.5, 0.001, "the bar is the wetness")
	meters.set_wetness(0.0)
	assert_false(row.visible, "dry again: the row goes")
	assert_false(hud.status_row(&"bleeding").visible, "and it is not the bleeding row")


func test_the_wetness_is_synced_with_the_status() -> void:
	var player := PLAYER_SCENE.instantiate()
	autofree(player)
	var found: bool = false
	for node: Node in player.find_children("*", "MultiplayerSynchronizer", true, false):
		var config := (node as MultiplayerSynchronizer).replication_config
		for path: NodePath in config.get_properties():
			if String(path) == "SurvivalMeters:wetness":
				found = true
				assert_true(config.property_get_spawn(path), "sent on spawn")
	assert_true(found, "SurvivalMeters:wetness is synced")


func test_the_drips_hang_at_the_sides_and_hold_still_with_reduced_flashes() -> void:
	var first: Vector2 = SoakLook.drip_offset(0, 0.0, soak)
	var second: Vector2 = SoakLook.drip_offset(1, 0.0, soak)
	assert_lt(first.x, 0.0, "one to the left")
	assert_gt(second.x, 0.0, "one to the right")
	var moved: bool = false
	for step: int in 20:
		var at: Vector2 = SoakLook.drip_offset(0, step * 0.1, soak)
		assert_between(at.y, 0.0, soak.drip_fall_px, "it falls within its span")
		moved = moved or at.y != first.y
		assert_eq(SoakLook.drip_offset(0, step * 0.1, soak, true), Vector2(first.x, 0.0), "still when asked")
	assert_true(moved, "it falls")


# One player, offline, on the real sandbar: wading into the sea soaks them, the row and the drips
# show, the fogatica's hold is longer, and standing in the noon sun dries them.
func test_solo_a_swim_soaks_and_the_noon_sun_dries() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	var session: CoopSession = shell.session
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	WeatherManager.stop()
	var hud := shell.find_children("*", "RunHud", true, false)[0] as RunHud
	var dry_cell: Vector2i = body.cell()
	var sea: Vector2i = Vector2i(-1, -1)
	for cell: Vector2i in body.terrain.cells:
		if TerrainQuery.is_water(body.terrain.cells[cell]):
			sea = cell
			break
	assert_ne(sea, Vector2i(-1, -1), "the sandbar has water")
	body.position = IslandLayout.cell_center(sea)
	body.meters.tick(1.0, body._meter_context())
	assert_true(body.meters.has_status(SOAKED), "in the water: soaked")
	body.position = IslandLayout.cell_center(dry_cell)
	hud.meters.step(0.1)
	assert_true(hud.meters.status_row(&"soaked").visible, "the HUD says Mojao")
	hud.marks.tick()
	assert_true(hud.marks.has_drips(body), "and the figure drips")
	assert_eq(hud.marks.drip_points(body).size(), soak.drip_count)
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	var wet_time: float = body.crafter.recipe_time(recipe)
	# Noon on dry sand.
	body.climate.phase = DAY
	body.climate.midday = true
	var spent: float = 0.0
	while body.meters.has_status(SOAKED) and spent < 600.0:
		body.meters.tick(0.5, body._meter_context())
		spent += 0.5
	assert_false(body.meters.has_status(SOAKED), "the noon sun dried them")
	assert_lt(spent, soak.wet_max / soak.dry_per_s, "faster than the plain rate")
	assert_almost_eq(wet_time, body.crafter.recipe_time(recipe) * soak.wet_hands_factor, 0.0001, "the fogatica took longer wet")
	hud.marks.tick()
	assert_false(hud.marks.has_drips(body), "no drips once dry")
	hud.meters.step(0.1)
	assert_false(hud.meters.status_row(&"soaked").visible, "and no row")

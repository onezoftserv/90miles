extends GutTest
## hay-gente (art-pass "Somebody's home", "The lighthouse's lamp"): lit windows by night where people
## live and none where nobody does, the abandoned tower and its shut house on the dark lighthouse, and
## the lamp's beams once the run's flags light it. Drawing only: no rule sees a light in any of it.
## The last two tests play it with exactly 1 player, offline, through the game shell.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TOWER_SCENE: PackedScene = preload("res://scenes/art/faro_tower.tscn")
const FARO_SOLO: GDScript = preload("res://tests/unit/test_el_faro_solo.gd")
const HOMES: Array[String] = ["casa_farero", "casa_familia", "casa_pescador"]
const EMPTY: Array[String] = ["casa_farero_cerrada", "hotel_shell"]
## The fisherman's house as the raft in its living room leaves it (la-balsa-en-la-sala): same windows.
const HOME_STATES: Array[String] = ["casa_pescador_balsa", "casa_pescador_tumbada"]
const CHAIN: StringName = &"lighthouse_caridad"
const DARK: StringName = &"apagado"
const NOON_S: float = 120.0
const NIGHT_S: float = 470.0
const RUN_SEED: int = 3
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_hay_gente_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(NOON_S)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _house(house: String) -> Sprite2D:
	var made := (load("res://scenes/art/%s.tscn" % house) as PackedScene).instantiate() as Sprite2D
	add_child_autofree(made)
	return made


static func _windows(house: Node) -> WindowLights:
	return house.get_node_or_null(^"WindowLights") as WindowLights


# --- windows -------------------------------------------------------------------------------------

func test_a_home_is_lit_by_night_and_not_by_day() -> void:
	for house: String in HOMES:
		var lights := _windows(_house(house))
		assert_not_null(lights, "%s has windows" % house)
		if lights == null:
			continue
		var pool := lights.get_node(^"Pool") as PointLight2D
		lights._process(0.0)
		assert_false(lights.is_lit(), "%s at noon" % house)
		assert_false(pool.visible, "no pool at noon")
		assert_eq(lights.glints().size(), 0, "it opens nothing by day")
		WeatherManager.sky.start_at(NIGHT_S)
		lights._process(0.0)
		assert_true(lights.is_lit(), "%s at night" % house)
		assert_true(pool.visible and pool.energy > 0.0, "with its pool")
		assert_eq(lights.glints().size(), 1, "and its place in this peer's night")
		WeatherManager.sky.start_at(NOON_S)
		lights._process(0.0)
		assert_false(lights.is_lit(), "out again by day")


func test_the_glass_is_lit_and_nothing_else() -> void:
	for house: String in HOMES:
		var lights := _windows(_house(house))
		var glass: int = 0
		for pane: Rect2i in lights.panes:
			glass += pane.get_area()
		assert_gt(glass, 0)
		assert_eq(lights.lit_pixels().size(), glass, "%s: every pane lies on its glass" % house)


func test_what_stands_before_a_window_stays_before_it() -> void:
	WeatherManager.sky.start_at(NIGHT_S)
	var made := _house("casa_pescador")
	var lights := _windows(made)
	var whole: int = lights.lit_pixels().size()
	for state: String in HOME_STATES:
		made.texture = load("res://assets/art/structures/%s.png" % state) as Texture2D
		var image: Image = made.texture.get_image()
		var pixels: Dictionary[Vector2i, bool] = lights.lit_pixels()
		assert_between(pixels.size(), 1, whole, "%s has a window left" % state)
		for at: Vector2i in pixels:
			assert_eq(image.get_pixelv(at - Vector2i(made.offset)).to_html(false), lights.glass.to_html(false), "%s: only glass" % state)
	assert_lt(_pixels_of(made, "casa_pescador_balsa"), whole, "the raft in the living room hides part of one")


func _pixels_of(house: Sprite2D, state: String) -> int:
	house.texture = load("res://assets/art/structures/%s.png" % state) as Texture2D
	return _windows(house).lit_pixels().size()


func test_a_house_with_nobody_has_no_light() -> void:
	WeatherManager.sky.start_at(NIGHT_S)
	for house: String in EMPTY:
		assert_null(_windows(_house(house)), "%s stays dark" % house)


func test_the_night_opens_round_a_lit_window() -> void:
	WeatherManager.sky.start_at(NIGHT_S)
	var made := _house("casa_farero")
	made.position = Vector2(320.0, 160.0)
	var night := NightDarkness.new()
	add_child_autofree(night)
	_windows(made)._process(0.0)
	var glint: Vector3 = _windows(made).glints()[0]
	assert_true(glint in night.world_lights(null), "the window's pool is one of the night's lights")
	made.visible = false
	assert_false(glint in night.world_lights(null), "a house that is not drawn lights nothing")


# --- the tower -----------------------------------------------------------------------------------

func test_the_beams_stand_back_to_back_and_come_round() -> void:
	var tower := TOWER_SCENE.instantiate() as FaroTower
	add_child_autofree(tower)
	assert_almost_eq(tower.ray(0), -tower.ray(1), Vector2(0.01, 0.01))
	var first: Vector2 = tower.ray(0)
	tower.clock_s = tower.turn_s / 4.0
	assert_almost_ne(tower.ray(0), first, Vector2(1.0, 1.0))
	assert_almost_eq(absf(tower.ray(0).y), tower.reach_tiles * 16.0 * tower.squash, 0.01, "flat, as a circle seen from above and in front")
	tower.clock_s = tower.turn_s
	assert_almost_eq(tower.ray(0), first, Vector2(0.01, 0.01))


func test_the_dark_tower_keeps_the_lit_ones_place() -> void:
	var tower := TOWER_SCENE.instantiate() as FaroTower
	add_child_autofree(tower)
	assert_eq(tower.dark_texture.get_size(), tower.texture.get_size(), "same frame, so the same foot and the same lantern")
	assert_false(tower.is_lit(), "nobody has lit it")
	assert_eq(tower.glints().size(), 0)
	var body := Rect2i(Vector2i.ZERO, Vector2i(tower.texture.get_size()))
	assert_gt(tower.glass.size(), 0)
	for pane: Rect2i in tower.glass:
		assert_true(body.encloses(pane), "a pane of the tower's own lantern")


# --- exactly 1 player, offline -------------------------------------------------------------------

# A solo shell on the lighthouse key pinned to `variant_id`, creatures off; null when it did not land.
func _land(variant_id: StringName) -> GameShell:
	Journey.use(FARO_SOLO._faro_journey())
	ChainVariants.pin(CHAIN, variant_id)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		fail_test("the lone player lands on the lighthouse key")
		return null
	shell.session.body(1).player_input.enabled = false
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	await wait_physics_frames(3)
	await wait_process_frames(3)
	return shell


static func _tower(shell: GameShell) -> FaroTower:
	var found: Array[Node] = shell.island.find_children("*", "FaroTower", true, false)
	return found[0] as FaroTower if found.size() == 1 else null


# The windows of the island's houses that are lit now.
static func _lit_windows(shell: GameShell) -> int:
	var lit: int = 0
	for node: Node in shell.island.find_children("*", "WindowLights", true, false):
		lit += int((node as WindowLights).is_lit())
	return lit


# Lights the lamp by `flag` and checks what is drawn, and that no rule gained a light by it.
func _light(shell: GameShell, tower: FaroTower, flag: StringName) -> void:
	assert_false(tower.is_lit(), "dark until somebody lights it")
	var spots: int = LightSpot.all(shell.session).size()
	shell.session.run_record.set_flag(flag)
	await wait_process_frames(2)
	assert_true(tower.is_lit(), "%s lights it" % flag)
	assert_eq(tower.glints().size(), 1)
	var layer := (tower.find_child(String(FaroTower.BEAM_NODE), true, false) as Node2D).get_parent() as CanvasLayer
	assert_true(layer.visible, "its beams turn at night")
	assert_eq(layer.layer, FaroTower.LAYER)
	assert_true(layer.follow_viewport_enabled, "over the island, not over the screen")
	assert_eq(LightSpot.all(shell.session).size(), spots, "no rule's light came with it")
	WeatherManager.sky.start_at(NOON_S)
	await wait_process_frames(2)
	assert_true(tower.is_lit(), "it burns by day too")
	assert_false(layer.visible, "with no beam to see")


func test_alone_on_the_standard_lighthouse_caridads_windows_and_her_lamp() -> void:
	var shell: GameShell = await _land(&"")
	if shell == null:
		return
	var tower := _tower(shell)
	assert_not_null(tower, "one tower stands")
	if tower == null:
		return
	assert_ne(tower.texture, tower.dark_texture, "a tower somebody tends")
	assert_eq(_lit_windows(shell), 1, "Caridad's house")
	await _light(shell, tower, EstrechoTuning.standard().beam_flag)


func test_alone_on_the_dark_lighthouse_nobody_is_home_until_the_fuel_is_in() -> void:
	var shell: GameShell = await _land(DARK)
	if shell == null:
		return
	var tower := _tower(shell)
	assert_not_null(tower, "one tower stands")
	if tower == null:
		return
	assert_eq(tower.texture, tower.dark_texture, "the tower nobody tends")
	assert_eq(ShelterArtData.standard().shelter_of(shell.island.layout).resource_path, "res://scenes/art/casa_farero_cerrada.tscn", "and the house shut up")
	assert_true(ShelterArtData.standard().hut_shade_for(shell.island.layout.id, CHAIN, DARK), "with the same shade under its roof")
	assert_eq(_lit_windows(shell), 0, "no window lit")
	await _light(shell, tower, EstrechoTuning.standard().beam_flag_unkept)

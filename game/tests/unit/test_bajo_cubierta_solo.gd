extends GutTest
## bajo-cubierta with exactly 1 player, offline (survival-meters "Under a ship's deck"): on the shipwreck
## reef every floor of the ship is shade and a roof, sound plate or rotten, and the ground round her is
## not; at noon the lone player's heat falls in the galley while it rises on the shore; rain does not
## soak them there; siesta time finds shade in the galley; the buoy's open steel deck stays in the sun;
## and the hut's painted shade is not laid over her floors.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const PLAN: HullPlanData = preload("res://resources/hull_carguero.tres")
const T := DataEnums.Terrain
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
## Seconds since dawn: 12:40, siesta time.
const NOON_S: float = 200.0
## A cell of the galley, from the plan's corner.
const GALLEY := Vector2i(8, 2)

var settings_path: String = UserTmp.path("test_bajo_cubierta_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CARGUERO_SOLO._carguero_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _aboard() -> GameShell:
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
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


func _origin(shell: GameShell) -> Vector2i:
	return PLAN.origin_from(shell.island.built.poi_cells[HULL])


# A dry cell of open ground outside the ship, nearest to her.
func _shore(shell: GameShell) -> Vector2i:
	var ground: GridTerrain = shell.island.built.terrain
	var hull: Vector2i = shell.island.built.poi_cells[HULL]
	var found := Vector2i(-1, -1)
	for cell: Vector2i in ground.cells:
		if PLAN.room_on(cell, hull).is_empty() and ground.cells[cell] == T.BEACH and not ground.is_shaded(cell):
			if found.x < 0 or cell.distance_squared_to(hull) < found.distance_squared_to(hull):
				found = cell
	return found


func _at_noon(body: PlayerBody, cell: Vector2i) -> MeterContext:
	body.global_position = IslandLayout.cell_center(cell)
	var context: MeterContext = body._meter_context()
	context.phase = DataEnums.DayPhase.DAY
	context.midday = true
	return context


func test_every_floor_of_the_ship_is_under_her_deck() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell, "the lone player lands on the reef")
	if shell == null:
		return
	var ground: TerrainQuery = shell.session.terrain
	var floors: int = 0
	for cell: Vector2i in shell.island.built.terrain.cells:
		if not [T.WRECK_INTERIOR, T.ROTTEN_DECK].has(ground.terrain_at(cell)):
			continue
		floors += 1
		assert_true(ground.is_shaded(cell) and ground.is_roofed(cell) and ground.is_sheltered(cell), "under her deck at %s" % cell)
	assert_gt(floors, 60, "her rooms, from the passage to the catwalk")
	assert_false(ground.is_shaded(_shore(shell)), "the shore by her is in the sun")
	assert_eq(shell.island.built.shelter_cells.size(), 9, "the camp's own shade is what it was")


func test_the_noon_heat_falls_in_the_galley_and_no_rain_gets_in() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var tuning: SurvivalTuning = body.meters.tuning
	var inside: MeterContext = _at_noon(body, _origin(shell) + GALLEY)
	assert_almost_eq(SurvivalRules.next_heat(60.0, inside, tuning, 40.0), 60.0 - tuning.heat_fall_per_s * 40.0, 0.001, "it falls as in any shade")
	var outside: MeterContext = _at_noon(body, _shore(shell))
	assert_gt(SurvivalRules.next_heat(60.0, outside, tuning, 40.0), 60.0, "on the shore it climbs")
	var soak: SoakTuning = SoakTuning.standard()
	inside.raining = true
	outside.raining = true
	assert_lt(soak.rate(inside), 0.0, "in the rain they dry in the galley")
	assert_eq(soak.rate(outside), soak.rain_per_s, "and soak on the shore")


func test_the_lone_player_takes_a_siesta_aboard() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	WeatherManager.sky.start_at(NOON_S)
	var keeper := shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	body.global_position = IslandLayout.cell_center(_origin(shell) + GALLEY)
	assert_eq(keeper.kind_for(body), RestKeeper.State.SIESTA, "it is siesta time")
	assert_eq(keeper.refusal_for(body), RestKeeper.Note.NONE, "the galley has shade")
	body.global_position = IslandLayout.cell_center(_shore(shell))
	assert_eq(keeper.refusal_for(body), RestKeeper.Note.NO_SHADE, "the shore has none")


func test_her_floors_wear_no_painted_shade() -> void:
	var shell: GameShell = await _aboard()
	assert_not_null(shell)
	if shell == null:
		return
	var ground: GridTerrain = shell.island.built.terrain
	assert_eq(TerrainPaint.shade_mask(_origin(shell) + GALLEY, ground), 0, "the ship draws her own dark")
	var camp: Vector2i = shell.island.built.shelter_cells[4]
	assert_gt(TerrainPaint.shade_mask(camp, ground), 0, "the camp's shade is painted as before")


func test_an_open_steel_deck_stays_in_the_sun() -> void:
	var ground := GridTerrain.new()
	ground.set_cell(Vector2i.ZERO, T.STEEL_DECK)
	ground.set_cell(Vector2i.RIGHT, T.ROTTEN_DECK)
	assert_false(ground.is_shaded(Vector2i.ZERO), "the buoy has no deck overhead")
	assert_true(ground.is_shaded(Vector2i.RIGHT))
	# A plate that gives is a hole of water, in or out of the shade as any water.
	ground.set_cell(Vector2i.RIGHT, T.SHALLOWS)
	assert_false(ground.is_shaded(Vector2i.RIGHT))

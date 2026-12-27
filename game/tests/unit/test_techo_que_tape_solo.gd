extends GutTest
## techo-que-tape with exactly 1 player, offline, at the half-built hotel (survival-meters "Shade with no roof";
## ui-shell "Following the storm", "When the raft-site arrow hides"): the beached car's chassis is shade from the
## sun and nothing else, so nobody is dry or safe from the hurricane under it; the storm's goal leads past the car
## and past a shack that the surge will wade into, to a roof that stays dry; whoever is already under a roof when it
## blows is told to stay, and whoever is not goes to the nearest one; nobody lies down in the wind; and with that
## roof on the screen the arrow stands over it.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO := preload("res://tests/unit/test_el_ciclon_solo.gd")
const CHAIN: StringName = &"storm_family"
## A run whose hotel has the beached car and the rental shack, both at the water's edge.
const RUN_SEED: int = 3
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_techo_que_tape_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, &"hotel")


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _at_the_hotel() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	assert_true(CICLON_SOLO.on_the_key(shell), "the lone player lands on the storm key")
	WeatherManager.stop()
	shell.session.body(1).player_input.enabled = false
	shell.session.body(1).auto_advance = false
	await wait_physics_frames(2)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	return shell


# The cells the starter `poi` shades on the shell's island.
func _shade_of(shell: GameShell, poi: StringName) -> Array[Vector2i]:
	var built: IslandLayout = shell.island.built
	var cells: Array[Vector2i] = []
	for route: StringName in built.route_starts:
		if shell.island.layout.route_start_pois.get(route, &"") == poi:
			for cell: Vector2i in built.terrain.shaded:
				if maxi(absi(cell.x - built.route_starts[route].x), absi(cell.y - built.route_starts[route].y)) <= 1:
					cells.append(cell)
	assert_eq(cells.size(), 9, "%s shades its nine cells" % poi)
	return cells


func _stand(shell: GameShell, cell: Vector2i) -> void:
	shell.session.body(1).global_position = shell.session.to_global(IslandLayout.cell_center(cell))


func _goal(shell: GameShell) -> Objective.Goal:
	return Objective.from(shell.session, 1, shell.island.layout, HudText.load_default(), "es")


func test_solo_the_car_is_shade_and_no_roof() -> void:
	var shell: GameShell = await _at_the_hotel()
	var ground: TerrainQuery = shell.session.terrain
	for cell: Vector2i in _shade_of(shell, &"almendron_varado"):
		assert_true(ground.is_shaded(cell), "%s is out of the sun" % cell)
		assert_true(ground.is_roofed(cell), "%s: nothing is laid by another rule than before" % cell)
		assert_false(ground.is_indoors(cell), "%s is in the rain" % cell)
		assert_false(ground.is_sheltered(cell), "%s is in the wind" % cell)
	for cell: Vector2i in _shade_of(shell, &"caseta_alquiler"):
		assert_true(ground.is_indoors(cell) and ground.is_sheltered(cell), "the shack has its roof: %s" % cell)


func test_solo_the_rain_wets_whoever_sits_by_the_car() -> void:
	var shell: GameShell = await _at_the_hotel()
	var body := shell.session.body(1)
	_stand(shell, _shade_of(shell, &"almendron_varado")[4])
	var context: MeterContext = body.call(&"_meter_context")
	assert_true(context.shaded, "out of the sun")
	assert_true(context.open_to_rain, "and in the rain")


func test_solo_the_goal_leads_to_a_roof_the_sea_does_not_reach() -> void:
	var shell: GameShell = await _at_the_hotel()
	var tide := TideKeeper.of(shell.session)
	var car: Array[Vector2i] = _shade_of(shell, &"almendron_varado")
	var shack: Array[Vector2i] = _shade_of(shell, &"caseta_alquiler")
	CICLON_SOLO._turn(shell, CICLON_SOLO.WARNING_S - 30.0)
	for from: Vector2i in car + shack:
		_stand(shell, from)
		var goal: Objective.Goal = _goal(shell)
		assert_eq(goal.step, Objective.Step.STORM_ROOF, "from %s there is still time to go" % from)
		assert_true(shell.session.terrain.is_sheltered(goal.cell), "from %s: %s is a roof" % [from, goal.cell])
		assert_gt(tide.rings.get(goal.cell, 0), 3, "from %s: %s stays dry" % [from, goal.cell])


func test_solo_nobody_is_sent_out_of_a_roof_into_the_storm() -> void:
	var shell: GameShell = await _at_the_hotel()
	CICLON_SOLO._turn(shell, CICLON_SOLO.WARNING_S + 10.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	_stand(shell, _shade_of(shell, &"caseta_alquiler")[0])
	assert_eq(_goal(shell).step, Objective.Step.STORM_HOLD, "a roof, even one with the sea coming in")
	_stand(shell, _shade_of(shell, &"almendron_varado")[0])
	assert_eq(_goal(shell).step, Objective.Step.STORM_ROOF, "the car is none")


# The back of the shack, behind its roof, shelters nobody with the sea on it: the way is a step, not the hotel.
func test_solo_from_the_shack_s_wet_back_room_the_goal_is_its_own_roof() -> void:
	var shell: GameShell = await _at_the_hotel()
	var ground := shell.session.terrain as GridTerrain
	var roof: Array[Vector2i] = _shade_of(shell, &"caseta_alquiler")
	CICLON_SOLO._turn(shell, CICLON_SOLO.WARNING_S + 125.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	for cell: Vector2i in roof:
		_stand(shell, cell)
		assert_eq(_goal(shell).step, Objective.Step.STORM_HOLD, "%s: under the roof they stay, wet feet and all" % cell)
	var wet: int = 0
	for cell: Vector2i in ground.indoors:
		if ground.is_sheltered(cell) or not roof.any(func(near: Vector2i) -> bool: return maxi(absi(near.x - cell.x), absi(near.y - cell.y)) <= 1):
			continue
		wet += 1
		_stand(shell, cell)
		var goal: Objective.Goal = _goal(shell)
		assert_eq(goal.step, Objective.Step.STORM_ROOF, "%s: the wind comes in" % cell)
		assert_true(roof.has(goal.cell), "from %s to %s: the same shack" % [cell, goal.cell])
	assert_gt(wet, 0, "the surge is in the back room")


func test_solo_a_pit_the_sea_will_fill_holds_nobody() -> void:
	var shell: GameShell = await _at_the_hotel()
	var tide := TideKeeper.of(shell.session)
	var ground := shell.session.terrain as GridTerrain
	var pit: Vector2i = TerrainQuery.NO_CELL
	for cell: Vector2i in tide.rings:
		if tide.rings[cell] == 2 and ground.terrain_at(cell) == DataEnums.Terrain.BEACH and not ground.is_sheltered(cell):
			pit = cell
			break
	ground.structure_shade[pit] = 1
	CICLON_SOLO._turn(shell, CICLON_SOLO.WARNING_S + 10.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing() and ground.is_sheltered(pit), "it shelters, for now")
	_stand(shell, pit)
	var goal: Objective.Goal = _goal(shell)
	assert_eq(goal.step, Objective.Step.STORM_ROOF)
	assert_true(ground.is_roofed(goal.cell) or not tide.surge_takes(goal.cell), "%s lasts" % goal.cell)
	# And nothing offers to lie down where the goal says to leave, though it is not refused while it is dry.
	var body := shell.session.body(1)
	var rest := shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	assert_eq(rest.refusal_for(body), RestKeeper.Note.NONE)
	assert_eq(rest.hint_text(), "")
	_stand(shell, goal.cell)
	assert_eq(_goal(shell).step, Objective.Step.STORM_HOLD)
	assert_ne(rest.hint_text(), "", "there it is offered")


func test_solo_nobody_lies_down_by_the_car_in_the_storm() -> void:
	var shell: GameShell = await _at_the_hotel()
	var body := shell.session.body(1)
	var rest := shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	_stand(shell, _shade_of(shell, &"almendron_varado")[4])
	var climate: ClimateState = body.climate
	climate.phase = DataEnums.DayPhase.NIGHT
	climate.time_of_day_s = DayClock.NIGHT_START_S
	assert_eq(rest.refusal_for(body), RestKeeper.Note.NONE, "on an ordinary night they sleep there")
	rest.blowing_source = func() -> bool: return true
	assert_eq(rest.refusal_for(body), RestKeeper.Note.WAIT_STORM, "not with the hurricane on top")
	climate.phase = DataEnums.DayPhase.DAY
	climate.time_of_day_s = RestTuning.standard().siesta_end_s - 10.0
	assert_eq(rest.kind_for(body), RestKeeper.State.SIESTA)
	assert_eq(rest.refusal_for(body), RestKeeper.Note.WAIT_STORM, "nor in the siesta's hours")


func test_solo_the_arrow_stands_over_the_roof_that_is_meant() -> void:
	var shell: GameShell = await _at_the_hotel()
	var arrow: SiteArrow = shell.hud.site_arrow
	CICLON_SOLO._turn(shell, CICLON_SOLO.WARNING_S - 30.0)
	_stand(shell, _shade_of(shell, &"almendron_varado")[0])
	shell.hud.refresh()
	assert_true(arrow.marks)
	arrow.avoid = func() -> Array[Rect2]: return []
	arrow.to_hud = func(_at: Vector2) -> Vector2: return Vector2(400.0, 200.0)
	arrow.tick()
	assert_eq(arrow.direction(), Vector2i(0, 1), "it points down at the roof")
	assert_true(arrow.arrow_rect().end.y < 200.0 and absf(arrow.arrow_rect().get_center().x - 400.0) <= 1.0, "from right above it: %s" % arrow.arrow_rect())
	arrow.to_hud = func(_at: Vector2) -> Vector2: return Vector2(320.0, 60.0)
	arrow.tick()
	assert_eq(arrow.direction(), Vector2i(0, -1), "behind the top windows it is still a way to go")
	assert_true(SiteArrow.frame.encloses(arrow.arrow_rect()), "%s" % arrow.arrow_rect())
	arrow.to_hud = func(_at: Vector2) -> Vector2: return Vector2(400.0, 200.0)
	arrow.avoid = func() -> Array[Rect2]: return [Rect2(380.0, 150.0, 60.0, 60.0)] as Array[Rect2]
	arrow.tick()
	assert_false(arrow.shown(), "never over a window")
	arrow.avoid = func() -> Array[Rect2]: return []
	arrow.sheltering = false
	arrow.marks = false
	arrow.tick()
	assert_ne(arrow.direction(), Vector2i(0, 1) if arrow.shown() else Vector2i.ONE, "the raft on the screen has none")

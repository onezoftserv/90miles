extends GutTest
## el-almendron-flotante (escape-routes "The almendrón beaches on arrival") with exactly 1 player,
## offline, through the game shell: a car crossing that ends whole leaves the car off the next
## island's landing, offered there, freed and with every fitting in but the fuel, and a fuel jug
## lies on the island; one more jug and it sails again. A car that sank, a raft and a capture's
## landing beach no car.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CAR: StringName = &"almendron"
const SUNK: StringName = &"almendron_hundido"
var settings_path: String = UserTmp.path("test_el_almendron_flotante_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	# Seed 0: the islands as drawn; the coast cay offers no car of its own.
	shell.seed_source = func() -> int: return 0
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _result(route_id: StringName, integrity: float, broken: bool = false) -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = route_id
	result.integrity = integrity
	result.launched = integrity
	result.maximum = 160.0
	result.broken = broken
	result.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": not broken, "dead": false}
	return result


func _land_after(shell: GameShell, result: CrossingResult) -> void:
	shell.travel._results = [result] as Array[CrossingResult]
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)


func _routes(shell: GameShell) -> IslandRoutes:
	return shell.session.get_node(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes


func _offers_car(shell: GameShell) -> bool:
	for route: RouteData in _routes(shell).offered:
		if route != null and route.id == CAR:
			return true
	return false


func _jugs(shell: GameShell) -> int:
	var count: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"bidon" and not item.is_queued_for_deletion():
			count += item.count
	return count


func test_only_the_car_beaches() -> void:
	var car := GameState.content.get_entry(&"routes", CAR) as RouteData
	assert_true(car.beached_on_arrival)
	assert_false(car.vessel_kept_on_arrival, "the car is never beached as a raft")
	assert_eq(car.care_steps.back().item_ids, [&"bidon"] as Array[StringName], "its last step is the fuel")
	for route_id: StringName in [&"raft", &"tabla", &"dolphins", &"swim"]:
		var route := GameState.content.get_entry(&"routes", route_id) as RouteData
		if route != null:
			assert_false(route.beached_on_arrival, "%s beaches no carrier" % route_id)


func test_a_whole_car_lies_off_the_next_landing() -> void:
	var baseline := _shell()
	await _land_after(baseline, _result(&"raft", 80.0))
	var jugs_without: int = _jugs(baseline)
	assert_false(_offers_car(baseline), "the coast cay as drawn offers no car")
	baseline.queue_free()
	await wait_process_frames(2)
	var shell := _shell()
	await _land_after(shell, _result(CAR, 90.0))
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_true(_offers_car(shell), "the car that brought the party is offered here")
	assert_false(shell.session.run_record.has_flag(SUNK), "she is afloat")
	assert_null(shell.travel.spent_carrier(), "and goes on from here")
	assert_true(_routes(shell).discovered.get(CAR, false), "and known")
	var sighting := _routes(shell).sightings.get(CAR) as RouteSighting
	assert_not_null(sighting, "it floats off the landing")
	if sighting == null:
		return
	var route := GameState.content.get_entry(&"routes", CAR) as RouteData
	assert_true(sighting.freed, "its shaft is free already")
	assert_eq(sighting.fed, route.care_units() - 1, "every fitting in but the fuel")
	assert_eq(sighting.stage(), RouteSighting.Stage.FEED)
	assert_eq(sighting.prompt_id, &"fuel_almendron")
	assert_eq(_jugs(shell), jugs_without + 1, "a fuel jug lies on the island")
	# One jug and the car sails again.
	var body := shell.session.body(1)
	body.inventory.add(&"bidon", 1)
	sighting.use(body)
	await wait_process_frames(1)
	assert_eq(sighting.fed, route.care_units(), "fuelled")
	assert_true(sighting.ready_to_ride(), "ready to take the party on")
	assert_true(shell.hud.way_out_lines().has(route.beached_ready_es), "cada-tabla-su-aleta: and the libreta asks for no more")
	assert_false(shell.hud.way_out_lines().has(route.beached_line_es))


# cada-tabla-su-aleta: the libreta told the party to look for "another way off" with their own car afloat beside them,
# and never named it.
func test_the_libreta_writes_the_car_that_brought_them() -> void:
	var shell := _shell()
	await _land_after(shell, _result(CAR, 90.0))
	var car := GameState.content.get_entry(&"routes", CAR) as RouteData
	var routes := _routes(shell)
	assert_true(shell.hud.way_out_lines().has(car.beached_line_es))
	assert_false(shell.hud.way_out_lines().has(routes.hint_of(CAR, "es")), "not the hint of one that never floated")
	routes.reveal_all()
	assert_false(routes.has_untold(), "every other way found, the car is not one to look for")
	assert_eq(routes.beached_line("en"), car.beached_line_en)
	(routes.sightings[CAR] as RouteSighting).gone = true
	assert_eq(routes.beached_line("es"), "", "gone with its riders")


# cada-tabla-su-aleta: the guard said that they sank a car the party had seen go down two islands before.
func test_what_the_sea_took_nobody_else_sinks() -> void:
	var shell := _shell()
	var record: RunRecord = shell.session.run_record
	var caught := _result(CAR, 0.0, true)
	caught.caught = true
	shell.travel.crossing_ended(caught)
	assert_false(record.has_flag(SUNK), "one the cutter rammed is theirs to tell")
	shell.travel._results.clear()
	shell.travel.crossing_ended(_result(&"raft", 0.0, true))
	assert_false(record.has_flag(SUNK), "a raft is no car")
	shell.travel._results.clear()
	shell.travel.crossing_ended(_result(CAR, 90.0))
	assert_false(record.has_flag(SUNK), "one that comes ashore whole is afloat")
	shell.travel._results.clear()
	shell.travel.crossing_ended(_result(CAR, 0.0, true))
	assert_true(record.has_flag(SUNK), "on the bottom")
	var rows: Array[ChainRouteEntryData] = []
	assert_true(IslandRoutes.closed_by_run(record, &"reef_traps", rows).has(CAR), "and no island offers it again")


func test_a_sunk_car_beaches_nothing() -> void:
	var shell := _shell()
	await _land_after(shell, _result(CAR, 0.0, true))
	assert_false(_offers_car(shell), "the car is on the bottom")
	assert_false(_routes(shell).sightings.has(CAR))


func test_a_capture_landing_beaches_nothing() -> void:
	var shell := _shell()
	shell.travel._capture_landing = true
	await _land_after(shell, _result(CAR, 90.0))
	assert_false(_offers_car(shell), "a capture's landing brings no car")


# la-ultima-parada: the last sea is not the car's. Exactly 1 player, offline.
func test_the_car_goes_no_further_than_the_last_island() -> void:
	var shell := _shell()
	while not Journey.is_last(shell.travel.history.current_index() + 1):
		await _land_after(shell, _result(&"raft", 80.0))
	await _land_after(shell, _result(CAR, 90.0))
	assert_true(shell.travel.on_last_island())
	assert_false(_offers_car(shell), "the last island offers no car")
	assert_false(_routes(shell).sightings.has(CAR), "and none floats there")
	assert_gt(_routes(shell).offered.size(), 0, "there is another way out")
	assert_eq(shell.travel.spent_carrier().id, CAR)
	assert_true(shell.session.run_record.has_flag(SUNK), "it went down at the shore, and nobody else sank it")
	var words := shell.hud.rumbo_words
	for locale: String in ["es", "en"]:
		shell.session.locale = locale
		var line: String = words.spent_line(locale)
		assert_false(line.is_empty())
		assert_lte(RouteWords.pages_of(line).size(), 2, line)
	shell.session.locale = "es"
	words.step(RumboWords.ARRIVAL_DELAY_S + 0.1)
	assert_eq(words.last_line, words.spent_line("es"), "the row says where the car stayed")


func test_a_raft_on_the_last_island_says_nothing_of_a_car() -> void:
	var shell := _shell()
	while not Journey.is_last(shell.travel.history.current_index()):
		await _land_after(shell, _result(&"raft", 80.0))
	assert_null(shell.travel.spent_carrier())
	assert_eq(shell.hud.rumbo_words.spent_line("es"), "")

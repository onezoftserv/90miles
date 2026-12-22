extends GutTest
## el-almendron and the companions (npcs-dialogue "Companions"), with exactly 1 player, offline,
## through the real shell: the car carries the whole party. Tomás, who refuses rafts and boards, climbs
## into the almendrón and says why ("los carros americanos no se hunden, los hunden"); Marisol, who
## cannot swim, rides it too, with a line of her own.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}

var settings_path: String = UserTmp.path("test_el_almendron_companions_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func after_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.weather.start_weather(&"calm")
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose companion lot holds `id`, and the island it stands on: [seed, island].
func _seed_of(id: StringName) -> Array[int]:
	for run_seed: int in range(1, 300):
		var plan: Dictionary[StringName, int] = CompanionLot.plan_for(run_seed, GameState.content)
		if plan.has(id):
			return [run_seed, plan[id]] as Array[int]
	return [0, 0] as Array[int]


func _run(id: StringName) -> PlayerBody:
	var found: Array[int] = _seed_of(id)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = found[0]
	if found[1] <= 1:
		shell.session.travel_to("sandbar", 1, "", {1: ARRIVAL}, 0.0)
	else:
		var island: GeneratedIsland = ReefSamples.dressed(found[0], found[1])
		shell.session.travel_to("reef_traps", found[1], island.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	return body


func _join(id: StringName, body: PlayerBody) -> CompanionBody:
	var standing := NpcKeeper.of(shell.session).body_of(id)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return CompanionKeeper.of(shell.session).body_of(id)


# The island offers the car too (as a reef that rolled it would): its carrier waits at the waterline,
# already freed and fitted; the player and the companion stand by it and the player starts it.
func _drive_away(body: PlayerBody, companion: CompanionBody) -> bool:
	var routes := shell.session.get_node("Routes") as IslandRoutes
	var car := GameState.content.get_entry(&"routes", &"almendron") as RouteData
	if not routes.offered.has(car):
		routes.offered.append(car)
	var built: IslandLayout = shell.island.built
	routes.place_sightings(built.terrain, built.size, built.solo_spawn)
	var sighting := routes.sightings.get(&"almendron") as RouteSighting
	assert_not_null(sighting, "the car waits at the waterline")
	if sighting == null:
		return false
	routes.share_care(&"almendron", true, car.care_units(), false)
	routes.discovered[&"almendron"] = true
	body.global_position = sighting.global_position
	companion.global_position = sighting.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_true(RouteStay.names(car, body, shell.session, "es").is_empty(), "nobody stays behind")
	return routes.start_for(1, &"almendron")


func test_both_may_ride_the_car_and_neither_refuses_it() -> void:
	var car := GameState.content.get_entry(&"routes", &"almendron") as RouteData
	for id: StringName in [&"tomas", &"marisol"]:
		var block := (GameState.content.get_entry(&"npcs", id) as NpcData).companion
		assert_true(CompanionKeeper.may_ride(block, car, 1), "%s rides the almendrón" % id)
		assert_false(CompanionKeeper.refuses(block, car), "%s does not refuse it" % id)


func test_tomas_rides_the_almendron_and_says_why() -> void:
	var body := await _run(&"tomas")
	var tomas := await _join(&"tomas", body)
	assert_not_null(tomas, "Tomás joins on his reef cay")
	if tomas == null:
		return
	assert_true(await _drive_away(body, tomas), "the player starts the car")
	var keeper := CompanionKeeper.of(shell.session)
	assert_eq(keeper.last_call, &"tomas_board_almendron_1", "los carros americanos no se hunden, los hunden")
	assert_eq(keeper.aboard_with([1] as Array[int]), [&"tomas"] as Array[StringName], "he climbs in")


func test_marisol_rides_the_almendron_with_a_line_of_her_own() -> void:
	var body := await _run(&"marisol")
	var marisol := await _join(&"marisol", body)
	assert_not_null(marisol, "Marisol joins on the sandbar")
	if marisol == null:
		return
	assert_true(await _drive_away(body, marisol), "the player starts the car")
	var keeper := CompanionKeeper.of(shell.session)
	assert_true(String(keeper.last_call).begins_with("marisol_board_almendron_"), "a car with seats, for once")
	assert_eq(keeper.aboard_with([1] as Array[int]), [&"marisol"] as Array[StringName], "she rides")

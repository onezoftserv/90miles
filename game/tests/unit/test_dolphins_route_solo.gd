extends GutTest
## dolphins (escape-routes "Follow the dolphins"), with exactly 1 player, offline (no hosting, no port,
## no second peer): the pod shows off the beach only at dawn in clear weather, a lone player finds it
## there, follows it into a swim crossing with no shark, and lands on the next island. A test copy of
## the sandbar offers the route (the real sandbar's routes are pinned elsewhere); the reef chain rolls it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COPY_ID: StringName = &"test_sandbar_dolphins"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## Seconds since dawn: dawn runs 0-60, the day 60-360.
const DAWN_S: float = 10.0
const DAY_S: float = 200.0

var settings_path: String = UserTmp.path("test_dolphins_route_solo_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var started: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DAWN_S)
	started.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"dolphins"] as Array[StringName]
	return copy


func _run() -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = _copy()
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	routes = session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	var body := session.body(1)
	body.player_input.enabled = false
	return body


func _pod() -> RouteSighting:
	return routes.sightings.get(&"dolphins") as RouteSighting


func _at(seconds: float, day: int = 1) -> void:
	WeatherManager.sky.clock.set_time(seconds, day)
	WeatherManager.sky.advance(0.001)


func test_the_route_loads_from_data() -> void:
	var route := GameState.content.get_entry(&"routes", &"dolphins") as RouteData
	assert_not_null(route)
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING)
	assert_eq(route.capacity_mode, RouteData.CapacityMode.PER_SWIMMER)
	assert_eq(route.vessel, DataEnums.Vessel.DOLPHIN_POD)
	assert_true(route.riders_swim)
	assert_false(route.starts_discovered)
	assert_eq(route.shark_multiplier, 0.0, "the pod keeps sharks away")
	assert_lt(route.swim_drain_multiplier, 0.4, "an easier swim than binoculars-and-swim")
	assert_false(route.name_es.is_empty())
	assert_false(route.name_en.is_empty())
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_chain_rolls_the_dolphins_and_keeps_the_raft() -> void:
	var rows: Array[StringName] = []
	for row: ChainRouteEntryData in ReefSamples.chain().routes:
		rows.append(row.route_id)
		if row.route_id == &"dolphins":
			assert_false(row.guaranteed, "a rolled route, never the guarantee")
	assert_true(rows.has(&"dolphins"))
	var rolled: int = 0
	for run_seed: int in range(1, 21):
		var ids: Array[StringName] = ReefSamples.island(run_seed).layout.route_ids
		assert_true(ids.has(&"raft"), "seed %d keeps the raft" % run_seed)
		if ids.has(&"dolphins"):
			rolled += 1
	assert_gt(rolled, 0, "some of the first 20 reefs roll the dolphins")


func test_the_pod_waits_off_the_beach_and_shows_only_at_dawn_in_clear_weather() -> void:
	_run()
	var pod := _pod()
	assert_not_null(pod, "placed with the island")
	if pod == null:
		return
	var cell := CreatureNav.cell_of(pod.global_position)
	var ground := island.built.terrain
	assert_true([DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS].has(ground.terrain_at(cell)), "on the water")
	var by_land: bool = false
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if not [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS].has(ground.terrain_at(cell + step)):
			by_land = true
	assert_true(by_land, "beside the beach, so a player on land reaches it")
	pod._process(0.0)
	assert_true(pod.shown() and pod.enabled, "dawn, calm")
	_at(DAY_S)
	pod._process(0.0)
	assert_false(pod.shown() or pod.enabled, "gone by day")
	_at(DAWN_S, 2)
	WeatherManager.sky.weather.apply(&"squall", 100.0, &"", -1.0)
	pod._process(0.0)
	assert_false(pod.shown(), "not in a squall")


func test_solo_finds_the_pod_only_near_it_at_dawn() -> void:
	var body := _run()
	var pod := _pod()
	body.global_position = pod.global_position + Vector2(0.0, 40.0 * PlayerBody.TILE_SIZE)
	routes.discover_check()
	assert_false(routes.is_discovered(&"dolphins"), "too far to see it")
	_at(DAY_S)
	body.global_position = pod.global_position
	routes.discover_check()
	assert_false(routes.is_discovered(&"dolphins"), "no pod by day")
	_at(DAWN_S, 2)
	routes.discover_check()
	assert_true(routes.is_discovered(&"dolphins"), "found at dawn beside it")


func test_solo_follows_the_pod_and_a_tired_swimmer_stays() -> void:
	var body := _run()
	var pod := _pod()
	body.global_position = pod.global_position
	routes.discover_check()
	body.meters.energy = 70.0
	pod.interacted.emit(body)
	assert_eq(started.size(), 0, "under 75 energy nobody swims with them")
	body.meters.energy = 80.0
	pod.interacted.emit(body)
	assert_eq(started.size(), 1)
	assert_eq(started[0][0], &"dolphins")
	assert_eq(started[0][1], [1])
	assert_true(routes.has_left(1))


func test_missing_the_dawn_means_waiting_a_day() -> void:
	var body := _run()
	var pod := _pod()
	body.global_position = pod.global_position
	body.meters.energy = 100.0
	routes.discover_check()
	assert_true(routes.is_discovered(&"dolphins"))
	_at(DAY_S)
	assert_false(routes.start_for(1, &"dolphins"), "refused by day")
	_at(DAWN_S, 2)
	assert_true(routes.start_for(1, &"dolphins"), "the next dawn")


func test_the_pod_crossing_rolls_no_shark() -> void:
	var route := GameState.content.get_entry(&"routes", &"dolphins") as RouteData
	var tuning := CrossingTuning.standard()
	for run_seed: int in 60:
		var rng := RandomNumberGenerator.new()
		rng.seed = run_seed
		var plan := CrossingPlan.roll(route, DataEnums.DistanceBand.COAST, WeatherManager.sky, rng, tuning, 1, 2)
		for beat: CrossingBeat in plan.events:
			assert_ne(beat.kind, CrossingBeat.Kind.SHARK_PASS, "seed %d" % run_seed)


func test_solo_follows_the_dolphins_to_the_next_island() -> void:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.travel_to(String(COPY_ID), 1, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, COPY_ID)
	WeatherManager.sky.start_at(DAWN_S)
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var pod := trip.sightings.get(&"dolphins") as RouteSighting
	assert_not_null(pod)
	if pod == null:
		return
	var body := shell.session.body(1)
	body.global_position = pod.global_position
	body.meters.energy = 90.0
	trip.discover_check()
	pod.use(body)
	assert_true(trip.has_left(1), "gone with the pod")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, &"dolphins")
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	assert_gt(body.meters.energy, 0.0, "the swim is easy enough")
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone swimmer lands")
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_false(shell.session.body(1).left_island)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")

extends GutTest
## gulf-stream (escape-routes "Ride the Gulf Stream"; crossing "Steering and current"), with exactly 1
## player, offline (no hosting, no port, no second peer): the island lays a compass and the charts;
## reading the charts finds the route; a lone navigator (a Maestro, or Navegación 2 by practice)
## carrying both launches the raft into the Stream: the fastest crossing, pushed east at 2 tiles/s
## while nobody aboard navigates, so a navigator who falls in is soon carried past the island (the
## raft lost, the rider spent). The secret broken compass and map never count. A test copy of the
## sandbar offers the route (the real sandbar's routes are pinned elsewhere); the reef chain rolls it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_gulf_stream"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const NIGHT_S: float = DayClock.NIGHT_START_S + 10.0

var settings_path: String = UserTmp.path("test_gulf_stream_route_solo_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var started: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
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
	copy.route_ids = [&"raft", &"gulf_stream"] as Array[StringName]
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
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _route(id: StringName) -> RouteData:
	return GameState.content.get_entry(&"routes", id) as RouteData


# Navegación at `level` by practice (the XP the tuning asks for it).
func _navigation(body: PlayerBody, level: int) -> void:
	var practica := Practica.of(body)
	practica._xp[DataEnums.Skill.NAVIGATION] = practica.tuning.xp_for(level)


# Every pick-up under `root`, at any depth.
func _finds(root: Node, found: Array[WorldItem] = []) -> Array[WorldItem]:
	for child: Node in root.get_children():
		if child is WorldItem:
			found.append(child as WorldItem)
		_finds(child, found)
	return found


func test_the_route_loads_from_data() -> void:
	var route := _route(&"gulf_stream")
	assert_not_null(route)
	assert_eq(route.starter_kind, RouteData.StarterKind.BUILD_SITE)
	assert_eq(route.starter_id, &"raft", "raft-sized: the raft itself")
	assert_eq(route.vessel, DataEnums.Vessel.RAFT)
	assert_gt(route.current_tiles_per_s, _route(&"tarp_sail").current_tiles_per_s, "the Stream pushes harder than the wind")
	assert_lt(route.duration_s.y, _route(&"tarp_sail").duration_s.y, "the fastest crossing")
	assert_eq(route.island_finds, {&"charts": 1, &"compass": 1} as Dictionary[StringName, int], "the island lays the instruments")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_chain_rolls_the_stream_and_keeps_the_raft() -> void:
	var rows: Array[StringName] = []
	for row: ChainRouteEntryData in ReefSamples.chain().routes:
		rows.append(row.route_id)
		if row.route_id == &"gulf_stream":
			assert_false(row.guaranteed, "a rolled route, never the guarantee")
	assert_true(rows.has(&"gulf_stream"))
	var rolled: int = 0
	for run_seed: int in range(1, 31):
		var ids: Array[StringName] = ReefSamples.island(run_seed).layout.route_ids
		assert_true(ids.has(&"raft"), "seed %d keeps the raft" % run_seed)
		if ids.has(&"gulf_stream"):
			rolled += 1
	assert_gt(rolled, 0, "some of the first 30 reefs roll the Stream")


func test_the_charts_find_it_and_the_instruments_lie_on_the_island() -> void:
	var body := _run()
	routes.discover_check()
	assert_false(routes.is_discovered(&"gulf_stream"), "nobody has read the charts")
	body.inventory.add(&"mapa_sin_norte", 1)
	routes.discover_check()
	assert_false(routes.is_discovered(&"gulf_stream"), "the map without north is not the charts")
	body.inventory.add(&"charts", 1)
	routes.discover_check()
	assert_true(routes.is_discovered(&"gulf_stream"), "the Stream is marked in blue")
	var laid := RouteFinds.furnish(session, island.built, island.layout, 1, routes.offered)
	var ids: Array[StringName] = []
	for find: WorldItem in laid:
		ids.append(find.item_id)
	assert_eq(ids, [&"charts", &"compass"] as Array[StringName], "one of each, laid to be found")


func test_only_a_navigator_with_compass_and_charts_launches_into_the_stream() -> void:
	var body := _run()
	island.beach_raft(100.0)
	var raft := session.get_node("Raft") as Raft
	body.global_position = raft.global_position
	body.inventory.add(&"charts", 1)
	routes.discover_check()
	var raft_route := _route(&"raft")
	assert_eq(routes.launch_route(raft_route, body).id, &"raft", "no compass: the raft")
	body.inventory.add(&"brujula_rota", 1)
	assert_eq(routes.launch_route(raft_route, body).id, &"raft", "the broken compass never counts")
	body.inventory.add(&"compass", 1)
	_navigation(body, 1)
	assert_eq(routes.launch_route(raft_route, body).id, &"raft", "Navegación 1 cannot read the Stream")
	body.background_id = &"maestro"
	assert_eq(routes.launch_route(raft_route, body).id, &"gulf_stream", "a Maestro can")
	body.background_id = &""
	_navigation(body, 2)
	assert_eq(routes.launch_route(raft_route, body).id, &"gulf_stream", "so can Navegación 2")
	assert_true(routes.start_for(1, &"raft"))
	assert_eq(started.size(), 1)
	assert_eq(started[0][0], &"gulf_stream")
	assert_eq(started[0][1], [1])
	assert_eq(body.inventory.count_id(&"compass"), 1, "the instruments are kept")


func test_a_navigator_who_falls_in_is_carried_past_the_island() -> void:
	var crossing := CrossingRig.make(self, &"gulf_stream", 1, 100.0, 45.0)
	var body := crossing.body_of(1)
	body.inventory.add(&"compass", 1)
	body.inventory.add(&"charts", 1)
	CrossingRig.run(crossing, 10.0)
	assert_eq(crossing.drift.offset_tiles, 0.0, "navigated: no drift")
	crossing.throw_in(1)
	CrossingRig.run(crossing, 10.0)
	assert_almost_eq(crossing.drift.offset_tiles, 20.0, 0.05, "nobody navigates: 2 tiles/s")
	CrossingRig.run(crossing, 10.0)
	assert_eq(crossing.drift.offset_tiles, 40.0, "at the line")
	crossing.bring_aboard(1)
	CrossingRig.run(crossing, 15.1)
	assert_true(crossing.finished)
	assert_true(CrossingDrift.result_overshot(crossing.result, crossing.route), "carried past the island")


func test_an_overshot_raft_is_lost_and_the_rider_lands_anyway() -> void:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.travel_to(String(COPY_ID), 1, "", {1: ARRIVAL}, 100.0)
	await wait_process_frames(2)
	var result := CrossingResult.new()
	result.route_id = &"gulf_stream"
	result.integrity = 90.0
	result.maximum = 100.0
	result.drift_offset_tiles = 40.0
	result.riders[1] = {"health": 100.0, "energy": 40.0, "aboard": true, "dead": false}
	shell.travel.crossing_ended(result)
	assert_true(await wait_until(func() -> bool: return shell.island.layout.id == &"coast_cay", 3.0), "the rider lands on the next island")
	assert_null(shell.session.get_node_or_null("Raft"), "the Stream kept the raft")
	assert_not_null(shell.session.get_node_or_null("RaftSite"), "an empty site")


func test_solo_navigates_the_stream_to_the_next_island() -> void:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.travel_to(String(COPY_ID), 1, "", {1: ARRIVAL}, 100.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, COPY_ID)
	WeatherManager.sky.start_at(NIGHT_S)
	var body := shell.session.body(1)
	_navigation(body, 2)
	var picked: Array[StringName] = []
	for find: WorldItem in _finds(shell.session):
		if [&"compass", &"charts"].has(find.item_id):
			picked.append(find.item_id)
			body.global_position = find.global_position
			find.interactable.interacted.emit(body)
	assert_eq(picked.size(), 2, "the island laid the compass and the charts")
	assert_eq(body.inventory.count_id(&"compass"), 1)
	assert_eq(body.inventory.count_id(&"charts"), 1)
	var trip := shell.session.get_node("Routes") as IslandRoutes
	trip.discover_check()
	assert_true(trip.is_discovered(&"gulf_stream"), "read the charts")
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft)
	if raft == null:
		return
	body.global_position = raft.global_position
	raft.interactable.interacted.emit(body)
	assert_eq(trip.route_left_by(1), &"gulf_stream", "into the Stream")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(40.0)
	CrossingRig.run(crossing, 40.0)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone navigator lands")
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_false(shell.session.body(1).left_island)
	assert_not_null(shell.session.get_node_or_null("Raft"), "navigated across: the raft is beached")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")

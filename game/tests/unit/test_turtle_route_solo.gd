extends GutTest
## turtle-route (escape-routes "Ride the turtle"), with exactly 1 player, offline (no hosting, no port,
## no second peer): Vieja waits tangled in a ghost net off the beach; a lone player finds her, frees
## her (quicker with a blade in hand), feeds her three raw fish, rides her alone across, and lands on
## the next island. She dives (dumps the riders) on a shark or a squall. A test copy of the sandbar
## offers the route (the real sandbar's routes are pinned elsewhere); the reef chain rolls it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_turtle"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0
const SQUALL := CrossingBeat.Kind.SQUALL
const SHARK := CrossingBeat.Kind.SHARK_PASS

var settings_path: String = UserTmp.path("test_turtle_route_solo_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var started: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)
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
	copy.route_ids = [&"raft", &"turtle"] as Array[StringName]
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


func _vieja() -> RouteSighting:
	return routes.sightings.get(&"turtle") as RouteSighting


func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)


func _let_go(body: PlayerBody) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


func _beats(list: Array) -> Array[RefCounted]:
	var beats: Array[RefCounted] = []
	for pair: Array in list:
		beats.append(CrossingRig.beat(pair[0], pair[1]))
	return beats


func test_the_route_loads_from_data() -> void:
	var route := GameState.content.get_entry(&"routes", &"turtle") as RouteData
	assert_not_null(route)
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING)
	assert_eq(route.capacity_mode, RouteData.CapacityMode.FIXED)
	assert_eq(route.capacity, 2, "two seats")
	assert_eq(route.vessel, DataEnums.Vessel.TURTLE)
	assert_false(route.riders_swim)
	assert_false(route.vessel_kept_on_arrival, "she swims off")
	assert_true(route.needs_care())
	assert_eq(route.feed_item_id, &"fish_raw")
	assert_eq(route.feed_count, 3)
	assert_true(route.dump_triggers.has(RouteData.DumpTrigger.SHARK_ATTACK), "a shark frightens her")
	assert_true(route.dump_triggers.has(RouteData.DumpTrigger.SQUALL), "a squall frightens her")
	assert_false(route.name_es.is_empty())
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_chain_rolls_the_turtle_and_keeps_the_raft() -> void:
	var rows: Array[StringName] = []
	for row: ChainRouteEntryData in ReefSamples.chain().routes:
		rows.append(row.route_id)
		if row.route_id == &"turtle":
			assert_false(row.guaranteed, "a rolled route, never the guarantee")
	assert_true(rows.has(&"turtle"))
	var rolled: int = 0
	for run_seed: int in range(1, 31):
		var ids: Array[StringName] = ReefSamples.island(run_seed).layout.route_ids
		assert_true(ids.has(&"raft"), "seed %d keeps the raft" % run_seed)
		if ids.has(&"turtle"):
			rolled += 1
	assert_gt(rolled, 0, "some of the first 30 reefs roll the turtle")


func test_vieja_waits_tangled_off_the_beach_and_is_found_near() -> void:
	var body := _run()
	var vieja := _vieja()
	assert_not_null(vieja, "placed with the island")
	if vieja == null:
		return
	var cell := CreatureNav.cell_of(vieja.global_position)
	assert_true([DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS].has(island.built.terrain.terrain_at(cell)), "on the water")
	vieja._process(0.0)
	assert_true(vieja.shown(), "no clock: she is there by day")
	assert_eq(vieja.stage(), RouteSighting.Stage.FREE)
	assert_eq(vieja.prompt_id_for(body), &"free_turtle")
	body.global_position = vieja.global_position + Vector2(0.0, 40.0 * PlayerBody.TILE_SIZE)
	routes.discover_check()
	assert_false(routes.is_discovered(&"turtle"), "too far to see her")
	body.global_position = vieja.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(&"turtle"), "found beside her")


func test_solo_frees_her_bare_handed_and_a_knife_is_quicker() -> void:
	var body := _run()
	var vieja := _vieja()
	body.global_position = vieja.global_position
	assert_eq(vieja.hold_time_for(body), 8.0, "bare hands: a long hold")
	body.inventory.add(&"knife", 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == &"knife":
			body.held_slot = i
	assert_eq(vieja.hold_time_for(body), 3.0, "a blade cuts the net")
	var words := HudText.load_default()
	assert_eq(" ".join(InteractPrompt.head_parts(vieja, body, "E", words, "es")), "[E] Cortarle la red a la Vieja")
	body.held_slot = -1
	assert_eq(" ".join(InteractPrompt.head_parts(vieja, body, "E", words, "es")), "[E] Desenredar a la Vieja")
	_hold(body, 4.0)
	assert_eq(vieja.stage(), RouteSighting.Stage.FREE, "half a bare-handed hold frees nothing")
	_let_go(body)
	_hold(body, 8.2)
	_let_go(body)
	assert_eq(vieja.stage(), RouteSighting.Stage.FEED, "freed by one player alone")
	assert_true(vieja.freed)


func test_solo_feeds_her_three_fish_and_only_then_rides_alone() -> void:
	var body := _run()
	var vieja := _vieja()
	body.global_position = vieja.global_position
	routes.discover_check()
	assert_false(routes.start_for(1, &"turtle"), "tangled: she carries nobody")
	vieja.interacted.emit(body)
	assert_eq(vieja.stage(), RouteSighting.Stage.FEED)
	assert_true(vieja.usable_by(body), "rutas-claras: her prompt shows, with what she wants")
	assert_false(vieja.can_care(body), "no fish, nothing to give her")
	assert_false(routes.start_for(1, &"turtle"), "hungry: she carries nobody")
	body.inventory.add(&"fish_raw", 4)
	assert_true(vieja.can_care(body))
	assert_eq(vieja.prompt_id_for(body), &"feed_turtle")
	for i: int in 3:
		vieja.interacted.emit(body)
	assert_eq(vieja.fed, 3)
	assert_eq(body.inventory.count_id(&"fish_raw"), 1, "three fish eaten, one left")
	assert_eq(vieja.stage(), RouteSighting.Stage.RIDE)
	assert_eq(vieja.prompt_id_for(body), &"route_turtle")
	vieja.interacted.emit(body)
	assert_eq(started.size(), 1)
	assert_eq(started[0][0], &"turtle")
	assert_eq(started[0][1], [1], "one rider is a full party")
	assert_eq(vieja.stage(), RouteSighting.Stage.GONE, "she leaves with her riders")
	assert_false(vieja.enabled)


func test_she_dives_on_a_shark_or_a_squall_and_a_tied_rider_holds_on() -> void:
	var crossing := CrossingRig.make(self, &"turtle", 1, 0.0, 90.0, _beats([[1.0, SHARK]]))
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)
	CrossingRig.run(crossing, 1.1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "a shark: she dives")
	var squall := CrossingRig.make(self, &"turtle", 1, 0.0, 90.0, _beats([[1.0, SQUALL]]))
	CrossingRig.run(squall, 1.1)
	assert_eq(squall.rider_state(1), Crossing.Rider.IN_WATER, "a squall: she dives")
	var tied := CrossingRig.make(self, &"turtle", 1, 0.0, 90.0, _beats([[1.0, SQUALL]]))
	tied.tie(1)
	CrossingRig.run(tied, 1.1)
	assert_eq(tied.rider_state(1), Crossing.Rider.TIED, "holding the shell, not thrown")


func test_solo_rides_vieja_to_the_next_island() -> void:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.travel_to(String(COPY_ID), 1, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, COPY_ID)
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var vieja := trip.sightings.get(&"turtle") as RouteSighting
	assert_not_null(vieja)
	if vieja == null:
		return
	var body := shell.session.body(1)
	body.global_position = vieja.global_position
	trip.discover_check()
	assert_true(trip.is_discovered(&"turtle"))
	vieja.use(body)
	body.inventory.add(&"fish_raw", 3)
	for i: int in 3:
		vieja.use(body)
	assert_eq(vieja.stage(), RouteSighting.Stage.RIDE)
	vieja.use(body)
	assert_true(trip.has_left(1), "gone on the turtle")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, &"turtle")
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "on her back, not swimming")
	crossing.plan = CrossingPlan.create(70.0)
	CrossingRig.run(crossing, 70.0)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone rider lands")
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_false(shell.session.body(1).left_island)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")

extends GutTest
## wreck-repair (escape-routes "Repair the wreck"), with exactly 1 player, offline (no hosting, no
## port, no second peer): a fishing launch lies half sunk in the water by the beach; its nails, resin
## and fuel drum are laid round the island; a lone player finds it, bails it out (a long hold), nails
## on four planks, caulks it with two resin, gives it an oar or the fuel drum, and sails it with
## everyone beside it: the safest crossing. A test copy of the sandbar offers the route (the real
## sandbar's routes are pinned elsewhere); the reef chain rolls it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COPY_ID: StringName = &"test_sandbar_wreck"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0
const K := CrossingBeat.Kind

var settings_path: String = UserTmp.path("test_wreck_repair_route_solo_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var started: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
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
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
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


func _wreck() -> RouteSighting:
	return routes.sightings.get(&"wreck_repair") as RouteSighting


func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)


func _let_go(body: PlayerBody) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


# Every pick-up under `root`, at any depth.
func _finds(root: Node, found: Array[WorldItem] = []) -> Array[WorldItem]:
	for child: Node in root.get_children():
		if child is WorldItem:
			found.append(child as WorldItem)
		_finds(child, found)
	return found


func test_the_route_loads_from_data() -> void:
	var route := GameState.content.get_entry(&"routes", &"wreck_repair") as RouteData
	assert_not_null(route)
	assert_eq(route.starter_kind, RouteData.StarterKind.SIGHTING)
	assert_eq(route.capacity_mode, RouteData.CapacityMode.ALL, "everyone")
	assert_eq(route.vessel, DataEnums.Vessel.BOAT)
	assert_eq(route.vessel_integrity, 200, "the repaired boat")
	assert_false(route.vessel_kept_on_arrival)
	assert_true(route.needs_care())
	assert_eq(route.care_units(), 7, "four nails, two resin, one oar or drum")
	assert_eq(route.care_items_at(0), [&"nails"] as Array[StringName])
	assert_eq(route.care_items_at(4), [&"resin"] as Array[StringName])
	assert_eq(route.care_items_at(6), [&"shovel_oar", &"bidon"] as Array[StringName], "an oar or fuel")
	assert_true(route.care_items_at(7).is_empty())
	assert_eq(route.island_finds.get(&"nails", 0), 4, "the island lays what the repair asks")
	assert_eq(route.island_finds.get(&"resin", 0), 2)
	assert_eq(route.island_finds.get(&"bidon", 0), 1)
	assert_lte(route.shark_multiplier, 0.5, "the safest crossing")
	assert_lte(route.threat_multiplier, 0.5)
	assert_true(route.dump_triggers.is_empty(), "nobody is thrown off a launch")
	var words := HudText.load_default()
	for id: StringName in [&"route_wreck_repair", &"free_wreck_repair", &"nail_wreck_repair", &"caulk_wreck_repair", &"oar_wreck_repair"]:
		assert_eq(words.prompt_verbs.get(id, PackedStringArray()).size(), 2, String(id))
		assert_eq(words.prompt_labels.get(id, PackedStringArray()).size(), 2, String(id))
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_reef_chain_rolls_the_wreck_and_keeps_the_raft() -> void:
	var rows: Array[StringName] = []
	for row: ChainRouteEntryData in ReefSamples.chain().routes:
		rows.append(row.route_id)
		if row.route_id == &"wreck_repair":
			assert_false(row.guaranteed, "a rolled route, never the guarantee")
	assert_true(rows.has(&"wreck_repair"))
	var rolled: int = 0
	for run_seed: int in range(1, 31):
		var ids: Array[StringName] = ReefSamples.island(run_seed).layout.route_ids
		assert_true(ids.has(&"raft"), "seed %d keeps the raft" % run_seed)
		if ids.has(&"wreck_repair"):
			rolled += 1
	assert_gt(rolled, 0, "some of the first 30 reefs roll the wreck")


func test_the_wreck_lies_off_the_beach_and_its_parts_round_the_island() -> void:
	var body := _run()
	var wreck := _wreck()
	assert_not_null(wreck, "placed with the island")
	if wreck == null:
		return
	var cell := CreatureNav.cell_of(wreck.global_position)
	assert_true([DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS].has(island.built.terrain.terrain_at(cell)), "in the water")
	wreck._process(0.0)
	assert_true(wreck.shown(), "no clock: it is there at any hour")
	assert_eq(wreck.stage(), RouteSighting.Stage.FREE)
	assert_eq(wreck.prompt_id_for(body), &"free_wreck_repair")
	body.global_position = wreck.global_position + Vector2(0.0, 40.0 * PlayerBody.TILE_SIZE)
	routes.discover_check()
	assert_false(routes.is_discovered(&"wreck_repair"), "too far to see it")
	body.global_position = wreck.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(&"wreck_repair"), "found beside it")
	var laid := RouteFinds.furnish(session, island.built, island.layout, 1, routes.offered)
	var ids: Dictionary[StringName, int] = {}
	var walk: Dictionary[Vector2i, int] = island.built.walk_distances_from(island.built.landing_cells()[0])
	for find: WorldItem in laid:
		ids[find.item_id] = find.count
		var at := CreatureNav.cell_of(find.global_position)
		assert_true(walk.has(at), "%s can be walked to" % find.item_id)
		assert_false(RouteFinds.WATER.has(island.built.terrain.terrain_at(at)), "%s on land" % find.item_id)
	assert_eq(ids, {&"bidon": 1, &"nails": 4, &"resin": 2} as Dictionary[StringName, int], "every part, one stack each")


func test_solo_bails_nails_caulks_and_fuels_it_then_sails_alone() -> void:
	var body := _run()
	var wreck := _wreck()
	body.global_position = wreck.global_position
	routes.discover_check()
	assert_eq(wreck.hold_time_for(body), 10.0, "bailing is a long hold")
	assert_false(routes.start_for(1, &"wreck_repair"), "half sunk: it carries nobody")
	_hold(body, 5.0)
	assert_eq(wreck.stage(), RouteSighting.Stage.FREE, "half a hold bails nothing")
	_let_go(body)
	_hold(body, 10.2)
	_let_go(body)
	assert_eq(wreck.stage(), RouteSighting.Stage.FEED, "bailed by one player alone")
	assert_eq(wreck.prompt_id_for(body), &"nail_wreck_repair")
	assert_true(wreck.usable_by(body), "rutas-claras: its prompt shows, with what it wants")
	assert_false(wreck.can_care(body), "no nails, nothing to offer")
	body.inventory.add(&"nails", 4)
	body.inventory.add(&"resin", 2)
	body.inventory.add(&"bidon", 1)
	body.inventory.add(&"shovel_oar", 1)
	var words := HudText.load_default()
	assert_eq(" ".join(InteractPrompt.head_parts(wreck, body, "E", words, "es")), "[E] Clavarle una tabla a la lancha")
	for i: int in 4:
		wreck.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"nails"), 0)
	assert_eq(wreck.prompt_id_for(body), &"caulk_wreck_repair")
	assert_false(routes.start_for(1, &"wreck_repair"), "leaking: still not")
	for i: int in 2:
		wreck.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"resin"), 0)
	assert_eq(wreck.prompt_id_for(body), &"oar_wreck_repair")
	wreck.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"shovel_oar"), 0, "the oar is the first that counts")
	assert_eq(body.inventory.count_id(&"bidon"), 1, "the drum is kept")
	assert_eq(wreck.fed, 7)
	assert_eq(wreck.stage(), RouteSighting.Stage.RIDE)
	assert_eq(wreck.prompt_id_for(body), &"route_wreck_repair")
	wreck.interacted.emit(body)
	assert_eq(started.size(), 1)
	assert_eq(started[0][0], &"wreck_repair")
	assert_eq(started[0][1], [1], "one rider is everyone")
	assert_eq(wreck.stage(), RouteSighting.Stage.GONE, "it sails off with them")


func test_the_launch_rides_out_a_squall_at_half_the_hit() -> void:
	var crossing := CrossingRig.make(self, &"wreck_repair", 1, 0.0, 70.0, [CrossingRig.beat(1.0, K.SQUALL)])
	assert_eq(crossing.integrity.value, 200.0)
	CrossingRig.run(crossing, 1.1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "nobody is thrown off")
	assert_lt(crossing.integrity.value, 200.0)
	assert_gte(crossing.integrity.value, 200.0 - CrossingTuning.standard().squall_hit * 0.5 - 0.001, "half the squall's hit")
	assert_eq(crossing.drift.offset_tiles, 0.0, "no current under the coast")


func test_solo_repairs_the_wreck_and_lands_on_the_next_island() -> void:
	GameState.content._cache["islands/%s" % COPY_ID] = _copy()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.travel_to(String(COPY_ID), 1, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(shell.island.layout.id, COPY_ID)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	var body := shell.session.body(1)
	var parts: Array[StringName] = []
	for find: WorldItem in _finds(shell.session):
		if [&"nails", &"resin", &"bidon"].has(find.item_id):
			parts.append(find.item_id)
			body.global_position = find.global_position
			find.interactable.interacted.emit(body)
	parts.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(parts, [&"bidon", &"nails", &"resin"] as Array[StringName], "the island laid the parts")
	await wait_process_frames(1)
	assert_eq(body.inventory.count_id(&"nails"), 4, "picked up alone")
	assert_eq(body.inventory.count_id(&"resin"), 2)
	assert_eq(body.inventory.count_id(&"bidon"), 1)
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var wreck := trip.sightings.get(&"wreck_repair") as RouteSighting
	assert_not_null(wreck)
	if wreck == null:
		return
	body.global_position = wreck.global_position
	trip.discover_check()
	assert_true(trip.is_discovered(&"wreck_repair"))
	wreck.use(body)
	assert_eq(wreck.stage(), RouteSighting.Stage.FEED)
	for i: int in 7:
		wreck.use(body)
	assert_eq(wreck.stage(), RouteSighting.Stage.RIDE)
	wreck.use(body)
	assert_true(trip.has_left(1), "gone in the launch")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, &"wreck_repair")
	assert_eq(crossing.integrity.value, 200.0)
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone sailor lands")
	assert_eq(shell.island.layout.id, &"coast_cay")
	assert_false(shell.session.body(1).left_island)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")

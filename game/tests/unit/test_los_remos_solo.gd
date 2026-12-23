extends GutTest
## los-remos with exactly 1 player, offline: no hosting, no port, no second peer (escape-routes "The
## rowboat", "Mending the rowboat", "The rowboat's crossing"; island-generation "A starter the island
## already stands"). On a test copy of the sandbar offering the rowboat, the lone player's own holds:
## half of the 8 s bailing bails nothing and a whole one does; half of a 12 s oar shapes nothing and a
## whole one shapes one; with one oar it carries nobody and the prompt still asks for the second; a
## ready shovel oar counts after the hardwood. On a journey whose second stop is the lighthouse key,
## the lone player picks up the two hardwood the island lays, finds the rowboat tied at the dock,
## bails it, shapes both oars, rows away on a boat of integrity 120 and lands on the next island with
## nothing beached; Papo beside it halves both holds; the dark lighthouse keeps its rowboat; and the
## island's creatures list the dock once.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FARO_SOLO := preload("res://tests/unit/test_el_faro_solo.gd")
const COPY_ID: StringName = &"test_sandbar_bote_remos"
const ROUTE: StringName = &"bote_remos"
const CHAIN: StringName = &"lighthouse_caridad"
const DOCK: StringName = &"lighthouse_dock"
const PAPO: StringName = &"papo"
const DARK: StringName = &"apagado"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const FRAME_S: float = 1.0 / 60.0
const HINT_ES: String = "Al bote del muelle le faltan los dos remos. Achícalo y tállalos de madera dura (un remo pala vale por uno); la madera anda tirá por el cayo."

var settings_path: String = UserTmp.path("test_los_remos_solo_settings.cfg")
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes
var started: Array = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	started.clear()
	# Run seed 3 draws the dark lighthouse on island 2: these cases take the standard unless they pin.
	ChainVariants.pin(CHAIN, &"")
	Journey.use(FARO_SOLO._faro_journey())


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# --- the sandbar copy: the holds -------------------------------------------------------------------

func _copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", ROUTE] as Array[StringName]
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


func _boat_of(trip: IslandRoutes) -> RouteSighting:
	return trip.sightings.get(ROUTE) as RouteSighting


# Holds interact for `seconds`, then lets go.
func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


func test_solo_bails_in_eight_seconds_and_shapes_each_oar_in_twelve() -> void:
	var body := _run()
	var boat := _boat_of(routes)
	assert_not_null(boat, "the rowboat floats off the copy's beach")
	if boat == null:
		return
	body.global_position = boat.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(ROUTE), "found beside it")
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "full of rainwater")
	assert_eq(boat.hold_time_for(body), 8.0, "bailing is an 8 s hold")
	assert_false(routes.start_for(1, ROUTE), "swamped: it carries nobody")
	_hold(body, 4.0)
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "half a hold bails nothing")
	_hold(body, 8.2)
	assert_eq(boat.stage(), RouteSighting.Stage.FEED, "bailed by one player alone")
	body.inventory.add(&"hardwood", 2)
	assert_eq(boat.hold_time_for(body), 12.0, "an oar is shaped in 12 s")
	var words := HudText.load_default()
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "es")), "[E] Tallarle un remo al bote")
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "en")), "[E] Shape an oar for the rowboat")
	assert_eq(InteractPrompt.care_lines(boat, body, words, "es"), PackedStringArray(["Madera dura o remo pala: 0/2"]))
	_hold(body, 6.0)
	assert_eq(boat.fed, 0, "half a hold shapes nothing")
	assert_eq(body.inventory.count_id(&"hardwood"), 2)
	_hold(body, 12.2)
	assert_eq(boat.fed, 1, "a whole hold shapes one oar")
	assert_eq(body.inventory.count_id(&"hardwood"), 1, "from one piece of hardwood")
	assert_eq(InteractPrompt.care_lines(boat, body, words, "es"), PackedStringArray(["Madera dura o remo pala: 1/2"]))
	assert_false(routes.start_for(1, ROUTE), "one oar: it carries nobody yet")
	_hold(body, 12.2)
	assert_eq(boat.fed, 2)
	assert_eq(body.inventory.count_id(&"hardwood"), 0)
	assert_eq(boat.stage(), RouteSighting.Stage.RIDE, "both oars in")
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "es")), "[E] Zarpar en el bote")
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "en")), "[E] Sail the rowboat")
	boat.interacted.emit(body)
	assert_eq(started.size(), 1)
	assert_eq(started[0][0], ROUTE)
	assert_eq(started[0][1], [1], "one rider is everyone")
	assert_eq(boat.stage(), RouteSighting.Stage.GONE, "it rows off with them")


func test_with_one_oar_it_carries_nobody_and_asks_for_the_second() -> void:
	var body := _run()
	var boat := _boat_of(routes)
	body.global_position = boat.global_position
	routes.discover_check()
	boat.interacted.emit(body)
	body.inventory.add(&"hardwood", 1)
	boat.interacted.emit(body)
	assert_eq(boat.fed, 1, "one oar in")
	assert_eq(boat.stage(), RouteSighting.Stage.FEED)
	assert_false(routes.start_for(1, ROUTE), "refused")
	assert_true(started.is_empty())
	var words := HudText.load_default()
	assert_eq(boat.prompt_id_for(body), &"oar_bote_remos", "the prompt still asks for an oar")
	assert_eq(" ".join(InteractPrompt.care_lines(boat, body, words, "es")), "Te falta madera dura o remo pala: 1/2", "with nothing in hand")
	assert_eq(" ".join(InteractPrompt.care_lines(boat, body, words, "en")), "You need hardwood or shovel oar: 1/2")


func test_a_ready_oar_counts_after_the_hardwood() -> void:
	var body := _run()
	var boat := _boat_of(routes)
	body.global_position = boat.global_position
	routes.discover_check()
	boat.interacted.emit(body)
	assert_eq(boat.stage(), RouteSighting.Stage.FEED, "bailed")
	body.inventory.add(&"shovel_oar", 1)
	body.inventory.add(&"hardwood", 1)
	boat.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"hardwood"), 0, "the hardwood goes in first")
	assert_eq(body.inventory.count_id(&"shovel_oar"), 1)
	boat.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"shovel_oar"), 0, "then the ready oar")
	assert_eq(boat.stage(), RouteSighting.Stage.RIDE, "and it takes riders")
	assert_true(routes.start_for(1, ROUTE))
	assert_eq(started.size(), 1)


# --- the lighthouse key, through the shell ---------------------------------------------------------

# A solo shell on the lighthouse key, creatures on or off. Null when the travel did not land there.
func _on_the_lighthouse(creatures: bool) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = creatures
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	shell.session.body(1).player_input.enabled = false
	return shell


static func _apart(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


func test_solo_rows_away_from_the_lighthouse() -> void:
	var shell: GameShell = await _on_the_lighthouse(false)
	assert_not_null(shell, "the lone player lands on the lighthouse key")
	if shell == null:
		return
	var body := shell.session.body(1)
	var built: IslandLayout = shell.island.built
	var dock: Vector2i = built.poi_cells[DOCK]
	assert_eq(built.route_starts[ROUTE], dock, "the rowboat starts at the dock")
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var boat := _boat_of(trip)
	assert_not_null(boat, "tied at the dock")
	if boat == null:
		return
	var cell := CreatureNav.cell_of(boat.global_position)
	assert_true(TerrainQuery.is_water(built.terrain.terrain_at(cell)), "on the water")
	assert_lte(_apart(cell, dock), 2, "beside the dock")
	var wood: int = 0
	for item: Node in shell.session.pickups.get_children():
		var find := item as WorldItem
		if find == null or find.item_id != &"hardwood":
			continue
		wood += find.count
		body.global_position = find.global_position
		find.interactable.interacted.emit(body)
	assert_eq(wood, 2, "the key lays two hardwood")
	await wait_process_frames(1)
	assert_eq(body.inventory.count_id(&"hardwood"), 2, "picked up alone")
	body.global_position = boat.global_position
	trip.discover_check()
	assert_true(trip.is_discovered(ROUTE))
	assert_eq(trip.hint_of(ROUTE, "es"), HINT_ES, "what it lacks, once found")
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "full of rainwater")
	assert_eq(boat.hold_time_for(body), 8.0)
	var words := HudText.load_default()
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "es")), "[E] Achicar el bote")
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "en")), "[E] Bail out the rowboat")
	boat.use(body)
	assert_eq(boat.stage(), RouteSighting.Stage.FEED, "bailed by one player alone")
	assert_eq(boat.hold_time_for(body), 12.0)
	for i: int in 2:
		boat.use(body)
	assert_eq(body.inventory.count_id(&"hardwood"), 0, "both pieces shaped into oars")
	assert_eq(boat.stage(), RouteSighting.Stage.RIDE)
	assert_eq(" ".join(InteractPrompt.head_parts(boat, body, "E", words, "es")), "[E] Zarpar en el bote")
	boat.use(body)
	assert_true(trip.has_left(1), "gone in the rowboat")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	assert_eq(crossing.route.id, ROUTE)
	assert_eq(crossing.integrity.value, 120.0, "a boat of integrity 120")
	crossing.plan = CrossingPlan.create(60.0)
	CrossingRig.run(crossing, 60.0)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the lone rower lands")
	assert_eq(shell.island.layout.id, &"reef_traps_3")
	assert_null(shell.session.get_node_or_null("Raft"), "the keeper's rowboat is not beached, and no raft came along")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_papo_beside_the_rowboat_halves_both_holds() -> void:
	var shell: GameShell = await _on_the_lighthouse(false)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var boat := _boat_of(trip)
	body.global_position = boat.global_position
	assert_eq(boat.hold_time_for(body), 8.0, "alone, 8 s to bail")
	var keeper := CompanionKeeper.of(shell.session)
	keeper.join_later(PAPO, boat.global_position + Vector2(8.0, 0.0))
	await wait_physics_frames(3)
	var papo := keeper.body_of(PAPO)
	assert_not_null(papo, "Papo stands beside the rowboat")
	if papo == null:
		return
	papo.global_position = boat.global_position + Vector2(8.0, 0.0)
	assert_almost_eq(CompanionSkill.repair_factor_at(boat), 2.0, 0.0001, "he mends twice as fast")
	assert_almost_eq(boat.hold_time_for(body), 4.0, 0.0001, "the bailing takes 4 s")
	boat.use(body)
	assert_eq(boat.stage(), RouteSighting.Stage.FEED)
	body.inventory.add(&"hardwood", 1)
	assert_almost_eq(boat.hold_time_for(body), 6.0, 0.0001, "and an oar 6 s")
	papo.global_position = boat.global_position + Vector2(40.0 * PlayerBody.TILE_SIZE, 0.0)
	assert_almost_eq(boat.hold_time_for(body), 12.0, 0.0001, "out of his reach, 12 s again")


func test_the_dark_lighthouse_keeps_its_rowboat() -> void:
	ChainVariants.pin(CHAIN, DARK)
	var shell: GameShell = await _on_the_lighthouse(false)
	assert_not_null(shell)
	if shell == null:
		return
	assert_eq(ChainVariants.variant_id(shell.island.layout), DARK, "the lighthouse is dark this run")
	var built: IslandLayout = shell.island.built
	var dock: Vector2i = built.poi_cells[DOCK]
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var boat := _boat_of(trip)
	assert_not_null(boat, "her rowboat is still tied at the dock")
	if boat == null:
		return
	assert_lte(_apart(CreatureNav.cell_of(boat.global_position), dock), 2, "beside the dock, as on the standard island")
	assert_eq(boat.stage(), RouteSighting.Stage.FREE, "full of rainwater")


func test_the_islands_creatures_list_the_dock_once() -> void:
	var shell: GameShell = await _on_the_lighthouse(true)
	assert_not_null(shell)
	if shell == null:
		return
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_not_null(spawner, "creatures on")
	if spawner == null:
		return
	var docks: int = 0
	for poi: Dictionary in spawner.island_pois():
		if poi["id"] == DOCK:
			docks += 1
			assert_eq(poi["anchor"], shell.island.built.poi_cells[DOCK])
	assert_eq(docks, 1, "the rowboat's start and the standing dock are one dock")

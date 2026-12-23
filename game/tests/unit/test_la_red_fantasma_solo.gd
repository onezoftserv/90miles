extends GutTest
## la-red-fantasma (escape-routes "Vieja waits at her ghost net"; island-generation "A start stands as
## scenery"), with exactly 1 player, offline (no hosting, no port, no second peer): on a generated
## reef that rolled the turtle and holds her ghost net, Vieja waits tangled on the water beside the
## net's rock, the net is drawn there and nothing is laid on it, and one player frees her by hand,
## feeds her and rides her alone. Without a start she waits by the raft site, as before; a carrier
## with a start is placed before the others, so none takes her place.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const REEF: StringName = &"reef_traps"
const NET: StringName = &"red_fantasma"
const TURTLE: StringName = &"turtle"
const COPY_ID: StringName = &"test_sandbar_red_fantasma"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const FRAME_S: float = 1.0 / 60.0
## Run seeds searched for a first reef (island 3, the shipped chain) that offers the turtle with her net.
const SEARCH_SEEDS: int = 40
const T := DataEnums.Terrain

var settings_path: String = UserTmp.path("test_la_red_fantasma_solo_settings.cfg")
var run_seed: int = -1
var reef: GeneratedIsland = null
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes


func before_all() -> void:
	for value: int in range(1, SEARCH_SEEDS + 1):
		# parajes-del-arrecife: the reef a run travels to is dressed from its seed.
		var found: GeneratedIsland = ReefSamples.dressed(value)
		if found.layout.route_starts.has(TURTLE):
			run_seed = value
			reef = found
			return


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(200.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# One offline player on `layout`, the way the level furnishes any island (creatures off).
func _run(layout: IslandLayoutData) -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = layout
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
	var body := session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return body


func _copy(offered: Array[StringName]) -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = offered
	return copy


func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)


func _let_go(body: PlayerBody) -> void:
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


static func _steps(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


# The land cell of `built` beside water farthest from `from` (reading order breaks ties).
static func _far_shore(built: IslandLayout, from: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var ground: DataEnums.Terrain = built.terrain.terrain_at(cell)
			if ground == T.DEEP or ground == T.SHALLOWS:
				continue
			var shore: bool = false
			for step: Vector2i in IslandLayout.STEPS:
				var side: DataEnums.Terrain = built.terrain.terrain_at(cell + step)
				if side == T.SHALLOWS or side == T.DEEP:
					shore = true
			if shore and (best.x < 0 or (cell - from).length_squared() > (best - from).length_squared()):
				best = cell
	return best


func test_a_first_reef_offers_vieja_with_her_net() -> void:
	assert_gt(run_seed, 0, "one of the first %d reefs offers the turtle with her net" % SEARCH_SEEDS)
	if reef == null:
		return
	gut.p("run seed %d: island 3 offers %s, the net at %s" % [run_seed, reef.layout.route_ids, reef.layout.route_starts[TURTLE]])
	assert_true(reef.layout.route_ids.has(&"raft"), "the raft is still guaranteed")
	assert_eq(reef.layout.route_start_pois[TURTLE], NET)


func test_solo_finds_vieja_tangled_beside_her_net_and_frees_feeds_and_rides_her() -> void:
	if reef == null:
		fail_test("no reef with the net to stand on")
		return
	var body := _run(reef.layout)
	var anchor: Vector2i = island.built.route_starts.get(TURTLE, Vector2i(-1, -1))
	assert_eq(anchor, reef.layout.route_starts[TURTLE], "the built island holds her net")
	var vieja := routes.sightings.get(TURTLE) as RouteSighting
	assert_not_null(vieja, "Vieja is on the island")
	if vieja == null:
		return
	var cell := CreatureNav.cell_of(vieja.global_position)
	assert_eq(_steps(cell, anchor), 1, "on the water beside the net's rock")
	assert_true([T.SHALLOWS, T.DEEP].has(island.built.terrain.terrain_at(cell)), "in the water")
	assert_eq(island.built.terrain.terrain_at(anchor), T.ROCK, "the net is on the rock")
	var far: Vector2i = island.built.raft_site
	assert_gt(_steps(cell, IslandRoutes.shore_water_cell(island.built.terrain, island.built.size, far, [])), 4, "not by the raft any more")
	vieja._process(0.0)
	assert_true(vieja.shown(), "no clock: she is there by day")
	assert_eq(vieja.stage(), RouteSighting.Stage.FREE, "tangled")
	# One player alone: found beside her, freed by a bare-handed hold, fed three fish, ridden.
	body.global_position = vieja.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(TURTLE), "found beside her net")
	assert_eq(vieja.hold_time_for(body), 8.0, "bare hands: a long hold")
	_hold(body, 8.2)
	_let_go(body)
	assert_eq(vieja.stage(), RouteSighting.Stage.FEED, "freed by one player alone")
	body.inventory.add(&"fish_raw", 3)
	for i: int in 3:
		vieja.interacted.emit(body)
	assert_eq(vieja.stage(), RouteSighting.Stage.RIDE, "fed")
	var started: Array = []
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void: started.append([id, peers]))
	vieja.interacted.emit(body)
	assert_eq(started.size(), 1, "the route starts")
	if started.size() == 1:
		assert_eq(started[0][0], TURTLE)
		assert_eq(started[0][1], [1], "one rider is a full party")


func test_the_net_is_drawn_on_its_rock_and_nothing_is_laid_on_it() -> void:
	if reef == null:
		fail_test("no reef with the net to stand on")
		return
	_run(reef.layout)
	var anchor: Vector2i = island.built.route_starts[TURTLE]
	var entry: Dictionary = {"cell": anchor, "decor_id": NET}
	assert_true(island.built.decor.has(entry), "the net stands on the island as scenery")
	var view := island.get_node_or_null(^"Decor") as DecorView
	assert_not_null(view, "the Decor child")
	if view == null:
		return
	var piece: Dictionary = view.piece_for(entry)
	assert_eq(piece["kind"], DecorView.PIECE_FLAT, "drawn flat on its rock, under the actors")
	var look := piece["look"] as DecorLook
	assert_not_null(look)
	if look != null:
		assert_eq(look.texture.resource_path, "res://assets/art/structures/red_fantasma.png")
		assert_eq(piece["region"], Rect2(Vector2.ZERO, look.texture.get_size()), "its whole frame")
	# Every keeper that lays something after the island is built keeps clear of it.
	assert_true(BuriedCaches._standing_cells(island.built).has(anchor), "the buried caches keep clear")
	assert_true(TideBand._standing(island.built).has(anchor), "the tide keeps clear")
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if node is Node2D and session.is_ancestor_of(node) and not (node is RouteSighting):
			assert_ne(CreatureNav.cell_of((node as Node2D).global_position), anchor, "%s is not on the net" % node.name)


func test_the_shell_lands_a_lone_player_on_the_reef_with_vieja_at_her_net() -> void:
	if reef == null:
		fail_test("no reef with the net to stand on")
		return
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = run_seed
	shell.session.travel_to(String(REEF), 3, reef.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	assert_eq(IslandLayoutWriter.digest(shell.island.layout), reef.island_hash, "the reef generated again, net and all")
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var vieja := trip.sightings.get(TURTLE) as RouteSighting
	assert_not_null(vieja)
	if vieja == null:
		return
	var anchor: Vector2i = reef.layout.route_starts[TURTLE]
	assert_eq(_steps(CreatureNav.cell_of(vieja.global_position), anchor), 1, "beside her net")
	var body := shell.session.body(1)
	body.global_position = vieja.global_position
	trip.discover_check()
	vieja.use(body)
	body.inventory.add(&"fish_raw", 3)
	for i: int in 3:
		vieja.use(body)
	assert_eq(vieja.stage(), RouteSighting.Stage.RIDE)
	vieja.use(body)
	assert_true(trip.has_left(1), "gone on the turtle")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.size() == 1:
		var crossing := shell.crossings[0] as Crossing
		assert_eq(crossing.route.id, TURTLE)
		assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "on her back, alone")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_without_a_start_she_waits_by_the_raft_as_before() -> void:
	var offered: Array[StringName] = [&"raft", TURTLE]
	_run(_copy(offered))
	assert_eq(island.built.route_starts.size(), 0)
	var vieja := routes.sightings.get(TURTLE) as RouteSighting
	assert_not_null(vieja)
	if vieja == null:
		return
	assert_eq(CreatureNav.cell_of(vieja.global_position), _by_raft(island.built), "on the water nearest the raft site, clear of the raft")


func test_a_started_carrier_goes_first_and_no_other_takes_her_place() -> void:
	# The dolphins are offered before the turtle, and her net is on the shore where the dolphins would wait.
	var offered: Array[StringName] = [&"raft", &"dolphins", TURTLE]
	var plain := IslandLayout.build(_copy(offered))
	var dolphins_cell: Vector2i = IslandRoutes.shore_water_cell(plain.terrain, plain.size, plain.raft_site, [])
	var anchor := Vector2i(-1, -1)
	for step: Vector2i in IslandLayout.STEPS:
		var ground: DataEnums.Terrain = plain.terrain.terrain_at(dolphins_cell + step)
		if anchor.x < 0 and ground != T.DEEP and ground != T.SHALLOWS:
			anchor = dolphins_cell + step
	assert_gte(anchor.x, 0, "a shore cell beside the dolphins' water")
	var copy := _copy(offered)
	copy.route_starts = {TURTLE: anchor} as Dictionary[StringName, Vector2i]
	copy.route_start_pois = {TURTLE: NET} as Dictionary[StringName, StringName]
	_run(copy)
	var vieja := routes.sightings.get(TURTLE) as RouteSighting
	var dolphins := routes.sightings.get(&"dolphins") as RouteSighting
	assert_not_null(vieja)
	assert_not_null(dolphins)
	if vieja == null or dolphins == null:
		return
	var her: Vector2i = CreatureNav.cell_of(vieja.global_position)
	assert_eq(_steps(her, anchor), 1, "Vieja beside her net, though the dolphins come first in the list")
	assert_gte(_steps(CreatureNav.cell_of(dolphins.global_position), her), IslandRoutes.SIGHTING_APART_TILES, "the dolphins keep their distance")


func test_a_start_far_from_the_raft_leaves_the_other_carriers_where_they_were() -> void:
	var offered: Array[StringName] = [&"raft", &"dolphins", TURTLE]
	var plain := IslandLayout.build(_copy(offered))
	var dolphins_cell: Vector2i = _by_raft(plain)
	var far: Vector2i = _far_shore(plain, plain.raft_site)
	var copy := _copy(offered)
	copy.route_starts = {TURTLE: far} as Dictionary[StringName, Vector2i]
	copy.route_start_pois = {TURTLE: NET} as Dictionary[StringName, StringName]
	_run(copy)
	var vieja := routes.sightings.get(TURTLE) as RouteSighting
	var dolphins := routes.sightings.get(&"dolphins") as RouteSighting
	assert_not_null(vieja)
	assert_not_null(dolphins)
	if vieja == null or dolphins == null:
		return
	assert_eq(_steps(CreatureNav.cell_of(vieja.global_position), far), 1, "beside a net on the far shore")
	assert_eq(CreatureNav.cell_of(dolphins.global_position), dolphins_cell, "the dolphins by the raft, as before")


# cada-cosa-a-mano: the water nearest the raft site that is clear of the ground the raft lies on.
func _by_raft(built: IslandLayout) -> Vector2i:
	var none: Array[Vector2i] = []
	return IslandRoutes.clear_shore_cell(built.terrain, built.size, built.raft_site, none, IslandLayout.raft_ground(built.raft_site, StructureArt.land_side(built.terrain, built.raft_site)))

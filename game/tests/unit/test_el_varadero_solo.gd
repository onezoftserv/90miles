extends GutTest
## el-varadero (escape-routes "The stranded launch lies at its haul-out"), with exactly 1 player,
## offline (no hosting, no port, no second peer): on a generated reef that rolled the wreck, the
## haul-out lies on the beach (log rollers, a rope coil, a tar can), drawn there and kept clear; the
## launch lies on the water beside it, and Papo stands beside it. One player alone bails, nails,
## caulks and fuels the launch and sails it, as before.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const REEF: StringName = &"reef_traps"
const HAUL_OUT: StringName = &"varadero"
const WRECK: StringName = &"wreck_repair"
const PAPO: StringName = &"papo"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## Run seeds searched for a first reef (island 3, the shipped chain) that offers the wreck at its haul-out.
const SEARCH_SEEDS: int = 60
const T := DataEnums.Terrain

var settings_path: String = UserTmp.path("test_el_varadero_solo_settings.cfg")
var run_seed: int = -1
var reef: GeneratedIsland = null
var island: SandbarIsland
var session: CoopSession
var routes: IslandRoutes


func before_all() -> void:
	for value: int in range(1, SEARCH_SEEDS + 1):
		# parajes-del-arrecife: the reef a run travels to is dressed from its seed.
		var found: GeneratedIsland = ReefSamples.dressed(value)
		if found.layout.route_starts.has(WRECK):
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


static func _steps(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func test_a_first_reef_offers_the_wreck_at_its_haul_out() -> void:
	assert_gt(run_seed, 0, "one of the first %d reefs offers the wreck at its haul-out" % SEARCH_SEEDS)
	if reef == null:
		return
	gut.p("run seed %d: island 3 offers %s, the haul-out at %s" % [run_seed, reef.layout.route_ids, reef.layout.route_starts[WRECK]])
	assert_true(reef.layout.route_ids.has(&"raft"), "the raft is still guaranteed")
	assert_eq(reef.layout.route_start_pois[WRECK], HAUL_OUT)


func test_the_launch_lies_beside_the_haul_out_drawn_on_the_beach_and_kept_clear() -> void:
	if reef == null:
		fail_test("no reef with the haul-out to stand on")
		return
	var body := _run(reef.layout)
	var anchor: Vector2i = island.built.route_starts.get(WRECK, Vector2i(-1, -1))
	assert_eq(anchor, reef.layout.route_starts[WRECK], "the built island holds the haul-out")
	assert_eq(island.built.terrain.terrain_at(anchor), T.BEACH, "on the beach sand")
	var entry: Dictionary = {"cell": anchor, "decor_id": HAUL_OUT}
	assert_true(island.built.decor.has(entry), "the haul-out stands on the island as scenery")
	var view := island.get_node_or_null(^"Decor") as DecorView
	assert_not_null(view, "the Decor child")
	if view != null:
		var piece: Dictionary = view.piece_for(entry)
		assert_eq(piece["kind"], DecorView.PIECE_FLAT, "drawn flat on the sand, under the actors")
		var look := piece["look"] as DecorLook
		assert_not_null(look)
		if look != null:
			assert_eq(look.texture.resource_path, "res://assets/art/structures/varadero.png")
			assert_eq(piece["region"], Rect2(Vector2.ZERO, Vector2(32.0, 16.0)), "its whole frame")
	var launch := routes.sightings.get(WRECK) as RouteSighting
	assert_not_null(launch, "the launch is on the island")
	if launch == null:
		return
	var cell := CreatureNav.cell_of(launch.global_position)
	assert_eq(_steps(cell, anchor), 1, "on the water beside the haul-out")
	assert_true([T.SHALLOWS, T.DEEP].has(island.built.terrain.terrain_at(cell)), "afloat")
	# Every keeper that lays something after the island is built keeps clear of it.
	assert_true(BuriedCaches._standing_cells(island.built).has(anchor), "the buried caches keep clear")
	assert_true(TideBand._standing(island.built).has(anchor), "the tide keeps clear")
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if node is Node2D and session.is_ancestor_of(node) and not (node is RouteSighting):
			assert_ne(CreatureNav.cell_of((node as Node2D).global_position), anchor, "%s is not on the haul-out" % node.name)
	# Found beside it, by one player alone.
	launch._process(0.0)
	assert_true(launch.shown(), "no clock: it is there at any hour")
	body.global_position = launch.global_position
	routes.discover_check()
	assert_true(routes.is_discovered(WRECK), "found at the haul-out")


func test_the_shell_stands_papo_at_the_haul_out_and_a_lone_player_sails_the_launch() -> void:
	if reef == null:
		fail_test("no reef with the haul-out to stand on")
		return
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = run_seed
	# No creatures: a patrol boat that sees a launch refuses it, which is another spec's rule.
	shell.island.with_creatures = false
	shell.session.travel_to(String(REEF), 3, reef.island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	shell.island.with_creatures = false
	assert_eq(IslandLayoutWriter.digest(shell.island.layout), reef.island_hash, "the reef generated again, haul-out and all")
	var anchor: Vector2i = reef.layout.route_starts[WRECK]
	var trip := shell.session.get_node("Routes") as IslandRoutes
	var launch := trip.sightings.get(WRECK) as RouteSighting
	assert_not_null(launch)
	if launch == null:
		return
	var launch_cell := CreatureNav.cell_of(launch.global_position)
	assert_eq(_steps(launch_cell, anchor), 1, "the launch beside the haul-out")
	# Papo, whose rule follows the launch, stands at the haul-out, beside the rollers and not on them.
	var standing := NpcKeeper.of(shell.session).body_of(PAPO)
	assert_not_null(standing, "Papo stands on a reef that offers the wreck")
	if standing != null:
		var papo_cell := CreatureNav.cell_of(standing.global_position)
		assert_ne(papo_cell, anchor, "not on the rollers")
		assert_lte((papo_cell - anchor).length_squared(), 3 * 3, "at the haul-out")
		assert_lte(standing.global_position.distance_to(launch.global_position), 3.0 * PlayerBody.TILE_SIZE, "beside the launch")
	# One player alone: bails it, nails, caulks and fuels it, and sails it.
	WeatherManager.sky.start_at(200.0)
	var body := shell.session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"nails", 4)
	body.inventory.add(&"resin", 2)
	body.inventory.add(&"bidon", 1)
	body.global_position = launch.global_position
	trip.discover_check()
	assert_true(trip.is_discovered(WRECK), "found at the haul-out")
	launch.use(body)
	assert_eq(launch.stage(), RouteSighting.Stage.FEED, "bailed by one player alone")
	for i: int in 7:
		launch.use(body)
	assert_eq(launch.stage(), RouteSighting.Stage.RIDE, "nailed, caulked and fuelled")
	launch.use(body)
	assert_true(trip.has_left(1), "gone in the launch")
	assert_eq(shell.crossings.size(), 1)
	if shell.crossings.size() == 1:
		var crossing := shell.crossings[0] as Crossing
		assert_eq(crossing.route.id, WRECK)
		assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "aboard, alone")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")

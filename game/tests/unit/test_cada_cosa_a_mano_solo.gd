extends GutTest
## cada-cosa-a-mano with exactly 1 player, offline (island-generation "Every thing within a hand's reach",
## escape-routes "Sightings", player-movement "A long thing answers along its length"): on a reef the
## fishing boat floated in the raft's site, so E beside it built the raft and nothing hailed the boat. The
## lone player now finds, for each fixed thing of an island, a spot where the button is its own, and for
## each boat or pod one on the beach, with the raft's site and with the raft built.

const STEP_PX: float = 8.0
## Runs where something was covered on their last island: a boat that answered from nowhere, a camp and a palm
## under the raft, a heavy find and the manual's stand under the shrine, a page of it under Ramón.
const RUNS: Dictionary[int, Array] = {
	7: [&"sandbar", &"coast_cay", &"mangrove_maze", &"mangrove_maze", &"reef_traps"],
	15: [&"sandbar", &"coast_cay", &"reef_traps"],
	22: [&"sandbar", &"coast_cay", &"mangrove_maze", &"rock_colony"],
	32: [&"sandbar", &"coast_cay", &"rock_colony", &"reef_traps"],
	44: [&"sandbar", &"coast_cay", &"rock_colony"],
}
const FITTINGS: Array[StringName] = [&"raft_cajon", &"raft_fogon"]
const BOAT: StringName = &"fishing_boat"
## primero-el-remiendo: the raft answers from anywhere on its picture, six tiles long and three deep.
const RAFT_PX: float = (RaftBed.COLUMNS + RaftBed.ROWS) * 16.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_cada_cosa_a_mano_solo")
	rig.before()
	# The islands as a run deals them, with the camps the suite holds off.
	ChainVariants.unpin_all()
	SetPieceSites.unpin_all()
	NpcPlacement.unpin_all()


func after_each() -> void:
	Journey.use(null)
	rig.after()


# The solo run `run_seed` on the last island of its row in RUNS (and the last bar after it).
func _on_its_island(run_seed: int) -> GameShell:
	var journey := (load(Journey.PATH) as JourneyData).duplicate(true) as JourneyData
	var islands: Array[StringName] = []
	islands.assign(RUNS[run_seed])
	var index: int = islands.size()
	while islands.size() < journey.islands.size() - 1:
		islands.append(&"storm_family")
	islands.append(&"final_sandbar")
	journey.islands = islands
	journey.stops = []
	Journey.use(journey)
	var shell: GameShell = rig.shell(run_seed)
	await rig.go_to(shell, index)
	WeatherManager.stop()
	return shell


func test_solo_everything_answers_somewhere() -> void:
	for run_seed: int in RUNS:
		var shell: GameShell = await _on_its_island(run_seed)
		var tag: String = "seed %d on %s" % [run_seed, RUNS[run_seed].back()]
		assert_eq(shell.travel.history.current_id(), RUNS[run_seed].back(), tag)
		_check_people(shell, tag)
		_check_all(shell, "%s, the site" % tag)
		(shell.session.get_node(NodePath(Objective.RAFT_SITE_NAME)) as BuildSite).finish_whole()
		await wait_process_frames(2)
		for node: Node in shell.session.get_children():
			if node is Raft:
				(node as Raft).fit_whole(FITTINGS)
		await wait_process_frames(2)
		_check_all(shell, "%s, the raft" % tag)
		remove_child(shell)
		shell.free()
		NetManager.leave()
		NetManager.start_solo()
		WeatherManager.sky.start_at(0.0)


func _check_people(shell: GameShell, tag: String) -> void:
	var keeper := NpcKeeper.of(shell.session)
	var wanted: Array[Vector2i] = keeper.ways_take()
	assert_true(wanted.has(shell.travel.island.built.raft_site), tag)
	var lone: PlayerBody = shell.session.body(1)
	var things: Array[Interactable] = _things(shell, lone)
	for id: StringName in keeper.cells_placed():
		var cell: Vector2i = CreatureNav.cell_of(keeper.body_of(id).position)
		assert_false(wanted.has(cell), "%s: %s on %s, where the button is wanted" % [tag, id, cell])
		# con-quien-hablas: whoever comes up to a person there now, from any side, talks to them.
		var talk: Interactable = keeper.body_of(id).interactable
		if not things.has(talk):
			continue
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var at: Vector2 = talk.global_position + Vector2(step) * STEP_PX
			assert_same(InteractionPicker.pick(at, things, lone), talk, "%s: %s from %s" % [tag, id, step])


func _check_all(shell: GameShell, tag: String) -> void:
	var built: IslandLayout = shell.travel.island.built
	var lone: PlayerBody = shell.session.body(1)
	var things: Array[Interactable] = _things(shell, lone)
	assert_gt(things.size(), 5, tag)
	for thing: Interactable in things:
		var near: Array[Interactable] = things.filter(func(other: Interactable) -> bool: return other.global_position.distance_to(thing.global_position) < 2.0 * InteractionPicker.REACH_PX + RAFT_PX)
		var found: Vector2i = _spots_of(built, thing, near, lone)
		if found.y == 0:
			continue
		assert_gt(found.x, 0, "%s: %s/%s answers nowhere" % [tag, thing.get_parent().name, thing.name])
		if thing is RouteSighting:
			assert_gt(_spots_of(built, thing, near, lone, true).x, 0, "%s: %s from the beach" % [tag, thing.name])


# What the island holds that stays where it is and the lone player may use; the carriers as in their hour.
func _things(shell: GameShell, lone: PlayerBody) -> Array[Interactable]:
	var found: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var thing := node as Interactable
		if thing == null or thing.is_queued_for_deletion() or not shell.is_ancestor_of(thing):
			continue
		if thing.get_parent() is WorldItem or thing.get_parent() is Creature or lone.is_ancestor_of(thing):
			continue
		if thing is RouteSighting:
			thing.set_process(false)
			thing.enabled = true
		if thing.enabled and thing.usable_by(lone):
			found.append(thing)
	return found


# How many of the spots round `thing` give it the button, and how many there are; `dry`: on land alone.
func _spots_of(built: IslandLayout, thing: Interactable, near: Array[Interactable], lone: PlayerBody, dry: bool = false) -> Vector2i:
	var found := Vector2i.ZERO
	var reach: int = ceili(InteractionPicker.REACH_PX / STEP_PX)
	for y: int in range(-reach, reach):
		for x: int in range(-reach, reach):
			var at: Vector2 = thing.global_position + (Vector2(x, y) + Vector2(0.5, 0.5)) * STEP_PX
			var ground: DataEnums.Terrain = built.terrain.terrain_at(CreatureNav.cell_of(at))
			if thing.global_position.distance_to(at) > InteractionPicker.REACH_PX or (dry and TerrainQuery.is_water(ground)):
				continue
			if not TerrainQuery.is_water(ground) and not IslandLayout.WALKABLE.has(ground):
				continue
			found.y += 1
			if InteractionPicker.pick(at, near, lone) == thing:
				found.x += 1
	return found


func test_solo_hails_the_boat_from_the_beach_beside_it() -> void:
	var shell: GameShell = await _on_its_island(7)
	var routes := shell.session.get_node(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	var boat := routes.sightings[BOAT] as RouteSighting
	var built: IslandLayout = shell.travel.island.built
	var at: Vector2i = CreatureNav.cell_of(boat.position)
	for ground: Vector2i in IslandLayout.raft_ground(built.raft_site, StructureArt.land_side(built.terrain, built.raft_site)):
		assert_gte((ground - at).length_squared(), IslandRoutes.CLEAR_OF_RAFT_TILES * IslandRoutes.CLEAR_OF_RAFT_TILES, "%s is clear of the raft" % at)
	assert_lte(at.distance_to(built.raft_site), 12.0, "and still in sight of it")
	# As in its hour, from the sand beside it.
	boat.set_process(false)
	boat.enabled = true
	var lone: PlayerBody = shell.session.body(1)
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if TerrainQuery.is_water(built.terrain.terrain_at(at + step)):
			continue
		lone.global_position = IslandLayout.cell_center(at + step)
		assert_same(InteractionPicker.pick(lone.global_position, _things(shell, lone), lone), boat, "E on the sand beside it hails it")


func test_solo_what_stands_nearer_than_the_raft_wins() -> void:
	var shell: GameShell = rig.shell(7)
	var site := shell.session.get_node(NodePath(Objective.RAFT_SITE_NAME)) as BuildSite
	var far: Vector2 = Raft.length_from(shell.session.terrain, Vector2i((site.position / float(IslandLayout.TILE)).floor()))
	var stick := Interactable.new()
	shell.session.add_child(stick)
	stick.global_position = site.global_position + far * (2.0 / 3.0)
	var both: Array[Interactable] = [site.interactable, stick]
	assert_same(InteractionPicker.pick(stick.global_position, both), stick, "at its foot, under the raft")
	assert_same(InteractionPicker.pick(site.global_position + far * 0.25, both), site.interactable, "nearer the site's own spot")
	stick.enabled = false
	assert_same(InteractionPicker.pick(site.global_position + far, both), site.interactable, "alone, the raft answers at its far end")


func test_solo_a_find_on_the_spot_of_a_thing_comes_first() -> void:
	var shell: GameShell = rig.shell(7)
	var session: CoopSession = shell.session
	var lone: PlayerBody = session.body(1)
	var post := Interactable.new()
	session.add_child(post)
	post.global_position = lone.global_position
	var find: WorldItem = session.spawn_pickup(&"habanos", 1, session.to_local(lone.global_position))
	for both: Array[Interactable] in [[post, find.interactable] as Array[Interactable], [find.interactable, post] as Array[Interactable]]:
		assert_same(InteractionPicker.pick(lone.global_position + Vector2(5.0, 3.0), both, lone), find.interactable, "whichever is listed first")
	find.interactable.use(lone)
	await wait_process_frames(2)
	assert_eq(lone.inventory.count_id(&"habanos"), 1, "in the bag")
	assert_same(InteractionPicker.pick(lone.global_position, [post] as Array[Interactable], lone), post, "and then the post answers")


func test_solo_the_carriers_keep_clear_of_the_raft_where_there_is_shore() -> void:
	# A strip of sand between two waters, ten tiles long: the raft at its left end, and a pond of land with one
	# shore cell only.
	var terrain := GridTerrain.new()
	for y: int in 5:
		for x: int in 12:
			terrain.cells[Vector2i(x, y)] = DataEnums.Terrain.BEACH if y == 2 and x >= 1 and x <= 10 else DataEnums.Terrain.DEEP
	var ground: Array[Vector2i] = IslandLayout.raft_ground(Vector2i(1, 2), 1)
	var none: Array[Vector2i] = []
	var near: Vector2i = IslandRoutes.shore_water_cell(terrain, Vector2i(12, 5), Vector2i(1, 2), none)
	assert_lte(near.distance_to(Vector2i(1, 2)), 1.0, "the nearest shore is the raft's own")
	var clear: Vector2i = IslandRoutes.clear_shore_cell(terrain, Vector2i(12, 5), Vector2i(1, 2), none, ground)
	for cell: Vector2i in ground:
		assert_gte(cell.distance_to(clear), float(IslandRoutes.CLEAR_OF_RAFT_TILES), "%s from %s" % [clear, cell])
	var all: Array[Vector2i] = []
	for y: int in 5:
		for x: int in 12:
			all.append(Vector2i(x, y))
	assert_eq(IslandRoutes.clear_shore_cell(terrain, Vector2i(12, 5), Vector2i(1, 2), none, all), near, "with no clear shore the route is not lost")


func test_solo_the_manual_moves_only_what_is_in_the_way() -> void:
	var built := IslandLayout.build(load("res://resources/islands/coast_cay.tres") as IslandLayoutData)
	var rows := ManualTuning.standard()
	var drawn: Array[Vector2i] = ManualPuzzle.spots(built, rows, 11)
	assert_gt(drawn.size(), 1)
	assert_eq(ManualPuzzle.spots(built, rows, 11, [Vector2i(-5, -5)]), drawn, "nothing in the way, nothing moves")
	var way: Array[Vector2i] = IslandLayout.with_round([drawn[1]])
	var moved: Array[Vector2i] = ManualPuzzle.spots(built, rows, 11, way)
	assert_eq(moved.size(), drawn.size())
	assert_false(way.has(moved[1]), "%s is off it" % moved[1])
	assert_lte(moved[1].distance_to(drawn[1]), 6.0, "and near where it was drawn")
	moved[1] = drawn[1]
	assert_eq(moved, drawn, "the others stay")

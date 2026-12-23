extends GutTest
## la-flecha-aparte with exactly 1 player, offline (journey "The arrow post"): the arrow post stands clear of the
## raft as she is drawn, so it never comes up through her deck, and whoever is aboard has her under the button.

const FORKS: Array[int] = [2, 3, 4]
## Seeds whose post stood on the raft's deck, right behind her and off her bow.
const RUNS: Array[int] = [5, 15, 17, 22, 1]
const NIGHT_S: float = 450.0
## Run seed and island where a heavy find was drawn on the post's cell, where the shore's rite point was, and
## where the post took all the beach in front of the fishing boat.
const SHARED: Array[Vector2i] = [Vector2i(30, 4), Vector2i(24, 3), Vector2i(17, 4)]
const MANUAL_ISLAND: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const MANUAL_SEEDS: int = 200
const HAND_PX: float = 24.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_la_flecha_aparte_solo")
	rig.before()
	ChainVariants.unpin_all()
	SetPieceSites.unpin_all()
	NpcPlacement.unpin_all()


func after_each() -> void:
	rig.after()


func _picked(shell: GameShell, at: Vector2, body: PlayerBody) -> Interactable:
	var near: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if shell.is_ancestor_of(node) and not node.is_queued_for_deletion():
			near.append(node as Interactable)
	return InteractionPicker.pick(at, near, body)


func test_solo_nobody_aboard_turns_the_post() -> void:
	for run_seed: int in RUNS:
		var shell: GameShell = rig.shell(run_seed)
		assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
		for index: int in FORKS:
			await rig.go_to(shell, index)
			WeatherManager.sky.start_at(NIGHT_S)
			WeatherManager.stop()
			var where: String = "seed %d, island %d" % [run_seed, index]
			var built: IslandLayout = shell.travel.island.built
			var post := RumboKeeper.of(shell.session).post()
			assert_not_null(post, where)
			if post == null:
				continue
			var body := shell.session.body(1)
			body.set_physics_process(false)
			shell.travel.island.beach_raft(100.0)
			for cell: Vector2i in RaftBed.under(built.terrain, built.raft_site):
				body.global_position = IslandLayout.cell_center(cell)
				assert_ne(_picked(shell, body.global_position, body), post, "%s: aboard at %s" % [where, cell - built.raft_site])
			body.global_position = post.global_position
			assert_same(_picked(shell, post.global_position, body), post, "%s: and at its foot it turns" % where)
		remove_child(shell)
		shell.free()


func test_the_post_is_clear_of_the_raft_and_still_beside_her() -> void:
	for run: int in 40:
		var data: IslandLayoutData = IslandSource.resolve(&"reef_traps", 3, 300 + run)["layout"]
		var built := IslandLayout.build(data)
		var post: Vector2i = RumboKeeper.cell_near_site(built)
		var nearest: int = 99
		for cell: Vector2i in RaftBed.under(built.terrain, built.raft_site):
			nearest = mini(nearest, maxi(absi(cell.x - post.x), absi(cell.y - post.y)))
		assert_gte(nearest, RumboKeeper.RAFT_GAP, "run %d: not on her, nor beside her" % (300 + run))
		assert_lte((post - built.raft_site).length(), 6.0, "run %d: where the notice says, by the raft" % (300 + run))


# A thing that shares the post's cell has the button before it or never at all, and so has a boat with the post on
# the one bit of beach before it.
func test_solo_nothing_fixed_shares_its_spot_with_the_post() -> void:
	for at: Vector2i in SHARED:
		var shell: GameShell = rig.shell(at.x)
		await rig.go_to(shell, at.y)
		var where: String = "seed %d, island %d" % [at.x, at.y]
		var built: IslandLayout = shell.travel.island.built
		var post := RumboKeeper.of(shell.session).post()
		assert_not_null(post, where)
		var boats: int = 0
		for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
			var thing := node as Interactable
			if thing == post or not shell.is_ancestor_of(thing) or thing.is_queued_for_deletion():
				continue
			assert_ne(CreatureNav.cell_of(thing.global_position), CreatureNav.cell_of(post.global_position), "%s: %s" % [where, thing.get_path()])
			if thing is RouteSighting:
				boats += 1
				assert_true(_has_dry_spot(built, thing.global_position, post.global_position), "%s: hailed from the beach, %s" % [where, thing.name])
		assert_gt(boats, 0, where)
		remove_child(shell)
		shell.free()


# Whether some dry ground within a hand of `thing` is nearer to it than to `post`.
func _has_dry_spot(built: IslandLayout, thing: Vector2, post: Vector2) -> bool:
	for y: int in range(-24, 25, 4):
		for x: int in range(-24, 25, 4):
			var at: Vector2 = thing + Vector2(x, y)
			if at.distance_to(thing) <= HAND_PX and at.distance_to(thing) < at.distance_to(post) and not TerrainQuery.is_water(built.terrain.terrain_at(CreatureNav.cell_of(at))):
				return true
	return false


# The soaked manual's stand and pages wait behind anything else within reach, so none lies where the post answers.
func test_no_piece_of_the_manual_lies_beside_the_post() -> void:
	var built := IslandLayout.build(MANUAL_ISLAND)
	var post: Vector2i = RumboKeeper.cell_near_site(built)
	assert_ne(post, RumboKeeper.NO_CELL)
	var way: Array[Vector2i] = ManualPuzzle._in_the_way(null, built, MANUAL_ISLAND, 2)
	for spot_seed: int in MANUAL_SEEDS:
		for cell: Vector2i in ManualPuzzle.spots(built, ManualTuning.standard(), spot_seed, way):
			assert_gt(maxi(absi(cell.x - post.x), absi(cell.y - post.y)), 1, "seed %d: %s and the post at %s" % [spot_seed, cell, post])


# A spit that the raft covers whole: with nowhere clear of her the post stands as near as before.
func test_with_no_room_there_is_a_post_all_the_same() -> void:
	var spit := (FixtureIslands.put_in()[&"chain_b"].duplicate(true)) as IslandLayoutData
	FixtureIslands.take_out()
	spit.raft_site_glyph = "R"
	spit.terrain_glyphs["R"] = DataEnums.Terrain.BEACH
	spit.rows = PackedStringArray([
		"~~~~~~~~~~~~~~~~",
		"~~~~--------~~~~",
		"~~~~-S1234.-~~~~",
		"~~~~-......-~~~~",
		"~~~~-R.....-~~~~",
		"~~~~--------~~~~",
		"~~~~~~~~~~~~~~~~",
	])
	var built := IslandLayout.build(spit)
	assert_eq(built.raft_site, Vector2i(5, 4))
	var post: Vector2i = RumboKeeper.cell_near_site(built)
	assert_true(RaftBed.under(built.terrain, built.raft_site).has(post), "all there is of it is under her")
	assert_eq(post, Vector2i(8, 3), "the nearest three cells from the site with no water beside it")

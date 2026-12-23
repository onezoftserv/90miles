extends GutTest
## la-flecha-aparte with exactly 1 player, offline (journey "The arrow post"): the arrow post stands clear of the
## raft as she is drawn, so it never comes up through her deck, and whoever is aboard has her under the button.

const FORKS: Array[int] = [2, 3, 4]
## Seeds whose post stood on the raft's deck, right behind her and off her bow.
const RUNS: Array[int] = [5, 15, 17, 22, 1]
const NIGHT_S: float = 450.0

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
	assert_eq(post, Vector2i(8, 4), "the nearest three cells from the site")

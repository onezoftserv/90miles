extends GutTest
## la-caseta-caida, 1 player's islands, offline: the board-rental shack is drawn (standing on the sand
## since a-la-medida, and see-through round whoever is behind it) wherever a route brings it, and the mangrove's tour boat holds a board
## about three runs in ten, which moves nothing else on the island.

const SHACK: StringName = &"caseta_alquiler"
const BOAT: StringName = &"lancha_turistica"
const BOARD: StringName = &"tabla_surf"
const MANGROVE: String = "res://resources/chains/mangrove_maze.tres"
const INDEX: int = 3
const SEEDS: int = 16


func _boards(made: GeneratedIsland) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for pickup: Dictionary in IslandLayout.build(made.layout).pickups:
		if pickup["item_id"] == BOARD:
			found.append(pickup)
	return found


func test_the_shack_stands_and_hides_nobody() -> void:
	var data := DecorArtData.standard()
	for terrain: int in DataEnums.Terrain.values():
		var look := data.look_for(SHACK, terrain)
		assert_not_null(look)
		assert_true(look.draws())
		assert_true(look.upright, "it sorts with the people")
	var stood := Sprite2D.new()
	stood.texture = data.look_for(SHACK, DataEnums.Terrain.BEACH).texture
	add_child_autofree(stood)
	assert_not_null(SeeThrough.over(stood), "tall enough to turn see-through round a find or a player behind it")


func test_solo_a_reef_with_the_shack_draws_it_at_its_bench() -> void:
	for run_seed: int in range(1, 61):
		var layout := ReefSamples.island(run_seed).layout
		if not layout.route_ids.has(&"tabla"):
			continue
		var built := IslandLayout.build(layout)
		var stood: Array = built.decor.filter(func(entry: Dictionary) -> bool: return entry["decor_id"] == SHACK)
		assert_eq(stood.size(), 1, "one shack stands as scenery")
		return
	fail_test("no reef rolled the board in 60 seeds")


func test_solo_the_tour_boat_holds_a_board_about_three_runs_in_ten() -> void:
	var chain := load(MANGROVE) as ChainData
	var boat := GameState.content.get_entry(&"pois", BOAT) as PoiData
	var row: SpawnEntryData = boat.loot.back()
	assert_eq(row.ref_id, BOARD)
	assert_almost_eq(row.chance, 0.3, 0.001)
	assert_true(row.laid_last and row.own_dice)
	var with_it: int = 0
	var checked: int = 0
	for run_seed: int in range(1, SEEDS + 1):
		var made := IslandGenerator.generate(run_seed, INDEX, chain)
		if made.layout.route_ids.has(&"tabla"):
			continue
		checked += 1
		if _boards(made).is_empty():
			continue
		with_it += 1
		if with_it > 2:
			continue
		# The same island without the row: nothing but the board differs.
		var kept: Array[SpawnEntryData] = boat.loot
		boat.loot = kept.slice(0, kept.size() - 1)
		var bare := IslandGenerator.generate(run_seed, INDEX, chain)
		boat.loot = kept
		var a: Array = IslandLayout.build(made.layout).pickups.filter(func(pickup: Dictionary) -> bool: return pickup["item_id"] != BOARD)
		assert_eq(a, IslandLayout.build(bare.layout).pickups as Array, "seed %d: the other finds lie where they lay" % run_seed)
	gut.p("board at the tour boat: %d of %d" % [with_it, checked])
	assert_between(float(with_it) / checked, 0.05, 0.65, "a wide net: 16 seeds")

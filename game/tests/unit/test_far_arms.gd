extends GutTest
## islas-grandes "Far arms": the late reefs lay extra pick-ups (hicaco and dry grass) on the far half of
## the island, measured by walk from the first landing cell, so a lone player who walks out to the
## arms finds something there. Pure generation, nothing networked: exactly what one player offline
## gets.

const SEEDS: int = 6


func _walk_from_landing(built: IslandLayout) -> PackedInt32Array:
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var walkable: PackedInt32Array = grid.mask_of(ReefSamples.terrain_of(built), IslandLayout.WALKABLE)
	return grid.chamfer_walk(walkable, built.landing_cells()[0])


func test_the_last_reef_lays_hicaco_on_its_far_half() -> void:
	var chain := ReefSamples.chain()
	for run_seed: int in range(1, SEEDS + 1):
		var island := IslandGenerator.generate(run_seed, 6, chain)
		assert_false(island.fallback, "run seed %d: accepted" % run_seed)
		var built: IslandLayout = island.built
		var grid := IslandGrid.new(built.size.x, built.size.y)
		var walk: PackedInt32Array = _walk_from_landing(built)
		var terrain: PackedInt32Array = ReefSamples.terrain_of(built)
		var far: int = 0
		for i: int in walk.size():
			if walk[i] > far and PoiPlacer.LAND_TERRAIN.has(terrain[i]):
				far = walk[i]
		var hicaco: int = 0
		for pickup: Dictionary in built.pickups:
			if pickup["item_id"] != &"hicaco":
				continue
			hicaco += 1
			var at: int = walk[grid.index_of(pickup["cell"])]
			assert_gte(at, ceili(0.5 * float(far)), "run seed %d: hicaco at %s is on the far half" % [run_seed, pickup["cell"]])
		assert_between(hicaco, 1, 6, "run seed %d: the far arms hold hicaco (up to 6 since la-medida)" % run_seed)


func test_the_first_reef_has_none() -> void:
	var island := IslandGenerator.generate(1, 3, ReefSamples.chain())
	for pickup: Dictionary in island.built.pickups:
		assert_ne(pickup["item_id"], &"hicaco", "island 3 lays no far-arm extras")


# la-medida (2026-12-12), spec "The last reef's tour": island 6's far-arm pick-ups are "monte" pieces,
# which take a hold (a hicaco 1 s, a dry grass 1.5 s), and they lie at least 80% of the walk out.
func test_the_last_reefs_far_arm_pieces_take_a_hold() -> void:
	var holds := load("res://resources/crafting_tuning.tres") as CraftingTuning
	var island := IslandGenerator.generate(1, 6, ReefSamples.chain())
	var built: IslandLayout = island.built
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var walk: PackedInt32Array = _walk_from_landing(built)
	var terrain: PackedInt32Array = ReefSamples.terrain_of(built)
	var far: int = 0
	for i: int in walk.size():
		if walk[i] > far and PoiPlacer.LAND_TERRAIN.has(terrain[i]):
			far = walk[i]
	var monte: Dictionary[StringName, int] = {}
	for pickup: Dictionary in built.pickups:
		if pickup.get("group", &"") != &"monte":
			continue
		monte[pickup["item_id"]] = monte.get(pickup["item_id"], 0) + 1
		assert_gte(walk[grid.index_of(pickup["cell"])], ceili(0.8 * float(far)), "%s at %s is far out" % [pickup["item_id"], pickup["cell"]])
	assert_between(monte.get(&"hicaco", 0), 1, 6, "far hicaco")
	assert_between(monte.get(&"dry_grass", 0), 1, 12, "far dry grass")
	assert_eq(holds.harvest_hold(&"monte", &"hicaco"), 1.0)
	assert_eq(holds.harvest_hold(&"monte", &"dry_grass"), 1.5)

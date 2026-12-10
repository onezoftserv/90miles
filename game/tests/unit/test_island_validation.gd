extends GutTest
## island-generation "Validation": each check rejects an island broken on purpose (a generated
## island with its grid or placements edited in the test), every reef is accepted within the cap,
## "The cap gives the fallback island" and "The last attempts drop rolled POIs".
## Re-pinned 2026-12-08 (island-zones): the grid is 128×96, land is 2,000–2,600 cells within 16
## tiles of water, anchors are 16 tiles apart, the raft site is 3–8 s from the landing and the
## rolled POI is the sea grape thicket.
## Re-pinned 2026-12-10 (reef-growth): island 3 is generated from its growth row (stage 1: 96×72,
## four or five zones, the cave rolled), so the checks read the staged chain (`ReefSamples.staged()`),
## the guaranteed POI removed is the palm grove, the cells edited are found from the island's own
## size, the capped island's fallback is its stage's (`IslandGenerator.spare_island`), and the
## relaxed-attempts case runs on the template with the growth table set aside.

const T := DataEnums.Terrain

## The reef as island 3 is generated (its growth row applied), and the template itself.
var chain: ChainData
var base: ChainData
var island: GeneratedIsland


func before_all() -> void:
	chain = ReefSamples.staged()
	base = ReefSamples.chain()
	island = ReefSamples.island(1)


func _fresh() -> IslandLayout:
	return IslandLayout.build(island.layout)


func _pois() -> Array[Dictionary]:
	var pois: Array[Dictionary] = []
	for placed: Dictionary in island.pois:
		pois.append(placed.duplicate())
	return pois


func _failures(built: IslandLayout, pois: Array[Dictionary] = _pois(), template: ChainData = chain) -> PackedStringArray:
	return IslandValidator.check(template, built, pois, GameState.content)


func _has(failures: PackedStringArray, check: String) -> bool:
	for failure: String in failures:
		if failure.begins_with(check):
			return true
	return false


func _land(built: IslandLayout, cell: Vector2i) -> bool:
	return built.terrain.terrain_at(cell) in [T.BEACH, T.SCRUB, T.ROCK]


func test_the_untouched_island_passes() -> void:
	assert_eq(_failures(_fresh()), PackedStringArray())


func test_land_outside_its_band() -> void:
	var built := _fresh()
	var removed: int = 0
	for cell: Vector2i in built.terrain.cells.keys():
		if removed < 700 and built.terrain.cells[cell] in [T.SCRUB, T.ROCK]:
			built.terrain.set_cell(cell, T.DEEP)
			removed += 1
	var failures := _failures(built)
	assert_true(_has(failures, "land count"), str(failures))


func test_land_in_the_margin() -> void:
	var built := _fresh()
	built.terrain.set_cell(Vector2i(2, 2), T.BEACH)
	assert_true(_has(_failures(built), "margin"))


func _islet(built: IslandLayout) -> Vector2i:
	for y: int in range(10, built.size.y - 10):
		for x: int in range(10, built.size.x - 10):
			var clear: bool = true
			for dy: int in range(-4, 5):
				for dx: int in range(-4, 5):
					if built.terrain.terrain_at(Vector2i(x + dx, y + dy)) != T.DEEP:
						clear = false
			if clear:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func test_two_landmasses() -> void:
	var built := _fresh()
	var spot: Vector2i = _islet(built)
	assert_ne(spot, Vector2i(-1, -1), "open deep water inside the margin")
	built.terrain.set_cell(spot, T.BEACH)
	built.terrain.set_cell(spot + Vector2i.RIGHT, T.BEACH)
	assert_true(_has(_failures(built), "landmass"))


func test_a_land_cell_17_tiles_from_water() -> void:
	var built := _fresh()
	var middle: Vector2i = built.size / 2
	for dy: int in range(-17, 18):
		for dx: int in range(-17, 18):
			built.terrain.set_cell(middle + Vector2i(dx, dy), T.SCRUB)
	assert_true(_has(_failures(built), "inland"))


func test_a_missing_guaranteed_poi() -> void:
	var pois: Array[Dictionary] = []
	for placed: Dictionary in _pois():
		if placed["id"] != &"palm_grove":
			pois.append(placed)
	assert_true(_has(_failures(_fresh(), pois), "pois: guaranteed palm_grove"))


func test_two_anchors_15_tiles_apart() -> void:
	var pois: Array[Dictionary] = _pois()
	pois[1]["anchor"] = (pois[0]["anchor"] as Vector2i) + Vector2i(15, 0)
	assert_true(_has(_failures(_fresh(), pois), "poi spacing"))


func test_a_pickup_on_an_islet_beyond_deep_water() -> void:
	var built := _fresh()
	var spot: Vector2i = _islet(built)
	built.terrain.set_cell(spot, T.BEACH)
	built.pickups.append({"cell": spot, "item_id": &"rope", "count": 1, "respawn": 0, "group": &"traps"})
	assert_true(_has(_failures(built), "reach"))


func test_a_landing_pair_6_tiles_apart() -> void:
	var built := _fresh()
	var first: Vector2i = built.coop_spawns[0]
	var away := first + Vector2i(0, 6)
	if not _land(built, away):
		away = first + Vector2i(0, -6)
	built.terrain.set_cell(away, T.BEACH)
	built.coop_spawns[3] = away
	assert_true(_has(_failures(built), "landing"))


func test_a_raft_site_1_second_away() -> void:
	var built := _fresh()
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var terrain: PackedInt32Array = ReefSamples.terrain_of(built)
	var walk: PackedInt32Array = grid.chamfer_walk(grid.mask_of(terrain, IslandLayout.WALKABLE), built.coop_spawns[0])
	var site := Vector2i(-1, -1)
	for i: int in walk.size():
		if terrain[i] == T.BEACH and walk[i] >= 8 and walk[i] <= 10 and not built.coop_spawns.has(grid.cell_of(i)):
			site = grid.cell_of(i)
			break
	assert_ne(site, Vector2i(-1, -1), "a beach cell 1 s away")
	built.raft_site = site
	assert_true(_has(_failures(built), "walk: raft site"))


func test_a_far_end_beyond_its_band() -> void:
	# A causeway long enough to put land 23 s out does not fit every map, so the template's band is
	# moved below this island's far end instead: the check must reject it the same way.
	var built := _fresh()
	var grid := IslandGrid.new(built.size.x, built.size.y)
	var terrain: PackedInt32Array = ReefSamples.terrain_of(built)
	var walk: PackedInt32Array = grid.chamfer_walk(grid.mask_of(terrain, IslandLayout.WALKABLE), built.coop_spawns[0])
	var far: int = 0
	for i: int in walk.size():
		if _land(built, grid.cell_of(i)):
			far = maxi(far, walk[i])
	var short := chain.duplicate() as ChainData
	short.far_end_walk_s = Vector2(chain.far_end_walk_s.x, far / PoiPlacer.HALF_TILES_PER_S - 1.0)
	assert_true(_has(_failures(built, _pois(), short), "walk: far end"))
	assert_false(_has(_failures(built), "walk: far end"), "inside the real band")


func test_every_reef_is_accepted_within_the_cap() -> void:
	var total: int = 0
	var worst: int = 0
	for generated: GeneratedIsland in ReefSamples.islands():
		assert_false(generated.fallback, "accepted without the fallback")
		total += generated.attempts
		worst = maxi(worst, generated.attempts)
	var mean: float = float(total) / ReefSamples.SEEDS
	gut.p("attempts over %d reefs: mean %.2f, max %d" % [ReefSamples.SEEDS, mean, worst])
	assert_lte(mean, 2.0, "mean attempts")
	assert_lte(worst, 50, "most attempts")


func test_the_cap_gives_the_fallback_island() -> void:
	var never := func(_candidate: GeneratedIsland) -> PackedStringArray:
		return PackedStringArray(["test: rejected"])
	var capped: GeneratedIsland = IslandGenerator.generate(1, 3, base, GameState.content, never)
	# reef-shapes: the fallback is the one of the shape run seed 1 is dealt.
	var spare: GeneratedIsland = IslandGenerator.spare_island(ReefSamples.shaped(1))
	assert_false(spare.fallback, "the first reef's fallback island is found within the cap")
	assert_eq(spare.built.size, chain.grid_size, "and is the first reef's size")
	assert_true(capped.fallback, "the fallback was used")
	assert_eq(capped.attempts, 50)
	assert_eq(capped.layout.id, &"reef_traps_3", "under the requested island's id")
	assert_eq(capped.layout.rows, spare.layout.rows, "the fallback island's map")
	assert_eq(capped.report["attempts"].size(), 50)
	assert_eq(_failures(capped.built, capped.pois), PackedStringArray(), "the fallback passes every check")


func test_the_last_attempts_drop_rolled_pois() -> void:
	# The template's own rule (each rolled POI on its chance), without a growth row.
	IslandGrowth.use(IslandGrowthData.new())
	var always := base.duplicate() as ChainData
	always.poi_chances = {&"uvero": 1.0}
	var late := func(candidate: GeneratedIsland) -> PackedStringArray:
		return PackedStringArray() if candidate.report["relaxed"] else PackedStringArray(["test: too early"])
	var relaxed: GeneratedIsland = IslandGenerator.generate(1, 3, always, GameState.content, late)
	IslandGrowth.use(null)
	assert_false(relaxed.fallback)
	# island-zones: the first relaxed attempt may itself be rerolled (a far end outside its band),
	# so the accepted one is any of the relaxed five.
	assert_between(relaxed.attempts, 46, 50, "one of the relaxed attempts")
	for placed: Dictionary in relaxed.pois:
		assert_ne(placed["id"], &"uvero", "no rolled POI in a relaxed attempt")
	var attempts: Array = relaxed.report["attempts"]
	for k: int in attempts.size():
		assert_eq(attempts[k]["relaxed"], k >= 45, "attempt %d relaxed" % k)


func test_the_fallback_island_of_the_reef_passes_every_check() -> void:
	# Index 0 is before the ramp: the template itself, with no growth row.
	var spare: GeneratedIsland = IslandGenerator.generate(base.fallback_seed, 0, base)
	assert_false(spare.fallback, "the fallback island is found without a fallback")
	assert_eq(_failures(spare.built, spare.pois, base), PackedStringArray())

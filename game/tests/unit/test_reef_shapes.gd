extends GutTest
## reef-shapes (island-generation "Shape families", "Facing"): a run deals its reefs different shape
## families and facings from the run seed; every family passes the island checks at every stage
## it is dealt at. Offline, no session: generation is the same for 1 player and for 4.

const CHAIN_PATH: String = "res://resources/chains/reef_traps.tres"
const REEF: StringName = &"reef_traps"
const SEEDS: int = 40


func _chain() -> ChainData:
	return load(CHAIN_PATH) as ChainData


func test_the_table_has_the_reef_families() -> void:
	var ids: PackedStringArray = []
	for row: IslandShapeRow in IslandShapes.rows_of(REEF):
		ids.append(String(row.id))
	ids.sort()
	assert_eq(ids, PackedStringArray(["anzuelo", "barra", "caracol", "ese", "herradura"]))
	assert_eq(IslandShapes.rows_of(&"nothing").size(), 0)


func test_solo_the_reefs_of_a_run_are_of_different_families() -> void:
	var dealt: Dictionary[StringName, bool] = {}
	for run_seed: int in range(1, SEEDS + 1):
		var seen: Dictionary[StringName, bool] = {}
		for index: int in range(3, 7):
			var row: IslandShapeRow = IslandShapes.row(REEF, run_seed, index)
			assert_not_null(row, "seed %d island %d" % [run_seed, index])
			var stage: int = Journey.stage(index)
			assert_true(row.stages == Vector2i.ZERO or (stage >= row.stages.x and stage <= row.stages.y), "seed %d island %d: %s holds at stage %d" % [run_seed, index, row.id, stage])
			if Journey.holds(index, REEF):
				seen[row.id] = true
				dealt[row.id] = true
		assert_eq(seen.size(), 3, "seed %d: the run's reefs, islands 3 to 5, are of three families" % run_seed)
	# cada-cayo-su-nombre: the conch was kept back for island 6, which is no reef, and no run had it.
	assert_eq(dealt.size(), IslandShapes.rows_of(REEF).size(), "and every family is some run's reef")


func test_two_reefs_in_a_row_never_face_the_same_way() -> void:
	for run_seed: int in range(1, SEEDS + 1):
		for index: int in range(3, 8):
			assert_ne(IslandShapes.facing(REEF, run_seed, index), IslandShapes.facing(REEF, run_seed, index + 1), "seed %d islands %d and %d" % [run_seed, index, index + 1])


func test_the_deal_differs_between_runs_and_is_the_same_for_one_seed() -> void:
	var first: Dictionary[StringName, bool] = {}
	var third: Dictionary[StringName, bool] = {}
	for run_seed: int in range(1, SEEDS + 1):
		first[IslandShapes.row(REEF, run_seed, 3).id] = true
		third[IslandShapes.row(REEF, run_seed, 5).id] = true
		assert_eq(IslandShapes.row(REEF, run_seed, 4), IslandShapes.row(REEF, run_seed, 4))
	assert_gt(first.size(), 1, "the first reef is not always the same family")
	assert_gt(third.size(), 1, "nor the third")


func test_a_chain_with_no_family_is_painted_from_its_template() -> void:
	var other := _chain().duplicate() as ChainData
	other.id = &"no_such_chain"
	assert_eq(IslandShapes.at_index(other, 7, 4), other)
	assert_eq(IslandShapes.shaped(other, null, 3), other)


func test_a_family_keeps_the_stage_s_grid_and_land_and_fits_its_spine_to_them() -> void:
	var staged: ChainData = IslandGrowth.at_index(_chain(), 5)
	for row: IslandShapeRow in IslandShapes.rows_of(REEF):
		var made: ChainData = IslandShapes.shaped(staged, row, 0)
		assert_eq(made.id, staged.id)
		assert_eq(made.grid_size, staged.grid_size)
		assert_eq(made.land_cells, staged.land_cells)
		assert_eq(made.shape_family_id, row.id)
		if row.span <= 0.0:
			assert_eq(made.shape_length_tiles, staged.shape_length_tiles, "%s keeps the stage's spine" % row.id)
		else:
			assert_lt(made.shape_length_tiles.y, staged.shape_length_tiles.x, "%s: a shorter, wider island" % row.id)
			assert_gte(made.shape_half_width_tiles.x, IslandShapes.HALF_WIDTH_MIN - 1)
		assert_almost_eq(made.far_end_walk_s.x, staged.far_end_walk_s.x * row.walk_scale, 0.001)


func test_a_quarter_turn_needs_a_grid_near_square_and_a_family_that_takes_it() -> void:
	var caracol: IslandShapeRow = null
	var barra: IslandShapeRow = null
	for row: IslandShapeRow in IslandShapes.rows_of(REEF):
		if row.id == &"caracol":
			caracol = row
		elif row.id == &"barra":
			barra = row
	assert_true(IslandShapes.shaped(IslandGrowth.at_index(_chain(), 6), caracol, 2).shape_transpose, "128 by 128")
	assert_false(IslandShapes.shaped(IslandGrowth.at_index(_chain(), 4), caracol, 2).shape_transpose, "128 by 96 is too long")
	assert_false(IslandShapes.shaped(IslandGrowth.at_index(_chain(), 5), barra, 2).shape_transpose, "a bar is never turned")
	assert_true(IslandShapes.shaped(IslandGrowth.at_index(_chain(), 6), caracol, 3).shape_mirror)
	assert_false(IslandShapes.shaped(IslandGrowth.at_index(_chain(), 6), caracol, 2).shape_mirror)


# Every family at every stage it is dealt at, in each facing: a valid island without the fallback.
func test_every_family_passes_the_island_checks_in_every_facing() -> void:
	var chain: ChainData = _chain()
	for row: IslandShapeRow in IslandShapes.rows_of(REEF):
		for index: int in range(3, 7):
			var stage: int = Journey.stage(index)
			if row.stages != Vector2i.ZERO and (stage < row.stages.x or stage > row.stages.y):
				continue
			for faces: int in 4:
				var made: ChainData = IslandShapes.shaped(IslandGrowth.at_index(chain, index), row, faces)
				var island: GeneratedIsland = IslandGenerator._search(100 + faces, index, made, GameState.content, Callable())
				assert_false(island.fallback, "%s at island %d facing %d: valid within its attempts" % [row.id, index, faces])
				assert_lt(island.attempts, 30, "%s at island %d facing %d: %d attempts" % [row.id, index, faces, island.attempts])
				var spare: GeneratedIsland = IslandGenerator.spare_island(made)
				assert_false(spare.fallback, "%s at island %d facing %d: its own fallback island is valid" % [row.id, index, faces])
				assert_eq(spare.built.size, made.grid_size, "%s at island %d: the fallback is the stage's size" % [row.id, index])


func test_solo_a_run_s_reefs_differ_in_outline() -> void:
	var chain: ChainData = _chain()
	var shapes: PackedStringArray = []
	var boxes: Array[Vector2i] = []
	for index: int in range(3, 6):
		var island: GeneratedIsland = IslandGenerator.generate(1, index, chain)
		assert_false(island.fallback, "island %d" % index)
		shapes.append(String(island.report["shape"]))
	assert_eq(shapes.size(), 3)
	var unique: Dictionary[String, bool] = {}
	for shape: String in shapes:
		unique[shape] = true
	assert_eq(unique.size(), 3, "seed 1: %s" % ", ".join(shapes))
	# The same seed and index always give the same island (host and client).
	assert_eq(IslandGenerator.generate(1, 4, chain).island_hash, IslandGenerator.generate(1, 4, chain).island_hash)

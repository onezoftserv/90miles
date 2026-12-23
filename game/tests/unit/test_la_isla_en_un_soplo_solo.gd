extends GutTest
## la-isla-en-un-soplo: an island is made and drawn by shorter ways, and it is the same island. Each shorter
## way is held here against the plain one its rule describes.

const T := DataEnums.Terrain
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const RUN_SEED: int = 5


func _grids() -> Array[IslandGrid]:
	return [IslandGrid.new(1, 1), IslandGrid.new(9, 1), IslandGrid.new(1, 7), IslandGrid.new(2, 2), IslandGrid.new(14, 11)]


func _mask(grid: IslandGrid, dice: RandomNumberGenerator, share: float, most: int = 1) -> PackedInt32Array:
	var mask: PackedInt32Array = grid.filled(0)
	for i: int in mask.size():
		if dice.randf() < share:
			mask[i] = dice.randi_range(1, most)
	return mask


func test_the_rings_are_the_distance_to_the_nearest_source() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	for grid: IslandGrid in _grids():
		for share: float in [0.0, 0.02, 0.2, 0.9, 1.0] as Array[float]:
			var sources: PackedInt32Array = _mask(grid, dice, share)
			var wanted: PackedInt32Array = grid.filled(IslandGrid.FAR)
			for i: int in wanted.size():
				for k: int in sources.size():
					if sources[k] != 0:
						var gap: Vector2i = (grid.cell_of(i) - grid.cell_of(k)).abs()
						wanted[i] = mini(wanted[i], maxi(gap.x, gap.y))
			assert_eq(grid.chebyshev_from(sources), wanted, "%d by %d, %.2f sources" % [grid.width, grid.height, share])


# Every walk, by relaxing each step until none is shorter.
func _walked(grid: IslandGrid, costs: PackedInt32Array, start: Vector2i) -> PackedInt32Array:
	var best: PackedInt32Array = grid.filled(IslandGrid.FAR)
	if costs[grid.index_of(start)] != 0:
		best[grid.index_of(start)] = 0
	var again: bool = true
	while again:
		again = false
		for i: int in best.size():
			if best[i] == IslandGrid.FAR:
				continue
			var cell: Vector2i = grid.cell_of(i)
			for step: Vector2i in IslandGrid.EIGHT:
				var next: Vector2i = cell + step
				if not grid.has(next) or costs[grid.index_of(next)] == 0:
					continue
				if step.x != 0 and step.y != 0 and (costs[grid.index_of(cell + Vector2i(step.x, 0))] == 0 or costs[grid.index_of(cell + Vector2i(0, step.y))] == 0):
					continue
				var reach: int = best[i] + (3 if step.x != 0 and step.y != 0 else 2) * costs[grid.index_of(next)]
				if reach < best[grid.index_of(next)]:
					best[grid.index_of(next)] = reach
					again = true
	for i: int in best.size():
		if best[i] == IslandGrid.FAR:
			best[i] = -1
	return best


func test_the_walk_is_the_shortest_there_is() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 23
	for grid: IslandGrid in _grids():
		for share: float in [0.0, 0.5, 0.75, 1.0] as Array[float]:
			for round_index: int in 4:
				var costs: PackedInt32Array = _mask(grid, dice, share, 1 + round_index % 2)
				var start := Vector2i(dice.randi_range(0, grid.width - 1), dice.randi_range(0, grid.height - 1))
				if share > 0.0:
					costs[grid.index_of(start)] = 1
				assert_eq(grid.chamfer_walk(costs, start), _walked(grid, costs, start), "%d by %d, %.2f ground, from %s" % [grid.width, grid.height, share, start])


func test_a_corner_is_land_when_the_four_cells_that_share_it_are() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 31
	var ground := GridTerrain.new()
	ground.default_terrain = T.DEEP
	var kinds: Array = T.values()
	var pools: Array[Vector2i] = []
	var palms: Array[Vector2i] = []
	for y: int in 16:
		for x: int in 16:
			# Mostly blocks of one ground, so whole corners are met, with odd cells among them.
			var kind: int = kinds[(x / 4 + (y / 4) * 4) % kinds.size()] if dice.randf() < 0.9 else kinds[dice.randi_range(0, kinds.size() - 1)]
			ground.set_cell(Vector2i(x, y), kind as T)
			if dice.randf() < 0.05:
				pools.append(Vector2i(x, y))
			elif dice.randf() < 0.1:
				palms.append(Vector2i(x, y))
	for layer: StringName in TerrainPaint.LAND_LAYERS:
		var met: Dictionary[int, bool] = {}
		for cell: Vector2i in ground.cells:
			var wanted: int = 0
			for corner: int in TerrainArt.CORNER_CELLS:
				var whole: bool = true
				for offset: Vector2i in TerrainArt.CORNER_CELLS[corner]:
					whole = whole and TerrainArt._counts(layer, cell + offset, ground.terrain_at(cell), ground, pools, palms)
				if whole:
					wanted |= corner
			met[wanted] = true
			if TerrainArt.corner_mask(layer, cell, ground, pools, palms) != wanted:
				fail_test("%s at %s: %d, not %d" % [layer, cell, TerrainArt.corner_mask(layer, cell, ground, pools, palms), wanted])
		assert_gt(met.size(), 1, "%s has corners of more than one kind here" % layer)


func test_a_map_reads_the_same_glyph_by_glyph() -> void:
	for id: StringName in GameState.content.list_ids(&"islands"):
		var layout := GameState.content.get_entry(&"islands", id) as IslandLayoutData
		var built := IslandLayout.build(layout)
		var plain := IslandLayout.new()
		plain._layout = layout
		var spawns: Dictionary[String, Vector2i] = {}
		for y: int in layout.rows.size():
			for x: int in layout.rows[y].length():
				plain._read_cell(Vector2i(x, y), layout.rows[y][x], spawns)
		assert_eq(built.terrain.cells, plain.terrain.cells, "%s: the ground" % id)
		assert_eq(built.palms, plain.palms, "%s: the palms" % id)
		# ultima-vuelta: but what the map puts in the raft's site, which is laid beside it.
		var bed: Array[Vector2i] = RaftBed.under(built.terrain, built.raft_site)
		assert_eq(built.pickups.size(), plain.pickups.size(), "%s: how much lies about" % id)
		for i: int in mini(built.pickups.size(), plain.pickups.size()):
			if bed.has(plain.pickups[i]["cell"]):
				plain.pickups[i]["map_cell"] = plain.pickups[i]["cell"]
				plain.pickups[i]["cell"] = built.pickups[i]["cell"]
		assert_eq(built.pickups, plain.pickups, "%s: what lies about" % id)
		assert_eq(built.creature_posts, plain.creature_posts, "%s: the animals" % id)
		assert_eq(built.hut_cells, plain.hut_cells, "%s: the hut" % id)
		assert_eq(built.signs, plain.signs, "%s: the signs" % id)


func _island(layout: IslandLayoutData) -> SandbarIsland:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = layout
	add_child(island)
	return island


func test_solo_an_island_that_begins_again_is_not_worked_out_again() -> void:
	var first: SandbarIsland = _island(COAST_CAY)
	var paint: TerrainPaint = (first.get_node(^"Terrain") as TerrainView).paint
	first.free()
	var again: SandbarIsland = _island(COAST_CAY)
	var view := again.get_node(^"Terrain") as TerrainView
	assert_same(view.paint, paint, "the same ground, drawn from what was worked out for it")
	again.free()
	# Another ground under the same name is worked out for itself: here one cell of the open sea is sand.
	var other := COAST_CAY.duplicate() as IslandLayoutData
	other.rows = COAST_CAY.rows.duplicate()
	var sand: String = other.terrain_glyphs.find_key(T.BEACH)
	other.rows[0] = sand + other.rows[0].substr(1)
	assert_ne(other.rows[0], COAST_CAY.rows[0])
	var changed: SandbarIsland = _island(other)
	assert_not_same((changed.get_node(^"Terrain") as TerrainView).paint, paint, "a ground that differs is its own")
	changed.free()


func test_a_folder_of_the_game_is_read_once_and_any_other_each_time() -> void:
	var catalog := ContentCatalog.new()
	assert_null(catalog.get_entry(&"items", &"no_such_thing"))
	assert_eq(catalog._listed.keys(), [&"items"] as Array[StringName], "what is there was read")
	assert_eq(catalog.thread_copy()._listed, catalog._listed, "and goes along to a thread")
	var root: String = UserTmp.path("test_un_soplo")
	DirAccess.make_dir_recursive_absolute(root.path_join("items"))
	var own := ContentCatalog.new(root)
	assert_false(own.has_entry(&"items", &"agua"))
	var item := ItemData.new()
	assert_eq(ResourceSaver.save(item, root.path_join("items/agua.tres")), OK)
	assert_true(own.has_entry(&"items", &"agua"), "a folder that can change is read again")
	FsHelpers.remove_tree(root)

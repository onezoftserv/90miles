extends GutTest
## el-suelo-sin-tirones: the ground's drawing is worked out as data (TerrainPaint), a change of it only
## where the change reaches and on a worker thread, with the same tiles as working all of it out.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const RUN_SEED: int = 5


func _layouts() -> Array[IslandLayoutData]:
	var found: Array[IslandLayoutData] = [COAST_CAY]
	for id: StringName in [&"reef_traps", &"mangrove_maze", &"rock_colony"] as Array[StringName]:
		found.append(IslandSource.resolve(id, 3, RUN_SEED)["layout"])
	return found


func _same(paint: TerrainPaint, whole: TerrainPaint, why: String) -> void:
	for layer: StringName in whole.tiles:
		assert_true(paint.tiles[layer] == whole.tiles[layer], "%s: %s tiles" % [why, layer])
	assert_true(paint.depth_bytes == whole.depth_bytes, "%s: depths" % why)
	assert_true(paint.sea_channels == whole.sea_channels, "%s: sea mask" % why)
	assert_true(paint.shore_channels == whole.shore_channels, "%s: shore mask" % why)
	assert_true(paint.phase_bytes == whole.phase_bytes, "%s: foam phases" % why)


func _worked(ground: GridTerrain, layout: IslandLayoutData, built: IslandLayout, after: TerrainPaint = null) -> TerrainPaint:
	var paint := TerrainPaint.of(ground, layout, built, &"", after)
	assert_eq(paint.after_id != 0, after != null, "follows the paint before it")
	paint.work()
	return paint


func test_a_change_worked_out_alone_draws_what_the_whole_would() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 77
	for layout: IslandLayoutData in _layouts():
		var built := IslandLayout.build(layout)
		var ground := GridTerrain.new()
		ground.cells = built.terrain.cells.duplicate()
		ground.default_terrain = built.terrain.default_terrain
		ground.shaded = built.terrain.shaded
		var paint: TerrainPaint = _worked(ground, layout, built)
		# The tide's band both ways, a flood of the outer rings, then single cells of any kind anywhere.
		var band: Array[Vector2i] = TideBand.cells(built, TideTuning.standard().band_tiles)
		assert_gt(band.size(), 0, "%s has a tide band" % layout.id)
		var steps: Array[Callable] = [
			func() -> void:
				for cell: Vector2i in band:
					ground.cells[cell] = DataEnums.Terrain.BEACH,
			func() -> void:
				for cell: Vector2i in band:
					ground.cells[cell] = DataEnums.Terrain.SHALLOWS,
			func() -> void:
				var rings: Dictionary[Vector2i, int] = TideKeeper.rings_of(built)
				for cell: Vector2i in rings:
					if rings[cell] <= 2:
						ground.cells[cell] = DataEnums.Terrain.SHALLOWS,
			func() -> void:
				var kinds: Array = DataEnums.Terrain.values()
				for i: int in 60:
					var cell := Vector2i(dice.randi_range(0, built.size.x - 1), dice.randi_range(0, built.size.y - 1))
					if ground.cells.has(cell):
						ground.cells[cell] = kinds[dice.randi_range(0, kinds.size() - 1)],
			func() -> void: pass,
		]
		for i: int in steps.size():
			steps[i].call()
			var before: TerrainPaint = paint
			paint = _worked(ground, layout, built, before)
			_same(paint, _worked(ground, layout, built), "%s step %d" % [layout.id, i])
			for layer: StringName in paint.tiles:
				var differs: Dictionary = {}
				for cell: Vector2i in paint.tiles[layer]:
					if before.tiles[layer].get(cell) != paint.tiles[layer][cell]:
						differs[cell] = true
				for cell: Vector2i in before.tiles[layer]:
					if not paint.tiles[layer].has(cell):
						differs[cell] = true
				var listed: Dictionary = {}
				for cell: Vector2i in paint.changed[layer]:
					listed[cell] = true
				assert_true(listed.has_all(differs.keys()), "%s step %d: every changed %s tile is listed" % [layout.id, i, layer])


func _island(layout: IslandLayoutData) -> SandbarIsland:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = layout
	add_child_autofree(island)
	return island


# Every tile the view's layers hold is its paint's, and no other.
func _drawn_as(view: TerrainView, paint: TerrainPaint) -> void:
	for layer: StringName in paint.tiles:
		var map := view.get_node(NodePath(layer)) as TileMapLayer
		var held: Dictionary = {}
		for cell: Vector2i in map.get_used_cells():
			var atlas: Vector2i = map.get_cell_atlas_coords(cell)
			held[cell] = Vector3i(map.get_cell_source_id(cell), atlas.x, atlas.y)
		var wanted: Dictionary = {}
		for cell: Vector2i in paint.tiles[layer]:
			wanted[cell] = paint.tiles[layer][cell]
		assert_true(held == wanted, "%s holds its paint's tiles" % layer)


func test_the_tide_is_drawn_from_a_thread_and_only_where_it_reached() -> void:
	var island := _island(COAST_CAY)
	var view := island.get_node(^"Terrain") as TerrainView
	assert_false(view.is_working(), "the first ground is drawn as the island comes")
	_drawn_as(view, _worked(island.terrain, COAST_CAY, island.built))
	var band: Array[Vector2i] = TideBand.cells(island.built, TideTuning.standard().band_tiles)
	for kind: DataEnums.Terrain in [DataEnums.Terrain.BEACH, DataEnums.Terrain.SHALLOWS] as Array[DataEnums.Terrain]:
		for cell: Vector2i in band:
			island.terrain.cells[cell] = kind
		island.terrain.revision += 1
		view._process(0.0)
		assert_true(view.is_working(), "worked out aside")
		assert_true(await wait_until(func() -> bool: return not view.is_working(), 5.0), "and drawn when it is ready")
		assert_true(view.paint.tiles[&"Sand"].has(band[0]) == (kind == DataEnums.Terrain.BEACH), "the band is drawn as it stands")
		# la-tierra-viva: the foam by the band and the bushes in it wait till the sea's edge has run over it.
		for second: int in ceili(TideCreep.TURN_S + TideCreep.DRY_S) + 2:
			view.creep.advance(1.0)
		assert_eq(view.creep.way, TideCreep.Way.NONE, "the edge has run its way")
		_drawn_as(view, _worked(island.terrain, COAST_CAY, island.built))


func test_a_ground_that_turns_twice_ends_drawn_as_it_stands() -> void:
	var island := _island(COAST_CAY)
	var view := island.get_node(^"Terrain") as TerrainView
	var band: Array[Vector2i] = TideBand.cells(island.built, TideTuning.standard().band_tiles)
	for kind: DataEnums.Terrain in [DataEnums.Terrain.BEACH, DataEnums.Terrain.ROCK] as Array[DataEnums.Terrain]:
		for cell: Vector2i in band:
			island.terrain.cells[cell] = kind
		island.terrain.revision += 1
		view._process(0.0)
	for i: int in 3:
		view.settle()
		view._process(0.0)
	assert_false(view.is_working())
	_drawn_as(view, _worked(island.terrain, COAST_CAY, island.built))


func test_an_island_freed_while_its_ground_is_worked_out_waits_for_it() -> void:
	var island := _island(COAST_CAY)
	var view := island.get_node(^"Terrain") as TerrainView
	island.terrain.cells[Vector2i(1, 1)] = DataEnums.Terrain.BEACH
	island.terrain.revision += 1
	view._process(0.0)
	assert_true(view.is_working())
	remove_child(island)
	assert_false(view.is_working(), "no thread outlives the view")


func test_the_next_island_comes_with_its_ground_worked_out() -> void:
	IslandSource.clear_cache()
	for id: StringName in [&"reef_traps", &"rock_colony"] as Array[StringName]:
		IslandSource.prepare(id, 3, RUN_SEED + 1)
		IslandSource.settle()
		var layout: IslandLayoutData = IslandSource.resolve(id, 3, RUN_SEED + 1)["layout"]
		var built := IslandLayout.build(layout)
		var wanted := TerrainPaint.of(built.terrain, layout, built)
		var kept: TerrainPaint = TerrainPaint.kept_for(wanted)
		assert_not_null(kept, "%s: its paint is kept" % id)
		var view := _island(layout).get_node(^"Terrain") as TerrainView
		assert_same(view.paint, kept, "%s: and drawn as it is" % id)
		wanted.work()
		_same(kept, wanted, String(id))
	# A ground that is not the kept one is worked out, never drawn from it.
	var layout: IslandLayoutData = IslandSource.resolve(&"reef_traps", 3, RUN_SEED + 1)["layout"]
	var built := IslandLayout.build(layout)
	built.terrain.cells[Vector2i(2, 2)] = DataEnums.Terrain.ROCK
	assert_null(TerrainPaint.kept_for(TerrainPaint.of(built.terrain, layout, built)))


func test_working_on_a_thread_leaves_no_object_behind() -> void:
	var built := IslandLayout.build(COAST_CAY)
	TerrainPaint.warm()
	var job := func() -> void:
		TerrainPaint.of(built.terrain, COAST_CAY, built, &"", null, GameState.content).work()
	WorkerThreadPool.wait_for_task_completion(WorkerThreadPool.add_task(job))
	var before: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	for i: int in 3:
		WorkerThreadPool.wait_for_task_completion(WorkerThreadPool.add_task(job))
	# Something of an earlier test may still go meanwhile, so fewer is no fault.
	assert_lte(int(Performance.get_monitor(Performance.OBJECT_COUNT)), before)

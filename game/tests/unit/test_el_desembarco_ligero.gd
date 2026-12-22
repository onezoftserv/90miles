extends GutTest
## el-desembarco-ligero: a landing reads its island once, from what its preparation read, and the
## creature spawner looks for a rule's cells in a list instead of the whole grid, with the same cells
## in the same order (the dice draw from them).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const RUN_SEED: int = 9


func after_each() -> void:
	IslandSource.clear_cache()


func test_a_prepared_reading_is_given_to_one_island_only() -> void:
	IslandSource.clear_cache()
	IslandSource.prepare(&"reef_traps", 3, RUN_SEED)
	IslandSource.settle()
	var layout: IslandLayoutData = IslandSource.resolve(&"reef_traps", 3, RUN_SEED)["layout"]
	var first := IslandSource.take_built(layout)
	var second := IslandSource.take_built(layout)
	assert_not_same(first, second, "each island has its own")
	assert_true(first.is_of(layout) and second.is_of(layout))
	assert_eq(first.terrain.cells, second.terrain.cells, "read alike")
	assert_eq(first.decor, second.decor)
	assert_eq(first.pickups, second.pickups)
	IslandSource.prepare(&"reef_traps", 4, RUN_SEED)
	IslandSource.settle()
	var copy := (IslandSource.resolve(&"reef_traps", 4, RUN_SEED)["layout"] as IslandLayoutData).duplicate() as IslandLayoutData
	copy.rows = layout.rows
	assert_eq(IslandSource.take_built(copy).terrain.cells, IslandLayout.build(copy).terrain.cells, "a layout under the same hash is read itself")


func test_an_island_follows_the_layout_it_is_given_and_then_its_tide() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	assert_eq(island.built.size, IslandLayout.build(island.layout).size, "the sandbar when none is given")
	island.layout = COAST_CAY
	assert_eq(island.built.size, IslandLayout.build(COAST_CAY).size)
	assert_same(island.built, island.built, "read once")
	assert_same(island.terrain, island.built.terrain)
	assert_eq(island.bounds, Rect2i(Vector2i.ZERO, island.built.size * IslandLayout.TILE))
	var tide := GridTerrain.new()
	island.terrain = tide
	assert_same(island.terrain, tide)
	island.free()


# The cells a rule may use, found cell by cell over the whole grid.
func _by_the_grid(spawner: CreatureSpawner, kinds: Array[DataEnums.Terrain], margin: int) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for cell: Vector2i in spawner.built.terrain.cells:
		var near: int = spawner.nav.land_distance(cell)
		var kind: DataEnums.Terrain = spawner.built.terrain.cells[cell]
		if not kinds.has(kind) or near < margin or near > CreatureSpawner.OFFSHORE_MAX_TILES:
			continue
		if TerrainQuery.is_water(kind) and not spawner.nav.open_sea(cell):
			continue
		found.append(cell)
	return found


func test_every_rule_finds_the_same_cells_in_the_same_order() -> void:
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	for layout: IslandLayoutData in [COAST_CAY, IslandSource.resolve(&"reef_traps", 3, RUN_SEED)["layout"]] as Array[IslandLayoutData]:
		var spawner := CreatureSpawner.new()
		session.add_child(spawner)
		var built := IslandLayout.build(layout)
		spawner.setup(session, layout, null, built)
		assert_same(spawner.built, built, "the island's own reading")
		var asked: int = 0
		for id: StringName in GameState.content.list_ids(&"creatures"):
			var data := GameState.content.get_entry(&"creatures", id) as CreatureData
			for rule: CreatureSpawnRuleData in data.spawn_rules:
				var margin: int = maxi(rule.min_shore_distance_tiles, data.keep_off_shore_tiles)
				if spawner._cells_for(rule.terrain, margin) != _by_the_grid(spawner, rule.terrain, margin):
					fail_test("%s on %s" % [id, layout.id])
				asked += 1
		assert_gt(asked, 10, "rules asked on %s" % layout.id)
		var once := spawner._cells_for([DataEnums.Terrain.BEACH] as Array[DataEnums.Terrain], 0)
		once.clear()
		assert_gt(spawner._cells_for([DataEnums.Terrain.BEACH] as Array[DataEnums.Terrain], 0).size(), 0, "a caller draws from its own list")
		spawner.free()

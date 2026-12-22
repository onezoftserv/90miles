extends GutTest
## creatures-ai "Creature navigation".

const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")


func test_land_grid_costs_and_solid_deep_water() -> void:
	var built := IslandLayout.build(SANDBAR)
	var nav := CreatureNav.build(built.terrain, built.size)
	assert_eq(nav.land.get_point_weight_scale(built.solo_spawn), 1.0)
	for cell: Vector2i in built.terrain.cells:
		match built.terrain.cells[cell]:
			DataEnums.Terrain.DUNE:
				assert_eq(nav.land.get_point_weight_scale(cell), 1.5)
			DataEnums.Terrain.SHALLOWS:
				assert_eq(nav.land.get_point_weight_scale(cell), 2.0)
			DataEnums.Terrain.DEEP:
				assert_true(nav.land.is_point_solid(cell))


func test_water_grid_keeps_the_shore_margin() -> void:
	var built := IslandLayout.build(SANDBAR)
	var nav := CreatureNav.build(built.terrain, built.size)
	var water := nav.water(2)
	var open: int = 0
	for cell: Vector2i in built.terrain.cells:
		if water.is_point_solid(cell):
			continue
		open += 1
		assert_true(TerrainQuery.is_water(built.terrain.cells[cell]))
		assert_gte(nav.land_distance(cell), 2)
	assert_gt(open, 0)


func test_sandbar_has_one_beach() -> void:
	var built := IslandLayout.build(SANDBAR)
	var nav := CreatureNav.build(built.terrain, built.size)
	assert_eq(nav.beach_groups().size(), 1)


# cada-cual-en-su-cubierta: the land less a ship's plates, and it follows the tide as the land grid does.
func test_land_without_a_kind_of_ground() -> void:
	var terrain := GridTerrain.new()
	terrain.fill_rect(Rect2i(0, 0, 6, 6), DataEnums.Terrain.BEACH)
	terrain.set_cell(Vector2i(2, 2), DataEnums.Terrain.WRECK_INTERIOR)
	terrain.set_cell(Vector2i(3, 2), DataEnums.Terrain.ROTTEN_DECK)
	terrain.set_cell(Vector2i(4, 4), DataEnums.Terrain.SHALLOWS)
	var nav := CreatureNav.build(terrain, Vector2i(6, 6))
	var none: Array[DataEnums.Terrain] = []
	assert_eq(nav.land_without(none), nav.land, "nothing shunned: the land grid itself")
	var plates: Array[DataEnums.Terrain] = [DataEnums.Terrain.WRECK_INTERIOR, DataEnums.Terrain.ROTTEN_DECK]
	var grid := nav.land_without(plates)
	assert_eq(nav.land_without(plates), grid, "made once")
	assert_true(CreatureNav.is_open(nav.land, Vector2i(2, 2)))
	assert_false(CreatureNav.is_open(grid, Vector2i(2, 2)))
	assert_false(CreatureNav.is_open(grid, Vector2i(3, 2)))
	assert_true(CreatureNav.is_open(grid, Vector2i(1, 2)))
	assert_eq(grid.get_point_weight_scale(Vector2i(4, 4)), 2.0, "the same costs")
	nav.set_tide_cell(Vector2i(4, 4), DataEnums.Terrain.DEEP)
	assert_false(CreatureNav.is_open(grid, Vector2i(4, 4)), "the tide came in for it too")
	nav.set_tide_cell(Vector2i(2, 2), DataEnums.Terrain.WRECK_INTERIOR)
	assert_false(CreatureNav.is_open(grid, Vector2i(2, 2)), "a plate stays a plate")

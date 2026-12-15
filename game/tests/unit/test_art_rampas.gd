extends GutTest
## art-rampas (C5 of the design pass, TASKS "Slope tiles for true 45° stairs"): a sand or dune cell
## on a one-cell stair takes one of the eight slope pieces on rows 5 and 6 of its layer's sheet, and
## its foam the matching row 16 to 23 of the foam sheets; a square corner, a cell under an upper
## layer and a tide pool keep their square tiles; every slope tile and its foam exist in the tile
## sets; and on a solo sandbar the island's view draws them.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const TERRAIN_TILES: String = "res://assets/art/terrain/terrain_tiles.tres"
const SHORE_TILES: String = "res://assets/art/sea/shore_tiles.tres"
const SLOPE_ROW: int = 5
const FOAM_SLOPE_ROW: int = 16
## A stair of sand down to the south-west: x + y >= 7 is beach inside a ring of deep water.
const STAIR: Array[String] = [
	"........",
	"......s.",
	".....ss.",
	"....sss.",
	"...ssss.",
	"..sssss.",
	".ssssss.",
	"........",
]


func _rows(rows: Array[String]) -> PackedStringArray:
	return PackedStringArray(rows)


func _slope(layer: StringName, rows: Array[String], at: Vector2i) -> int:
	return TerrainArt.slope(layer, at, TerrainRows.build(_rows(rows)), TerrainRows.pools(_rows(rows)))


func _tile(layer: StringName, rows: Array[String], at: Vector2i) -> Dictionary:
	return TerrainArt.tile(layer, at, &"test", TerrainRows.build(_rows(rows)), TerrainRows.pools(_rows(rows)))


func test_the_data_names_the_sand_and_the_dune_and_row_5() -> void:
	var art: TerrainArtData = TerrainArtData.standard()
	assert_eq(art.slope_layers, [TerrainArt.SAND, TerrainArt.DUNE] as Array[StringName])
	assert_eq(art.slope_row, SLOPE_ROW)


func test_a_stair_takes_outer_slopes_on_its_steps_and_inner_slopes_between_them() -> void:
	# (4, 3): land at SE alone, both diagonal neighbours on the stair: outer piece 3.
	assert_eq(_slope(TerrainArt.SAND, STAIR, Vector2i(4, 3)), 3, "a step is an outer slope")
	assert_eq(_tile(TerrainArt.SAND, STAIR, Vector2i(4, 3)).get(&"atlas"), Vector2i(3, SLOPE_ROW))
	# (5, 3): water at NW alone, beside the step: inner piece 4 + 0.
	assert_eq(_slope(TerrainArt.SAND, STAIR, Vector2i(5, 3)), 4, "between two steps is an inner slope")
	assert_eq(_tile(TerrainArt.SAND, STAIR, Vector2i(5, 3)).get(&"atlas"), Vector2i(0, SLOPE_ROW + 1))
	assert_eq(_slope(TerrainArt.SAND, STAIR, Vector2i(5, 5)), -1, "a whole cell keeps its tile")


func test_each_corner_of_a_stair_takes_its_own_piece() -> void:
	var cell: Vector2i = Vector2i(4, 3)
	# Mirror the stair four ways: the step's land corner moves with it.
	var expected: Dictionary[String, int] = {"": 3, "x": 2, "y": 1, "xy": 0}
	for flip: String in expected:
		var rows: Array[String] = []
		for y: int in STAIR.size():
			var source: String = STAIR[STAIR.size() - 1 - y] if flip.contains("y") else STAIR[y]
			rows.append(source.reverse() if flip.contains("x") else source)
		var at: Vector2i = Vector2i(7 - cell.x if flip.contains("x") else cell.x, 7 - cell.y if flip.contains("y") else cell.y)
		assert_eq(_slope(TerrainArt.SAND, rows, at), expected[flip], "flip %s: the outer piece" % flip)
		var inner_at: Vector2i = at + (Vector2i.LEFT if flip.contains("x") else Vector2i.RIGHT)
		# The cell beside the step has water at the corner opposite the step's land corner.
		assert_eq(_slope(TerrainArt.SAND, rows, inner_at), 4 + 3 - expected[flip], "flip %s: the inner piece" % flip)


func test_a_square_block_keeps_its_square_corners() -> void:
	var block: Array[String] = [".....", ".sss.", ".sss.", ".sss.", "....."]
	for y: int in 5:
		for x: int in 5:
			assert_eq(_slope(TerrainArt.SAND, block, Vector2i(x, y)), -1, "%d,%d" % [x, y])


func test_sand_under_a_dune_and_a_tide_pool_never_slope() -> void:
	var under: Array[String] = STAIR.duplicate()
	under[3] = "....dds."
	assert_eq(_slope(TerrainArt.SAND, under, Vector2i(4, 3)), -1, "a dune cell's sand keeps its corner")
	assert_eq(_slope(TerrainArt.SAND, under, Vector2i(5, 3)), -1, "a dune cell's sand keeps its notch")
	var pool: Array[String] = STAIR.duplicate()
	pool[3] = "....pss."
	assert_eq(_slope(TerrainArt.SAND, pool, Vector2i(4, 3)), -1, "a tide pool keeps its tile")


func test_a_dune_stair_on_whole_sand_slopes_and_one_under_brush_does_not() -> void:
	var dune: Array[String] = [
		"sssssss",
		"sssssds",
		"ssssdds",
		"sssddds",
		"ssddbds",
		"sddddds",
		"sssssss",
	]
	var terrain: GridTerrain = TerrainRows.build(_rows(dune))
	assert_eq(TerrainArt.slope(TerrainArt.DUNE, Vector2i(3, 3), terrain, []), 3, "a dune step on whole sand")
	assert_eq(TerrainArt.tile(TerrainArt.DUNE, Vector2i(3, 3), &"test", terrain, []).get(&"atlas"), Vector2i(3, SLOPE_ROW))
	assert_eq(TerrainArt.slope(TerrainArt.DUNE, Vector2i(4, 4), terrain, []), -1, "the brush's own cell")
	assert_eq(TerrainArt.slope(TerrainArt.SAND, Vector2i(3, 3), terrain, []), -1, "the sand under the dune")
	assert_eq(TerrainArt.slope(TerrainArt.BRUSH, Vector2i(4, 4), terrain, []), -1, "the brush has no slopes")


func test_the_foam_of_a_slope_cell_is_its_slope_row() -> void:
	var terrain: GridTerrain = TerrainRows.build(_rows(STAIR))
	assert_eq(ShoreRule.foam_tile(Vector2i(4, 3), terrain, []).get(&"atlas"), Vector2i(0, FOAM_SLOPE_ROW + 3))
	assert_eq(ShoreRule.foam_tile(Vector2i(5, 3), terrain, []).get(&"atlas"), Vector2i(0, FOAM_SLOPE_ROW + 4))
	var block: GridTerrain = TerrainRows.build(PackedStringArray([".....", ".sss.", ".sss.", ".sss.", "....."]))
	assert_eq(ShoreRule.foam_tile(Vector2i(3, 3), block, []).get(&"atlas"), Vector2i(0, 1), "a square corner keeps its mask row")


func test_every_slope_tile_and_its_foam_are_in_the_tile_sets() -> void:
	var tiles := load(TERRAIN_TILES) as TileSet
	var shore := load(SHORE_TILES) as TileSet
	var art: TerrainArtData = TerrainArtData.standard()
	for layer: StringName in art.slope_layers:
		var source := tiles.get_source(art.source_of[layer]) as TileSetAtlasSource
		for piece: int in 8:
			@warning_ignore("integer_division")
			var atlas: Vector2i = Vector2i(piece % 4, art.slope_row + piece / 4)
			assert_true(source.has_tile(atlas), "%s piece %d" % [layer, piece])
	for id: int in [ShoreRule.FOAM_SOURCE, ShoreRule.STILL_SOURCE]:
		var source := shore.get_source(id) as TileSetAtlasSource
		for piece: int in 8:
			for frame: int in ShoreRule.FRAMES:
				assert_true(source.has_tile(Vector2i(frame, ShoreRule.SLOPE_ROW + piece)), "foam %d piece %d frame %d" % [id, piece, frame])


# 1 player, offline: the sandbar's own view draws slope pieces on its stairs, each one TerrainArt's.
func test_a_solo_sandbar_draws_slopes_on_its_stairs() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = SANDBAR
	island.with_creatures = false
	add_child_autofree(island)
	var view := island.get_node(^"Terrain") as TerrainView
	var sand := view.get_node(^"Sand") as TileMapLayer
	var shore := view.get_node(^"Shore") as TileMapLayer
	var slopes: int = 0
	var foam: int = 0
	for cell: Vector2i in sand.get_used_cells():
		var atlas: Vector2i = sand.get_cell_atlas_coords(cell)
		if atlas.y == SLOPE_ROW or atlas.y == SLOPE_ROW + 1:
			slopes += 1
			assert_true(shore.get_cell_atlas_coords(cell).y >= FOAM_SLOPE_ROW, "%s: its foam follows the slope" % cell)
	for cell: Vector2i in shore.get_used_cells():
		if shore.get_cell_atlas_coords(cell).y >= FOAM_SLOPE_ROW:
			foam += 1
	assert_gt(slopes, 0, "the sandbar has stairs that slope")
	assert_eq(foam, slopes, "one slope foam per slope sand cell")

extends GutTest
## dunas-largas (TASKS "Longer dune steps on the sandbar", QD1 (a)): the sandbar's dune meets the
## bay's inner beach in long straight runs joined by 45° diagonals, so the slope pieces of
## art-rampas draw each diagonal as one straight line and no one-cell jog is left as a square bump.
## Only dune and beach trade places: the land, its glyphs and the palms stay where they were.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const SLOPE_ROW: int = 5
## The three palms that stand in the dune west of the bay.
const DUNE_PALMS: Array[Vector2i] = [Vector2i(23, 31), Vector2i(23, 36), Vector2i(24, 42)]
## Masks with land at one corner alone or water at one corner alone: a corner of the dune's edge.
const CORNER_MASKS: Array[int] = [1, 2, 4, 8, 7, 11, 13, 14]
## The bay's west edge: the first beach column west of the bay on rows 26 to 45.
const WEST_RUN_COLUMN: int = 25
## At most this many corners of bare dune keep their square tile (39 before; one now, on the east
## strip, where scrub at columns 68 and 69 is not bare dune and keeps the stair square).
const MAX_SQUARE_CORNERS: int = 1
## Slope pieces the view draws on the dune: 114 with the new edge (80 before).
const MIN_DUNE_SLOPES: int = 110


func _built() -> IslandLayout:
	return IslandLayout.build(SANDBAR)


## Corner cells of bare dune that keep a square tile: a one-cell jog drawn as a bump.
func _square_corners(built: IslandLayout) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for cell: Vector2i in TerrainArt.layer_cells(TerrainArt.DUNE, built.terrain, built.tide_pools, built.palms):
		if TerrainArt.is_member(TerrainArt.BRUSH, cell, built.terrain, built.tide_pools, built.palms):
			continue
		if TerrainArt.corner_mask(TerrainArt.SAND, cell, built.terrain, built.tide_pools) != TerrainArt.FULL:
			continue
		var mask: int = TerrainArt.corner_mask(TerrainArt.DUNE, cell, built.terrain, built.tide_pools, built.palms)
		if CORNER_MASKS.has(mask) and TerrainArt.slope(TerrainArt.DUNE, cell, built.terrain, built.tide_pools, built.palms) < 0:
			found.append(cell)
	return found


func test_the_bay_edge_has_no_square_jogs() -> void:
	var corners: Array[Vector2i] = _square_corners(_built())
	assert_true(corners.size() <= MAX_SQUARE_CORNERS, "square dune corners left: %s" % [corners])


func test_the_west_side_of_the_bay_is_one_straight_run() -> void:
	var rows: PackedStringArray = SANDBAR.rows
	for y: int in range(26, 46):
		assert_true(rows[y][WEST_RUN_COLUMN - 1] in [":", "P"], "row %d: dune (or a palm in it) west of the run" % y)
		assert_ne(rows[y][WEST_RUN_COLUMN], ":", "row %d: beach on the run" % y)


func test_the_bay_corners_are_45_degree_diagonals() -> void:
	var rows: PackedStringArray = SANDBAR.rows
	# North-west: the first beach column steps one west per row, 37 at row 14 to 25 at row 26.
	for y: int in range(14, 27):
		var x: int = 51 - y
		assert_eq(rows[y][x - 1], ":", "row %d: dune at %d" % [y, x - 1])
		assert_ne(rows[y][x], ":", "row %d: beach at %d" % [y, x])
	# South-west: one east per row, 25 at row 45 to 37 at row 57.
	for y: int in range(45, 58):
		var x: int = y - 20
		assert_eq(rows[y][x - 1], ":", "row %d: dune at %d" % [y, x - 1])
		assert_ne(rows[y][x], ":", "row %d: beach at %d" % [y, x])


func test_land_and_palms_stay_where_they_were() -> void:
	var built: IslandLayout = _built()
	assert_eq(TerrainArt.layer_cells(TerrainArt.SAND, built.terrain, built.tide_pools).size(), 1750, "the same land")
	assert_eq(built.palms.size(), 6, "the same six palms")
	for palm: Vector2i in DUNE_PALMS:
		assert_true(built.palms.has(palm), "%s is a palm" % palm)
		assert_true(TerrainArt.is_member(TerrainArt.DUNE, palm, built.terrain, built.tide_pools, built.palms), "%s still stands in its dune" % palm)
	# The bay tips stay filled (coast-cay-reshape QC1).
	for tip: Vector2i in [Vector2i(45, 20), Vector2i(46, 20), Vector2i(45, 51), Vector2i(46, 51)]:
		assert_eq(SANDBAR.rows[tip.y][tip.x], ".", "%s is beach" % tip)


# 1 player, offline: the sandbar's own view draws the bay's dune diagonals with slope pieces.
func test_a_solo_sandbar_draws_its_dune_diagonals_as_slopes() -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = SANDBAR
	island.with_creatures = false
	add_child_autofree(island)
	var view := island.get_node(^"Terrain") as TerrainView
	var dune := view.get_node(NodePath(String(TerrainArt.DUNE))) as TileMapLayer
	var slopes: int = 0
	for cell: Vector2i in dune.get_used_cells():
		var atlas: Vector2i = dune.get_cell_atlas_coords(cell)
		if atlas.y == SLOPE_ROW or atlas.y == SLOPE_ROW + 1:
			slopes += 1
	assert_true(slopes >= MIN_DUNE_SLOPES, "the dune draws %d slope pieces" % slopes)

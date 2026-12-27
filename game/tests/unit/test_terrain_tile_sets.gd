extends GutTest
## The tile sets of the made terrain art (task 4.4; design.md D11, D13, K36): every sheet is an
## atlas source of 16 px tiles with a tile exactly where the sheet has art, so the atlas
## coordinates the design names exist, and no tile set has a physics, navigation or occlusion
## layer, so art never blocks movement.

const TILE: Vector2i = Vector2i(16, 16)
const TERRAIN_TILES: String = "res://assets/art/terrain/terrain_tiles.tres"
const SHORE_TILES: String = "res://assets/art/sea/shore_tiles.tres"
const DECAL_TILES: String = "res://assets/art/decals/decal_tiles.tres"
## Each tile set's sheets, in source id order (design.md K36).
const SHEETS: Dictionary = {
	TERRAIN_TILES: [
		"res://assets/art/terrain/sand.png",
		"res://assets/art/terrain/dune.png",
		"res://assets/art/terrain/brush.png",
		"res://assets/art/terrain/plain.png",
		"res://assets/art/terrain/dune_shore.png",
		"res://assets/art/terrain/brush_shore.png",
		"res://assets/art/terrain/plain_shore.png",
		"res://assets/art/terrain/thicket.png",
		"res://assets/art/terrain/mud.png",
		"res://assets/art/terrain/leaf_litter.png",
		"res://assets/art/terrain/penon.png",
		"res://assets/art/terrain/farallon.png",
		"res://assets/art/terrain/chinas.png",
		"res://assets/art/terrain/rock_thin.png",
		"res://assets/art/terrain/shingle_thin.png",
		"res://assets/art/terrain/cliff_thin.png",
		"res://assets/art/terrain/hammock_thin.png",
		"res://assets/art/terrain/mangrove_thin.png",
		"res://assets/art/terrain/steel_deck_thin.png",
	],
	SHORE_TILES: ["res://assets/art/sea/foam.png", "res://assets/art/sea/foam_still.png"],
	DECAL_TILES: ["res://assets/art/terrain/tide_pool.png", "res://assets/art/decals/shade.png", "res://assets/art/decals/pebbles.png"],
}
## Tiles per sheet: a corner set has 16 masks and 4 variants, and the sand and the dune 8 slope
## pieces after them (art-rampas); plain.png 16 shapes of
## 10 terrains (la-boya: the steel deck the tenth); the sand's sheet the 31 thin pieces, and
## a sheet for each of six plain grounds the 352 pairs of a piece and a sand mask it can lie on (el-hilo-de-arena); a shore sheet the 65 pairs of an own mask inside a sand mask that has a shore;
## foam.png 8 frames of the 15 masks that have a shore, of the 8 slope pieces and of the thin ones, and foam_still.png
## the same 8 alike (art-terrain-polish D2); shade.png 16 masks and 3 spots, then the hut shade's 3 depth bands of
## 15 masks each (mask 0 covers nothing; art-prop-polish D5); an inland sheet 16 corner masks by 4
## variants (monte-adentro), 6 for the stone grounds (el-farallon).
const TILE_COUNTS: Dictionary = {
	TERRAIN_TILES: [59, 28, 24, 160, 65, 195, 650, 64, 64, 64, 96, 96, 96, 352, 352, 352, 352, 352, 352],
	SHORE_TILES: [432, 432],
	DECAL_TILES: [2, 64, 4],
}

## las-matas-de-verdad: the tiles drawn over more than one cell: the big palm's shadow.
const WIDE_TILES: Dictionary[String, Dictionary] = {"res://assets/art/decals/shade.png": {Vector2i(1, 4): Vector2i(2, 1)}}


func _tile_set(path: String) -> TileSet:
	var tile_set: TileSet = load(path) as TileSet
	assert_not_null(tile_set, path)
	return tile_set


func _source(tile_set: TileSet, id: int) -> TileSetAtlasSource:
	if not tile_set.has_source(id):
		return null
	return tile_set.get_source(id) as TileSetAtlasSource


## The cells of `sheet` that hold a pixel.
func _cells_with_art(sheet: Image) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var grid: Vector2i = sheet.get_size() / TILE
	for y: int in grid.y:
		for x: int in grid.x:
			var cell: Vector2i = Vector2i(x, y)
			if not sheet.get_region(Rect2i(cell * TILE, TILE)).is_invisible():
				cells.append(cell)
	return cells


func test_no_tile_set_has_a_physics_navigation_or_occlusion_layer() -> void:
	for path: String in SHEETS:
		var tile_set: TileSet = _tile_set(path)
		if tile_set == null:
			continue
		assert_eq(tile_set.tile_size, TILE, path)
		assert_eq(tile_set.get_physics_layers_count(), 0, path)
		assert_eq(tile_set.get_navigation_layers_count(), 0, path)
		assert_eq(tile_set.get_occlusion_layers_count(), 0, path)


func test_every_source_has_a_tile_exactly_where_its_sheet_has_art() -> void:
	for path: String in SHEETS:
		var tile_set: TileSet = _tile_set(path)
		if tile_set == null:
			continue
		var sheets: PackedStringArray = PackedStringArray(SHEETS[path])
		var counts: PackedInt32Array = PackedInt32Array(TILE_COUNTS[path])
		assert_eq(tile_set.get_source_count(), sheets.size(), path)
		for id: int in sheets.size():
			var source: TileSetAtlasSource = _source(tile_set, id)
			assert_not_null(source, "%s source %d" % [path, id])
			if source == null:
				continue
			assert_eq(source.texture.resource_path, sheets[id], "%s source %d" % [path, id])
			assert_eq(source.texture_region_size, TILE, sheets[id])
			assert_eq(source.margins, Vector2i.ZERO, sheets[id])
			assert_eq(source.separation, Vector2i.ZERO, sheets[id])
			var art: Array[Vector2i] = _cells_with_art(ArtChecks.read_png(sheets[id]))
			assert_eq(art.size(), counts[id], "%s: cells with art" % sheets[id])
			var wide: Dictionary = WIDE_TILES.get(sheets[id], {})
			var spare: int = 0
			for cell: Vector2i in wide:
				spare += (wide[cell] as Vector2i).x * (wide[cell] as Vector2i).y - 1
			assert_eq(source.get_tiles_count(), counts[id] - spare, "%s: tiles" % sheets[id])
			for cell: Vector2i in art:
				var origin: Vector2i = source.get_tile_at_coords(cell)
				assert_ne(origin, Vector2i(-1, -1), "%s has no tile at %s" % [sheets[id], cell])
				if origin == cell:
					assert_eq(source.get_tile_size_in_atlas(cell), wide.get(cell, Vector2i.ONE), "%s %s is as wide as its drawing" % [sheets[id], cell])
					assert_eq(source.get_alternative_tiles_count(cell), 1, "%s %s has no alternative" % [sheets[id], cell])


## The shore shader plays the 8 frames by stepping whole tiles along the sheet (design.md D13),
## which only works on the sheet itself, not on Godot's padded copy of it.
func test_the_foam_source_has_no_texture_padding() -> void:
	var tile_set: TileSet = _tile_set(SHORE_TILES)
	if tile_set == null:
		return
	for id: int in [ShoreRule.FOAM_SOURCE, ShoreRule.STILL_SOURCE]:
		var source: TileSetAtlasSource = _source(tile_set, id)
		assert_not_null(source, "shore source %d" % id)
		if source != null:
			assert_false(source.use_texture_padding, "the shore shader steps whole tiles along source %d" % id)


## la-tierra-viva: the brush shader knows a bush on its own by the sheet's width, which Godot's padded copy changes.
func test_the_brush_source_has_no_texture_padding() -> void:
	var tile_set: TileSet = _tile_set("res://assets/art/terrain/terrain_tiles.tres")
	var found: bool = false
	for index: int in tile_set.get_source_count():
		var source := tile_set.get_source(tile_set.get_source_id(index)) as TileSetAtlasSource
		if source != null and source.texture.resource_path.ends_with("/brush.png"):
			found = true
			assert_false(source.use_texture_padding)
			assert_eq(source.texture.get_width(), 64, "LONE_SHEET_PX in brush.gdshader")
	assert_true(found)

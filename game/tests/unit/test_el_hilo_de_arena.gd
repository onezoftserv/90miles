extends GutTest
## el-hilo-de-arena (art-pass "A ground one tile wide is a strip"): a cell of sand or of a plain ground whose
## neighbour is of its layer while both corners between them are not takes a thin piece, its own tile with an arm
## to that neighbour; so a bar one tile wide is a bar and not a row of islets, for the sand, its foam and every
## plain ground on it. No drawn ground leaves the sand under it, any two land cells side by side touch, and none
## of it is anything but drawing. On a solo last bar, two tides in, the strip runs from end to end.

const TERRAIN_TILES: String = "res://assets/art/terrain/terrain_tiles.tres"
const SHORE_TILES: String = "res://assets/art/sea/shore_tiles.tres"
const LAST_BAR: ChainData = preload("res://resources/chains/final_sandbar.tres")
const TILE: int = 16
## A strip of sand that turns, forks and ends, one tile wide, in the shallows.
const HILO: Array[String] = [
	"..........",
	".sssss....",
	".....s.s..",
	"..ssssss..",
	"..s...s...",
	"..s.......",
	"..........",
]

var _sheets: Dictionary[int, Image] = {}


func _tile(layer: StringName, terrain: GridTerrain, at: Vector2i) -> Dictionary:
	return TerrainArt.tile(layer, at, &"test", terrain, [])


# The picture of tile `atlas` of `source` in the terrain's tile set.
func _picture(tile: Dictionary) -> Image:
	var source: int = tile[&"source"]
	if not _sheets.has(source):
		var set_of := load(TERRAIN_TILES) as TileSet
		_sheets[source] = (set_of.get_source(source) as TileSetAtlasSource).texture.get_image()
	return _sheets[source].get_region(Rect2i(tile[&"atlas"] * TILE, Vector2i(TILE, TILE)))


# The pixels of a tile's side that are drawn: `side` as in TerrainArt.LINK_SIDES.
func _edge(picture: Image, side: int) -> Array[bool]:
	var found: Array[bool] = []
	for n: int in TILE:
		var at: Vector2i = {1: Vector2i(n, 0), 2: Vector2i(TILE - 1, n), 4: Vector2i(n, TILE - 1), 8: Vector2i(0, n)}[side]
		found.append(picture.get_pixelv(at).a > 0.0)
	return found


func _land(cells: Dictionary[Vector2i, bool], kind: DataEnums.Terrain = DataEnums.Terrain.BEACH) -> GridTerrain:
	var terrain := GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.SHALLOWS
	for cell: Vector2i in cells:
		terrain.cells[cell] = kind
	return terrain


func test_a_strip_one_tile_wide_takes_thin_pieces_and_a_wide_beach_none() -> void:
	var terrain: GridTerrain = TerrainRows.build(PackedStringArray(HILO))
	var art: TerrainArtData = TerrainArtData.standard()
	assert_eq(TerrainArt.links(TerrainArt.SAND, Vector2i(2, 1), 0, terrain, []), 2 | 8, "a cell of the strip is linked to both its ends")
	assert_eq(TerrainArt.links(TerrainArt.SAND, Vector2i(1, 1), 0, terrain, []), 2, "its end to one")
	assert_eq(TerrainArt.links(TerrainArt.SAND, Vector2i(5, 3), 0, terrain, []), 1 | 2 | 8, "and a fork to three")
	for cell: Vector2i in terrain.cells:
		if TerrainQuery.is_water(terrain.cells[cell]):
			continue
		assert_gte((_tile(TerrainArt.SAND, terrain, cell)[&"atlas"] as Vector2i).y, art.thin_row, "%s is drawn as part of the strip" % cell)
	var beach: GridTerrain = TerrainRows.build(PackedStringArray([".....", ".sss.", ".sss.", ".sss.", "....."]))
	for cell: Vector2i in TerrainArt.layer_cells(TerrainArt.SAND, beach, []):
		assert_eq(TerrainArt.thin(TerrainArt.SAND, cell, TerrainArt.corner_mask(TerrainArt.SAND, cell, beach, []), beach, []), -1, "%s of a wide beach" % cell)
	var alone: GridTerrain = TerrainRows.build(PackedStringArray(["...", ".s.", "..."]))
	assert_eq(_tile(TerrainArt.SAND, alone, Vector2i(1, 1))[&"atlas"], Vector2i.ZERO, "a tile with no neighbour is still an islet")


func test_the_pieces_are_every_way_a_cell_can_be_linked_once() -> void:
	var found: Array[int] = []
	for mask: int in 16:
		for joined: int in range(1, 16):
			var possible: bool = true
			for side: int in TerrainArt.LINK_CORNERS:
				if joined & side and mask & TerrainArt.LINK_CORNERS[side]:
					possible = false
			if possible:
				found.append(16 * mask + joined)
	assert_eq(TerrainArt.THIN_PIECES, found)


func test_the_grounds_that_lie_one_tile_wide_have_their_pieces() -> void:
	var grounds: Array[int] = TerrainArtData.standard().plain_thin_sources.keys()
	grounds.sort()
	assert_eq(grounds, [DataEnums.Terrain.MANGROVE, DataEnums.Terrain.ROCK, DataEnums.Terrain.SHINGLE, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CLIFF, DataEnums.Terrain.STEEL_DECK] as Array[int])
	for ground: int in TerrainArtData.standard().plain_kin:
		assert_true(grounds.has(ground), "%d: a ground with kin has them if its kin does" % ground)


func test_every_piece_and_its_foam_are_in_the_tile_sets() -> void:
	var art: TerrainArtData = TerrainArtData.standard()
	var tiles := load(TERRAIN_TILES) as TileSet
	var shore := load(SHORE_TILES) as TileSet
	var sand := tiles.get_source(art.source_of[TerrainArt.SAND]) as TileSetAtlasSource
	for piece: int in TerrainArt.THIN_PIECES.size():
		@warning_ignore("integer_division")
		assert_true(sand.has_tile(Vector2i(piece % 4, art.thin_row + piece / 4)), "sand %d" % piece)
		@warning_ignore("integer_division")
		var own: int = TerrainArt.THIN_PIECES[piece] / 16
		for ground: int in art.plain_thin_sources:
			var plain := tiles.get_source(art.plain_thin_sources[ground]) as TileSetAtlasSource
			for under: int in 16:
				assert_eq(plain.has_tile(Vector2i(piece, under)), own & ~under == 0, "ground %d, piece %d on sand %d" % [ground, piece, under])
		for id: int in [ShoreRule.FOAM_SOURCE, ShoreRule.STILL_SOURCE]:
			for frame: int in ShoreRule.FRAMES:
				assert_true((shore.get_source(id) as TileSetAtlasSource).has_tile(Vector2i(frame, ShoreRule.THIN_ROW + piece)), "foam %d, piece %d, frame %d" % [id, piece, frame])


func test_the_foam_goes_round_the_strip() -> void:
	var terrain: GridTerrain = TerrainRows.build(PackedStringArray(HILO))
	var piece: int = TerrainArt.THIN_PIECES.find(2 | 8)
	assert_eq(ShoreRule.foam_tile(Vector2i(2, 1), terrain, []).get(&"atlas"), Vector2i(0, ShoreRule.THIN_ROW + piece))
	var sheet: Image = ((load(SHORE_TILES) as TileSet).get_source(ShoreRule.FOAM_SOURCE) as TileSetAtlasSource).texture.get_image()
	for frame: int in ShoreRule.FRAMES:
		var foam: Image = sheet.get_region(Rect2i(frame * TILE, (ShoreRule.THIN_ROW + piece) * TILE, TILE, TILE))
		assert_eq(foam.get_pixel(0, 8).a, 0.0, "frame %d: no foam across the strip where it goes on to the west" % frame)
		assert_eq(foam.get_pixel(TILE - 1, 8).a, 0.0, "frame %d: nor to the east" % frame)


## Every way the ten cells round two neighbours can be land or water: the two always meet, on the same pixels.
func test_two_land_cells_side_by_side_always_touch() -> void:
	var torn: PackedStringArray = []
	var steps: PackedStringArray = []
	for across: bool in [true, false]:
		var round_them: Array[Vector2i] = []
		for x: int in range(-1, 3):
			for y: int in range(-1, 2):
				if not (y == 0 and (x == 0 or x == 1)):
					round_them.append(Vector2i(x, y) if across else Vector2i(y, x))
		var other: Vector2i = Vector2i.RIGHT if across else Vector2i.DOWN
		for pattern: int in 1 << round_them.size():
			var cells: Dictionary[Vector2i, bool] = {Vector2i.ZERO: true, other: true}
			for bit: int in round_them.size():
				if pattern & (1 << bit):
					cells[round_them[bit]] = true
			var terrain: GridTerrain = _land(cells)
			var here: Array[bool] = _edge(_picture(_tile(TerrainArt.SAND, terrain, Vector2i.ZERO)), 2 if across else 4)
			var there: Array[bool] = _edge(_picture(_tile(TerrainArt.SAND, terrain, other)), 8 if across else 1)
			if here != there:
				steps.append("%s %d" % [other, pattern])
			if not here.has(true):
				torn.append("%s %d" % [other, pattern])
	assert_eq(torn.size(), 0, "land drawn cut from the land beside it: %s" % ", ".join(torn.slice(0, 6)))
	assert_eq(steps.size(), 0, "sides that do not meet on the same pixels: %s" % ", ".join(steps.slice(0, 6)))


## Every way the eight cells round a tile of mud can be water, sand or mud: the mud never leaves the sand.
func test_a_plain_ground_never_hangs_over_the_water() -> void:
	var kinds: Array[DataEnums.Terrain] = [DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BEACH, DataEnums.Terrain.MANGROVE]
	var seen: Dictionary[String, bool] = {}
	var over: PackedStringArray = []
	for pattern: int in 6561:
		var terrain := GridTerrain.new()
		terrain.default_terrain = DataEnums.Terrain.SHALLOWS
		terrain.cells[Vector2i.ZERO] = DataEnums.Terrain.MANGROVE
		var left: int = pattern
		for x: int in range(-1, 2):
			for y: int in range(-1, 2):
				if x != 0 or y != 0:
					terrain.cells[Vector2i(x, y)] = kinds[left % 3]
					@warning_ignore("integer_division")
					left = left / 3
		var mud: Dictionary = _tile(TerrainArt.PLAIN, terrain, Vector2i.ZERO)
		var sand: Dictionary = _tile(TerrainArt.SAND, terrain, Vector2i.ZERO)
		var key: String = "%s on %s" % [mud, sand]
		if seen.has(key):
			continue
		seen[key] = true
		var above: Image = _picture(mud)
		var under: Image = _picture(sand)
		for at: int in TILE * TILE:
			@warning_ignore("integer_division")
			var pixel: Vector2i = Vector2i(at % TILE, at / TILE)
			if above.get_pixelv(pixel).a > 0.0 and under.get_pixelv(pixel).a == 0.0:
				over.append(key)
				break
	assert_gt(seen.size(), 60, "%d pairs looked at" % seen.size())
	assert_eq(over.size(), 0, "ground over the water: %s" % ", ".join(over.slice(0, 4)))


func test_a_vein_of_rock_runs_on_and_keeps_its_own_ground() -> void:
	var art: TerrainArtData = TerrainArtData.standard()
	var terrain := GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.BEACH
	for x: int in 5:
		terrain.cells[Vector2i(x, 0)] = DataEnums.Terrain.ROCK
	var middle: Dictionary = _tile(TerrainArt.PLAIN, terrain, Vector2i(2, 0))
	assert_eq(middle[&"source"], art.plain_thin_sources[DataEnums.Terrain.ROCK])
	assert_eq(middle[&"atlas"], Vector2i(TerrainArt.THIN_PIECES.find(2 | 8), TerrainArt.FULL), "on whole sand")
	terrain.cells[Vector2i(3, 0)] = DataEnums.Terrain.MANGROVE
	assert_eq((_tile(TerrainArt.PLAIN, terrain, Vector2i(2, 0))[&"atlas"] as Vector2i).x, TerrainArt.THIN_PIECES.find(8), "mud is not rock: the vein ends beside it")
	terrain.cells[Vector2i(3, 0)] = DataEnums.Terrain.SHINGLE
	assert_eq((_tile(TerrainArt.PLAIN, terrain, Vector2i(2, 0))[&"atlas"] as Vector2i).x, TerrainArt.THIN_PIECES.find(2 | 8), "shingle is of its kin: the vein goes on")


## Scrub is not one of them: a row of single bushes is a row of bushes.
func test_a_row_of_single_bushes_stays_a_row_of_bushes() -> void:
	var terrain := GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.BEACH
	for x: int in 5:
		terrain.cells[Vector2i(x, 0)] = DataEnums.Terrain.SCRUB
	var art: TerrainArtData = TerrainArtData.standard()
	var bush: Dictionary = _tile(TerrainArt.BRUSH, terrain, Vector2i(2, 0))
	assert_eq(bush[&"source"], art.source_of[TerrainArt.BRUSH])
	assert_eq((bush[&"atlas"] as Vector2i).y, TerrainArt.PICK_ROW, "one of the lone bushes")


func test_a_tide_pool_stands_by_itself() -> void:
	var terrain: GridTerrain = _land({Vector2i(0, 0): true, Vector2i(1, 0): true, Vector2i(2, 0): true}, DataEnums.Terrain.ROCK)
	var pool := Vector2i(1, 1)
	for cell: Vector2i in [Vector2i(1, 0), pool] as Array[Vector2i]:
		assert_gt(TerrainArt.links(TerrainArt.SAND, cell, 0, _land({Vector2i(1, 0): true, pool: true}), []), 0, "sand in the pool's place would be joined to %s" % cell)
	assert_eq(TerrainArt.links(TerrainArt.SAND, pool, 0, terrain, [pool]), 0, "no neck of sand from the pool to the rock")
	assert_eq(TerrainArt.links(TerrainArt.SAND, Vector2i(1, 0), 0, terrain, [pool]), 2 | 8, "and none from the rock to the pool")


func test_a_tide_pool_by_the_rock_has_a_rim_of_stones() -> void:
	var beach: GridTerrain = _land({Vector2i(1, 0): true, Vector2i(0, 1): true})
	assert_false(TerrainPaint.by_rock(Vector2i(1, 1), beach), "a pool in the sand has its wet lip")
	beach.cells[Vector2i(0, 1)] = DataEnums.Terrain.ROCK
	assert_true(TerrainPaint.by_rock(Vector2i(1, 1), beach), "one against rock has stones")
	var layout: IslandLayoutData = IslandSource.resolve(&"reef_traps", 3, 2)["layout"]
	var built := IslandLayout.build(layout)
	var ground := GridTerrain.new()
	ground.cells = built.terrain.cells.duplicate()
	ground.default_terrain = built.terrain.default_terrain
	assert_gt(built.tide_pools.size(), 0, "the reef has pools")
	for pool: Vector2i in built.tide_pools:
		for step: Vector2i in TerrainArt.LINK_SIDES.values():
			ground.cells[pool + step] = DataEnums.Terrain.SHALLOWS
	for drawn: GridTerrain in [built.terrain, ground] as Array[GridTerrain]:
		var paint := TerrainPaint.of(drawn, layout, built)
		paint.work()
		for pool: Vector2i in built.tide_pools:
			assert_eq(paint.tiles[TerrainPaint.DECALS].get(pool), Vector3i(TerrainPaint.POOL_SOURCE, 1, 0), "%s, dry or with the rock beside it under water" % pool)


## Pebbles lie on the bare sand along a straight side of rock; where a vein of the rock leaves by that side
## there is no bare sand.
func test_no_pebbles_lie_on_a_vein_of_rock() -> void:
	var found: Dictionary = IslandSource.resolve(&"reef_traps", 3, 3)
	var layout: IslandLayoutData = found["layout"]
	var built := IslandLayout.build(layout)
	var paint := TerrainPaint.of(built.terrain, layout, built)
	paint.work()
	var veins: int = 0
	var pebbles: int = 0
	for cell: Vector2i in paint.grid.cells:
		if paint.grid.cells[cell] != DataEnums.Terrain.ROCK or TerrainArt.corner_mask(TerrainArt.SAND, cell, paint.grid, paint.pools) != TerrainArt.FULL:
			continue
		var own: int = TerrainArt.corner_mask(TerrainArt.PLAIN, cell, paint.grid, paint.pools)
		var vein: bool = TerrainArt.links(TerrainArt.PLAIN, cell, own, paint.grid, paint.pools) != 0
		veins += int(vein and TerrainPaint.PEBBLE_SIDE.has(own) and TerrainPaint.has_pebbles(paint.art_key, cell))
		var decal: Variant = paint.tiles[TerrainPaint.DECALS].get(cell)
		if decal != null and (decal as Vector3i).x == TerrainPaint.PEBBLE_SOURCE:
			pebbles += 1
			assert_false(vein, "%s: pebbles on a vein" % cell)
	assert_gt(veins, 0, "the island has veins where pebbles would have lain")
	assert_gt(pebbles, 0, "and pebbles elsewhere")


## One player, offline: the last bar with two of its three tides in, on the islands of eight runs. Every tile
## of sand still dry touches the dry tiles beside it, so the way along the bar can be read off the picture.
func test_a_solo_last_bar_two_tides_in_is_one_strip() -> void:
	var steps: int = TideTuning.standard().flood_at.size()
	var strips: int = 0
	var cut: PackedStringArray = []
	for run_seed: int in range(1, 9):
		var built: IslandLayout = IslandSource.reef_island(LAST_BAR, 6, run_seed, GameState.content).built
		var rings: Dictionary[Vector2i, int] = TideKeeper.rings_of(built)
		var deepest: int = 0
		for cell: Vector2i in rings:
			deepest = maxi(deepest, rings[cell])
		for cell: Vector2i in rings:
			if rings[cell] <= TideKeeper.ring_cut(2, steps, deepest):
				built.terrain.cells[cell] = DataEnums.Terrain.SHALLOWS
		for cell: Vector2i in TerrainArt.layer_cells(TerrainArt.SAND, built.terrain, built.tide_pools):
			var tile: Dictionary = TerrainArt.tile(TerrainArt.SAND, cell, &"bar", built.terrain, built.tide_pools)
			if (tile[&"atlas"] as Vector2i).y >= TerrainArtData.standard().thin_row:
				strips += 1
			for side: int in TerrainArt.LINK_SIDES:
				if TerrainArt.is_member(TerrainArt.SAND, cell + TerrainArt.LINK_SIDES[side], built.terrain, built.tide_pools) and not _edge(_picture(tile), side).has(true):
					cut.append("run %d %s side %d" % [run_seed, cell, side])
	assert_gt(strips, 40, "the bar is one tile wide in places (%d tiles)" % strips)
	assert_eq(cut.size(), 0, "sand cut from the sand beside it: %s" % ", ".join(cut.slice(0, 6)))

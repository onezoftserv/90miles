class_name TerrainPaint
extends RefCounted
## el-suelo-sin-tirones: what TerrainView draws of one ground, worked out as plain data: the tile of
## every cell of each layer, the shore's foam, the decals and the sea's masks, from TerrainArt,
## ShoreRule and SeaMask (art-pass design.md D11-D15, K39, K46). Pure: it touches no node and only
## reads its own copy of the grid, so it can be worked out on a worker thread (`TerrainView` does it
## for the tide, `IslandSource` for the next island) and the main thread only sets the tiles.
##   var paint := TerrainPaint.of(source_grid, layout, built)   # main thread: copies what it reads
##   paint.work()                                               # any thread
## Given the paint of the same ground before a change (`after`), `work` does again only the cells the
## change can reach and lists them (`changed`), with the same result as working all of it out.

## The corner-set and plain layers, each filled by TerrainArt.tile.
const LAND_LAYERS: Array[StringName] = [TerrainArt.SAND, TerrainArt.DUNE, TerrainArt.PLAIN, TerrainArt.BRUSH]
const SHORE: StringName = &"Shore"
const DECALS: StringName = &"Decals"
## decals/decal_tiles.tres: the tide pool, and the shade corner set whose row 4 holds the foot shade of
## a thing one tile wide and the crown shade, two tiles wide, of a palm or a tree (design.md K36, K39;
## las-matas-de-verdad).
const POOL_SOURCE: int = 0
const SHADE_SOURCE: int = 1
## The pebble decals at the foot of a straight rock seam (art-terrain-polish D6), by the rock
## cell's own plain mask: the tile whose stones sit in the sand strip that seam leaves.
const PEBBLE_SOURCE: int = 2
const PEBBLE_SIDE: Dictionary[int, Vector2i] = {10: Vector2i(0, 0), 5: Vector2i(1, 0), 12: Vector2i(2, 0), 3: Vector2i(3, 0)}
const FOOT_SHADE: Vector2i = Vector2i(0, 4)
const CROWN_SHADE: Vector2i = Vector2i(1, 4)
## Under a shelter (art-prop-polish D5) the shaded cells take the hut shade of decals/shade.png:
## one corner set per depth band from the hut's north edge, starting on this row, darkest under the
## roof and fading south; a deeper cell takes the last band.
const HUT_SHADE_ROW: int = 5
const HUT_SHADE_BANDS: int = 3
## How far, in cells, a cell's terrain reaches into its neighbours' tiles: a slope piece asks the mask
## of the next cell, whose stair asks a diagonal neighbour, whose dune membership asks a palm's sides.
const REACH: int = 4
## How many paints made ahead are kept (`keep`), oldest dropped first.
const KEPT: int = 6

## The art key (the island hash of a generated island, else the layout id): what the variants are
## drawn from.
var art_key: StringName = &""
var size: Vector2i = Vector2i.ZERO
## This paint's own copy of the ground, as drawn (la-piedra: the beach may be another terrain).
var grid: GridTerrain = null
var pools: Array[Vector2i] = []
## The pools that lie by rock on the island as it was built (el-hilo-de-arena), whatever the tide covers later.
var rock_pools: Array[Vector2i] = []
var palms: Array[Vector2i] = []
var spots: Array[Vector2i] = []
## Whether the shaded cells take the hut shade.
var sheltered: bool = false
## monte-adentro: the trees and plants standing on the ground, cell -> (source, piece, 1 when tall),
## from the ground the island was drawn with, so the tide never moves them; none on a bare grid.
var growth: Dictionary[Vector2i, Vector3i] = {}

## Layer name -> cell -> its tile as (source, atlas x, atlas y).
var tiles: Dictionary[StringName, Dictionary] = {}
## Layer name -> the cells whose tile is not the one `after` had there (all of them without one).
var changed: Dictionary[StringName, Array] = {}
var depth_bytes: PackedByteArray = PackedByteArray()
## The shallows drawn as the brackish pond they ring (SeaMask.pond_cells).
var pond_cells: Dictionary[Vector2i, bool] = {}
## The sea mask's RG bytes, two per cell (SeaMask.soft_channels).
var sea_channels: PackedByteArray = PackedByteArray()
## How far each cell is from the land and into the deep, two bytes per cell (SeaMask.shore_channels).
var shore_channels: PackedByteArray = PackedByteArray()
var phase_bytes: PackedByteArray = PackedByteArray()
## The instance id of the paint `changed` is counted from; 0 when it was worked out whole.
var after_id: int = 0
## How long `work` took, in microseconds (0 before it).
var work_usec: int = 0
## la-tierra-viva: the cells the sea took since the paint before (land that reads as shallows now) and the
## ones it gave back, for TideCreep; whether any land went under deep water, which no ground is drawn over.
var sunk: Array[Vector2i] = []
var risen: Array[Vector2i] = []
var sunk_deep: bool = false

# The terrain the beach is drawn as.
var _beach: DataEnums.Terrain = DataEnums.Terrain.BEACH
var _still: Dictionary[Vector2i, bool] = {}
# The island's ground as it was drawn, and where nothing grows on it and nothing tall does.
var _root: GridTerrain = null
var _clearings: Array[Dictionary] = []
# The paint this one follows, let go when the work is done.
var _after: TerrainPaint = null

static var _kept: Dictionary[StringName, TerrainPaint] = {}
static var _kept_lock: Mutex = Mutex.new()
# Held from `warm`: a `load` on a worker thread, even of a loaded resource, leaks an object each time.
static var _shelters: ShelterArtData = null


## The paint to work out for `ground` of `layout` read as `built` (either null for a bare grid, seeded
## by `bare_key`). Reads the art data and the catalog, so call it on the main thread, or on a worker
## whose `catalog` is its own after `warm`. `after`: the paint of this ground before its last change.
static func of(ground: GridTerrain, layout: IslandLayoutData, built: IslandLayout, bare_key: StringName = &"", after: TerrainPaint = null, catalog: ContentCatalog = null) -> TerrainPaint:
	warm()
	var paint := TerrainPaint.new()
	paint.grid = GridTerrain.new()
	paint.grid.cells = ground.cells.duplicate()
	paint.grid.default_terrain = ground.default_terrain
	paint.grid.shaded = ground.shaded.duplicate()
	if built != null:
		paint.size = built.size
		paint.pools = built.tide_pools.duplicate()
		paint.rock_pools = paint.pools.filter(by_rock.bind(built.terrain))
		paint.palms = built.palms.duplicate()
		paint.spots = [built.workbench]
	else:
		paint.size = _extent(ground)
	paint.art_key = IslandSource.art_key(layout) if layout != null else bare_key
	var layout_name: StringName = layout.id if layout != null else bare_key
	var chain_name: StringName = IslandSource.source_id(layout) if layout != null else bare_key
	paint.sheltered = _shelters.hut_shade_for(layout_name, chain_name, ChainVariants.variant_id(layout))
	paint._beach = beach_look(chain_name, catalog)
	if after != null and after.work_usec > 0 and paint._follows(after):
		paint._after = after
		paint.after_id = after.get_instance_id()
	elif built != null:
		# IslandLayout.terrain is never written once built (the tide turns its own copy).
		paint._root = built.terrain
		paint._clearings = GrowthRule.clearings(built, catalog)
	return paint


## Loads the art data `work` reads, which its first reader would load otherwise. Main thread.
static func warm() -> void:
	TerrainArt.data()
	if _shelters == null:
		_shelters = ShelterArtData.standard()


## la-piedra: the terrain an island of `chain_id` draws its beach as (the rocky key's shingle).
static func beach_look(chain_id: StringName, catalog: ContentCatalog = null) -> DataEnums.Terrain:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var chain := content.get_entry(&"chains", chain_id) as ChainData if content != null else null
	return chain.beach_look if chain != null else DataEnums.Terrain.BEACH


## The grid an island of `chain_id` is drawn from: `source` itself, or a copy whose beach is the chain's
## `beach_look`. The grid the bodies walk on is never changed.
static func drawn_grid(source: GridTerrain, chain_id: StringName) -> GridTerrain:
	var look: DataEnums.Terrain = beach_look(chain_id)
	if look == DataEnums.Terrain.BEACH:
		return source
	var drawn := GridTerrain.new()
	drawn.cells = source.cells.duplicate()
	drawn.default_terrain = source.default_terrain
	drawn.shaded = source.shaded
	drawn.structure_shade = source.structure_shade
	_draw_beach_as(drawn, look)
	return drawn


## Works the paint out, on any thread, once.
func work() -> void:
	var started: int = Time.get_ticks_usec()
	_draw_beach_as(grid, _beach)
	var dirty: Dictionary[Vector2i, bool] = {}
	if _after != null:
		growth = _after.growth
		dirty = _reached(_after)
		if dirty.is_empty():
			_take(_after)
	elif _root != null:
		growth = GrowthRule.pieces(art_key, _root, TerrainArt.data().growth, _clearings[0], _clearings[1])
		_root = null
		_clearings = []
	if _after == null or not dirty.is_empty():
		_work_land(dirty)
		_work_shore(dirty)
		_work_decals(dirty)
		_work_sea(dirty)
	_after = null
	work_usec = maxi(Time.get_ticks_usec() - started, 1)


## Whether `other` was worked out from the same ground, so either can be drawn for the other.
func same_ground(other: TerrainPaint) -> bool:
	return _follows(other) and _beach == other._beach and _source_equal(other)


## Keeps `paint` (worked out ahead for an island the party may land on) until it is asked for. Any thread.
static func keep(paint: TerrainPaint) -> void:
	_kept_lock.lock()
	_kept.erase(paint.art_key)
	_kept[paint.art_key] = paint
	while _kept.size() > KEPT:
		_kept.erase(_kept.keys()[0])
	_kept_lock.unlock()


## The paint kept for the ground of `wanted`, or null.
static func kept_for(wanted: TerrainPaint) -> TerrainPaint:
	_kept_lock.lock()
	var found: TerrainPaint = _kept.get(wanted.art_key)
	_kept_lock.unlock()
	return found if found != null and wanted.same_ground(found) else null


# The drawn cells are the same: `other` has had its beach drawn, this one may not have.
func _source_equal(other: TerrainPaint) -> bool:
	if work_usec > 0 or _beach == DataEnums.Terrain.BEACH:
		return grid.default_terrain == other.grid.default_terrain and grid.cells == other.grid.cells
	if grid.cells.size() != other.grid.cells.size():
		return false
	if other.grid.default_terrain != (_beach if grid.default_terrain == DataEnums.Terrain.BEACH else grid.default_terrain):
		return false
	for cell: Vector2i in grid.cells:
		var kind: DataEnums.Terrain = grid.cells[cell]
		if other.grid.cells.get(cell, -1) != (_beach if kind == DataEnums.Terrain.BEACH else kind):
			return false
	return true


# Whether only the terrain of cells can differ between the two.
func _follows(other: TerrainPaint) -> bool:
	return other.art_key == art_key and other.size == size and other.sheltered == sheltered \
			and other.grid.cells.size() == grid.cells.size() and other.pools == pools and other.palms == palms \
			and other.spots == spots and other.grid.shaded == grid.shaded


static func _draw_beach_as(drawn: GridTerrain, look: DataEnums.Terrain) -> void:
	if look == DataEnums.Terrain.BEACH:
		return
	if drawn.default_terrain == DataEnums.Terrain.BEACH:
		drawn.default_terrain = look
	for cell: Vector2i in drawn.cells:
		if drawn.cells[cell] == DataEnums.Terrain.BEACH:
			drawn.cells[cell] = look


# Every cell a change since `before` can reach.
func _reached(before: TerrainPaint) -> Dictionary[Vector2i, bool]:
	var found: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in grid.cells:
		var was: int = before.grid.cells.get(cell, -1)
		if was != grid.cells[cell]:
			_grow(cell, REACH, found)
			if was >= 0 and TerrainQuery.under_deck(was):
				# A plate that gave way is no tide.
				continue
			var wet: bool = TerrainQuery.is_water(grid.cells[cell])
			if wet and was >= 0 and not TerrainQuery.is_water(was):
				sunk.append(cell)
				sunk_deep = sunk_deep or grid.cells[cell] == DataEnums.Terrain.DEEP
			elif not wet and TerrainQuery.is_water(was) and was != DataEnums.Terrain.DEEP:
				# (The cave's chamber comes out of the deep on its own, with no sea beside it.)
				risen.append(cell)
	return found


static func _grow(cell: Vector2i, by: int, into: Dictionary[Vector2i, bool]) -> void:
	for y: int in range(-by, by + 1):
		for x: int in range(-by, by + 1):
			into[cell + Vector2i(x, y)] = true


# Nothing changed: this paint is the one before.
func _take(before: TerrainPaint) -> void:
	tiles = before.tiles
	_still = before._still
	depth_bytes = before.depth_bytes
	pond_cells = before.pond_cells
	sea_channels = before.sea_channels
	shore_channels = before.shore_channels
	phase_bytes = before.phase_bytes
	for layer: StringName in tiles:
		changed[layer] = []


# The tiles of `layer` to start from: a copy of those of the paint before, or none.
func _begin(layer: StringName) -> Dictionary:
	changed[layer] = []
	tiles[layer] = _after.tiles[layer].duplicate() if _after != null else {}
	return tiles[layer]


func _put(layer: StringName, cell: Vector2i, tile: Vector3i) -> void:
	var into: Dictionary = tiles[layer]
	if into.get(cell) != tile:
		into[cell] = tile
		changed[layer].append(cell)


func _clear(layer: StringName, cell: Vector2i) -> void:
	if tiles[layer].erase(cell):
		changed[layer].append(cell)


static func _packed(tile: Dictionary) -> Vector3i:
	var atlas: Vector2i = tile[&"atlas"]
	return Vector3i(tile[&"source"], atlas.x, atlas.y)


func _work_land(dirty: Dictionary[Vector2i, bool]) -> void:
	for layer: StringName in LAND_LAYERS:
		_begin(layer)
		if _after == null:
			for cell: Vector2i in TerrainArt.layer_cells(layer, grid, pools, palms):
				_put(layer, cell, _packed(TerrainArt.tile(layer, cell, art_key, grid, pools, palms)))
			continue
		for cell: Vector2i in dirty:
			if not grid.cells.has(cell) and not (layer == TerrainArt.SAND and pools.has(cell)):
				continue
			var tile: Dictionary = TerrainArt.tile(layer, cell, art_key, grid, pools, palms)
			if tile.is_empty():
				_clear(layer, cell)
			else:
				_put(layer, cell, _packed(tile))


# The foam, and each shore cell's phase. Whether water lies still is a body's matter, not a cell's, so
# a change far away can still or free it: the cells beside water that turned are worked out again too.
func _work_shore(dirty: Dictionary[Vector2i, bool]) -> void:
	_still = ShoreRule.still_water(grid, pools)
	_begin(SHORE)
	if _after == null:
		for cell: Vector2i in ShoreRule.shore_cells(grid, pools):
			_put(SHORE, cell, _packed(ShoreRule.foam_tile(cell, grid, pools, _still)))
	else:
		var again: Dictionary[Vector2i, bool] = dirty.duplicate()
		for cell: Vector2i in _still:
			if not _after._still.has(cell):
				_grow(cell, 1, again)
		for cell: Vector2i in _after._still:
			if not _still.has(cell):
				_grow(cell, 1, again)
		for cell: Vector2i in again:
			if not grid.cells.has(cell) and not pools.has(cell):
				continue
			var tile: Dictionary = ShoreRule.foam_tile(cell, grid, pools, _still)
			if tile.is_empty():
				_clear(SHORE, cell)
			else:
				_put(SHORE, cell, _packed(tile))
	var shore: Array[Vector2i] = []
	shore.assign(tiles[SHORE].keys())
	phase_bytes = SeaMask.phase_bytes(art_key, size, grid, pools, shore)


# Tide pools, then the shade of shaded cells as a corner set, then a crown shade under each palm,
# a foot shade under the workbench and a crown shade under each tree whose cell holds no decal yet, then the pebbles. The raft and its site cast
# their own WIDE drop shadow from their look (art-terrain-polish D3), so no decal lies under them.
# Only the pebbles read the terrain, so only they follow a change.
func _work_decals(dirty: Dictionary[Vector2i, bool]) -> void:
	var into: Dictionary = _begin(DECALS)
	if _after != null:
		for cell: Vector2i in dirty:
			var had: Variant = into.get(cell)
			if had != null and (had as Vector3i).x != PEBBLE_SOURCE:
				continue
			var side: Vector2i = _pebble_side(cell, grid, pools) if grid.cells.has(cell) else Vector2i(-1, -1)
			if side.x >= 0 and has_pebbles(art_key, cell):
				_put(DECALS, cell, Vector3i(PEBBLE_SOURCE, side.x, side.y))
			else:
				_clear(DECALS, cell)
		return
	for pool: Vector2i in pools:
		_put(DECALS, pool, Vector3i(POOL_SOURCE, int(rock_pools.has(pool)), 0))
	for cell: Vector2i in grid.shaded:
		if not pools.has(cell):
			if sheltered:
				var hut: Vector2i = hut_shade_tile(cell, grid)
				_put(DECALS, cell, Vector3i(SHADE_SOURCE, hut.x, hut.y))
				continue
			var mask: int = shade_mask(cell, grid)
			@warning_ignore("integer_division")
			_put(DECALS, cell, Vector3i(SHADE_SOURCE, mask % TerrainArt.COLUMNS, mask / TerrainArt.COLUMNS))
	for foot: Vector2i in palms + spots:
		if foot.x >= 0 and not into.has(foot):
			var shade: Vector2i = CROWN_SHADE if palms.has(foot) else FOOT_SHADE
			_put(DECALS, foot, Vector3i(SHADE_SOURCE, shade.x, shade.y))
	for foot: Vector2i in growth:
		if growth[foot].z > 0 and not into.has(foot):
			_put(DECALS, foot, Vector3i(SHADE_SOURCE, CROWN_SHADE.x, CROWN_SHADE.y))
	for cell: Vector2i in grid.cells:
		var side: Vector2i = _pebble_side(cell, grid, pools)
		if side.x >= 0 and has_pebbles(art_key, cell) and not into.has(cell):
			_put(DECALS, cell, Vector3i(PEBBLE_SOURCE, side.x, side.y))


func _work_sea(dirty: Dictionary[Vector2i, bool]) -> void:
	pond_cells = SeaMask.pond_cells(grid)
	if _after == null or pond_cells != _after.pond_cells:
		depth_bytes = SeaMask.depth_bytes(size, grid, pond_cells)
	else:
		depth_bytes = _after.depth_bytes.duplicate()
		for cell: Vector2i in dirty:
			if cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y:
				depth_bytes[cell.y * size.x + cell.x] = SeaMask.step_at(cell, grid, pond_cells)
	var land: Array[Vector2i] = []
	for cell: Vector2i in grid.cells:
		if TerrainArt.depth_step(grid.cells[cell]) < 0:
			land.append(cell)
	shore_channels = SeaMask.shore_channels(depth_bytes, size, land)
	if _after != null:
		if depth_bytes == _after.depth_bytes:
			sea_channels = _after.sea_channels
			return
	sea_channels = SeaMask.soft_channels(depth_bytes, size, float(IslandLayout.TILE))


## Whether a tide pool lies against rock: a ring of stones is its rim there, and a wet lip of sand on a beach.
static func by_rock(pool: Vector2i, terrain: GridTerrain) -> bool:
	for step: Vector2i in TerrainArt.LINK_SIDES.values():
		if terrain.terrain_at(pool + step) == DataEnums.Terrain.ROCK:
			return true
	return false


## Whether a cell on a straight rock seam carries pebbles, by its hash.
static func has_pebbles(key: StringName, cell: Vector2i) -> bool:
	return (TerrainArt.cell_hash(key, cell) >> 3) & 1 == 0


# The pebble tile for a rock cell on a straight inland seam (its sand whole, its own plain mask
# one straight edge): the one that sits in the sand strip the seam leaves; (-1, -1) otherwise, and
# where a vein of the rock runs out across that strip (el-hilo-de-arena).
static func _pebble_side(cell: Vector2i, terrain: GridTerrain, tide_pools: Array[Vector2i]) -> Vector2i:
	if terrain.terrain_at(cell) != DataEnums.Terrain.ROCK:
		return Vector2i(-1, -1)
	if TerrainArt.corner_mask(TerrainArt.SAND, cell, terrain, tide_pools) != TerrainArt.FULL:
		return Vector2i(-1, -1)
	var own: int = TerrainArt.corner_mask(TerrainArt.PLAIN, cell, terrain, tide_pools)
	if TerrainArt.links(TerrainArt.PLAIN, cell, own, terrain, tide_pools) != 0:
		return Vector2i(-1, -1)
	return PEBBLE_SIDE.get(own, Vector2i(-1, -1))


## The hut-shade tile of the shaded cell `cell` under a shelter (art-prop-polish D5): the band of its
## depth from the hut's north edge, and the corner mask counting the cell north of any shaded cell
## as shaded, so the shade is whole up to the roof line instead of fading at the posts.
static func hut_shade_tile(cell: Vector2i, terrain: GridTerrain) -> Vector2i:
	var depth: int = 0
	while terrain.shaded.has(cell - Vector2i(0, depth + 1)):
		depth += 1
	var mask: int = 0
	for corner: int in TerrainArt.CORNER_CELLS:
		var whole: bool = true
		for offset: Vector2i in TerrainArt.CORNER_CELLS[corner]:
			var near: Vector2i = cell + offset
			whole = whole and (terrain.shaded.has(near) or terrain.shaded.has(near + Vector2i.DOWN))
		if whole:
			mask |= corner
	@warning_ignore("integer_division")
	return Vector2i(mask % TerrainArt.COLUMNS, HUT_SHADE_ROW + mini(depth, HUT_SHADE_BANDS - 1) * TerrainArt.COLUMNS + mask / TerrainArt.COLUMNS)


## A corner of a shaded cell counts when the four cells round it are shaded (design.md K39).
static func shade_mask(cell: Vector2i, terrain: GridTerrain) -> int:
	var mask: int = 0
	for corner: int in TerrainArt.CORNER_CELLS:
		var whole: bool = true
		for offset: Vector2i in TerrainArt.CORNER_CELLS[corner]:
			whole = whole and terrain.shaded.has(cell + offset)
		if whole:
			mask |= corner
	return mask


# Columns and rows of a grid with no layout: one past its largest cell.
static func _extent(terrain: GridTerrain) -> Vector2i:
	var found := Vector2i.ONE
	for cell: Vector2i in terrain.cells:
		found = Vector2i(maxi(found.x, cell.x + 1), maxi(found.y, cell.y + 1))
	return found

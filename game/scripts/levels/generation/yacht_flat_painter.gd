class_name YachtFlatPainter
extends RefCounted
## los-yates design D2: the YACHT_FLAT painter. The shipwreck reef's own land, shore and scrub
## (ReefRingPainter.paint), then one wide flat of shallows off its long north or south coast, well away
## from the lee beach the party lands on, and six berths drawn on it: the cells the yachts lie on
## (`sites` in what it returns, which PoiPlacer's BERTH placement reads). Only deep water becomes
## shallows, so the land, its count and every distance to water are the reef painter's. Integer maths
## only: no trigonometry, no float decisions.

const T := DataEnums.Terrain
## The yachts a flat holds.
const BERTHS: int = 6
## The flat's middle lies this many cells (Chebyshev) from the nearest land, straight off the coast.
const MIDDLE_FROM_LAND: int = 8
## The flat reaches this many columns each side of its middle.
const FLAT_HALF: int = 18
## The flat reaches this many cells from the land; past TAPER_FROM columns from its middle, one less a
## column, so it ends in a rounded lobe and not a straight edge.
const FLAT_FROM_LAND: int = 13
const TAPER_FROM: int = 11
## The flat and its berths keep within this many rows of its middle, so near the key's tip they never
## go round it to the other coast.
const FLAT_ROWS: int = 14
const BERTH_ROWS: int = 10
## A berth lies this far from the land (cells): past the reef's own ring of shallows (5), so a yacht is
## always out on the flat, and never at its outer edge.
const BERTH_FROM_LAND: Vector2i = Vector2i(6, 10)
## The first berth drawn lies at BERTH_FROM_LAND.x, so one yacht can always be read from dry ground.
## A berth lies within this many columns of the middle (and BERTH_ROWS rows).
const BERTH_HALF: int = 14
## Two berths lie at least this many tiles apart (straight line).
const BERTH_APART: int = 6
## Times the six berths are drawn again, from nothing, before the attempt fails.
const BERTH_ROUNDS: int = 12
## The flat's middle lies at least this many columns from the middle of the lee beach.
const LEE_CLEAR: int = 28
## Nothing of the flat lies nearer the grid's edge than this.
const EDGE_TILES: int = 4


## Paints one attempt: what ReefRingPainter.paint returns, with the flat's cells turned from deep water
## to shallows and `sites`, the six berths in the order drawn. With a failure (a spine cut too short, no
## coast to lay the flat off, no room for six berths) nothing is painted.
static func paint(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator) -> Dictionary:
	var painted: Dictionary = ReefRingPainter.paint(chain, land_rng, bands_rng)
	var failures: PackedStringArray = painted["failures"]
	if not failures.is_empty():
		return painted
	var grid: IslandGrid = painted["grid"]
	var terrain: PackedInt32Array = painted["terrain"]
	var land := grid.filled(0)
	for i: int in terrain.size():
		land[i] = 0 if TerrainQuery.is_water(terrain[i] as DataEnums.Terrain) else 1
	var to_land: PackedInt32Array = grid.chebyshev_from(land)
	var middle: Vector2i = _middle(grid, land, to_land, lee_middle(chain, grid, terrain, painted["lee_coast"]), land_rng)
	if middle.x < 0:
		failures.append("flat: no long coast %d columns from the lee beach" % LEE_CLEAR)
		return _failed(painted, failures)
	var flat: PackedInt32Array = flat_cells(grid, land, to_land, middle)
	var sites: Array[Vector2i] = _berths(grid, flat, to_land, middle, land_rng)
	if sites.size() < BERTHS:
		failures.append("flat: no room for %d yachts" % BERTHS)
		return _failed(painted, failures)
	for i: int in flat.size():
		if flat[i] != 0 and terrain[i] == T.DEEP:
			terrain[i] = T.SHALLOWS
	painted["sites"] = sites
	return painted


## The middle of the lee beach: the whole mean of the lee coast's cells on the chain's landing terrain
## (where PoiPlacer looks for the landing), or (-1, -1) with none.
static func lee_middle(chain: ChainData, grid: IslandGrid, terrain: PackedInt32Array, lee_coast: PackedInt32Array) -> Vector2i:
	var total := Vector2i.ZERO
	var count: int = 0
	for i: int in terrain.size():
		if lee_coast[i] != 0 and terrain[i] == chain.landing_terrain:
			total += grid.cell_of(i)
			count += 1
	return total / count if count > 0 else Vector2i(-1, -1)


## The flat round `middle`: the water joined to it (4 ways) within FLAT_HALF columns, no farther from
## the land than its column allows and clear of the grid's edge: 1 on those cells.
static func flat_cells(grid: IslandGrid, land: PackedInt32Array, to_land: PackedInt32Array, middle: Vector2i) -> PackedInt32Array:
	var flat := grid.filled(0)
	if not grid.has(middle):
		return flat
	var queue := PackedInt32Array([grid.index_of(middle)])
	flat[queue[0]] = 1
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = grid.cell_of(queue[head])
		head += 1
		for step: Vector2i in IslandGrid.ORTHOGONAL:
			var next: Vector2i = cell + step
			if not _off_the_edge(grid, next):
				continue
			var j: int = grid.index_of(next)
			var out: int = absi(next.x - middle.x)
			if flat[j] != 0 or land[j] != 0 or out > FLAT_HALF or absi(next.y - middle.y) > FLAT_ROWS or to_land[j] > FLAT_FROM_LAND - maxi(0, out - TAPER_FROM):
				continue
			flat[j] = 1
			queue.append(j)
	return flat


static func _off_the_edge(grid: IslandGrid, cell: Vector2i) -> bool:
	return cell.x >= EDGE_TILES and cell.y >= EDGE_TILES and cell.x < grid.width - EDGE_TILES and cell.y < grid.height - EDGE_TILES


# One draw of the land dice among the cells MIDDLE_FROM_LAND from the land with that land straight north
# or south of them, far enough from the lee beach and from the grid's edge for the flat to lie round
# them. (-1, -1) when there is none.
static func _middle(grid: IslandGrid, land: PackedInt32Array, to_land: PackedInt32Array, lee: Vector2i, rng: RandomNumberGenerator) -> Vector2i:
	var found: Array[Vector2i] = []
	if lee.x < 0:
		return Vector2i(-1, -1)
	var past: int = FLAT_FROM_LAND - MIDDLE_FROM_LAND
	for i: int in to_land.size():
		if to_land[i] != MIDDLE_FROM_LAND:
			continue
		var cell: Vector2i = grid.cell_of(i)
		if absi(cell.x - lee.x) < LEE_CLEAR or cell.x < EDGE_TILES + BERTH_HALF or cell.x >= grid.width - EDGE_TILES - BERTH_HALF:
			continue
		for way: Vector2i in [Vector2i.UP, Vector2i.DOWN]:
			var shore: Vector2i = cell + way * MIDDLE_FROM_LAND
			var out: Vector2i = cell - way * past
			if grid.has(shore) and land[grid.index_of(shore)] != 0 and _off_the_edge(grid, out):
				found.append(cell)
				break
	if found.is_empty():
		return Vector2i(-1, -1)
	return found[rng.randi_range(0, found.size() - 1)]


# The six berths: cells of the flat BERTH_FROM_LAND from the land and within BERTH_HALF columns of the
# middle, drawn one at a time, each BERTH_APART from those before it. A round that jams before the
# sixth starts again; fewer than six after BERTH_ROUNDS means no room.
static func _berths(grid: IslandGrid, flat: PackedInt32Array, to_land: PackedInt32Array, middle: Vector2i, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var room: Array[Vector2i] = []
	for i: int in flat.size():
		if flat[i] == 0 or to_land[i] < BERTH_FROM_LAND.x or to_land[i] > BERTH_FROM_LAND.y:
			continue
		var off: Vector2i = (grid.cell_of(i) - middle).abs()
		if off.x <= BERTH_HALF and off.y <= BERTH_ROWS:
			room.append(grid.cell_of(i))
	var near: Array[Vector2i] = room.filter(func(cell: Vector2i) -> bool: return to_land[grid.index_of(cell)] == BERTH_FROM_LAND.x)
	var picked: Array[Vector2i] = []
	if near.is_empty():
		return picked
	for attempt: int in BERTH_ROUNDS:
		picked = []
		var pool: Array[Vector2i] = room.duplicate()
		while picked.size() < BERTHS and not pool.is_empty():
			var from: Array[Vector2i] = near if picked.is_empty() else pool
			var cell: Vector2i = from[rng.randi_range(0, from.size() - 1)]
			picked.append(cell)
			pool = pool.filter(func(other: Vector2i) -> bool: return (other - cell).length_squared() >= BERTH_APART * BERTH_APART)
		if picked.size() == BERTHS:
			return picked
	return picked


# What an attempt that failed after the reef's painting returns: nothing painted.
static func _failed(painted: Dictionary, failures: PackedStringArray) -> Dictionary:
	return {
		"terrain": PackedInt32Array(), "grid": painted["grid"], "land_target": 0, "land_count": 0, "shore_width": 0,
		"spine_tiles": painted["spine_tiles"], "rolled_tiles": painted["rolled_tiles"], "to_water": PackedInt32Array(),
		"lee_coast": PackedInt32Array(), "failures": failures,
	}

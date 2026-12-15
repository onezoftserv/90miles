class_name BlueHolePainter
extends RefCounted
## el-hoyo-azul design D2: the BLUE_HOLE painter. The reef's own land, shore and scrub
## (ReefRingPainter.paint, its rank cut taking HOLE_CELLS more land), then one round hole cut where
## the land is widest: a disc of deep water, a ring of brackish water one cell wide round it (the
## rain lens on the salt, the only brackish water on the reef) and a rim of limestone rock on the
## land round the ring. The land count after the cut is what the rank cut aimed at, the hole joins
## no other water and never cuts the island in two. Integer maths only: no trigonometry, no float
## decisions.

const T := DataEnums.Terrain
## The hole's middle lies at least this many cells (Chebyshev) from the sea. The ring reaches 4 cells
## from the middle and the rim 5, so at least one more land cell stands between the rim and the shore
## on every side.
const HOLE_FROM_SEA: int = 7
## A cell is in the deep disc when its squared distance to the middle is at most this: 37 cells, 3
## across from the middle each way.
const DISC_SQUARED: int = 12
## The disc's cells and the ring's: the land the rank cut takes on top of the reef's, so the land
## left after the cut is the reef's target. hole_cells() counts them from the rule; a test keeps the
## two equal.
const HOLE_CELLS: int = 69


## Paints one attempt: what ReefRingPainter.paint returns, with the hole cut and `land_count` and
## `to_water` measured again. With a failure (a spine cut too short, no land HOLE_FROM_SEA cells from
## the sea) nothing is painted.
static func paint(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator) -> Dictionary:
	var painted: Dictionary = ReefRingPainter.paint(chain, land_rng, bands_rng, HOLE_CELLS)
	var failures: PackedStringArray = painted["failures"]
	if not failures.is_empty():
		return painted
	var grid: IslandGrid = painted["grid"]
	var middle: Vector2i = _middle(grid, painted["to_water"], land_rng)
	if middle.x < 0:
		failures.append("hole: no land %d cells from the sea" % HOLE_FROM_SEA)
		return _failed(painted, failures)
	var terrain: PackedInt32Array = painted["terrain"]
	cut(grid, terrain, middle)
	var land := grid.filled(0)
	var water := grid.filled(0)
	var land_count: int = 0
	for i: int in terrain.size():
		if TerrainQuery.is_water(terrain[i] as DataEnums.Terrain):
			water[i] = 1
		else:
			land[i] = 1
			land_count += 1
	painted["land_count"] = land_count
	painted["to_water"] = grid.chebyshev_from(water)
	return painted


## Cuts the hole round `middle` into `terrain`: deep water on the disc, brackish water on the cells
## beside it (8 ways), limestone rock on the land beside those. Returns {disc, ring, rim}: the cells
## of each, in reading order.
static func cut(grid: IslandGrid, terrain: PackedInt32Array, middle: Vector2i) -> Dictionary:
	var disc: Array[Vector2i] = []
	var ring: Array[Vector2i] = []
	var rim: Array[Vector2i] = []
	var part := grid.filled(0)
	var reach: int = disc_reach()
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var cell := middle + Vector2i(dx, dy)
			if dx * dx + dy * dy <= DISC_SQUARED and grid.has(cell):
				part[grid.index_of(cell)] = 1
	# Reading order over the hole's square, so the lists (and a test's counts) never depend on the
	# order the disc was walked in.
	for dy: int in range(-reach - 2, reach + 3):
		for dx: int in range(-reach - 2, reach + 3):
			var cell := middle + Vector2i(dx, dy)
			if not grid.has(cell):
				continue
			var i: int = grid.index_of(cell)
			if part[i] == 1:
				disc.append(cell)
			elif _beside(grid, part, cell, 1):
				ring.append(cell)
	for cell: Vector2i in ring:
		part[grid.index_of(cell)] = 2
	for dy: int in range(-reach - 2, reach + 3):
		for dx: int in range(-reach - 2, reach + 3):
			var cell := middle + Vector2i(dx, dy)
			if not grid.has(cell):
				continue
			var i: int = grid.index_of(cell)
			if part[i] == 0 and not TerrainQuery.is_water(terrain[i] as DataEnums.Terrain) and _beside(grid, part, cell, 2):
				rim.append(cell)
	for cell: Vector2i in disc:
		terrain[grid.index_of(cell)] = T.DEEP
	for cell: Vector2i in ring:
		terrain[grid.index_of(cell)] = T.BRACKISH
	for cell: Vector2i in rim:
		terrain[grid.index_of(cell)] = T.ROCK
	return {"disc": disc, "ring": ring, "rim": rim}


## How far the disc reaches from its middle along a row: the largest whole r with r * r at most
## DISC_SQUARED.
static func disc_reach() -> int:
	var reach: int = 0
	while (reach + 1) * (reach + 1) <= DISC_SQUARED:
		reach += 1
	return reach


## The disc's and the ring's cells, counted from the rule on an open grid: what the rank cut adds.
static func hole_cells() -> int:
	var side: int = 2 * disc_reach() + 5
	var grid := IslandGrid.new(side, side)
	var terrain := grid.filled(T.SCRUB)
	var parts: Dictionary = cut(grid, terrain, Vector2i(side / 2, side / 2))
	return (parts["disc"] as Array).size() + (parts["ring"] as Array).size()


# The land cell farthest from the sea, at least HOLE_FROM_SEA from it; on a tie, one draw of the land
# dice among the tied cells in reading order. (-1, -1) when no land lies that far in.
static func _middle(grid: IslandGrid, to_water: PackedInt32Array, rng: RandomNumberGenerator) -> Vector2i:
	var best: int = 0
	for value: int in to_water:
		best = maxi(best, value)
	if best < HOLE_FROM_SEA:
		return Vector2i(-1, -1)
	var tied: Array[Vector2i] = []
	for i: int in to_water.size():
		if to_water[i] == best:
			tied.append(grid.cell_of(i))
	return tied[rng.randi_range(0, tied.size() - 1)]


# Whether one of `cell`'s eight neighbours is marked `value` in `part`.
static func _beside(grid: IslandGrid, part: PackedInt32Array, cell: Vector2i, value: int) -> bool:
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var next := cell + Vector2i(dx, dy)
			if grid.has(next) and part[grid.index_of(next)] == value:
				return true
	return false


# What an attempt that failed after the reef's painting returns: nothing painted.
static func _failed(painted: Dictionary, failures: PackedStringArray) -> Dictionary:
	return {
		"terrain": PackedInt32Array(), "grid": painted["grid"], "land_target": 0, "land_count": 0, "shore_width": 0,
		"spine_tiles": painted["spine_tiles"], "rolled_tiles": painted["rolled_tiles"], "to_water": PackedInt32Array(),
		"lee_coast": PackedInt32Array(), "failures": failures,
	}

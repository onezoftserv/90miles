class_name RiverMouthPainter
extends RefCounted
## la-desembocadura design D2: the RIVER_MOUTH painter. The mangrove painter's land, spit, beach,
## roots, hammock and ponds (MangroveMazePainter.lay_ground and .finish), with one river of brackish
## water in place of the channels: from a mouth on the half of the mangrove coast farthest from the
## lee, it walks toward the hammock and stops short of its ring, its line and width drifting as
## DCSS's `_build_river` drifts them; after its mouth it keeps RIVER_FROM_SEA cells from the sea, so
## it never opens a second mouth and never cuts the island in two. The ponds dig what the budget
## leaves, in shallow water, as on the maze. Integer maths only: no trigonometry, no float decisions.

const T := DataEnums.Terrain
## The share of the land target (percent) the rank cut adds: what the river and the ponds carve back.
const WATER_BUDGET_PERCENT: int = 12
## The river's width across its walk after the mouth (x = narrowest, y = widest).
const RIVER_WIDTH: Vector2i = Vector2i(2, 4)
## The mouth's width, for its first MOUTH_STEPS steps.
const MOUTH_WIDTH: int = 4
const MOUTH_STEPS: int = 3
## The most steps the river walks.
const RIVER_STEPS: int = 48
## The river steps sideways on one step in this many (never twice the same way running).
const SIDESTEP_IN: int = 3
## After its mouth, a river cell lies at least this many cells from the sea.
const RIVER_FROM_SEA: int = 3
## Its head must come within this many cells (Chebyshev) of the hammock.
const HEAD_FROM_HAMMOCK: int = 6


## Paints one attempt: what MangroveMazePainter.paint returns, with `river` (1 on its cells) in place
## of `channels`. With a failure nothing is painted.
static func paint(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator) -> Dictionary:
	var ground: Dictionary = MangroveMazePainter.lay_ground(chain, land_rng, bands_rng, WATER_BUDGET_PERCENT)
	if ground.has("failed"):
		return ground["failed"]
	var grid: IslandGrid = ground["grid"]
	var land: PackedInt32Array = ground["land"]
	var river := grid.filled(0)
	var failures := PackedStringArray()
	var head: Vector2i = _cut_river(chain, grid, ground, river, land_rng)
	if head.x < 0:
		failures.append("river: no mouth on the mangrove coast")
		return MangroveMazePainter._failed(grid, ground["shaped"], failures)
	var from_hammock: int = grid.chebyshev_from(ground["hammock"])[grid.index_of(head)]
	if from_hammock > HEAD_FROM_HAMMOCK:
		failures.append("river: ends %d cells from the hammock, over %d" % [from_hammock, HEAD_FROM_HAMMOCK])
		return MangroveMazePainter._failed(grid, ground["shaped"], failures)
	var left: int = MangroveMazePainter._count(land) - int(ground["target"])
	if left < MangroveMazePainter.POND_MIN_CELLS:
		failures.append("river: leaves %d cells for the ponds, under %d" % [left, MangroveMazePainter.POND_MIN_CELLS])
		return MangroveMazePainter._failed(grid, ground["shaped"], failures)
	return MangroveMazePainter.finish(chain, ground, river, T.BRACKISH, "river")


# D2.1-2: draws the mouth and walks the river from it, cutting `river` (and taking its cells off the
# land and the carvable ground). Returns the head's cell, or (-1, -1) when there is no mouth.
static func _cut_river(chain: ChainData, grid: IslandGrid, ground: Dictionary, river: PackedInt32Array, rng: RandomNumberGenerator) -> Vector2i:
	var land: PackedInt32Array = ground["land"]
	var carvable: PackedInt32Array = ground["carvable"]
	var to_water: PackedInt32Array = ground["to_water"]
	var hammock: PackedInt32Array = ground["hammock"]
	var mouth: Vector2i = _mouth(chain, grid, land, carvable, to_water, rng)
	if mouth.x < 0:
		return mouth
	var goal: Vector2i = _nearest_cell(grid, hammock, mouth)
	var at: Vector2i = mouth
	var forward: Vector2i = _forward(goal - at)
	var width: int = MOUTH_WIDTH
	_cut_across(grid, land, carvable, river, to_water, at, forward, width, true)
	var last_side: int = 0
	for step: int in RIVER_STEPS:
		var to_goal: Vector2i = goal - at
		if maxi(absi(to_goal.x), absi(to_goal.y)) <= 1:
			break
		forward = _forward(to_goal)
		var side := Vector2i(absi(forward.y), absi(forward.x))
		var mouth_stretch: bool = step < MOUTH_STEPS - 1
		if mouth_stretch:
			width = MOUTH_WIDTH
		else:
			if rng.randi_range(0, 1) == 0:
				width += 1
			if rng.randi_range(0, 1) == 0:
				width -= 1
			width = clampi(width, RIVER_WIDTH.x, RIVER_WIDTH.y)
		var move: Vector2i = forward
		if rng.randi_range(0, SIDESTEP_IN - 1) == 0:
			last_side = -last_side if last_side != 0 else (1 if rng.randi_range(0, 1) == 0 else -1)
			move = side * last_side
		var next: Vector2i = at + move
		if not _may_cut(grid, carvable, to_water, next, mouth_stretch):
			next = at + forward
			if not _may_cut(grid, carvable, to_water, next, mouth_stretch):
				break
		at = next
		_cut_across(grid, land, carvable, river, to_water, at, forward, width, mouth_stretch)
	return at


# D2.1: of the carvable mangrove coast cells (land beside water that is not beach, spit or the
# hammock's ring), those in the half farthest from the lee may be the mouth; one is drawn. (-1, -1)
# when there are none.
static func _mouth(chain: ChainData, grid: IslandGrid, land: PackedInt32Array, carvable: PackedInt32Array, to_water: PackedInt32Array, rng: RandomNumberGenerator) -> Vector2i:
	var away := Vector2i(-signi(chain.lee_facing.x), -signi(chain.lee_facing.y))
	var coast: Array[int] = []
	for i: int in land.size():
		if land[i] != 0 and carvable[i] != 0 and to_water[i] == 1:
			coast.append(i)
	if coast.is_empty():
		return Vector2i(-1, -1)
	var scores: Array[int] = []
	for i: int in coast:
		var cell: Vector2i = grid.cell_of(i)
		scores.append(cell.x * away.x + cell.y * away.y)
	var sorted: Array[int] = scores.duplicate()
	sorted.sort()
	var cut: int = sorted[sorted.size() / 2]
	var far: Array[int] = []
	for k: int in coast.size():
		if scores[k] >= cut:
			far.append(coast[k])
	return grid.cell_of(far[rng.randi_range(0, far.size() - 1)])


# The cell of `mask` nearest `to` (Chebyshev, ties in reading order).
static func _nearest_cell(grid: IslandGrid, mask: PackedInt32Array, to: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d: int = IslandGrid.FAR
	for i: int in mask.size():
		if mask[i] == 0:
			continue
		var cell: Vector2i = grid.cell_of(i)
		var d: int = maxi(absi(cell.x - to.x), absi(cell.y - to.y))
		if d < best_d:
			best_d = d
			best = cell
	return best


# One step along the longer axis of `to_goal` (x on a tie).
static func _forward(to_goal: Vector2i) -> Vector2i:
	if absi(to_goal.x) >= absi(to_goal.y):
		return Vector2i(signi(to_goal.x), 0)
	return Vector2i(0, signi(to_goal.y))


# Whether the river may take `cell`: carvable ground, and after the mouth RIVER_FROM_SEA cells or
# more from the sea.
static func _may_cut(grid: IslandGrid, carvable: PackedInt32Array, to_water: PackedInt32Array, cell: Vector2i, mouth_stretch: bool) -> bool:
	if not grid.has(cell):
		return false
	var i: int = grid.index_of(cell)
	return carvable[i] != 0 and (mouth_stretch or to_water[i] >= RIVER_FROM_SEA)


# Cuts `width` cells across the walk at `at` (centred, the odd cell on the + side), each only where
# the river may take it.
static func _cut_across(grid: IslandGrid, land: PackedInt32Array, carvable: PackedInt32Array, river: PackedInt32Array, to_water: PackedInt32Array, at: Vector2i, forward: Vector2i, width: int, mouth_stretch: bool) -> void:
	var side := Vector2i(absi(forward.y), absi(forward.x))
	for k: int in range(-((width - 1) / 2), width / 2 + 1):
		var cell: Vector2i = at + side * k
		if not _may_cut(grid, carvable, to_water, cell, mouth_stretch):
			continue
		var i: int = grid.index_of(cell)
		land[i] = 0
		carvable[i] = 0
		river[i] = 1

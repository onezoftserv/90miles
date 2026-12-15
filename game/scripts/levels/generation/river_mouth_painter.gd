class_name RiverMouthPainter
extends RefCounted
## la-desembocadura design D2: the RIVER_MOUTH painter. The mangrove painter's land, spit, beach,
## roots, hammock and ponds (MangroveMazePainter.lay_ground and .finish), with one river of brackish
## water in place of the channels: from a mouth on the half of the mangrove coast farthest from the
## lee, it runs inland down a field of walking distances to the hammock's ring (counted over the
## ground it may take) and stops at the ring, its width drifting and its line stepping aside as DCSS's
## `_build_river` drifts them; after its mouth it keeps RIVER_FROM_SEA cells from the sea, so it never
## opens a second mouth and never cuts the island in two. The ponds dig what the budget
## leaves, in shallow water, as on the maze. Integer maths only: no trigonometry, no float decisions.

const T := DataEnums.Terrain
## The share of the land target (percent) the rank cut adds: what the river and the ponds carve back.
const WATER_BUDGET_PERCENT: int = 12
## The river's width across its walk after the mouth (x = narrowest, y = widest).
const RIVER_WIDTH: Vector2i = Vector2i(2, 4)
## The mouth's width, for its first MOUTH_STEPS steps.
const MOUTH_WIDTH: int = 4
const MOUTH_STEPS: int = 3
## The river's walk from its mouth's inner end to its head, in steps (x = shortest, y = longest): a
## mouth closer to the hammock than this is never drawn, so the river is a river and not a notch.
const RIVER_STEPS: Vector2i = Vector2i(12, 48)
## The river steps sideways on one step in this many (never twice the same way running).
const SIDESTEP_IN: int = 3
## After its mouth, a river cell lies at least this many cells from the sea.
const RIVER_FROM_SEA: int = 3
## Its head comes within this many cells (Chebyshev) of the hammock: the ring's edge
## (MangroveMazePainter.HAMMOCK_FROM_WATER) is where it stops.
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
		failures.append("river: no mouth on the far coast %d to %d steps from the hammock" % [RIVER_STEPS.x, RIVER_STEPS.y])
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


# D2.1-2: draws the mouth and runs the river from it, cutting `river` (and taking its cells off the
# land and the carvable ground). Returns the head's cell, or (-1, -1) when no mouth will do.
static func _cut_river(chain: ChainData, grid: IslandGrid, ground: Dictionary, river: PackedInt32Array, rng: RandomNumberGenerator) -> Vector2i:
	var land: PackedInt32Array = ground["land"]
	var carvable: PackedInt32Array = ground["carvable"]
	var to_water: PackedInt32Array = ground["to_water"]
	var inland: PackedInt32Array = _inland(grid, carvable, to_water)
	var to_head: PackedInt32Array = _steps_to_ring(grid, inland, grid.chebyshev_from(ground["hammock"]))
	var mouth: Dictionary = _mouth(chain, grid, land, carvable, to_water, to_head, rng)
	if mouth.is_empty():
		return Vector2i(-1, -1)
	# The mouth: MOUTH_WIDTH across, from the coast cell straight in to the first inland cell.
	var at: Vector2i = mouth["cell"]
	var inward: Vector2i = mouth["inward"]
	for k: int in MOUTH_STEPS:
		_cut_across(grid, land, carvable, river, at + inward * k, inward, MOUTH_WIDTH, carvable)
	at += inward * (MOUTH_STEPS - 1)
	# The walk: down the field to the ring, a step aside on one step in SIDESTEP_IN where the ground
	# allows it (never twice the same way running), the width drifting a cell either way.
	var width: int = MOUTH_WIDTH
	var forward: Vector2i = inward
	var last_side: int = 0
	# A step aside makes no way, so the walk may take twice its length before it gives up.
	for step: int in RIVER_STEPS.y * 2:
		var here: int = to_head[grid.index_of(at)]
		if here <= 0:
			break
		var next: Vector2i = _downhill(grid, to_head, at, forward)
		if next == at:
			break
		var move: Vector2i = next - at
		if rng.randi_range(0, SIDESTEP_IN - 1) == 0:
			last_side = -last_side if last_side != 0 else (1 if rng.randi_range(0, 1) == 0 else -1)
			var aside: Vector2i = at + Vector2i(absi(move.y), absi(move.x)) * last_side
			if grid.has(aside) and inland[grid.index_of(aside)] != 0 and to_head[grid.index_of(aside)] <= here:
				next = aside
				move = aside - at
		if rng.randi_range(0, 1) == 0:
			width += 1
		if rng.randi_range(0, 1) == 0:
			width -= 1
		width = clampi(width, RIVER_WIDTH.x, RIVER_WIDTH.y)
		at = next
		forward = move
		_cut_across(grid, land, carvable, river, at, forward, width, inland)
	_swallow_islets(grid, land, carvable, river, to_water)
	return at


# A bend or a step aside can leave a patch of roots ringed by the river, with no side on the sea's
# shallows: nobody could reach it without swimming, so the river takes it.
static func _swallow_islets(grid: IslandGrid, land: PackedInt32Array, carvable: PackedInt32Array, river: PackedInt32Array, to_water: PackedInt32Array) -> void:
	var group_of := grid.filled(-1)
	var groups: Array[PackedInt32Array] = []
	for i: int in land.size():
		if land[i] == 0 or group_of[i] >= 0:
			continue
		var members := PackedInt32Array([i])
		group_of[i] = groups.size()
		var head: int = 0
		while head < members.size():
			var cell: Vector2i = grid.cell_of(members[head])
			head += 1
			for step: Vector2i in IslandGrid.ORTHOGONAL:
				var next: Vector2i = cell + step
				if not grid.has(next):
					continue
				var j: int = grid.index_of(next)
				if land[j] != 0 and group_of[j] < 0:
					group_of[j] = groups.size()
					members.append(j)
		groups.append(members)
	var largest: int = 0
	for g: int in groups.size():
		if groups[g].size() > groups[largest].size():
			largest = g
	for g: int in groups.size():
		if g == largest or _on_the_sea(grid, groups[g], land, river, to_water):
			continue
		for i: int in groups[g]:
			land[i] = 0
			carvable[i] = 0
			river[i] = 1


# Whether a cell of `members` has a side on the sea (water before the river was cut).
static func _on_the_sea(grid: IslandGrid, members: PackedInt32Array, land: PackedInt32Array, river: PackedInt32Array, to_water: PackedInt32Array) -> bool:
	for i: int in members:
		if to_water[i] != 1:
			continue
		var cell: Vector2i = grid.cell_of(i)
		for step: Vector2i in IslandGrid.ORTHOGONAL:
			var next: Vector2i = cell + step
			if not grid.has(next):
				return true
			var j: int = grid.index_of(next)
			if land[j] == 0 and river[j] == 0:
				return true
	return false


# The ground the river may take after its mouth: carvable, RIVER_FROM_SEA or more cells from the sea.
static func _inland(grid: IslandGrid, carvable: PackedInt32Array, to_water: PackedInt32Array) -> PackedInt32Array:
	var inland := grid.filled(0)
	for i: int in carvable.size():
		if carvable[i] != 0 and to_water[i] >= RIVER_FROM_SEA:
			inland[i] = 1
	return inland


# Steps (4-neighbour, over `inland`) from each cell to the hammock's ring edge (the inland cells
# HAMMOCK_FROM_WATER from the hammock); IslandGrid.FAR off the inland ground or out of its reach.
static func _steps_to_ring(grid: IslandGrid, inland: PackedInt32Array, near_hammock: PackedInt32Array) -> PackedInt32Array:
	var steps := grid.filled(IslandGrid.FAR)
	var queue: Array[int] = []
	for i: int in inland.size():
		if inland[i] != 0 and near_hammock[i] <= MangroveMazePainter.HAMMOCK_FROM_WATER:
			steps[i] = 0
			queue.append(i)
	var head: int = 0
	while head < queue.size():
		var i: int = queue[head]
		head += 1
		var cell: Vector2i = grid.cell_of(i)
		for step: Vector2i in IslandGrid.ORTHOGONAL:
			var next: Vector2i = cell + step
			if not grid.has(next):
				continue
			var j: int = grid.index_of(next)
			if inland[j] == 0 or steps[j] <= steps[i] + 1:
				continue
			steps[j] = steps[i] + 1
			queue.append(j)
	return steps


# D2.1: of the carvable mangrove coast cells (land beside water that is not beach, spit or the
# hammock's ring), those in the half farthest from the lee whose straight way in (MOUTH_STEPS - 1
# carvable cells) reaches inland ground RIVER_STEPS.x to RIVER_STEPS.y steps from the ring; one is
# drawn, with its way in. Empty when there is none.
static func _mouth(chain: ChainData, grid: IslandGrid, land: PackedInt32Array, carvable: PackedInt32Array, to_water: PackedInt32Array, to_head: PackedInt32Array, rng: RandomNumberGenerator) -> Dictionary:
	var away := Vector2i(-signi(chain.lee_facing.x), -signi(chain.lee_facing.y))
	var coast: Array[int] = []
	for i: int in land.size():
		if land[i] != 0 and carvable[i] != 0 and to_water[i] == 1:
			coast.append(i)
	if coast.is_empty():
		return {}
	var scores: Array[int] = []
	for i: int in coast:
		var cell: Vector2i = grid.cell_of(i)
		scores.append(cell.x * away.x + cell.y * away.y)
	var sorted: Array[int] = scores.duplicate()
	sorted.sort()
	var cut: int = sorted[sorted.size() / 2]
	var ways: Array[Dictionary] = []
	for k: int in coast.size():
		if scores[k] < cut:
			continue
		var cell: Vector2i = grid.cell_of(coast[k])
		for inward: Vector2i in IslandGrid.ORTHOGONAL:
			var end: Vector2i = cell + inward * (MOUTH_STEPS - 1)
			if not grid.has(end):
				continue
			var steps: int = to_head[grid.index_of(end)]
			if steps < RIVER_STEPS.x or steps > RIVER_STEPS.y:
				continue
			var open: bool = true
			for j: int in range(1, MOUTH_STEPS - 1):
				open = open and carvable[grid.index_of(cell + inward * j)] != 0
			if open:
				ways.append({"cell": cell, "inward": inward})
	if ways.is_empty():
		return {}
	return ways[rng.randi_range(0, ways.size() - 1)]


# The 4-neighbour of `at` one step nearer the ring on `to_head`, `forward` first on a tie; `at` when
# none is nearer.
static func _downhill(grid: IslandGrid, to_head: PackedInt32Array, at: Vector2i, forward: Vector2i) -> Vector2i:
	var here: int = to_head[grid.index_of(at)]
	var best: Vector2i = at
	var best_steps: int = here
	var order: Array[Vector2i] = [forward]
	for step: Vector2i in IslandGrid.ORTHOGONAL:
		if step != forward:
			order.append(step)
	for step: Vector2i in order:
		var next: Vector2i = at + step
		if not grid.has(next):
			continue
		var steps: int = to_head[grid.index_of(next)]
		if steps < best_steps:
			best = next
			best_steps = steps
	return best


# Cuts `width` cells across the walk at `at` (centred, the odd cell on the + side), each only where
# `may` allows (the mouth: carvable ground; after it: the inland ground).
static func _cut_across(grid: IslandGrid, land: PackedInt32Array, carvable: PackedInt32Array, river: PackedInt32Array, at: Vector2i, forward: Vector2i, width: int, may: PackedInt32Array) -> void:
	var side := Vector2i(absi(forward.y), absi(forward.x))
	for k: int in range(-((width - 1) / 2), width / 2 + 1):
		var cell: Vector2i = at + side * k
		if not grid.has(cell):
			continue
		var i: int = grid.index_of(cell)
		if may[i] == 0:
			continue
		land[i] = 0
		carvable[i] = 0
		river[i] = 1

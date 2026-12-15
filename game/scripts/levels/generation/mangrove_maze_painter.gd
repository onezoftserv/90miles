class_name MangroveMazePainter
extends RefCounted
## el-manglar design D3: the MANGROVE_MAZE painter. The reef's land steps (ReefRingPainter.land_of)
## cut a tenth past the island's land target; a sand spit runs out from the lee coast; the lee shore
## is beach and all other land red mangrove; a patch field over the inside (DCSS dgn-swamp.cc's
## slushy patches, cut by rank as SPD's Patch.forceFillRate) puts the hardwood hammock on its highest
## ground and the ponds on its lowest; channels walk in from the mangrove coast toward the ponds; the
## ponds take what the spit and the channels left of the tenth, so the land count ends at the target,
## as a reef's does. Integer maths only: no trigonometry, no float decisions.

const T := DataEnums.Terrain
## The share of the land target (percent) the rank cut adds: what the channels and ponds carve back.
const WATER_BUDGET_PERCENT: int = 10
const SPIT_WIDTH: int = 3
const SPIT_LENGTH: Vector2i = Vector2i(8, 12)
## The spit's last cells are a cell narrower.
const SPIT_TIP: int = 3
## Patch bumps: one on every PATCH_SPACING cells, moved up to PATCH_FUZZ either way.
const PATCH_SPACING: int = 6
const PATCH_FUZZ: int = 2
const PATCH_PEAK: int = 1024
const SMOOTHING_PASSES: int = 2
const CHANNEL_COUNT: Vector2i = Vector2i(2, 3)
const CHANNEL_STEPS: int = 24
## A channel's first steps are two cells wide: its mouth reads from the sea.
const CHANNEL_WIDE_STEPS: int = 3
## A channel steps sideways on one step in this many.
const SIDESTEP_IN: int = 3
## The least water the budget may leave the ponds; less and the attempt is rerolled.
const POND_MIN_CELLS: int = 12
## About this many cells a pond: the budget makes one to three of them.
const POND_CELLS_EACH: int = 50
const MAX_PONDS: int = 3
## Pond seeds lie at least this far apart (Chebyshev tiles).
const POND_APART: int = 12
## Ponds lie this many tiles past the shore band, so they sit inside the roots and the channels
## reach them; they never ring the coast.
const POND_PAST_SHORE: int = 2
const HAMMOCK_CELLS: Vector2i = Vector2i(30, 45)
## The hammock lies at least this far from any water, before and after the carving.
const HAMMOCK_FROM_WATER: int = 3


## Paints one attempt: what ReefRingPainter.paint returns ({terrain, grid, land_target, land_count,
## shore_width, spine_tiles, rolled_tiles, to_water, lee_coast, failures}), plus `hammock`, `spit`,
## `channels` and `ponds` (1 on their cells) for the tests. With a failure nothing is painted.
static func paint(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator) -> Dictionary:
	var ground: Dictionary = lay_ground(chain, land_rng, bands_rng, WATER_BUDGET_PERCENT)
	if ground.has("failed"):
		return ground["failed"]
	var grid: IslandGrid = ground["grid"]
	var seeds: Array[int] = ground["seeds"]
	var channels := grid.filled(0)
	if chain.terrain_features.has(DataEnums.TerrainFeature.CHANNELS) and not seeds.is_empty():
		_cut_channels(grid, ground["land"], ground["carvable"], ground["to_water"], seeds, channels, land_rng)
	return finish(chain, ground, channels, T.SHALLOWS, "channels")


## la-desembocadura (design D2): the steps before the channels, shared with RiverMouthPainter: the
## reef's land steps cut `budget_percent` past the land target, the spit, the lee shore, the patch
## field, the hammock and the pond seeds, in the dice's order. Returns {grid, shaped, target, land,
## shore_width, spit, dry, to_water, field, hammock, carvable, ponds_may, seeds}; when a step fails,
## {"failed": the painter's failed attempt} instead.
static func lay_ground(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator, budget_percent: int) -> Dictionary:
	var grid := IslandGrid.new(chain.grid_size.x, chain.grid_size.y)
	var shaped: Dictionary = ReefRingPainter.land_of(chain, grid, land_rng, budget_percent)
	if not (shaped["failures"] as PackedStringArray).is_empty():
		return {"failed": ReefRingPainter.failed(grid, shaped)}
	var failures := PackedStringArray()
	var target: int = shaped["target"]
	var land: PackedInt32Array = shaped["land"]
	var shore_width: int = bands_rng.randi_range(chain.beach_width_tiles.x, chain.beach_width_tiles.y)
	var spit := grid.filled(0)
	if chain.terrain_features.has(DataEnums.TerrainFeature.SAND_SPIT):
		_lay_spit(chain, grid, land, spit, land_rng)
	var to_water: PackedInt32Array = _to_water(grid, land)
	var lee: PackedInt32Array = ReefRingPainter.lee_shore(grid, land, to_water, ReefRingPainter.lee_coast_cells(chain, grid, land, to_water), shore_width)
	# The ground no carving touches: the beach, the spit and (once grown) the hammock and its ring.
	var dry := grid.filled(0)
	for i: int in land.size():
		if land[i] != 0 and (lee[i] != 0 or spit[i] != 0):
			dry[i] = 1
	var inland := grid.filled(0)
	for i: int in land.size():
		if land[i] != 0 and dry[i] == 0 and to_water[i] > shore_width:
			inland[i] = 1
	var field: PackedInt32Array = _patch_field(grid, inland, land_rng)
	var hammock: PackedInt32Array = _grow_hammock(grid, inland, to_water, field, land_rng)
	var hammock_cells: int = _count(hammock)
	if hammock_cells < HAMMOCK_CELLS.x:
		failures.append("hammock: %d cells, under %d" % [hammock_cells, HAMMOCK_CELLS.x])
		return {"failed": _failed(grid, shaped, failures)}
	var near_hammock: PackedInt32Array = grid.chebyshev_from(hammock)
	var carvable := grid.filled(0)
	for i: int in land.size():
		if land[i] != 0 and dry[i] == 0 and near_hammock[i] >= HAMMOCK_FROM_WATER:
			carvable[i] = 1
	var ponds_may := grid.filled(0)
	for i: int in land.size():
		if inland[i] != 0 and carvable[i] != 0 and to_water[i] >= shore_width + POND_PAST_SHORE:
			ponds_may[i] = 1
	var seeds: Array[int] = _pond_seeds(grid, ponds_may, field)
	return {
		"grid": grid, "shaped": shaped, "target": target, "land": land, "shore_width": shore_width,
		"spit": spit, "dry": dry, "to_water": to_water, "field": field, "hammock": hammock,
		"carvable": carvable, "ponds_may": ponds_may, "seeds": seeds,
	}


## la-desembocadura (design D2): the steps after the channels, shared with RiverMouthPainter: the ponds
## dig what the budget leaves, then the terrain is laid; the cells of `cut` (the channels, or the
## river) are painted `cut_terrain` and returned under `cut_key`.
static func finish(chain: ChainData, ground: Dictionary, cut: PackedInt32Array, cut_terrain: DataEnums.Terrain, cut_key: String) -> Dictionary:
	var grid: IslandGrid = ground["grid"]
	var shaped: Dictionary = ground["shaped"]
	var land: PackedInt32Array = ground["land"]
	var target: int = ground["target"]
	var failures := PackedStringArray()
	var budget: int = _count(land) - target
	if budget < POND_MIN_CELLS:
		failures.append("ponds: %d cells left to carve, under %d" % [budget, POND_MIN_CELLS])
		return _failed(grid, shaped, failures)
	var ponds := grid.filled(0)
	var dug: int = _dig_ponds(grid, land, ground["carvable"], ground["ponds_may"], ground["field"], ground["seeds"], budget, ponds)
	if dug < budget:
		failures.append("ponds: dug %d of %d cells" % [dug, budget])
		return _failed(grid, shaped, failures)
	var hammock: PackedInt32Array = ground["hammock"]
	var dry: PackedInt32Array = ground["dry"]
	var terrain := grid.filled(T.DEEP)
	var to_land: PackedInt32Array = grid.chebyshev_from(land)
	var shallows: int = chain.shallows_width_tiles.y
	for i: int in terrain.size():
		if land[i] != 0:
			if hammock[i] != 0:
				terrain[i] = T.HAMMOCK
			elif dry[i] != 0:
				terrain[i] = chain.lee_terrain
			else:
				terrain[i] = chain.shore_terrain
		elif cut[i] != 0:
			terrain[i] = cut_terrain
		elif ponds[i] != 0 or to_land[i] <= shallows:
			terrain[i] = T.SHALLOWS
	var to_water: PackedInt32Array = _to_water(grid, land)
	var out: Dictionary = {
		"terrain": terrain, "grid": grid, "land_target": target, "land_count": _count(land),
		"shore_width": ground["shore_width"], "spine_tiles": shaped["spine_tiles"], "rolled_tiles": shaped["rolled_tiles"],
		"to_water": to_water, "lee_coast": ReefRingPainter.lee_coast_cells(chain, grid, land, to_water),
		"failures": failures, "hammock": hammock, "spit": ground["spit"], "ponds": ponds,
	}
	out[cut_key] = cut
	return out


static func _failed(grid: IslandGrid, shaped: Dictionary, failures: PackedStringArray) -> Dictionary:
	var out: Dictionary = ReefRingPainter.failed(grid, shaped)
	out["failures"] = failures
	return out


static func _count(mask: PackedInt32Array) -> int:
	var total: int = 0
	for value: int in mask:
		total += 1 if value != 0 else 0
	return total


static func _to_water(grid: IslandGrid, land: PackedInt32Array) -> PackedInt32Array:
	var water := grid.filled(0)
	for i: int in land.size():
		water[i] = 1 if land[i] == 0 else 0
	return grid.chebyshev_from(water)


# The land's integer mean, the island's middle.
static func _middle(grid: IslandGrid, land: PackedInt32Array) -> Vector2i:
	var total := Vector2i.ZERO
	var count: int = 0
	for i: int in land.size():
		if land[i] != 0:
			total += grid.cell_of(i)
			count += 1
	return total / maxi(1, count)


# D3.3: from the lee coast cell farthest toward the lee (ties: nearest the island's middle across
# the lee, then reading order) a strip SPIT_WIDTH wide runs out to sea for SPIT_LENGTH cells, its
# last SPIT_TIP a cell narrower, and stops short of the margin.
static func _lay_spit(chain: ChainData, grid: IslandGrid, land: PackedInt32Array, spit: PackedInt32Array, rng: RandomNumberGenerator) -> void:
	var ray := Vector2i(signi(chain.lee_facing.x), signi(chain.lee_facing.y))
	if ray == Vector2i.ZERO:
		return
	var across := Vector2i(absi(ray.y), absi(ray.x))
	var middle: Vector2i = _middle(grid, land)
	var to_water: PackedInt32Array = _to_water(grid, land)
	var coast: PackedInt32Array = ReefRingPainter.lee_coast_cells(chain, grid, land, to_water)
	var start := Vector2i(-1, -1)
	var best_out: int = -IslandGrid.FAR
	var best_off: int = IslandGrid.FAR
	for i: int in coast.size():
		if coast[i] == 0:
			continue
		var cell: Vector2i = grid.cell_of(i)
		var out: int = cell.x * ray.x + cell.y * ray.y
		var off: int = absi((cell - middle).x * across.x + (cell - middle).y * across.y)
		if out > best_out or out == best_out and off < best_off:
			best_out = out
			best_off = off
			start = cell
	if start.x < 0:
		return
	var length: int = rng.randi_range(SPIT_LENGTH.x, SPIT_LENGTH.y)
	var margin: int = chain.edge_margin_tiles
	for step: int in range(1, length + 1):
		var narrow: bool = step > length - SPIT_TIP
		var cells: Array[Vector2i] = []
		for k: int in range(-(SPIT_WIDTH / 2), SPIT_WIDTH / 2 + 1):
			if narrow and k < 0:
				continue
			cells.append(start + ray * step + across * k)
		var inside: bool = true
		for cell: Vector2i in cells:
			inside = inside and cell.x >= margin and cell.y >= margin and cell.x < grid.width - margin and cell.y < grid.height - margin
		if not inside:
			return
		for cell: Vector2i in cells:
			land[grid.index_of(cell)] = 1
			spit[grid.index_of(cell)] = 1


# D3.5: a height on every inside cell: the height of its nearest patch bump (bumps on a PATCH_SPACING
# grid, each moved by PATCH_FUZZ either way and given a height, three draws a bump in reading order),
# then smoothed SMOOTHING_PASSES times over the inside only. Outside cells are 0.
static func _patch_field(grid: IslandGrid, inland: PackedInt32Array, rng: RandomNumberGenerator) -> PackedInt32Array:
	var columns: int = grid.width / PATCH_SPACING + 2
	var rows: int = grid.height / PATCH_SPACING + 2
	var bumps: Array[Vector2i] = []
	var heights: Array[int] = []
	for by: int in rows:
		for bx: int in columns:
			var fuzz := Vector2i(rng.randi_range(-PATCH_FUZZ, PATCH_FUZZ), rng.randi_range(-PATCH_FUZZ, PATCH_FUZZ))
			bumps.append(Vector2i(bx * PATCH_SPACING, by * PATCH_SPACING) + fuzz)
			heights.append(rng.randi_range(0, PATCH_PEAK))
	var field := grid.filled(0)
	for i: int in inland.size():
		if inland[i] == 0:
			continue
		var cell: Vector2i = grid.cell_of(i)
		var home := Vector2i(cell.x / PATCH_SPACING, cell.y / PATCH_SPACING)
		var best: int = IslandGrid.FAR
		var height: int = 0
		for dy: int in range(-1, 3):
			for dx: int in range(-1, 3):
				var b := Vector2i(home.x + dx, home.y + dy)
				if b.x < 0 or b.y < 0 or b.x >= columns or b.y >= rows:
					continue
				var k: int = b.y * columns + b.x
				var d: Vector2i = bumps[k] - cell
				var squared: int = d.x * d.x + d.y * d.y
				if squared < best:
					best = squared
					height = heights[k]
		field[i] = height
	for pass_index: int in SMOOTHING_PASSES:
		var smoothed := grid.filled(0)
		for i: int in inland.size():
			if inland[i] == 0:
				continue
			var cell: Vector2i = grid.cell_of(i)
			var total: int = field[i] * 2
			var weight: int = 2
			for step: Vector2i in IslandGrid.EIGHT:
				var next: Vector2i = cell + step
				if grid.has(next) and inland[grid.index_of(next)] != 0:
					total += field[grid.index_of(next)]
					weight += 1
			smoothed[i] = total / weight
		field = smoothed
	return field


# The cell of `mask` whose `field` is highest (`highest`) or lowest, ties in reading order; -1 when
# the mask is empty.
static func _extreme(mask: PackedInt32Array, field: PackedInt32Array, highest: bool) -> int:
	var best: int = -1
	for i: int in mask.size():
		if mask[i] == 0:
			continue
		if best < 0 or (field[i] > field[best] if highest else field[i] < field[best]):
			best = i
	return best


# Grows one 4-connected patch over `allowed` from `seed`: each step takes the frontier cell whose
# field is highest (`highest`) or lowest, ties in reading order, until `cells` are taken or the
# frontier is empty. Returns the cells taken, in order.
static func _flood(grid: IslandGrid, allowed: PackedInt32Array, field: PackedInt32Array, seed: int, cells: int, highest: bool) -> Array[int]:
	var taken: Array[int] = []
	if seed < 0 or allowed[seed] == 0:
		return taken
	var seen: Dictionary[int, bool] = {seed: true}
	var frontier: Array[int] = [seed]
	while taken.size() < cells and not frontier.is_empty():
		var pick: int = 0
		for k: int in range(1, frontier.size()):
			var a: int = frontier[k]
			var b: int = frontier[pick]
			if (field[a] > field[b] if highest else field[a] < field[b]) or field[a] == field[b] and a < b:
				pick = k
		var i: int = frontier.pop_at(pick)
		taken.append(i)
		for step: Vector2i in IslandGrid.ORTHOGONAL:
			var next: Vector2i = grid.cell_of(i) + step
			if not grid.has(next):
				continue
			var j: int = grid.index_of(next)
			if allowed[j] != 0 and not seen.has(j):
				seen[j] = true
				frontier.append(j)
	return taken


# D3.8: the hammock, grown from the highest inside cell at least HAMMOCK_FROM_WATER from water, over
# such cells, highest first, to a drawn HAMMOCK_CELLS.
static func _grow_hammock(grid: IslandGrid, inland: PackedInt32Array, to_water: PackedInt32Array, field: PackedInt32Array, rng: RandomNumberGenerator) -> PackedInt32Array:
	var allowed := grid.filled(0)
	for i: int in inland.size():
		if inland[i] != 0 and to_water[i] >= HAMMOCK_FROM_WATER:
			allowed[i] = 1
	var wanted: int = rng.randi_range(HAMMOCK_CELLS.x, HAMMOCK_CELLS.y)
	var hammock := grid.filled(0)
	for i: int in _flood(grid, allowed, field, _extreme(allowed, field, true), wanted, true):
		hammock[i] = 1
	return hammock


# Where the ponds start: the lowest cells a pond may take, each at least POND_APART from the ones
# before, up to MAX_PONDS.
static func _pond_seeds(grid: IslandGrid, ponds_may: PackedInt32Array, field: PackedInt32Array) -> Array[int]:
	var open: PackedInt32Array = ponds_may.duplicate()
	var seeds: Array[int] = []
	while seeds.size() < MAX_PONDS:
		var seed: int = _extreme(open, field, false)
		if seed < 0:
			break
		seeds.append(seed)
		var at: Vector2i = grid.cell_of(seed)
		for y: int in range(maxi(0, at.y - POND_APART + 1), mini(grid.height, at.y + POND_APART)):
			for x: int in range(maxi(0, at.x - POND_APART + 1), mini(grid.width, at.x + POND_APART)):
				open[y * grid.width + x] = 0
	return seeds


# The mangrove coast's cells in turn round the island's middle (by half-plane, then cross product;
# collinear cells in reading order): the order a compass would sweep them, in integers.
static func _round_the_coast(grid: IslandGrid, cells: Array[int], middle: Vector2i) -> Array[int]:
	var sorted: Array[int] = cells.duplicate()
	sorted.sort_custom(func(a: int, b: int) -> bool:
		var va: Vector2i = grid.cell_of(a) - middle
		var vb: Vector2i = grid.cell_of(b) - middle
		var ha: int = 0 if va.y > 0 or va.y == 0 and va.x > 0 else 1
		var hb: int = 0 if vb.y > 0 or vb.y == 0 and vb.x > 0 else 1
		if ha != hb:
			return ha < hb
		var cross: int = va.x * vb.y - va.y * vb.x
		if cross != 0:
			return cross > 0
		return a < b)
	return sorted


# D3.6: CHANNEL_COUNT channels, each from a mouth in its equal share of the mangrove coast (taken in
# turn round the island's middle, the mouth drawn in the share's middle half) toward its nearest pond
# seed: a cell a step, sideways on one step in SIDESTEP_IN (never twice the same way), two wide for
# its first CHANNEL_WIDE_STEPS, until it is beside the seed, has walked CHANNEL_STEPS or meets ground
# it may not carve.
static func _cut_channels(grid: IslandGrid, land: PackedInt32Array, carvable: PackedInt32Array, to_water: PackedInt32Array, seeds: Array[int], channels: PackedInt32Array, rng: RandomNumberGenerator) -> void:
	var coast: Array[int] = []
	for i: int in land.size():
		if land[i] != 0 and carvable[i] != 0 and to_water[i] == 1:
			coast.append(i)
	var count: int = rng.randi_range(CHANNEL_COUNT.x, CHANNEL_COUNT.y)
	if coast.size() < count * 4:
		return
	var ring: Array[int] = _round_the_coast(grid, coast, _middle(grid, land))
	for k: int in count:
		var from: int = k * ring.size() / count
		var share: int = (k + 1) * ring.size() / count - from
		var mouth: Vector2i = grid.cell_of(ring[from + rng.randi_range(share / 4, (3 * share) / 4)])
		var seed: Vector2i = grid.cell_of(seeds[0])
		for s: int in seeds:
			var d: Vector2i = grid.cell_of(s) - mouth
			var e: Vector2i = seed - mouth
			if d.x * d.x + d.y * d.y < e.x * e.x + e.y * e.y:
				seed = grid.cell_of(s)
		_cut(grid, land, carvable, channels, mouth)
		var at: Vector2i = mouth
		var last_side: int = 0
		for step: int in CHANNEL_STEPS:
			var to_seed: Vector2i = seed - at
			if maxi(absi(to_seed.x), absi(to_seed.y)) <= 1:
				break
			var forward := Vector2i(signi(to_seed.x), 0) if absi(to_seed.x) >= absi(to_seed.y) else Vector2i(0, signi(to_seed.y))
			var side := Vector2i(absi(forward.y), absi(forward.x))
			var move: Vector2i = forward
			if rng.randi_range(0, SIDESTEP_IN - 1) == 0:
				last_side = -last_side if last_side != 0 else (1 if rng.randi_range(0, 1) == 0 else -1)
				move = side * last_side
			var next: Vector2i = at + move
			if not _may_cut(grid, carvable, next):
				next = at + forward
				if not _may_cut(grid, carvable, next):
					break
			at = next
			_cut(grid, land, carvable, channels, at)
			if step < CHANNEL_WIDE_STEPS - 1:
				_cut(grid, land, carvable, channels, at + side)
	return


static func _may_cut(grid: IslandGrid, carvable: PackedInt32Array, cell: Vector2i) -> bool:
	return grid.has(cell) and carvable[grid.index_of(cell)] != 0


static func _cut(grid: IslandGrid, land: PackedInt32Array, carvable: PackedInt32Array, channels: PackedInt32Array, cell: Vector2i) -> void:
	if not _may_cut(grid, carvable, cell):
		return
	var i: int = grid.index_of(cell)
	land[i] = 0
	carvable[i] = 0
	channels[i] = 1


# D3.7: the ponds, each grown from its seed over the cells a pond may take, lowest first, sharing the
# budget (about POND_CELLS_EACH a pond); what one cannot take passes to the next, and once the seeds
# are spent the lowest cell left starts another. Returns the cells dug.
static func _dig_ponds(grid: IslandGrid, land: PackedInt32Array, carvable: PackedInt32Array, ponds_may: PackedInt32Array, field: PackedInt32Array, seeds: Array[int], budget: int, ponds: PackedInt32Array) -> int:
	var planned: int = clampi(budget / POND_CELLS_EACH, 1, maxi(1, seeds.size()))
	var allowed: PackedInt32Array = ponds_may.duplicate()
	for i: int in allowed.size():
		if land[i] == 0 or carvable[i] == 0:
			allowed[i] = 0
	var dug: int = 0
	var k: int = 0
	while dug < budget:
		var seed: int = seeds[k] if k < mini(planned, seeds.size()) else _extreme(allowed, field, false)
		if seed < 0:
			break
		var quota: int = (budget - dug) / maxi(1, planned - k) if k < planned else budget - dug
		k += 1
		for i: int in _flood(grid, allowed, field, seed, quota, false):
			land[i] = 0
			carvable[i] = 0
			allowed[i] = 0
			ponds[i] = 1
			dug += 1
	return dug

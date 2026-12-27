class_name DuneKeyPainter
extends RefCounted
## el-ciclon design D11: the DUNE_KEY painter, the storm key. The reef's land steps
## (ReefRingPainter.land_of, no extra share) on a tall grid make a long, low key whose spine runs north
## and south; the coast that faces away from the chain's lee is the windward one (the hurricane blows
## from it). Bands by integer distance to the water, as the rocky key paints its cliffs: the windward
## beach (the shore within the rolled windward width of the windward coast), behind it the dune (land
## further from the water than that beach, within the rolled dune width of it), a beach rim of the
## rolled lee width everywhere else round the coast, and scrub for the rest. Water within the rolled
## shallows width of the land is shallows, the rest deep. A dune cell is never within MIN_DUNE_WATER
## tiles of the water, so a pit dug in it stays above the hurricane's surge (three rings).
## Integer maths only: no trigonometry, no float decisions.

const T := DataEnums.Terrain
## The windward beach's depth from the water, in cells (both ends included).
const WINDWARD_WIDTH := Vector2i(3, 4)
## The dune's depth behind the windward beach, in cells.
const DUNE_WIDTH := Vector2i(2, 3)
## The least Chebyshev distance from a dune cell to the water.
const MIN_DUNE_WATER: int = 4


## Paints one attempt: what ReefRingPainter.paint returns ({terrain, grid, land_target, land_count,
## shore_width, spine_tiles, rolled_tiles, to_water, lee_coast, failures}), plus `windward` (1 on the
## windward coast cells), `windward_beach` (1 on the beach behind them), `windward_width`, `dune_width` and `shallows_width` for the tests. With a
## failure (a spine cut too short) nothing is painted.
static func paint(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator) -> Dictionary:
	var grid := IslandGrid.new(chain.grid_size.x, chain.grid_size.y)
	var shaped: Dictionary = ReefRingPainter.land_of(chain, grid, land_rng)
	if not (shaped["failures"] as PackedStringArray).is_empty():
		return ReefRingPainter.failed(grid, shaped)
	var land: PackedInt32Array = shaped["land"]
	var water := grid.filled(0)
	for i: int in land.size():
		water[i] = 1 - land[i]
	var to_water: PackedInt32Array = grid.chebyshev_from(water)
	var to_land: PackedInt32Array = grid.chebyshev_from(land)
	var shore_width: int = bands_rng.randi_range(chain.beach_width_tiles.x, chain.beach_width_tiles.y)
	var windward_width: int = bands_rng.randi_range(WINDWARD_WIDTH.x, WINDWARD_WIDTH.y)
	var dune_width: int = bands_rng.randi_range(DUNE_WIDTH.x, DUNE_WIDTH.y)
	var shallows_width: int = bands_rng.randi_range(chain.shallows_width_tiles.x, chain.shallows_width_tiles.y)
	var lee_coast: PackedInt32Array = ReefRingPainter.lee_coast_cells(chain, grid, land, to_water)
	var windward: PackedInt32Array = ReefRingPainter.coast_facing(grid, land, to_water, -chain.lee_facing)
	var windward_beach: PackedInt32Array = ReefRingPainter.lee_shore(grid, land, to_water, windward, windward_width)
	var dune: PackedInt32Array = dune_behind(grid, land, to_water, windward_beach, windward_width, dune_width)
	var terrain := grid.filled(T.DEEP)
	for i: int in land.size():
		if land[i] == 0:
			if to_land[i] <= shallows_width:
				terrain[i] = T.SHALLOWS
			continue
		if windward_beach[i] != 0 or to_water[i] <= shore_width:
			terrain[i] = chain.lee_terrain
		elif dune[i] != 0:
			terrain[i] = T.DUNE
		else:
			terrain[i] = T.SCRUB
	return {
		"terrain": terrain, "grid": grid, "land_target": shaped["target"], "land_count": shaped["land_count"],
		"shore_width": shore_width, "spine_tiles": shaped["spine_tiles"], "rolled_tiles": shaped["rolled_tiles"],
		"to_water": to_water, "lee_coast": lee_coast, "windward": windward, "windward_beach": windward_beach, "windward_width": windward_width,
		"dune_width": dune_width, "shallows_width": shallows_width, "failures": PackedStringArray(),
	}


## The dune: land cells further from the water than the windward beach is deep (and never nearer than
## MIN_DUNE_WATER), reached from a windward beach cell in at most `dune_width` 8-way steps over such
## cells only: 1 on those cells.
static func dune_behind(grid: IslandGrid, land: PackedInt32Array, to_water: PackedInt32Array, windward_beach: PackedInt32Array, windward_width: int, dune_width: int) -> PackedInt32Array:
	var nearest: int = maxi(windward_width + 1, MIN_DUNE_WATER)
	var steps := grid.filled(IslandGrid.FAR)
	var queue := PackedInt32Array()
	for i: int in windward_beach.size():
		if windward_beach[i] != 0:
			steps[i] = 0
			queue.append(i)
	var head: int = 0
	while head < queue.size():
		var i: int = queue[head]
		head += 1
		if steps[i] >= dune_width:
			continue
		for step: Vector2i in IslandGrid.EIGHT:
			var next: Vector2i = grid.cell_of(i) + step
			if not grid.has(next):
				continue
			var j: int = grid.index_of(next)
			if land[j] == 0 or windward_beach[j] != 0 or to_water[j] < nearest or steps[j] != IslandGrid.FAR:
				continue
			steps[j] = steps[i] + 1
			queue.append(j)
	var out := grid.filled(0)
	for i: int in steps.size():
		if steps[i] != IslandGrid.FAR and steps[i] > 0:
			out[i] = 1
	return out

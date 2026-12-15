class_name RockColonyPainter
extends RefCounted
## la-piedra design D3: the BIRD_CLIFFS painter, the rocky key. The reef's land steps
## (ReefRingPainter.land_of, no extra share) make a compact, high rock; the coast that faces away from
## the lee is the windward cliffs, a band of cliff tops two cells deep; the lee shore is the stony
## beach (beach in every rule, drawn as shingle by the chain's beach look); all other land is bare
## rock. The shallows ring the land as round a reef, except under the cliffs: a water cell whose
## nearest land is a cliff stays deep, so the cliffs drop straight into the sea (DCSS dgn-shoals.cc
## raises its cliffs where the height falls fastest; here the windward side is the fall).
## Integer maths only: no trigonometry, no float decisions.

const T := DataEnums.Terrain
## The cliff band's depth from the windward coast, in the beach band's terms: land within this many
## cells of the water and this many 8-way steps of a windward coast cell.
const CLIFF_WIDTH: int = 2


## Paints one attempt: what ReefRingPainter.paint returns ({terrain, grid, land_target, land_count,
## shore_width, spine_tiles, rolled_tiles, to_water, lee_coast, failures}), plus `windward` (1 on the
## windward coast cells) for the tests. With a failure (a spine cut too short) nothing is painted.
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
	var shore_width: int = bands_rng.randi_range(chain.beach_width_tiles.x, chain.beach_width_tiles.y)
	var lee_coast: PackedInt32Array = ReefRingPainter.lee_coast_cells(chain, grid, land, to_water)
	var beach: PackedInt32Array = ReefRingPainter.lee_shore(grid, land, to_water, lee_coast, shore_width)
	var windward: PackedInt32Array = ReefRingPainter.coast_facing(grid, land, to_water, -chain.lee_facing)
	var cliffs: PackedInt32Array = ReefRingPainter.lee_shore(grid, land, to_water, windward, CLIFF_WIDTH)
	var terrain := grid.filled(T.DEEP)
	for i: int in land.size():
		if land[i] == 0:
			continue
		if beach[i] != 0:
			terrain[i] = chain.lee_terrain
		elif cliffs[i] != 0:
			terrain[i] = T.CLIFF
		else:
			terrain[i] = T.ROCK
	_paint_sea(chain, grid, terrain, land)
	return {
		"terrain": terrain, "grid": grid, "land_target": shaped["target"], "land_count": shaped["land_count"],
		"shore_width": shore_width, "spine_tiles": shaped["spine_tiles"], "rolled_tiles": shaped["rolled_tiles"],
		"to_water": to_water, "lee_coast": lee_coast, "windward": windward, "failures": PackedStringArray(),
	}


# Step 4: shallows within the chain's widest shallows of the land, except where the nearest land
# cell (Chebyshev; on a tie the first in reading order) is a cliff: that water stays deep.
static func _paint_sea(chain: ChainData, grid: IslandGrid, terrain: PackedInt32Array, land: PackedInt32Array) -> void:
	var to_land: PackedInt32Array = grid.chebyshev_from(land)
	var shallows: int = chain.shallows_width_tiles.y
	for i: int in terrain.size():
		var reach: int = to_land[i]
		if land[i] != 0 or reach > shallows:
			continue
		if terrain[nearest_land(grid, land, i, reach)] != T.CLIFF:
			terrain[i] = T.SHALLOWS


## The first land cell in reading order at Chebyshev distance `reach` from water cell `i`, whose
## nearest land lies that far (every land cell in the window is then exactly that far).
static func nearest_land(grid: IslandGrid, land: PackedInt32Array, i: int, reach: int) -> int:
	var cell: Vector2i = grid.cell_of(i)
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var next := Vector2i(cell.x + dx, cell.y + dy)
			if grid.has(next) and land[grid.index_of(next)] != 0:
				return grid.index_of(next)
	return i

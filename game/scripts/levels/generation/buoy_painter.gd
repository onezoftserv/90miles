class_name BuoyPainter
extends RefCounted
## la-boya design D5 (island-generation "The buoy painter"): the BUOY painter, the final approach's
## buoy. No land at all: a disc of steel deck near the middle of the grid (the buoy), a skirt of
## shallows round it as wide as the chain's rolled `shallows_width_tiles` (the hull below the
## waterline), and deep water everywhere else. The disc is every cell whose squared distance to its
## centre is at most one of DISC_SQUARED, drawn by the land dice among those whose cell count lies in
## the chain's `land_cells`; the centre lies within CENTRE_JITTER tiles of the grid's middle. The landing's coast is the one facing the chain's lee, as on a reef. SPD paints its round
## basin room the same way (`CircleBasinRoom.paint`, `Painter.fillEllipse`, a wall at the centre).
## Integer maths only: every peer paints the same buoy from the same dice.

const T := DataEnums.Terrain
## The disc's squared radii and, in the same order, how many cells each holds (29, 37 and 45).
const DISC_SQUARED: Array[int] = [9, 10, 13]
## How far the disc's centre may lie from the grid's middle, in tiles, each way.
const CENTRE_JITTER: int = 3


## Paints one attempt: {terrain, grid, land_target, land_count, shore_width, spine_tiles,
## rolled_tiles, to_water, lee_coast, failures}, as the other painters return, plus `centre` and
## `disc_squared` for the tests. With a failure (no disc fits the chain's land cells) nothing is
## painted.
static func paint(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator) -> Dictionary:
	var grid := IslandGrid.new(chain.grid_size.x, chain.grid_size.y)
	var fitting: Array[int] = []
	for squared: int in DISC_SQUARED:
		var count: int = disc_cells(squared).size()
		if count >= chain.land_cells.x and (chain.land_cells.y <= 0 or count <= chain.land_cells.y):
			fitting.append(squared)
	if fitting.is_empty():
		return ReefRingPainter.failed(grid, {
			"spine_tiles": 0, "rolled_tiles": 0,
			"failures": PackedStringArray(["buoy: no disc holds %d-%d cells" % [chain.land_cells.x, chain.land_cells.y]]),
		})
	var squared: int = fitting[land_rng.randi_range(0, fitting.size() - 1)]
	var centre := Vector2i(
		grid.width / 2 + land_rng.randi_range(-CENTRE_JITTER, CENTRE_JITTER),
		grid.height / 2 + land_rng.randi_range(-CENTRE_JITTER, CENTRE_JITTER))
	var land := grid.filled(0)
	for offset: Vector2i in disc_cells(squared):
		var cell: Vector2i = centre + offset
		if grid.has(cell):
			land[grid.index_of(cell)] = 1
	var water := grid.filled(0)
	var land_count: int = 0
	for i: int in land.size():
		water[i] = 1 - land[i]
		land_count += land[i]
	var to_water: PackedInt32Array = grid.chebyshev_from(water)
	var to_land: PackedInt32Array = grid.chebyshev_from(land)
	var lee_coast: PackedInt32Array = ReefRingPainter.lee_coast_cells(chain, grid, land, to_water)
	var skirt: int = bands_rng.randi_range(chain.shallows_width_tiles.x, chain.shallows_width_tiles.y)
	var terrain := grid.filled(T.DEEP)
	for i: int in land.size():
		if land[i] != 0:
			terrain[i] = T.STEEL_DECK
		elif to_land[i] <= skirt:
			terrain[i] = T.SHALLOWS
	return {
		"terrain": terrain, "grid": grid, "land_target": land_count, "land_count": land_count,
		"shore_width": 1, "spine_tiles": 0, "rolled_tiles": 0, "to_water": to_water,
		"lee_coast": lee_coast, "shallows_width": skirt, "centre": centre, "disc_squared": squared,
		"failures": PackedStringArray(),
	}


## The offsets of a disc of squared radius `squared` round (0, 0), in reading order.
static func disc_cells(squared: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var reach: int = 0
	while (reach + 1) * (reach + 1) <= squared:
		reach += 1
	for y: int in range(-reach, reach + 1):
		for x: int in range(-reach, reach + 1):
			if x * x + y * y <= squared:
				cells.append(Vector2i(x, y))
	return cells

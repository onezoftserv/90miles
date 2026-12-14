class_name FinalBarPainter
extends RefCounted
## las-noventa-millas design D2: the TIDAL_SANDBAR painter, the final approach. The reef's land steps
## (ReefRingPainter.land_of, no extra share and no coast bumps) with the chain's long, thin, bent
## spine make a low crescent of sand, a band of even width; every land cell is the chain's shore terrain; water within the rolled shallows
## width of the land (Chebyshev) is shallows, the rest deep. No interior, no rock, no plants, no lee:
## the bar has no high side; its lee coast is only where the party lands (DCSS dgn-shoals.cc reads a cell's feature from its height,
## `_shoals_feature_by_height`; here the sea's depth is the distance to the sand).
## Integer maths only: no trigonometry, no float decisions.

const T := DataEnums.Terrain


## Paints one attempt: {terrain, grid, land_target, land_count, shore_width, spine_tiles,
## rolled_tiles, to_water, lee_coast, failures}, as ReefRingPainter.paint returns, plus
## `shallows_width` (the rolled width of the flats) for the tests. With a failure (a spine cut too
## short) nothing is painted.
static func paint(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator) -> Dictionary:
	var grid := IslandGrid.new(chain.grid_size.x, chain.grid_size.y)
	var shaped: Dictionary = ReefRingPainter.land_of(chain, grid, land_rng, 0, 0)
	if not (shaped["failures"] as PackedStringArray).is_empty():
		return ReefRingPainter.failed(grid, shaped)
	var land: PackedInt32Array = shaped["land"]
	var water := grid.filled(0)
	for i: int in land.size():
		water[i] = 1 - land[i]
	var to_water: PackedInt32Array = grid.chebyshev_from(water)
	var to_land: PackedInt32Array = grid.chebyshev_from(land)
	# The landing's coast (the placer lands the party on it): the coast facing the chain's lee, as on
	# a reef. The bar has no lee shore of its own to paint: all of it is sand.
	var lee_coast: PackedInt32Array = ReefRingPainter.lee_coast_cells(chain, grid, land, to_water)
	var flats: int = bands_rng.randi_range(chain.shallows_width_tiles.x, chain.shallows_width_tiles.y)
	var terrain := grid.filled(T.DEEP)
	for i: int in land.size():
		if land[i] != 0:
			terrain[i] = chain.shore_terrain
		elif to_land[i] <= flats:
			terrain[i] = T.SHALLOWS
	return {
		"terrain": terrain, "grid": grid, "land_target": shaped["target"], "land_count": shaped["land_count"],
		"shore_width": 1, "spine_tiles": shaped["spine_tiles"], "rolled_tiles": shaped["rolled_tiles"],
		"to_water": to_water, "lee_coast": lee_coast, "shallows_width": flats, "failures": PackedStringArray(),
	}

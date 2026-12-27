class_name TideBand
extends RefCounted
## Where the tide shows on an island (mareas "The tide band" and "The low-tide chamber"), worked out
## from the built layout alone, after generation, so every peer finds the same cells with nothing
## sent and the island generator untouched. Pure.

## Mixed into the island's seed so the chamber does not follow another system's rolls.
const SEED_SALT: int = 0x7a1de5
## una-vez-por-viaje: how far from its anchor a route's starter may cast shade (the car, 3 by 3).
const STARTER_ROOF_TILES: int = 2
## la-cueva-se-ve: how much ground the rock over a cave hides (72 px tall and 96 wide, on a roof of three tiles).
const BEHIND_ROWS: int = 4
const BEHIND_SIDE: int = 1
const NO_CELL: Vector2i = Vector2i(-1, -1)
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


## The seed of an island's chamber: its rows and its place in the journey, which every peer has.
static func layout_seed(layout: IslandLayoutData, journey_index: int) -> int:
	if layout == null:
		return SEED_SALT
	return hash("\n".join(layout.rows)) ^ (journey_index * 7919) ^ SEED_SALT


## The band: every shallows cell within `tiles` steps of a beach cell, in reading order. A cell
## something stands on (a pick-up, a drinking spot, a tide pool) keeps its water.
static func cells(built: IslandLayout, tiles: int) -> Array[Vector2i]:
	var band: Array[Vector2i] = []
	if built == null or tiles <= 0:
		return band
	var kept: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in _standing(built):
		kept[cell] = true
	var depth: Dictionary[Vector2i, int] = {}
	var queue: Array[Vector2i] = []
	for cell: Vector2i in built.terrain.cells:
		if built.terrain.cells[cell] == DataEnums.Terrain.BEACH:
			depth[cell] = 0
			queue.append(cell)
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		if depth[cell] >= tiles:
			continue
		for step: Vector2i in STEPS:
			var next: Vector2i = cell + step
			if depth.has(next) or built.terrain.cells.get(next, DataEnums.Terrain.DEEP) != DataEnums.Terrain.SHALLOWS or kept.has(next):
				continue
			depth[next] = depth[cell] + 1
			queue.append(next)
			band.append(next)
	band.sort_custom(_reading_order)
	return band


## los-mangles: the mangrove's rim, which the high tide floods: every mangrove cell within `tiles`
## steps of the sea (shallows or deep), in reading order. Ground within a tile of anything that stands
## on the island, of a route's start (the skiff) or of a POI keeps its roots dry. Empty on an island
## with no mangrove.
static func mangrove_rim(built: IslandLayout, tiles: int) -> Array[Vector2i]:
	var rim: Array[Vector2i] = []
	if built == null or tiles <= 0:
		return rim
	var kept: Dictionary[Vector2i, bool] = {}
	var anchors: Array[Vector2i] = _standing(built)
	anchors.append_array(built.route_starts.values())
	anchors.append_array(built.poi_cells.values())
	for cell: Vector2i in anchors:
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				kept[cell + Vector2i(dx, dy)] = true
	var depth: Dictionary[Vector2i, int] = {}
	var queue: Array[Vector2i] = []
	for cell: Vector2i in built.terrain.cells:
		if TerrainQuery.is_water(built.terrain.cells[cell]):
			depth[cell] = 0
			queue.append(cell)
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		if depth[cell] >= tiles:
			continue
		for step: Vector2i in STEPS:
			var next: Vector2i = cell + step
			if depth.has(next) or built.terrain.cells.get(next, DataEnums.Terrain.DEEP) != DataEnums.Terrain.MANGROVE:
				continue
			depth[next] = depth[cell] + 1
			queue.append(next)
			if not kept.has(next):
				rim.append(next)
	rim.sort_custom(_reading_order)
	return rim


## The shade the tide opens its chamber beside: the island's own shaded cells that lie on rock (the cave of the reef
## and of El Loco's key; the coast cay's guard post, its village's houses and the lighthouse keeper's, where
## TideKeeper.in_cave is false). Empty on an island with none (the sandbar's shade is a hut on sand).
## una-vez-por-viaje: neither a route's starter (the car run aground) nor what a dressing shades opens one, whatever
## ground its shade falls on.
static func cave_cells(built: IslandLayout) -> Array[Vector2i]:
	var cave: Array[Vector2i] = []
	if built == null:
		return cave
	for cell: Vector2i in built.shelter_cells:
		if built.terrain.cells.get(cell, DataEnums.Terrain.DEEP) != DataEnums.Terrain.ROCK:
			continue
		var started: bool = built.route_starts.values().any(func(start: Vector2i) -> bool: return maxi(absi(cell.x - start.x), absi(cell.y - start.y)) <= STARTER_ROOF_TILES)
		if not started:
			cave.append(cell)
	cave.sort_custom(_reading_order)
	return cave


## la-cueva-se-ve: the whole roof of the cave of `built`: the cells of cave_cells and the shaded ones joined to
## them (the reef's cave shades three tiles by three, whatever sand or scrub lies among its rock), in reading
## order. Empty with no cave.
static func cave_roof(built: IslandLayout) -> Array[Vector2i]:
	var roof: Array[Vector2i] = cave_cells(built)
	var next: int = 0
	while next < roof.size():
		var at: Vector2i = roof[next]
		next += 1
		for step: Vector2i in STEPS:
			if built.shelter_cells.has(at + step) and not roof.has(at + step):
				roof.append(at + step)
	roof.sort_custom(_reading_order)
	return roof


## la-cueva-se-ve: the ground that the rock over the cave of `built` hides from whoever looks: BEHIND_ROWS rows up
## from its back row and BEHIND_SIDE cells past each side.
static func behind_cave(built: IslandLayout) -> Dictionary[Vector2i, bool]:
	var hidden: Dictionary[Vector2i, bool] = {}
	var roof: Array[Vector2i] = cave_roof(built)
	for cell: Vector2i in roof:
		if roof.has(cell + Vector2i.UP):
			continue
		for up: int in range(1, BEHIND_ROWS + 1):
			for side: int in range(-BEHIND_SIDE, BEHIND_SIDE + 1):
				if not roof.has(cell + Vector2i(side, -up)):
					hidden[cell + Vector2i(side, -up)] = true
	return hidden


## The inner chamber beside the shade of `cave_cells` for `chamber_seed`: up to `chamber_cells` joined rock cells
## between the tuning's distances from that shade, reachable on foot from the first landing cell and clear
## of everything that stands on the island. Empty with no such shade or no room. The first cell holds the
## cache. la-cueva-se-ve: never behind the cave's rock, where nobody would see it, unless there is no other room.
static func chamber(built: IslandLayout, tuning: TideTuning, chamber_seed: int) -> Array[Vector2i]:
	var picked: Array[Vector2i] = []
	var cave: Array[Vector2i] = cave_cells(built)
	if cave.is_empty() or tuning == null or tuning.chamber_cells <= 0 or built.landing_cells().is_empty():
		return picked
	var blocked: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in _standing(built):
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				blocked[cell + Vector2i(dx, dy)] = true
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.landing_cells()[0])
	var free: Array[Vector2i] = []
	var hidden: Array[Vector2i] = []
	var behind: Dictionary[Vector2i, bool] = behind_cave(built)
	for cell: Vector2i in walk:
		if built.terrain.cells[cell] != DataEnums.Terrain.ROCK or blocked.has(cell) or built.terrain.is_roofed(cell):
			continue
		var near: int = _nearest(cell, cave)
		if near >= tuning.chamber_min_tiles and near <= tuning.chamber_max_tiles:
			(hidden if behind.has(cell) else free).append(cell)
	if free.is_empty():
		free = hidden
	if free.is_empty():
		return picked
	free.sort_custom(_reading_order)
	var rng := RandomNumberGenerator.new()
	rng.seed = chamber_seed
	picked.append(free[rng.randi_range(0, free.size() - 1)])
	while picked.size() < tuning.chamber_cells:
		var next: Array[Vector2i] = []
		for cell: Vector2i in free:
			if picked.has(cell):
				continue
			for step: Vector2i in STEPS:
				if picked.has(cell + step):
					next.append(cell)
					break
		if next.is_empty():
			break
		picked.append(next[rng.randi_range(0, next.size() - 1)])
	return picked


## Where the tide mark stands: the first walkable cell beside the chamber that is not part of it,
## in reading order; NO_CELL with no chamber. la-cueva-se-ve: one in plain sight before one behind the cave's rock.
static func mark_cell(built: IslandLayout, chamber_cells: Array[Vector2i]) -> Vector2i:
	var beside: Array[Vector2i] = []
	for cell: Vector2i in chamber_cells:
		for step: Vector2i in STEPS:
			var next: Vector2i = cell + step
			if chamber_cells.has(next) or beside.has(next):
				continue
			var ground: DataEnums.Terrain = built.terrain.cells.get(next, DataEnums.Terrain.DEEP)
			if ground == DataEnums.Terrain.ROCK or IslandLayout.LAND.has(ground):
				beside.append(next)
	if beside.is_empty():
		return NO_CELL
	beside.sort_custom(_reading_order)
	var behind: Dictionary[Vector2i, bool] = behind_cave(built)
	for cell: Vector2i in beside:
		if not behind.has(cell):
			return cell
	return beside[0]


# Everything that stands on the island (the same list the buried caches keep clear of).
static func _standing(built: IslandLayout) -> Array[Vector2i]:
	var taken: Array[Vector2i] = [built.solo_spawn, built.workbench, built.raft_site, built.chest]
	taken.append_array(built.coop_spawns)
	taken.append_array(built.palms)
	taken.append_array(built.tide_pools)
	taken.append_array(built.drink_spots)
	for list: Array[Dictionary] in [built.pickups, built.signs, built.decor]:
		for entry: Dictionary in list:
			taken.append(entry["cell"])
	return taken


# Chebyshev distance in tiles from `cell` to the nearest of `others`.
static func _nearest(cell: Vector2i, others: Array[Vector2i]) -> int:
	var best: int = 1 << 20
	for other: Vector2i in others:
		best = mini(best, maxi(absi(cell.x - other.x), absi(cell.y - other.y)))
	return best


static func _reading_order(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)

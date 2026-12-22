class_name FreighterPainter
extends RefCounted
## el-casco-por-dentro (island-generation "The freighter's hull"): the FREIGHTER painter. The reef's own
## land, shore and scrub (ReefRingPainter.paint) are moved west until the land meets the margin, so the
## sea lies open east of it; then the chain's ship (ChainData.hull, a HullPlanData) is laid across the
## east coast: her broken bow on the rock, her stern in deep water. The plan's cells become bulkheads,
## decks, rotten plates, the reef under the bow and the flooded engine room. Integer maths only.

const T := DataEnums.Terrain
## The ship's berth keeps this many open cells to the grid's edge on every side.
const EDGE_CELLS: int = 6
## How many berths, nearest the middle of the land's east end first, the draw picks from.
const BERTH_CHOICES: int = 3
## Land asked for west of the broken bow, so a party walks straight in, and deep water asked for east
## of the torn stern, so the sea does.
const DOORSTEP: int = 2


## Paints one attempt: what ReefRingPainter.paint returns, with `terrain`, `to_water`, `lee_coast` and
## `land_count` as they are with the ship on it, plus `anchors` (POI id -> its cell: the chain's
## signature on the plan's anchor), `rooms` (room id -> its cells), `signs` ({cell, sign} for each of the
## plan's scrawls, by spot name) and `hull_origin` (the plan's first cell). With no room for her the attempt fails and nothing is painted.
static func paint(chain: ChainData, land_rng: RandomNumberGenerator, bands_rng: RandomNumberGenerator) -> Dictionary:
	var painted: Dictionary = ReefRingPainter.paint(chain, land_rng, bands_rng)
	var failures: PackedStringArray = painted["failures"]
	if not failures.is_empty():
		return painted
	var grid: IslandGrid = painted["grid"]
	var plan: HullPlanData = chain.hull
	if plan == null:
		failures.append("hull: the chain has no plan")
		return _failed(painted, failures)
	var by: int = _first_land_column(grid, painted["terrain"]) - chain.edge_margin_tiles
	var terrain: PackedInt32Array = moved_west(grid, painted["terrain"], by, T.DEEP)
	painted["lee_coast"] = moved_west(grid, painted["lee_coast"], by, 0)
	var berths: Array[Vector2i] = berths_of(grid, terrain, plan)
	if berths.is_empty():
		failures.append("hull: no berth across the east coast")
		return _failed(painted, failures)
	var origin: Vector2i = berths[land_rng.randi_range(0, mini(BERTH_CHOICES, berths.size()) - 1)]
	var rooms: Dictionary[StringName, Array] = stamp(grid, terrain, plan, origin, land_rng)
	var water := grid.filled(0)
	var land_count: int = 0
	for i: int in terrain.size():
		if TerrainQuery.is_water(terrain[i] as DataEnums.Terrain):
			water[i] = 1
		elif PoiPlacer.LAND_TERRAIN.has(terrain[i]):
			land_count += 1
	painted["terrain"] = terrain
	painted["land_count"] = land_count
	painted["to_water"] = grid.chebyshev_from(water)
	painted["anchors"] = {chain.signature_poi_id: origin + plan.spot(&"anchor")}
	painted["rooms"] = rooms
	painted["signs"] = _signs_of(plan, origin)
	painted["set_piece_cells"] = plan.set_piece_cells(origin + plan.spot(&"anchor"))
	painted["hull_origin"] = origin
	return painted


## `cells` moved `by` columns west (east when negative); the columns the move opens hold `fill`.
static func moved_west(grid: IslandGrid, cells: PackedInt32Array, by: int, fill: int) -> PackedInt32Array:
	var out := grid.filled(fill)
	for y: int in grid.height:
		for x: int in grid.width:
			var from: int = x + by
			if from >= 0 and from < grid.width:
				out[y * grid.width + x] = cells[y * grid.width + from]
	return out


## Every origin the plan may be laid at, the nearest to the middle of the coast first (ties in reading
## order): the whole ship EDGE_CELLS inside the grid, every cell of her ground rooms and the DOORSTEP
## cells west of her open bow on land, and every flooded cell of hers and the DOORSTEP cells east of
## her open stern in deep water already.
static func berths_of(grid: IslandGrid, terrain: PackedInt32Array, plan: HullPlanData) -> Array[Vector2i]:
	var size: Vector2i = plan.size()
	var ground: Array[Vector2i] = []
	for room: StringName in plan.ground_rooms:
		for cell: Vector2i in plan.cells_of(room):
			ground.append(cell)
			if cell.x == 0:
				for k: int in range(1, DOORSTEP + 1):
					ground.append(cell + Vector2i(-k, 0))
	var flooded: Array[Vector2i] = []
	for y: int in size.y:
		for x: int in size.x:
			if plan.rows[y][x] != HullPlanData.FLOODED:
				continue
			flooded.append(Vector2i(x, y))
			if x == size.x - 1:
				for k: int in range(1, DOORSTEP + 1):
					flooded.append(Vector2i(x + k, y))
	var found: Array[Vector2i] = []
	var rows: int = 0
	var count: int = 0
	for i: int in terrain.size():
		if not TerrainQuery.is_water(terrain[i] as DataEnums.Terrain):
			rows += i / grid.width
			count += 1
	var middle: int = rows / maxi(count, 1)
	for y: int in range(EDGE_CELLS, grid.height - EDGE_CELLS - size.y + 1):
		for x: int in range(EDGE_CELLS, grid.width - EDGE_CELLS - size.x + 1):
			var origin := Vector2i(x, y)
			if _all(grid, terrain, origin, ground, false) and _all(grid, terrain, origin, flooded, true):
				found.append(origin)
	found.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da: int = absi(a.y + size.y / 2 - middle)
		var db: int = absi(b.y + size.y / 2 - middle)
		if da != db:
			return da < db
		return a.y < b.y or a.y == b.y and a.x < b.x)
	return found


## Lays `plan` at `origin` on `terrain`, drawing each `?` plate in reading order with `rng`. Returns
## room id -> its island cells, in reading order.
static func stamp(grid: IslandGrid, terrain: PackedInt32Array, plan: HullPlanData, origin: Vector2i, rng: RandomNumberGenerator) -> Dictionary[StringName, Array]:
	var rooms: Dictionary[StringName, Array] = {}
	for y: int in plan.rows.size():
		for x: int in plan.rows[y].length():
			var cell: Vector2i = origin + Vector2i(x, y)
			var i: int = grid.index_of(cell)
			match plan.rows[y][x]:
				HullPlanData.OUTSIDE:
					pass
				HullPlanData.WALL:
					terrain[i] = T.BULKHEAD
				HullPlanData.ROTTEN:
					terrain[i] = T.ROTTEN_DECK
				HullPlanData.MAYBE_ROTTEN:
					terrain[i] = T.ROTTEN_DECK if IslandSeeds.roll(rng, plan.rotten_chance) else T.WRECK_INTERIOR
				HullPlanData.FLOODED:
					terrain[i] = T.DEEP
				_:
					var room: StringName = plan.room_at(Vector2i(x, y))
					terrain[i] = plan.ground_terrain if plan.ground_rooms.has(room) else T.WRECK_INTERIOR
					if not rooms.has(room):
						rooms[room] = []
					rooms[room].append(cell)
	return rooms


static func _signs_of(plan: HullPlanData, origin: Vector2i) -> Array[Dictionary]:
	var names: Array[String] = []
	for spot_name: StringName in plan.signs:
		names.append(String(spot_name))
	names.sort()
	var signs: Array[Dictionary] = []
	for spot_name: String in names:
		signs.append({"cell": origin + plan.spot(StringName(spot_name)), "sign": plan.signs[StringName(spot_name)]})
	return signs


static func _first_land_column(grid: IslandGrid, terrain: PackedInt32Array) -> int:
	for x: int in grid.width:
		for y: int in grid.height:
			if not TerrainQuery.is_water(terrain[y * grid.width + x] as DataEnums.Terrain):
				return x
	return 0


# Whether every one of `cells`, from `origin`, is deep water (`deep`) or is land.
static func _all(grid: IslandGrid, terrain: PackedInt32Array, origin: Vector2i, cells: Array[Vector2i], deep: bool) -> bool:
	for offset: Vector2i in cells:
		var cell: Vector2i = origin + offset
		if not grid.has(cell):
			return false
		var kind := terrain[grid.index_of(cell)] as DataEnums.Terrain
		if kind != T.DEEP if deep else TerrainQuery.is_water(kind):
			return false
	return true


# What an attempt that failed after the reef's painting returns: nothing painted.
static func _failed(painted: Dictionary, failures: PackedStringArray) -> Dictionary:
	return {
		"terrain": PackedInt32Array(), "grid": painted["grid"], "land_target": 0, "land_count": 0, "shore_width": 0,
		"spine_tiles": painted["spine_tiles"], "rolled_tiles": painted["rolled_tiles"], "to_water": PackedInt32Array(),
		"lee_coast": PackedInt32Array(), "failures": failures,
	}

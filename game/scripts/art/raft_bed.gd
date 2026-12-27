class_name RaftBed
extends RefCounted
## la-balsa-de-verdad (art-pass "Raft site and raft"): where a raft drawn ashore lies: which side of its site it
## leans to, how far south of it, and the cells its picture covers. It reads the ground the island was built with,
## never the tide's: a beached raft does not move when the water does, and every peer has it on the same side
## whenever they arrived. A palm or a place that stands on that ground is kept out from under it.

## The cells the raft's picture covers from its site, toward the land and away from us, and how many rows
## south of its site it may lie (`drop`).
const COLUMNS: int = 6
const ROWS: int = 3
const DROP_ROWS: int = 2
const AIM_IN_PX: float = 8.0
## Where a raft is built, and land with bushes or trees on it, no bed for one while the other side is open.
const SANDS: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SHINGLE]
const BUSHES: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.MANGROVE, DataEnums.Terrain.SCRUB, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CASUARINA,
]
## What a bed mostly on land is worth over one it would hang half off, and what each thing that stands where the
## picture would lie takes from it: more than all its sand gives, so a clear bed is always the better one.
const ON_LAND: int = 2000
const SAND_WORTH: int = 20
const IN_THE_WAY: int = 400


## Which way the raft or its site leans toward land from its cell `cell`: -1 (west) when only the west neighbour
## is land, 1 (east) when only the east one is, 0 when neither. With land on both sides, toward the better bed
## (`_worth`: nothing standing in it, then sand, then rock, then bushes), west on a tie.
static func side(terrain: TerrainQuery, cell: Vector2i) -> int:
	var ground: TerrainQuery = built(terrain)
	var west: bool = not TerrainQuery.is_water(ground.terrain_at(cell + Vector2i.LEFT))
	var east: bool = not TerrainQuery.is_water(ground.terrain_at(cell + Vector2i.RIGHT))
	if west and east:
		return 1 if _worth(ground, cell, 1) > _worth(ground, cell, -1) else -1
	return -1 if west else 1 if east else 0


## How many rows south of its site the raft, its site and its fittings are drawn. The picture is six tiles long
## and three deep, standing on the site's row: on a shore that looks north it would lie out on the water. There it
## lies the fewest rows south, up to DROP_ROWS, that put the most of it on land with nothing standing in it; where
## two thirds of it are on land already, and nothing stands there, it stays. `way` is `side`'s.
static func drop(terrain: TerrainQuery, cell: Vector2i, way: int) -> int:
	var ground: TerrainQuery = built(terrain)
	var best: int = 0
	var most: int = 0
	for rows: int in DROP_ROWS + 1:
		var bed: Array[Vector2i] = cells(cell, way, rows)
		var land: int = 0
		for at: Vector2i in bed:
			land += int(not TerrainQuery.is_water(ground.terrain_at(at)))
		var in_the_way: int = _standing(ground, cell, way, rows)
		if rows == 0 and in_the_way == 0 and land * 3 >= bed.size() * 2:
			return 0
		var good: int = maxi(land - in_the_way * ROWS * 2, 0)
		if good > most:
			best = rows
			most = good
	return best


## The cells the picture covers from its site at `cell`, leaning to `way` (`side`) and lying `rows` south of it.
static func cells(cell: Vector2i, way: int, rows: int) -> Array[Vector2i]:
	var under: Array[Vector2i] = []
	for along: int in COLUMNS:
		for up: int in ROWS:
			under.append(cell + Vector2i(along * way if way != 0 else along - COLUMNS / 2, rows - up))
	return under


## The cells the raft of a site at `cell` is drawn over on `terrain`; none for an island with no site.
static func under(terrain: TerrainQuery, cell: Vector2i) -> Array[Vector2i]:
	if cell.x < 0:
		return []
	var way: int = side(terrain, cell)
	return cells(cell, way, drop(terrain, cell, way))


## primero-el-remiendo: how far the spot `at` of `terrain` (its own pixels) is from the raft drawn for a site at
## `cell`: 0 on any of the cells it covers, the deck's far side and its far end like the site's own.
static func distance_to(terrain: TerrainQuery, cell: Vector2i, at: Vector2) -> float:
	var whole: Rect2 = deck(terrain, cell)
	return at.distance_to(at.clamp(whole.position, whole.end)) if whole.has_area() else INF


## The ground the raft of a site at `cell` is drawn over on `terrain` (its own pixels); empty with no site.
static func deck(terrain: TerrainQuery, cell: Vector2i) -> Rect2:
	var bed: Array[Vector2i] = under(terrain, cell)
	if bed.is_empty():
		return Rect2()
	var whole: Rect2i = Rect2i(bed[0], Vector2i.ONE).merge(Rect2i(bed[bed.size() - 1], Vector2i.ONE))
	return Rect2(whole.position * IslandLayout.TILE, whole.size * IslandLayout.TILE)


## de-la-mano-al-sitio: the point of the middle row of the raft drawn for a site at `cell` that is nearest `at`
## (`terrain`'s own pixels), AIM_IN_PX in from its ends: what somebody who works on it looks at.
static func nearest_to(terrain: TerrainQuery, cell: Vector2i, at: Vector2) -> Vector2:
	var whole: Rect2 = deck(terrain, cell)
	if not whole.has_area():
		return at
	return Vector2(clampf(at.x, whole.position.x + AIM_IN_PX, whole.end.x - AIM_IN_PX), whole.get_center().y)


## The ground as the island was built, whatever the tide has made of `terrain` since.
static func built(terrain: TerrainQuery) -> TerrainQuery:
	var grid := terrain as GridTerrain
	return grid.built if grid != null and grid.built != null else terrain


# How good a bed the ground on `way` of `cell` is where the picture would lie. One it would hang half off counts
# only its land; on any other what tells is what stands in it, then how much is sand, then how much is free of
# bushes.
static func _worth(ground: TerrainQuery, cell: Vector2i, way: int) -> int:
	var rows: int = drop(ground, cell, way)
	var bed: Array[Vector2i] = cells(cell, way, rows)
	var land: int = 0
	var sand: int = 0
	var open: int = 0
	for at: Vector2i in bed:
		var kind: DataEnums.Terrain = ground.terrain_at(at)
		if not TerrainQuery.is_water(kind):
			land += 1
			sand += int(SANDS.has(kind))
			open += int(not BUSHES.has(kind))
	return land if land * 2 < bed.size() else maxi(ON_LAND + sand * SAND_WORTH + open - _standing(ground, cell, way, rows) * IN_THE_WAY, bed.size())


# On how many of the cells under the picture something stands for good. Its far column is only the end of a tube:
# a palm there stands beside the raft.
static func _standing(ground: TerrainQuery, cell: Vector2i, way: int, rows: int) -> int:
	var grid := ground as GridTerrain
	if grid == null or grid.standing.is_empty():
		return 0
	var far: int = cell.x + (way * (COLUMNS - 1) if way != 0 else -COLUMNS / 2)
	return cells(cell, way, rows).filter(func(at: Vector2i) -> bool: return at.x != far and grid.standing.has(at)).size()

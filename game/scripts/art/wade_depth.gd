class_name WadeDepth
extends RefCounted
## del-agua-a-la-balsa (art-pass "Into the water and out of it"): how deep a body in the shallows stands, from
## the ground there is. A person stands on the bottom in the shallows (TerrainQuery.stands_in), so near the sand
## it is drawn wading, deeper the farther it is from dry ground, and swimming where the water takes it. Pure:
## every peer has the ground and the place, so all of them draw the same.

const TILE_PX: float = 16.0
## Dry ground farther than this many tiles off makes no shallows to stand in.
const REACH: int = 2


## How many px lower than on dry ground a body at `at` (in the px of `terrain`'s cells) is drawn: 0 out of the
## water, WaterTuning.SWIM_SINK where it swims.
static func sink_at(terrain: TerrainQuery, at: Vector2, tuning: WaterTuning) -> int:
	if terrain == null or tuning == null:
		return 0
	var cell := Vector2i((at / TILE_PX).floor())
	var ground: DataEnums.Terrain = terrain.terrain_at(cell)
	if not TerrainQuery.is_water(ground):
		return 0
	if not TerrainQuery.stands_in(ground):
		# Sand goes on down under the water a few steps; a rock, a deck or a cliff does not.
		return tuning.slope_sink(shore_px(terrain, at, cell, true))
	return tuning.wade_sink(shore_px(terrain, at, cell))


## How deep `body`, whose state swims, stands or swims by its own ground and place. One on dry ground is stepping out,
## or has no water near to go by at all (`by_water`): then it swims.
static func depth_of(body: PlayerBody, tuning: WaterTuning) -> int:
	if TerrainQuery.is_water(body.terrain.terrain_at(body.cell())):
		return sink_at(body.terrain, body.global_position + body.drawn_off, tuning)
	return 0 if by_water(body) else WaterTuning.SWIM_SINK


## Whether there is water where `body` is or beside it.
static func by_water(body: PlayerBody) -> bool:
	var cell: Vector2i = body.cell()
	if TerrainQuery.is_water(body.terrain.terrain_at(cell)):
		return true
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			if TerrainQuery.is_water(body.terrain.terrain_at(cell + Vector2i(x, y))):
				return true
	return false


## The px from `at` to the nearest dry cell round `cell` (of sand alone, with `sand`), INF with none in reach.
static func shore_px(terrain: TerrainQuery, at: Vector2, cell: Vector2i, sand: bool = false) -> float:
	var best: float = INF
	for y: int in range(-REACH, REACH + 1):
		for x: int in range(-REACH, REACH + 1):
			var there: Vector2i = cell + Vector2i(x, y)
			var from: Vector2 = Vector2(there) * TILE_PX
			var gap: float = at.distance_squared_to(at.clamp(from, from + Vector2(TILE_PX, TILE_PX)))
			if gap >= best:
				continue
			var ground: DataEnums.Terrain = terrain.terrain_at(there)
			if (ground == DataEnums.Terrain.BEACH) if sand else not TerrainQuery.is_water(ground):
				best = gap
	return sqrt(best)

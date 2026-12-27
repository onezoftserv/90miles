class_name SmokeTell
extends RefCounted
## la-candela-viva (art-pass "Smoke tells the truth"): whether a fire's smoke is seen from the sea, worked out
## on every peer from the ground it has, so a tall column stands where the patrol's rule makes a fire give its
## people away and nowhere else. The rule is PatrolTriggers.smoke_qualifies, which only the host holds (it
## measures the whole island); this looks no further than the rule's own reach round one cell and gives the same
## answer. Drawing only: no rule asks it.

const STEPS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
## No sea within the reach asked for.
const FAR: float = INF


## Whether smoke from `cell` of `terrain` is seen from the sea in `phase` (PatrolTriggers.smoke_qualifies).
static func seen_from_sea(terrain: TerrainQuery, cell: Vector2i, phase: DataEnums.DayPhase, patrol: PatrolData = null) -> bool:
	var rule: PatrolData = patrol if patrol != null else PatrolData.new()
	return seen_at(sea_tiles(terrain, cell, rule.smoke_shore_tiles_day), as_built(terrain).is_roofed(cell), phase, rule)


## The same for a cell `to_sea` tiles from the sea, under a roof or not.
static func seen_at(to_sea: float, roofed: bool, phase: DataEnums.DayPhase, rule: PatrolData) -> bool:
	if phase == DataEnums.DayPhase.DAY:
		return to_sea <= rule.smoke_shore_tiles_day
	return not roofed and to_sea <= rule.smoke_shore_tiles_night


## Tiles from the middle of `cell` to the middle of the nearest sea cell (deep or shallow water joined to the
## map's edge), FAR when there is none within `reach`; 0 on water, as PatrolTriggers.distance_at answers.
static func sea_tiles(terrain: TerrainQuery, cell: Vector2i, reach: float) -> float:
	var ground: TerrainQuery = as_built(terrain)
	if TerrainQuery.is_water(ground.terrain_at(cell)):
		return 0.0
	var near: Array[Vector2i] = []
	var span: int = ceili(reach)
	for y: int in range(-span, span + 1):
		for x: int in range(-span, span + 1):
			if x * x + y * y <= reach * reach and _open_water(ground, cell + Vector2i(x, y)):
				near.append(Vector2i(x, y))
	near.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.length_squared() < b.length_squared())
	var pond: Dictionary[Vector2i, bool] = {}
	for step: Vector2i in near:
		if not pond.has(cell + step) and _joins_the_sea(ground, cell + step, pond):
			return sqrt(float(step.length_squared()))
	return FAR


## The ground as built, whatever the tide does to the live one: what the patrol's rule is measured on.
static func as_built(terrain: TerrainQuery) -> TerrainQuery:
	var grid := terrain as GridTerrain
	return grid.built if grid != null and grid.built != null else terrain


static func _open_water(ground: TerrainQuery, cell: Vector2i) -> bool:
	var grid := ground as GridTerrain
	if grid != null and not grid.cells.has(cell):
		return false
	var kind: DataEnums.Terrain = ground.terrain_at(cell)
	return kind == DataEnums.Terrain.DEEP or kind == DataEnums.Terrain.SHALLOWS


# Whether the open water of `from` reaches the map's edge: straight out in one of the four ways (nearly every
# beach), else by a flood. A pond's cells are written in `pond`, so its other cells are not asked again.
static func _joins_the_sea(ground: TerrainQuery, from: Vector2i, pond: Dictionary[Vector2i, bool]) -> bool:
	var grid := ground as GridTerrain
	if grid == null:
		return false
	for way: Vector2i in STEPS:
		var at: Vector2i = from
		while _open_water(ground, at):
			at += way
		if not grid.cells.has(at):
			return true
	var queue: Array[Vector2i] = [from]
	var seen: Dictionary[Vector2i, bool] = {from: true}
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for way: Vector2i in STEPS:
			var next: Vector2i = cell + way
			if not grid.cells.has(next):
				return true
			if not seen.has(next) and _open_water(ground, next):
				seen[next] = true
				queue.append(next)
	pond.merge(seen)
	return false

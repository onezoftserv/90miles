class_name Bulkheads
extends RefCounted
## el-casco-por-dentro (player-movement "Bulkheads stop a step"): what a wall does to a body's step.
## Pure: the ground, where the feet are and the motion in, the motion the walls allow out, so the host
## and a client replaying its own intents agree on every step. Nothing but a cell that
## TerrainQuery.blocks stops anything, so ground without walls gives every motion back as it came.

const TILE: float = IslandLayout.TILE
## Half the feet's box, in px: 10 wide and 6 deep.
const FEET: Vector2 = Vector2(5.0, 3.0)
## The longest stretch of a step taken at once, in px: under a tile, so no step jumps a wall.
const STRIDE_PX: float = 6.0
## The feet stop this short of a wall, so a body beside one is never in it by a rounding.
const SKIN_PX: float = 0.01


## The part of `motion` (px) that feet at `from` (px, in the ground's coordinates) can take on
## `ground`: each stretch goes one axis at a time, so a slanted step slides along the wall it meets.
## Feet whose own cell is a wall (put there by something other than a step) walk out freely.
static func clip(ground: TerrainQuery, from: Vector2, motion: Vector2) -> Vector2:
	if ground == null or motion == Vector2.ZERO:
		return motion
	if not _near_wall(ground, from, motion) or TerrainQuery.blocks(ground.terrain_at(CreatureNav.cell_of(from))):
		return motion
	var stretches: int = maxi(1, ceili(maxf(absf(motion.x), absf(motion.y)) / STRIDE_PX))
	var stretch: Vector2 = motion / float(stretches)
	var at: Vector2 = from
	for k: int in stretches:
		at.x = _along(ground, at, stretch.x, Vector2.AXIS_X)
		at.y = _along(ground, at, stretch.y, Vector2.AXIS_Y)
	return at - from


## The nearest point to `at` where a thing can lie: `at` itself off the walls, else the middle of the
## nearest cell round it (up to `reach` cells away, ties in reading order) that is no wall and not deep
## water; `at` again when there is none.
static func clear_of(ground: TerrainQuery, at: Vector2, reach: int = 3) -> Vector2:
	var here: Vector2i = CreatureNav.cell_of(at)
	if ground == null or not TerrainQuery.blocks(ground.terrain_at(here)):
		return at
	var best: Vector2 = at
	var nearest: float = INF
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var cell := here + Vector2i(dx, dy)
			var kind: DataEnums.Terrain = ground.terrain_at(cell)
			if TerrainQuery.blocks(kind) or kind == DataEnums.Terrain.DEEP:
				continue
			var gap: float = CreatureNav.center_of(cell).distance_squared_to(at)
			if gap < nearest:
				nearest = gap
				best = CreatureNav.center_of(cell)
	return best


# Whether any wall lies in the box the whole step sweeps: most steps are nowhere near one.
static func _near_wall(ground: TerrainQuery, from: Vector2, motion: Vector2) -> bool:
	var to: Vector2 = from + motion
	var first: Vector2i = CreatureNav.cell_of(from.min(to) - FEET)
	var last: Vector2i = CreatureNav.cell_of(from.max(to) + FEET)
	for y: int in range(first.y, last.y + 1):
		for x: int in range(first.x, last.x + 1):
			if TerrainQuery.blocks(ground.terrain_at(Vector2i(x, y))):
				return true
	return false


# Where feet at `at` are on `axis` after `by` px along it: short of the first wall their leading edge
# would enter. A wall their box already overlaps (they came out of one) does not hold them.
static func _along(ground: TerrainQuery, at: Vector2, by: float, axis: int) -> float:
	var goal: float = at[axis] + by
	if by == 0.0:
		return goal
	var across: int = 1 - axis
	var edge: float = signf(by) * FEET[axis]
	var line: int = floori((goal + edge) / TILE)
	if line == floori((at[axis] + edge) / TILE):
		return goal
	for side: int in range(floori((at[across] - FEET[across]) / TILE), floori((at[across] + FEET[across]) / TILE) + 1):
		var cell := Vector2i(line, side) if axis == Vector2.AXIS_X else Vector2i(side, line)
		if not TerrainQuery.blocks(ground.terrain_at(cell)):
			continue
		var face: float = float(line) * TILE if by > 0.0 else float(line + 1) * TILE
		return face - edge - signf(by) * SKIN_PX
	return goal

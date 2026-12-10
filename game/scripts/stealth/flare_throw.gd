class_name FlareThrow
extends RefCounted
## bengala: where a thrown flare lands, worked out on the host from the thrower's place and facing
## (the client sends neither: the host knows both). The flare flies `throw_tiles` along the facing
## and lands on the farthest dry point of that line; with no dry point on it, it lands at the
## thrower's feet when they stand on dry land, and is lost when they do not. Pure.

const TILE: float = 16.0
## What `landing` answers when the flare is lost to the water.
const NO_SPOT: Vector2 = Vector2(-1.0, -1.0)


## The landing spot in pixels for a throw from `from_px` along `facing`, or NO_SPOT.
static func landing(from_px: Vector2, facing: Vector2, throw_tiles: float, terrain: TerrainQuery, sample_tiles: float = 0.25) -> Vector2:
	var best: Vector2 = from_px if _dry(terrain, from_px) else NO_SPOT
	if facing == Vector2.ZERO or throw_tiles <= 0.0 or not facing.is_finite():
		return best
	var dir: Vector2 = facing.normalized()
	var step: float = maxf(sample_tiles, 0.05)
	var steps: int = int(floor(throw_tiles / step + 0.000001))
	for i: int in range(1, steps + 1):
		var at: Vector2 = from_px + dir * (float(i) * step * TILE)
		if _dry(terrain, at):
			best = at
	return best


static func _dry(terrain: TerrainQuery, at_px: Vector2) -> bool:
	if terrain == null:
		return true
	var cell := Vector2i(floori(at_px.x / TILE), floori(at_px.y / TILE))
	return not TerrainQuery.is_water(terrain.terrain_at(cell))

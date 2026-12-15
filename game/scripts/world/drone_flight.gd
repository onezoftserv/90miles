class_name DroneFlight
extends RefCounted
## el-dron (island-generation "The drone over the far islands", design D4): the drone's flight, a pure
## function of the point it came for, its heading, its turn and the tuning. In along the heading from
## `leg_tiles` beyond its circle, round the circle (`circle_tiles` about the point) for `circle_s`, then
## off along the heading for `leg_tiles` beyond the circle's radius, at `speed_tiles_s` throughout.
## Every peer flies the same path from the same three values. Points are in session space (the island's
## pixels): the point on the ground under the drone, which is where it sees from and where its shadow
## lies.

const TILE: float = 16.0
## The circle is never smaller than this, in pixels.
const MIN_RADIUS_PX: float = 1.0

## The point it came for, in session space.
var point: Vector2 = Vector2.ZERO
## Radians: the way it flies in and out.
var heading: float = 0.0
## 1 or -1: the way round the circle.
var turn: int = 1
var tuning: DroneTuning = null


## The flight over `at` with `angle` and `way` (1 or -1; anything else reads as 1), by `of_tuning` (the
## game's tuning when null).
static func make(at: Vector2, angle: float, way: int, of_tuning: DroneTuning = null) -> DroneFlight:
	var flight := DroneFlight.new()
	flight.point = at
	flight.heading = angle
	flight.turn = -1 if way == -1 else 1
	flight.tuning = of_tuning if of_tuning != null else DroneTuning.standard()
	return flight


## Pixels a second.
func speed_px() -> float:
	return maxf(tuning.speed_tiles_s, 0.01) * TILE


func radius_px() -> float:
	return maxf(tuning.circle_tiles * TILE, MIN_RADIUS_PX)


func leg_px() -> float:
	return maxf(tuning.leg_tiles, 0.0) * TILE


## Seconds from the start to the circle.
func in_s() -> float:
	return leg_px() / speed_px()


## Seconds from the start to the end of the circle.
func circle_end_s() -> float:
	return in_s() + maxf(tuning.circle_s, 0.0)


## Seconds from the start until it has flown off.
func duration_s() -> float:
	return circle_end_s() + (leg_px() + radius_px()) / speed_px()


## Whether the pass is over `flown_s` seconds into it.
func over(flown_s: float) -> bool:
	return flown_s >= duration_s()


## Whether it is circling `flown_s` seconds into the pass.
func circling(flown_s: float) -> bool:
	return flown_s >= in_s() and flown_s < circle_end_s()


## The point on the ground under the drone `flown_s` seconds into the pass (held at its ends before the
## start and after the end).
func ground_at(flown_s: float) -> Vector2:
	var t: float = clampf(flown_s, 0.0, duration_s())
	var way := Vector2.from_angle(heading)
	var radius: float = radius_px()
	var entry: Vector2 = point - way * radius
	if t <= in_s():
		return entry - way * leg_px() + way * speed_px() * t
	if t <= circle_end_s():
		return point + Vector2.from_angle(_angle_at(t)) * radius
	var leaving: Vector2 = point + Vector2.from_angle(_angle_at(circle_end_s())) * radius
	return leaving + way * speed_px() * (t - circle_end_s())


# The angle about the point at `t` seconds, on the circle: it starts where it came in (the side of the
# point it came from) and goes round at the flight's speed.
func _angle_at(t: float) -> float:
	var start: float = heading + PI
	return start + float(turn) * (speed_px() / radius_px()) * (t - in_s())

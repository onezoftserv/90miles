class_name AvionetaPass
extends RefCounted
## la-avioneta (design D3): one pass of the patrol plane, a pure function of the point it flies over, its
## way (1 east, -1 west) and the tuning: a straight line along the point's row, from `leg_tiles` before it
## to `leg_tiles` past it, after `lead_s` seconds held at its start (the first pass, heard before it is
## seen). Every peer flies the same line from the same values. Points are in session space.

const TILE: float = 16.0

enum Kind {
	## It looks for people and fires.
	LOOK,
	## It comes back over the place it saw them and drops the box.
	DROP,
}

var kind: Kind = Kind.LOOK
## The point it flies over at the middle of the pass (a drop's: where the box lands).
var point: Vector2 = Vector2.ZERO
var way: int = 1
var lead_s: float = 0.0
var tuning: AvionetaTuning = null


static func make(of_kind: Kind, at: Vector2, toward: int, lead: float, of_tuning: AvionetaTuning = null) -> AvionetaPass:
	var flight := AvionetaPass.new()
	flight.kind = of_kind
	flight.point = at
	flight.way = -1 if toward == -1 else 1
	flight.lead_s = maxf(lead, 0.0)
	flight.tuning = of_tuning if of_tuning != null else AvionetaTuning.standard()
	return flight


func speed_px() -> float:
	return maxf(tuning.speed_tiles_s, 0.01) * TILE


func leg_px() -> float:
	return maxf(tuning.leg_tiles, 0.0) * TILE


## Seconds from the start of the pass until it is over its point.
func overhead_s() -> float:
	return lead_s + leg_px() / speed_px()


## Seconds from the start of the pass to its end.
func duration_s() -> float:
	return lead_s + 2.0 * leg_px() / speed_px()


func over(flown_s: float) -> bool:
	return flown_s >= duration_s()


## The point on the ground under it `flown_s` seconds into the pass (held at its ends).
func ground_at(flown_s: float) -> Vector2:
	var along: float = clampf((flown_s - lead_s) * speed_px(), 0.0, 2.0 * leg_px()) - leg_px()
	return point + Vector2(float(way) * along, 0.0)


## How far down the box is `flown_s` seconds into a drop: 0 as it leaves the plane, 1 on the ground;
## below 0 before it falls, and always on a look.
func fall_share(flown_s: float) -> float:
	if kind != Kind.DROP or flown_s < overhead_s():
		return -1.0
	return clampf((flown_s - overhead_s()) / maxf(tuning.fall_s, 0.01), 0.0, 1.0)

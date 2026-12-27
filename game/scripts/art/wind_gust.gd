class_name WindGust
extends RefCounted
## el-tiempo-se-ve-venir: a storm's gusts. A gust is a front that crosses the island from east to west: the
## wind at a place climbs as it arrives, holds, falls off, and for a moment swings back. Pure: the same
## clock and the same place give the same wind, so the palms, the streaks, the rain and what flies in it
## answer one gust together, on every peer, with nothing sent. `period_s` has to go into the 720 s day a
## whole number of times, so the day's wrap never cuts a gust. Never instantiated. Drawing only.

const UP_S: float = 0.6
const HOLD_S: float = 1.2
const DOWN_S: float = 1.8
## After a gust what bent in it swings back past its rest by this share, for this long.
const RECOIL_S: float = 0.7
const RECOIL: float = 0.3
## The weakest gust's strength: each is between this and 1, by its number in the day.
const WEAKEST: float = 0.65
## How a gust is drawn over the view: rows this tall, each further left than the one above it as the rain
## leans, and ragged by up to this much.
const ROW_PX: int = 20
const ROW_LEAN: float = 0.5
const ROW_RAGGED_PX: int = 14
const ROWS_HASHED: int = 32

static var _ragged: PackedInt32Array = []


## The gust's strength at `x_px` (global) at `time_s` of the day clock, 0 (the storm's steady wind) to 1.
static func share(time_s: float, x_px: float, period_s: float, speed_px_s: float) -> float:
	if period_s <= 0.0 or speed_px_s <= 0.0:
		return 0.0
	return _envelope(age_s(time_s, x_px, period_s, speed_px_s)) * strength(time_s, x_px, period_s, speed_px_s)


## What a thing that bends does in the gust: its strength, then a swing back below 0 once it has passed.
static func push(time_s: float, x_px: float, period_s: float, speed_px_s: float) -> float:
	if period_s <= 0.0 or speed_px_s <= 0.0:
		return 0.0
	var after_s: float = age_s(time_s, x_px, period_s, speed_px_s) - (UP_S + HOLD_S + DOWN_S)
	if after_s <= 0.0 or after_s >= RECOIL_S:
		return share(time_s, x_px, period_s, speed_px_s)
	return -RECOIL * sin(PI * after_s / RECOIL_S) * strength(time_s, x_px, period_s, speed_px_s)


## Seconds since the front of the gust at `x_px` passed it, 0 to `period_s`.
static func age_s(time_s: float, x_px: float, period_s: float, speed_px_s: float) -> float:
	return fposmod(time_s + x_px / speed_px_s, period_s)


## How strong that gust is at its height, WEAKEST to 1: a hash of its number in the day, never a roll.
static func strength(time_s: float, x_px: float, period_s: float, speed_px_s: float) -> float:
	var a_day: int = maxi(roundi(DayClock.DAY_S / period_s), 1)
	var number: int = posmod(floori((time_s + x_px / speed_px_s) / period_s), a_day)
	return lerpf(WEAKEST, 1.0, float(TerrainArt.mix32(number * 0x9e3779b1 + 0x1b873593) % 1024) / 1023.0)


## lo-que-el-ciclon-se-lleva: the front that is furthest on its way of those seen to come in, `blown_s` seconds after the
## storm broke over a view that ended at `edge_x`: a gust already past it then was half way over the view in the storm's
## first frame, all its pale rain at once, and the sea was seen to clear before it darkened.
static func first_front(edge_x: float, blown_s: float, speed_px_s: float) -> float:
	return edge_x - maxf(blown_s, 0.0) * speed_px_s


## The right side of `view` for `first_front`: past where its lowest, most ragged row reaches.
static func edge_of(view: Rect2) -> float:
	return view.end.x + view.size.y * ROW_LEAN + ROW_RAGGED_PX


## Where the gusts are in `view` now, from each front's edge back to where it falls off: at most a few
## bands, each as tall as the view, its front the left side. None whose front is west of `first_x` (`first_front`).
static func bands(time_s: float, view: Rect2, period_s: float, speed_px_s: float, first_x: float = -INF) -> Array[Rect2]:
	var found: Array[Rect2] = []
	if period_s <= 0.0 or speed_px_s <= 0.0:
		return found
	var width: float = roundf((UP_S * 0.5 + HOLD_S + DOWN_S * 0.4) * speed_px_s)
	var apart: float = period_s * speed_px_s
	# The front nearest the view's left edge that a band still reaches past.
	var front: float = -fposmod(time_s, period_s) * speed_px_s
	front += ceilf((view.position.x - width - front) / apart) * apart
	while front < view.end.x:
		if front >= first_x:
			found.append(Rect2(roundf(front), view.position.y, width, view.size.y))
		front += apart
	return found


## The gusts in `view` cut in rows, so a gust's edge leans and is ragged and never a straight line. Each
## row's raggedness belongs to its place in the world, so it does not swim as the view moves.
static func rows(time_s: float, view: Rect2, period_s: float, speed_px_s: float, first_x: float = -INF) -> Array[Rect2]:
	var found: Array[Rect2] = []
	var wide := view.grow_individual(view.size.y * ROW_LEAN + ROW_RAGGED_PX, 0.0, view.size.y * ROW_LEAN + ROW_RAGGED_PX, 0.0)
	for band: Rect2 in bands(time_s, wide, period_s, speed_px_s, first_x):
		for row: int in range(floori(view.position.y / ROW_PX), ceili(view.end.y / ROW_PX)):
			var aside: float = roundf((view.get_center().y - row * ROW_PX) * ROW_LEAN) + _ragged_px(row)
			var part: Rect2 = Rect2(band.position.x + aside, row * ROW_PX, band.size.x, ROW_PX).intersection(view)
			if part.has_area():
				found.append(part)
	return found


# How far row `row` is thrown aside, in pixels: a hash of its place, worked out once.
static func _ragged_px(row: int) -> int:
	if _ragged.is_empty():
		for index: int in ROWS_HASHED:
			_ragged.append(TerrainArt.mix32(index * 0x5bd1e995 + 3) % (ROW_RAGGED_PX * 2 + 1) - ROW_RAGGED_PX)
	return _ragged[posmod(row, ROWS_HASHED)]


static func _envelope(age: float) -> float:
	if age < UP_S:
		return smoothstep(0.0, 1.0, age / UP_S)
	if age < UP_S + HOLD_S:
		return 1.0
	return 1.0 - smoothstep(0.0, 1.0, clampf((age - UP_S - HOLD_S) / DOWN_S, 0.0, 1.0))

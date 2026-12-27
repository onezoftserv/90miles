class_name SharkPass
extends RefCounted
## del-agua-a-la-balsa (art-pass "A shark's pass is seen"): one shark's pass at a vessel as it is drawn, from the
## first ripple to the last, as a pure function of the seconds to its strike: it comes up from astern, goes round
## off the hull, draws back, rushes, strikes at the instant the pass strikes, sinks away, comes round once more
## and goes. Every peer has the clock and the place, so all of them see the same. Nothing here moves the
## creature the rules move, or changes when it strikes. Sizes come from the animal's own frames (FishSize).

enum Part {GONE, COMING, CIRCLING, DRAWING_BACK, RUSHING, BITING, AWAY, AGAIN, LEAVING, FLEEING}

## Seconds, the strike being 0.
const COME_S: float = 1.3
const BACK_FROM: float = -0.5
const RUSH_FROM: float = -0.2
## No faster than this at the end of a rush, px a second: one with a long way to the hull starts sooner, but no
## sooner than RUSH_SOONEST.
const RUSH_PX_S: float = 330.0
const RUSH_SOONEST: float = -0.36
const BITE_HOLD_S: float = 0.26
const BITE_END: float = 0.46
const UP_AGAIN: float = 1.5
const LEAVE_FROM: float = 4.6
## Before the shark that the rules keep has gone (CreatureData.circle_time_s.x, 6 s for the reef shark).
const END: float = 5.8
## At a swimmer: it goes under here, and comes up with its jaws beside them.
const DIVE_FROM: float = -1.1
const DIVE_S: float = 0.3
## Sent off: how long it flees, and how far.
const FLEE_S: float = 0.9
const FLEE_PX: float = 66.0
## Round the hull, px a second.
const PACE_PX: float = 34.0
## Between its drawn body and a deck, and how far it draws back before it rushes.
const CLEAR_PX: float = 2.0
const BACK_PX: float = 7.0
## From how far astern it comes.
const COME_PX: Vector2 = Vector2(26.0, 92.0)
## Its jaws to the middle of the swimmer they close on.
const PREY_PX: float = 4.0
## When what it goes for changes: how long it takes at most to get from where it was to where it now would be,
## and how far its prey can have swum since the last frame and still be the same one.
const SLIP_S: float = 0.3
const SAME_PX: float = 24.0

## What is drawn at the time last asked for: where (its middle, on the water line), the way it swims, how far
## under it is (0 up, 1 out of sight), the frame of its strike (-1: it swims) and what it is about.
var at: Vector2 = Vector2.ZERO
var heading: Vector2 = Vector2.UP
var depth: float = 1.0
var bite: int = -1
var part: Part = Part.GONE

## The swimmer it is after (INF: the hull), and whether it strikes at all (`choose`).
var prey: Vector2 = Vector2.INF
var prey_side: float = 1.0
var strikes: bool = true

var _size: FishSize = FishSize.new()
var _edge: Vector2 = Vector2.ZERO
var _side: float = 1.0
var _from_s: float = -5.0
var _middle: Vector2 = Vector2.ZERO
var _ring: Vector2 = Vector2.ZERO
var _narrow: bool = false
var _back: Vector2 = Vector2.ZERO
var _rush_from: float = RUSH_FROM
## How much wider its last round is, and how far off it leaves to: no farther than the open water goes.
var _wide_px: float = 6.0
var _away_px: float = 52.0
var _fled_s: float = INF
var _fled_from: Vector2 = Vector2.ZERO
var _fled_depth: float = 0.0
# What is left of the way from where it was drawn as its prey changed: how far, how deep, since when, for how long.
var _slip: Vector2 = Vector2.ZERO
var _slip_depth: float = 0.0
var _slip_from: float = 0.0
var _slip_s: float = 0.0
var _looked: bool = false


## A pass at the hull whose edge is at `edge` (level with its middle), on its `side` (1 east, -1 west), with
## `room` px of open water before the next hull or the end of the sea; it is first seen `from_s` before (< 0).
func _init(size: FishSize, edge: Vector2, side: float, room: float, from_s: float) -> void:
	_size = size
	_edge = edge
	_side = signf(side) if side != 0.0 else 1.0
	_from_s = from_s
	var long: float = size.half_long()
	_ring = Vector2(clampf(long * 0.7, 10.0, 22.0), clampf(long * 0.95, 13.0, 28.0)).round()
	var off: float = _clear_of(_ring)
	_narrow = off + _ring.x + size.half_wide_px + CLEAR_PX > room
	if _narrow:
		_ring.x = 2.0
		off = clampf(room / 2.0, size.half_wide_px + _ring.x + CLEAR_PX, off)
	_middle = _edge + Vector2(_side * off, 0.0)
	var back: float = off + _ring.x + BACK_PX
	_back = _edge + Vector2(_side * maxf(minf(back, room - size.tail_px - 1.0), size.nose_px), 0.0)
	_rush_from = clampf(-2.0 * _back.distance_to(_at_hull()) / RUSH_PX_S, RUSH_SOONEST, RUSH_FROM)
	var left: float = maxf(room - long - 2.0 - off - _ring.x, 0.0)
	_wide_px = 0.0 if _narrow else minf(left / 1.5, 6.0)
	_away_px = clampf(left - _wide_px * 1.5, 0.0, 52.0)


# How far from the hull's edge a ring's middle has to be for the body never to touch the planks, side on at the
# top and the foot of the ring and end on at its sides.
func _clear_of(ring: Vector2) -> float:
	var most: float = 0.0
	for step: int in 32:
		var angle: float = TAU * step / 32.0
		var way := Vector2(-ring.x * sin(angle), -ring.y * cos(angle))
		var half: float = _size.half_long() if absf(way.x) * SideTurn.HOLD >= absf(way.y) else _size.half_wide_px
		most = maxf(most, half + CLEAR_PX - ring.x * cos(angle))
	return ceilf(most)


## It is sent off now, `t` seconds to the strike.
func flee(t: float) -> void:
	if _fled_s == INF:
		look(t)
		_slip_s = 0.0
		_fled_from = at
		_fled_depth = depth
		_fled_s = t


func fleeing() -> bool:
	return _fled_s < INF


## Whether nothing of it is left to see at `t`.
func over(t: float) -> bool:
	return t >= END or t >= _fled_s + FLEE_S


## What it goes for, `t` seconds to the strike: the swimmer at `there`, on whose `side` it comes up (INF: the
## hull), and whether it strikes at all. One that has to change its mind swims over instead of being elsewhere at
## once, and is on time all the same.
func choose(t: float, there: Vector2, side: float, does_strike: bool) -> void:
	var same: bool = does_strike == strikes and hunting() == (there != Vector2.INF)
	if same and hunting():
		same = side == prey_side and there.distance_to(prey) <= SAME_PX
	if same or not _looked or fleeing():
		_go_for(there, side, does_strike)
		return
	look(t)
	var was: Vector2 = at
	var deep: float = depth
	_go_for(there, side, does_strike)
	slip_from(was, deep, t, minf(SLIP_S, maxf(-t, 0.02)))


func _go_for(there: Vector2, side: float, does_strike: bool) -> void:
	prey = there
	prey_side = side
	strikes = does_strike


## From now, `t`, it is drawn on its way from `was`, `deep` under, to where it should be, and there in `long_s`.
func slip_from(was: Vector2, deep: float, t: float, long_s: float) -> void:
	_slip_s = 0.0
	look(t)
	_slip = was - at
	_slip_depth = deep - depth
	_slip_from = t
	_slip_s = long_s


## Works out what is drawn `t` seconds after the strike (before it, below 0).
func look(t: float) -> void:
	_looked = true
	_look_on(t)
	if _slip_s <= 0.0 or t >= _slip_from + _slip_s:
		return
	var left: float = clampf(1.0 - (t - _slip_from) / _slip_s, 0.0, 1.0)
	at += _slip * left
	depth = clampf(depth + _slip_depth * left, 0.0, 1.0)


func _look_on(t: float) -> void:
	_place(t)
	var here: Vector2 = at
	if part == Part.DRAWING_BACK or part == Part.RUSHING or part == Part.BITING:
		heading = Vector2(-(prey_side if hunting() else _side), 0.0)
		return
	if _narrow and part != Part.FLEEING:
		var y: float = _place_at(t - 0.1).y
		heading = Vector2(0.0, -1.0 if here.y <= y else 1.0)
		_place(t)
		return
	var way: Vector2 = here - _place_at(t - 0.05)
	_place(t)
	if way.length_squared() > 0.0001:
		heading = way


func hunting() -> bool:
	return prey != Vector2.INF


func _place_at(t: float) -> Vector2:
	_place(t)
	return at


func _place(t: float) -> void:
	bite = -1
	if t >= _fled_s:
		_flee_at(t - _fled_s)
		return
	if t < _from_s or t >= END:
		part = Part.GONE
		depth = 1.0
		return
	var come_s: float = minf(COME_S, (BACK_FROM - _from_s) * 0.4)
	if t < _from_s + come_s:
		part = Part.COMING
		var share: float = (t - _from_s) / maxf(come_s, 0.01)
		var outer: Vector2 = _on_ring(0.0, 0.0)
		var from: Vector2 = outer + Vector2(_side * (0.0 if _narrow else COME_PX.x), COME_PX.y)
		at = _bend(from, outer + Vector2(0.0, COME_PX.y * 0.4), outer, share)
		depth = clampf(1.0 - (share - 0.35) / 0.5, 0.0, 1.0)
		return
	if hunting() and strikes and t < BITE_END:
		_hunt(t, _from_s + come_s)
		return
	if t < BACK_FROM:
		_circle((t - _from_s - come_s) / maxf(BACK_FROM - _from_s - come_s, 0.01), BACK_FROM - _from_s - come_s)
		return
	if not strikes:
		# Nobody to bite and nothing afloat: round again, wider, until it goes.
		if t < LEAVE_FROM:
			var share: float = (t - BACK_FROM) / (LEAVE_FROM - BACK_FROM)
			_circle(share, LEAVE_FROM - BACK_FROM, _wide_px * minf(share * 3.0, 1.0))
			return
	elif t < _rush_from:
		part = Part.DRAWING_BACK
		depth = 0.0
		var share: float = (t - BACK_FROM) / (_rush_from - BACK_FROM)
		at = _on_ring(0.0, 0.0).lerp(_back, 1.0 - pow(1.0 - share, 2.0))
		return
	elif t < 0.0:
		part = Part.RUSHING
		depth = 0.0
		var share: float = 1.0 - t / _rush_from
		at = _back.lerp(_at_hull(), share * share)
		bite = mini(floori(share * _size.bite_frame), maxi(_size.bite_frame - 1, 0))
		return
	elif t < BITE_END:
		_bite(t, _at_hull(), _side)
		return
	_after(t)


# Once or more round, its laps ending where they begin, at the ring's outer side; `wide` px wider than the ring.
func _circle(share: float, long_s: float, wide: float = 0.0) -> void:
	part = Part.CIRCLING
	depth = 0.0
	var round_px: float = PI * (_ring.x + _ring.y)
	var laps: int = maxi(roundi(long_s * PACE_PX / maxf(round_px, 1.0)), 1)
	at = _on_ring(share * laps * TAU, wide)


# At a swimmer: under water to them, and up.
func _hunt(t: float, circles_from: float) -> void:
	var till: float = maxf(DIVE_FROM, circles_from)
	var lap: float = (t - circles_from) / maxf(BACK_FROM - circles_from, 0.01)
	var beside: Vector2 = prey + Vector2(prey_side * (_size.nose_px + PREY_PX), 0.0)
	if t < till:
		_circle(lap, BACK_FROM - circles_from)
		return
	_circle((till - circles_from) / maxf(BACK_FROM - circles_from, 0.01), BACK_FROM - circles_from)
	var from: Vector2 = at
	var run_up: Vector2 = beside + Vector2(prey_side * 22.0, 0.0)
	if t < RUSH_FROM:
		var share: float = clampf((t - till) / maxf(RUSH_FROM - till, 0.01), 0.0, 1.0)
		at = from.lerp(run_up, share * share * (3.0 - 2.0 * share))
		depth = clampf((t - till) / DIVE_S, 0.0, 1.0)
		return
	if t < 0.0:
		part = Part.RUSHING
		var share: float = 1.0 - t / RUSH_FROM
		at = run_up.lerp(beside, share)
		depth = 1.0 - share
		bite = mini(floori(share * _size.bite_frame), maxi(_size.bite_frame - 1, 0))
		return
	_bite(t, beside, prey_side)


# The jaws on it, then the last of the strike as it lets go.
func _bite(t: float, where: Vector2, side: float) -> void:
	part = Part.BITING
	depth = 0.0
	at = where
	bite = _size.bite_frame
	if t >= BITE_HOLD_S:
		at = where + Vector2(side * 3.0, 0.0)
		bite = _size.bite_frames - 1


# Down and away from the hull, up again farther off for a last look round, and gone astern.
func _after(t: float) -> void:
	var up_at: Vector2 = _on_ring(0.0, _wide_px)
	if t < UP_AGAIN:
		part = Part.AWAY
		var from: Vector2 = prey + Vector2(prey_side * (_size.nose_px + PREY_PX + 3.0), 0.0) if hunting() else _at_hull() + Vector2(_side * 3.0, 0.0)
		var share: float = (t - BITE_END) / (UP_AGAIN - BITE_END)
		at = _bend(from, Vector2(up_at.x, from.y + 30.0), up_at, share)
		depth = minf(clampf((share - 0.05) / 0.3, 0.0, 1.0), clampf((1.0 - share) / 0.2 + 0.35, 0.0, 1.0))
		return
	if t < LEAVE_FROM:
		part = Part.AGAIN
		var share: float = (t - UP_AGAIN) / (LEAVE_FROM - UP_AGAIN)
		at = _on_ring(share * TAU, _wide_px)
		depth = clampf(0.35 - share * 4.0, 0.0, 1.0)
		return
	part = Part.LEAVING
	var share: float = (t - LEAVE_FROM) / (END - LEAVE_FROM)
	if _narrow:
		at = up_at + Vector2(0.0, 80.0 * share * share)
	else:
		at = _bend(up_at, up_at + Vector2(_side * minf(6.0, _away_px), -26.0), up_at + Vector2(_side * _away_px, 18.0), share)
	depth = clampf((share - 0.35) / 0.55, 0.0, 1.0)


# Out and astern as fast as it can, going under.
func _flee_at(s: float) -> void:
	part = Part.FLEEING
	var share: float = clampf(s / FLEE_S, 0.0, 1.0)
	var way: Vector2 = Vector2(0.0, 1.0) if _narrow else Vector2(_side, 0.45).normalized()
	at = _fled_from + way * FLEE_PX * (1.0 - pow(1.0 - share, 1.6))
	depth = maxf(_fled_depth, clampf((share - 0.3) / 0.6, 0.0, 1.0))


func _at_hull() -> Vector2:
	return _edge + Vector2(_side * _size.nose_px, 0.0)


# A place on the ring, `wide` px wider: 0 its outer side, then north, the hull's side, south.
func _on_ring(angle: float, wide: float) -> Vector2:
	var middle: Vector2 = _middle + Vector2(_side * wide, 0.0)
	return middle + Vector2(_side * (_ring.x + wide * 0.5) * cos(angle), -(_ring.y + wide * 0.5) * sin(angle))


static func _bend(a: Vector2, b: Vector2, c: Vector2, share: float) -> Vector2:
	return a.lerp(b, share).lerp(b.lerp(c, share), share)

class_name NetMotion
extends RefCounted
## How a client draws one thing the host moves (a teammate, a creature, a companion): its states over the
## host's time, read at the session's HostClock. A late state may show that the drawing had carried on
## the wrong way; that error is let go of in a few frames, never in one.

## The error left after t seconds is e^(-t / SETTLE_S) of it: most of it is gone in a sixth of a second.
const SETTLE_S: float = 0.08
## Less than this is not seen.
const SETTLED_PX: float = 0.1
## A step of the clock this far from the time that passed is a jump of the clock's.
const TIME_JUMP_S: float = 0.1

var states: SnapshotInterpolator = SnapshotInterpolator.new()
## camina-parejo: all the errors let go of so far. The drawing goes that way without anybody having walked it,
## so whoever reads a walk from where it is drawn takes this off first.
var let_go: Vector2 = Vector2.ZERO
## hasta-el-borde: how much of the host's time it has been drawn through so far, in seconds. Where this machine stopped it
## goes on by all of the stop, and a frame's own seconds are never that many (Godot counts eight steps of them at most).
var gone_s: float = 0.0

# How far off its path it is drawn, and the host's time, this peer's and the place of the last drawing.
var _off: Vector2 = Vector2.ZERO
var _host_s: float = NAN
var _now_s: float = 0.0
var _place: Vector2 = Vector2.ZERO


## At the host's time `host_s` it was at `position`.
func take(host_s: float, position: Vector2) -> void:
	# The host's time started again (it stood still, or it is another host): what came before is no path.
	if host_s < states.newest_s() - HostClock.RESTART_S:
		clear()
	if is_nan(_host_s):
		states.push(host_s, position)
		return
	var before: Vector2 = states.sample(_host_s, position)
	states.push(host_s, position)
	_set_off(_off + before - states.sample(_host_s, position))


## Where to draw it at `now_s` (this peer's time); `fallback` before its first state. Until `clock` has
## heard the host it is drawn at its newest state.
func drawn(clock: HostClock, now_s: float, fallback: Vector2) -> Vector2:
	if states.is_empty():
		return fallback
	var host_s: float = clock.drawn_s(now_s)
	if is_nan(host_s):
		host_s = states.newest_s()
	var passed_s: float = maxf(now_s - _now_s, 0.0)
	var path: Vector2 = states.sample(host_s, fallback)
	var jumped: bool = not is_nan(_host_s) and absf(host_s - _host_s - passed_s) > TIME_JUMP_S
	if not jumped and not is_nan(_host_s):
		gone_s += host_s - _host_s
	if jumped:
		# The clock went elsewhere at once (the host stood still a while): the drawing does not.
		_set_off(_place - path)
	elif _off != Vector2.ZERO:
		var before: Vector2 = _off
		_set_off(_off * exp(-passed_s / SETTLE_S))
		let_go += _off - before
	_host_s = host_s
	_now_s = now_s
	_place = path + _off
	return _place


## It was being drawn at `position` by something else until now: it goes from there to its path in a few
## frames.
func settle_from(clock: HostClock, now_s: float, position: Vector2) -> void:
	_off = Vector2.ZERO
	_set_off(position - drawn(clock, now_s, position))


func clear() -> void:
	states.clear()
	_off = Vector2.ZERO
	_host_s = NAN


func _set_off(off: Vector2) -> void:
	var far: float = off.length()
	_off = off if far > SETTLED_PX and far <= SnapshotInterpolator.JUMP_PX else Vector2.ZERO

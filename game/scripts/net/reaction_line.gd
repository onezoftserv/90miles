class_name ReactionLine
extends RefCounted
## lo-esquivaste (creatures-ai "A dodge counts on every line"): how late a friend's answer reaches the
## host. Every message of a client says the newest physics step of the host's it has seen (IntentRuns), so
## the steps gone by since are the whole way: the state's to them, the wait for the next one, and their
## answer's back. An animal at full tell gives them that much more before it bites.

## The most a strike waits for anybody: a client on a worse line, or one that lies, gains no more.
const MAX_S: float = 0.35
## One message in so many of the average (60 come a second, so about half a second).
const SHARE: float = 1.0 / 32.0

var _mean_s: float = 0.0
var _spread_s: float = 0.0
var _heard: bool = false


## A message says its sender has seen the host's step `seen`, and the host is at `now`.
func take(seen: int, now: int) -> void:
	if seen <= 0 or seen > now:
		return
	var late_s: float = minf(HostClock.seconds(now - seen), MAX_S)
	if not _heard:
		_heard = true
		_mean_s = late_s
		return
	_spread_s = lerpf(_spread_s, absf(late_s - _mean_s), SHARE)
	_mean_s = lerpf(_mean_s, late_s, SHARE)


## How long a strike at this player waits at full tell: the line's mean and its usual unevenness.
func wait_s() -> float:
	return minf(_mean_s + _spread_s, MAX_S) if _heard else 0.0


func clear() -> void:
	_heard = false
	_mean_s = 0.0
	_spread_s = 0.0

class_name SyncPace
extends RefCounted
## sin-brincos (coop-networking "What stands still costs little"): how often the host sends one creature,
## companion or player's bag (la-jaba-aparte). FAST_S while anything of it changes and for REST_S after, so
## the last state of a walk is said several times over; SLOW_S once it rests. A change goes out at once: the
## synchronizer reads the new interval the same frame.

const FAST_S: float = 0.05
const SLOW_S: float = 0.5
const REST_S: float = 0.4

var _last: Array = []
var _rest_s: float = 0.0


## The interval to send at, `delta` seconds later, when what is sent is now `state`.
func step(state: Array, delta: float) -> float:
	if state != _last:
		_last = state
		_rest_s = REST_S
	elif _rest_s > 0.0:
		_rest_s -= delta
	return FAST_S if _rest_s > 0.0 else SLOW_S

class_name SnapshotInterpolator
extends RefCounted
## Positions of something the host moves, over the host's time (coop-networking "Host authority" and
## "What the host moves is drawn by the host's clock"). Between two states it is drawn between them.
## Past the newest (a state late or lost) it carries on along the way it was going for CARRY_ON_S, then
## holds. A step no walk explains (a landing, a drop at another beach) is a jump, never a glide.

const MAX_STATES: int = 32
## How long it carries on past the newest state, along its last two: three lost states.
const CARRY_ON_S: float = 0.15
## Two states farther apart in time than this say nothing of the pace it goes on at.
const PACE_SPAN_S: float = 0.25
## A step of more than JUMP_PX (3 tiles) at more than JUMP_PX_S (20 tiles a second) is a jump.
const JUMP_PX: float = 48.0
const JUMP_PX_S: float = 320.0

var _times: PackedFloat64Array = []
var _positions: PackedVector2Array = []


## Adds a state. One at or before the newest time is ignored (late or duplicate packet).
func push(time_s: float, position: Vector2) -> void:
	if not is_finite(time_s) or not position.is_finite():
		return
	if not _times.is_empty() and time_s <= _times[_times.size() - 1]:
		return
	_times.append(time_s)
	_positions.append(position)
	while _times.size() > MAX_STATES:
		_times.remove_at(0)
		_positions.remove_at(0)


## The position at `time_s`, or `fallback` when there are no states.
func sample(time_s: float, fallback: Vector2 = Vector2.ZERO) -> Vector2:
	var count: int = _times.size()
	if count == 0:
		return fallback
	if time_s <= _times[0]:
		return _positions[0]
	if time_s >= _times[count - 1]:
		return _positions[count - 1] + _pace() * minf(time_s - _times[count - 1], CARRY_ON_S)
	for i: int in range(1, count):
		if time_s <= _times[i]:
			var span: float = _times[i] - _times[i - 1]
			if is_jump(_positions[i - 1], _positions[i], span):
				return _positions[i] if time_s >= _times[i] else _positions[i - 1]
			var weight: float = (time_s - _times[i - 1]) / span
			return _positions[i - 1].lerp(_positions[i], weight)
	return _positions[count - 1]


## Whether going from `from` to `to` in `span_s` seconds is no walk.
static func is_jump(from: Vector2, to: Vector2, span_s: float) -> bool:
	var gone: float = from.distance_to(to)
	return gone > JUMP_PX and gone > JUMP_PX_S * span_s


## The newest state's time, -INF without one.
func newest_s() -> float:
	return _times[_times.size() - 1] if not _times.is_empty() else -INF


func size() -> int:
	return _times.size()


func is_empty() -> bool:
	return _times.is_empty()


func clear() -> void:
	_times.clear()
	_positions.clear()


# The way it was going between its two newest states, in pixels a second.
func _pace() -> Vector2:
	var last: int = _times.size() - 1
	if last < 1:
		return Vector2.ZERO
	var span: float = _times[last] - _times[last - 1]
	if span > PACE_SPAN_S or is_jump(_positions[last - 1], _positions[last], span):
		return Vector2.ZERO
	return (_positions[last] - _positions[last - 1]) / span

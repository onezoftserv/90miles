class_name DrawnGlide
extends RefCounted
## los-bichos-vivos: where a client draws a body whose place arrives ten times a second (an animal, a
## companion, a soldier). It walks from the last place to the new one at the pace that takes `glide_s`,
## a little more than the time between two, so it never stops between them and is a couple of pixels
## behind at a run. The first place seen, and a jump longer than `glide_snap_px`, are taken at once.
## Pure drawing: the body keeps its synced place. The host and a solo game never use one.

## The drawn place, and how far it went in the last `follow`.
var at: Vector2 = Vector2.ZERO
var travel_px: float = 0.0

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _raw: Vector2 = Vector2.ZERO
var _speed: float = 0.0
var _seen: bool = false


## Moves on by `delta` toward `raw`, the synced place now (at once with `snap`); returns how far the
## drawing stands from it.
func follow(raw: Vector2, delta: float, snap: bool = false) -> Vector2:
	var from: Vector2 = at
	if not _seen or snap or at.distance_to(raw) > _tuning.glide_snap_px:
		travel_px = 0.0 if not _seen else from.distance_to(raw)
		_seen = true
		_raw = raw
		at = raw
		_speed = 0.0
		return Vector2.ZERO
	if raw != _raw:
		_raw = raw
		_speed = at.distance_to(raw) / _tuning.glide_s
	at = at.move_toward(raw, _speed * delta)
	travel_px = from.distance_to(at)
	return at - raw


## Whether `node`'s place is another peer's (a client's): only then is a glide worth keeping.
static func wanted(node: Node) -> bool:
	return node.is_inside_tree() and not node.multiplayer.is_server()

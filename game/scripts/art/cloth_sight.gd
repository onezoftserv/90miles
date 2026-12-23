class_name ClothSight
extends RefCounted
## la-balsa-de-verdad (art-pass "A sail never hides what comes"): the raft's sail and awning stand up over the
## strip of sea before the bow, where a rock is seen last. While something that comes down the lanes is drawn
## behind such a cloth, or about to be, the cloth goes see-through; it closes again once that has gone by.
## Asked by name, so that the fittings, which a beached raft wears too, load no crossing. Drawing only.

## How much of the cloth is left while something is behind it, and how fast it goes there, a second.
const THROUGH: float = 0.35
const SPEED: float = 4.0
## Px before a thing reaches the cloth that the cloth begins to open.
const AHEAD_PX: float = 10.0


## Whether something the crew must see is behind `rect` (in the crossing's coordinates) now.
static func hides(crossing: Node, rect: Rect2) -> bool:
	var hazards: Node = crossing.get_node_or_null(^"Hazards") if crossing != null else null
	if hazards == null or not hazards.has_method(&"drawn_rects"):
		return false
	var near: Rect2 = rect.grow_individual(0.0, AHEAD_PX, 0.0, 0.0)
	for piece: Rect2 in hazards.call(&"drawn_rects") as Array[Rect2]:
		if near.intersects(piece):
			return true
	return false


## What is left of a cloth that had `now` left, `delta` later.
static func step(now: float, hiding: bool, delta: float) -> float:
	return move_toward(now, THROUGH if hiding else 1.0, SPEED * delta)

class_name DeckEdge
extends RefCounted
## la-borda (crossing "The deck's edge"): a rider who walks to the edge of their deck stops there. Only one
## who goes on pushing outward for the tuning's `edge_push_s` steps off into the sea, so reaching for the
## paddle is not a fall. It holds walks alone: a squall, a swell, a shark, a broken raft and a body put
## in the water by anything else go in at once. Every peer keeps the rider on the planks; only the host
## counts the push and lets them go.

## How far past the edge one step of a walk can carry a body before it is brought back.
const STEP_PX: float = 10.0
## The rider stands this far inside the edge.
const INSIDE_PX: float = 0.5

# Host: peer -> the seconds they have pushed outward without a break.
var _pushed_s: Dictionary[int, float] = {}


## Host: `peer`'s body has moved for `delta` seconds. True when they are in the water by their own will
## or by another's: not aboard their deck, and not held at its edge.
func leaves(crossing: Crossing, peer: int, body: PlayerBody, delta: float) -> bool:
	var deck: Rect2 = crossing.deck_rect_of(peer)
	var push: Vector2 = body.intent.direction
	if deck.grow(-INSIDE_PX * 2.0).has_point(body.global_position):
		_pushed_s.erase(peer)
		return false
	if not deck.grow(STEP_PX).has_point(body.global_position):
		_pushed_s.erase(peer)
		return true
	if not _outward(deck, body.global_position, push):
		_pushed_s.erase(peer)
		keep_on(deck, body)
		return false
	var pushed: float = _pushed_s.get(peer, 0.0) + delta
	if pushed > crossing.tuning.edge_push_s + Crossing.EPSILON_S:
		_pushed_s.erase(peer)
		return true
	_pushed_s[peer] = pushed
	keep_on(deck, body)
	return false


## Every peer: a body a step past the edge of `deck` stands on it again.
static func keep_on(deck: Rect2, body: PlayerBody) -> void:
	if not deck.grow(STEP_PX).has_point(body.global_position):
		return
	var inside: Rect2 = deck.grow(-INSIDE_PX)
	body.global_position = body.global_position.clamp(inside.position, inside.end)


## del-agua-a-la-balsa: the way `body` pushes off `deck` now, from its own intent (a step off the deck along
## one axis), or ZERO when it does not stand at the edge pushing outward. Reads only.
static func pushes_off(deck: Rect2, body: PlayerBody) -> Vector2:
	var push: Vector2 = body.intent.direction
	var off := Vector2.ZERO
	# One axis at a time: a walk along the edge that also leans on it leans over that edge alone.
	if _outward(deck, body.global_position, Vector2(push.x, 0.0)):
		off.x = signf(push.x)
	if _outward(deck, body.global_position, Vector2(0.0, push.y)):
		off.y = signf(push.y)
	if off.x != 0.0 and off.y != 0.0:
		return Vector2(off.x, 0.0) if absf(push.x) >= absf(push.y) else Vector2(0.0, off.y)
	return off


## del-agua-a-la-balsa: the way in over the side of `deck` nearest to `from`, along one axis.
static func inward(deck: Rect2, from: Vector2) -> Vector2:
	var out: Vector2 = from - from.clamp(deck.position, deck.end)
	if out == Vector2.ZERO:
		var near: Vector2 = Vector2(minf(from.x - deck.position.x, deck.end.x - from.x), minf(from.y - deck.position.y, deck.end.y - from.y))
		out = from - deck.get_center()
		return Vector2(-signf(out.x), 0.0) if near.x <= near.y else Vector2(0.0, -signf(out.y))
	return Vector2(-signf(out.x), 0.0) if absf(out.x) >= absf(out.y) else Vector2(0.0, -signf(out.y))


# Whether `push` at `at`, by the edge of `deck` or past it, points off the deck.
static func _outward(deck: Rect2, at: Vector2, push: Vector2) -> bool:
	var near: Rect2 = deck.grow(-INSIDE_PX * 2.0)
	return (push.x < 0.0 and at.x <= near.position.x) or (push.x > 0.0 and at.x >= near.end.x) \
		or (push.y < 0.0 and at.y <= near.position.y) or (push.y > 0.0 and at.y >= near.end.y)

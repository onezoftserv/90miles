class_name SideTurn
extends RefCounted
## del-agua-a-la-balsa (art-pass "Long animals turn"): the way a drawn animal faces, so that a long one turns
## instead of flipping. It leaves the side view for the up or the down one (and comes back) only once the new way
## is clearly the larger, and to face the other side it passes through the up or down view for TURN_S where its
## frames have one; where they do not it waits FLIP_S between two flips. Pure drawing: it is told the facing and
## says which one to draw.

## How much larger the other part of the way must be before the view changes.
const HOLD: float = 1.3
const TURN_S: float = 0.09
const FLIP_S: float = 0.18

## How long it shows the up or the down view on its way to the other side: a boat comes round slower than a fish.
var through_s: float = TURN_S
## The facing to draw now.
var drawn: Vector2 = Vector2.ZERO
var _since_s: float = INF
var _through_s: float = 0.0


## `way` is where it faces now, `delta` seconds after the last call; `views` whether its frames have an up and a
## down view. Returns the facing to draw.
func step(way: Vector2, views: bool, delta: float) -> Vector2:
	_since_s += delta
	_through_s = maxf(_through_s - delta, 0.0)
	if way == Vector2.ZERO:
		return drawn if drawn != Vector2.ZERO else way
	if drawn == Vector2.ZERO:
		drawn = way
		return drawn
	var was_side: bool = CreatureAnim.facing_suffix(drawn) == CreatureAnim.SIDE
	var is_side: bool = CreatureAnim.facing_suffix(way) == CreatureAnim.SIDE
	if _through_s > 0.0:
		return drawn
	if views and was_side != is_side:
		var keeps: bool = absf(way.x) * HOLD > absf(way.y) if was_side else absf(way.y) * HOLD > absf(way.x)
		if keeps and signf(way.x) == signf(drawn.x) and was_side:
			return drawn
		if keeps and signf(way.y) == signf(drawn.y) and not was_side:
			return drawn
	var turns_back: bool = was_side and is_side and way.x * drawn.x < 0.0
	if turns_back and views:
		# Round by the view nearer to its way.
		drawn = Vector2(0.0, -1.0 if way.y < 0.0 else 1.0)
		_through_s = through_s
		_since_s = 0.0
		return drawn
	if turns_back and _since_s < FLIP_S:
		return drawn
	if turns_back or was_side != is_side:
		_since_s = 0.0
	drawn = way
	return drawn


## Whether it has only just turned its view.
func turning() -> bool:
	return _since_s < TURN_S


## Whether `names` has an up and a down view of `state` or of what stands in for it.
static func has_views(names: PackedStringArray, state: StringName) -> bool:
	for name: String in [String(state).to_lower(), String(CreatureAnim.MOVE), String(CreatureAnim.IDLE)]:
		if names.has(name + "_up") and names.has(name + "_down"):
			return true
		if names.has(name) or names.has(name + "_side"):
			return false
	return false

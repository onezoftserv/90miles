class_name SideTurn
extends RefCounted
## del-agua-a-la-balsa (art-pass "Long animals turn"): the way a drawn animal faces, so that a long one turns
## instead of flipping. It leaves the side view for the up or the down one (and comes back) only once the new way
## is clearly the larger, and to face the other side it passes through the up or down view for TURN_S where its
## frames have one; where they do not it waits FLIP_S between two flips. Pure drawing: it is told the facing and
## says which one to draw.
## bicho-que-se-ve-venir: it turns only once the other side has lasted LASTS_S, and frames with one view know nothing
## but the two sides: a dog that goes round somebody faces them steeper and steeper on the same side, and that is no
## turn.

## How much larger the other part of the way must be before the view changes.
const HOLD: float = 1.3
const TURN_S: float = 0.09
const FLIP_S: float = 0.18
const LASTS_S: float = 0.12

## How long it shows the up or the down view on its way to the other side: a boat comes round slower than a fish.
var through_s: float = TURN_S
## How long the other side must last before it turns: a boat, which only faces about when it comes about, waits for nothing.
var lasts_s: float = LASTS_S
## The facing to draw now.
var drawn: Vector2 = Vector2.ZERO
var _since_s: float = INF
var _through_s: float = 0.0
# The side it is drawn to, -1 or 1 (0: none yet), and how long the other has been the one to face.
var _side: float = 0.0
var _other_s: float = 0.0


## `way` is where it is to face now, `delta` seconds after the last call; `views` whether its frames have an up and a
## down view; `own` where the animal itself faces while something else turns its picture (a bite), or `way`. Returns
## the facing to draw.
func step(way: Vector2, views: bool, delta: float, own: Vector2 = Vector2.ZERO) -> Vector2:
	_since_s += delta
	_through_s = maxf(_through_s - delta, 0.0)
	if way == Vector2.ZERO:
		return drawn if drawn != Vector2.ZERO else way
	if drawn == Vector2.ZERO:
		return _draw_to(way)
	# Its own facing counts too: by the time the bite lets go of the picture the turn is due.
	var goes_over: bool = _side != 0.0 and (side_of(way) == -_side or side_of(own) == -_side)
	_other_s = _other_s + delta if goes_over else 0.0
	if not views:
		return _flip(way)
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
	if turns_back:
		if _other_s < lasts_s:
			return drawn
		# Round by the view nearer to its way.
		drawn = Vector2(0.0, -1.0 if way.y < 0.0 else 1.0)
		_through_s = through_s
		_since_s = 0.0
		return drawn
	if was_side != is_side:
		_since_s = 0.0
	return _draw_to(way)


# One view, drawn to either side.
func _flip(way: Vector2) -> Vector2:
	if side_of(way) == -_side and _side != 0.0:
		if _other_s < lasts_s or _since_s < FLIP_S:
			return drawn
		_since_s = 0.0
	return _draw_to(way)


func _draw_to(way: Vector2) -> Vector2:
	drawn = way
	if side_of(way) != 0.0:
		if side_of(way) != _side:
			_other_s = 0.0
		_side = side_of(way)
	return drawn


## The side `way` is on: -1 left, 1 right, 0 neither.
static func side_of(way: Vector2) -> float:
	return signf(way.x) if absf(way.x) > CreatureAnim.SIDEWAYS else 0.0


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

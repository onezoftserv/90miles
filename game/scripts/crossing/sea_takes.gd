class_name SeaTakes
extends RefCounted
## por-donde-viene-la-ola (art-pass "What is won flies to the hands"): what a rider wins on a crossing, told to every
## peer as it goes into the bag, so its icon flies to their hands from where it is drawn: a piece of flotsam
## off the hull it goes by, a thing adrift, a fish off the hook at the stern or out of the weed at the bow. What
## had no room does not fly: it floats (CrossingOverboard.lay). The host tells it (`CoopSession.show_take`);
## `TakeWatch` leaves alone a flight told already on the same tick. Drawing only.

## The weed's fish come out this far inside the hull's corners, and this far down from its bow.
const WEED_INSET: Vector2 = Vector2(8.0, 2.0)


## Host: `item` flies from `at` (global pixels) to the hands of `body`.
static func show(crossing: Crossing, body: PlayerBody, item: StringName, at: Vector2) -> void:
	var session: CoopSession = crossing.session()
	if session != null and body != null:
		session.show_take(item, at, body)


## Host: the same from flotsam piece `index` of the plan (-1: no such piece, and nothing flies).
static func show_from_piece(crossing: Crossing, body: PlayerBody, item: StringName, index: int) -> void:
	var beat := crossing.plan.beat_at(index) if crossing.plan != null and index >= 0 else null
	if beat != null:
		show(crossing, body, item, piece_at(crossing, beat))


## Where the middle of flotsam piece `beat` is drawn now: beside the hull it goes by, and with the sea as that
## slides under a shoved vessel.
static func piece_at(crossing: Crossing, beat: CrossingBeat) -> Vector2:
	var hazards := crossing.get_node_or_null(^"Hazards") as CrossingHazards
	var look: Dictionary = hazards.piece_look(beat) if hazards != null else {}
	if look.is_empty():
		return crossing.beat_center(beat)
	var size: Vector2 = (look["texture"] as Texture2D).get_size()
	return hazards.global_position + Vector2(look["at"]) + (size / 2.0).floor() + Vector2(CrossingRide.slip_px(crossing), 0.0)


## Where `peer` pulls something out of the mat `beat` that caught their vessel: at its bow, in the mat's lane.
static func weed_at(crossing: Crossing, beat: CrossingBeat, peer: int) -> Vector2:
	var hull: Rect2 = CrossingArt.drawn_hull(crossing, crossing.deck_rect_of(peer))
	var x: float = clampf(crossing.beat_center(beat).x, hull.position.x + WEED_INSET.x, hull.end.x - WEED_INSET.x)
	return Vector2(x, hull.position.y + WEED_INSET.y).round()

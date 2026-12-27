class_name PartyMark
extends RefCounted
## mira-pa-lla (coop-networking "Pointing for the party"): a living player points at a spot on the
## island and every teammate ashore sees where. This is what the host allows, and what a pointed spot
## is called. The host passes on only the spot; each peer names what it sees there itself, in its own
## language, so a mark never says more than that peer's own prompts would.
## Solo has nobody to point for: nothing is asked and nothing is sent.

const TILE_PX: float = 16.0
## How far from the player a spot may be: just past the corner of the view.
const REACH_TILES: float = 24.0
## A thing this near the spot is what was pointed at.
const SNAP_TILES: float = 1.5
## With a gamepad there is no pointer: the thing nearest this far ahead of the walk stick.
const LEAN_TILES: float = 5.0
const LEAN_SNAP_TILES: float = 6.0


## Whether `body` may point at `at` (session coordinates): alive, on the island and within reach.
static func may_point(session: CoopSession, peer: int, at: Vector2) -> bool:
	var body := session.body(peer)
	if body == null or not at.is_finite() or body.meters.dead or session.off_island(peer):
		return false
	return body.position.distance_to(at) <= REACH_TILES * TILE_PX


## The loose item or creature drawn nearest `at` (session coordinates) and within `reach_tiles`, or
## null. What lies concealed, waits hidden or is not drawn is never found.
static func thing_near(session: CoopSession, at: Vector2, reach_tiles: float = SNAP_TILES) -> Node2D:
	var best: Node2D = null
	var best_px: float = reach_tiles * TILE_PX
	for node: Node in session.get_tree().get_nodes_in_group(Interactable.GROUP) + session.get_tree().get_nodes_in_group(Creature.GROUP):
		var thing: Node2D = _seen(node)
		if thing == null or CoopSession.of(thing) != session:
			continue
		var away: float = session.to_local(thing.global_position).distance_to(at)
		if away <= best_px and thing != best:
			best = thing
			best_px = away
	return best


## What `thing` is called for `by` in `locale`, or "".
static func name_of(thing: Node2D, by: Node, locale: String) -> String:
	if thing == null or not is_instance_valid(thing) or not thing.has_method(&"prompt_target"):
		return ""
	return thing.call(&"prompt_target", by, locale)


# The item or creature `node` belongs to, when this peer draws it.
static func _seen(node: Node) -> Node2D:
	var creature := node as Creature
	if creature != null:
		var drawn: bool = creature.is_visible_in_tree() and not creature.is_queued_for_deletion()
		return creature if drawn and not (creature.brain is HiddenAmbush and creature.brain.state == HiddenAmbush.State.HIDDEN) else null
	var item := node.get_parent() as WorldItem
	# despues-del-ciclon: nor one that the sea is still drawn over (WorldItem.under_sea).
	if item == null or item.is_queued_for_deletion() or not item.is_visible_in_tree() or not item.is_seen():
		return null
	return item if item.drawn_state() == WorldItem.DRAWN_NORMAL else null

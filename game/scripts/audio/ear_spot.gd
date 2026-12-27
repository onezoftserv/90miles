class_name EarSpot
extends RefCounted
## quien-mira-oye: whose ears this peer's sounds are heard with. A player who is dead, or waits on the shore for the
## others, watches a teammate (SpectateView), and from then on hears what is around that teammate and not what is
## around the place where they fell. While they walk as a crab they hear from the crab. Solo there is nobody to watch,
## so it is always their own.
## For what is around a player only: what a listener tells of its own player's body, bag and hands stays theirs.
## Every creature asks it, so it names no class that a creature does not know already: with Cangrejos named here the
## creatures' scene led back to the island's while that was being read, and the raft's site was not there.

## Where the crabs of a session are (Cangrejos.NODE_NAME).
const CRABS: NodePath = ^"Cangrejos"
const TILE_PX: float = 16.0


## The body listened with: the watched teammate's, or `peer_id`'s own; null with neither.
static func body(session: CoopSession, peer_id: int) -> PlayerBody:
	if not is_instance_valid(session):
		return null
	return session.watched if watching(session) else session.body(peer_id)


## The peer of that body.
static func peer(session: CoopSession, peer_id: int) -> int:
	return session.peer_of(session.watched) if watching(session) else peer_id


## Where the ears are (global pixels), or null with nobody to hear with.
static func at(session: CoopSession, peer_id: int) -> Variant:
	if not is_instance_valid(session):
		return null
	var crab: Node2D = _crab(session, peer_id)
	if crab != null:
		return crab.global_position
	var heard_with: PlayerBody = body(session, peer_id)
	return heard_with.global_position if is_instance_valid(heard_with) else null


## la-mar-con-lo-suyo: whether `peer_id`'s player walks as a crab: ashore, beside whoever stayed, though the friend they
## watched may have sailed (Cangrejos keeps it there, and nobody chooses whom to watch as a crab).
static func as_crab(session: CoopSession, peer_id: int) -> bool:
	return is_instance_valid(session) and _crab(session, peer_id) != null


## la-orilla-del-cangrejo: the tile of the island the ears are on: the crab's, or that of the body listened with.
static func cell(session: CoopSession, peer_id: int) -> Vector2i:
	var crab: Node2D = _crab(session, peer_id) if is_instance_valid(session) else null
	if crab != null:
		return Vector2i((session.to_local(crab.global_position) / TILE_PX).floor())
	var heard_with: PlayerBody = body(session, peer_id)
	return heard_with.cell() if is_instance_valid(heard_with) else Vector2i.ZERO


## Whether this peer hears with a teammate's ears.
static func watching(session: CoopSession) -> bool:
	return is_instance_valid(session) and is_instance_valid(session.watched) and session.watched.is_inside_tree()


# The crab of `peer_id`'s player as this peer draws it, or null.
static func _crab(session: CoopSession, peer_id: int) -> Node2D:
	var crabs: Node = session.get_node_or_null(CRABS)
	var looks: Dictionary = crabs.get(&"looks") if crabs != null else {}
	return looks[peer_id] as Node2D if looks.has(peer_id) and is_instance_valid(looks[peer_id]) else null

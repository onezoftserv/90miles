class_name RaftTow
extends RefCounted
## a-remolque (escape-routes "A boat tows the raft"): whether the party's finished raft follows a boat.
## A boat that tows (RouteData.tows_raft) brings the raft left standing on the island, once nobody is left
## there who could still sail it. Asked of what every peer already has (the raft on the beach, who is off
## the island), so nothing is sent: the host asks at the landing, the crossing's look every frame and the
## boat's prompt before the launch. The raft is known by what it carries, never by its class: naming it
## here would load it in a cycle.

const RAFT_ROUTE: StringName = &"raft"
const RAFT_NODE: NodePath = ^"Raft"


## The finished raft standing on `session`'s island, or null. A site still being built is none.
static func raft_of(session: CoopSession) -> Node2D:
	var raft := session.get_node_or_null(RAFT_NODE) as Node2D if session != null else null
	if raft == null or raft.is_queued_for_deletion() or raft.get_meta(&"recipe_id", &"") != RAFT_ROUTE:
		return null
	var integrity: Variant = raft.get(&"integrity")
	return raft if integrity is float and integrity > 0.0 else null


## Whether the crossing that left `result` was a boat's that tows, and landed whole.
static func brings(result: CrossingResult) -> bool:
	var route := GameState.content.get_entry(&"routes", result.route_id) as RouteData
	return route != null and route.tows_raft and not result.broken and not result.caught and result.integrity > 0.0 and not CrossingDrift.result_overshot(result, route)


## The raft `route`'s boat has astern now, or null: none while a living player is still ashore.
static func astern(session: CoopSession, route: RouteData) -> Node2D:
	if route == null or not route.tows_raft or session == null:
		return null
	for peer: int in session.peer_ids():
		var player := session.body(peer)
		if player != null and CoopSession.is_alive(player) and not session.off_island(peer):
			return null
	return raft_of(session)


## The launch prompt's line for `route`, boarded at `anchor` by `player`: the raft comes in tow, or it stays
## and is lost. "" with no finished raft on the island, for a raft's own launch, and while somebody who would
## not board could still sail it.
static func line_key(route: RouteData, anchor: Vector2, player: PlayerBody, session: CoopSession) -> StringName:
	if route == null or route.vessel == DataEnums.Vessel.RAFT or player == null or raft_of(session) == null:
		return &""
	var ashore: Array[PlayerBody] = []
	for peer: int in session.peer_ids():
		var other := session.body(peer)
		if other != null and CoopSession.is_alive(other) and not session.off_island(peer):
			ashore.append(other)
	if RouteLauncher.riders(route, player, ashore, anchor).size() < ashore.size():
		return &""
	return &"raft_in_tow" if route.tows_raft else &"raft_stays"

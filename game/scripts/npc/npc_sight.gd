class_name NpcSight
extends RefCounted
## Who a standing person sees (comite-del-cayo, el-inspector), by the informer's own rule
## (el-chivato "The informer"): a living player on the island, not dropped, who is neither hidden
## nor under water, within a reach in tiles. Pure reads of the host's own bodies.


## Host: the players of `session` seen from `from` (session pixels) within `tiles`.
static func seen(session: CoopSession, from: Vector2, tiles: float) -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if session == null or tiles <= 0.0:
		return found
	var reach: float = tiles * IslandLayout.TILE
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if not is_instance_valid(player) or not CoopSession.is_alive(player) or player.left_island or session.is_dropped(peer_id):
			continue
		if player.stealth_state != MovementStep.Stealth.VISIBLE:
			continue
		if player.global_position.distance_to(from) <= reach:
			found.append(player)
	return found

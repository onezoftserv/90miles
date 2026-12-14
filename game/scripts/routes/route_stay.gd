class_name RouteStay
extends RefCounted
## la-tabla (inventory-hud "Launch warning"): who a launch started from a carried item (the rigged
## board) would leave ashore, for the item line's warning before the use: each teammate on the island
## standing within the route's boarding radius of the sender who could not ride (no board of their
## own, bleeding), then each companion the launch would leave (a-bordo's `staying_names`, found by its
## group). Read on the state this peer sees; it never refuses the launch.


## The route a use of `item` (its use `use_index`) starts, or null.
static func route_of(item: ItemData, use_index: int) -> RouteData:
	if item == null or use_index < 0 or use_index >= item.uses.size():
		return null
	for effect: EffectData in item.uses[use_index].effects:
		if effect.kind == EffectData.Kind.START_ROUTE and not effect.ref_id.is_empty():
			return GameState.content.get_entry(&"routes", effect.ref_id) as RouteData
	return null


## The names, in `locale`, of who would stay if `sender` started `route` where they stand now.
static func names(route: RouteData, sender: PlayerBody, run_session: CoopSession, locale: String) -> PackedStringArray:
	var found := PackedStringArray()
	if route == null or sender == null or run_session == null or not is_instance_valid(run_session):
		return found
	var candidates: Array[PlayerBody] = []
	for peer: int in run_session.peer_ids():
		var other := run_session.body(peer)
		if other != null and not other.left_island:
			candidates.append(other)
	var anchor: Vector2 = sender.global_position
	var riders: Array[PlayerBody] = RouteLauncher.riders(route, sender, candidates, anchor)
	var radius_px: float = RouteLauncher.board_radius_px(route, candidates)
	for other: PlayerBody in candidates:
		if other == sender or riders.has(other) or other.meters.dead:
			continue
		if other.global_position.distance_to(anchor) <= radius_px:
			found.append(run_session.player_name(run_session.peer_of(other)))
	if not sender.is_inside_tree():
		return found
	for node: Node in sender.get_tree().get_nodes_in_group(&"companion_keepers"):
		if node.multiplayer == run_session.multiplayer and not node.is_queued_for_deletion() and node.has_method(&"staying_names"):
			found.append_array(node.call(&"staying_names", route, anchor, maxi(riders.size(), 1), locale))
			break
	return found

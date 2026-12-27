class_name RouteStay
extends RefCounted
## la-tabla (inventory-hud "Launch warning"): who a launch started from a carried item (the rigged
## board) would leave ashore, for the item line's warning before the use: each friend on the island who would
## not ride (far off, no board of their own, bleeding: `friends`), then each companion the launch would leave
## (a-bordo's `staying_names`, found by its
## group). Read on the state this peer sees; it never refuses the launch.


## The route a use of `item` (its use `use_index`) starts, or null.
static func route_of(item: ItemData, use_index: int) -> RouteData:
	if item == null or use_index < 0 or use_index >= item.uses.size():
		return null
	for effect: EffectData in item.uses[use_index].effects:
		if effect.kind == EffectData.Kind.START_ROUTE and not effect.ref_id.is_empty():
			return GameState.content.get_entry(&"routes", effect.ref_id) as RouteData
	return null


## uno-se-apura: the friends among `candidates` whom a launch with `riders` would leave ashore though they
## could still come: living, in play, free, and connected or at their phone (a phone says when its player leaves the
## game for a moment). One who is down counts: they need the others most.
static func friends(run_session: CoopSession, candidates: Array[PlayerBody], riders: Array[PlayerBody]) -> Array[PlayerBody]:
	var left: Array[PlayerBody] = []
	for other: PlayerBody in candidates:
		if other == null or riders.has(other) or other.meters.dead or other.captive or other.taken:
			continue
		var peer: int = run_session.peer_of(other)
		if not run_session.off_island(peer) and (not run_session.is_dropped(peer) or run_session.is_away(peer)):
			left.append(other)
	return left


## uno-se-apura: `names` as they are said: "Papo", "Papo y chela", "Papo, chela y Yuni".
static func said(names: PackedStringArray, locale: String) -> String:
	if names.size() < 2:
		return "".join(names)
	return ", ".join(names.slice(0, -1)) + MissingForUse.AND["en" if locale.begins_with("en") else "es"] + names[-1]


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
	# lo-prometido: whoever holds it could not leave now (tired, bleeding), so this use leaves nobody.
	if riders.is_empty():
		return found
	for other: PlayerBody in friends(run_session, candidates, riders):
		if other != sender:
			found.append(run_session.player_name(run_session.peer_of(other)))
	if not sender.is_inside_tree():
		return found
	for node: Node in sender.get_tree().get_nodes_in_group(&"companion_keepers"):
		if node.multiplayer == run_session.multiplayer and not node.is_queued_for_deletion() and node.has_method(&"staying_names"):
			found.append_array(node.call(&"staying_names", route, anchor, maxi(riders.size(), 1), locale))
			break
	return found


## What the rider `peer` reads while waiting on the shore after their crossing ended: who is still playing, a
## disconnected one marked (escape-routes "Split parties"). "" for anyone not waiting there. desde-la-otra-orilla: it
## is their goal (Objective).
static func waiting_line(run_session: CoopSession, peer: int) -> String:
	var own := run_session.body(peer)
	if own == null or not own.left_island or own.meters.dead:
		return ""
	# sin-gasolina: rowed away by the coast guard, not ahead of anybody: the HUD counts for them.
	if SinGasolina.of(run_session).waits(own):
		return ""
	var names: Array[String] = []
	for peer_id: int in run_session.peer_ids():
		var other := run_session.body(peer_id)
		if not other.left_island and not other.meters.dead:
			var shown: String = run_session.player_name(peer_id)
			if run_session.is_dropped(peer_id):
				shown += Habla.t(" ({desconectado|desconectada})", run_session.is_woman(peer_id))
			names.append(shown)
	if names.is_empty():
		return ""
	# con-la-patrulla-encima: whoever the cutter rammed reached no shore.
	var held: bool = own.taken or own.captive
	return Habla.t("Te tiene la patrulla. Esperando a: %s" if held else "En la orilla. Esperando a: %s") % ", ".join(names)

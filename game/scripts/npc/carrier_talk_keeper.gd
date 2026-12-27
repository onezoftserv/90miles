class_name CarrierTalkKeeper
extends NpcRole
## la-caleta (npcs-dialogue "A skipper talks at his moored boat"): an NPC who stands, by a spawn rule
## that names a route, beside that route's carrier on this island, and whom the island's rolled row
## names as the carrier (IslandRoutes.carriers: Ramón beside La Esperanza II in the coast cay's cove),
## talks about the boat from his dialogue's states named after the route:
## - `<route>_greet` on a player's first talk with him on this island;
## - `<route>_ready` while the talker meets the route's requirements (RouteLauncher.can_start: the
##   three nails in hand);
## - `<route>_chat` otherwise, by the state's pick rule.
## Who met him at the boat is kept here, apart from NpcTalk's record, so his ordinary first talk on
## another island (Ramón's greeting and favour on the first reef) still plays as a first meeting.
## gente-con-memoria: but he remembers it: the run flag `<npc>_junto_al_bote` is up from then on, and his
## greeting reads it. The other way round, whoever has already talked to him this run elsewhere hears
## `<route>_greet_met` at the boat, not his name again.
## Anywhere else (his rule names no route, or the row names someone else) it leaves the talk alone.
## - Host: when his boat sails (IslandRoutes.route_started), he sails with it: he is gone from that
##   island (a later load does not stand him again) and every peer takes his body away (`sailed`).
##   The keeper forgets where he stood, so a joiner is not told he stands.
## Works the same with exactly one player offline. Nothing is kept between runs.

## Every peer: NPC `npc_id` sailed off with his boat.
signal sailed_off(npc_id: StringName)

const NODE_NAME: StringName = &"Carrier"
const GREET: String = "%s_greet"
const READY: String = "%s_ready"
const CHAT: String = "%s_chat"
## gente-con-memoria: the greeting at the boat for a player who met him elsewhere this run, and the run flag
## he keeps of a talk by his boat.
const GREET_MET: String = "%s_greet_met"
const MET_FLAG: String = "%s_junto_al_bote"

# Host: "npc id|island index|player key" -> met at his boat.
var _met: Dictionary[String, bool] = {}
# Host: NPC id -> the island index he sailed from.
var _gone: Dictionary[StringName, int] = {}
# Host: the island's routes whose departures this role hears.
var _routes: IslandRoutes = null


func node_name() -> StringName:
	return NODE_NAME


## Every peer: the host hears the departures of this island's routes.
func island_ready() -> void:
	if not is_host():
		return
	var routes := _island_routes()
	if routes == null or (is_instance_valid(_routes) and routes == _routes):
		return
	_routes = routes
	routes.route_started.connect(_on_route_started)


func is_gone(id: StringName, index: int) -> bool:
	return _gone.get(id, -1) == index


func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	var route := boat_of(id)
	if route == null or player == null or npc_talk == null:
		return {}
	var key: int = player.get_instance_id()
	var met_key: String = _met_key(id, key)
	var first: bool = not _met.has(met_key)
	var form: String = CHAT
	if first:
		form = GREET
	elif RouteLauncher.can_start(route, player):
		form = READY
	var lines: Array[StringName] = []
	if first and npc_talk.has_met(key):
		lines = npc_talk.state_lines(StringName(GREET_MET % route.id), key, player)
	if lines.is_empty():
		lines = npc_talk.state_lines(StringName(form % route.id), key, player)
	# A skipper with no lines about his boat talks as he always does.
	if lines.is_empty():
		return {}
	_met[met_key] = true
	session().run_record.set_flag(StringName(MET_FLAG % id))
	return {"lines": lines, "first": first, "paid": false}


## trato-junto-al-bote, host: whether the player `key` (a body's instance id) has talked to skipper `id` by
## his boat on this island. Whoever has may trade with him, though his own first talk is still to come.
func met_by_boat(id: StringName, key: int) -> bool:
	return keeper != null and _met.has(_met_key(id, key))


## The route whose carrier NPC `id` stands beside and carries on the island this peer is on, still
## moored; null when he stands by no boat of his own here (on the first reef: his rule names no route).
func boat_of(id: StringName) -> RouteData:
	var routes := _island_routes()
	var npc_talk := keeper.talk_of(id) if keeper != null else null
	if routes == null or npc_talk == null or keeper.travel.island == null:
		return null
	var offered: Array[StringName] = []
	for offer: RouteData in routes.offered:
		offered.append(offer.id)
	var island_id: StringName = IslandSource.source_id(keeper.travel.island.layout)
	var rule := NpcPlacement.rule_for(npc_talk.npc, island_id, keeper.travel.history.current_index(), offered)
	if rule == null or rule.route_id.is_empty() or routes.carriers.get(rule.route_id, &"") != id:
		return null
	var sighting := routes.sightings.get(rule.route_id) as RouteSighting
	if not is_instance_valid(sighting) or sighting.gone:
		return null
	for offer: RouteData in routes.offered:
		if offer.id == rule.route_id:
			return offer
	return null


## Every peer, from the host: NPC `npc_id` sailed with his boat; his body goes.
@rpc("authority", "call_local", "reliable")
func sailed(npc_id: String) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or keeper == null or keeper.talk_of(id) == null:
		return
	keeper.withdraw(id)
	sailed_off.emit(id)


# Host: a route left the island. If an NPC standing here carries it by name, he goes with it.
func _on_route_started(route_id: StringName, _peer_ids: Array[int]) -> void:
	if not is_host() or not is_instance_valid(_routes) or not _routes.carriers.has(route_id):
		return
	var id: StringName = _routes.carriers[route_id]
	if not keeper.cells_placed().has(id):
		return
	_gone[id] = keeper.travel.history.current_index()
	sailed.rpc(String(id))


func _met_key(id: StringName, key: int) -> String:
	return "%s|%d|%d" % [id, keeper.travel.history.current_index(), key]


# The routes of the island the session is on, or null.
func _island_routes() -> IslandRoutes:
	if keeper == null or not is_instance_valid(keeper.session):
		return null
	return keeper.session.get_node_or_null(^"Routes") as IslandRoutes

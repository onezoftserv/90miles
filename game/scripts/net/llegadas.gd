class_name Llegadas
extends Node
## el-polizon (coop-networking "A newcomer goes where the party is"): somebody who joins a run already going.
## With everybody else gone from the island they are not left on it alone: they turn up on the vessel
## under way, or wait on the next shore as a rider who has arrived does. Later in the run they bring their
## share of a raft, once. Everybody reads who came. A child of the session under the same name on every
## peer. Solo: nobody joins.

## Every peer: `peer_id` came into the run. `nth` picks the line; `brought`: they carry their share.
signal arrived(peer_id: int, how: How, nth: int, brought: bool)

## On the island with the others; on the vessel the others ride; on the next shore, out of play.
enum How { ASHORE, ABOARD, AHEAD }

const NODE_NAME: StringName = &"Llegadas"
const NO_CROSSING: int = -1

var tuning: LlegadasTuning = LlegadasTuning.standard()
var session: CoopSession = null

# Host: how many have come, and the player ids that brought their share already.
var _count: int = 0
var _brought: Dictionary[String, bool] = {}


static func of(run_session: CoopSession) -> Llegadas:
	if run_session == null or not is_instance_valid(run_session):
		return null
	var keeper := run_session.get_node_or_null(NodePath(NODE_NAME)) as Llegadas
	if keeper == null:
		keeper = Llegadas.new()
		keeper.name = NODE_NAME
		keeper.session = run_session
		run_session.add_child(keeper)
	return keeper


## Host: puts `peer_id`, whose body has just come into a run already going, where the party is. Before the
## newcomer hears of the crossings, so they build the one they ride with themselves in it.
func place(peer_id: int) -> How:
	var body := session.body(peer_id)
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	if body == null or body.meters.dead or routes == null:
		return How.ASHORE
	var gone: Array[int] = _all_gone(peer_id, routes)
	if gone.is_empty():
		return How.ASHORE
	var route_id: StringName = routes.departed[gone[0]]
	var serial: int = NO_CROSSING
	for crossing: Crossing in Crossing.under_way(session):
		if crossing.has_room():
			serial = crossing.serial
			route_id = routes.departed.get(crossing.peers()[0], route_id)
			break
	_send_after(peer_id, route_id, serial)
	for other: int in session.multiplayer.get_peers():
		if other != peer_id and session.roster.has(other):
			receive_place.rpc_id(other, peer_id, String(route_id), serial)
	return How.AHEAD if serial == NO_CROSSING else How.ABOARD


## Host: hands the newcomer their share when it is time for one, and tells everybody who came.
func welcome(peer_id: int, how: How) -> void:
	var body := session.body(peer_id)
	if body == null or body.meters.dead:
		return
	var brought: bool = _give_share(peer_id, body)
	_count += 1
	for other: int in session.multiplayer.get_peers():
		if session.roster.has(other):
			receive_arrival.rpc_id(other, peer_id, how, _count, brought)
	arrived.emit(peer_id, how, _count, brought)


## Clients: the host put the newcomer `peer_id` with those who left by `route_id`: on crossing `serial`, or
## on the next shore.
@rpc("authority", "call_remote", "reliable")
func receive_place(peer_id: int, route_id: String, serial: int) -> void:
	if multiplayer.get_remote_sender_id() == CoopSession.HOST_ID:
		_send_after(peer_id, StringName(route_id), serial)


@rpc("authority", "call_remote", "reliable")
func receive_arrival(peer_id: int, how: int, nth: int, brought: bool) -> void:
	if multiplayer.get_remote_sender_id() == CoopSession.HOST_ID and how >= 0 and how < How.size():
		arrived.emit(peer_id, how as How, nth, brought)


# The living, connected others when every one of them has left the island by a route; empty when somebody
# still plays on it, or nobody is left.
func _all_gone(peer_id: int, routes: IslandRoutes) -> Array[int]:
	var gone: Array[int] = []
	for other: int in session.peer_ids():
		if other == peer_id or session.body(other).meters.dead:
			continue
		if routes.departed.has(other):
			gone.append(other)
		elif not session.is_dropped(other):
			return []
	return gone


func _send_after(peer_id: int, route_id: StringName, serial: int) -> void:
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	if routes == null or not routes.join_departed(peer_id, route_id):
		return
	var crossing := session.get_node_or_null(NodePath(Crossing.node_name_for(serial))) as Crossing
	if crossing != null:
		crossing.take_on(peer_id)
	elif serial == NO_CROSSING and session.body(peer_id) != null:
		IslandArrival.hold(session.body(peer_id))


# Nobody who comes back to the run brings it: not a kept part of a saved run, nor somebody given up as gone.
func _give_share(peer_id: int, body: PlayerBody) -> bool:
	var id: String = session.player_id_of(peer_id)
	if _islands_reached() < tuning.gift_from_island or session.has_returned(peer_id) or _brought.has(id):
		return false
	if not id.is_empty():
		_brought[id] = true
	for item: StringName in tuning.gift:
		body.inventory.add(item, tuning.gift[item])
	return true


# Asked of the session's island keeper by name: IslandTravel names this class (its SESSION_NODES).
func _islands_reached() -> int:
	for child: Node in session.get_children():
		if child.has_method(&"journey_index"):
			return child.get(&"islands_reached")
	return 1

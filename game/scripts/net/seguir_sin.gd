class_name SeguirSin
extends Node
## seguir-sin (escape-routes "Going on without waiting"): when everybody who is still on the island has left the
## keyboard ("En la luna") and the rest wait on the next shore, any of those who wait may ask to go on. The one who is
## away is called on their own screen for CALL_S; anything they press stops it. With no answer they are taken along,
## alive and with what they carry, as those the coast guard rowed away land with the party.
## Their own copy of the game counts the seconds and says that nobody answered, so a bad line can't: a friend whose
## call comes late has the whole time from when they see it, and with no word from their copy nothing happens (the
## places of those who lost the line have their own wait, CoopSession). A child of the session under the same name
## on every peer. Solo: nobody waits, so nobody can ask.

## Every peer: `peers` are being called, because `by` asked.
signal called(peers: Array[int], by: int)
## Every peer: the call is over; `back` is whoever answered, or 0 when it no longer made sense.
signal called_off(back: int)
## Every peer: nobody answered, and `peers` go along with the rest.
signal brought(peers: Array[int])

const NODE_NAME: StringName = &"SeguirSin"
const CALL_S: float = 30.0
## How much earlier than CALL_S by the host's clock a "nobody answered" may come: two clocks.
const EARLY_S: float = 1.0
## How long past CALL_S the host still waits for a word from their copy. After that their line is gone and the call
## ends: it can be made again once they have signal.
const LATE_S: float = 8.0
## A player who does anything at all, a menu or the mouse too, says so at most this often.
const HERE_EVERY_S: float = 10.0

var session: CoopSession = null
## Who is being called now, in peer order; empty when nobody is.
var calling: Array[int] = []
## The seconds left as this peer counts them. For those called, the ones that decide.
var left_s: float = 0.0

# Host: seconds since the call went out, and who said that nobody answered.
var _rung_s: float = 0.0
var _silent: Dictionary[int, bool] = {}
# This peer: seconds since it last said that somebody is here, and whether it already said nobody is.
var _said_s: float = INF
var _told: bool = false


static func of(run_session: CoopSession) -> SeguirSin:
	if run_session == null or not is_instance_valid(run_session):
		return null
	var keeper := run_session.get_node_or_null(NodePath(NODE_NAME)) as SeguirSin
	if keeper == null:
		keeper = SeguirSin.new()
		keeper.name = NODE_NAME
		keeper.session = run_session
		run_session.add_child(keeper)
	return keeper


## Who holds the party here: everybody alive who has not crossed, when each of them stands on the island away from
## the keyboard and somebody waits for them. Empty otherwise. Every peer reads the same.
func absent() -> Array[int]:
	var away: Array[int] = []
	var waited_for: bool = false
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if body == null or body.meters.dead:
			continue
		if body.left_island:
			waited_for = waited_for or (Anima.waits_ashore(body) and not session.is_dropped(peer_id))
		elif session.has_left(peer_id) or session.is_dropped(peer_id) or not body.net.net_idle:
			return []
		else:
			away.append(peer_id)
	return away if waited_for else ([] as Array[int])


## Whether `peer_id`'s player may ask to go on now: they wait, nobody is being called, and nobody who is away is
## out of reach (a friend with no signal may well be at the keys).
func may_ask(peer_id: int) -> bool:
	var body := session.body(peer_id)
	if not calling.is_empty() or body == null or not Anima.waits_ashore(body):
		return false
	var away: Array[int] = absent()
	return not away.is_empty() and not away.any(func(id: int) -> bool: return session.is_silent(id))


## This peer asks to go on without waiting any more.
func ask() -> void:
	request_go_on.rpc_id(CoopSession.HOST_ID)


@rpc("any_peer", "call_local", "reliable")
func request_go_on() -> void:
	var sender: int = _sender()
	if not multiplayer.is_server() or not may_ask(sender):
		return
	_rung_s = 0.0
	_silent.clear()
	show_call.rpc(absent(), sender)


@rpc("authority", "call_local", "reliable")
func show_call(peers: Array[int], by: int) -> void:
	calling = peers.duplicate()
	left_s = CALL_S
	_told = false
	called.emit(calling, by)


## This peer's player touched something: a key, a button, the mouse. Said at once to a call for them or while the
## others read that they are away, and otherwise only now and then.
func here() -> void:
	var line: MultiplayerPeer = multiplayer.multiplayer_peer
	# Under the host-lost screen there is nobody left to tell.
	if line == null or line.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var own: int = multiplayer.get_unique_id()
	var body := session.body(own)
	var looked_for: bool = calling.has(own) or (body != null and body.net.net_idle)
	if session.peer_ids().size() < 2 or not (looked_for or _said_s >= HERE_EVERY_S):
		return
	if looked_for and _said_s < 0.5:
		return
	_said_s = 0.0
	request_here.rpc_id(CoopSession.HOST_ID)


@rpc("any_peer", "call_local", "reliable")
func request_here() -> void:
	if not multiplayer.is_server():
		return
	var sender: int = _sender()
	session.stir(sender)
	if calling.has(sender):
		show_called_off.rpc(sender)


@rpc("authority", "call_local", "reliable")
func show_called_off(back: int) -> void:
	calling = []
	called_off.emit(back)


## A called peer's copy: its whole time went by and nobody touched it.
@rpc("any_peer", "call_local", "reliable")
func request_nobody() -> void:
	var sender: int = _sender()
	if not multiplayer.is_server() or not calling.has(sender) or _rung_s < CALL_S - EARLY_S:
		return
	_silent[sender] = true
	for peer_id: int in calling:
		if not _silent.has(peer_id):
			return
	var keeper := CompanionKeeper.of(session)
	if keeper != null:
		keeper.go_along()
	show_brought.rpc(calling)


@rpc("authority", "call_local", "reliable")
func show_brought(peers: Array[int]) -> void:
	calling = []
	_take_aboard(peers)
	for peer_id: int in peers:
		var body := session.body(peer_id)
		if body != null:
			IslandArrival.hold(body)
	brought.emit(peers)
	# The island keeper asks again whether anybody still plays here.
	session.capture_state_changed.emit()


# On the journey's last island there is no landing to come, and the summary goes by the way each one left: whoever is
# carried over arrived too, by the way off of a friend who waits.
func _take_aboard(peers: Array[int]) -> void:
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	var travel := IslandTravel.of(session)
	if routes == null or travel == null or not travel.next_id().is_empty():
		return
	for friend: int in session.peer_ids():
		var way: StringName = routes.route_left_by(friend)
		if way.is_empty() or peers.has(friend) or not Anima.waits_ashore(session.body(friend)):
			continue
		for peer_id: int in peers:
			routes.join_departed(peer_id, way)
		return


func _process(delta: float) -> void:
	_said_s += delta
	if calling.is_empty() or session == null:
		return
	left_s = maxf(left_s - delta, 0.0)
	if left_s <= 0.0 and not _told and calling.has(multiplayer.get_unique_id()):
		_told = true
		request_nobody.rpc_id(CoopSession.HOST_ID)
	if multiplayer.is_server():
		_rung_s += delta
		if absent() != calling or _rung_s > CALL_S + LATE_S:
			show_called_off.rpc(0)


# Who asked: this peer itself when it is the host's own call.
func _sender() -> int:
	var sender: int = multiplayer.get_remote_sender_id()
	return sender if sender != 0 else multiplayer.get_unique_id()

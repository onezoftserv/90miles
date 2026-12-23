class_name SinGasolina
extends Node
## sin-gasolina (guardacostas-stealth "Taken captives"): the coast guard has no gas to take a player it
## rowed away any further. After a while it sets them ashore again on the island's landing beach, with the
## empty bag it left them, having drunk, and with a jabita of food and drink the first time on each island, so
## they play on with their friends, and not from their friends' water, instead of watching until the next one.
## Only with a friend free on the island, and neither a squad ashore nor a raid; who leaves first takes them along, as
## before. A rider rammed at sea left the island and waits for the landing. A child of the session under
## the same name on every peer. Solo: a lone captive is the whole party, so nobody is ever rowed away.
## agua-con-azucar: a whole party that `la_captura` sends back has been given the same at the station.

## Every peer: `peer_id` was rowed away. `nth` picks the line.
signal rowed_away(peer_id: int, nth: int)
## Every peer: `peer_id` is ashore again, with a jabita or without. `nth` picks the line.
signal set_ashore(peer_id: int, nth: int, jabita: bool)
## agua-con-azucar: every peer: the whole party is back from the station, this peer's player with it.
signal back_from_the_station

const NODE_NAME: StringName = &"SinGasolina"
const NOT_WAITING: float = -1.0

var tuning: SinGasolinaTuning = SinGasolinaTuning.standard()
var session: CoopSession = null
## Host: where on this island the next one is set ashore, `func() -> Vector2` (IslandTravel).
var beach: Callable = Callable()

# Seconds left for each player rowed away. The host's decide; a client's are for reading.
var _left: Dictionary[PlayerBody, float] = {}
# Host: how many have been rowed away, and set ashore.
var _gone: int = 0
var _count: int = 0
# Host: who has had their jabita on this island.
var _served: Dictionary[PlayerBody, bool] = {}


static func of(run_session: CoopSession) -> SinGasolina:
	if run_session == null or not is_instance_valid(run_session):
		return null
	var keeper := run_session.get_node_or_null(NodePath(NODE_NAME)) as SinGasolina
	if keeper == null:
		keeper = SinGasolina.new()
		keeper.name = NODE_NAME
		keeper.session = run_session
		run_session.add_child(keeper)
	return keeper


## Host: another island, another jabita (IslandTravel).
func on_new_island() -> void:
	_served.clear()


func _ready() -> void:
	session.join_state_sent.connect(_tell_joiner)


## Host (agua-con-azucar, guardacostas-stealth "Capture outcome"): the whole party is about to be sent back
## to the previous island. Each living player has drunk and eaten at the station, and has the cook's jabita in
## their bag. What does not fit is returned, to be laid on the beach they are sent to.
func share_with_the_party() -> Dictionary[PlayerBody, Dictionary]:
	var no_room: Dictionary[PlayerBody, Dictionary] = {}
	for body: PlayerBody in _party():
		body.meters.thirst = maxf(body.meters.thirst, tuning.thirst_to)
		body.meters.hunger = maxf(body.meters.hunger, tuning.hunger_to)
		no_room[body] = {}
		for id: StringName in tuning.jabita:
			var left: int = tuning.jabita[id] - body.inventory.add(id, tuning.jabita[id])
			if left > 0:
				no_room[body][id] = left
	return no_room


## Host (agua-con-azucar): the party stands on that island. `no_room` is what `share_with_the_party`
## could not put in their bags. They have had this island's jabita, and every peer reads where it came from.
func on_party_sent_back(no_room: Dictionary[PlayerBody, Dictionary]) -> void:
	for body: PlayerBody in no_room:
		_served[body] = true
		for id: StringName in no_room[body]:
			session.spawn_pickup(id, no_room[body][id], body.position)
	for other: int in _others():
		receive_back.rpc_id(other)
	back_from_the_station.emit()


## Clients, from the host: the whole party was sent back, with what the station gave each of them.
@rpc("authority", "call_remote", "reliable")
func receive_back() -> void:
	if multiplayer.get_remote_sender_id() == CoopSession.HOST_ID:
		back_from_the_station.emit()


func _party() -> Array[PlayerBody]:
	var party: Array[PlayerBody] = []
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if body != null and not body.meters.dead:
			party.append(body)
	return party


## Whether `body`'s player waits to be set ashore, and the seconds left (0 once it is only a matter of who
## can bring them).
func waits(body: PlayerBody) -> bool:
	return is_instance_valid(body) and _left.has(body) and body.left_island


func left_s(body: PlayerBody) -> float:
	return _left.get(body, 0.0)


func _physics_process(delta: float) -> void:
	if session == null or multiplayer.multiplayer_peer == null or multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var host: bool = multiplayer.is_server()
	_forget_the_free(host)
	if host:
		_take_note()
	if _left.is_empty() or _scene_plays():
		return
	for body: PlayerBody in _left:
		_left[body] = maxf(_left[body] - delta, 0.0)
	if host:
		_set_down_who_is_due()


# Gone bodies are forgotten; the host also forgets, and says so, whoever landed with the party.
func _forget_the_free(host: bool) -> void:
	for body: Variant in _left.keys():
		if not is_instance_valid(body):
			_left.erase(body)
		elif host and not (body as PlayerBody).taken:
			_left.erase(body)
			for other: int in _others():
				receive_wait.rpc_id(other, session.peer_of(body as PlayerBody), NOT_WAITING)


# Host: whoever was rowed away since the last look starts to wait, and everybody hears it.
func _take_note() -> void:
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if body == null or not body.taken or body.meters.dead or _left.has(body) or session.has_left(peer_id):
			continue
		_left[body] = tuning.wait_s
		_gone += 1
		for other: int in _others():
			receive_wait.rpc_id(other, peer_id, tuning.wait_s)
			receive_gone.rpc_id(other, peer_id, _gone)
		rowed_away.emit(peer_id, _gone)


func _set_down_who_is_due() -> void:
	if not beach.is_valid() or not _friend_ashore() or RestKeeper.island_threat(session):
		return
	for body: PlayerBody in _left.keys():
		var peer_id: int = session.peer_of(body)
		if _left[body] > 0.0 or body.meters.dead or session.is_dropped(peer_id):
			continue
		var at: Vector2 = beach.call()
		var jabita: bool = not _served.has(body)
		_served[body] = true
		_count += 1
		for other: int in _others():
			receive_ashore.rpc_id(other, peer_id, at, _count, jabita)
		_set_down(peer_id, at, _count, jabita)
		body.meters.thirst = maxf(body.meters.thirst, tuning.thirst_to)
		body.meters.hunger = maxf(body.meters.hunger, tuning.hunger_to)
		if jabita:
			for id: StringName in tuning.jabita:
				body.inventory.add(id, tuning.jabita[id])
		session.capture_state_changed.emit()


## Clients, from the host: `peer_id`'s player was rowed away and has `seconds` to wait, or no longer waits
## (NOT_WAITING).
@rpc("authority", "call_remote", "reliable")
func receive_wait(peer_id: int, seconds: float) -> void:
	var body := session.body(peer_id)
	if multiplayer.get_remote_sender_id() != CoopSession.HOST_ID or body == null or not is_finite(seconds):
		return
	if seconds < 0.0:
		_left.erase(body)
	else:
		_left[body] = seconds


## Clients, from the host: `peer_id`'s player has just been rowed away.
@rpc("authority", "call_remote", "reliable")
func receive_gone(peer_id: int, nth: int) -> void:
	if multiplayer.get_remote_sender_id() == CoopSession.HOST_ID and session.body(peer_id) != null:
		rowed_away.emit(peer_id, nth)


## Clients, from the host: `peer_id`'s player is ashore again at `at`.
@rpc("authority", "call_remote", "reliable")
func receive_ashore(peer_id: int, at: Vector2, nth: int, jabita: bool) -> void:
	if multiplayer.get_remote_sender_id() == CoopSession.HOST_ID and at.is_finite():
		_set_down(peer_id, at, nth, jabita)


func _set_down(peer_id: int, at: Vector2, nth: int, jabita: bool) -> void:
	var body := session.body(peer_id)
	if body == null:
		return
	_left.erase(body)
	IslandArrival.land(body, at, body.terrain)
	body.spot_meter.clear()
	set_ashore.emit(peer_id, nth, jabita)


func _tell_joiner(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	for body: Variant in _left:
		if is_instance_valid(body):
			receive_wait.rpc_id(peer_id, session.peer_of(body as PlayerBody), _left[body])


func _others() -> Array[int]:
	var others: Array[int] = []
	for peer_id: int in multiplayer.get_peers():
		if session.roster.has(peer_id):
			others.append(peer_id)
	return others


# Nobody is set down on an island their friends have left: a friend stands on it, on their feet and free.
func _friend_ashore() -> bool:
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if body != null and not session.off_island(peer_id) and CaptureRules.is_free(CaptureRules.member_of(body, session.is_dropped(peer_id))):
			return true
	return false


func _scene_plays() -> bool:
	var scene := CaptureScene.of(session)
	return scene != null and scene.playing

class_name Cangrejos
extends Node2D
## de-cangrejo (coop-networking "Back as a crab"): a dead co-op player may walk the island as a small
## crab near the living until they come back. A child of the session under the same name on every peer.
## The host keeps and moves every crab; a client sends its asks and which way it walks, and draws what the
## host says (CangrejoLook). The crab carries one small loose thing at a time (what an ánima may nudge),
## warns of a threat that is really there (Anima's own warning, on its cooldown) and tells jokes, which
## give the living near it a little Ánimo now and then. Nothing sees it, hunts it or trips on it, and it
## takes nothing from anybody. Ashore only. Solo: a dead player's run is over, so there is never one.

## A crab came for the player of `peer_id` / it went.
signal came(peer_id: int)
signal went(peer_id: int)

enum Ask { COME, GO, CARRY, SNAP, JOKE }

const NODE_NAME: StringName = &"Cangrejos"
const TILE_PX: float = 16.0
const SEND_EVERY_S: float = 0.1
## The host goes on saying that there is none for this long, and a client that hears nothing for this long
## drops those it draws: no message lost on the way leaves a crab behind.
const QUIET_S: float = 1.5
## A walk not said again in this long has stopped.
const WALK_HOLDS_S: float = 0.5
## Where one comes up beside a friend, in order: the next side while another crab stands on the one before.
const BESIDE_PX: PackedVector2Array = [Vector2(10.0, 4.0), Vector2(-10.0, 4.0), Vector2(0.0, 9.0)]
## Nearer than this, one crab hides the other.
const APART_PX: float = 8.0


## Host: one player's crab.
class Crab:
	extends RefCounted
	var at: Vector2 = Vector2.ZERO
	## The last place out of the water it stood on.
	var dry_at: Vector2 = Vector2.ZERO
	var toward: Vector2 = Vector2.ZERO
	var toward_left_s: float = 0.0
	## What it carries: an item id and what the pick-up had; empty for nothing.
	var item_id: StringName = &""
	var load: Dictionary = {}
	var joked_at_s: float = -INF


var tuning: CangrejoTuning = CangrejoTuning.standard()
var session: CoopSession = null
## Every peer: what is drawn, by whose it is.
var looks: Dictionary[int, CangrejoLook] = {}

var _crabs: Dictionary[int, Crab] = {}
# Host: when each living player last laughed.
var _laughed_at_s: Dictionary[int, float] = {}
var _send_in_s: float = 0.0
var _quiet_s: float = INF
var _heard_s: float = 0.0


## sin-llamada: what `peer_id`'s player is seen as: their crab while they walk as one, else their body.
static func figure_of(run_session: CoopSession, peer_id: int) -> Node2D:
	var keeper: Cangrejos = of(run_session)
	return keeper.looks[peer_id] if keeper != null and keeper.looks.has(peer_id) else run_session.body(peer_id)


static func of(run_session: CoopSession) -> Cangrejos:
	if run_session == null or not is_instance_valid(run_session):
		return null
	var keeper := run_session.get_node_or_null(NodePath(NODE_NAME)) as Cangrejos
	if keeper == null:
		keeper = Cangrejos.new()
		keeper.name = NODE_NAME
		keeper.y_sort_enabled = true
		keeper.session = run_session
		run_session.anima_shown.connect(keeper._on_anima_shown)
		run_session.add_child(keeper)
	return keeper


## Whether `peer_id`'s player walks as a crab, as this peer knows it.
func has(peer_id: int) -> bool:
	return looks.has(peer_id)


## Whether the crab of `peer_id` carries something, as this peer knows it.
func carries(peer_id: int) -> bool:
	return looks.has(peer_id) and not looks[peer_id].item_id.is_empty()


## Whether `peer_id`'s player may be a crab now: dead, with a living teammate ashore.
func may_come(peer_id: int) -> bool:
	var asker := session.body(peer_id)
	return asker != null and asker.meters.dead and near_living(asker, asker.position) != null


## The living player ashore nearest `at`, or null.
func near_living(asker: PlayerBody, at: Vector2) -> PlayerBody:
	var best: PlayerBody = null
	for peer_id: int in session.peer_ids():
		var other := session.body(peer_id)
		if other == null or other == asker or other.meters.dead or session.off_island(peer_id):
			continue
		if best == null or other.position.distance_squared_to(at) < best.position.distance_squared_to(at):
			best = other
	return best


## This peer's player asks the host for `what`, beside the teammate `beside` when it is to come.
func ask(what: Ask, beside: int = 0) -> void:
	request.rpc_id(CoopSession.HOST_ID, what, beside)


## This peer's crab walks `toward` (zero: it stands).
func walk(toward: Vector2) -> void:
	request_walk.rpc_id(CoopSession.HOST_ID, toward)


@rpc("any_peer", "call_local", "reliable")
func request(what: int, beside: int) -> void:
	if multiplayer.is_server() and session.may_ask(_sender()):
		answer(_sender(), what, beside)


@rpc("any_peer", "call_local", "unreliable_ordered")
func request_walk(toward: Vector2) -> void:
	var crab: Crab = _crabs.get(_sender())
	if crab != null and toward.is_finite():
		crab.toward = toward.limit_length(1.0)
		crab.toward_left_s = WALK_HOLDS_S


## Host: does what `peer_id` asked, or nothing. Whether it did.
func answer(peer_id: int, what: int, beside: int = 0) -> bool:
	var crab: Crab = _crabs.get(peer_id)
	if what == Ask.COME:
		return crab == null and _come(peer_id, beside)
	if crab == null:
		return false
	match what:
		Ask.GO:
			_go(peer_id)
			return true
		Ask.CARRY:
			if crab.load.is_empty():
				return _take(crab)
			# Not into the water: it holds on to it.
			return crab.at == crab.dry_at and _set_down(crab)
		Ask.SNAP:
			return session.answer_anima(peer_id, Anima.Act.WARN, crab.at)
		Ask.JOKE:
			return _joke(peer_id, crab)
	return false


func _come(peer_id: int, beside: int) -> bool:
	if not may_come(peer_id):
		return false
	var asker := session.body(peer_id)
	var friend := session.body(beside)
	if friend == null or friend == asker or friend.meters.dead or session.off_island(beside):
		friend = near_living(asker, asker.position)
	var crab := Crab.new()
	crab.at = _beside(friend, crab)
	crab.dry_at = crab.at
	_crabs[peer_id] = crab
	_send_in_s = 0.0
	return true


func _go(peer_id: int) -> void:
	_set_down(_crabs[peer_id])
	_crabs.erase(peer_id)
	_send_in_s = 0.0


func _physics_process(delta: float) -> void:
	# The frame after the host's connection is lost, the peer is still there and answers nothing.
	var peer: MultiplayerPeer = session.multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	if multiplayer.is_server():
		# el-sueno-cunde: a person moves the crab, so it walks in real seconds while the others sleep.
		step(EarClock.s(delta))
	elif not looks.is_empty():
		_heard_s += delta
		if _heard_s > QUIET_S:
			_draw_all([], [], [])


## Host: the party is on another island: what a crab carried stayed on the last one.
func leave_loads() -> void:
	for crab: Crab in _crabs.values():
		crab.item_id = &""
		crab.load = {}


## Host: `delta` seconds pass for every crab, and the others hear of it.
func step(delta: float) -> void:
	for peer_id: int in _crabs.keys():
		var crab: Crab = _crabs[peer_id]
		var body := session.body(peer_id)
		var friend: PlayerBody = near_living(body, crab.at) if body != null and body.meters.dead else null
		if friend == null or session.is_dropped(peer_id):
			_go(peer_id)
			continue
		crab.toward_left_s -= delta
		if friend.position.distance_to(crab.at) > tuning.left_behind_tiles * TILE_PX:
			crab.at = _beside(friend, crab)
		elif crab.toward_left_s > 0.0:
			var speed: float = tuning.speed_tiles if crab.load.is_empty() else tuning.loaded_speed_tiles
			crab.at = stepped(crab.at, crab.toward * speed * TILE_PX * delta, friend)
		if not TerrainQuery.is_water(_ground(crab.at, friend)):
			crab.dry_at = crab.at
	_quiet_s = 0.0 if not _crabs.is_empty() else _quiet_s + delta
	_send_in_s -= delta
	if _send_in_s <= 0.0 and _quiet_s < QUIET_S:
		_send_in_s = SEND_EVERY_S
		_send()


## Where a crab at `from` stands after `by`: along each axis on its own, so it slides past what stops it,
## on ground or in the shallows, and never past `walk_tiles` from `friend` unless it is coming closer.
func stepped(from: Vector2, by: Vector2, friend: PlayerBody) -> Vector2:
	var at: Vector2 = from
	for part: Vector2 in [Vector2(by.x, 0.0), Vector2(0.0, by.y)] as Array[Vector2]:
		var next: Vector2 = at + part
		var gap: float = next.distance_to(friend.position)
		if _treads(next, friend) and (gap <= tuning.walk_tiles * TILE_PX or gap < at.distance_to(friend.position)):
			at = next
	return at


static func _ground(at: Vector2, friend: PlayerBody) -> DataEnums.Terrain:
	return friend.terrain.terrain_at(Vector2i((at / TILE_PX).floor()))


static func _treads(at: Vector2, friend: PlayerBody) -> bool:
	var ground: DataEnums.Terrain = _ground(at, friend)
	return IslandLayout.WALKABLE.has(ground) and not TerrainQuery.blocks(ground)


# cada-nombre-se-lee: two dead friends who watch the same living one came up on one point, one crab over the other.
func _beside(friend: PlayerBody, mine: Crab) -> Vector2:
	var first: Vector2 = Vector2.INF
	for side: Vector2 in BESIDE_PX:
		var at: Vector2 = friend.position + side
		if not _treads(at, friend):
			continue
		if first == Vector2.INF:
			first = at
		if not _crabs.values().any(func(other: Crab) -> bool: return other != mine and other.at.distance_to(at) < APART_PX):
			return at
	return first if first != Vector2.INF else friend.position


# The loose thing by the crab goes on its back: the pick-up leaves the ground and what it had is kept.
func _take(crab: Crab) -> bool:
	var item: WorldItem = session.anima.loose_item_near(session, crab.at)
	if item == null:
		return false
	crab.item_id = item.item_id
	crab.load = item.carried_out()
	item.queue_free()
	return true


# And back on the ground, where the crab last stood dry.
func _set_down(crab: Crab) -> bool:
	if crab.load.is_empty():
		return false
	var laid: WorldItem = session.spawn_pickup(crab.item_id, crab.load["count"], crab.dry_at)
	if laid == null:
		return false
	laid.carried_in(crab.load)
	crab.item_id = &""
	crab.load = {}
	return true


func _joke(peer_id: int, crab: Crab) -> bool:
	var now_s: float = session.clock.call()
	if now_s - crab.joked_at_s < tuning.joke_every_s or tuning.jokes_es.is_empty():
		return false
	crab.joked_at_s = now_s
	for other: int in session.peer_ids():
		var body := session.body(other)
		if body.meters.dead or session.off_island(other) or body.position.distance_to(crab.at) > tuning.laugh_tiles * TILE_PX:
			continue
		if now_s - _laughed_at_s.get(other, -INF) >= tuning.laugh_every_s:
			_laughed_at_s[other] = now_s
			body.meters.add(DataEnums.Meter.MORALE, tuning.laugh_animo)
	Fechorias.tally(session.body(peer_id), Fechorias.Deed.JOKED)
	show_joke.rpc(peer_id, randi() % tuning.jokes_es.size())
	return true


func _send() -> void:
	var peers := PackedInt32Array()
	var spots := PackedVector2Array()
	var items := PackedStringArray()
	for peer_id: int in _crabs:
		peers.append(peer_id)
		spots.append(_crabs[peer_id].at)
		items.append(String(_crabs[peer_id].item_id))
	_draw_all(peers, spots, items)
	for peer_id: int in CoopSession.run_peers(self):
		show_crabs.rpc_id(peer_id, peers, spots, items)


## Clients, from the host: every crab there is, where, and what each carries.
@rpc("authority", "call_remote", "unreliable_ordered")
func show_crabs(peers: PackedInt32Array, spots: PackedVector2Array, items: PackedStringArray) -> void:
	if multiplayer.get_remote_sender_id() != CoopSession.HOST_ID or spots.size() != peers.size() or items.size() != peers.size():
		return
	_draw_all(peers, spots, items)


@rpc("authority", "call_local", "reliable")
func show_joke(peer_id: int, index: int) -> void:
	var line: String = tuning.joke(index, CoopSession.locale_of(session), session.is_woman(peer_id))
	if looks.has(peer_id) and not line.is_empty():
		looks[peer_id].dance()
		session.show_bubble(looks[peer_id], line)


func _draw_all(peers: PackedInt32Array, spots: PackedVector2Array, items: PackedStringArray) -> void:
	_heard_s = 0.0
	for peer_id: int in looks.keys():
		if not peers.has(peer_id):
			looks[peer_id].leave()
			looks.erase(peer_id)
			went.emit(peer_id)
	for nth: int in peers.size():
		var peer_id: int = peers[nth]
		if not spots[nth].is_finite() or session.body(peer_id) == null:
			continue
		if not looks.has(peer_id):
			looks[peer_id] = CangrejoLook.make(tuning, session.player_name(peer_id), spots[nth])
			looks[peer_id].look_slot = session.body(peer_id).look_slot
			looks[peer_id].woman = session.is_woman(peer_id)
			looks[peer_id].player = session.body(peer_id)
			add_child(looks[peer_id])
			PromiseMark.play_cue(tuning.come_cue)
			came.emit(peer_id)
		looks[peer_id].target = spots[nth]
		looks[peer_id].carry(StringName(items[nth]))


# Its claws go up with the warning.
func _on_anima_shown(peer_id: int, act: int, _at: Vector2, _to: Vector2) -> void:
	if act == Anima.Act.WARN and looks.has(peer_id):
		looks[peer_id].snap()
		PromiseMark.play_cue(tuning.snap_cue)


func _sender() -> int:
	var sender: int = multiplayer.get_remote_sender_id()
	return sender if sender != 0 else multiplayer.get_unique_id()

class_name DeckKeeper
extends Node
## el-casco-por-dentro (player-movement "Rotten deck plates"; coop-networking "Broken plates on every
## peer"): the rotten decks of the wreck the party stands on. The island furnishes it where its ground
## holds the tuning's rotten plates: a session child at the same path on every peer, gone with the
## island's other furniture, so a hole lasts one stay.
## - Host: each physics frame it counts how long each player has been upright on rotten plates, in a
##   row. At the tuning's `hold_s` the plate underfoot gives: its cell becomes the hole's ground, the
##   player takes the fall, and every client with a player hears which cell and who. A joiner hears
##   every hole with the join state.
## - Every peer: `broken` holds the holes, the live ground reads them (so a client predicts its own
##   swim through one), `falls_of(peer)` counts the falls told, and `loaded` lists the plates somebody
##   stands upright on now, read from the bodies this peer sees (the creak and the shake; nothing is
##   sent for them).
## Companions and creatures break nothing. Solo: the peer is the host and nothing is sent.

## Every peer: the plate at `cell` gave; `peer`'s player fell through it (0 for a hole a joiner is told of).
signal gave(cell: Vector2i, peer: int)
## Every peer: somebody has just put their weight on the plate at `cell`.
signal creaked(cell: Vector2i)

const NAME: StringName = &"Cubierta"
const HOST_ID: int = CoopSession.HOST_ID

var tuning: DeckTuning = null
## The island's ground (the tide's live ground).
var ground: GridTerrain = null
## Every peer: the cells that have given this stay.
var broken: Dictionary[Vector2i, bool] = {}
## Every peer: the rotten plates somebody stands upright on now.
var loaded: Dictionary[Vector2i, bool] = {}
## Host: seconds each peer's player has been upright on rotten plates, in a row.
var strain_s: Dictionary[int, float] = {}
## Host: messages sent to clients (tests).
var sent_count: int = 0

var _session: CoopSession = null
# Every peer: how many times each peer's player has fallen.
var _falls: Dictionary[int, int] = {}


## Every peer: the deck keeper of `session`'s island whose ground is `of_ground`, or null when no cell
## of that ground is a rotten plate.
static func furnish(session: CoopSession, of_ground: GridTerrain, of_tuning: DeckTuning = null) -> DeckKeeper:
	if session == null or of_ground == null:
		return null
	var use: DeckTuning = of_tuning if of_tuning != null else DeckTuning.standard()
	if not of_ground.cells.values().has(use.rotten_terrain):
		return null
	var keeper := DeckKeeper.new()
	keeper.name = NAME
	keeper.tuning = use
	session.add_child(keeper)
	keeper.setup(session, of_ground)
	return keeper


## The deck keeper of `session`'s island, or null.
static func of(session: CoopSession) -> DeckKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as DeckKeeper


func setup(session: CoopSession, of_ground: GridTerrain) -> void:
	_session = session
	ground = of_ground
	if tuning == null:
		tuning = DeckTuning.standard()
	if session != null and not session.join_state_sent.is_connected(_send_all_to):
		session.join_state_sent.connect(_send_all_to)


## How many times `peer`'s player has fallen through this ship's decks, as this peer has heard.
func falls_of(peer: int) -> int:
	return _falls.get(peer, 0)


## Whether `body` puts its whole weight on the ground: on its feet on the island, not on all fours, not
## lying down, dragged, led away or gone.
static func bears_down(body: PlayerBody) -> bool:
	if body.meters.dead or body.meters.downed or body.downed or body.left_island or body.taken or body.captive or body.rest_state != 0:
		return false
	return body.movement_state == MovementStep.Move.WALK or body.movement_state == MovementStep.Move.RUN


func _physics_process(delta: float) -> void:
	advance(delta)


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## Every peer: which plates are loaded now. Host: the players' time on them, and the plates that give.
func advance(delta: float) -> void:
	if _session == null or ground == null or tuning == null:
		return
	var now: Dictionary[Vector2i, bool] = {}
	for peer: int in _session.peer_ids():
		var body := _session.body(peer)
		if body == null:
			continue
		var cell: Vector2i = body.cell()
		if ground.terrain_at(cell) != tuning.rotten_terrain or not bears_down(body):
			strain_s.erase(peer)
			continue
		now[cell] = true
		if not loaded.has(cell):
			creaked.emit(cell)
		if not is_host():
			continue
		strain_s[peer] = strain_s.get(peer, 0.0) + delta
		if strain_s[peer] >= tuning.hold_s:
			strain_s.erase(peer)
			now.erase(cell)
			_drop(peer, body, cell)
	loaded = now


# Host: the plate at `cell` gives under `peer`'s player: the hole, the fall, and the clients told.
func _drop(peer: int, body: PlayerBody, cell: Vector2i) -> void:
	body.interaction_hold.cancel(body)
	body.meters.harm(tuning.fall_health, DeathCause.FALL)
	if tuning.fall_bleeds and not body.meters.dead:
		body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_open(cell, peer)
	if not is_inside_tree():
		return
	for other: int in multiplayer.get_peers():
		if _session.body(other) != null:
			receive_breaks.rpc_id(other, PackedInt32Array([cell.x, cell.y]), peer)
			sent_count += 1


# Every peer: `cell` is a hole from now on. On the host the creatures' grids follow.
func _open(cell: Vector2i, peer: int) -> void:
	if broken.has(cell) or ground == null or ground.terrain_at(cell) != tuning.rotten_terrain:
		return
	broken[cell] = true
	ground.cells[cell] = tuning.hole_terrain
	ground.revision += 1
	if peer != 0:
		_falls[peer] = falls_of(peer) + 1
	if is_host():
		var tide := TideKeeper.of(_session)
		if tide != null:
			tide.ground_changed(cell)
	gave.emit(cell, peer)


# Host: a joiner or a rejoined player hears every hole after the world state that loads the island.
func _send_all_to(peer: int) -> void:
	if broken.is_empty() or not is_host() or not is_inside_tree() or not multiplayer.get_peers().has(peer):
		return
	var all := PackedInt32Array()
	for cell: Vector2i in broken:
		all.append(cell.x)
		all.append(cell.y)
	receive_breaks.rpc_id(peer, all, 0)
	sent_count += 1


## Clients: the host's plates at these cells (x, y pairs) gave, under `peer`'s player (0: earlier).
@rpc("authority", "call_remote", "reliable")
func receive_breaks(cells: PackedInt32Array, peer: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	for i: int in range(0, cells.size() - 1, 2):
		_open(Vector2i(cells[i], cells[i + 1]), peer)

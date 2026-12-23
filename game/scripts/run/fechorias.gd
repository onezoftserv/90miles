class_name Fechorias
extends Node
## los-nombretes (endings-progression "A nickname for each player"): what one player got up to in this run,
## counted. A child of the player's body on every peer, made the first time it is asked for. The host counts
## (`tally`) where the thing happens and tells the others through the session; a run saved and gone on with
## keeps the count (RunSnapshot). It changes nothing in the run: the summary reads it. The same with exactly
## one player offline.

## In this order on the wire and in a saved run: new ones go last.
enum Deed { THREW, BONKED, GOT_BONKED, GAVE, RAISED, FISHED, BUILT, HEALED, ROPED, LOST_DRAW, JOKED, POINTED, CLIMBED, BITTEN, READ, WENT_DOWN, BATTED, ATE, FELL_IN, SEEN }

const NODE_NAME: StringName = &"Fechorias"
## More than any run gets to; what a peer takes from the host is held to it.
const MOST: int = 9999

var body: PlayerBody = null
## One count per Deed; a run kept by a version that counted fewer has none of the rest.
var counts: PackedInt32Array = PackedInt32Array():
	set(value):
		counts = value
		counts.resize(Deed.size())
var _tells_joiners: bool = false


func _init() -> void:
	counts.resize(Deed.size())


static func of(player: PlayerBody) -> Fechorias:
	if player == null or not is_instance_valid(player):
		return null
	var found := player.get_node_or_null(NodePath(NODE_NAME)) as Fechorias
	if found == null:
		found = Fechorias.new()
		found.name = NODE_NAME
		found.body = player
		player.add_child(found)
	return found


## Host: `player` did `deed` once more. Nothing on any other peer, outside a run or for the dead (but for
## what only the dead do).
static func tally(player: PlayerBody, deed: Deed) -> void:
	if player == null or not is_instance_valid(player) or not player.is_inside_tree() or (player.meters.dead and deed != Deed.JOKED):
		return
	var peer: MultiplayerPeer = player.multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED or not player.multiplayer.is_server():
		return
	var kept := of(player)
	kept.counts[deed] = mini(kept.counts[deed] + 1, MOST)
	kept.tell()


func count(deed: Deed) -> int:
	return counts[deed]


## A peer that is not the host, from the host (the session checked the sender). Anything malformed is dropped.
func take(row: PackedInt32Array) -> void:
	if row.size() != Deed.size():
		return
	for value: int in row:
		if value < 0 or value > MOST:
			return
	counts = row


## Host: what they have been up to, to every peer.
func tell() -> void:
	var session := CoopSession.of(body)
	if session == null:
		return
	if not _tells_joiners:
		_tells_joiners = true
		session.join_state_sent.connect(func(_peer_id: int) -> void: tell())
	session.tell_fechorias(session.peer_of(body), counts)

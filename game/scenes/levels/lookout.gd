class_name Lookout
extends Interactable
## el-faro (island-generation "The lighthouse lookout"): a place to climb and look out from (the
## lighthouse's top). Holding interact climbs it: the climber pays the POI's harvest effects (5
## energy, as a palm), the host finds every escape route of the island not yet found (as Tomás does
## on arrival), and every peer is told who climbed and which routes that climb found. Each peer then
## writes what the top shows from the journey and the run seed, in its own language (RumboWords), so
## nothing else crosses the wire. It may be climbed again; a route is found once. PoiFittings stands
## it on its POI's cell, on every peer, under the same name. The tower itself is the POI's decor look.

## Every peer, when a player reaches the top: their peer and the ids of the routes this climb found
## (empty once the island's are all found).
signal looked_out(by_peer: int, found: PackedStringArray)
## la-neblina, every peer: a player went up in a weather that hides the islands and saw nothing. It
## cost nothing and found nothing.
signal fogged_in(by_peer: int)

## Every lookout joins it (the HUD's journey words follow them).
const LOOKOUT_GROUP: StringName = &"lookouts"
## Its node name is this and the POI's id.
const NAME_PREFIX: String = "Lookout_"
## Seconds of holding to climb.
const HOLD_S: float = 3.0
const PROMPT: StringName = &"climb_lookout"
const HOST_ID: int = CoopSession.HOST_ID
## The most route ids a message from the host may carry.
const MAX_FOUND: int = 16
## The session's routes node (the island names it so).
const ROUTES_PATH: NodePath = ^"Routes"

var poi: PoiData = null
## What the top shows (PoiData.vantage).
var vantage: PoiData.Vantage = PoiData.Vantage.NONE
## Host: climbs made (tests).
var climbs: int = 0

var _session: CoopSession = null


func _init() -> void:
	add_to_group(LOOKOUT_GROUP)


## Every peer: follows `data` (its vantage and climbing cost) in `session`. Call once, with this node
## in the session.
func setup(session: CoopSession, data: PoiData) -> void:
	_session = session
	poi = data
	vantage = data.vantage
	hold_time_s = HOLD_S
	prompt_id = PROMPT
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


# Host: a player reached the top.
func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or player.meters.dead or _session == null or not multiplayer.is_server():
		return
	var weather: WeatherData = _session.sky.weather.current if _session.sky != null else null
	if weather != null and weather.islands_hidden:
		var blind: int = _session.peer_of(player)
		fogged_in.emit(blind)
		for other: int in multiplayer.get_peers():
			if _session.body(other) != null:
				receive_fog.rpc_id(other, blind)
		return
	if poi != null:
		for effect: EffectData in poi.harvest_effects:
			EffectApplier.apply(effect, player, null)
	var found := PackedStringArray()
	var routes := _session.get_node_or_null(ROUTES_PATH) as IslandRoutes
	if routes != null:
		for route_id: StringName in routes.reveal_all():
			found.append(String(route_id))
	climbs += 1
	var peer: int = _session.peer_of(player)
	looked_out.emit(peer, found)
	# Only to clients with a player in the session: a peer still joining has no island to look from.
	for other: int in multiplayer.get_peers():
		if _session.body(other) != null:
			receive_look.rpc_id(other, peer, found)


## Clients: the host's player `peer` reached the top, and that climb found the routes `found`.
@rpc("authority", "call_remote", "reliable")
func receive_look(peer: int, found: PackedStringArray) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or found.size() > MAX_FOUND:
		return
	looked_out.emit(peer, found)


## Clients (la-neblina): the host's player `peer` went up and the fog hid everything.
@rpc("authority", "call_remote", "reliable")
func receive_fog(peer: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	fogged_in.emit(peer)

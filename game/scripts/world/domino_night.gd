class_name DominoNight
extends Node
## el-domino (island-generation "The dominoes night", survival-meters "A night at the dominoes table",
## coop-networking "The dominoes table on every peer"): the dominoes' night on an island, on every peer.
##
## The island furnishes it in the session on every peer under one name, so its message to clients lands;
## only the host acts. Two jobs:
## - The box. When the dominoes' set piece stands on this island of the run (from island 2, never the
##   last island nor off the graph, one stay in five on its own dice, once a run), the host lays the box
##   as an ordinary pick-up 2 to 4 walking steps from the raft's build site (`lay_box`, from the island's
##   `place_pickups`: a client runs `furnish` before it knows it is one) and sets the run flag.
## - The game. Whatever island the box was carried to, a player's DEAL use reaches the host as
##   `CoopSession.dealt`: the host seats a table round the dealer on the island's RestKeeper (the players
##   beside them, or with none a companion: the solo alternative) or has the dealer told why not. While a
##   companion holds the seat, the host gets the table up when it goes. When dawn ends a full game the host
##   sets Ánimo to its ceiling for everyone at the table and the crabs eat what was left out near the deal
##   point; every player on the island reads it.

const NODE_NAME: StringName = &"DominoNight"
const HOST_ID: int = CoopSession.HOST_ID
const TILE: float = 16.0
const REST_NAME: NodePath = ^"Rest"
const FEAST_LINE: StringName = &"dominoes_feast"
const NO_FEAST_LINE: StringName = &"dominoes_no_feast"
const FOOD_TAG: DataEnums.ItemTag = DataEnums.ItemTag.FOOD
## No deal point.
const NO_POINT: Vector2 = Vector2.INF

var tuning: DominoTuning = DominoTuning.standard()
var words: HudText = HudText.load_default()
## Host: where the game at the table was dealt (the dealer's global position), NO_POINT with none.
var deal_px: Vector2 = NO_POINT
## Host: the companion who took the seat (an NPC id), empty when players sit.
var companion_id: StringName = &""
## Host: the stacks the last feast took (tests).
var eaten: int = -1
## Every peer: the lines this peer was shown (tests).
var said: Array[StringName] = []

var _session: CoopSession = null
var _rest: RestKeeper = null


## Every peer: the dominoes' keeper in `session`, made once; returns it.
static func furnish(session: CoopSession) -> DominoNight:
	if session == null:
		return null
	var found := session.get_node_or_null(NodePath(NODE_NAME)) as DominoNight
	if found != null and not found.is_queued_for_deletion():
		return found
	var keeper := DominoNight.new()
	keeper.name = NODE_NAME
	session.add_child(keeper)
	keeper.setup(session)
	DominoTable.furnish(session)
	return keeper


## The keeper in `session`, or null.
static func of(session: CoopSession) -> DominoNight:
	return session.get_node_or_null(NodePath(NODE_NAME)) as DominoNight if session != null else null


## Whether the dominoes' set piece stands on island `journey_index` of the run `run_seed`: its own roll
## (SetPieceSites.rolled: never at seed 0, never before island 2), never on the run's `last` island.
static func stands(piece: SetPieceData, run_seed: int, journey_index: int, last: bool) -> bool:
	return piece != null and not last and SetPieceSites.rolled(piece, run_seed, journey_index)


## The set piece's data, or null.
static func piece() -> SetPieceData:
	var id: StringName = DominoTuning.standard().piece_id
	if GameState.content == null or not GameState.content.has_entry(SetPieceSites.SET_PIECES, id):
		return null
	return GameState.content.get_entry(SetPieceSites.SET_PIECES, id) as SetPieceData


## The cells the box may lie on, in reading order: open land cells `camp_steps` walking steps from `site`
## (both ends kept), with no pick-up lying on them (`taken`): no palm, bench, chest, sign, tide pool,
## scenery or standing POI on them, and no roof over them, so the box lies in plain sight.
static func camp_cells(built: IslandLayout, site: Vector2i, steps: Vector2i, taken: Dictionary[Vector2i, bool] = {}) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if built == null or site.x < 0:
		return cells
	var busy: Dictionary[Vector2i, bool] = cluttered(built)
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(site)
	for cell: Vector2i in walk:
		if walk[cell] < steps.x or walk[cell] > steps.y or taken.has(cell) or busy.has(cell):
			continue
		if IslandLayout.LAND.has(built.terrain.terrain_at(cell)) and not built.terrain.is_roofed(cell):
			cells.append(cell)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return cells


## The cells of `built` something already stands on: palms, the bench, the chest, signs, tide pools,
## scenery (a route's starter POI and a standing POI among it). el-entierro reads it too.
static func cluttered(built: IslandLayout) -> Dictionary[Vector2i, bool]:
	var busy: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in built.palms:
		busy[cell] = true
	for cell: Vector2i in built.tide_pools:
		busy[cell] = true
	busy[built.workbench] = true
	busy[built.chest] = true
	for entry: Dictionary in built.signs:
		busy[entry.get("cell", Vector2i(-1, -1))] = true
	for entry: Dictionary in built.decor:
		busy[entry.get("cell", Vector2i(-1, -1))] = true
	for id: StringName in built.poi_cells:
		busy[built.poi_cells[id]] = true
	return busy


## Host: lays the box on the island `built` (island `journey_index` of the run, `last` when it is the
## run's last, `off_graph` for the secret cay) when the piece stands there and the run has no box yet,
## and sets the run flag. Returns the pick-up laid, or null (a client, nothing to lay, no cell).
static func lay_box(session: CoopSession, built: IslandLayout, journey_index: int, last: bool, off_graph: bool) -> WorldItem:
	if session == null or built == null or off_graph or not session.multiplayer.is_server():
		return null
	var tuning: DominoTuning = DominoTuning.standard()
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = seed_value if seed_value is int else 0
	if not stands(piece(), run_seed, journey_index, last):
		return null
	if session.run_record != null and session.run_record.has_flag(tuning.flag):
		return null
	var site: Vector2i = built.raft_site if built.raft_site.x >= 0 else built.solo_spawn
	var taken: Dictionary[Vector2i, bool] = {}
	if session.pickups != null:
		for node: Node in session.pickups.get_children():
			var lying := node as WorldItem
			if lying != null and not lying.is_queued_for_deletion():
				taken[Vector2i((lying.position / TILE).floor())] = true
	var cells: Array[Vector2i] = camp_cells(built, site, tuning.camp_steps, taken)
	if cells.is_empty():
		return null
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, journey_index, String(tuning.piece_id), "box"])
	var cell: Vector2i = cells[dice.randi_range(0, cells.size() - 1)]
	var box: WorldItem = session.spawn_pickup(tuning.item_id, 1, IslandLayout.cell_center(cell))
	if box != null and session.run_record != null:
		session.run_record.set_flag(tuning.flag)
	return box


## Every peer: follows `session`. Call once, with this node in the session.
func setup(session: CoopSession) -> void:
	_session = session
	if not session.dealt.is_connected(_on_dealt):
		session.dealt.connect(_on_dealt)


## Whether this peer decides the table: the host (or a bare keeper in a test), never a client whose link to
## the host is gone (asking a closed peer who it is only raises engine errors under the host-lost screen).
func is_host() -> bool:
	if _session == null or not is_inside_tree() or not _session.is_inside_tree():
		return true
	var peer: MultiplayerPeer = _session.multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _session.multiplayer.is_server()


func _physics_process(_delta: float) -> void:
	if _session != null and is_inside_tree() and _session.is_inside_tree() and is_host():
		step()


## Host, one step: a companion who holds the seat and has left the table (dead, frightened, fled, off the
## island or strayed past `companion_stray_tiles` from the deal point) ends the game for the table.
func step() -> void:
	if companion_id.is_empty() or deal_px == NO_POINT:
		return
	var rest := _rest_keeper()
	if rest == null or rest.table_peers().is_empty():
		return
	var body: CompanionBody = _seated_companion()
	if body == null or body.global_position.distance_to(deal_px) > tuning.companion_stray_tiles * TILE:
		rest.break_table(RestKeeper.Note.TABLE_BROKEN)


## Host: `dealer`'s player dealt the dominoes: a table sits round them, or they are told why not. Returns
## the note told (TABLE_SAT when a table sat; NONE when nothing was told).
func deal(dealer: int) -> RestKeeper.Note:
	var rest := _rest_keeper()
	var body := _session.body(dealer) if _session != null else null
	if rest == null or body == null or not _can_sit(dealer, body) or rest.state_of(dealer) != RestKeeper.State.AWAKE:
		return RestKeeper.Note.NONE
	var why: RestKeeper.Note = _refusal(body, rest)
	if why != RestKeeper.Note.NONE:
		rest.tell(dealer, why)
		return why
	var seats: Array[int] = [dealer]
	seats.append_array(partners(dealer))
	var companion: StringName = &""
	if seats.size() == 1:
		companion = companion_near(body.global_position)
		if companion.is_empty():
			rest.tell(dealer, RestKeeper.Note.TABLE_NOBODY)
			return RestKeeper.Note.TABLE_NOBODY
	if not rest.table_ended.is_connected(_on_table_ended):
		rest.table_ended.connect(_on_table_ended)
	var seated: Array[int] = rest.sit_at_table(seats)
	if seated.is_empty():
		return RestKeeper.Note.NONE
	deal_px = body.global_position
	companion_id = companion
	return RestKeeper.Note.TABLE_SAT


## Host: the other players who sit with `dealer`, nearest first, at most `seats` - 1: each within
## `table_tiles` of the dealer, able to act, awake, standing still, on land and not thirsting.
func partners(dealer: int) -> Array[int]:
	var found: Array[int] = []
	var rest := _rest_keeper()
	var body := _session.body(dealer) if _session != null else null
	if rest == null or body == null:
		return found
	var reach: float = tuning.table_tiles * TILE
	var dist: Dictionary[int, float] = {}
	for peer: int in _session.peer_ids():
		if peer == dealer:
			continue
		var other := _session.body(peer)
		if other == null or not _can_sit(peer, other) or rest.state_of(peer) != RestKeeper.State.AWAKE:
			continue
		if other.intent.direction != Vector2.ZERO or other.intent.run or other.intent.interact_held:
			continue
		if TerrainQuery.is_water(other.terrain.terrain_at(other.cell())) or other.meters.thirst <= 0.0:
			continue
		var d: float = other.global_position.distance_to(body.global_position)
		if d <= reach:
			found.append(peer)
			dist[peer] = d
	found.sort_custom(func(a: int, b: int) -> bool: return dist[a] < dist[b] or (dist[a] == dist[b] and a < b))
	return found.slice(0, maxi(tuning.seats - 1, 0))


## Host: the nearest companion within `table_tiles` of `at` who may take the seat (alive, ashore on this
## island, not frightened, not fled), by NPC id; empty with none.
func companion_near(at: Vector2) -> StringName:
	var keeper := CompanionKeeper.of(_session) if _session != null else null
	if keeper == null:
		return &""
	var best: StringName = &""
	var best_d: float = tuning.table_tiles * TILE
	var ids: Array[StringName] = []
	ids.assign(keeper.members.keys())
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for id: StringName in ids:
		var body: CompanionBody = _usable_companion(keeper.members[id])
		if body == null:
			continue
		var d: float = body.global_position.distance_to(at)
		if d <= best_d:
			best = id
			best_d = d
	return best


# Host: the refusals before anyone sits, in their order: a game already at the table, the dealer in the
# water, a threat under way, the dealer's thirst empty.
func _refusal(body: PlayerBody, rest: RestKeeper) -> RestKeeper.Note:
	if not rest.table_peers().is_empty():
		return RestKeeper.Note.TABLE_BUSY
	if TerrainQuery.is_water(body.terrain.terrain_at(body.cell())):
		return RestKeeper.Note.TABLE_WET
	if rest.under_threat():
		return RestKeeper.Note.TABLE_THREAT
	if body.meters.thirst <= 0.0:
		return RestKeeper.Note.TABLE_THIRST
	return RestKeeper.Note.NONE


# Whether `body` may sit at all: alive, on its feet, free, connected and on the island.
func _can_sit(peer: int, body: PlayerBody) -> bool:
	if body.meters.dead or body.meters.downed or body.meters.last_stand or body.captive or _session.is_dropped(peer):
		return false
	return not body.left_island and not body.taken and not _session.has_left(peer)


# The companion body of `member` if it may sit or keep its seat, else null.
func _usable_companion(member: CompanionKeeper.Member) -> CompanionBody:
	if member == null or member.where != CompanionKeeper.Where.ISLAND or member.state == null:
		return null
	if not member.state.alive or member.state.afraid or member.state.fled:
		return null
	var body: CompanionBody = member.body
	if not is_instance_valid(body) or body.is_queued_for_deletion() or not body.is_inside_tree():
		return null
	return body


# The companion who holds the seat, if it still may, else null.
func _seated_companion() -> CompanionBody:
	var keeper := CompanionKeeper.of(_session) if _session != null else null
	if keeper == null or not keeper.members.has(companion_id):
		return null
	return _usable_companion(keeper.members[companion_id])


# Host: the use reached the session.
func _on_dealt(player: PlayerBody) -> void:
	if not is_host() or _session == null or player == null:
		return
	deal(_session.peer_of(player))


# Host: the game at the table is over. A full one: Ánimo to its ceiling for everyone who sat, and the
# crabs' feast near the deal point, told on every peer.
func _on_table_ended(peers: Array[int], full: bool) -> void:
	var at: Vector2 = deal_px
	deal_px = NO_POINT
	companion_id = &""
	if not full or _session == null:
		return
	# lo-vivido-cuenta: the run remembers a night played whole.
	_session.run_record.set_flag(RunRecord.DOMINOES_FLAG)
	for peer: int in peers:
		var body := _session.body(peer)
		if body != null and not body.meters.dead:
			body.meters.morale = body.meters.morale_ceiling
	if at == NO_POINT:
		return
	eaten = feast(at)
	_tell_feast(eaten > 0)


## Host: the crabs eat what was left out within `feast_tiles` of `at`: every loose food pick-up, whole,
## and every food stack on an open bundle. Returns how many pick-ups and stacks went.
func feast(at: Vector2) -> int:
	var reach: float = tuning.feast_tiles * TILE
	var taken: int = 0
	if _session.pickups != null:
		for node: Node in _session.pickups.get_children():
			var item := node as WorldItem
			if item == null or item.count <= 0 or item.is_queued_for_deletion() or not _is_food(item.item_id):
				continue
			if item.global_position.distance_to(at) > reach:
				continue
			item.count = 0
			item.interactable.enabled = false
			item.queue_free()
			taken += 1
	for node: Node in get_tree().get_nodes_in_group(JabaAbierta.GROUP):
		var bundle := node as JabaAbierta
		if bundle == null or bundle.is_queued_for_deletion() or not _session.is_ancestor_of(bundle):
			continue
		if bundle.global_position.distance_to(at) <= reach:
			taken += bundle.lose_food()
	return taken


func _is_food(item_id: StringName) -> bool:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData if GameState.content.has_entry(&"items", item_id) else null
	return item != null and item.tags.has(FOOD_TAG)


# Host: every player on the island reads the feast's line (or that the crabs found nothing).
func _tell_feast(any: bool) -> void:
	_show_feast(any)
	for peer: int in _peers_in_run():
		receive_feast.rpc_id(peer, any)


## Every peer: the host says how the crabs' night went.
@rpc("authority", "call_remote", "reliable")
func receive_feast(any: bool) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		_show_feast(any)


func _show_feast(any: bool) -> void:
	if not DroneKeeper.on_the_island(_own_body()):
		return
	var key: StringName = FEAST_LINE if any else NO_FEAST_LINE
	said.append(key)
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, words.line(key, "es"), words.line(key, "en"))


# The island's rest keeper, or null.
func _rest_keeper() -> RestKeeper:
	if not is_instance_valid(_rest) and _session != null:
		_rest = _session.get_node_or_null(REST_NAME) as RestKeeper
	return _rest


# This peer's own player, or null.
func _own_body() -> PlayerBody:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return null
	return _session.body(_session.multiplayer.get_unique_id())


# Host: the clients with a player in this run.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	if _session == null or not is_inside_tree() or not _session.is_inside_tree():
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers

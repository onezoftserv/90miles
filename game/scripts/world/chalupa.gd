class_name Chalupa
extends Node
## la-chalupa (island-generation "The patrol dinghy"; escape-routes "Steal the guard's dinghy";
## guardacostas-stealth "A boat whose dinghy was stolen"; coop-networking "The guard's dinghy on every
## peer"): the patrol squad's dinghy, left alone on the beach of the island the party stands on while the
## squad searches inland. The island furnishes it when the piece fits the island's own family
## (SetPieceSites.fits_family: the families whose patrol lands squads) and its roll holds for the island
## (SetPieceSites.rolled): a session child at the same path on every peer, gone with the island's other
## furniture.
## - Host: the first time a boat of the island has its squad ashore and searching (not heading back) with
##   every soldier more than `alone_tiles` from the beached dinghy, while a player is on the island and
##   the run never stole one (its flag, read then), the route `chalupa` is granted beside the dinghy
##   (IslandRoutes.grant) and every client in the run hears where it lies. Once a stay.
## - Host: when that squad heads back, rows out or is gone with its boat before anyone took the dinghy,
##   its carrier goes on every peer (IslandRoutes.share_care) and every client hears it.
## - Host: when the route starts (IslandRoutes.route_started), its riders who were captives are freed and
##   the boat loses its dinghy (PatrolRoute.lose_dinghy). The route's own start effects set the run flag
##   and give the thief the patrol's logbook page.
## - Every peer: this peer's player, on the island, reads each line, the compass point from their own
##   place. A joiner hears the state after its join state, with no line.
## Solo: the peer is the host and nothing is sent.

## The dinghy was left alone at `at` (session space) on this peer (`live`: as it happened, not caught up).
signal left_alone(at: Vector2, live: bool)
## The squad came back for the dinghy before anyone took it, on this peer.
signal came_back()
## Host: the dinghy was stolen by the riders of `peer_ids`.
signal stolen_by(peer_ids: Array[int])

## Its node name in the session.
const NAME: StringName = &"Chalupa"
const TILE: float = 16.0
const HOST_ID: int = CoopSession.HOST_ID
const SET_PIECES: StringName = &"set_pieces"
## The island's routes, a session child.
const ROUTES_NODE: NodePath = ^"Routes"
## HUD lines (HudText.lines): where the dinghy lies, by the compass point from the reader.
const ALONE_NORTH: StringName = &"chalupa_sola_n"
const ALONE_SOUTH: StringName = &"chalupa_sola_s"
const ALONE_EAST: StringName = &"chalupa_sola_e"
const ALONE_WEST: StringName = &"chalupa_sola_w"
const BACK_LINE: StringName = &"chalupa_vuelve"
## No point yet: the dinghy was not left alone.
const NO_POINT: Vector2 = Vector2.INF
const NO_CELL: Vector2i = Vector2i(-1, -1)
## A sanity bound on a point from a message: within this many pixels of the island's origin.
const MAX_POINT_PX: float = 65536.0

var tuning: ChalupaTuning = null
var piece: SetPieceData = null
var words: HudText = HudText.load_default()
## Which island of the journey this is (1-based): seeds the dice.
var journey_index: int = 0
## Where the dinghy lies (session space: its landing cell's centre), NO_POINT until it is left alone.
var dinghy_px: Vector2 = NO_POINT
## The squad came back for it, or its boat left, before anyone took it.
var back: bool = false
## Host: the dinghy was stolen.
var stolen: bool = false
## Host: nothing more to offer this stay (offered once, or the run stole one before).
var done: bool = false
## Host: the boat whose dinghy was left alone.
var boat: Creature = null
## The HUD lines this peer said, and the host's messages to clients (tests, the run bot).
var said: Array[StringName] = []
var sent_count: int = 0

var _session: CoopSession = null


## Every peer: the patrol dinghy of the island `index` (1-based) of `session`'s run, on an island of
## `family`, or null when its set piece does not fit the family or its roll does not hold there (never at
## run seed 0). The run flag is not read here (a joiner's flags may come before or after its island is
## built, and the keeper must stand at the same path on every peer for the host's messages): the host
## reads it at the moment.
static func furnish(session: CoopSession, family: DataEnums.ChainFamily, index: int) -> Chalupa:
	if session == null:
		return null
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = seed_value if seed_value is int else 0
	if not stands(piece_of(ChalupaTuning.standard()), family, run_seed, index):
		return null
	var keeper := Chalupa.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, index)
	return keeper


## The set piece `of_tuning` names, or null.
static func piece_of(of_tuning: ChalupaTuning, catalog: ContentCatalog = null) -> SetPieceData:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if of_tuning == null or content == null or not content.has_entry(SET_PIECES, of_tuning.piece_id):
		return null
	return content.get_entry(SET_PIECES, of_tuning.piece_id) as SetPieceData


## Whether the patrol dinghy stands on the island `index` of the run `run_seed`, of `family`.
static func stands(of_piece: SetPieceData, family: DataEnums.ChainFamily, run_seed: int, index: int) -> bool:
	return SetPieceSites.fits_family(of_piece, family) and SetPieceSites.rolled(of_piece, run_seed, index)


## The patrol dinghy of `session`'s island, or null.
static func of(session: CoopSession) -> Chalupa:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as Chalupa


## The line key for a dinghy lying at `offset` (its place less the reader's, session space): the larger
## of the two offsets names the compass point (north is up the screen; a tie reads east or west).
static func alone_line(offset: Vector2) -> StringName:
	if absf(offset.x) >= absf(offset.y):
		return ALONE_EAST if offset.x >= 0.0 else ALONE_WEST
	return ALONE_SOUTH if offset.y > 0.0 else ALONE_NORTH


## Every peer: follows the patrol dinghy of island `index` in `session` (null in unit tests: then it is
## the host and sends nothing).
func setup(session: CoopSession, index: int) -> void:
	_session = session
	tuning = ChalupaTuning.standard() if tuning == null else tuning
	piece = piece_of(tuning)
	journey_index = index
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


func _physics_process(delta: float) -> void:
	step(delta)


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## Whether the dinghy is left alone on this peer's word (it may have been taken or gone back since).
func was_left() -> bool:
	return dinghy_px != NO_POINT


## `delta` seconds, on the host: the dinghy left alone, then the squad coming back for it.
func step(_delta: float) -> void:
	if not is_host():
		return
	if dinghy_px == NO_POINT:
		if not done:
			_watch_for_alone()
		return
	if stolen or back:
		return
	if _squad_came_back():
		mark_back()


## Host: the boat `by` left its dinghy alone on `landing`: the run's flag is read now (a run that stole a
## dinghy never meets the piece again); then the route is granted beside it and every client in the run
## hears where it lies. Nothing more is offered this stay either way. Returns whether it was offered.
func leave_alone(by: Creature, landing: Vector2i) -> bool:
	if done or not is_host():
		return false
	done = true
	if _session != null and _session.run_record != null and not tuning.flag.is_empty() and _session.run_record.has_flag(tuning.flag):
		return false
	var routes: IslandRoutes = _island_routes()
	if routes == null or not routes.grant(tuning.route_id, &"", landing):
		return false
	boat = by
	if not routes.route_started.is_connected(_on_route_started):
		routes.route_started.connect(_on_route_started)
	var at: Vector2 = IslandLayout.cell_center(landing)
	for peer: int in _peers_in_run():
		receive_alone.rpc_id(peer, at)
		sent_count += 1
	_alone_at(at, true)
	return true


## Host: the squad came back for the dinghy (or its boat left) before anyone took it: its carrier goes on
## every peer, every client in the run hears it, and this peer's player reads its line. Once.
func mark_back() -> void:
	if back or stolen or dinghy_px == NO_POINT or not is_host():
		return
	back = true
	var routes: IslandRoutes = _island_routes()
	if routes != null:
		routes.share_care(tuning.route_id, false, 0, true)
	for peer: int in _peers_in_run():
		receive_back.rpc_id(peer)
		sent_count += 1
	_say(BACK_LINE)
	came_back.emit()


## Clients: the host saw the dinghy left alone at `at` (session space).
@rpc("authority", "call_remote", "reliable")
func receive_alone(at: Vector2) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or dinghy_px != NO_POINT or not _valid(at):
		return
	_alone_at(at, true)


## Clients: the squad came back for the dinghy before anyone took it.
@rpc("authority", "call_remote", "reliable")
func receive_back() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or dinghy_px == NO_POINT or back:
		return
	back = true
	_say(BACK_LINE)
	came_back.emit()


## Clients, a joiner or a player back in the run: where the dinghy lies and whether the squad came back
## for it. No line.
@rpc("authority", "call_remote", "reliable")
func receive_state(at: Vector2, was_back: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or not _valid(at):
		return
	var first: bool = dinghy_px == NO_POINT
	dinghy_px = at
	back = was_back
	if first:
		left_alone.emit(at, false)


func _alone_at(at: Vector2, live: bool) -> void:
	dinghy_px = at
	if live:
		var own: PlayerBody = _own_body()
		var from: Vector2 = own.position if own != null else at
		_say(alone_line(at - from))
	left_alone.emit(at, live)


# Host: the first boat of the island whose squad is ashore and searching, its dinghy not stolen, with
# every soldier more than `alone_tiles` from the dinghy, while a player is on the island.
func _watch_for_alone() -> void:
	if not _anyone_on_the_island():
		return
	for candidate: Creature in InformerKeeper.boats_of(_session):
		var route := candidate.brain as PatrolRoute
		if route == null or candidate.dinghy_stolen or candidate.squad_state != PatrolRoute.Squad.ASHORE:
			continue
		if not route.squad_ashore() or route.squad_leaving():
			continue
		var landing: Vector2i = route.landing_cell()
		if landing.x < 0 or not soldiers_beyond(route, landing, tuning.alone_tiles):
			continue
		leave_alone(candidate, landing)
		return


## Whether every living soldier of `route`'s squad stands more than `tiles` from `landing`'s centre.
static func soldiers_beyond(route: PatrolRoute, landing: Vector2i, tiles: float) -> bool:
	var centre: Vector2 = IslandLayout.cell_center(landing)
	for soldier: Creature in route.soldiers:
		if not is_instance_valid(soldier) or soldier.is_queued_for_deletion():
			continue
		if soldier.position.distance_to(centre) <= tiles * TILE:
			return false
	return true


# Host: the dinghy's squad heads back, rows out or is gone, or its boat is.
func _squad_came_back() -> bool:
	if not is_instance_valid(boat) or boat.is_queued_for_deletion():
		return true
	var route := boat.brain as PatrolRoute
	if route == null or boat.squad_state != PatrolRoute.Squad.ASHORE:
		return true
	return route.squad_leaving()


# Host: the route started: its riders who were captives go free, and the boat loses its dinghy.
func _on_route_started(route_id: StringName, peer_ids: Array[int]) -> void:
	if route_id != tuning.route_id or stolen or not is_host():
		return
	stolen = true
	if _session != null:
		for peer: int in peer_ids:
			var body: PlayerBody = _session.body(peer)
			if body != null and body.captive:
				CaptureRules.release(body)
	if is_instance_valid(boat) and boat.brain is PatrolRoute:
		(boat.brain as PatrolRoute).lose_dinghy()
	stolen_by.emit(peer_ids)


func _island_routes() -> IslandRoutes:
	if _session == null or not is_instance_valid(_session):
		return null
	return _session.get_node_or_null(ROUTES_NODE) as IslandRoutes


# This peer's player reads `key` while on the island: at sea, or gone by a route, it reads nothing.
func _say(key: StringName) -> void:
	if not _own_on_the_island():
		return
	said.append(key)
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, words.line(key, "es"), words.line(key, "en"))


# Host: a joiner or a player back in the run hears the dinghy's state, after the world state that loads
# its island.
func _send_to(peer: int) -> void:
	if not is_host() or not is_inside_tree() or peer == HOST_ID or dinghy_px == NO_POINT:
		return
	if not multiplayer.get_peers().has(peer):
		return
	receive_state.rpc_id(peer, dinghy_px, back or stolen)
	sent_count += 1


static func _valid(at: Vector2) -> bool:
	return at.is_finite() and absf(at.x) <= MAX_POINT_PX and absf(at.y) <= MAX_POINT_PX


# The players of the session, in peer order.
func _bodies() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if _session == null or not is_instance_valid(_session):
		return found
	var peers: Array[int] = _session.peer_ids()
	peers.sort()
	for peer: int in peers:
		var body: PlayerBody = _session.body(peer)
		if body != null:
			found.append(body)
	return found


# Whether any player of the session is on the island (with no session, a test's host: yes).
func _anyone_on_the_island() -> bool:
	if _session == null:
		return true
	for body: PlayerBody in _bodies():
		if DroneKeeper.on_the_island(body):
			return true
	return false


# This peer's own player, or null.
func _own_body() -> PlayerBody:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return null
	return _session.body(_session.multiplayer.get_unique_id())


# Whether this peer's own player is on the island (with no session or out of the tree, a test's: yes).
func _own_on_the_island() -> bool:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return true
	return DroneKeeper.on_the_island(_own_body())


# Host: the clients with a player in this run.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	if _session == null or not is_inside_tree() or not _session.is_inside_tree():
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers

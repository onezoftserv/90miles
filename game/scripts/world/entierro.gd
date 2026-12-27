class_name Entierro
extends Node
## el-entierro (island-generation "The funeral", survival-meters "Burying a companion" and "Leaving a
## companion unburied", coop-networking "The funeral on every peer"): the island's keeper of the dead
## companions' graves, a session child named `Entierro` on every peer, furnished with the island, so it
## goes with the island's furniture when the party travels. The host gives each dead companion's body its
## place once (a body lost at sea on the shore of the first island it can lie on, a body ashore its grave
## beside where it fell) and spawns its grave (Sepultura); it digs, closes a grave (the Ánimo of those
## standing by, the luto's cross, the body taken away), brings the gulls and takes the loss of leaving a
## body unburied, once a body. Each peer shows its own player the first sight of a washed-up body; the
## host tells every peer the burial, the gulls and the departure. With exactly 1 player, offline,
## nothing is sent.

## The lines it shows, in the order of `LINE_KEYS`.
enum Line { SEEN, BURIED, GULLS, LEFT }

const NODE_NAME: StringName = &"Entierro"
const HOST_ID: int = CoopSession.HOST_ID
const ROUTES_NODE: NodePath = ^"Routes"
const NPCS: StringName = &"npcs"
const LINE_KEYS: Array[StringName] = [&"entierro_seen", &"entierro_buried", &"entierro_gulls", &"entierro_left"]
## The second run flag of a companion, once buried: `set_piece:the_funeral:<id>_enterrado`.
const BURIED_SUFFIX: String = "_enterrado"
const TILE: float = 16.0
const NO_CELL: Vector2i = Vector2i(-1, -1)
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var tuning: EntierroTuning = EntierroTuning.standard()
var words: HudText = HudText.load_default()
## The island's number in the run.
var journey_index: int = 1
## Whether whoever was lost at sea comes ashore here.
var washes_ashore: bool = true
## Every peer: the lines shown on this peer's screen, each [Line, companion id] (the tests read it).
var said: Array[Array] = []
## Host: the messages it sent (the solo tests read it).
var sent_count: int = 0

var _session: CoopSession = null
var _built: IslandLayout = null
var _routes: IslandRoutes = null
# Host: each open grave's coming on the island clock, and whether its loss was taken, by grave name.
var _came_s: Dictionary[StringName, float] = {}
var _paid: Dictionary[StringName, bool] = {}
# Every peer: the washed-up bodies its own player has seen, by companion id.
var _seen: Dictionary[StringName, bool] = {}


## Every peer: the funeral's keeper of the island `built`, island `index` of the run, in `session`, made
## once; returns it.
## lo-que-dice-la-regla: on an island `off_graph` (the secret cay) the sea leaves nobody: they come ashore on the next.
static func furnish(session: CoopSession, built: IslandLayout, index: int, off_graph: bool = false) -> Entierro:
	if session == null:
		return null
	var found := session.get_node_or_null(NodePath(NODE_NAME)) as Entierro
	if found != null and not found.is_queued_for_deletion():
		return found
	var keeper := Entierro.new()
	keeper.name = NODE_NAME
	keeper.washes_ashore = not off_graph
	session.add_child(keeper)
	keeper.setup(session, built, index)
	return keeper


## The keeper in `session`, or null.
static func of(session: CoopSession) -> Entierro:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NODE_NAME)) as Entierro


## The run flag set once companion `id`'s body has its place (or was found to have none).
static func flag_of(id: StringName) -> StringName:
	return SetPieceSites.flag_of(EntierroTuning.standard().piece_id, id)


## The run flag set once companion `id` is buried.
static func buried_flag_of(id: StringName) -> StringName:
	return SetPieceSites.flag_of(EntierroTuning.standard().piece_id, StringName(String(id) + BURIED_SUFFIX))


## Companion `id`'s name in `locale`, or its id.
static func name_of(id: StringName, locale: String) -> String:
	if GameState.content != null and GameState.content.has_entry(NPCS, id):
		var npc := GameState.content.get_entry(NPCS, id) as NpcData
		if npc != null:
			return npc.get_display_name(locale)
	return String(id)


## The shore cell of `built` a washed-up body of companion `id` lies on, on island `index` of the run
## `run_seed`: a beach cell with water on one of its four sides, not tidal, roofed or cluttered, not a
## landing cell; one of those `wash_tiles` from the first landing cell by the dice of the run, the island
## and the companion, else the nearest one past that band, else the farthest from the landing. NO_CELL
## when the island has none (the buoy).
static func shore_cell(built: IslandLayout, run_seed: int, index: int, id: StringName, with_tuning: EntierroTuning = null) -> Vector2i:
	var used: EntierroTuning = with_tuning if with_tuning != null else EntierroTuning.standard()
	if built == null:
		return NO_CELL
	var landings: Array[Vector2i] = built.landing_cells()
	var from: Vector2i = landings[0] if not landings.is_empty() else built.solo_spawn
	var busy: Dictionary[Vector2i, bool] = DominoNight.cluttered(built)
	for cell: Vector2i in landings:
		busy[cell] = true
	var band: Array[Vector2i] = []
	var past: Vector2i = NO_CELL
	var past_d: float = INF
	var far: Vector2i = NO_CELL
	var far_d: float = -1.0
	for cell: Vector2i in _cells_of(built):
		if not _is_shore(built, cell, busy, used):
			continue
		var tiles: float = Vector2(cell - from).length()
		if tiles >= used.wash_tiles.x and tiles <= used.wash_tiles.y:
			band.append(cell)
		if tiles >= used.wash_tiles.x and tiles < past_d:
			past = cell
			past_d = tiles
		if tiles > far_d:
			far = cell
			far_d = tiles
	if not band.is_empty():
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([run_seed, index, String(id), "orilla"])
		return band[dice.randi_range(0, band.size() - 1)]
	return past if past != NO_CELL else far


## The cell of `built` a body lying on `at` is buried in: the nearest, by distance then reading order,
## within `grave_reach_tiles` whose ground takes a shovel (`grave_terrains`), not tidal, roofed or
## cluttered. NO_CELL with none (rock, roots, the cliff all round).
static func grave_cell(built: IslandLayout, at: Vector2i, with_tuning: EntierroTuning = null) -> Vector2i:
	var used: EntierroTuning = with_tuning if with_tuning != null else EntierroTuning.standard()
	if built == null:
		return NO_CELL
	var busy: Dictionary[Vector2i, bool] = DominoNight.cluttered(built)
	var reach: int = used.grave_reach_tiles
	var best: Vector2i = NO_CELL
	var best_d: float = INF
	for dy: int in range(-reach, reach + 1):
		for dx: int in range(-reach, reach + 1):
			var cell: Vector2i = at + Vector2i(dx, dy)
			var tiles: float = Vector2(dx, dy).length()
			if tiles > float(reach) or not _in_bounds(built, cell) or not _takes_a_grave(built, cell, busy, used):
				continue
			# Rows are walked top to bottom and cells left to right: a tie keeps the first, in reading order.
			if tiles < best_d:
				best = cell
				best_d = tiles
	return best


## Every peer: how good the ground is for a pit at a point, given from `at` (session coordinates), what a grave there
## asks to know where its own goes: 2 where it takes a shovel, 1 where it is dry and does not, 0 for the water.
func shovel_ground(at: Vector2) -> Callable:
	if _built == null:
		return Callable()
	var busy: Dictionary[Vector2i, bool] = DominoNight.cluttered(_built)
	return func(off: Vector2) -> int:
		var cell: Vector2i = CreatureNav.cell_of(at + off)
		if not _in_bounds(_built, cell) or TerrainQuery.is_water(_built.terrain.terrain_at(cell)):
			return 0
		return 2 if _takes_a_grave(_built, cell, busy, tuning) else 1


## Every peer: follows `session` on island `index` of the run, `built`. Call once, with this node in the
## session.
func setup(session: CoopSession, built: IslandLayout, index: int) -> void:
	_session = session
	_built = built
	journey_index = index
	# Whoever joins had the graves before this island.
	for grave: Sepultura in graves():
		grave.queue_redraw()


## Whether this peer decides the funeral: the host, never a client whose link to the host is gone (asking a
## closed peer who it is only raises engine errors under the host-lost screen).
func is_host() -> bool:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return false
	var peer: MultiplayerPeer = _session.multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _session.multiplayer.is_server()


func _physics_process(_delta: float) -> void:
	step()


## Every peer, each physics step: the host places the bodies, digs nothing (the graves report their
## digs) and brings the gulls; every peer watches its own player's first sight of a washed-up body.
func step() -> void:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return
	if is_host():
		_follow_routes()
		_place_bodies()
		_watch_gulls()
	_watch_sight()


## The graves on this island, in tree order.
func graves() -> Array[Sepultura]:
	var found: Array[Sepultura] = []
	if _session == null or not is_inside_tree():
		return found
	for node: Node in get_tree().get_nodes_in_group(Sepultura.GRAVES):
		var grave := node as Sepultura
		if grave != null and not grave.is_queued_for_deletion() and _session.is_ancestor_of(grave):
			found.append(grave)
	return found


## The grave of companion `id` on this island, or null.
func grave_of(id: StringName) -> Sepultura:
	for grave: Sepultura in graves():
		if grave.npc_id == id:
			return grave
	return null


## Whether `body` may dig a spadeful: alive and able to act, nobody's captive, standing on land.
func can_dig(body: PlayerBody) -> bool:
	if body == null or not is_instance_valid(body) or not NpcRole.can_act(body) or body.captive or body.terrain == null:
		return false
	return not TerrainQuery.is_water(body.terrain.terrain_at(body.cell()))


## Host: spawns companion `id`'s grave at `at` (drawing the companion's figure when `with_figure`), starts
## its gulls' clock and hears its digs. Returns it, or null on a client.
func place(id: StringName, at: Vector2, with_figure: bool) -> Sepultura:
	if not is_host():
		return null
	var grave: Sepultura = _session.spawn_grave(id, at, with_figure)
	if grave == null:
		return null
	_came_s[grave.name] = clock_s()
	grave.interacted.connect(_on_dug.bind(grave))
	return grave


## Host: `by` dug a spadeful at `grave`, with a tool that digs when `with_tool`: its work grows by one, or
## by the tool's, the spadeful's energy is taken, and the last spadeful closes it. Returns whether it dug.
func dig(grave: Sepultura, by: PlayerBody, with_tool: bool) -> bool:
	if not is_host() or grave == null or not is_instance_valid(grave) or grave.closed or not can_dig(by):
		return false
	by.meters.add(DataEnums.Meter.ENERGY, -tuning.dig_energy)
	grave.depth = mini(grave.depth + (tuning.tool_depth if with_tool else tuning.hand_depth), tuning.depth)
	if grave.depth >= tuning.depth:
		close(grave)
	return true


## Host: the body goes into `grave`: every living player within `attend_tiles` gains `bury_morale` (the
## ceiling still caps it), the luto's cross stands on it, a body that lay ashore is taken away, the run
## gets the companion's `_enterrado` flag and every player on the island reads the burial.
func close(grave: Sepultura) -> void:
	if not is_host() or grave == null or not is_instance_valid(grave) or grave.closed:
		return
	grave.depth = tuning.depth
	grave.closed = true
	for player: PlayerBody in _living_on_island():
		if player.global_position.distance_to(grave.global_position) <= tuning.attend_tiles * TILE:
			player.meters.add(DataEnums.Meter.MORALE, tuning.bury_morale)
	_raise_cross(grave)
	if not grave.figure:
		var keeper := CompanionKeeper.of(_session)
		if keeper != null:
			keeper.lay_to_rest(grave.npc_id)
	if _session.run_record != null:
		_session.run_record.set_flag(buried_flag_of(grave.npc_id))
	_tell(Line.BURIED, grave.npc_id)


## The island clock in seconds since the run's first dawn (the host's climate), or 0 with none.
func clock_s() -> float:
	var climate: ClimateState = _session.climate if _session != null else null
	if climate == null:
		return 0.0
	return float(climate.day - 1) * DayClock.DAY_S + climate.time_of_day_s


## Whether the loss of leaving `grave` was already taken (by its gulls or the party sailing).
func paid(grave: Sepultura) -> bool:
	return grave != null and _paid.get(grave.name, false)


# Host: the dig `grave` reported (with the tool in hand, if the hold took a tool verb).
func _on_dug(by: Node, grave: Sepultura) -> void:
	dig(grave, by as PlayerBody, grave.used_verb != null)


# Host: each dead companion with no funeral flag gets its body's place: one lost at sea on this island's
# shore when it has a shore cell (else it waits for the next island), one ashore its grave beside its
# body (or nothing, with no ground for one within reach).
func _place_bodies() -> void:
	if not SetPieceSites.allows(tuning.piece_id) or _session.run_record == null:
		return
	var keeper := CompanionKeeper.of(_session)
	if keeper == null:
		return
	for id: StringName in keeper.members:
		var member: CompanionKeeper.Member = keeper.members[id]
		if member == null or member.fate != EndingRoleData.NpcEndState.DIED:
			continue
		var flag: StringName = flag_of(id)
		if _session.run_record.has_flag(flag):
			continue
		if member.where == CompanionKeeper.Where.GONE:
			if not washes_ashore:
				continue
			var shore: Vector2i = shore_cell(_built, _run_seed(), journey_index, id, tuning)
			if shore == NO_CELL:
				continue
			_session.run_record.set_flag(flag)
			place(id, IslandLayout.cell_center(shore), true)
		elif member.where == CompanionKeeper.Where.ISLAND:
			_session.run_record.set_flag(flag)
			if not is_instance_valid(member.body) or member.body.is_queued_for_deletion():
				continue
			var cell: Vector2i = grave_cell(_built, CreatureNav.cell_of(_session.to_local(member.body.global_position)), tuning)
			if cell != NO_CELL:
				place(id, IslandLayout.cell_center(cell), false)


# Host: an open grave whose body came `gulls_after_s` ago on the island clock, by day, gets its gulls; the
# first time, every living player on the island loses `leave_morale` and reads it, unless the party's
# sailing already took it.
func _watch_gulls() -> void:
	var now: float = clock_s()
	if _session.climate != null and _session.climate.phase == DataEnums.DayPhase.NIGHT:
		return
	for grave: Sepultura in graves():
		if grave.closed or grave.gulls or not _came_s.has(grave.name):
			continue
		if now - _came_s[grave.name] < tuning.gulls_after_s:
			continue
		grave.gulls = true
		if paid(grave):
			continue
		_paid[grave.name] = true
		_weigh(_living_on_island())
		_tell(Line.GULLS, grave.npc_id)


# Host: hears the island's routes start.
func _follow_routes() -> void:
	if is_instance_valid(_routes):
		return
	_routes = _session.get_node_or_null(ROUTES_NODE) as IslandRoutes
	if _routes != null and not _routes.route_started.is_connected(_on_route_started):
		_routes.route_started.connect(_on_route_started)


# Host: a route started. When it took the last living players off the island, each open grave whose loss
# was not taken costs every living player of the run `leave_morale`, and each reads it.
func _on_route_started(_route_id: StringName, _peer_ids: Array[int]) -> void:
	if not is_host() or not _living_on_island().is_empty():
		return
	for grave: Sepultura in graves():
		if grave.closed or paid(grave):
			continue
		_paid[grave.name] = true
		_weigh(_living_in_run())
		_tell(Line.LEFT, grave.npc_id)


# Host: each of `players` loses `leave_morale`.
func _weigh(players: Array[PlayerBody]) -> void:
	for player: PlayerBody in players:
		player.meters.add(DataEnums.Meter.MORALE, tuning.leave_morale)


# Host: the luto's cross on `grave`, with an epitaph of its pool (they name nobody).
func _raise_cross(grave: Sepultura) -> AnimoPlace:
	var places := AnimoPlaces.of(_session)
	if places == null or places.lines == null:
		return null
	var epitaph := places.epitaph_for(_run_seed() + journey_index + grave.get_index())
	if epitaph == null:
		return null
	return places.raise_cross(grave.position, epitaph.id, AnimoPlaces.CrossKind.FALLEN)


# Every peer: its own player's first sight of a washed-up body, once a body.
func _watch_sight() -> void:
	var waiting: Array[Sepultura] = []
	for grave: Sepultura in graves():
		if grave.figure and not grave.closed and not _seen.has(grave.npc_id):
			waiting.append(grave)
	if waiting.is_empty():
		return
	var own: PlayerBody = _own_body()
	if not DroneKeeper.on_the_island(own):
		return
	for grave: Sepultura in waiting:
		if not grave.figure or grave.closed or _seen.has(grave.npc_id):
			continue
		if own.global_position.distance_to(grave.global_position) <= tuning.sight_tiles * TILE:
			_seen[grave.npc_id] = true
			_say(Line.SEEN, grave.npc_id)


# Host: every player on the island reads `line` about companion `id` (the departure's: every living
# player of the run).
func _tell(line: Line, id: StringName) -> void:
	_show(line, id)
	for peer: int in _peers_in_run():
		receive_line.rpc_id(peer, line, String(id))
		sent_count += 1


## Every peer, from the host: line `line` about companion `id`.
@rpc("authority", "call_remote", "reliable")
func receive_line(line: int, id: String) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or line < 0 or line >= LINE_KEYS.size():
		return
	_show(line as Line, StringName(id))


func _show(line: Line, id: StringName) -> void:
	var own: PlayerBody = _own_body()
	if line == Line.LEFT:
		if own == null or own.meters == null or own.meters.dead:
			return
	elif not DroneKeeper.on_the_island(own):
		return
	_say(line, id)


func _say(line: Line, id: StringName) -> void:
	said.append([line, id])
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return
	var key: StringName = LINE_KEYS[line]
	NoteLabel.show_in(_session, words.line(key, "es") % name_of(id, "es"), words.line(key, "en") % name_of(id, "en"))


# The living players still on the island.
func _living_on_island() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if _session == null:
		return found
	for peer: int in _session.peer_ids():
		var body: PlayerBody = _session.body(peer)
		if DroneKeeper.on_the_island(body):
			found.append(body)
	return found


# Every living player of the run, wherever they are.
func _living_in_run() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if _session == null:
		return found
	for peer: int in _session.peer_ids():
		var body: PlayerBody = _session.body(peer)
		if body != null and body.meters != null and not body.meters.dead:
			found.append(body)
	return found


# This peer's own player, or null.
func _own_body() -> PlayerBody:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return null
	var peer: MultiplayerPeer = _session.multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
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


func _run_seed() -> int:
	var seed_value: Variant = _session.world_state.get("run_seed", 0) if _session != null else 0
	return seed_value if seed_value is int else 0


# Every cell of `built`, in reading order.
static func _cells_of(built: IslandLayout) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in built.size.y:
		for x: int in built.size.x:
			cells.append(Vector2i(x, y))
	return cells


static func _in_bounds(built: IslandLayout, cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < built.size.x and cell.y < built.size.y


# A beach cell with water beside it that a body may lie on.
static func _is_shore(built: IslandLayout, cell: Vector2i, busy: Dictionary[Vector2i, bool], used: EntierroTuning) -> bool:
	if built.terrain.terrain_at(cell) != DataEnums.Terrain.BEACH or busy.has(cell):
		return false
	if built.terrain.is_roofed(cell) or built.terrain.tidal.has(cell):
		return false
	for side: Vector2i in SIDES:
		var next: Vector2i = cell + side
		if _in_bounds(built, next) and used.water_terrains.has(built.terrain.terrain_at(next)):
			return true
	return false


# Ground a grave is dug in: a shovel's ground, not tidal, roofed or cluttered.
static func _takes_a_grave(built: IslandLayout, cell: Vector2i, busy: Dictionary[Vector2i, bool], used: EntierroTuning) -> bool:
	if busy.has(cell) or built.terrain.is_roofed(cell) or built.terrain.tidal.has(cell):
		return false
	return used.grave_terrains.has(built.terrain.terrain_at(cell))

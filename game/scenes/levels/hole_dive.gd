class_name HoleDive
extends Node2D
## el-hoyo-azul (island-generation "Diving for the outboard"): a hole whose standing POI asks for
## dives (PoiData.dive_count: the blue hole's 3) holds that POI's prize at the bottom
## (PoiData.dive_prize_id: the outboard). A dive (MovementStep.Move.DIVE, a crouch in the water) that
## spends the POI's `dive_s` on deep water within `dive_reach_tiles` of the hole's middle counts once;
## coming up ends it, and the next dive starts from nothing. The party's dives add up: a lone player
## makes them all, two share them. Each counted dive is told to every peer (`dive_counted`: the
## notice row, DiveWatch); at the last the host lays the prize as a heavy find (HeavyLoads.lay) on the
## rim cell nearest the middle that is not the sign's, and every peer hears that the prize is up
## (`prize_raised`). The count is the island's, kept by this node, so it goes with the island when
## the party travels. PoiFittings stands it on its POI's cell, on every peer, under the same name; a
## joiner hears the count with the join state, and is told nothing as news. Solo has no client, so
## nothing is sent.
## la-sala-de-maquinas: a ship's POI names the spot aboard the dives are made at (`dive_spot`: the
## freighter's engine room, whose water joins the sea), and the creature each counted dive calls there
## (`dive_calls_id`: El Tigre): the host makes the dives' middle its home and sends it to them.
##
## Borrowed (design.md "Reference games"): Brogue CE's `updatePlayerUnderwaterness` (only a body in
## deep water is under), as the dive rule; Don't Starve Together's sunken chest that comes up from the
## sea floor as a heavy object carried in both hands (wiki pages "Sunken Chest", "Heavy Objects").

## Every peer, for a counted dive: how many the party has made and how many raise the prize.
signal dive_counted(count: int, needed: int)
## Every peer, when the last dive raised the prize (its item id).
signal prize_raised(item_id: StringName)

## Its node name is this and the POI's id.
const NAME_PREFIX: String = "HoleDive_"
## Every hole joins it (the HUD's dive lines follow them).
const GROUP: StringName = &"hole_dives"
const HOST_ID: int = CoopSession.HOST_ID
const NO_CELL: Vector2i = Vector2i(-1, -1)
## How far (cells, Chebyshev) from the middle the prize may be laid.
const RIM_SEARCH_CELLS: int = 8
const STEPS_4: Array[Vector2i] = [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]

var poi: PoiData = null
## The dives that raise the prize (PoiData.dive_count).
var needed: int = 0
## The party's counted dives: the host's, which every client hears.
var count: int = 0
## The prize is up: the host's, which every client hears.
var raised: bool = false
## The deep cell farthest from anything that is not deep in the water the POI stands by.
var middle_cell: Vector2i = NO_CELL
## Where the host lays the prize.
var prize_cell: Vector2i = NO_CELL

var _session: CoopSession = null
var _ground: TerrainQuery = null
# Host: per body (instance id), the seconds this dive has spent in reach, and whether it counted.
var _spent_s: Dictionary[int, float] = {}
var _counted: Dictionary[int, bool] = {}


func _init() -> void:
	add_to_group(GROUP)


## Every peer: follows `data` (its dives, reach and prize) for the hole beside `anchor` on `built`, in
## `session`, whose middle is `at` when the POI's ship names it (`dive_spot`). Call once, with this node in
## the session. With no session (unit tests) it keeps its count as the host and sends nothing.
func setup(session: CoopSession, data: PoiData, built: IslandLayout, anchor: Vector2i, at: Vector2i = NO_CELL) -> void:
	_session = session
	poi = data
	needed = maxi(data.dive_count, 0)
	_ground = built.terrain
	middle_cell = at if at != NO_CELL else middle_of(built.terrain, built.size, anchor)
	prize_cell = rim_cell(built.terrain, built.size, middle_cell, anchor)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


## The first keeper of dives `session` stands (an island has one at most), or null.
static func of(session: CoopSession) -> HoleDive:
	if session == null or not session.is_inside_tree():
		return null
	for node: Node in session.get_tree().get_nodes_in_group(GROUP):
		if node is HoleDive and node.get_parent() == session and not node.is_queued_for_deletion():
			return node as HoleDive
	return null


## Whether `data` asks for dives that raise a prize.
static func is_dive(data: PoiData) -> bool:
	return data != null and data.dive_count > 0 and not data.dive_prize_id.is_empty()


## The middle of the water beside `anchor`: the deep cell of the brackish and deep water joined to it
## (4 ways) farthest from any cell of that water that is not deep (squared distance; ties by reading
## order). NO_CELL with no deep water there.
static func middle_of(terrain: TerrainQuery, size: Vector2i, anchor: Vector2i) -> Vector2i:
	var body: Array[Vector2i] = _water_by(terrain, size, anchor)
	var deep: Array[Vector2i] = []
	var edge: Array[Vector2i] = []
	for cell: Vector2i in body:
		if terrain.terrain_at(cell) == DataEnums.Terrain.DEEP:
			deep.append(cell)
		else:
			edge.append(cell)
	var best: Vector2i = NO_CELL
	var best_d: int = -1
	for cell: Vector2i in deep:
		var nearest: int = 1 << 30
		for other: Vector2i in edge:
			nearest = mini(nearest, (cell - other).length_squared())
		if nearest > best_d or nearest == best_d and (cell.y < best.y or cell.y == best.y and cell.x < best.x):
			best = cell
			best_d = nearest
	return best


## Where the prize is laid: the walkable land cell nearest `middle` (squared distance; ties by
## reading order) within RIM_SEARCH_CELLS of it, not `sign_cell`. NO_CELL when there is none.
static func rim_cell(terrain: TerrainQuery, size: Vector2i, middle: Vector2i, sign_cell: Vector2i) -> Vector2i:
	if middle.x < 0:
		return NO_CELL
	var best: Vector2i = NO_CELL
	var best_d: int = 1 << 30
	for dy: int in range(-RIM_SEARCH_CELLS, RIM_SEARCH_CELLS + 1):
		for dx: int in range(-RIM_SEARCH_CELLS, RIM_SEARCH_CELLS + 1):
			var cell: Vector2i = middle + Vector2i(dx, dy)
			if cell == sign_cell or cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
				continue
			if not IslandLayout.WALKABLE.has(terrain.terrain_at(cell)) or TerrainQuery.is_water(terrain.terrain_at(cell)):
				continue
			var d: int = dx * dx + dy * dy
			if d < best_d:
				best = cell
				best_d = d
	return best


# The brackish and deep cells joined (4 ways) to the water beside `anchor`, in the order found.
static func _water_by(terrain: TerrainQuery, size: Vector2i, anchor: Vector2i) -> Array[Vector2i]:
	var kinds: Array[DataEnums.Terrain] = [DataEnums.Terrain.BRACKISH, DataEnums.Terrain.DEEP]
	var seen: Dictionary[Vector2i, bool] = {}
	var queue: Array[Vector2i] = []
	for step: Vector2i in STEPS_4:
		var start: Vector2i = anchor + step
		if _inside(start, size) and kinds.has(terrain.terrain_at(start)) and not seen.has(start):
			seen[start] = true
			queue.append(start)
	var found: Array[Vector2i] = []
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		found.append(cell)
		for step: Vector2i in STEPS_4:
			var next: Vector2i = cell + step
			if _inside(next, size) and not seen.has(next) and kinds.has(terrain.terrain_at(next)):
				seen[next] = true
				queue.append(next)
	return found


static func _inside(cell: Vector2i, size: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y


func _physics_process(delta: float) -> void:
	if _session == null or not _is_host() or raised:
		return
	var bodies: Array[PlayerBody] = []
	for peer: int in _session.peer_ids():
		var body: PlayerBody = _session.body(peer)
		if body != null:
			bodies.append(body)
	watch(bodies, delta)


## Whether `position` (the session's) counts for a dive: on deep water within the POI's reach of the
## middle.
func in_reach(position: Vector2) -> bool:
	if poi == null or middle_cell.x < 0 or _ground == null:
		return false
	if _ground.terrain_at(CreatureNav.cell_of(position)) != DataEnums.Terrain.DEEP:
		return false
	return position.distance_to(IslandLayout.cell_center(middle_cell)) <= poi.dive_reach_tiles * CreatureNav.TILE


## Host: `delta` seconds of `bodies`: each diving in reach adds them to its dive, which counts once
## when it reaches the POI's `dive_s`; a body that is not diving (or is dead) starts its next dive
## from nothing.
func watch(bodies: Array[PlayerBody], delta: float) -> void:
	if raised or needed <= 0 or poi == null:
		return
	for body: PlayerBody in bodies:
		if body == null or not is_instance_valid(body):
			continue
		var key: int = body.get_instance_id()
		if body.meters.dead or body.movement_state != MovementStep.Move.DIVE:
			_spent_s.erase(key)
			_counted.erase(key)
			continue
		if _counted.has(key) or not in_reach(body.global_position):
			continue
		var spent: float = float(_spent_s.get(key, 0.0)) + delta
		_spent_s[key] = spent
		if spent + 0.000001 >= poi.dive_s:
			_counted[key] = true
			_count_one()
			if raised:
				return


## Seconds `body`'s dive has spent in reach so far (tests).
func spent_s(body: PlayerBody) -> float:
	return float(_spent_s.get(body.get_instance_id(), 0.0))


# Host: one more dive counted: every peer hears it; the last raises the prize.
func _count_one() -> void:
	count = mini(count + 1, needed)
	raised = count >= needed
	if raised:
		_lay_prize()
	_call_hunter()
	dive_counted.emit(count, needed)
	if raised:
		prize_raised.emit(poi.dive_prize_id)
	if _session == null or not is_inside_tree():
		return
	for peer: int in _peers_in_run():
		receive_count.rpc_id(peer, count)


# Host: the prize goes on the rim as a heavy find, which the island's keeper tells every client.
func _lay_prize() -> void:
	if _session == null or prize_cell.x < 0 or poi.dive_prize_id.is_empty():
		return
	var keeper: HeavyLoads = HeavyLoads.of(_session)
	if keeper != null:
		keeper.lay(poi.dive_prize_id, IslandLayout.cell_center(prize_cell))


# Host: every creature of the kind the POI names comes to the dives' middle and hunts round it from now on.
func _call_hunter() -> void:
	if _session == null or poi.dive_calls_id.is_empty() or middle_cell.x < 0:
		return
	for node: Node in _session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.data == null or creature.data.id != poi.dive_calls_id or creature.is_queued_for_deletion():
			continue
		var hunter := creature.brain as PatrolCircleStrike
		if hunter != null:
			hunter.call_to(creature, IslandLayout.cell_center(middle_cell), poi.dive_calls_range_tiles)


## Clients: the host's party has made `value` dives; a new one is news, and the last raised the prize.
@rpc("authority", "call_remote", "reliable")
func receive_count(value: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or value <= count:
		return
	count = clampi(value, 0, needed)
	dive_counted.emit(count, needed)
	if count >= needed and not raised:
		raised = true
		prize_raised.emit(poi.dive_prize_id if poi != null else &"")


## Clients: a joiner's count, as it stands, told as no news.
@rpc("authority", "call_remote", "reliable")
func receive_join(value: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	count = clampi(value, 0, needed)
	raised = needed > 0 and count >= needed


# Host: a joiner or a rejoined player hears the count, after the world state that loads its island.
func _send_to(peer: int) -> void:
	if _is_host() and is_inside_tree() and multiplayer.get_peers().has(peer):
		receive_join.rpc_id(peer, count)


# Connected clients with a player in the session (a peer still joining hears it when admitted).
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers


func _is_host() -> bool:
	return not is_inside_tree() or multiplayer.is_server()

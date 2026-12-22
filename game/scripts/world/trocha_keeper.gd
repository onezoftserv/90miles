class_name TrochaKeeper
extends Node2D
## la-trocha-y-el-alicate (player-movement "A trail cut through the mangrove"; coop-networking "The trail
## on every peer"): the machete's trail on the island the party stands on. The island furnishes it where
## its ground holds the tuning's cut ground (the mangrove): a session child at the same path on every
## peer, gone with the island's other furniture, so a trail lasts one stay.
## - Host: each physics frame, every living player on the island who stands on that ground with a tool
##   that cuts a path in hand (TrochaTuning.capability: the machete's CUT_PATH) cuts the cell they stand
##   on. The tool loses a use for every `cells_per_use` new cells that player cut (a cell cut already
##   costs nothing). The new cells go to every client in one message a frame, and a joiner hears the
##   whole trail with the join state.
## - Every peer: `is_cut(cell)`; `speed_factor(body, cell)` is what the player's own speed is multiplied
##   by on that cell (the trail's share over the mangrove's own half on a cut cell, or on any of that
##   ground with the tool in hand), so a client predicts its own step with its copy of the trail.
## It changes no terrain: hiding, shade and the tide read the mangrove as before. It draws the trail
## (trampled mud and stumps) under the players; drawing never changes the simulation. Solo: the peer is
## the host and nothing is sent.

## Host: `peer`'s player cut `cell`.
signal cut(peer: int, cell: Vector2i)

const NAME: StringName = &"Trocha"
const HOST_ID: int = CoopSession.HOST_ID
const TILE: float = IslandLayout.TILE
const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
## los-trastos-del-monte: the knot's place in TrochaTuning.trail_art, under the two rows of shapes.
const KNOT := Rect2(0.0, 32.0, 16.0, 16.0)

var tuning: TrochaTuning = null
## The island's ground (the tide's live ground).
var ground: GridTerrain = null
## Every peer: the cells cut this stay.
var cut_cells: Dictionary[Vector2i, bool] = {}
## Host: new cells each peer's player cut, toward the tool's next use (tests read it too).
var cut_by: Dictionary[int, int] = {}
## Host: messages sent to clients (tests).
var sent_count: int = 0

var _session: CoopSession = null
var _fresh: PackedInt32Array = PackedInt32Array()


## Every peer: the trail keeper of `session`'s island whose ground is `of_ground`, or null when no cell
## of that ground is the tuning's cut ground.
static func furnish(session: CoopSession, of_ground: GridTerrain, of_tuning: TrochaTuning = null) -> TrochaKeeper:
	if session == null:
		return null
	var use: TrochaTuning = of_tuning if of_tuning != null else TrochaTuning.standard()
	if not has_cut_ground(of_ground, use):
		return null
	var keeper := TrochaKeeper.new()
	keeper.name = NAME
	keeper.tuning = use
	session.add_child(keeper)
	keeper.setup(session, of_ground)
	return keeper


## Whether any cell of `of_ground` is `of_tuning`'s cut ground.
static func has_cut_ground(of_ground: GridTerrain, of_tuning: TrochaTuning) -> bool:
	if of_ground == null or of_tuning == null:
		return false
	for cell: Vector2i in of_ground.cells:
		if of_ground.cells[cell] == of_tuning.cut_terrain:
			return true
	return false


## The trail keeper of `session`'s island, or null.
static func of(session: CoopSession) -> TrochaKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as TrochaKeeper


## What `body`'s own speed is multiplied by on `cell` of `ground_at` (its ground there): 1.0 off the cut
## ground or with no keeper on its island; on it, the trail's share over the mangrove's own when the
## cell is cut or `body` holds a tool that cuts. PlayerBody asks it for its step on every peer.
static func speed_factor(body: Node2D, cell: Vector2i, ground_at: DataEnums.Terrain) -> float:
	var keeper := of(CoopSession.of(body))
	if keeper == null or keeper.tuning == null or ground_at != keeper.tuning.cut_terrain:
		return 1.0
	if not keeper.is_cut(cell) and not keeper.holds_cutter(body):
		return 1.0
	var own: float = MovementModel.ground_factor(ground_at)
	if own <= 0.0:
		return 1.0
	return keeper.tuning.trail_ground_factor / own


func setup(session: CoopSession, of_ground: GridTerrain) -> void:
	_session = session
	ground = of_ground
	if tuning == null:
		tuning = TrochaTuning.standard()
	z_index = -1
	if session != null and not session.join_state_sent.is_connected(_send_all_to):
		session.join_state_sent.connect(_send_all_to)


func is_cut(cell: Vector2i) -> bool:
	return cut_cells.has(cell)


## Whether the item in `body`'s hand can cut a path.
func holds_cutter(body: Node) -> bool:
	var item := ToolVerbs.held_item(body)
	return item != null and tuning != null and item.capabilities.has(tuning.capability)


func _physics_process(_delta: float) -> void:
	advance()


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## Host: every player who stands on the cut ground with a cutting tool in hand cuts their cell; the new
## cells of this frame go to the clients.
func advance() -> void:
	if _session == null or ground == null or tuning == null or not is_host():
		return
	for peer: int in _session.peer_ids():
		var body := _session.body(peer)
		if body == null or not _can_cut(body):
			continue
		var cell: Vector2i = body.cell()
		if is_cut(cell) or ground.terrain_at(cell) != tuning.cut_terrain:
			continue
		_cut(peer, body, cell)
	_flush()


func _can_cut(body: PlayerBody) -> bool:
	if body.meters.dead or body.meters.downed or body.left_island or body.taken or body.captive:
		return false
	return holds_cutter(body)


# Host: `peer`'s player cuts `cell`: the trail grows, and the tool wears a use every cells_per_use.
func _cut(peer: int, body: PlayerBody, cell: Vector2i) -> void:
	_add(cell)
	_fresh.append(cell.x)
	_fresh.append(cell.y)
	var count: int = int(cut_by.get(peer, 0)) + 1
	if count >= maxi(tuning.cells_per_use, 1):
		count = 0
		var slot: int = ToolVerbs.held_slot(body)
		if slot != ToolVerbs.NO_SLOT:
			var item := body.inventory.item_for(body.inventory.slots[slot].item_id)
			if item != null and item.durability > 0:
				body.inventory.spend_use(slot)
	cut_by[peer] = count
	cut.emit(peer, cell)


func _add(cell: Vector2i) -> void:
	if cut_cells.has(cell):
		return
	cut_cells[cell] = true
	queue_redraw()


# Host: this frame's new cells, to every client with a player in the run.
func _flush() -> void:
	if _fresh.is_empty():
		return
	var batch: PackedInt32Array = _fresh
	_fresh = PackedInt32Array()
	if not is_inside_tree():
		return
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			receive_cuts.rpc_id(peer, batch)
			sent_count += 1


# Host: a joiner or a rejoined player hears the whole trail after the world state that loads the island.
func _send_all_to(peer: int) -> void:
	if not is_host() or not is_inside_tree() or not multiplayer.get_peers().has(peer):
		return
	var all: PackedInt32Array = PackedInt32Array()
	for cell: Vector2i in cut_cells:
		all.append(cell.x)
		all.append(cell.y)
	receive_cuts.rpc_id(peer, all)
	sent_count += 1


## Clients: the host's trail grew by these cells (x, y pairs).
@rpc("authority", "call_remote", "reliable")
func receive_cuts(cells: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	for i: int in range(0, cells.size() - 1, 2):
		_add(Vector2i(cells[i], cells[i + 1]))


func _draw() -> void:
	if tuning == null or tuning.trail_art == null:
		return
	for cell: Vector2i in cut_cells:
		draw_texture_rect_region(tuning.trail_art, Rect2(Vector2(cell) * TILE, Vector2(TILE, TILE)), tile_of(cell))
	for corner: Vector2i in knots():
		draw_texture_rect_region(tuning.trail_art, Rect2((Vector2(corner) - Vector2(0.5, 0.5)) * TILE, Vector2(TILE, TILE)), KNOT)


## los-trastos-del-monte: the corners where four cut cells meet, each as the cell south-east of it: the
## trail's shapes go by its sides alone, so a patch cut two by two would keep an uncut square there.
func knots() -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for cell: Vector2i in cut_cells:
		if cut_cells.has(cell + Vector2i.LEFT) and cut_cells.has(cell + Vector2i.UP) and cut_cells.has(cell - Vector2i.ONE):
			found.append(cell)
	return found


## el-golpe-dibujado: `cell`'s part of TrochaTuning.trail_art: its shape by the sides on which the trail
## goes on, its marks by the cell, so every peer draws the same.
func tile_of(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(sides(cell), posmod(cell.x + cell.y, 2)) * TILE, Vector2(TILE, TILE))


## The sides of `cell` on which the trail goes on: north 1, east 2, south 4, west 8.
func sides(cell: Vector2i) -> int:
	var found: int = 0
	for index: int in STEPS.size():
		if cut_cells.has(cell + STEPS[index]):
			found |= 1 << index
	return found

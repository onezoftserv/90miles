class_name ManualPuzzle
extends Node2D
## The soaked manual on every peer (el-manual). On one island of the run, picked from the run seed
## among the tuning's islands, the loose pages of a manual lie in a few places far apart and its
## covers wait on a stand near the landing. The island adds this keeper to the session in `furnish`,
## so it goes with the island's other furniture; where things lie is worked out here, after the
## island is built, from the layout alone, so every peer puts them on the same cells with nothing
## sent and the generator untouched. The host counts: a completed hold on a page finds it for the
## whole party; with every page found, a completed hold on the stand puts the manual together and
## applies the tuning's reward through EffectApplier (TEACH_RECIPE to the party: the existing taught
## recipe path, so each player's Oficio learns it and their own peer is told). Clients hear what
## is found and done; a joiner hears it once its island has loaded. With exactly one player
## offline the peer is the host: one player finds every page and learns the recipe, nothing is sent.

## The party's count changed on this peer.
signal progressed(found: int, pages: int)
## The manual was put together on this peer.
signal completed

const NAME: StringName = &"Manual"
const PAGE_NAME: String = "Page%d"
const STAND_NAME: StringName = &"Stand"
const HOST_ID: int = CoopSession.HOST_ID
## que-le-falta: what the note label says of it, by how many pages are missing: a look at the stand, and a page
## found (one more, or the last).
const LOOK_LINES: Dictionary[bool, StringName] = {true: &"manual_look_one", false: &"manual_look"}
const PAGE_LINES: Dictionary[bool, StringName] = {true: &"manual_page_one", false: &"manual_page_found"}
const LAST_PAGE_LINE: StringName = &"manual_page_last"
## Mixed into the seeds so the manual does not follow another system's rolls.
const SEED_SALT: int = 0x3a9ea1
const NO_CELL: Vector2i = Vector2i(-1, -1)
## primero-el-remiendo: how many cells off the raft's picture its work still answers a hand (InteractionPicker.REACH_PX).
const RAFT_HAND_TILES: int = 2

var tuning: ManualTuning = null
var stand: ManualStand = null
var pages: Array[ManualPage] = []
var done: bool = false
## Host: the messages it sent (the solo test reads it).
var sent_count: int = 0

var _session: CoopSession = null


## Every peer: the manual of the island `built` from `layout`, island `journey_index` of the run,
## in `session`; null on every island but the run's one, and on an off-graph layout.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> ManualPuzzle:
	var rows := ManualTuning.standard()
	var seed_value: Variant = session.world_state.get("run_seed", 0) if session != null else 0
	if rows == null or (layout != null and layout.off_graph) or journey_index != island_for(rows, seed_value if seed_value is int else 0):
		return null
	var keeper := ManualPuzzle.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, built, layout_seed(layout, journey_index), rows, _in_the_way(session, built, layout, journey_index))
	return keeper


# cada-cosa-a-mano: where the stand and the pages would share the button with something fixed that is not
# in the layout: the island's place of Ánimo, its heavy finds and the raft's ground. primero-el-remiendo: that is
# all of it where the raft answers whoever stands there, since a page and the stand wait behind anything else.
static func _in_the_way(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = HeavyLoads.laid_cells(built, layout, journey_index)
	var places := AnimoPlaces.of(session)
	if places != null:
		cells.append_array(places.cells_taken())
	# la-flecha-aparte: and the arrow post, whether or not it stands on this run's island.
	cells.append(RumboKeeper.cell_near_site(built))
	cells = IslandLayout.with_round(cells)
	cells.append_array(IslandLayout.with_round(RaftBed.under(built.terrain, built.raft_site), RAFT_HAND_TILES))
	return cells


## The manual of `session`'s island, or null.
static func of(session: CoopSession) -> ManualPuzzle:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as ManualPuzzle


## The island of the journey that holds the manual in the run `run_seed`.
static func island_for(rows: ManualTuning, run_seed: int) -> int:
	var low: int = mini(rows.island_min, rows.island_max)
	var span: int = absi(rows.island_max - rows.island_min) + 1
	return low + posmod(hash([run_seed, SEED_SALT]), span)


## The seed of an island's spots: its rows and its place in the journey, which every peer has.
static func layout_seed(layout: IslandLayoutData, journey_index: int) -> int:
	if layout == null:
		return SEED_SALT
	return hash("\n".join(layout.rows)) ^ (journey_index * 7919) ^ SEED_SALT


## Where the manual lies on `built` for `spot_seed`: the stand's cell first, then each page's.
## Empty when the island has no room for the stand and `pages_min` pages. Every cell is dry land
## reachable on foot from the first landing cell and clear of everything that stands on the island.
## cada-cosa-a-mano: one drawn on a cell of `avoid` goes to the nearest cell it may lie on that is not;
## the others stay where they were drawn.
static func spots(built: IslandLayout, rows: ManualTuning, spot_seed: int, avoid: Array[Vector2i] = []) -> Array[Vector2i]:
	var picked: Array[Vector2i] = []
	if built == null or rows == null or built.landing_cells().is_empty():
		return picked
	var blocked: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in _standing(built):
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				blocked[cell + Vector2i(dx, dy)] = true
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.landing_cells()[0])
	var near: Array[Vector2i] = []
	var far: Array[Vector2i] = []
	for cell: Vector2i in walk:
		if blocked.has(cell) or not IslandLayout.LAND.has(built.terrain.cells[cell]):
			continue
		if walk[cell] >= rows.stand_min_walk and walk[cell] <= rows.stand_max_walk:
			near.append(cell)
		if walk[cell] >= rows.page_min_walk:
			far.append(cell)
	if near.is_empty():
		return picked
	near.sort_custom(_reading_order)
	far.sort_custom(_reading_order)
	var all_far: Array[Vector2i] = far
	var rng := RandomNumberGenerator.new()
	rng.seed = spot_seed
	picked.append(near[rng.randi_range(0, near.size() - 1)])
	while picked.size() < rows.pages + 1:
		far = far.filter(func(other: Vector2i) -> bool: return _apart(other, picked[picked.size() - 1]) >= rows.page_apart_tiles)
		if far.is_empty():
			break
		picked.append(far[rng.randi_range(0, far.size() - 1)])
	if picked.size() - 1 < maxi(rows.pages_min, 1):
		picked.clear()
	for index: int in picked.size():
		if avoid.has(picked[index]):
			picked[index] = _moved(picked, index, near if index == 0 else all_far, avoid)
	return picked


# cada-cosa-a-mano: the cell of `free` nearest the one `picked` has at `index`, off `avoid` and not beside
# another of `picked`; the same cell when there is none.
static func _moved(picked: Array[Vector2i], index: int, free: Array[Vector2i], avoid: Array[Vector2i]) -> Vector2i:
	var from: Vector2i = picked[index]
	var best: Vector2i = from
	for cell: Vector2i in free:
		if avoid.has(cell) or (best != from and (cell - from).length_squared() >= (best - from).length_squared()):
			continue
		var beside: bool = false
		for other: int in picked.size():
			beside = beside or (other != index and _apart(cell, picked[other]) <= 1)
		if not beside:
			best = cell
	return best


## Every peer: builds the stand and the pages of `built` for `spot_seed`, none on a cell of `avoid`. Call
## once, in `session`.
func setup(session: CoopSession, built: IslandLayout, spot_seed: int, rows: ManualTuning = null, avoid: Array[Vector2i] = []) -> void:
	tuning = rows if rows != null else ManualTuning.standard()
	_session = session
	var cells: Array[Vector2i] = spots(built, tuning, spot_seed, avoid)
	if cells.is_empty():
		return
	stand = ManualStand.new()
	stand.name = STAND_NAME
	stand.position = IslandLayout.cell_center(cells[0])
	stand.hold_time_s = tuning.stand_hold_s
	stand.interacted.connect(_on_stand_used)
	add_child(stand)
	for index: int in range(1, cells.size()):
		var page := ManualPage.new()
		page.name = PAGE_NAME % (index - 1)
		page.position = IslandLayout.cell_center(cells[index])
		page.hold_time_s = tuning.page_hold_s
		page.interacted.connect(_on_page_taken.bind(index - 1))
		add_child(page)
		pages.append(page)
	stand.show_state(0, pages.size(), false)
	if session != null:
		session.join_state_sent.connect(_send_state)


## cada-cosa-a-mano: the cells the stand and the pages lie on, the found ones too.
func cells_taken() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if stand != null:
		cells.append(CreatureNav.cell_of(stand.position))
	for page: ManualPage in pages:
		cells.append(CreatureNav.cell_of(page.position))
	return cells


## Pages the party has found, on this peer.
func found_count() -> int:
	var count: int = 0
	for page: ManualPage in pages:
		if page.found:
			count += 1
	return count


## Pages still missing, on this peer.
func missing() -> int:
	return pages.size() - found_count()


## que-le-falta: this peer's player looked at the stand with pages missing: what it is and how many it lacks.
func show_look() -> void:
	if missing() > 0 and not done:
		_say(LOOK_LINES[missing() == 1])


## Clients: the host saw this peer's player look at the stand.
@rpc("authority", "call_remote", "reliable")
func receive_look() -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		show_look()


# The line `key` on this peer's note label, with the pages missing where it counts them.
func _say(key: StringName) -> void:
	if _session == null or not is_instance_valid(_session):
		return
	var words := HudText.load_default()
	var said: PackedStringArray = []
	for locale: String in ["es", "en"]:
		var line: String = words.line(key, locale)
		said.append(line % missing() if line.contains("%d") else line)
	NoteLabel.show_in(_session, said[0], said[1])


# Host: the look is told to whoever took it.
func _tell_look(looker: PlayerBody) -> void:
	var peer: int = _session.peer_of(looker) if _session != null else HOST_ID
	if peer == multiplayer.get_unique_id():
		show_look()
	elif multiplayer.get_peers().has(peer):
		receive_look.rpc_id(peer)
		sent_count += 1


## The found pages as bits, page 0 lowest.
func found_mask() -> int:
	var mask: int = 0
	for index: int in pages.size():
		if pages[index].found:
			mask |= 1 << index
	return mask


## Every peer: the party's pages are `mask` and the manual is put together or not. Nothing is ever
## taken back.
func apply_state(mask: int, is_done: bool) -> void:
	var before: int = found_count()
	for index: int in pages.size():
		if mask & (1 << index) != 0:
			pages[index].found = true
	var now_done: bool = done or is_done
	if stand != null:
		stand.show_state(found_count(), pages.size(), now_done)
	if found_count() != before:
		progressed.emit(found_count(), pages.size())
		if not now_done:
			_say(LAST_PAGE_LINE if missing() == 0 else PAGE_LINES[missing() == 1])
	if now_done and not done:
		done = true
		completed.emit()


@rpc("authority", "call_remote", "reliable")
func receive_state(mask: int, is_done: bool) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		apply_state(mask, is_done)


func is_host() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()


# Host: a completed hold on a page finds it for the party.
func _on_page_taken(by: Node, index: int) -> void:
	if not is_host() or not (by is PlayerBody) or pages[index].found:
		return
	apply_state(1 << index, false)
	_tell_all()


# Host: with every page found, a completed hold on the stand puts the manual together and gives
# the reward to the one who did it (its effects say who else: the party). With pages missing it is a look.
func _on_stand_used(by: Node) -> void:
	var solver := by as PlayerBody
	if not is_host() or solver == null or done or stand == null:
		return
	if not stand.is_ready():
		_tell_look(solver)
		return
	apply_state(found_mask(), true)
	for effect: EffectData in tuning.reward:
		if effect != null:
			EffectApplier.apply(effect, solver, solver)
	_tell_all()


func _tell_all() -> void:
	if _session == null:
		return
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			receive_state.rpc_id(peer, found_mask(), done)
			sent_count += 1


# Host: a joiner or a rejoined player hears what is found, after the world state that loads its island.
func _send_state(peer: int) -> void:
	if is_host() and multiplayer.get_peers().has(peer) and (found_mask() != 0 or done):
		receive_state.rpc_id(peer, found_mask(), done)
		sent_count += 1


# Everything that stands on the island (the same list the buried caches keep clear of).
static func _standing(built: IslandLayout) -> Array[Vector2i]:
	var taken: Array[Vector2i] = [built.solo_spawn, built.workbench, built.raft_site, built.chest]
	taken.append_array(built.coop_spawns)
	taken.append_array(built.palms)
	taken.append_array(built.tide_pools)
	taken.append_array(built.drink_spots)
	taken.append_array(built.hut_cells)
	for list: Array[Dictionary] in [built.pickups, built.signs, built.decor]:
		for entry: Dictionary in list:
			taken.append(entry["cell"])
	return taken


# Chebyshev distance in tiles.
static func _apart(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _reading_order(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)

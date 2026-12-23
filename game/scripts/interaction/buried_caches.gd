class_name BuriedCaches
extends Node2D
## The island's buried caches on every peer (tool-verbs, island-generation "Buried caches"). The
## island adds it to the session in `furnish`, so it goes with the island's other furniture when the
## party travels. Where the caches lie is worked out here, after the island is built, from the
## layout alone (its rows and its place in the journey), so every peer puts the same caches on the
## same free sand cells with nothing sent and the generator untouched. Digging is the host's: the
## first completed hold on a cache rolls what it holds from the table, lays it beside the hole as
## pick-ups and tells every client which cache is open; a joiner gets every open one once its island
## has loaded. A hold with no digging tool costs the digger the table's energy. Solo has no client,
## so nothing is sent. la-mar-se-lo-lleva: a cache the sea stands over (the king tide) is under it, on
## every peer by its own ground, and there again once the sand is dry.

## A cache was dug up on this peer.
signal cache_dug(index: int)

const NAME: StringName = &"BuriedCaches"
const CACHE_NAME: String = "Cache%d"
const HOST_ID: int = CoopSession.HOST_ID
## Mixed into the layout's hash so the caches do not follow another system's rolls.
const SEED_SALT: int = 0x0cac4e
const SAND: Array[DataEnums.Terrain] = [DataEnums.Terrain.BEACH]
## Where the rolled things land round the hole, in order.
const DROP_STEPS: Array[Vector2i] = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]

var table: BuriedCacheTable = BuriedCacheTable.standard()
## The caches in cell order, the same on every peer.
var caches: Array[BuriedCache] = []
var cells: Array[Vector2i] = []
## Host: the messages it sent (the solo test reads it).
var sent_count: int = 0

var _session: CoopSession = null
var _built: IslandLayout = null
var _seed: int = 0


## Every peer: puts the caches of the island `built` from `layout`, the journey's island number
## `journey_index`, in `session`. An off-graph layout (the secret cay) gets none.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> BuriedCaches:
	var keeper := BuriedCaches.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, built, layout_seed(layout, journey_index), layout != null and layout.off_graph)
	return keeper


## The seed of an island's caches: its rows and its place in the journey, which every peer has.
static func layout_seed(layout: IslandLayoutData, journey_index: int) -> int:
	if layout == null:
		return SEED_SALT
	return hash("\n".join(layout.rows)) ^ (journey_index * 7919) ^ SEED_SALT


## The cells of the caches for `cache_seed` on `built`: none when the island's roll fails; else up
## to the table's count of free sand cells, each reachable on foot from the first landing cell, at
## least `min_walk_tiles` of walking from it and `clear_tiles` clear of everything that stands on
## the island and of each other.
static func pick_cells(built: IslandLayout, rows: BuriedCacheTable, cache_seed: int) -> Array[Vector2i]:
	var picked: Array[Vector2i] = []
	if built == null or rows == null or rows.max_per_island <= 0:
		return picked
	var rng := RandomNumberGenerator.new()
	rng.seed = cache_seed
	if rng.randf() >= rows.island_chance:
		return picked
	var ground: Array[Vector2i] = free_cells(built, rows)
	var free: Array[Vector2i] = ground
	while picked.size() < rows.max_per_island and not free.is_empty():
		var cell: Vector2i = free[rng.randi_range(0, free.size() - 1)]
		picked.append(cell)
		free = free.filter(func(other: Vector2i) -> bool: return _apart(other, cell) > rows.clear_tiles)
	# al-pie-de-la-flecha: never under the arrow post, whose press it took until it was dug up. Moved after
	# the rolls, so no other cache of any run changes.
	for index: int in picked.size():
		var room: Array[Vector2i] = ground.filter(func(cell: Vector2i) -> bool:
			return picked.all(func(other: Vector2i) -> bool: return other == picked[index] or _apart(cell, other) > rows.clear_tiles))
		picked[index] = RumboKeeper.off_post(built, picked[index], room)
	picked.sort_custom(_reading_order)
	return picked


## Every sand cell a cache may lie on, in reading order.
static func free_cells(built: IslandLayout, rows: BuriedCacheTable) -> Array[Vector2i]:
	var free: Array[Vector2i] = []
	var landing: Array[Vector2i] = built.landing_cells()
	if landing.is_empty():
		return free
	var taken: Array[Vector2i] = _standing_cells(built)
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(landing[0])
	for cell: Vector2i in walk:
		if walk[cell] < rows.min_walk_tiles or not SAND.has(built.terrain.terrain_at(cell)):
			continue
		var clear: bool = true
		for other: Vector2i in taken:
			if _apart(cell, other) <= rows.clear_tiles:
				clear = false
				break
		if clear:
			free.append(cell)
	free.sort_custom(_reading_order)
	return free


## Every peer: builds the caches of `built` for `cache_seed`. Call once, with this node in `session`.
func setup(session: CoopSession, built: IslandLayout, cache_seed: int, none: bool = false) -> void:
	_session = session
	_built = built
	_seed = cache_seed
	cells = [] as Array[Vector2i] if none else pick_cells(built, table, cache_seed)
	for index: int in cells.size():
		var cache := BuriedCache.new()
		cache.name = CACHE_NAME % index
		cache.position = IslandLayout.cell_center(cells[index])
		cache.hold_time_s = table.hand_hold_s
		cache.interacted.connect(_on_dug.bind(index))
		add_child(cache)
		caches.append(cache)
	if session != null:
		session.join_state_sent.connect(_send_all)


func _process(_delta: float) -> void:
	if _session == null or not is_instance_valid(_session):
		return
	for index: int in caches.size():
		caches[index].covered = TerrainQuery.is_water(_session.terrain.terrain_at(cells[index]))


## The open caches, in cell order.
func dug_list() -> PackedInt32Array:
	var open := PackedInt32Array()
	for index: int in caches.size():
		if caches[index].dug:
			open.append(index)
	return open


## Client: cache `index` is open. An index out of range is for another island and is dropped.
func apply_dug(index: int) -> void:
	if index < 0 or index >= caches.size() or caches[index].dug:
		return
	caches[index].dug = true
	cache_dug.emit(index)


@rpc("authority", "call_remote", "reliable")
func receive_dug(index: int) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		if index >= 0 and index < caches.size() and not caches[index].dug:
			PropPop.open(caches[index])
		apply_dug(index)


@rpc("authority", "call_remote", "reliable")
func receive_all_dug(open: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	for index: int in open:
		apply_dug(index)


## What cache `index` holds: the table's roll for this island and this cache, the same whoever digs
## and whenever.
func contents(index: int) -> Array[BuriedLoot]:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed ^ ((index + 1) * 104729)
	return table.roll(rng)


# Host: the first completed hold digs the cache up; later ones change nothing.
func _on_dug(by: Node, index: int) -> void:
	var cache := caches[index]
	if cache.dug or not is_inside_tree() or not multiplayer.is_server():
		return
	var digger := by as PlayerBody
	if digger == null:
		return
	if cache.used_verb == null and table.hand_energy > 0.0:
		digger.meters.spend_energy(table.hand_energy)
	var rolled: Array[BuriedLoot] = contents(index)
	for i: int in rolled.size():
		var at: Vector2 = cache.position + Vector2(DROP_STEPS[i % DROP_STEPS.size()]) * float(IslandLayout.TILE)
		if _session != null:
			_session.spawn_pickup(rolled[i].item_id, rolled[i].count, at, 0.0, cache.position)
	cache.dug = true
	PropPop.open(cache)
	cache_dug.emit(index)
	for peer: int in _peers_in_run():
		receive_dug.rpc_id(peer, index)
		sent_count += 1


# Host: a joiner or a rejoined player gets every open cache, after the world state that loads its island.
func _send_all(peer: int) -> void:
	if multiplayer.is_server() and multiplayer.get_peers().has(peer) and not dug_list().is_empty():
		receive_all_dug.rpc_id(peer, dug_list())
		sent_count += 1


# Connected clients with a player in the session.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	if _session == null:
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers


# Everything that stands on the island: spawns, palms, pick-ups, tide pools, the workbench, the raft
# site, the hut, drinking spots, signs, the chest and the decor.
static func _standing_cells(built: IslandLayout) -> Array[Vector2i]:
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

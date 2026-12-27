class_name ConsignaKeeper
extends NpcRole
## las-consignas (island-generation "Painted slogans", "The order and the cache", "The libreta
## keeps the slogans"): the run's painted slogans. Not an NPC, but it lives with the people and
## the texts: a role under the NpcKeeper, so every peer has it at the same path.
## - Host, when an island of the table loads: some of the table's slogans are put on free cells
##   spread over the island, a found note near the landing, and a place for a cache near the
##   last slogan of the order, all picked from the run seed and the island's number (the island
##   generator is not touched). Every peer is told and stands the same signs.
## - A slogan is read in the sign note like any sign. The reader's peer tells the host
##   (`read`), which checks the player (alive, standing, in reach, not faster than the gap),
##   answers that peer (`keep`: its libreta keeps the slogan) and follows the party's order:
##   the next slogan of the order moves it on, any other starts it over. Nothing else happens
##   on a reading out of order.
## - The order read whole: the host tells every peer (`reveal`) and the cache shows where the
##   order ends: a buried cache (tool-verbs), dug with the same hold and the same tool verb. Its
##   contents are the table's, dropped once by the host.
## Solo is the same: one player reads the note, the slogans in its order, and digs.

## Every peer: the slogans of the island it is on were stood.
signal placed(index: int)
## This peer: its libreta kept the slogan in `slot`.
signal slogan_kept(index: int, slot: int)
## Every peer: the order of island `index` was read whole.
signal revealed(index: int)
## Every peer: the cache of island `index` was dug up.
signal cache_dug(index: int)

const NODE_NAME: StringName = &"Consignas"
const SIGN_NAME: String = "Consigna%d"
const SIGN_PREFIX: String = "Consigna"
const HINT_NAME: StringName = &"ConsignaHint"
## a-la-vista: the note is a page under a stone, as it says (StructureArtData.sign_looks).
const HINT_LOOK: StringName = &"papel"
const CACHE_NAME: StringName = &"ConsignaCache"
const NOTE_KEY: String = "consigna_%s"
const SOLVED_KEY: String = "consignas_solved_%d"
## Sanity bounds on a host message.
const MAX_SLOGANS: int = 12
## Where the cache's things land round the hole, in order.
const DROP_STEPS: Array[Vector2i] = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]

## The table (a test may swap it before an island loads).
var table: ConsignaTable = ConsignaTable.standard()
## This peer: the table rows of the slogans its libreta kept, in the order read.
var kept_rows: PackedInt32Array = PackedInt32Array()
# Every peer: island index -> {cells: PackedVector2Array, rows: PackedInt32Array, order:
# PackedInt32Array, hint: Vector2, cache: Vector2, revealed: bool, dug: bool, layout: StringName}.
var _placements: Dictionary[int, Dictionary] = {}
# Host: island index -> how many slogans of the order the party has read in a row.
var _progress: Dictionary[int, int] = {}
# Host: peer id -> the time of its last reading, on this keeper's own clock.
var _read_at: Dictionary[int, float] = {}
var _now_s: float = 0.0
# This peer: libreta lines that wait for the sign note to close ([key, line] pairs).
var _waiting: Array[Array] = []
var _hud: RunHud = null


func node_name() -> StringName:
	return NODE_NAME


func _physics_process(delta: float) -> void:
	_now_s += delta


## Moves the host's reading clock on by `seconds` (a test).
func advance(seconds: float) -> void:
	_now_s += seconds


## The slogan in `slot` standing on the island this peer is on, or null.
func slogan(slot: int) -> IslandSign:
	return session().get_node_or_null(NodePath(SIGN_NAME % slot)) as IslandSign


## The found note standing on the island this peer is on, or null.
func hint() -> IslandSign:
	return session().get_node_or_null(NodePath(HINT_NAME)) as IslandSign


## The cache on the island this peer is on, or null until the order is read whole.
func cache() -> BuriedCache:
	return session().get_node_or_null(NodePath(CACHE_NAME)) as BuriedCache


## What every peer knows of island `index`'s slogans ({} for none): see `_placements`.
func placement(index: int) -> Dictionary:
	return _placements.get(index, {})


## Host: how far along the order the party is on island `index`.
func progress(index: int) -> int:
	return _progress.get(index, 0)


func open(hud: RunHud) -> void:
	_hud = hud
	if hud.sign_note != null:
		hud.sign_note.opening.connect(_on_note_opening)
		hud.sign_note.opened.connect(_on_note_opened)
		hud.sign_note.closed.connect(_flush)


func island_ready() -> void:
	_show_placed()
	_place()


# Host: the island the party is on gets its slogans, and every peer is told.
func _place() -> void:
	if not is_host() or keeper.travel.island == null:
		return
	var index: int = keeper.travel.history.current_index()
	# The secret cay keeps the number of the island it was reached from, and has no slogans of its own.
	if not table.holds_slogans(index) or keeper.travel.island.layout.off_graph:
		return
	if _placements.has(index) and _placements[index]["layout"] == keeper.travel.history.current_id():
		_send(index)
		return
	# Another island under the same number starts its own reading.
	_progress.erase(index)
	var seed_value: int = hash(Vector2i(keeper.travel.run_seed(), index))
	var occupied: Array[Vector2i] = _occupied()
	var picked: Dictionary = spots(keeper.travel.island.built, table, seed_value, occupied)
	if picked.is_empty():
		return
	_off_people(picked, occupied)
	var cells := PackedVector2Array()
	for cell: Vector2i in picked["cells"]:
		cells.append(IslandLayout.cell_center(cell))
	place.rpc(index, cells, picked["rows"], picked["order"], IslandLayout.cell_center(picked["hint"]), IslandLayout.cell_center(picked["cache"]), false, false, keeper.travel.history.current_id())


# Host, con-quien-hablas: what the seed `picked` stays where it always was, less what somebody stepped onto,
# which goes to the nearest cell free of the rest.
func _off_people(picked: Dictionary, occupied: Array[Vector2i]) -> void:
	var built: IslandLayout = keeper.travel.island.built
	var slots: Array[Vector2i] = picked["cells"]
	var held: Array[Vector2i] = occupied + slots
	held.append(picked["hint"])
	held.append(picked["cache"])
	for at: int in slots.size():
		slots[at] = NpcPlacement.off_people(built, slots[at], keeper.cells_taken(), held)
		held.append(slots[at])
	for key: String in ["hint", "cache"]:
		picked[key] = NpcPlacement.off_people(built, picked[key], keeper.cells_taken(), held)
		held.append(picked[key])


## Host, con-quien-hablas: the cells of the slogans, their note and what they lead to on the island the host is
## on, where no camp is pitched.
func cells_stood() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var index: int = keeper.travel.history.current_index()
	if not _placements.has(index) or not keeper.stands_here(index, _placements[index]["layout"]):
		return cells
	for at: Vector2 in _placements[index]["cells"] as PackedVector2Array:
		cells.append(CreatureNav.cell_of(at))
	for key: String in ["hint", "cache"]:
		cells.append(CreatureNav.cell_of(_placements[index][key]))
	return cells


# Host: the cells other things of the people changes stand on (NPCs, the domino box and clue,
# the island's own buried caches, and what else the button is wanted for: NpcKeeper.ways_take).
func _occupied() -> Array[Vector2i]:
	var cells: Array[Vector2i] = keeper.cells_drawn()
	for path: NodePath in [NodePath(DominoKeeper.BOX_NAME), NodePath(DominoKeeper.CLUE_NAME)]:
		var stood := session().get_node_or_null(path) as Node2D
		if stood != null:
			cells.append(Vector2i((stood.position / float(IslandLayout.TILE)).floor()))
	cells.append_array(keeper.ways_take())
	return cells


## Where the slogans go on `built`: {cells: Array[Vector2i] (one per slot), rows:
## PackedInt32Array (the table row of each slot), order: PackedInt32Array (slots in reading
## order), hint: Vector2i, cache: Vector2i}, or {} on an island with too few free cells. Slogans
## keep the table's distances from the landing and from each other where the island allows
## (halved, then dropped, where it does not); the note lies near the landing; the cache near the
## last slogan of the order. The same island and seed give the same answer.
static func spots(built: IslandLayout, rows_table: ConsignaTable, seed_value: int, occupied: Array[Vector2i] = []) -> Dictionary:
	var count: int = mini(rows_table.per_island, mini(rows_table.slogans.size(), MAX_SLOGANS))
	var free: Array[Vector2i] = NpcPlacement.free_cells(built, occupied)
	if count < 2 or free.size() < count + 2:
		return {}
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(Vector2i(seed_value, 5309))
	_shuffle(free, dice)
	var landing: Vector2i = built.landing_cells()[0]
	var cells: Array[Vector2i] = []
	for ease: float in [1.0, 0.5, 0.0]:
		cells = []
		for cell: Vector2i in free:
			if cells.size() == count:
				break
			if Vector2(cell - landing).length() < rows_table.min_landing_tiles * ease:
				continue
			var clear: bool = true
			for other: Vector2i in cells:
				if Vector2(cell - other).length() < maxf(rows_table.min_apart_tiles * ease, 1.5):
					clear = false
					break
			if clear:
				cells.append(cell)
		if cells.size() == count:
			break
	if cells.size() < count:
		return {}
	var pool: Array[int] = []
	pool.assign(range(rows_table.slogans.size()))
	_shuffle(pool, dice)
	var slots: Array[int] = []
	slots.assign(range(count))
	_shuffle(slots, dice)
	var left: Array[Vector2i] = free.filter(func(cell: Vector2i) -> bool: return not cells.has(cell))
	var hint_cell: Vector2i = _near(left, landing, rows_table.hint_tiles, dice)
	left.erase(hint_cell)
	var cache_cell: Vector2i = _near(left, cells[slots[count - 1]], rows_table.cache_tiles, dice)
	return {
		"cells": cells, "rows": PackedInt32Array(pool.slice(0, count)), "order": PackedInt32Array(slots),
		"hint": hint_cell, "cache": cache_cell,
	}


## Every peer, from the host: island `index` carries slogans at `cells` (session coordinates),
## slot by slot the table rows `rows`, read in the order `order` (slots); its found note at
## `hint_at`; its cache at `cache_at`, shown or not, dug or not; the island's layout is `layout`
## (empty: any).
@rpc("authority", "call_local", "reliable")
func place(index: int, cells: PackedVector2Array, rows: PackedInt32Array, order: PackedInt32Array, hint_at: Vector2, cache_at: Vector2, is_revealed: bool, is_dug: bool, layout: StringName = &"") -> void:
	if not _is_from_host() or index < 1 or index > CoopSession.MAX_ISLAND_INDEX or not hint_at.is_finite() or not cache_at.is_finite():
		return
	if cells.is_empty() or cells.size() > MAX_SLOGANS or rows.size() != cells.size() or order.size() != cells.size():
		return
	var slots_seen: Dictionary[int, bool] = {}
	for slot: int in cells.size():
		if not cells[slot].is_finite() or rows[slot] < 0 or rows[slot] >= table.slogans.size() or order[slot] < 0 or order[slot] >= cells.size():
			return
		slots_seen[order[slot]] = true
	if slots_seen.size() != cells.size():
		return
	_placements[index] = {"cells": cells, "rows": rows, "order": order, "hint": hint_at, "cache": cache_at, "revealed": is_revealed, "dug": is_dug, "layout": layout}
	_show_placed()


# Stands the slogans, the note and (once shown) the cache of the island this peer is on.
func _show_placed() -> void:
	if keeper.travel == null or keeper.travel.island == null:
		return
	var index: int = keeper.travel.history.current_index()
	if not _placements.has(index) or not keeper.stands_here(index, _placements[index]["layout"]):
		return
	var spot: Dictionary = _placements[index]
	if hint() == null:
		var cells: PackedVector2Array = spot["cells"]
		var rows: PackedInt32Array = spot["rows"]
		for slot: int in cells.size():
			var painted := IslandSign.new()
			painted.name = SIGN_NAME % slot
			painted.position = cells[slot]
			painted.line_es = table.sign_text(rows[slot], "es")
			painted.line_en = table.sign_text(rows[slot], "en")
			painted.look = table.slogans[rows[slot]].look
			session().add_child(painted)
		var note := IslandSign.new()
		note.name = HINT_NAME
		note.position = spot["hint"]
		note.line_es = table.hint_text(_order_rows(spot), "es")
		note.line_en = table.hint_text(_order_rows(spot), "en")
		note.look = HINT_LOOK
		session().add_child(note)
		placed.emit(index)
	if spot["revealed"] and cache() == null:
		var buried := BuriedCache.new()
		buried.name = CACHE_NAME
		buried.position = spot["cache"]
		buried.hold_time_s = BuriedCacheTable.standard().hand_hold_s
		session().add_child(buried)
		buried.dug = spot["dug"]
		buried.interacted.connect(_on_dug)


# The table rows of a placement's slogans, in reading order.
static func _order_rows(spot: Dictionary) -> PackedInt32Array:
	var rows: PackedInt32Array = spot["rows"]
	var in_order := PackedInt32Array()
	for slot: int in spot["order"] as PackedInt32Array:
		in_order.append(rows[slot])
	return in_order


func tell_joiner(peer_id: int) -> void:
	for index: int in _placements:
		var spot: Dictionary = _placements[index]
		place.rpc_id(peer_id, index, spot["cells"], spot["rows"], spot["order"], spot["hint"], spot["cache"], spot["revealed"], spot["dug"], spot["layout"])


func _send(index: int) -> void:
	var spot: Dictionary = _placements[index]
	place.rpc(index, spot["cells"], spot["rows"], spot["order"], spot["hint"], spot["cache"], spot["revealed"], spot["dug"], spot["layout"])


# --- reading ---------------------------------------------------------------------------------------

# letra-fresca, this peer: its player opens the note of `at`. The first slogan they read this run tells who paints
# under them, now and whenever it is read; the others say it short.
func _on_note_opening(at: IslandSign) -> void:
	var slot: int = slot_of(at)
	var rows: PackedInt32Array = placement(keeper.travel.history.current_index()).get("rows", PackedInt32Array())
	if slot < 0 or slot >= rows.size():
		return
	var again: bool = not kept_rows.is_empty() and kept_rows[0] != rows[slot]
	at.line_es = table.sign_text(rows[slot], "es", again)
	at.line_en = table.sign_text(rows[slot], "en", again)


# This peer: its player opened a sign note; a slogan's reading is told to the host.
func _on_note_opened() -> void:
	if _hud == null or not is_instance_valid(_hud) or _hud.sign_note == null:
		return
	var read_sign: IslandSign = _hud.sign_note.sign_node
	if not is_instance_valid(read_sign):
		return
	var slot: int = slot_of(read_sign)
	if slot >= 0:
		send_read(slot)


## The slot of the slogan `read_sign`, or -1 for any other sign.
func slot_of(read_sign: IslandSign) -> int:
	var named: String = String(read_sign.name)
	if not named.begins_with(SIGN_PREFIX) or not named.trim_prefix(SIGN_PREFIX).is_valid_int():
		return -1
	var slot: int = named.trim_prefix(SIGN_PREFIX).to_int()
	return slot if slogan(slot) == read_sign else -1


## This peer's player read the slogan in `slot` on the island it is on.
func send_read(slot: int) -> void:
	read.rpc_id(CoopSession.HOST_ID, slot)


## Host, from any peer: its player read the slogan in `slot`. Checked on the host's own copy of
## the player; the reader's libreta keeps it, and the party's order moves on or starts over.
@rpc("any_peer", "call_local", "reliable")
func read(slot: int) -> void:
	if not multiplayer.is_server():
		return
	var peer: int = _sender()
	var player := session().body(peer)
	var index: int = keeper.travel.history.current_index()
	var painted := slogan(slot)
	if not _placements.has(index) or painted == null or not NpcRole.can_act(player):
		return
	if player.global_position.distance_to(painted.global_position) > table.reach_tiles * IslandLayout.TILE:
		return
	if _read_at.has(peer) and _now_s - _read_at[peer] < table.read_gap_s:
		return
	_read_at[peer] = _now_s
	if peer == multiplayer.get_unique_id():
		_on_kept(index, slot)
	elif session().peer_ids().has(peer) and not session().is_dropped(peer):
		keep.rpc_id(peer, index, slot)
	var spot: Dictionary = _placements[index]
	if spot["revealed"]:
		return
	var order: PackedInt32Array = spot["order"]
	var at: int = progress(index)
	if slot == order[at]:
		at += 1
	else:
		# Out of order: harmless. The order starts over (with this one, if it is the first).
		at = 1 if slot == order[0] else 0
	_progress[index] = at
	if at == order.size():
		reveal.rpc(index)


## The peer that read, from the host: its libreta keeps the slogan in `slot` of island `index`.
@rpc("authority", "call_remote", "reliable")
func keep(index: int, slot: int) -> void:
	if _is_from_host():
		_on_kept(index, slot)


func _on_kept(index: int, slot: int) -> void:
	var spot: Dictionary = _placements.get(index, {})
	if spot.is_empty() or slot < 0 or slot >= (spot["rows"] as PackedInt32Array).size():
		return
	var row: int = (spot["rows"] as PackedInt32Array)[slot]
	if not kept_rows.has(row):
		kept_rows.append(row)
	# lo-que-acaba-de-pasar: the run's first wall has its page; the others are kept in fewer words, out of the book.
	var again: bool = kept_rows[0] != row
	_waiting.append([StringName(NOTE_KEY % table.slogans[row].id), table.libreta_line(row, again), again])
	slogan_kept.emit(index, slot)
	if _hud == null or not is_instance_valid(_hud) or _hud.sign_note == null or not _hud.sign_note.is_open():
		_flush()


## Every peer, from the host: the order of island `index` was read whole; its cache shows.
@rpc("authority", "call_local", "reliable")
func reveal(index: int) -> void:
	if not _is_from_host() or not _placements.has(index) or _placements[index]["revealed"]:
		return
	_placements[index]["revealed"] = true
	_show_placed()
	_waiting.append([StringName(SOLVED_KEY % index), table.solved_line(), false])
	revealed.emit(index)
	if _hud == null or not is_instance_valid(_hud) or _hud.sign_note == null or not _hud.sign_note.is_open():
		_flush()


# This peer: the sign note is closed; the libreta writes (and shows) what waited. Once per key.
func _flush() -> void:
	var libreta := LibretaKeeper.of(session())
	var waiting: Array[Array] = _waiting
	_waiting = []
	if libreta == null:
		return
	for pair: Array in waiting:
		libreta.note(pair[0], pair[1], pair[2])


# --- the cache (host) ------------------------------------------------------------------------------

# Host: the first completed hold digs the cache up: its things lie round the hole.
func _on_dug(by: Node) -> void:
	var index: int = keeper.travel.history.current_index()
	var buried := cache()
	var digger := by as PlayerBody
	if buried == null or digger == null or not is_host() or not _placements.has(index) or _placements[index]["dug"]:
		return
	var dig_table := BuriedCacheTable.standard()
	if buried.used_verb == null and dig_table.hand_energy > 0.0:
		digger.meters.spend_energy(dig_table.hand_energy)
	for at: int in mini(table.loot_ids.size(), table.loot_counts.size()):
		var drop: Vector2 = buried.position + Vector2(DROP_STEPS[at % DROP_STEPS.size()]) * float(IslandLayout.TILE)
		session().spawn_pickup(table.loot_ids[at], table.loot_counts[at], drop, 0.0, buried.position)
	set_dug.rpc(index)


## Every peer, from the host: the cache of island `index` is open.
@rpc("authority", "call_local", "reliable")
func set_dug(index: int) -> void:
	if not _is_from_host() or not _placements.has(index):
		return
	_placements[index]["dug"] = true
	if keeper.travel.history.current_index() == index:
		var buried := cache()
		if buried != null:
			buried.dug = true
			PropPop.open(buried)
	cache_dug.emit(index)


# Fisher-Yates with the seeded dice (Array.shuffle uses the global one).
static func _shuffle(list: Array, dice: RandomNumberGenerator) -> void:
	for at: int in range(list.size() - 1, 0, -1):
		var other: int = dice.randi_range(0, at)
		var held: Variant = list[at]
		list[at] = list[other]
		list[other] = held


# A cell of `from_cells` whose distance to `goal` is within `tiles` (min, max), picked by the
# dice; the nearest one beyond the minimum when none is; the nearest of all when none is.
static func _near(from_cells: Array[Vector2i], goal: Vector2i, tiles: Vector2, dice: RandomNumberGenerator) -> Vector2i:
	var within: Array[Vector2i] = []
	var nearest: Vector2i = from_cells[0]
	var nearest_far: Vector2i = NpcPlacement.NO_CELL
	for cell: Vector2i in from_cells:
		var distance: float = Vector2(cell - goal).length()
		if distance >= tiles.x and distance <= tiles.y:
			within.append(cell)
		if distance < Vector2(nearest - goal).length():
			nearest = cell
		if distance >= tiles.x and (nearest_far == NpcPlacement.NO_CELL or distance < Vector2(nearest_far - goal).length()):
			nearest_far = cell
	if not within.is_empty():
		return within[dice.randi_range(0, within.size() - 1)]
	return nearest_far if nearest_far != NpcPlacement.NO_CELL else nearest

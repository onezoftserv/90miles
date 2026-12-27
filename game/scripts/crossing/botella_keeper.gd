class_name BotellaKeeper
extends Node
## botella-al-mar: the run's bottle (crossing "Bottle with a note"; island-generation "The bottle's
## wreck"). A child named "Botella" of the run's IslandTravel on every peer, so it outlives a
## crossing and an island and the host's one message finds it at the same path.
## Host: a rider fishes the bottle out (`found`, called by the crossing): the party is owed a
## wreck. When the next island loads the wreck is laid on a free stretch of sand away from the
## landing: a heavy find and a few pick-ups (replicated by their own keepers, as everything laid on
## an island is), and every peer is told where (`receive_wreck`; a joiner is told once its island
## has loaded). An island that loads again (a restart after a capture) gets its wreck again.
## Every peer: a pole with a rag is drawn at the wreck (drawing only), and the libreta keeps a
## line: one for the find (the rider who read the note), one on the island with the way from the
## landing. The note opens in the sign-note card on the reader's own HUD.
## Solo is the same with nothing sent. Nothing is kept between runs.

const NODE_NAME: StringName = &"Botella"
const HOST_ID: int = CoopSession.HOST_ID
const MARKER_NAME: StringName = &"BottleWreck"
const NOTE_KEY: StringName = &"botella"
const WRECK_KEY: StringName = &"botella_pecio"
const SEED_SALT: int = 0xb07e11a
const NO_CELL: Vector2i = Vector2i(-1, -1)
## Where the heavy find and the pick-ups go round the pole, in order.
const STEPS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

var travel: IslandTravel
var session: CoopSession
var tuning: BottleTuning = BottleTuning.standard()
## Host: a bottle was found and its wreck is still owed; how many this run found.
var owed: bool = false
var found_count: int = 0
## The island (journey index and layout) the wreck lies on and its cell, as this peer has them; −1
## for none. The secret cay keeps the index of the island it was reached from, so both are asked.
var wreck_index: int = -1
var wreck_layout: StringName = &""
var wreck_cell: Vector2i = NO_CELL
## This peer's sign-note card; found on the run's HUD when not set (tests set it).
var sign_note: SignNote = null
## Host: the messages it sent (the solo test reads it).
var sent_count: int = 0

var _marker: Node2D = null
var _paper: IslandSign = null
var _noted_index: int = -1
# la-tropa-entera: this peer's player opened the bottle's letter. Only whoever takes the bottle does.
var _read_letter: bool = false


## Makes the keeper of `to`'s run.
static func attach(to: IslandTravel) -> BotellaKeeper:
	var keeper := BotellaKeeper.new()
	keeper.name = NODE_NAME
	keeper.travel = to
	keeper.session = to.session
	to.add_child(keeper)
	to.island_loaded.connect(keeper._on_island_loaded)
	to.session.join_state_sent.connect(keeper._send_to)
	return keeper


## The keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> BotellaKeeper:
	var keeper_travel := IslandTravel.of(of_session) if of_session != null else null
	if keeper_travel == null:
		return null
	return keeper_travel.get_node_or_null(NodePath(NODE_NAME)) as BotellaKeeper


## Host: whether this run has found every bottle it may.
func spent() -> bool:
	return found_count >= tuning.per_run


## Host: `_peer` fished a bottle out on a crossing: the next island owes the party a wreck.
func found(_peer: int) -> void:
	if not _is_host() or spent():
		return
	found_count += 1
	owed = true


## This peer's player took the bottle: the note opens on their HUD (it follows them, so it stays
## open until they close it), and the find goes in their libreta once the note is put away.
func read_note() -> void:
	_read_letter = true
	var note: SignNote = _note_card()
	var body: PlayerBody = session.body(session.multiplayer.get_unique_id()) if session != null else null
	if note == null or body == null:
		_note_found()
		return
	_drop_paper()
	_paper = IslandSign.new()
	_paper.name = "BottleNote"
	_paper.line_es = tuning.note(travel.run_seed(), "es")
	_paper.line_en = tuning.note(travel.run_seed(), "en")
	# Only the note's text: never drawn, never offered to the picker.
	_paper.visible = false
	_paper.enabled = false
	add_child(_paper)
	_paper.enabled = false
	_paper.global_position = body.global_position
	if not note.closed.is_connected(_on_note_closed):
		note.closed.connect(_on_note_closed)
	note.open(_paper)
	if not note.is_open():
		_on_note_closed()


## Whether the bottle's note is open on this peer.
func is_reading() -> bool:
	return is_instance_valid(_paper)


## Host: lays the wreck this island is owed. Returns its cell, or NO_CELL when it laid nothing.
func lay() -> Vector2i:
	if not _is_host() or travel.island == null:
		return NO_CELL
	# lo-que-dice-la-regla: nobody was ever lost on the secret cay: the wreck waits for the next island.
	if travel.island.layout != null and travel.island.layout.off_graph:
		return NO_CELL
	var index: int = travel.history.current_index()
	if not owed and not on_wreck_island():
		return NO_CELL
	var built: IslandLayout = travel.island.built
	var cell: Vector2i = wreck_cell if on_wreck_island() else pick_cell(built, travel.run_seed() ^ (index * 7919) ^ SEED_SALT, _cache_cells())
	if cell == NO_CELL:
		return NO_CELL
	owed = false
	wreck_index = index
	wreck_layout = travel.history.current_id()
	wreck_cell = cell
	var spots: Array[Vector2] = []
	for step: Vector2i in STEPS:
		var beside: Vector2i = cell + step
		spots.append(IslandLayout.cell_center(beside if not TerrainQuery.is_water(built.terrain.terrain_at(beside)) else cell))
	var next: int = 0
	var heavy := HeavyLoads.of(session)
	if heavy != null and not tuning.wreck_heavy_id.is_empty() and heavy.lay(tuning.wreck_heavy_id, spots[0]) != null:
		next = 1
	for i: int in tuning.wreck_loot.size():
		var count: int = tuning.wreck_counts[i] if i < tuning.wreck_counts.size() else 1
		if GameState.content.has_entry(&"items", tuning.wreck_loot[i]) and count > 0:
			session.spawn_pickup(tuning.wreck_loot[i], count, spots[next % spots.size()])
			next += 1
	for peer: int in session.multiplayer.get_peers():
		if session.body(peer) != null:
			receive_wreck.rpc_id(peer, wreck_index, wreck_cell, wreck_layout)
			sent_count += 1
	_show_wreck()
	return cell


## The wreck's cell on `built` for `wreck_seed`: a free sand cell away from the landing (the buried
## caches' rule for where a thing may lie), clear of `avoid`; NO_CELL when the island has none.
static func pick_cell(built: IslandLayout, wreck_seed: int, avoid: Array[Vector2i] = []) -> Vector2i:
	if built == null:
		return NO_CELL
	var rows := BuriedCacheTable.standard()
	var free: Array[Vector2i] = []
	for cell: Vector2i in BuriedCaches.free_cells(built, rows):
		var clear: bool = true
		for other: Vector2i in avoid:
			clear = clear and maxi(absi(cell.x - other.x), absi(cell.y - other.y)) > rows.clear_tiles
		if clear:
			free.append(cell)
	if free.is_empty():
		return NO_CELL
	var rng := RandomNumberGenerator.new()
	rng.seed = wreck_seed
	return free[rng.randi_range(0, free.size() - 1)]


## The way from the island's first landing cell to `cell`, an index of the tuning's `ways`
## (north, south, east, west).
static func way(built: IslandLayout, cell: Vector2i) -> int:
	var landing: Array[Vector2i] = built.landing_cells() if built != null else [] as Array[Vector2i]
	var from: Vector2i = landing[0] if not landing.is_empty() else Vector2i.ZERO
	var delta: Vector2i = cell - from
	if absi(delta.y) >= absi(delta.x):
		return 0 if delta.y < 0 else 1
	return 2 if delta.x > 0 else 3


## The wreck's pole on this peer's island, or null.
func marker() -> Node2D:
	return _marker if is_instance_valid(_marker) else null


## Clients: the wreck's island (index and layout) and cell, from the host.
@rpc("authority", "call_remote", "reliable")
func receive_wreck(index: int, cell: Vector2i, layout: StringName = &"") -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	apply_wreck(index, cell, layout)


## The checks and the change of `receive_wreck`.
func apply_wreck(index: int, cell: Vector2i, layout: StringName = &"") -> void:
	if index < 1 or cell.x < 0 or cell.y < 0 or cell.x > 4096 or cell.y > 4096:
		return
	wreck_index = index
	wreck_layout = layout
	wreck_cell = cell
	_show_wreck()


func _process(_delta: float) -> void:
	if not is_instance_valid(_paper):
		return
	var body: PlayerBody = session.body(session.multiplayer.get_unique_id()) if is_instance_valid(session) and session.is_inside_tree() else null
	if body != null:
		_paper.global_position = body.global_position


func _on_island_loaded(_loaded: SandbarIsland) -> void:
	if is_instance_valid(_marker):
		_marker.queue_free()
	_marker = null
	if _is_host():
		lay()
	_show_wreck()


## Whether the island loaded now is the wreck's. A wreck with no layout (a run saved before it was
# kept) is known by its index alone.
func on_wreck_island() -> bool:
	return wreck_index == travel.history.current_index() and (wreck_layout.is_empty() or wreck_layout == travel.history.current_id())


## la-tropa-entera: whether this is the wreck's island and this peer's player read the letter that told of it: a friend's
## bottle is news to the others. A run left for later keeps the host's; a friend who comes back to it has forgotten.
func knows_of_wreck() -> bool:
	return _read_letter and on_wreck_island()


# Every peer: the pole on the wreck's island, and the libreta's line about it once.
func _show_wreck() -> void:
	if travel.island == null or not on_wreck_island() or wreck_cell == NO_CELL:
		return
	if not is_instance_valid(_marker):
		_marker = BottleWreckLook.new()
		_marker.name = MARKER_NAME
		_marker.position = IslandLayout.cell_center(wreck_cell)
		session.add_child(_marker)
	if _noted_index == wreck_index or not is_inside_tree():
		return
	_noted_index = wreck_index
	var timer := get_tree().create_timer(maxf(tuning.arrival_note_s, 0.0), false)
	timer.timeout.connect(_note_wreck.bind(wreck_index))


func _note_wreck(index: int) -> void:
	if not is_instance_valid(travel) or travel.island == null or wreck_index != index or not on_wreck_island():
		return
	var which: int = way(travel.island.built, wreck_cell)
	var words: PackedStringArray = tuning.libreta_wreck if _read_letter else tuning.libreta_wreck_friend
	var pair := PackedStringArray([
		words[0] % tuning.ways_es[which] if words.size() > 0 and which < tuning.ways_es.size() else "",
		words[1] % tuning.ways_en[which] if words.size() > 1 and which < tuning.ways_en.size() else "",
	])
	_write(WRECK_KEY, pair)


func _on_note_closed() -> void:
	if not is_instance_valid(_paper):
		return
	_drop_paper()
	_note_found()


func _drop_paper() -> void:
	if is_instance_valid(_paper):
		_paper.queue_free()
	_paper = null


# cuentas-claras: the find, in words this peer's player has not read: a bottle turns up in every other run.
func _note_found() -> void:
	var libreta := LibretaKeeper.of(session)
	var ways: Array[DialogueLineData] = tuning.found_ways()
	if libreta == null or ways.is_empty():
		return
	var ids: Array[StringName] = []
	for way: DialogueLineData in ways:
		ids.append(way.id)
	libreta.note_fresh(NOTE_KEY, ids, func(at: int) -> DialogueLineData: return ways[at])


# This peer's libreta keeps `pair` (Spanish, English) under `key`, once a run, and shows it.
func _write(key: StringName, pair: PackedStringArray) -> void:
	var libreta := LibretaKeeper.of(session)
	if libreta == null or pair.is_empty() or pair[0].is_empty():
		return
	var line := DialogueLineData.new()
	line.id = key
	line.text_es = pair[0]
	line.text_en = pair[1] if pair.size() > 1 else ""
	libreta.note(key, line)


func _note_card() -> SignNote:
	if is_instance_valid(sign_note):
		return sign_note
	var libreta := LibretaKeeper.of(session)
	if libreta == null or not is_instance_valid(libreta.card) or libreta.card.get_parent() == null:
		return null
	return libreta.card.get_parent().get(&"sign_note") as SignNote


# The buried caches of the island, so the wreck never lies on one.
func _cache_cells() -> Array[Vector2i]:
	var caches := session.get_node_or_null(NodePath(BuriedCaches.NAME)) as BuriedCaches
	return caches.cells if caches != null else [] as Array[Vector2i]


# Host: a joiner or a rejoined player is told of the wreck, after the world state that loads its island.
func _send_to(peer: int) -> void:
	if _is_host() and wreck_index >= 1 and multiplayer.get_peers().has(peer):
		receive_wreck.rpc_id(peer, wreck_index, wreck_cell, wreck_layout)
		sent_count += 1


func _is_host() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()

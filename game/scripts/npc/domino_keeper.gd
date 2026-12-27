class_name DominoKeeper
extends NpcRole
## candado-de-domino (island-generation "The domino lock", "Trying the lock", "Forcing the lock",
## "What the box holds"): the run's locked boxes. Not an NPC, but it lives with the people: a
## role under the NpcKeeper, so every peer has it at the same path.
## - Host, when an island of the box table loads: a box is put on a free cell away from the
##   landing and a clue (a flavour sign, read in the sign note) a few tiles from it, on cells
##   picked from the run seed. The code is rolled from the run seed and the island's number and
##   never leaves the host; the clue's text does, and every peer stands the box and the clue.
## - A tap on the lock opens the dial panel for that player. A try is an intent: the host checks
##   the player (alive, standing, in reach, not faster than the table's gap) and the guess's
##   shape, scores it, and answers that player alone; the right code opens the box. Quiet.
## - With a tool that can force it in hand the hold is the tool verb's (slow), and while it runs
##   the host makes a noise at the box every few seconds on the session's WorldEvents, which the
##   patrol hears by its own rule. The finished hold opens the box.
## - Open: the host drops the contents (the table's draw for that seed) as pick-ups at the box,
##   once per run, and tells every peer.
## - la-gente-distingue: whoever opened it reads what the lock did; the others read who opened it and which
##   lock it was: they may never have seen the box.
## Solo is the same: one player reads, dials or forces. Nothing is kept between runs.

## Every peer: the box of the island it is on was stood.
signal placed(index: int)
## Every peer: the box of island `index` opened (`forced`: with a tool).
signal box_opened(index: int, forced: bool)
## This peer: the host scored its try.
signal scored(in_place: int, out_of_place: int)

const NODE_NAME: StringName = &"Candados"
const BOX_NAME: StringName = &"DominoBox"
const CLUE_NAME: StringName = &"DominoClue"
## a-la-vista: the clue is scratched on a plank that lies on the ground (StructureArtData.sign_looks).
const CLUE_LOOK: StringName = &"tabla"
const NOISE_SOURCE: StringName = &"domino_lock"
const OPENED_LINE: StringName = &"domino_opened"
const FORCED_LINE: StringName = &"domino_forced"
const OPENED_BY_LINE: StringName = &"domino_opened_by"
const FORCED_BY_LINE: StringName = &"domino_forced_by"
## Sanity bounds on a host message.
const MAX_CLUE_CHARS: int = 400

## The table (a test may swap it before an island loads).
var table: DominoBoxTable = DominoBoxTable.standard()
## This peer's dial panel, or null before `open` and after the HUD goes.
var panel: DominoDialPanel
## This peer: the last score it was given, or (-1, -1).
var last_score: Vector2i = Vector2i(-1, -1)
## la-gente-distingue, this peer: the notice said when a box was opened.
var last_notice: String = ""
## Host: how many forcing noises were made (a test).
var noises: int = 0
# Every peer: island index -> {box: Vector2, clue: Vector2, es: String, en: String, opened: bool,
# layout: StringName}.
var _placements: Dictionary[int, Dictionary] = {}
# Host: island index -> the code.
var _codes: Dictionary[int, PackedInt32Array] = {}
# Host: island index -> the boxes whose contents were dropped.
var _emptied: Dictionary[int, bool] = {}
# Host: peer id -> the time of its last try; and seconds until the next forcing noise.
var _tried_at: Dictionary[int, float] = {}
var _now_s: float = 0.0
var _noise_in_s: float = 0.0
var _last_guess: PackedInt32Array = PackedInt32Array()
var _hud: RunHud = null


func node_name() -> StringName:
	return NODE_NAME


## The box standing on the island this peer is on, or null.
func box() -> DominoBox:
	return session().get_node_or_null(NodePath(BOX_NAME)) as DominoBox


## The clue standing on the island this peer is on, or null.
func clue() -> IslandSign:
	return session().get_node_or_null(NodePath(CLUE_NAME)) as IslandSign


## Host: the code of island `index`'s box (empty for none).
func code_of(index: int) -> PackedInt32Array:
	return _codes.get(index, PackedInt32Array())


## Moves the host's try clock on by `seconds` (a test).
func advance(seconds: float) -> void:
	_now_s += seconds


func open(hud: RunHud) -> void:
	_hud = hud
	panel = DominoDialPanel.new()
	panel.locks = self
	hud.add_child(panel)
	panel.bind(keeper.session, hud)
	hud.follow_list(panel)


func island_ready() -> void:
	_show_placed()
	_place()


# Host: the island the party is on gets its box and clue, and every peer is told.
func _place() -> void:
	if not is_host() or keeper.travel.island == null:
		return
	var index: int = keeper.travel.history.current_index()
	# The secret cay keeps the number of the island it was reached from, and has no box of its own.
	if not table.holds_box(index) or keeper.travel.island.layout.off_graph:
		return
	var built: IslandLayout = keeper.travel.island.built
	var seed_value: int = hash(Vector2i(keeper.travel.run_seed(), index))
	var kept: Array[Vector2i] = keeper.cells_drawn() + keeper.ways_take()
	var cells: Array[Vector2i] = spots(built, table, seed_value, kept)
	if cells.is_empty():
		return
	# con-quien-hablas: the box and its clue where the seed always put them, unless somebody stepped there.
	kept.append_array(cells)
	for at: int in cells.size():
		cells[at] = NpcPlacement.off_people(built, cells[at], keeper.cells_taken(), kept)
		kept.append(cells[at])
	var code: PackedInt32Array = DominoCode.roll(seed_value, table.dials)
	_codes[index] = code
	var pick: int = paper_of(table, keeper.travel.run_seed(), index)
	var es: String = DominoCode.clue(code, table.clues_es[pick], table.pip_words_es) if pick < table.clues_es.size() else ""
	var en: String = DominoCode.clue(code, table.clues_en[pick], table.pip_words_en) if pick < table.clues_en.size() else ""
	place.rpc(index, IslandLayout.cell_center(cells[0]), IslandLayout.cell_center(cells[1]), es, en, _emptied.has(index), keeper.travel.history.current_id())


## lo-que-hay-aqui: which of `box_table`'s clues is written by the box of island `index` in the run `run_seed`: the
## run draws the first, and each next island takes the next one, so no joke is read twice in a run.
static func paper_of(box_table: DominoBoxTable, run_seed: int, index: int) -> int:
	return posmod(hash(run_seed) + box_table.islands.find(index), maxi(box_table.clues_es.size(), 1))


## Where a box and its clue go on `built`: [box cell, clue cell], or [] on an island with fewer
## than two free cells. The box: a free cell at least the table's distance from the landing
## (any free cell when there is none), picked by `seed_value`. The clue: a free cell within the
## table's range of the box, picked by the seed; the nearest other free cell when there is none.
static func spots(built: IslandLayout, box_table: DominoBoxTable, seed_value: int, occupied: Array[Vector2i] = []) -> Array[Vector2i]:
	var free: Array[Vector2i] = NpcPlacement.free_cells(built, occupied)
	if free.size() < 2:
		return []
	var landing: Vector2i = built.landing_cells()[0]
	var far: Array[Vector2i] = []
	for cell: Vector2i in free:
		if Vector2(cell - landing).length() >= box_table.box_min_landing_tiles:
			far.append(cell)
	if far.is_empty():
		far = free.duplicate()
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(Vector2i(seed_value, 1707))
	var box_cell: Vector2i = far[dice.randi_range(0, far.size() - 1)]
	var near: Array[Vector2i] = []
	var nearest: Vector2i = NpcPlacement.NO_CELL
	for cell: Vector2i in free:
		if cell == box_cell:
			continue
		var distance: float = Vector2(cell - box_cell).length()
		if distance >= box_table.clue_tiles.x and distance <= box_table.clue_tiles.y:
			near.append(cell)
		if nearest == NpcPlacement.NO_CELL or distance < Vector2(nearest - box_cell).length():
			nearest = cell
	var clue_cell: Vector2i = near[dice.randi_range(0, near.size() - 1)] if not near.is_empty() else nearest
	return [box_cell, clue_cell]


## Every peer, from the host: island `index` holds a box at `box_at` and its clue at `clue_at`
## (session coordinates), the clue reading `clue_es` / `clue_en`, the box open or not; the island's
## layout is `layout` (empty: any).
@rpc("authority", "call_local", "reliable")
func place(index: int, box_at: Vector2, clue_at: Vector2, clue_es: String, clue_en: String, opened: bool, layout: StringName = &"") -> void:
	if not _is_from_host() or not box_at.is_finite() or not clue_at.is_finite() or index < 1 or index > CoopSession.MAX_ISLAND_INDEX:
		return
	if clue_es.length() > MAX_CLUE_CHARS or clue_en.length() > MAX_CLUE_CHARS:
		return
	_placements[index] = {"box": box_at, "clue": clue_at, "es": clue_es, "en": clue_en, "opened": opened, "layout": layout}
	_show_placed()


# Stands the box and the clue of the island this peer is on, if it has them and they are not up.
func _show_placed() -> void:
	if keeper.travel == null or keeper.travel.island == null:
		return
	var index: int = keeper.travel.history.current_index()
	if not _placements.has(index) or box() != null:
		return
	var spot: Dictionary = _placements[index]
	if not keeper.stands_here(index, spot["layout"]):
		return
	var stood := DominoBox.new()
	stood.name = BOX_NAME
	stood.position = spot["box"]
	session().add_child(stood)
	stood.set_opened(spot["opened"])
	stood.interactable.interacted.connect(_on_used)
	var note := IslandSign.new()
	note.name = CLUE_NAME
	note.position = spot["clue"]
	note.line_es = spot["es"]
	note.line_en = spot["en"]
	note.look = CLUE_LOOK
	session().add_child(note)
	placed.emit(index)


## Host, con-quien-hablas: the cells of the box and its clue on the island the host is on, where no camp is
## pitched.
func cells_stood() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for stood: Node2D in [box(), clue()]:
		if stood != null:
			cells.append(CreatureNav.cell_of(stood.position))
	return cells


func tell_joiner(peer_id: int) -> void:
	for index: int in _placements:
		var spot: Dictionary = _placements[index]
		place.rpc_id(peer_id, index, spot["box"], spot["clue"], spot["es"], spot["en"], spot["opened"], spot["layout"])


# --- the lock (host) -------------------------------------------------------------------------------

# Host: `by` completed a press on the lock: a finished forcing opens it; a tap opens their dials.
func _on_used(by: Node) -> void:
	var player := by as PlayerBody
	var stood := box()
	if player == null or stood == null or stood.opened or not is_host():
		return
	if stood.interactable.used_verb != null:
		_make_noise(stood, player)
		_open_box(true, session().peer_of(player))
		return
	var peer: int = session().peer_of(player)
	if peer == multiplayer.get_unique_id():
		_show_dials()
	elif session().peer_ids().has(peer) and not session().is_dropped(peer):
		show_dials.rpc_id(peer)


## The peer whose player tapped the lock, from the host: its dial panel opens.
@rpc("authority", "call_remote", "reliable")
func show_dials() -> void:
	if _is_from_host():
		_show_dials()


func _show_dials() -> void:
	if panel != null and is_instance_valid(panel):
		panel.show_for(box(), table.dials, table.reach_tiles * IslandLayout.TILE)


## This peer's player tries `guess` on the lock of the island it is on.
func send_try(guess: PackedInt32Array) -> void:
	_last_guess = guess.duplicate()
	try_code.rpc_id(CoopSession.HOST_ID, guess)


## Host, from any peer: its player tries `guess`. Checked, scored, and answered to that peer.
@rpc("any_peer", "call_local", "reliable")
func try_code(guess: PackedInt32Array) -> void:
	if not multiplayer.is_server():
		return
	var peer: int = _sender()
	var player := session().body(peer)
	var stood := box()
	var index: int = keeper.travel.history.current_index()
	var code: PackedInt32Array = code_of(index)
	if stood == null or stood.opened or code.is_empty() or not NpcRole.can_act(player) or not DominoCode.is_shaped(guess, code.size()):
		return
	if player.global_position.distance_to(stood.global_position) > table.reach_tiles * IslandLayout.TILE:
		return
	if _tried_at.has(peer) and _now_s - _tried_at[peer] < table.try_gap_s:
		return
	_tried_at[peer] = _now_s
	var result: Vector2i = DominoCode.score(code, guess)
	if result.x == code.size():
		_open_box(false, peer)
	if peer == multiplayer.get_unique_id():
		_on_result(result.x, result.y)
	elif session().peer_ids().has(peer) and not session().is_dropped(peer):
		code_result.rpc_id(peer, result.x, result.y)


## The peer that tried, from the host: how its last try scored.
@rpc("authority", "call_remote", "reliable")
func code_result(in_place: int, out_of_place: int) -> void:
	if _is_from_host():
		_on_result(in_place, out_of_place)


func _on_result(in_place: int, out_of_place: int) -> void:
	last_score = Vector2i(in_place, out_of_place)
	scored.emit(in_place, out_of_place)
	if panel != null and is_instance_valid(panel):
		panel.show_result(_last_guess, last_score)


func _physics_process(delta: float) -> void:
	_now_s += delta
	if is_host():
		step(delta)


## Host: while any player's hold is forcing the lock, the noise repeats.
func step(delta: float) -> void:
	var stood := box()
	var forcer: PlayerBody = _forcer(stood) if stood != null and not stood.opened else null
	if forcer == null:
		_noise_in_s = 0.0
		return
	_noise_in_s -= delta
	if _noise_in_s <= 0.0:
		_noise_in_s = maxf(table.force_noise_every_s, 0.1)
		_make_noise(stood, forcer)


# Host: the player whose hold in progress is on the lock, with a tool that forces it, or null. Of two at
# once, the one who makes the most noise.
func _forcer(stood: DominoBox) -> PlayerBody:
	var loudest: PlayerBody = null
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if not is_instance_valid(player):
			continue
		var hold: InteractionHold = player.interaction_hold
		if hold.target == stood.interactable and not hold.completed and stood.interactable.tool_verb_for(player) != null:
			if loudest == null or Pelea.noise_factor(player) > Pelea.noise_factor(loudest):
				loudest = player
	return loudest


# cada-oficio-cumple: a lock forced by someone who makes less noise is heard less far.
func _make_noise(stood: DominoBox, by: PlayerBody) -> void:
	noises += 1
	session().events.make_noise(stood.global_position, table.force_noise_tiles * Pelea.noise_factor(by), NOISE_SOURCE)


# Host: `opener`'s player opened the box; its contents drop once, and every peer is told.
func _open_box(forced: bool, opener: int = 0) -> void:
	var index: int = keeper.travel.history.current_index()
	var stood := box()
	if stood == null or _emptied.has(index):
		return
	_emptied[index] = true
	for entry: Dictionary in table.contents(hash(Vector2i(keeper.travel.run_seed(), index)), GameState.content):
		session().spawn_pickup(entry["id"], entry["count"], stood.position)
	set_open.rpc(index, forced, opener)


## Every peer, from the host: the box of island `index` is open, by `opener`'s player (0: nobody says who).
@rpc("authority", "call_local", "reliable")
func set_open(index: int, forced: bool, opener: int = 0) -> void:
	if not _is_from_host() or not _placements.has(index):
		return
	_placements[index]["opened"] = true
	if keeper.travel.history.current_index() == index:
		var stood := box()
		if stood != null:
			stood.set_opened(true)
		if panel != null and is_instance_valid(panel):
			panel.close()
		if not session().off_island(multiplayer.get_unique_id()):
			_say_opened(forced, opener)
	box_opened.emit(index, forced)


# la-gente-distingue: what this peer's player, on the island (at sea it is none of theirs), reads of the open box.
func _say_opened(forced: bool, opener: int) -> void:
	var text := HudText.load_default()
	var locale: String = CoopSession.locale_of(session())
	if opener == 0 or opener == multiplayer.get_unique_id():
		last_notice = text.line(FORCED_LINE if forced else OPENED_LINE, locale)
	else:
		last_notice = text.line(FORCED_BY_LINE if forced else OPENED_BY_LINE, locale) % session().player_name(opener)
	if _hud != null and is_instance_valid(_hud) and _hud.notice != null:
		_hud.notice.show_line(last_notice, HudNotice.AUTO_S, HudNotice.Priority.NEWS)

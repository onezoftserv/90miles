class_name AnimoPlaces
extends Node2D
## The island's places of Ánimo and of mourning on every peer (animo-auras, luto, la-cruz). The
## island adds it to the session in `furnish`, so it goes with the island's other furniture when
## the party travels. It keeps:
## - at most one set piece with an aura (`SetPieceData.animo_aura_id`: the Virgencita, a wrecked
##   raft), rolled from the layout alone, so every peer stands the same thing on the same sand cell
##   with nothing sent;
## - the rite points (luto): one on the shore from the second island on, one beside a memorial;
## - the crosses (la-cruz): where a player fell, where a rite planted one, and the one a run
##   before left, which the host stands from its profile.
## The host owns everything that matters: who carries a death (Luto, on the meters), who may hold
## the rite and what it lifts, and where a cross stands; it tells each client the crosses, the
## rites held and each player's weight, and a joiner gets them all once its island has loaded.
## The libreta's lines are written on each peer for itself. With exactly 1 player, offline, nothing
## is sent: nobody dies but the player, so there is no luto, the rite beside a memorial is an
## optional comfort, and the cross is kept in the profile for the next run.

## A rite was held at rite point `point` on this peer (`form` is a Form).
signal rite_held(point: int, form: int)
## A cross stands on this peer.
signal cross_raised(cross: AnimoPlace)

enum Form { FLOWER, CROSS }
## What a cross is: where a player of this run fell, one a rite planted, or the one a run before left.
enum CrossKind { FALLEN, RITE, REMEMBERED }

const NAME: StringName = &"AnimoPlaces"
const PLACE_NAME: StringName = &"Place"
const POINT_NAME: String = "Rite%d"
const CROSS_NAME: String = "Cruz%d"
const PROMISE_NAME: StringName = &"Promesa"
const HOST_ID: int = CoopSession.HOST_ID
## Mixed into the layout's hash so the places do not follow another system's rolls.
const SEED_SALT: int = 0x0a71a0
const SET_PIECES: StringName = &"set_pieces"
## The pools of the mourning lines (states of the dialogue `DueloTuning.lines_id`).
const EPITAPH: StringName = &"epitaph"
## la-tropa-entera: under it this game remembers which epitaphs it has written.
const EPITAPH_STEM: String = "duelo_epitafio"
const RITE_CROSS: StringName = &"rite_cross"
const LUTO_RITE: StringName = &"luto_rite"
const MEMORIAL_RITE: StringName = &"memorial_rite"
const CRUZ_VISIT: StringName = &"cruz_visit"
const CRUZ_BEFORE: StringName = &"cruz_before"
const POOLS: Array[StringName] = [EPITAPH, RITE_CROSS, LUTO_RITE, MEMORIAL_RITE, CRUZ_VISIT, CRUZ_BEFORE]
## No cell: a death at sea or in the water leaves no place on the island.
const NO_CELL: Vector2i = Vector2i(-1, -1)
## Where a memorial's rite point and a planted cross sit from their anchor, so each can be reached.
const MEMORIAL_POINT_OFFSET: Vector2 = Vector2(12.0, 5.0)
const PLANTED_OFFSET: Vector2 = Vector2(-10.0, -4.0)
const MAX_CROSSES: int = 16
## A cross is only looked at, and it stands wherever someone fell: on the cell of a downed
## teammate, a pick-up, a fire. So it is below every thing in reach (drag, revive, a pick-up keep
## the press) and above only the player's own ground craft (GroundCraft.PRIORITY).
const CROSS_PRIORITY: int = -1
const SHORE_STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var auras: AnimoAuraTable = AnimoAuraTable.standard()
var tuning: DueloTuning = DueloTuning.standard()
## la-promesa: the promise's numbers, and its point beside the shrine (null on most islands).
var promesa: PromesaTuning = PromesaTuning.standard()
var promise_point: PromisePoint = null
var lines: DeathLines = null
## The island's number in the run and the id its layout was built from.
var index: int = 1
var layout_id: StringName = &""
## The island's set piece with an aura, or null.
var place: AnimoPlace = null
## The rite points in order: the shore's (when the island has one), then the memorial's.
var points: Array[RitePoint] = []
## The crosses standing here, in the order raised.
var crosses: Array[AnimoPlace] = []
## Host: the messages it sent (the solo tests read it).
var sent_count: int = 0

var _session: CoopSession = null
var _built: IslandLayout = null
# Host: what a joiner is told: each cross {at, line, kind} and each rite held (point, form).
var _cross_log: Array[Dictionary] = []
var _rite_log: Array[Vector2i] = []
var _remembered_placed: bool = false
# la-otra-mitad: the cross that stands here out of this peer's own profile, null for none: a guest reads the host's.
var _own_cross: AnimoPlace = null


func _init() -> void:
	# los-trastos-del-monte: a shrine is taller than who walks behind it, and sorts with them by its foot.
	y_sort_enabled = true


## Every peer: puts the places of the island `built` from `layout`, the run's island number
## `journey_index`, in `session`. An off-graph layout (the secret cay) gets no set piece and no
## rite point; deaths there still weigh and still leave a cross.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> AnimoPlaces:
	var keeper := AnimoPlaces.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, built, layout, journey_index)
	return keeper


## The keeper of the island `of_session` is on, or null.
static func of(of_session: CoopSession) -> AnimoPlaces:
	if of_session == null or not is_instance_valid(of_session):
		return null
	return of_session.get_node_or_null(NodePath(NAME)) as AnimoPlaces


## The seed of an island's places: its rows and its place in the journey, which every peer has.
static func layout_seed(layout: IslandLayoutData, journey_index: int) -> int:
	return BuriedCaches.layout_seed(layout, journey_index) ^ SEED_SALT


## The set piece with an aura that island number `journey_index` gets under `rng`, or null: one of
## the catalog's island set pieces that names an aura and may appear this early, picked by weight,
## which then has to pass its own chance.
static func pick_piece(catalog: ContentCatalog, journey_index: int, rng: RandomNumberGenerator) -> SetPieceData:
	if catalog == null:
		return null
	var found: Array[SetPieceData] = []
	var total: float = 0.0
	for id: StringName in catalog.list_ids(SET_PIECES):
		var piece := catalog.get_entry(SET_PIECES, id) as SetPieceData
		if piece == null or piece.animo_aura_id.is_empty() or piece.weight <= 0.0:
			continue
		if piece.context == DataEnums.SceneContext.CROSSING or piece.min_island > journey_index:
			continue
		found.append(piece)
		total += piece.weight
	if found.is_empty():
		return null
	var roll: float = rng.randf() * total
	var picked: SetPieceData = found[-1]
	for piece: SetPieceData in found:
		roll -= piece.weight
		if roll < 0.0:
			picked = piece
			break
	return picked if rng.randf() < picked.chance else null


## Every peer: builds the places of `built`. Call once, with this node in `session`.
func setup(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> void:
	_session = session
	_built = built
	index = maxi(journey_index, 1)
	layout_id = IslandSource.source_id(layout)
	lines = DeathLines.from_catalog(GameState.content, tuning.lines_id)
	if built != null and layout != null and not layout.off_graph:
		var rng := RandomNumberGenerator.new()
		rng.seed = layout_seed(layout, index)
		var shore: Vector2i = _pick_shore(rng, layout) if index >= tuning.shore_from_index else NO_CELL
		if shore != NO_CELL:
			_add_point(IslandLayout.cell_center(shore), null)
		var piece: SetPieceData = pick_piece(GameState.content, index, rng)
		if piece != null:
			_stand_piece(piece, rng, layout, shore)
	if session != null:
		session.join_state_sent.connect(_send_all)
		session.player_spawned.connect(_on_player_spawned)
		for peer_id: int in session.peer_ids():
			_watch(session.body(peer_id))


## Stands `piece` at `at` (tests place one by hand; `setup` rolls the island's own).
func stand(piece: SetPieceData, at: Vector2) -> AnimoPlace:
	place = AnimoPlace.new()
	place.name = PLACE_NAME
	place.position = at
	place.piece_id = piece.id
	place.animo_aura_id = piece.animo_aura_id
	place.line_es = piece.description_es
	place.line_en = piece.description_en
	add_child(place)
	if piece.memorial:
		_add_point(at + MEMORIAL_POINT_OFFSET, place)
	if promesa != null and not promesa.piece_id.is_empty() and piece.id == promesa.piece_id:
		_add_promise_point(at + promesa.point_offset)
	return place


## la-promesa: whether `by` may make the promise here now: alive and on their feet, with none made
## this run and a maximum Salud that can pay it. Read on every peer (the prompt); the host checks it
## again when the hold completes.
func can_promise(by: Node) -> bool:
	var player := by as PlayerBody
	if player == null or promesa == null or promise_point == null:
		return false
	return player.meters.can_promise(promesa.health_cost, promesa.floor_max)


# Host: the hold at the promise's point completed. The meters pay and remember; the maximum and the
# mark reach every peer with the player's synced state; only the lit candle is sent from here.
func _on_promise(by: Node) -> void:
	if not is_inside_tree() or not multiplayer.is_server() or not can_promise(by):
		return
	var player := by as PlayerBody
	if player.meters.make_promise(promesa.health_cost, promesa.rise_health, promesa.floor_max):
		promise_point.lit = true
		for peer: int in _peers_in_run():
			receive_promise_lit.rpc_id(peer)
			sent_count += 1


## Clients (lo-mismo-pa-todos): someone promised here, so the candle burns on this screen too.
@rpc("authority", "call_remote", "reliable")
func receive_promise_lit() -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID and promise_point != null:
		promise_point.lit = true


func _add_promise_point(at: Vector2) -> PromisePoint:
	promise_point = PromisePoint.new()
	promise_point.name = PROMISE_NAME
	promise_point.position = at
	promise_point.keeper = self
	promise_point.hold_time_s = promesa.hold_s
	promise_point.interacted.connect(_on_promise)
	add_child(promise_point)
	return promise_point


## Whether `by` may hold the rite at `point` now: alive, and either carrying a death from an
## earlier island, or at a memorial nobody has tended yet. Read on every peer (the prompt); the
## host checks it again when the hold completes.
func can_hold_rite(by: Node, point: RitePoint) -> bool:
	var player := by as PlayerBody
	if player == null or point == null or player.meters.dead:
		return false
	return Luto.can_lift(player.meters, index) or (point.memorial != null and not point.held)


## The rite `by` would hold at `point`: a cross while none stands there and they carry the wood,
## else a flower.
func rite_form(by: Node, point: RitePoint) -> Form:
	var player := by as PlayerBody
	if player == null or point == null or point.cross_planted or tuning.cross_item_id.is_empty():
		return Form.FLOWER
	return Form.CROSS if player.inventory.count_id(tuning.cross_item_id) >= tuning.cross_item_count else Form.FLOWER


## Every peer: the rite was held at `point_index`. A memorial is tended (it carries the rite's aura
## from now on); a cross stands where one was planted, a flower lies where one was cast.
func apply_rite(point_index: int, form: int) -> void:
	if point_index < 0 or point_index >= points.size():
		return
	var point: RitePoint = points[point_index]
	point.held = true
	if point.memorial != null and is_instance_valid(point.memorial):
		point.memorial.animo_aura_id = tuning.rite_aura_id
		point.memorial.tended = true
	if form == Form.CROSS and not point.cross_planted:
		point.cross_planted = true
		var text := lines.line_for(RITE_CROSS, index, 0)
		_raise(point.position + PLANTED_OFFSET, text.id if text != null else &"", CrossKind.RITE)
	else:
		point.flowers += 1
	rite_held.emit(point_index, form)


## Every peer: a cross stands at `at` with the line `line_id` (see CrossKind). The host also logs it
## for joiners and tells the clients.
func raise_cross(at: Vector2, line_id: StringName, kind: CrossKind) -> AnimoPlace:
	var cross: AnimoPlace = _raise(at, line_id, kind)
	if cross != null and is_inside_tree() and multiplayer.is_server():
		_cross_log.append({"at": at, "line": line_id, "kind": kind})
		for peer: int in _peers_in_run():
			receive_cross.rpc_id(peer, at, line_id, kind, true)
			sent_count += 1
	return cross


## Host: stands the cross a run before left in `perfil`, when it was left on this island (the same
## layout and island number): on its cell if that is still land, else by the shore's rite point,
## else on the first landing cell. Once per island; the libreta's keeper calls it on each arrival.
func place_remembered(perfil: Perfil) -> AnimoPlace:
	if _remembered_placed or perfil == null or not perfil.has_cruz() or not is_inside_tree() or not multiplayer.is_server():
		return null
	# que-viaje-es: the cross waits for a normal run.
	if not RunKind.brings(_session):
		return null
	if perfil.cruz_layout != layout_id or perfil.cruz_index != index or _built == null:
		return null
	_remembered_placed = true
	var at: Vector2 = Vector2.ZERO
	if _is_land(perfil.cruz_cell):
		at = IslandLayout.cell_center(perfil.cruz_cell)
	elif not points.is_empty() and points[0].memorial == null:
		at = points[0].position + PLANTED_OFFSET
	elif not _built.landing_cells().is_empty():
		at = IslandLayout.cell_center(_built.landing_cells()[0])
	else:
		return null
	_own_cross = raise_cross(at, perfil.cruz_line, CrossKind.REMEMBERED)
	return _own_cross


## This peer: the libreta line of pool `pool` for this island, written once (LibretaKeeper.note),
## picked from the run seed and the player's slot. Empty when there is no libreta or no line.
func write_line(pool: StringName) -> Dictionary:
	var libreta := LibretaKeeper.of(_session)
	if libreta == null or lines == null:
		return {}
	var book: Libreta = libreta.book()
	var line := lines.line_for(pool, book.run_seed + book.slot + index, 0)
	return libreta.note(StringName("%s_%d" % [pool, index]), line)


## This peer: the player closed the note of `sign_node`. A cross that names a pool writes its line
## in the libreta, once; reading the cross a run before left also takes it out of this peer's
## profile, so it waits for one run only. Returns the entry written, or an empty Dictionary.
static func visited(libreta: LibretaKeeper, sign_node: Node) -> Dictionary:
	if libreta == null or not is_instance_valid(sign_node):
		return {}
	var cross := sign_node as AnimoPlace
	if cross == null or cross.visit_pool.is_empty():
		return {}
	var keeper := AnimoPlaces.of(libreta.session)
	if keeper == null or keeper.lines == null:
		return {}
	var book: Libreta = libreta.book()
	# la-tropa-entera: each cross of the run in words this player has not read, or read longest ago.
	var found: Array[DialogueLineData] = keeper.lines.pool(cross.visit_pool)
	var ids: Array[StringName] = []
	for each: DialogueLineData in found:
		ids.append(each.id)
	var from: int = book.run_seed + book.slot + keeper.index + maxi(keeper.crosses.find(cross), 0)
	var entry: Dictionary = libreta.note_fresh(cross.visit_key, ids, func(at: int) -> DialogueLineData: return found[at], from)
	if cross == keeper._own_cross and RunKind.brings(libreta.session) and libreta.perfil != null and libreta.perfil.has_cruz():
		libreta.perfil.clear_cruz()
	return entry


## The text of the line `line_id` of `pool`, or null.
func line_by_id(pool: StringName, line_id: StringName) -> DialogueLineData:
	if lines == null:
		return null
	for nth: int in lines.count(pool):
		var line := lines.line_for(pool, nth, 0)
		if line != null and line.id == line_id:
			return line
	return null


@rpc("authority", "call_remote", "reliable")
func receive_cross(at: Vector2, line_id: StringName, kind: int, fresh: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or kind < 0 or kind >= CrossKind.size():
		return
	_raise(at, line_id, kind as CrossKind, fresh)


@rpc("authority", "call_remote", "reliable")
func receive_rite(point_index: int, form: int) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID and (form == Form.FLOWER or form == Form.CROSS):
		apply_rite(point_index, form)


## Client: the deaths `peer_id`'s player carries, as the host has them (the HUD's ceiling and the
## rite's prompt read them).
@rpc("authority", "call_remote", "reliable")
func receive_luto(peer_id: int, marks: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or _session == null:
		return
	var player := _session.body(peer_id)
	if player == null:
		return
	player.meters.luto_marks = marks
	player.meters.morale_ceiling = Luto.ceiling(marks.size(), tuning)


@rpc("authority", "call_remote", "reliable")
func receive_line(pool: StringName) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID and (pool == LUTO_RITE or pool == MEMORIAL_RITE):
		write_line(pool)


# Host: the first completed hold at a rite point holds the rite for everyone standing in it.
func _on_rite(by: Node, point_index: int) -> void:
	if not is_inside_tree() or not multiplayer.is_server() or _session == null:
		return
	var holder := by as PlayerBody
	var point: RitePoint = points[point_index]
	if holder == null or not can_hold_rite(holder, point):
		return
	var form: Form = rite_form(holder, point)
	if form == Form.CROSS and not holder.inventory.remove_id(tuning.cross_item_id, tuning.cross_item_count):
		form = Form.FLOWER
	var tends: bool = point.memorial != null and not point.held
	var reach_px: float = tuning.attend_radius_tiles * AnimoAuras.TILE_PX
	for peer_id: int in _session.peer_ids():
		var other := _session.body(peer_id)
		if other == null or other.meters.dead or other.left_island:
			continue
		if other != holder and other.global_position.distance_to(point.global_position) > reach_px:
			continue
		var lifted: bool = Luto.lift(other.meters, index, tuning)
		if not lifted and not (other == holder and tends):
			continue
		other.meters.add(DataEnums.Meter.MORALE, tuning.rite_morale)
		if lifted:
			_tell_luto(peer_id)
		_tell_line(peer_id, LUTO_RITE if lifted else MEMORIAL_RITE)
	apply_rite(point_index, form)
	_rite_log.append(Vector2i(point_index, form))
	for peer: int in _peers_in_run():
		receive_rite.rpc_id(peer, point_index, form)
		sent_count += 1


# Host: `fallen` died for good. Everyone still alive carries it (and takes the survival tuning's
# blow for an ally's death); a cross stands where they fell, if that is land; a lone balsero's is
# kept in the profile for the next run.
func _on_died(fallen: PlayerBody) -> void:
	if not is_inside_tree() or not multiplayer.is_server() or _session == null or not is_instance_valid(fallen):
		return
	for peer_id: int in _session.peer_ids():
		var other := _session.body(peer_id)
		if other == null or other == fallen or other.meters.dead:
			continue
		other.meters.morale_event(SurvivalMeters.MoraleEvent.ALLY_DIED)
		Luto.weigh(other.meters, index, tuning)
		_tell_luto(peer_id)
	var epitaph := epitaph_for(_run_seed() + fallen.look_slot + index)
	if epitaph == null:
		return
	var cell: Vector2i = fell_cell(fallen)
	if cell != NO_CELL and crosses.size() < MAX_CROSSES:
		raise_cross(IslandLayout.cell_center(cell), epitaph.id, CrossKind.FALLEN)
	_remember(fallen, cell, epitaph.id)


## Host, la-tropa-entera: what one more cross says: of the ways there are the one this game has never written, else the one
## it wrote longest ago, so two friends lost on two cays do not get the same words; with no memory, by `from` and how many
## crosses stand here. Null with no lines.
func epitaph_for(from: int) -> DialogueLineData:
	if lines == null:
		return null
	return lines.line_for(EPITAPH, _session.way_of(EPITAPH_STEM, lines.count(EPITAPH), from + crosses.size()), 0)


## Host, el-que-vuelve: `count` of the dead come back with the party's landing, so the living put down as
## many of the deaths they carry from this island or the way out of it.
func friends_back(count: int) -> void:
	for peer_id: int in _session.peer_ids():
		var player := _session.body(peer_id)
		if player != null and not player.meters.dead and Luto.put_down(player.meters, count, index, tuning):
			_tell_luto(peer_id)


## The land cell `fallen` lies on, or NO_CELL at sea, in the water or off the island.
func fell_cell(fallen: PlayerBody) -> Vector2i:
	if fallen == null or fallen.left_island or fallen._departed():
		return NO_CELL
	var cell: Vector2i = fallen.cell()
	return cell if _is_land(cell) else NO_CELL


# Host, a run of exactly one player: the cross goes to this peer's profile (through the libreta's
# keeper, which holds it), with the island, the cell and the epitaph's id. It never holds a name.
func _remember(fallen: PlayerBody, cell: Vector2i, line_id: StringName) -> void:
	# que-viaje-es: only a normal run leaves one.
	if not RunKind.brings(_session):
		return
	if _session.peer_ids().size() != 1 or not _session.removed_names().is_empty():
		return
	if _session.body(multiplayer.get_unique_id()) != fallen:
		return
	var libreta := LibretaKeeper.of(_session)
	if libreta != null and libreta.perfil != null:
		libreta.perfil.keep_cruz(layout_id, index, cell, line_id)


# `fresh`: whoever it is for has fallen just now; one that a joiner is told of stands already.
func _raise(at: Vector2, line_id: StringName, kind: CrossKind, fresh: bool = true) -> AnimoPlace:
	if crosses.size() >= MAX_CROSSES:
		return null
	var pool: StringName = RITE_CROSS if kind == CrossKind.RITE else EPITAPH
	var text := line_by_id(pool, line_id)
	if text == null:
		text = lines.line_for(pool, 0, 0) if lines != null else null
	var cross := AnimoPlace.new()
	cross.name = CROSS_NAME % crosses.size()
	cross.position = at
	cross.look = tuning.cruz_look
	cross.priority = CROSS_PRIORITY
	cross.animo_aura_id = tuning.rite_aura_id if kind == CrossKind.RITE else tuning.cruz_aura_id
	cross.line_es = text.text_es if text != null else ""
	cross.line_en = text.text_en if text != null else ""
	cross.remembered = kind == CrossKind.REMEMBERED
	if kind != CrossKind.RITE:
		cross.visit_pool = CRUZ_BEFORE if cross.remembered else CRUZ_VISIT
		cross.visit_key = StringName("%s_%d_%d" % [cross.visit_pool, index, crosses.size()])
	add_child(cross)
	if kind == CrossKind.FALLEN:
		CrossRise.over(cross, _bodies(), fresh)
	crosses.append(cross)
	cross_raised.emit(cross)
	return cross


func _bodies() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if _session != null:
		for peer_id: int in _session.peer_ids():
			found.append(_session.body(peer_id))
	return found


func _stand_piece(piece: SetPieceData, rng: RandomNumberGenerator, layout: IslandLayoutData, shore: Vector2i) -> void:
	var stood: Vector2i = poi_cell(piece, _built)
	if stood != NO_CELL:
		var poi := GameState.content.get_entry(&"pois", piece.stands_at_poi_id) as PoiData
		stand(piece, IslandLayout.cell_center(stood))
		place.drawn_by_poi = true
		place.line_es = poi.description_es
		place.line_en = poi.description_en
		return
	var free: Array[Vector2i] = _free_cells(layout, auras.place_min_walk_tiles)
	if shore != NO_CELL:
		free = free.filter(func(cell: Vector2i) -> bool: return _apart(cell, shore) > auras.place_clear_tiles)
	if free.is_empty():
		return
	var cell: Vector2i = free[rng.randi_range(0, free.size() - 1)]
	# cada-cosa-a-mano: never on a heavy find or beside it (nobody could take hold of the engine under the
	# altar): the nearest free cell that is not.
	var finds: Array[Vector2i] = IslandLayout.with_round(HeavyLoads.laid_cells(_built, layout, index))
	# la-flecha-aparte: nor on the arrow post.
	finds.append(RumboKeeper.cell_near_site(_built))
	if finds.has(cell):
		var clear: Array[Vector2i] = free.filter(func(other: Vector2i) -> bool: return not finds.has(other))
		clear.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - cell).length_squared() < (b - cell).length_squared())
		if not clear.is_empty():
			cell = clear[0]
	stand(piece, IslandLayout.cell_center(cell))


## cada-cosa-a-mano: the cells the island's place, its rite points and its promise's candle are on (not the
## crosses, which come and go).
func cells_taken() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if place != null:
		cells.append(CreatureNav.cell_of(place.position))
	for point: RitePoint in points:
		cells.append(CreatureNav.cell_of(point.position))
	if promise_point != null:
		cells.append(CreatureNav.cell_of(promise_point.position))
	return cells


## cada-uno-en-su-lao: the cell of the POI `piece` is on `built` (`SetPieceData.stands_at_poi_id`), or
## NO_CELL when it stands on its own: no such POI here, or one under its other look (the raft the coast
## guard marked as rescued is no place of mourning).
static func poi_cell(piece: SetPieceData, built: IslandLayout) -> Vector2i:
	if piece == null or built == null or not built.poi_cells.has(piece.stands_at_poi_id):
		return NO_CELL
	var cell: Vector2i = built.poi_cells[piece.stands_at_poi_id]
	return NO_CELL if PoiLooks.decor_id(piece.stands_at_poi_id, cell) != piece.stands_at_poi_id else cell


# A free sand cell with water beside it, for the shore's rite point; NO_CELL when the island has none.
func _pick_shore(rng: RandomNumberGenerator, layout: IslandLayoutData) -> Vector2i:
	var by_water: Array[Vector2i] = []
	for cell: Vector2i in _free_cells(layout, 0):
		for step: Vector2i in SHORE_STEPS:
			if TerrainQuery.is_water(_built.terrain.terrain_at(cell + step)):
				by_water.append(cell)
				break
	if by_water.is_empty():
		return NO_CELL
	# la-flecha-aparte: never where the arrow post stands, which nobody who carries a death could turn then.
	return RumboKeeper.off_post(_built, by_water[rng.randi_range(0, by_water.size() - 1)], by_water)


# The sand cells a place may stand on, in reading order: clear of everything that stands on the
# island (the buried caches' own rule) and of the island's caches.
func _free_cells(layout: IslandLayoutData, min_walk_tiles: int) -> Array[Vector2i]:
	var rows := BuriedCacheTable.new()
	rows.min_walk_tiles = min_walk_tiles
	rows.clear_tiles = auras.place_clear_tiles
	var caches: Array[Vector2i] = BuriedCaches.pick_cells(_built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(layout, index))
	var free: Array[Vector2i] = []
	for cell: Vector2i in BuriedCaches.free_cells(_built, rows):
		var clear: bool = true
		for cache: Vector2i in caches:
			if _apart(cell, cache) <= auras.place_clear_tiles:
				clear = false
				break
		if clear:
			free.append(cell)
	return free


func _add_point(at: Vector2, memorial: AnimoPlace) -> RitePoint:
	var point := RitePoint.new()
	point.index = points.size()
	point.name = POINT_NAME % point.index
	point.position = at
	point.keeper = self
	point.memorial = memorial
	point.hold_time_s = tuning.rite_hold_s
	point.interacted.connect(_on_rite.bind(point.index))
	add_child(point)
	points.append(point)
	return point


func _watch(player: PlayerBody) -> void:
	if player == null:
		return
	var heard: Callable = _on_died.bind(player)
	if not player.meters.died.is_connected(heard):
		player.meters.died.connect(heard)


func _on_player_spawned(_peer_id: int, spawned: PlayerBody) -> void:
	_watch(spawned)


# Host: tells every client what `peer_id`'s player carries now.
func _tell_luto(peer_id: int) -> void:
	var player := _session.body(peer_id)
	if player == null:
		return
	for peer: int in _peers_in_run():
		receive_luto.rpc_id(peer, peer_id, player.meters.luto_marks)
		sent_count += 1


# Host: `peer_id` writes the line of `pool` in their own libreta.
func _tell_line(peer_id: int, pool: StringName) -> void:
	if peer_id == multiplayer.get_unique_id():
		write_line(pool)
	elif multiplayer.get_peers().has(peer_id):
		receive_line.rpc_id(peer_id, pool)
		sent_count += 1


# Host: a joiner or a rejoined player gets every cross, every rite held, the promise's lit candle and
# what each player carries, after the world state that loads its island.
func _send_all(peer: int) -> void:
	if not is_inside_tree() or not multiplayer.is_server() or not multiplayer.get_peers().has(peer):
		return
	for cross: Dictionary in _cross_log:
		receive_cross.rpc_id(peer, cross["at"], cross["line"], cross["kind"], false)
		sent_count += 1
	for rite: Vector2i in _rite_log:
		receive_rite.rpc_id(peer, rite.x, rite.y)
		sent_count += 1
	if promise_point != null and promise_point.lit:
		receive_promise_lit.rpc_id(peer)
		sent_count += 1
	for peer_id: int in _session.peer_ids():
		var player := _session.body(peer_id)
		if player != null and not player.meters.luto_marks.is_empty():
			receive_luto.rpc_id(peer, peer_id, player.meters.luto_marks)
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


func _run_seed() -> int:
	var value: Variant = _session.world_state.get("run_seed", 0) if _session != null else 0
	return value if value is int else 0


# A cell of the island a player can stand on: walkable ground, not water.
func _is_land(cell: Vector2i) -> bool:
	if _built == null:
		return false
	var ground: Variant = _built.terrain.cells.get(cell)
	return ground != null and IslandLayout.WALKABLE.has(ground) and ground != DataEnums.Terrain.SHALLOWS


# Chebyshev distance in tiles.
static func _apart(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))

extends GutTest
## el-domino with exactly 1 player, offline (no hosting, no port, no second peer), on a bare session and
## the shipped content, unless a test seats teammates: they are bodies added to the same session, as
## test_luto's are. The dominoes and their night as data; the set piece's roll and the box laid by the
## raft site once a run (island-generation "The dominoes night"); the deal's refusals in their order, who
## sits, the faster night, every waking ending the game for the whole table, a full game's dawn (Ánimo
## to its ceiling, the luto's kept, no night's energy), a short game and the crabs' feast
## (survival-meters "A night at the dominoes table"); the use that spends nothing and its day refusal
## (crafting-inventory "Dealing the dominoes"). The keepers are stepped by hand, and the rest's rate
## goes to a recorder, never the engine.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note
const DOMINOES: StringName = &"dominoes"
const PIECE: StringName = &"dominoes_night"
const FLAG: StringName = &"set_piece:dominoes_night:laid"
const FISH: StringName = &"fish_raw"
const ROPE: StringName = &"rope"
const DRIFTWOOD: StringName = &"driftwood"
const JABA: StringName = &"jaba_amarrada"
const OPEN_JABA: StringName = &"jaba_abierta"
const STEP_S: float = 0.5
const TILE: float = 16.0
## The camp: where the dealer stands; the fire is a tile east of it.
const CAMP: Vector2i = Vector2i(10, 10)
const WATER: Vector2i = Vector2i(30, 10)
## 22:00 and 03:00 on the one clock (06:00 at 0 s, 30 s an hour; the night runs 420 to 720 s).
const TEN_PM_S: float = 480.0
const THREE_AM_S: float = 630.0
const RUN_SEED: int = 7
const MATE: int = 2

var tuning: DominoTuning = DominoTuning.standard()
var rest_tuning: RestTuning = RestTuning.standard()
var words: HudText = HudText.load_default()
var session: CoopSession
var keeper: RestKeeper
var night: DominoNight
var body: PlayerBody
var fade: ScreenFade
var fire: Node2D
var rates: Array[float] = []
var threat: bool = false
## Each `table_ended` heard: [peers, full].
var ended: Array[Array] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	SetPieceSites.hold_off()
	rates.clear()
	ended.clear()
	threat = false
	var ground := GridTerrain.new()
	ground.set_cell(WATER, DataEnums.Terrain.SHALLOWS)
	var holder := Node.new()
	add_child_autofree(holder)
	fade = FADE_SCENE.instantiate() as ScreenFade
	holder.add_child(fade)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	_hold(body)
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.threat_source = func() -> bool: return threat
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [])
	keeper.table_ended.connect(func(peers: Array[int], full: bool) -> void: ended.append([peers, full]))
	night = DominoNight.furnish(session)
	night.set_physics_process(false)
	_stand(body, CAMP)
	fire = _fire_at(CAMP + Vector2i(1, 0))
	_clock(P.NIGHT, TEN_PM_S)
	keeper.step(STEP_S)


func after_each() -> void:
	Engine.time_scale = 1.0
	SetPieceSites.hold_off()
	WeatherManager.stop()
	NetManager.leave()


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s
	session.climate.midday = time_s >= DayClock.MIDDAY_START_S and time_s < DayClock.MIDDAY_END_S


static func _hold(player: PlayerBody) -> void:
	player.player_input.enabled = false
	player.set_physics_process(false)


func _stand(player: PlayerBody, cell: Vector2i) -> void:
	player.global_position = session.to_global(IslandLayout.cell_center(cell))


func _fire_at(cell: Vector2i) -> Node2D:
	var lit := Node2D.new()
	session.add_child(lit)
	lit.global_position = session.to_global(IslandLayout.cell_center(cell))
	lit.add_to_group(PlayerBody.FIRE_GROUP)
	return lit


# Teammate `peer`'s body, added to the session, still on `cell`.
func _mate(peer: int, cell: Vector2i) -> PlayerBody:
	session._add_player(peer)
	var mate := session.body(peer)
	_hold(mate)
	_stand(mate, cell)
	return mate


# The lone player deals with teammate MATE a tile away: the two of them at the table.
func _table_of_two() -> PlayerBody:
	var mate := _mate(MATE, CAMP + Vector2i(0, 1))
	assert_eq(night.deal(1), N.TABLE_SAT, "the two of them sit")
	return mate


# The keepers `seconds` on, the night's clock turning with them.
func _play(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		session.climate.time_of_day_s = fposmod(session.climate.time_of_day_s + STEP_S, DayClock.DAY_S)
		keeper.step(STEP_S)
		night.step()


# Dawn: 06:00, one step of the keepers.
func _dawn() -> void:
	_clock(P.DAWN, 0.0)
	keeper.step(STEP_S)
	night.step()


func _lay(item_id: StringName, count: int, cell: Vector2i) -> WorldItem:
	return session.spawn_pickup(item_id, count, IslandLayout.cell_center(cell))


func _lying(item_id: StringName) -> int:
	var found: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and item.count > 0 and not item.is_queued_for_deletion():
			found += 1
	return found


func _slot_of(player: PlayerBody, id: StringName) -> int:
	for index: int in player.inventory.slots.size():
		if player.inventory.slots[index].item_id == id:
			return index
	return -1


func _stack(id: StringName, count: int) -> InventorySlot:
	var stack := InventorySlot.new()
	stack.item_id = id
	stack.count = count
	return stack


# An open jaba on `cell` with `stacks` on it.
func _open_jaba(cell: Vector2i, stacks: Array[InventorySlot]) -> JabaAbierta:
	var open := JabaAbierta.new()
	session.add_child(open)
	open.set_meta(SitePlacer.RECIPE_META, OPEN_JABA)
	open.global_position = session.to_global(IslandLayout.cell_center(cell))
	open.contents = stacks
	open.count = stacks.size()
	return open


# --- the dominoes and their night as data -----------------------------------------------------------

func test_the_dominoes_are_data() -> void:
	var item := GameState.content.get_entry(&"items", DOMINOES) as ItemData
	assert_not_null(item, "items/dominoes.tres")
	if item == null:
		return
	assert_eq(item.category, ItemData.Category.ODDITY)
	assert_almost_eq(item.weight, 1.0, 0.0001)
	assert_eq(item.spawn_weight, 0.0, "only its set piece lays it")
	assert_not_null(item.sprite, "its icon")
	assert_eq(item.uses.size(), 1)
	if item.uses.size() != 1:
		return
	var deal: ItemUseData = item.uses[0]
	assert_eq(deal.action, ItemUseData.UseAction.DEAL)
	assert_true(ItemUser.deals(deal))
	assert_almost_eq(deal.time_s, 2.0, 0.0001, "a 2 s hold")
	assert_false(deal.spends_use, "never spent")
	assert_true(deal.effects.is_empty(), "no effects of its own: the island's game does the rest")
	var kinds: Array[int] = []
	for condition: ConditionData in deal.conditions:
		kinds.append(condition.kind)
		if condition.kind == ConditionData.Kind.DAY_PHASE_IS:
			assert_eq(condition.phase, P.NIGHT, "at night")
		if condition.kind == ConditionData.Kind.LIT_FIRE_NEARBY:
			assert_almost_eq(condition.radius_tiles, 2.0, 0.0001, "by a lit fire")
			assert_false(condition.negate)
	assert_eq(kinds, [ConditionData.Kind.DAY_PHASE_IS, ConditionData.Kind.LIT_FIRE_NEARBY] as Array[int])
	assert_eq(words.use_verb(ItemUseData.UseAction.DEAL, "es"), "Jugar")
	assert_eq(words.use_verb(ItemUseData.UseAction.DEAL, "en"), "Play")
	assert_eq(words.refusal(&"dominoes_day", "es"), "El dominó es pa' la noche, al lado de la candela.")


func test_the_set_piece_and_the_tuning_are_data() -> void:
	var piece := DominoNight.piece()
	assert_not_null(piece, "set_pieces/dominoes_night.tres")
	if piece == null:
		return
	assert_eq(piece.id, PIECE)
	assert_eq(piece.min_island, 2)
	assert_almost_eq(piece.chance, 0.2, 0.0001)
	assert_true(piece.once_per_run)
	assert_eq(piece.placement, DataEnums.Placement.ANY_LAND)
	assert_true(piece.chain_families.is_empty() and piece.chain_ids.is_empty() and piece.distance_bands.is_empty(), "any island")
	assert_eq(piece.contents.size(), 1)
	if piece.contents.size() == 1:
		assert_eq(piece.contents[0].ref_id, DOMINOES, "its box")
	assert_false(piece.name_es.is_empty() or piece.name_en.is_empty() or piece.description_es.is_empty() or piece.description_en.is_empty())
	assert_eq(tuning.piece_id, PIECE)
	assert_eq(tuning.item_id, DOMINOES)
	assert_eq(tuning.flag, FLAG)
	assert_eq(tuning.flag, SetPieceSites.flag_of(PIECE, &"laid"), "a set piece's flag")
	assert_eq(tuning.camp_steps, Vector2i(2, 4))
	assert_almost_eq(tuning.table_tiles, 3.0, 0.0001)
	assert_eq(tuning.seats, 4)
	assert_almost_eq(tuning.companion_stray_tiles, 5.0, 0.0001)
	assert_almost_eq(tuning.feast_tiles, 12.0, 0.0001)
	assert_eq(rest_tuning.table_mark.get_size(), Vector2(7.0, 11.0), "a tile, drawn and not written")


func test_the_tables_state_and_its_lines() -> void:
	assert_eq(PlayerBody.REST_TABLE, S.DOMINO as int, "the body names the keeper's DOMINO by value")
	for key: StringName in [&"rest_table", &"rest_table_count", &"rest_table_get_up", DominoNight.FEAST_LINE, DominoNight.NO_FEAST_LINE]:
		var pair: PackedStringArray = words.lines.get(key, PackedStringArray())
		assert_eq(pair.size(), 2, String(key))
		if pair.size() == 2:
			assert_false(pair[0].is_empty() or pair[1].is_empty(), String(key))
	assert_eq(keeper.note_text(N.TABLE_SAT), "¡A lavar las fichas! La noche es de dominó.")
	assert_eq(keeper.note_text(N.TABLE_NOBODY), "Pa' jugar dominó hace falta con quién. A solas no se juega.")
	assert_eq(keeper.note_text(N.TABLE_BROKEN), "Alguien se paró de la mesa. Se acabó la partida.")
	assert_eq(keeper.note_text(N.TABLE_DARK), "Se apagó la candela y ya no se ven las fichas. Se acabó la partida.")
	assert_eq(keeper.note_text(N.TABLE_SHORT), "Amaneció con la partida a medias.")
	assert_eq(words.line(&"rest_table_count") % [2, 3], "2 de 3 jugando o durmiendo")


# --- the set piece's roll and the box ------------------------------------------------------------------

func test_the_piece_stands_one_stay_in_five_from_island_2_and_never_on_the_last() -> void:
	SetPieceSites.unpin_all()
	var piece := DominoNight.piece()
	if piece == null:
		fail_test("no set piece")
		return
	var held: int = 0
	var first: int = 0
	var last: int = 0
	for run_seed: int in range(1, 2001):
		if DominoNight.stands(piece, run_seed, 3, false):
			held += 1
		if DominoNight.stands(piece, run_seed, 1, false):
			first += 1
		if DominoNight.stands(piece, run_seed, 6, true):
			last += 1
	assert_between(held, 340, 460, "17 to 23 in 100 of 2,000 seeds at island 3: %d" % held)
	assert_eq(first, 0, "never on the first island")
	assert_eq(last, 0, "never on the last island")
	for index: int in range(2, 6):
		assert_false(DominoNight.stands(piece, 0, index, false), "never at run seed 0 (island %d)" % index)


func test_solo_the_box_lies_at_camp_once_a_run() -> void:
	var built := IslandLayout.build(COAST_CAY)
	session.world_state["run_seed"] = RUN_SEED
	SetPieceSites.pin(PIECE, true)
	var cells: Array[Vector2i] = DominoNight.camp_cells(built, built.raft_site, tuning.camp_steps)
	assert_false(cells.is_empty(), "open land 2 to 4 steps from the coast cay's raft site")
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.raft_site)
	for cell: Vector2i in cells:
		if walk.get(cell, -1) < 2 or walk.get(cell, -1) > 4 or not IslandLayout.LAND.has(built.terrain.terrain_at(cell)) or built.palms.has(cell) or built.terrain.is_roofed(cell):
			fail_test("%s is no camp cell" % cell)
			return
	var box := DominoNight.lay_box(session, built, 2, false, false)
	assert_not_null(box, "the box is laid")
	if box == null:
		return
	assert_eq(box.item_id, DOMINOES)
	assert_eq(box.count, 1)
	var at := Vector2i((box.position / TILE).floor())
	assert_true(cells.has(at), "on one of the camp's cells: %s" % at)
	assert_true(session.run_record.has_flag(FLAG), "the run's flag")
	assert_null(DominoNight.lay_box(session, built, 3, false, false), "once a run: a later island lays none")
	assert_eq(_lying(DOMINOES), 1)
	# The same run and island, the flag gone: the same cell, on dice of its own.
	box.queue_free()
	await wait_process_frames(1)
	session.run_record = RunRecord.new()
	var again := DominoNight.lay_box(session, built, 2, false, false)
	assert_not_null(again)
	if again != null:
		assert_eq(Vector2i((again.position / TILE).floor()), at, "the same cell")


func test_the_box_lies_on_no_other_pick_up() -> void:
	var built := IslandLayout.build(COAST_CAY)
	session.world_state["run_seed"] = RUN_SEED
	SetPieceSites.pin(PIECE, true)
	var cells: Array[Vector2i] = DominoNight.camp_cells(built, built.raft_site, tuning.camp_steps)
	if cells.size() < 2:
		fail_test("too few camp cells")
		return
	var free: Vector2i = cells[cells.size() / 2]
	for cell: Vector2i in cells:
		if cell != free:
			_lay(DRIFTWOOD, 1, cell)
	var box := DominoNight.lay_box(session, built, 2, false, false)
	assert_not_null(box)
	if box != null:
		assert_eq(Vector2i((box.position / TILE).floor()), free, "the one cell with nothing on it")
	# Every cell taken: no box and no flag.
	box.queue_free()
	_lay(DRIFTWOOD, 1, free)
	session.run_record = RunRecord.new()
	assert_null(DominoNight.lay_box(session, built, 2, false, false), "nowhere to lie")
	assert_false(session.run_record.has_flag(FLAG), "and no flag")


func test_no_box_on_the_last_island_off_the_graph_unrolled_or_at_seed_0() -> void:
	var built := IslandLayout.build(COAST_CAY)
	session.world_state["run_seed"] = RUN_SEED
	SetPieceSites.pin(PIECE, true)
	assert_null(DominoNight.lay_box(session, built, 6, true, false), "the last island")
	assert_null(DominoNight.lay_box(session, built, 3, false, true), "the secret cay")
	SetPieceSites.pin(PIECE, false)
	assert_null(DominoNight.lay_box(session, built, 3, false, false), "the roll did not hold")
	SetPieceSites.unpin_all()
	session.world_state["run_seed"] = 0
	assert_null(DominoNight.lay_box(session, built, 3, false, false), "run seed 0: the islands as drawn")
	assert_eq(_lying(DOMINOES), 0)
	assert_false(session.run_record.has_flag(FLAG))


func test_every_island_type_has_a_camp_for_the_box() -> void:
	var catalog: ContentCatalog = GameState.content
	for chain_id: StringName in [&"reef_traps", &"mangrove_maze", &"rock_colony", &"lighthouse_caridad", &"storm_family", &"wreck_freighter"]:
		if not catalog.has_entry(&"chains", chain_id):
			continue
		var chain := catalog.get_entry(&"chains", chain_id) as ChainData
		for run_seed: int in [3, 11]:
			var island: GeneratedIsland = IslandGenerator.generate(run_seed, 3, chain, catalog)
			assert_not_null(island, "%s seed %d" % [chain_id, run_seed])
			if island == null:
				continue
			var cells: Array[Vector2i] = DominoNight.camp_cells(island.built, island.built.raft_site, tuning.camp_steps)
			assert_false(cells.is_empty(), "%s seed %d: open land by the raft site" % [chain_id, run_seed])


# --- the deal --------------------------------------------------------------------------------------------

func test_solo_nobody_to_play_with() -> void:
	assert_eq(night.deal(1), N.TABLE_NOBODY)
	assert_eq(keeper.last_note, N.TABLE_NOBODY)
	assert_eq(keeper.state_of(1), S.AWAKE, "on their feet")
	assert_eq(ended.size(), 0)


func test_the_refusals_come_in_their_order() -> void:
	var mate := _mate(MATE, CAMP + Vector2i(0, 1))
	_mate(3, CAMP + Vector2i(0, 2))
	assert_eq(keeper.sit_at_table([MATE, 3] as Array[int]), [MATE, 3] as Array[int])
	_stand(body, WATER)
	threat = true
	body.meters.thirst = 0.0
	assert_eq(night.deal(1), N.TABLE_BUSY, "a game already at the table comes first")
	keeper.break_table(N.NONE)
	assert_eq(night.deal(1), N.TABLE_WET, "then the water")
	_stand(body, CAMP)
	assert_eq(night.deal(1), N.TABLE_THREAT, "then a threat")
	threat = false
	assert_eq(night.deal(1), N.TABLE_THIRST, "then the thirst")
	body.meters.thirst = 50.0
	mate.global_position += Vector2(10.0, 0.0) * TILE
	session.body(3).global_position += Vector2(10.0, 0.0) * TILE
	assert_eq(night.deal(1), N.TABLE_NOBODY, "then nobody near")
	assert_eq(keeper.last_note, N.TABLE_NOBODY)
	assert_eq(keeper.state_of(1), S.AWAKE)
	# Asleep, the dealer is told nothing and nothing happens.
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.last_note = N.NONE
	assert_eq(night.deal(1), N.NONE)
	assert_eq(keeper.last_note, N.NONE, "nothing told")
	assert_eq(keeper.state_of(1), S.SLEEP, "they sleep on")


func test_who_sits() -> void:
	var near := _mate(MATE, CAMP + Vector2i(2, 0))
	var nearer := _mate(3, CAMP + Vector2i(0, 1))
	var far := _mate(4, CAMP + Vector2i(4, 0))
	assert_eq(night.partners(1), [3, MATE] as Array[int], "within 3 tiles, nearest first")
	near.intent.direction = Vector2.RIGHT
	assert_eq(night.partners(1), [3] as Array[int], "one walking does not sit")
	near.intent.direction = Vector2.ZERO
	near.intent.run = true
	assert_eq(night.partners(1), [3] as Array[int], "nor one running")
	near.intent.run = false
	nearer.meters.thirst = 0.0
	assert_eq(night.partners(1), [MATE] as Array[int], "nor one with no thirst left")
	nearer.meters.thirst = 50.0
	session.terrain.set_cell(CAMP + Vector2i(2, 0), DataEnums.Terrain.SHALLOWS)
	assert_eq(night.partners(1), [3] as Array[int], "nor one in the water")
	session.terrain.set_cell(CAMP + Vector2i(2, 0), DataEnums.Terrain.BEACH)
	assert_eq(keeper.rest_for(3), N.NONE, "a teammate lies down by the fire")
	assert_eq(keeper.state_of(3), S.SLEEP)
	assert_eq(night.partners(1), [MATE] as Array[int], "a sleeper is not woken to play")
	far.global_position = near.global_position
	assert_eq(night.deal(1), N.TABLE_SAT)
	assert_eq(keeper.table_peers(), [1, MATE, 4] as Array[int], "the dealer and the two awake beside them")
	assert_eq(keeper.state_of(3), S.SLEEP, "the sleeper sleeps on")
	assert_eq(body.rest_state, S.DOMINO as int)
	assert_eq(near.rest_state, S.DOMINO as int)
	assert_eq(keeper.last_note, N.TABLE_SAT, "the dealer reads it")
	assert_eq(night.deal_px, body.global_position, "dealt where the dealer stands")
	assert_true(night.companion_id.is_empty(), "players sit: no companion")


func test_the_table_counts_as_asleep_for_the_pace() -> void:
	var mate := _mate(MATE, CAMP + Vector2i(0, 1))
	var third := _mate(3, CAMP + Vector2i(0, 3))
	third.intent.direction = Vector2.UP
	assert_eq(night.deal(1), N.TABLE_SAT)
	assert_eq(keeper.table_peers(), [1, MATE] as Array[int])
	_play(1.0)
	assert_eq(rates, [] as Array[float], "one of three awake: the night keeps its pace")
	assert_eq(keeper.table_count_text(), "2 de 3 jugando o durmiendo")
	third.intent.direction = Vector2.ZERO
	assert_eq(keeper.rest_for(3), N.NONE, "the third lies down")
	_play(1.0)
	assert_eq(rates, [rest_tuning.table_rate] as Array[float], "two at the table and one asleep: the table's own night, slow enough to watch")
	assert_true(keeper.all_asleep())
	assert_eq(keeper.table_count_text(), "3 de 3 jugando o durmiendo")
	assert_almost_eq(keeper.played_s(1), 2.0, 0.001, "the table's seconds")
	assert_almost_eq(keeper.slept_s(1), 0.0, 0.001, "and none of them sleep")
	assert_almost_eq(keeper.slept_s(MATE), 0.0, 0.001)
	assert_eq(mate.rest_state, S.DOMINO as int)


func test_the_marks_over_the_table() -> void:
	var mate := _table_of_two()
	var mark := body.get_node_or_null(NodePath(RestKeeper.MARK_NAME)) as Label
	assert_not_null(mark, "a mark over the dealer")
	assert_true(RestKeeper.shows_tile(body), "the table's own: a tile")
	assert_true(RestKeeper.shows_tile(mate))
	if mark != null:
		assert_eq(mark.text, "", "and no letters")
		var tile := mark.get_node(NodePath(RestKeeper.TILE_NAME)) as Sprite2D
		var over := Rect2(tile.global_position - body.global_position, tile.texture.get_size())
		assert_almost_eq(over.get_center().x, 0.0, 0.5, "over the head")
		assert_lt(over.end.y, (body.get_node(NodePath(NameTag.LOOK_NAME)) as BodyLook).head_anchor_y(), "and clear of the hair")
		assert_eq(over.position, over.position.round(), "in whole pixels")
	keeper.break_table(N.NONE)
	assert_null(body.get_node_or_null(NodePath(RestKeeper.MARK_NAME)), "gone with the table")
	assert_eq(keeper.rest_for(1), N.NONE)
	mark = body.get_node_or_null(NodePath(RestKeeper.MARK_NAME)) as Label
	assert_not_null(mark)
	if mark != null:
		assert_eq(mark.text, rest_tuning.mark_text, "a sleeper's own")
	assert_false(RestKeeper.shows_tile(body), "with no tile in it")


func test_the_table_on_the_dealers_screen_keeps_the_island_in_sight() -> void:
	_table_of_two()
	keeper._draw_local(0.1)
	assert_false(fade.is_busy() or fade.is_opaque(), "the eyes stay open")
	assert_eq(keeper.overlay.title_shown(), "Jugando dominó…")
	assert_eq(keeper.overlay.count_shown(), "2 de 2 jugando o durmiendo")
	assert_eq(keeper.overlay.line_shown(), "¡A lavar las fichas! La noche es de dominó.", "the sitting line shows under them")
	keeper.break_table(N.TABLE_BROKEN)
	keeper._draw_local(0.1)
	assert_false(keeper.overlay.resting_shown(), "up: the lines go")
	assert_eq(keeper.overlay.line_shown(), "Alguien se paró de la mesa. Se acabó la partida.")


# --- nobody leaves mid-game ---------------------------------------------------------------------------

func _assert_broken(note: RestKeeper.Note, why: String) -> void:
	assert_eq(keeper.table_peers(), [] as Array[int], why + ": nobody at the table")
	assert_eq(keeper.state_of(1), S.AWAKE, why)
	assert_eq(keeper.state_of(MATE), S.AWAKE, why + ": the other gets up too")
	assert_eq(keeper.last_note, note, why)
	assert_eq(body.rest_state, S.AWAKE as int, why)
	assert_eq(ended.size(), 1, why + ": the game ended once")
	if ended.size() == 1:
		assert_eq(ended[0][0], [1, MATE] as Array[int], why)
		assert_false(ended[0][1], why + ": not a full game")
	assert_true(night.deal_px == DominoNight.NO_POINT, why + ": no game dealt")


func test_a_teammate_walking_off_ends_the_game_for_both() -> void:
	var mate := _table_of_two()
	_play(5.0)
	assert_eq(rates, [rest_tuning.table_rate] as Array[float], "the two of them: the faster night")
	mate.intent.direction = Vector2.LEFT
	_play(STEP_S)
	_assert_broken(N.TABLE_BROKEN, "walked off")
	assert_eq(rates.back(), 1.0, "the night's own pace again")


func test_the_dealers_press_ends_the_game_for_both() -> void:
	_table_of_two()
	keeper.request_wake()
	_assert_broken(N.TABLE_BROKEN, "a press")


func test_a_hit_ends_the_game_for_both() -> void:
	var mate := _table_of_two()
	_play(1.0)
	mate.meters.health -= 10.0
	_play(STEP_S)
	_assert_broken(N.TABLE_BROKEN, "a hit")


func test_an_empty_thirst_ends_the_game_for_both() -> void:
	var mate := _table_of_two()
	_play(1.0)
	mate.meters.thirst = 0.0
	_play(STEP_S)
	_assert_broken(N.TABLE_BROKEN, "thirst")


func test_the_fire_going_out_ends_the_game() -> void:
	_table_of_two()
	_play(1.0)
	fire.remove_from_group(PlayerBody.FIRE_GROUP)
	_play(STEP_S)
	_assert_broken(N.TABLE_DARK, "the fire")


func test_a_threat_ends_the_game() -> void:
	_table_of_two()
	_play(1.0)
	threat = true
	_play(STEP_S)
	_assert_broken(N.WOKE_THREAT, "a threat")


func test_a_broken_game_gives_nothing_at_dawn() -> void:
	var mate := _table_of_two()
	_lay(FISH, 1, CAMP + Vector2i(6, 0))
	body.meters.morale = 40.0
	mate.meters.morale = 40.0
	_play(100.0)
	mate.intent.direction = Vector2.LEFT
	_play(STEP_S)
	mate.intent.direction = Vector2.ZERO
	_play(60.0)
	_dawn()
	assert_eq(body.meters.morale, 40.0, "no Ánimo")
	assert_eq(mate.meters.morale, 40.0)
	assert_eq(_lying(FISH), 1, "the crabs took nothing")
	assert_eq(night.eaten, -1, "no feast")
	assert_eq(night.said, [] as Array[StringName], "and no line of it")


# --- dawn ------------------------------------------------------------------------------------------------

func test_a_full_game_lifts_animo_to_its_ceiling_and_gives_no_sleep() -> void:
	var mate := _table_of_two()
	body.meters.morale = 40.0
	body.meters.energy = 30.0
	mate.meters.morale = 55.0
	mate.meters.energy = 30.0
	_play(rest_tuning.full_night_s + 5.0)
	assert_eq(keeper.table_peers(), [1, MATE] as Array[int], "still at the table")
	_dawn()
	assert_eq(keeper.table_peers(), [] as Array[int], "dawn ends the game")
	assert_eq(keeper.last_note, N.TABLE_PLAYED)
	assert_eq(body.meters.morale, body.meters.morale_ceiling, "Ánimo to its ceiling")
	assert_eq(body.meters.morale, 100.0)
	assert_eq(mate.meters.morale, 100.0, "everyone at the table")
	assert_eq(body.meters.energy, 30.0, "no night's energy")
	assert_eq(mate.meters.energy, 30.0)
	assert_eq(ended.size(), 1)
	if ended.size() == 1:
		assert_true(ended[0][1], "a full game")
	assert_true(session.run_record.has_flag(RunRecord.DOMINOES_FLAG), "lo-vivido-cuenta: the run remembers it")
	assert_eq(rates.back(), 1.0, "the day's own pace")


func test_the_luto_keeps_its_ceiling() -> void:
	var mate := _table_of_two()
	body.meters.morale_ceiling = 70.0
	body.meters.morale = 30.0
	_play(rest_tuning.full_night_s + 5.0)
	_dawn()
	assert_eq(body.meters.morale, 70.0, "the luto's ceiling, not past it")
	assert_eq(mate.meters.morale, 100.0)


func test_no_sleep_for_the_table_even_after_sleeping() -> void:
	var mate := _mate(MATE, CAMP + Vector2i(0, 1))
	assert_eq(keeper.rest_for(1), N.NONE, "the lone player sleeps first")
	_play(rest_tuning.full_night_s)
	assert_almost_eq(keeper.slept_s(1), rest_tuning.full_night_s, 0.01, "a full night's sleep")
	keeper.request_wake()
	assert_eq(keeper.state_of(1), S.AWAKE)
	body.meters.energy = 30.0
	assert_eq(night.deal(1), N.TABLE_SAT)
	_play(rest_tuning.full_night_s)
	_dawn()
	assert_eq(body.meters.morale, body.meters.morale_ceiling, "the table's Ánimo")
	assert_eq(body.meters.energy, 30.0, "and nobody rests at a table")
	assert_eq(keeper.last_note, N.TABLE_PLAYED, "the table's line, not the rested one")
	assert_eq(mate.meters.morale, 100.0)


func test_a_short_game_gives_nothing() -> void:
	var mate := _mate(MATE, CAMP + Vector2i(0, 1))
	_clock(P.NIGHT, THREE_AM_S)
	_lay(FISH, 1, CAMP + Vector2i(6, 0))
	body.meters.morale = 40.0
	assert_eq(night.deal(1), N.TABLE_SAT)
	_play(DayClock.DAY_S - THREE_AM_S - STEP_S)
	_dawn()
	assert_eq(keeper.table_peers(), [] as Array[int])
	assert_eq(keeper.last_note, N.TABLE_SHORT)
	assert_eq(body.meters.morale, 40.0, "no Ánimo")
	assert_eq(mate.rest_state, S.AWAKE as int)
	assert_eq(_lying(FISH), 1, "the crabs took nothing")
	assert_eq(night.said, [] as Array[StringName])
	assert_eq(ended.size(), 1)
	if ended.size() == 1:
		assert_false(ended[0][1], "not a full game")
	assert_false(session.run_record.has_flag(RunRecord.DOMINOES_FLAG))


# --- the crabs' feast -------------------------------------------------------------------------------------

func test_after_a_full_game_the_crabs_eat_what_was_left_out() -> void:
	_mate(MATE, CAMP + Vector2i(0, 1))
	_lay(FISH, 1, CAMP + Vector2i(6, 0))
	_lay(FISH, 2, CAMP + Vector2i(13, 0))
	_lay(DRIFTWOOD, 1, CAMP + Vector2i(2, 0))
	_lay(JABA, 1, CAMP + Vector2i(3, 0))
	var near_jaba := _open_jaba(CAMP + Vector2i(0, 4), [_stack(FISH, 1), _stack(ROPE, 1)] as Array[InventorySlot])
	var far_jaba := _open_jaba(CAMP + Vector2i(0, 14), [_stack(FISH, 1)] as Array[InventorySlot])
	body.inventory.add(FISH, 2)
	assert_eq(night.deal(1), N.TABLE_SAT)
	_play(rest_tuning.full_night_s + 5.0)
	_dawn()
	await wait_process_frames(1)
	assert_eq(night.eaten, 2, "the loose fish and the fish on the open jaba")
	assert_eq(_lying(FISH), 1, "the fish 13 tiles off is left")
	assert_eq(_lying(DRIFTWOOD), 1, "what is not food is left")
	assert_eq(_lying(JABA), 1, "a sealed jaba is left")
	assert_eq(near_jaba.count, 1)
	assert_eq(near_jaba.contents.size(), 1)
	if near_jaba.contents.size() == 1:
		assert_eq(near_jaba.contents[0].item_id, ROPE, "the rope stays on it")
	assert_eq(far_jaba.count, 1, "an open jaba 14 tiles off is left")
	assert_eq(body.inventory.count_id(FISH), 2, "nothing anyone carries")
	assert_eq(night.said, [DominoNight.FEAST_LINE] as Array[StringName], "the player reads the crabs' line")


func test_after_a_full_game_with_nothing_left_out_the_crabs_find_nothing() -> void:
	_table_of_two()
	_play(rest_tuning.full_night_s + 5.0)
	_dawn()
	assert_eq(night.eaten, 0)
	assert_eq(night.said, [DominoNight.NO_FEAST_LINE] as Array[StringName])
	assert_eq(words.line(DominoNight.NO_FEAST_LINE), "Los cangrejos rondaron la mesa to' la noche, pero no encontraron na' destapao.")


# --- the use ----------------------------------------------------------------------------------------------

func test_solo_the_use_spends_nothing_and_seats_the_table() -> void:
	_mate(MATE, CAMP + Vector2i(0, 1))
	body.inventory.add(DOMINOES, 1)
	var slot: int = _slot_of(body, DOMINOES)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK, "at night, by the fire")
	assert_true(ItemUser.use(body, slot, 0))
	assert_eq(keeper.table_peers(), [1, MATE] as Array[int], "the island's game seated them")
	assert_eq(body.inventory.count_id(DOMINOES), 1, "the box is still in the bag")


func test_solo_by_day_or_away_from_the_fire_the_use_is_refused() -> void:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	body.inventory.add(DOMINOES, 1)
	var slot: int = _slot_of(body, DOMINOES)
	_clock(P.DAY, 200.0)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "by day")
	assert_eq(hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), "El dominó es pa' la noche, al lado de la candela.")
	_clock(P.NIGHT, TEN_PM_S)
	_stand(body, CAMP + Vector2i(-4, 0))
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "4 tiles from the fire")
	assert_eq(hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), hud.strip.text.refusal(&"need_fire", Habla.locale), "the fire's own line")
	assert_false(ItemUser.use(body, slot, 0))
	assert_eq(keeper.state_of(1), S.AWAKE)

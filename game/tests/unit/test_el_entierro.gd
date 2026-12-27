extends GutTest
## el-entierro with exactly 1 player, offline (no hosting, no port, no second peer), on a bare session
## over the coast cay as drawn and the shipped content, unless a test brings teammates: bodies added to
## the same session, as test_luto's are. The funeral as data; where a washed-up body lies and where a
## grave is dug ashore (island-generation "The funeral"); the dig by hand and with the shovel, the work
## kept, the burial and who it lifts, the cross (survival-meters "Burying a companion"); the gulls, by
## day only, and sailing away, once a body (survival-meters "Leaving a companion unburied"); the GUT
## hook. The keeper is stepped by hand; graves are placed by hand (the companions' deaths that place
## them are test_el_entierro_solo's).

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const P := DataEnums.DayPhase
const L := Entierro.Line
const T := DataEnums.Terrain
const MARISOL: StringName = &"marisol"
const PAPO: StringName = &"papo"
const PIECE: StringName = &"the_funeral"
const SHOVEL: StringName = &"shovel_oar"
const TILE: float = 16.0
const INDEX: int = 2
const RUN_SEED: int = 7
## 10:00, 12:59 and 13:00 on the one clock (06:00 at 0 s, 30 s an hour).
const TEN_AM_S: float = 120.0
const MATE: int = 2
const OTHER: int = 3

var tuning: EntierroTuning = EntierroTuning.standard()
var words: HudText = HudText.load_default()
var session: CoopSession
var built: IslandLayout
var keeper: Entierro
var body: PlayerBody
var shore: Vector2i


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	SetPieceSites.hold_off()
	built = IslandLayout.build(COAST_CAY)
	var holder := Node.new()
	add_child_autofree(holder)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = built.terrain
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	session.world_state["run_seed"] = RUN_SEED
	body = session.body(1)
	_hold(body)
	AnimoPlaces.furnish(session, built, COAST_CAY, INDEX)
	keeper = Entierro.furnish(session, built, INDEX)
	keeper.set_physics_process(false)
	_clock(1, P.DAY, TEN_AM_S)
	shore = Entierro.shore_cell(built, RUN_SEED, INDEX, MARISOL)
	_stand(body, shore)


func after_each() -> void:
	SetPieceSites.hold_off()
	WeatherManager.stop()
	NetManager.leave()


func _clock(day: int, phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.day = day
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s


static func _hold(player: PlayerBody) -> void:
	player.player_input.enabled = false
	player.set_physics_process(false)


func _stand(player: PlayerBody, cell: Vector2i) -> void:
	player.global_position = session.to_global(IslandLayout.cell_center(cell))


# Teammate `peer`'s body, added to the session, on `cell`.
func _mate(peer: int, cell: Vector2i) -> PlayerBody:
	session._add_player(peer)
	var mate := session.body(peer)
	_hold(mate)
	mate.terrain = built.terrain
	_stand(mate, cell)
	return mate


# Marisol's washed-up body on the shore cell, its grave open.
func _grave() -> Sepultura:
	var grave := keeper.place(MARISOL, IslandLayout.cell_center(shore), true)
	await wait_process_frames(1)
	return grave


func _dig(grave: Sepultura, by: PlayerBody, times: int) -> void:
	for i: int in times:
		grave.use(by)


func _hand(id: StringName) -> void:
	body.inventory.add(id, 1)
	body.held_slot = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


func _crosses() -> Array[AnimoPlace]:
	return AnimoPlaces.of(session).crosses


# A tiny island of `ground`, 20 by 20, with water round its edge.
static func _island(ground: DataEnums.Terrain) -> IslandLayout:
	var small := IslandLayout.new()
	small.size = Vector2i(20, 20)
	small.terrain.fill_rect(Rect2i(Vector2i.ZERO, small.size), T.DEEP)
	small.terrain.fill_rect(Rect2i(Vector2i(2, 2), Vector2i(16, 16)), ground)
	return small


# --- data -------------------------------------------------------------------------------------------------

func test_the_funeral_is_data() -> void:
	var piece := GameState.content.get_entry(SetPieceSites.SET_PIECES, PIECE) as SetPieceData
	assert_not_null(piece, "the set piece loads")
	if piece != null:
		assert_false(piece.once_per_run, "once for every companion, not once a run")
		assert_false(piece.description_es.is_empty())
		assert_false(piece.description_en.is_empty())
	assert_eq(tuning.piece_id, PIECE)
	assert_eq(tuning.wash_tiles, Vector2i(6, 14))
	assert_eq(tuning.grave_reach_tiles, 6)
	assert_eq(tuning.depth, 12)
	assert_eq(tuning.hand_depth, 1)
	assert_eq(tuning.tool_depth, 4)
	assert_eq(tuning.dig_hold_s, 2.5)
	assert_eq(tuning.dig_energy, 1.5)
	assert_eq(tuning.attend_tiles, 5.0)
	assert_eq(tuning.bury_morale, 15.0)
	assert_eq(tuning.leave_morale, -15.0)
	assert_eq(tuning.gulls_after_s, 180.0)
	assert_eq(tuning.sight_tiles, 8.0)
	var shovel_row: ToolVerb = null
	for verb: ToolVerb in ToolVerbTable.standard().verbs:
		if verb.target_kind == Sepultura.TOOL_KIND:
			shovel_row = verb
	assert_not_null(shovel_row, "a row for the grave")
	if shovel_row != null:
		assert_eq(shovel_row.capability, DataEnums.Capability.DIG)
		assert_eq(shovel_row.wear, 1)
		# Its own hold, the hand's: the shovel digs more a hold, not faster (test_tool_verbs asks every
		# row for a hold of its own or a shorter share).
		assert_eq(shovel_row.hold_time_s, tuning.dig_hold_s, "the shovel's hold is the hand's")
	for key: StringName in Entierro.LINE_KEYS:
		assert_true(words.line(key, "es").contains("%s"), "%s names the companion" % key)
		assert_true(words.line(key, "en").contains("%s"), "%s in English" % key)
	assert_eq(Entierro.flag_of(MARISOL), &"set_piece:the_funeral:marisol")
	assert_eq(Entierro.buried_flag_of(MARISOL), &"set_piece:the_funeral:marisol_enterrado")


# --- where the body lies ------------------------------------------------------------------------------

func test_a_washed_up_body_lies_on_the_shore_in_sight_of_the_landing() -> void:
	var from: Vector2i = built.landing_cells()[0]
	var busy := DominoNight.cluttered(built)
	for run_seed: int in [1, 7, 23]:
		for id: StringName in [MARISOL, PAPO]:
			var cell: Vector2i = Entierro.shore_cell(built, run_seed, INDEX, id)
			assert_ne(cell, Entierro.NO_CELL, "seed %d %s: a shore cell" % [run_seed, id])
			assert_eq(built.terrain.terrain_at(cell), T.BEACH)
			assert_false(busy.has(cell), "nothing stands there")
			assert_false(built.landing_cells().has(cell), "not on the landing")
			var tiles: float = Vector2(cell - from).length()
			assert_between(tiles, 6.0, 14.0, "seed %d %s: %.1f tiles from the landing" % [run_seed, id, tiles])
			var wet: bool = false
			for side: Vector2i in Entierro.SIDES:
				wet = wet or tuning.water_terrains.has(built.terrain.terrain_at(cell + side))
			assert_true(wet, "water beside it")
			assert_eq(Entierro.shore_cell(built, run_seed, INDEX, id), cell, "the same on every peer")


func test_every_island_type_has_a_shore_for_the_body() -> void:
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
			var cell: Vector2i = Entierro.shore_cell(island.built, run_seed, 3, MARISOL)
			assert_ne(cell, Entierro.NO_CELL, "%s seed %d: a shore for the body" % [chain_id, run_seed])
			if cell != Entierro.NO_CELL:
				assert_eq(island.built.terrain.terrain_at(cell), T.BEACH, "%s seed %d" % [chain_id, run_seed])


func test_no_beach_no_shore() -> void:
	assert_eq(Entierro.shore_cell(_island(T.ROCK), RUN_SEED, INDEX, MARISOL), Entierro.NO_CELL, "rock all round: nothing")


func test_a_grave_beside_a_body_ashore() -> void:
	var small := _island(T.ROCK)
	small.terrain.set_cell(Vector2i(12, 10), T.SHINGLE)
	small.terrain.set_cell(Vector2i(10, 14), T.BEACH)
	assert_eq(Entierro.grave_cell(small, Vector2i(10, 10)), Vector2i(10, 14), "the nearest ground that takes a shovel (not the shingle)")
	small.terrain.set_cell(Vector2i(13, 10), T.SCRUB)
	assert_eq(Entierro.grave_cell(small, Vector2i(10, 10)), Vector2i(13, 10), "scrub takes one too, and it is nearer")
	small.terrain.set_cell(Vector2i(11, 11), T.DUNE)
	assert_eq(Entierro.grave_cell(small, Vector2i(10, 10)), Vector2i(11, 11))
	small.terrain.set_cell(Vector2i(10, 10), T.HAMMOCK)
	assert_eq(Entierro.grave_cell(small, Vector2i(10, 10)), Vector2i(10, 10), "where it fell, when it can")
	var bare := _island(T.ROCK)
	bare.terrain.set_cell(Vector2i(17, 10), T.BEACH)
	assert_eq(Entierro.grave_cell(bare, Vector2i(10, 10)), Entierro.NO_CELL, "7 tiles off: too far")
	assert_eq(Entierro.grave_cell(_island(T.MANGROVE), Vector2i(10, 10)), Entierro.NO_CELL, "roots take no grave")
	assert_eq(Entierro.grave_cell(_island(T.SHINGLE), Vector2i(10, 10)), Entierro.NO_CELL, "nor shingle")


func test_the_hook_holds_it_off_unless_pinned() -> void:
	assert_false(SetPieceSites.allows(PIECE), "held off in the suites")
	SetPieceSites.pin(PIECE, true)
	assert_true(SetPieceSites.allows(PIECE))
	SetPieceSites.pin(PIECE, false)
	assert_false(SetPieceSites.allows(PIECE))
	SetPieceSites.unpin_all()
	assert_true(SetPieceSites.allows(PIECE), "in a game it always stands")


# --- the dig and the burial ------------------------------------------------------------------------------

func test_solo_buries_her_by_hand() -> void:
	var grave := await _grave()
	assert_not_null(grave)
	if grave == null:
		return
	assert_true(grave.figure, "her figure lies there")
	assert_true(grave.usable_by(body))
	body.meters.energy = 60.0
	body.meters.morale = 40.0
	_dig(grave, body, 11)
	assert_eq(grave.depth, 11)
	assert_false(grave.closed, "one more spadeful")
	assert_eq(_crosses().size(), 0)
	_dig(grave, body, 1)
	assert_true(grave.closed, "the twelfth closes it")
	assert_false(grave.usable_by(body), "nothing more to dig")
	assert_almost_eq(body.meters.energy, 42.0, 0.001)
	assert_almost_eq(body.meters.morale, 55.0, 0.001)
	assert_eq(_crosses().size(), 1, "a cross on it")
	if _crosses().size() == 1:
		assert_eq(_crosses()[0].position, grave.position)
		assert_false(_crosses()[0].line_es.is_empty(), "an epitaph")
	assert_true(session.run_record.has_flag(Entierro.buried_flag_of(MARISOL)))
	assert_eq(keeper.said, [[L.BURIED, MARISOL]] as Array[Array])
	assert_eq(words.line(&"entierro_buried", "es") % Entierro.name_of(MARISOL, "es"), "Marisol ya descansa bajo la arena.")


func test_solo_with_the_shovel() -> void:
	var grave := await _grave()
	_hand(SHOVEL)
	var slot: InventorySlot = body.inventory.slots[body.held_slot]
	var uses: int = slot.uses_left
	body.meters.energy = 60.0
	_dig(grave, body, 2)
	assert_eq(grave.depth, 8, "four a spadeful")
	_dig(grave, body, 1)
	assert_true(grave.closed)
	assert_almost_eq(body.meters.energy, 55.5, 0.001)
	assert_eq(slot.uses_left, uses - 3, "a use each")


func test_the_work_stays_and_adds_up() -> void:
	var grave := await _grave()
	_dig(grave, body, 5)
	_stand(body, shore + Vector2i(0, -10))
	_clock(1, P.DAY, TEN_AM_S + 30.0)
	keeper.step()
	assert_eq(grave.depth, 5, "kept in the ground")
	var mate := _mate(MATE, shore)
	mate.meters.energy = 50.0
	_dig(grave, mate, 7)
	assert_true(grave.closed, "anyone's spadefuls count")
	assert_almost_eq(mate.meters.energy, 39.5, 0.001)


func test_only_those_standing_by_gain() -> void:
	var grave := await _grave()
	var near := _mate(MATE, shore)
	near.global_position = grave.global_position + Vector2(4.0 * TILE, 0.0)
	var far := _mate(OTHER, shore)
	far.global_position = grave.global_position + Vector2(0.0, 7.0 * TILE)
	for player: PlayerBody in [body, near, far]:
		player.meters.morale = 40.0
	_dig(grave, body, 12)
	assert_almost_eq(body.meters.morale, 55.0, 0.001)
	assert_almost_eq(near.meters.morale, 55.0, 0.001, "4 tiles off")
	assert_almost_eq(far.meters.morale, 40.0, 0.001, "7 tiles off")


func test_the_ceiling_still_caps_it() -> void:
	var grave := await _grave()
	body.meters.morale_ceiling = 85.0
	body.meters.morale = 80.0
	_dig(grave, body, 12)
	assert_almost_eq(body.meters.morale, 85.0, 0.001)


func test_nobody_digs_from_the_water_or_as_a_captive() -> void:
	var grave := await _grave()
	var water: Vector2i = shore
	for side: Vector2i in Entierro.SIDES:
		if tuning.water_terrains.has(built.terrain.terrain_at(shore + side)):
			water = shore + side
	_stand(body, water)
	assert_false(keeper.dig(grave, body, false), "from the water")
	_stand(body, shore)
	body.captive = true
	assert_false(keeper.dig(grave, body, false), "a captive")
	body.captive = false
	assert_true(keeper.dig(grave, body, false))
	assert_eq(grave.depth, 1)


func test_the_prompt_names_her() -> void:
	var grave := await _grave()
	assert_eq(grave.prompt_id_for(body), Sepultura.PROMPT_ID)
	assert_eq(grave.prompt_target(body, "es"), "la tumba de Marisol")
	assert_eq(grave.prompt_target(body, "en"), "Marisol's grave")
	# lo-nunca-leido: and the prompt on the screen shows it; "la tumba" alone never told two graves apart.
	assert_eq(" ".join(InteractPrompt.head_parts(grave, body, "E", words, "es")), "[E] Cavar la tumba de Marisol")
	assert_eq(" ".join(InteractPrompt.head_parts(grave, body, "E", words, "en")), "[E] Dig Marisol's grave")
	assert_eq(grave.hold_time_for(body), 2.5)
	_hand(SHOVEL)
	assert_eq(grave.hold_time_for(body), 2.5, "the shovel digs more, not faster")
	assert_not_null(grave.tool_verb_for(body), "the shovel has a verb there")


# --- leaving it ----------------------------------------------------------------------------------------

func test_solo_the_gulls_come_by_day_once() -> void:
	var grave := await _grave()
	body.meters.morale = 50.0
	_clock(1, P.DAY, TEN_AM_S + 179.0)
	keeper.step()
	assert_false(grave.gulls, "not yet")
	_clock(1, P.DAY, TEN_AM_S + 180.0)
	keeper.step()
	assert_true(grave.gulls, "16:00: the gulls")
	assert_true(grave.gulls_drawn())
	assert_almost_eq(body.meters.morale, 35.0, 0.001)
	assert_eq(keeper.said, [[L.SEEN, MARISOL], [L.GULLS, MARISOL]] as Array[Array], "she was seen on the first step, then the gulls")
	_clock(1, P.DUSK, TEN_AM_S + 260.0)
	keeper.step()
	body.left_island = true
	keeper._on_route_started(&"raft", [1] as Array[int])
	assert_almost_eq(body.meters.morale, 35.0, 0.001, "once a body")
	assert_eq(keeper.said.size(), 2, "no line for leaving her: the gulls already said it")


func test_the_gulls_wait_out_the_night() -> void:
	_clock(1, P.NIGHT, DayClock.NIGHT_START_S)
	var grave := await _grave()
	_clock(1, P.NIGHT, DayClock.NIGHT_START_S + 180.0)
	keeper.step()
	assert_false(grave.gulls, "02:00: no gulls at night")
	_clock(2, P.DAWN, 0.0)
	keeper.step()
	assert_true(grave.gulls, "at dawn they come")


func test_burying_after_the_gulls_still_gives() -> void:
	var grave := await _grave()
	body.meters.morale = 50.0
	_clock(1, P.DAY, TEN_AM_S + 180.0)
	keeper.step()
	assert_almost_eq(body.meters.morale, 35.0, 0.001)
	_dig(grave, body, 12)
	assert_almost_eq(body.meters.morale, 50.0, 0.001)
	assert_false(grave.gulls_drawn(), "the gulls lift off")


func test_solo_sailing_away_from_her() -> void:
	var grave := await _grave()
	body.meters.morale = 50.0
	body.left_island = true
	keeper._on_route_started(&"raft", [1] as Array[int])
	assert_almost_eq(body.meters.morale, 35.0, 0.001)
	assert_eq(keeper.said, [[L.LEFT, MARISOL]] as Array[Array])
	assert_true(keeper.paid(grave))
	_clock(1, P.DAY, TEN_AM_S + 200.0)
	keeper.step()
	assert_almost_eq(body.meters.morale, 35.0, 0.001, "the gulls take nothing more")


func test_sailing_while_a_teammate_stays_costs_nothing_yet() -> void:
	var grave := await _grave()
	var mate := _mate(MATE, shore + Vector2i(0, -3))
	body.meters.morale = 50.0
	mate.meters.morale = 50.0
	body.left_island = true
	keeper._on_route_started(&"raft", [1] as Array[int])
	assert_almost_eq(body.meters.morale, 50.0, 0.001, "someone is still there")
	assert_false(keeper.paid(grave))
	mate.left_island = true
	keeper._on_route_started(&"raft", [MATE] as Array[int])
	assert_almost_eq(body.meters.morale, 35.0, 0.001, "the last ones left it")
	assert_almost_eq(mate.meters.morale, 35.0, 0.001)


func test_a_closed_grave_costs_nothing() -> void:
	var grave := await _grave()
	_dig(grave, body, 12)
	var morale: float = body.meters.morale
	body.left_island = true
	keeper._on_route_started(&"raft", [1] as Array[int])
	_clock(1, P.DAY, TEN_AM_S + 400.0)
	keeper.step()
	assert_almost_eq(body.meters.morale, morale, 0.001)
	assert_false(grave.gulls)


func test_first_sight_once() -> void:
	var grave := await _grave()
	_stand(body, shore + Vector2i(0, -9))
	if built.terrain.terrain_at(body.cell()) == T.DEEP:
		_stand(body, shore + Vector2i(-9, 0))
	keeper.step()
	assert_eq(keeper.said.size(), 0, "9 tiles off: not yet")
	body.global_position = grave.global_position + Vector2(5.0 * TILE, 0.0)
	keeper.step()
	keeper.step()
	assert_eq(keeper.said, [[L.SEEN, MARISOL]] as Array[Array], "once")

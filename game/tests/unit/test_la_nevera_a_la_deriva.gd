extends GutTest
## la-nevera-a-la-deriva (island-generation "The floating cooler"; creatures-ai "A home range given by a
## set piece"; crafting-inventory "A can of beer"; coop-networking "The floating cooler on every peer";
## art-pass "The floating cooler's look and the can's icon"): the piece's and the beer's data, its dice
## and its bands, its cell and its sharks' cells on the generated mid and far islands, the sharks' own
## home range, the grab (who is offered it, what it hands over, no room, the flag that keeps it gone),
## the first-sight line, its look, and the beer drunk alone and among others; on a started solo
## session with the keeper stood in it by hand and stepped by the test.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTE_SCENE: PackedScene = preload("res://scenes/ui/note_label.tscn")
const PIECE: StringName = &"floating_cooler"
const CHOICE: StringName = &"agarrar"
const FLAG: StringName = &"set_piece:floating_cooler:agarrar"
const BEER: StringName = &"cerveza"
const COOLER: StringName = &"nevera_cerrada"
const SHARK: StringName = &"reef_shark"
const BAND := DataEnums.DistanceBand
const T := DataEnums.Terrain
const M := DataEnums.Meter
const MOVE := MovementStep.Move
const MID_CHAINS: Array[StringName] = [&"reef_traps", &"mangrove_maze", &"rock_colony", &"lighthouse_caridad"]
const FAR_CHAINS: Array[StringName] = [&"storm_family", &"wreck_freighter"]
const FINAL_CHAIN: StringName = &"final_sandbar"
## The mid chains are dealt on islands 3 and 4, the far ones on island 5.
const MID_INDEX: int = 3
const FAR_INDEX: int = 5
## Islands generated for each chain in the cell checks.
const ISLAND_SEEDS: int = 30
const ROLL_SEEDS: int = 2000
const RUN_SEED: int = 7
const TILE: float = 16.0
const STEP_S: float = 0.1
## Where the keeper floats in the session tests (a session with no island under it).
const CELL := Vector2i(20, 12)
## The contents, in data order.
const CONTENTS: Array[StringName] = [&"canned_food", &"pescado_salao", &"compota", &"cerveza"]
const COUNTS: Array[int] = [2, 2, 1, 1]

var catalog: ContentCatalog
var piece: SetPieceData
var words: HudText = HudText.load_default()
var session: CoopSession
var me: PlayerBody
## chain id -> run seed -> its generated island, made once for the cell checks.
var _islands: Dictionary = {}


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	piece = catalog.get_entry(&"set_pieces", PIECE) as SetPieceData


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


# A started solo session at run seed RUN_SEED, the lone player's input and frames off.
func _session() -> CoopSession:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.world_state["run_seed"] = RUN_SEED
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	return session


# The floating cooler's keeper on CELL of island MID_INDEX in a solo session, its frames off (the test
# steps it), with a note label for the lone player's lines when `with_note`.
func _keeper(with_note: bool = false) -> NeveraDeriva:
	_session()
	if with_note:
		var note := NOTE_SCENE.instantiate() as NoteLabel
		add_child_autofree(note)
		note.bind(session)
	var keeper := NeveraDeriva.new()
	keeper.name = NeveraDeriva.NAME
	session.add_child(keeper)
	keeper.setup(session, CELL, MID_INDEX, RUN_SEED)
	keeper.set_physics_process(false)
	keeper.view.set_process(false)
	return keeper


func _note() -> NoteLabel:
	for node: Node in get_tree().get_nodes_in_group(NoteLabel.GROUP):
		var note := node as NoteLabel
		if note != null and note.session == session:
			return note
	return null


# The lone player swimming (or as `move` says) `tiles` east of `keeper`'s cooler.
func _swim_to(keeper: NeveraDeriva, tiles: float, move: MovementStep.Move = MOVE.SWIM) -> void:
	me.global_position = keeper.spot() + Vector2(tiles * TILE, 0.0)
	me.movement_state = move


func _chain(id: StringName) -> ChainData:
	return catalog.get_entry(&"chains", id) as ChainData


func _index_of(chain_id: StringName) -> int:
	return FAR_INDEX if FAR_CHAINS.has(chain_id) else MID_INDEX


# The island of `chain_id` for `seed_value` at its index, as drawn (no variant), made once.
func _island(chain_id: StringName, seed_value: int) -> GeneratedIsland:
	if not _islands.has(chain_id):
		_islands[chain_id] = {}
	var of_chain: Dictionary = _islands[chain_id]
	if not of_chain.has(seed_value):
		ChainVariants.pin(chain_id, &"")
		of_chain[seed_value] = IslandGenerator.generate(seed_value, _index_of(chain_id), _chain(chain_id), catalog)
	return of_chain[seed_value]


# Chebyshev distance from `cell` to the nearest land cell of `built`, counted cell by cell (not the
# keeper's own grid walk); 1000 when there is no land.
static func _to_land(built: IslandLayout, cell: Vector2i) -> int:
	var best: int = 1000
	for y: int in built.size.y:
		for x: int in built.size.x:
			if PoiPlacer.LAND_TERRAIN.has(built.terrain.terrain_at(Vector2i(x, y))):
				best = mini(best, maxi(absi(x - cell.x), absi(y - cell.y)))
	return best


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# --- data ----------------------------------------------------------------------------------------

func test_the_pieces_data_loads() -> void:
	assert_not_null(piece, "the floating cooler's set piece")
	if piece == null:
		return
	assert_eq(piece.distance_bands, [BAND.MID, BAND.FAR] as Array[DataEnums.DistanceBand], "the mid and far bands")
	assert_true(piece.chain_families.is_empty() and piece.chain_ids.is_empty(), "no other place filter")
	assert_almost_eq(piece.chance, 0.2, 0.0001, "one stay in five")
	assert_true(piece.once_per_run, "until the run takes it")
	assert_eq(piece.context, DataEnums.SceneContext.ISLAND)
	assert_eq(piece.placement, DataEnums.Placement.OFFSHORE, "out at sea")
	assert_eq(piece.offshore_distance_tiles, 6, "6 tiles out")
	assert_true(piece.animo_aura_id.is_empty(), "no aura: the ánimo places never pick it")
	assert_true(piece.on_start_effects.is_empty())
	for text: String in [piece.name_es, piece.name_en, piece.description_es, piece.description_en]:
		assert_false(text.strip_edges().is_empty(), "named and described in both languages")
	assert_eq(piece.spawns.size(), 1, "one row of creatures")
	if piece.spawns.size() == 1:
		var row: SpawnEntryData = piece.spawns[0]
		assert_eq(row.kind, SpawnEntryData.Kind.CREATURE)
		assert_eq(row.ref_id, SHARK, "reef sharks")
		assert_eq(row.count, Vector2i(2, 2), "two of them")
	assert_eq(piece.contents.size(), CONTENTS.size(), "four rows inside")
	for i: int in mini(piece.contents.size(), CONTENTS.size()):
		var row: SpawnEntryData = piece.contents[i]
		assert_eq(row.kind, SpawnEntryData.Kind.ITEM)
		assert_eq(row.ref_id, CONTENTS[i], "row %d" % i)
		assert_eq(row.count, Vector2i(COUNTS[i], COUNTS[i]), "row %d's count" % i)
		assert_true(catalog.has_entry(&"items", row.ref_id), "%s is an item" % row.ref_id)
	assert_eq(piece.choices.size(), 1, "one choice")
	var choice: ChoiceData = NeveraDeriva.choice_of(piece, CHOICE)
	assert_not_null(choice, "agarrar")
	if choice != null:
		assert_eq(choice.label_es, "Agarrar la nevera")
		assert_eq(choice.label_en, "Grab the cooler")
		assert_eq(choice.refusal_es, "No tienes dónde cargar la nevera.")
		assert_false(choice.refusal_en.is_empty(), "its refusal in English")
	assert_eq(NeveraDeriva.flag(), FLAG)
	assert_eq(SetPieceSites.flag_of(PIECE, CHOICE), FLAG)


func test_the_cooler_weighs_what_it_holds() -> void:
	var cooler := catalog.get_entry(&"items", COOLER) as ItemData
	assert_not_null(cooler, "the closed cooler")
	if cooler == null:
		return
	var weight: float = cooler.weight
	for i: int in CONTENTS.size():
		weight += (catalog.get_entry(&"items", CONTENTS[i]) as ItemData).weight * COUNTS[i]
	assert_almost_eq(weight, 4.4, 0.001, "the cooler and what it holds")
	var kind: JabaTuning = Jaba.kind_of(cooler)
	assert_ne(kind, Jaba.tuning(), "a bundle kind of its own")
	assert_eq(kind.bundle_item_id, COOLER)
	assert_gte(kind.max_stacks, CONTENTS.size(), "every row fits as a stack of its own")


func test_the_beers_data_loads() -> void:
	var beer := catalog.get_entry(&"items", BEER) as ItemData
	assert_not_null(beer, "the can of beer")
	if beer == null:
		return
	assert_eq(beer.name_es, "Lata de cerveza")
	assert_eq(beer.name_en, "Can of beer")
	assert_eq(beer.category, ItemData.Category.WATER, "a drink")
	assert_true(beer.tags.is_empty(), "no water tag, as the rum: it does not quench; and no food tag, so no gull's toll on it")
	assert_eq(beer.stack_size, 4)
	assert_almost_eq(beer.weight, 0.4, 0.0001)
	assert_eq(beer.spawn_weight, 0.0, "never laid as a pick-up")
	assert_eq(beer.trade_value, -1, "never among a trader's goods")
	for text: String in [beer.description_es, beer.description_en, beer.short_name_es, beer.short_name_en]:
		assert_false(text.strip_edges().is_empty())
	assert_eq(beer.uses.size(), 1, "one use")
	if beer.uses.size() != 1:
		return
	var use: ItemUseData = beer.uses[0]
	assert_eq(use.action, ItemUseData.UseAction.DRINK)
	assert_almost_eq(use.time_s, 1.5, 0.0001)
	assert_eq(use.effects.size(), 3)
	if use.effects.size() != 3:
		return
	var wet: EffectData = use.effects[0]
	assert_eq(wet.meter, M.THIRST)
	assert_eq(wet.amount, 5.0, "a little thirst at once")
	assert_eq(wet.delay_s, 0.0)
	var dry: EffectData = use.effects[1]
	assert_eq(dry.meter, M.THIRST)
	assert_eq(dry.amount, -5.0, "and it comes back")
	assert_eq(dry.delay_s, 60.0, "a minute later")
	var round_of: EffectData = use.effects[2]
	assert_eq(round_of.target, EffectData.Target.NEARBY_PLAYERS, "one can goes round")
	assert_eq(round_of.meter, M.MORALE)
	assert_eq(round_of.amount, 10.0)
	assert_eq(round_of.radius_tiles, 3.0)


func test_the_beer_has_its_icon() -> void:
	var beer := catalog.get_entry(&"items", BEER) as ItemData
	if beer == null:
		fail_test("no beer")
		return
	assert_not_null(beer.sprite)
	if beer.sprite == null:
		return
	assert_eq(beer.sprite.resource_path, "res://assets/art/items/cerveza.png")
	assert_eq(beer.sprite.get_size(), Vector2(16, 16))
	var can := catalog.get_entry(&"items", &"canned_food") as ItemData
	assert_ne(beer.sprite.get_image().get_data(), can.sprite.get_image().get_data(), "not the carne rusa's can")


func test_its_words_are_in_the_hud_text() -> void:
	assert_eq(words.prompt_verb(NeveraDerivaGrab.PROMPT_ID, "es"), "Agarrar")
	assert_eq(words.prompt_label(NeveraDerivaGrab.PROMPT_ID, "es"), "la nevera")
	assert_eq(words.prompt_verb(NeveraDerivaGrab.PROMPT_ID, "en"), "Grab")
	assert_eq(words.prompt_label(NeveraDerivaGrab.PROMPT_ID, "en"), "the cooler")
	for locale: String in ["es", "en"]:
		var line: String = words.line(NeveraDeriva.SEEN_LINE, locale)
		assert_false(line.is_empty() or line == String(NeveraDeriva.SEEN_LINE), "the first-sight line in %s" % locale)


# --- where and how often -----------------------------------------------------------------------------

func test_it_fits_only_the_mid_and_far_islands() -> void:
	for id: StringName in MID_CHAINS + FAR_CHAINS:
		assert_true(SetPieceSites.fits(piece, _chain(id)), "%s may hold it" % id)
	assert_false(SetPieceSites.fits(piece, _chain(FINAL_CHAIN)), "not the final bar")
	assert_false(SetPieceSites.fits(piece, null), "nor a drawn island (the sandbar, the coast cay)")


func test_one_stay_in_five_and_never_at_seed_0() -> void:
	SetPieceSites.unpin_all()
	for index: int in [MID_INDEX, 4, FAR_INDEX]:
		var stood: int = 0
		for seed_value: int in range(1, ROLL_SEEDS + 1):
			if SetPieceSites.rolled(piece, seed_value, index):
				stood += 1
		assert_between(stood, 340, 460, "about 400 of %d runs on island %d" % [ROLL_SEEDS, index])
		assert_false(SetPieceSites.rolled(piece, 0, index), "never at seed 0 (the island as drawn)")
	var runs_with_one: int = 0
	for seed_value: int in range(1, ROLL_SEEDS + 1):
		for index: int in [MID_INDEX, 4, FAR_INDEX]:
			if SetPieceSites.rolled(piece, seed_value, index):
				runs_with_one += 1
				break
	assert_between(runs_with_one, 880, 1070, "about half the runs meet it once or more (1 - 0.8^3)")


func test_its_dice_are_its_own() -> void:
	SetPieceSites.unpin_all()
	var drone := catalog.get_entry(&"set_pieces", &"the_drone") as SetPieceData
	var before: Array[bool] = []
	for seed_value: int in range(1, 51):
		before.append(SetPieceSites.rolled(drone, seed_value, FAR_INDEX))
	SetPieceSites.pin(PIECE, true)
	for seed_value: int in range(1, 51):
		assert_eq(SetPieceSites.rolled(drone, seed_value, FAR_INDEX), before[seed_value - 1], "the drone's roll stays on seed %d" % seed_value)


# --- its cell on the islands -------------------------------------------------------------------------

func test_it_floats_6_tiles_out_on_every_mid_and_far_island() -> void:
	for id: StringName in MID_CHAINS + FAR_CHAINS:
		var at_six: int = 0
		var found: int = 0
		for seed_value: int in range(1, ISLAND_SEEDS + 1):
			var island: GeneratedIsland = _island(id, seed_value)
			var built: IslandLayout = island.built
			var index: int = _index_of(id)
			var cell: Vector2i = NeveraDeriva.cell_for(piece, built, seed_value, index)
			if cell == NeveraDeriva.NO_CELL:
				continue
			found += 1
			assert_eq(built.terrain.terrain_at(cell), T.DEEP, "%s seed %d: deep water" % [id, seed_value])
			var out: int = _to_land(built, cell)
			assert_between(out, 5, 8, "%s seed %d: 5 to 8 tiles out (%d)" % [id, seed_value, out])
			if out == 6:
				at_six += 1
			assert_eq(NeveraDeriva.cell_for(piece, built, seed_value, index), cell, "%s seed %d: the same cell twice" % [id, seed_value])
		assert_eq(found, ISLAND_SEEDS, "%s: a cell on every island" % id)
		assert_gte(at_six, ceili(ISLAND_SEEDS * 0.95), "%s: 6 tiles out on nearly every island (%d of %d)" % [id, at_six, ISLAND_SEEDS])


func test_its_sharks_are_laid_round_it_away_from_land() -> void:
	for id: StringName in MID_CHAINS + FAR_CHAINS:
		var both: int = 0
		for seed_value: int in range(1, ISLAND_SEEDS + 1):
			var built: IslandLayout = _island(id, seed_value).built
			var index: int = _index_of(id)
			var cell: Vector2i = NeveraDeriva.cell_for(piece, built, seed_value, index)
			if cell == NeveraDeriva.NO_CELL:
				continue
			var cells: Array[Vector2i] = NeveraDeriva.shark_cells(piece, built, cell, 2, seed_value, index)
			if cells.size() == 2:
				both += 1
			assert_lte(cells.size(), 2)
			for spot: Vector2i in cells:
				assert_eq(built.terrain.terrain_at(spot), T.DEEP, "%s seed %d: a shark in deep water" % [id, seed_value])
				assert_between(_chebyshev(spot, cell), NeveraDeriva.SHARK_NEAR_TILES, NeveraDeriva.SHARK_FAR_TILES, "%s seed %d: 2 to 3 tiles from the cooler" % [id, seed_value])
				assert_gte(_to_land(built, spot), NeveraDeriva.SHARK_LAND_TILES, "%s seed %d: off the shore" % [id, seed_value])
			if cells.size() == 2:
				assert_ne(cells[0], cells[1], "two cells")
			assert_eq(NeveraDeriva.shark_cells(piece, built, cell, 2, seed_value, index), cells, "the same cells twice")
		assert_eq(both, ISLAND_SEEDS, "%s: both sharks laid on every island" % id)


func test_nothing_of_the_island_moves_when_it_stands() -> void:
	# The island is generated the same whether the piece stands or not: it is furnished after the build.
	for id: StringName in [MID_CHAINS[0], FAR_CHAINS[0]]:
		for seed_value: int in range(1, 4):
			SetPieceSites.pin(PIECE, false)
			var off: GeneratedIsland = IslandGenerator.generate(seed_value, _index_of(id), _chain(id), catalog)
			SetPieceSites.pin(PIECE, true)
			var on: GeneratedIsland = IslandGenerator.generate(seed_value, _index_of(id), _chain(id), catalog)
			assert_eq(on.island_hash, off.island_hash, "%s seed %d: the same island" % [id, seed_value])
			assert_eq(on.layout.rows, off.layout.rows, "%s seed %d: the same text" % [id, seed_value])


# --- furnishing ----------------------------------------------------------------------------------------

func test_it_is_furnished_where_its_roll_holds_and_never_once_taken() -> void:
	_session()
	var built: IslandLayout = _island(MID_CHAINS[0], 1).built
	SetPieceSites.pin(PIECE, false)
	assert_null(NeveraDeriva.furnish(session, built, MID_INDEX, _chain(MID_CHAINS[0])), "its roll does not hold")
	SetPieceSites.pin(PIECE, true)
	assert_null(NeveraDeriva.furnish(session, built, MID_INDEX, _chain(FINAL_CHAIN)), "not on the final bar")
	assert_null(NeveraDeriva.furnish(session, built, MID_INDEX, null), "nor a drawn island")
	var keeper := NeveraDeriva.furnish(session, built, MID_INDEX, _chain(MID_CHAINS[0]))
	assert_not_null(keeper, "it floats there")
	if keeper == null:
		return
	assert_same(NeveraDeriva.of(session), keeper, "a session child by its name")
	assert_eq(keeper.cell, NeveraDeriva.cell_for(piece, built, RUN_SEED, MID_INDEX), "on its cell")
	assert_true(keeper.afloat)
	assert_eq(keeper.point.global_position, IslandLayout.cell_center(keeper.cell), "its grab on the cell")
	assert_true(keeper.sharks.is_empty(), "no sharks without a spawner")
	keeper.free()
	session.run_record.set_flag(FLAG)
	assert_null(NeveraDeriva.furnish(session, built, 4, _chain(MID_CHAINS[1])), "taken this run: never again")


# --- the sharks' own range -------------------------------------------------------------------------------

func test_a_creatures_own_range_takes_its_datas_place() -> void:
	NetManager.start_solo()
	var rig := CreatureRig.make(self)
	var shark := rig.shark(Vector2i(20, 15))
	assert_eq(shark.data.prowl_tiles, 0.0, "the reef shark keeps no home range of its own")
	assert_eq(shark.prowl_range(), 0.0)
	shark.home_range_tiles = NeveraDeriva.SHARK_RANGE_TILES
	assert_eq(shark.prowl_range(), 4.0, "the cooler's sharks keep 4 tiles round it")


func test_the_coolers_sharks_keep_round_it() -> void:
	NetManager.start_solo()
	var rig := CreatureRig.make(self)
	var post := Vector2i(20, 15)
	var sharks: Array[Creature] = []
	for start: Vector2i in [Vector2i(22, 15), Vector2i(18, 17)]:
		var shark := rig.shark(start)
		shark.nest = CreatureRig.center(post)
		shark.home_range_tiles = NeveraDeriva.SHARK_RANGE_TILES
		sharks.append(shark)
	var farthest: int = 0
	for i: int in 120:
		rig.run(1.0)
		for shark: Creature in sharks:
			farthest = maxi(farthest, _chebyshev(CreatureNav.cell_of(shark.position), post))
	assert_lte(farthest, 5, "within their range of 4 round the cooler (and a step) for two minutes")


# --- the grab -----------------------------------------------------------------------------------------

func test_the_grab_is_offered_only_to_a_swimmer_in_reach() -> void:
	var keeper := _keeper()
	var point: NeveraDerivaGrab = keeper.point
	assert_eq(point.hold_time_s, 1.0, "a 1 s hold")
	assert_eq(point.prompt_id_for(me), &"grab_cooler")
	_swim_to(keeper, 0.5, MOVE.WALK)
	assert_false(keeper.can_grab(me), "not standing or wading")
	assert_null(InteractionPicker.pick(me.global_position, [point] as Array[Interactable], me), "the prompt offers nothing")
	_swim_to(keeper, 0.5, MOVE.FLOAT)
	assert_false(keeper.can_grab(me), "nor one floating spent, with no energy left")
	_swim_to(keeper, 0.5)
	assert_true(keeper.can_grab(me), "swimming beside it")
	assert_same(InteractionPicker.pick(me.global_position, [point] as Array[Interactable], me), point, "the prompt offers the grab")
	_swim_to(keeper, 0.5, MOVE.DIVE)
	assert_true(keeper.can_grab(me), "or diving")
	_swim_to(keeper, 1.4)
	assert_true(keeper.can_grab(me), "the hold still counts 1.4 tiles off")
	assert_null(InteractionPicker.pick(me.global_position, [point] as Array[Interactable], me), "but the prompt offers it within 1 tile")
	_swim_to(keeper, 2.0)
	assert_false(keeper.can_grab(me), "out of reach")
	_swim_to(keeper, 0.5)
	me.captive = true
	assert_false(keeper.can_grab(me), "not a captive")
	me.captive = false
	me.left_island = true
	assert_false(keeper.can_grab(me), "not one gone")
	me.left_island = false
	assert_true(keeper.can_grab(me))
	keeper.take_off()
	assert_false(keeper.can_grab(me), "not once it is taken")
	assert_false(point.enabled, "its grab is off")


func test_solo_the_grab_hands_over_the_closed_cooler_and_sets_the_flag() -> void:
	var keeper := _keeper(true)
	_swim_to(keeper, 0.5)
	keeper.grabbed(me)
	assert_eq(keeper.grabs, 1, "taken")
	assert_eq(keeper.refusals, 0)
	var slot_index: int = -1
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == COOLER:
			slot_index = i
	assert_gt(slot_index, -1, "a closed cooler in the strip")
	if slot_index < 0:
		return
	var slot: InventorySlot = me.inventory.slots[slot_index]
	assert_eq(slot.count, 1, "one cooler")
	assert_eq(slot.bundle.size(), CONTENTS.size(), "four stacks inside")
	for i: int in mini(slot.bundle.size(), CONTENTS.size()):
		var inner: InventorySlot = slot.bundle[i]
		assert_eq(inner.item_id, CONTENTS[i], "stack %d" % i)
		assert_eq(inner.count, COUNTS[i], "stack %d's count" % i)
		var item := catalog.get_entry(&"items", inner.item_id) as ItemData
		if item.spoil_s > 0.0:
			assert_eq(inner.spoil_left_s, item.spoil_s, "%s fresh" % inner.item_id)
	assert_true(session.run_record.has_flag(FLAG), "the run flag")
	assert_false(keeper.afloat, "gone from the water")
	assert_false(keeper.view.visible, "not drawn")
	assert_false(keeper.point.enabled, "not offered")
	keeper.grabbed(me)
	assert_eq(keeper.grabs, 1, "a second hold takes nothing")
	assert_eq(me.inventory.count_id(COOLER), 1)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_cooler_opens_into_what_it_holds() -> void:
	var keeper := _keeper()
	_swim_to(keeper, 0.5)
	keeper.grabbed(me)
	var index: int = -1
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == COOLER:
			index = i
	if index < 0:
		fail_test("no cooler")
		return
	var cooler := catalog.get_entry(&"items", COOLER) as ItemData
	var opened: int = me.inventory.open_bundle(index, Jaba.kind_of(cooler).leaves_item_id)
	assert_eq(opened, 6, "six things come out")
	for i: int in CONTENTS.size():
		assert_eq(me.inventory.count_id(CONTENTS[i]), COUNTS[i], "%s out" % CONTENTS[i])
	assert_eq(me.inventory.count_id(&"nevera"), 1, "and the empty cooler stays")


func test_with_no_room_nothing_is_taken_and_it_keeps_floating() -> void:
	var keeper := _keeper(true)
	_swim_to(keeper, 0.5)
	for slot: InventorySlot in me.inventory.slots:
		slot.item_id = &"cloth"
		slot.count = 1
	keeper.grabbed(me)
	assert_eq(keeper.grabs, 0, "no free slot")
	assert_eq(keeper.refusals, 1)
	assert_eq(keeper.said, [NeveraDeriva.REFUSED] as Array[StringName], "the holder reads why")
	var note := _note()
	if note != null:
		assert_eq(note.shown_text(), "No tienes dónde cargar la nevera.", "the choice's refusal")
	assert_false(session.run_record.has_flag(FLAG), "no flag")
	assert_true(keeper.afloat, "it keeps floating")
	assert_true(keeper.point.enabled)
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	me.inventory.tuning = me.inventory.tuning.duplicate() as CraftingTuning
	me.inventory.tuning.weight_limit = 4.0
	keeper.grabbed(me)
	assert_eq(keeper.grabs, 0, "the cooler and what it holds weigh 4.4: too heavy")
	assert_eq(keeper.refusals, 2)
	assert_eq(me.inventory.count_id(COOLER), 0)
	me.inventory.tuning.weight_limit = 30.0
	keeper.grabbed(me)
	assert_eq(keeper.grabs, 1, "with room it is taken")


func test_the_flag_takes_it_off_the_water_on_every_peer() -> void:
	var keeper := _keeper()
	keeper.step(STEP_S)
	assert_true(keeper.afloat)
	# The flag as a client gets it from the host, or a joiner with its world state.
	session.run_record.set_flag(FLAG)
	keeper.step(STEP_S)
	assert_false(keeper.afloat, "it leaves the water")
	assert_false(keeper.view.visible)
	assert_false(keeper.point.enabled)


# --- the first sight ----------------------------------------------------------------------------------

func test_the_first_sight_line_is_read_once_within_10_tiles() -> void:
	var keeper := _keeper(true)
	me.global_position = keeper.spot() + Vector2(12.0 * TILE, 0.0)
	keeper.step(STEP_S)
	assert_true(keeper.said.is_empty(), "nothing 12 tiles off")
	me.global_position = keeper.spot() + Vector2(9.0 * TILE, 0.0)
	keeper.step(STEP_S)
	assert_eq(keeper.said, [NeveraDeriva.SEEN_LINE] as Array[StringName], "read 9 tiles off")
	var note := _note()
	if note != null:
		assert_eq(note.shown_text(), words.line(NeveraDeriva.SEEN_LINE, "es"))
	me.global_position = keeper.spot()
	for i: int in 10:
		keeper.step(STEP_S)
	assert_eq(keeper.said.size(), 1, "once a stay")


func test_no_first_sight_line_once_it_is_taken() -> void:
	var keeper := _keeper()
	keeper.take_off()
	me.global_position = keeper.spot()
	keeper.step(STEP_S)
	assert_true(keeper.said.is_empty())


# --- its look ---------------------------------------------------------------------------------------------

func test_its_look_is_the_closed_coolers_icon_bobbing_on_its_cell() -> void:
	var keeper := _keeper()
	var view: NeveraDerivaView = keeper.view
	var cooler := catalog.get_entry(&"items", COOLER) as ItemData
	assert_same(view.icon, cooler.sprite, "the closed cooler's own icon")
	assert_eq(view.position, keeper.spot(), "on its cell")
	assert_eq(view.z_index, -1, "over the water, under the swimmers")
	assert_true(view.visible)
	assert_eq(NeveraDerivaView.bob_px(0.0), 1.0, "up")
	assert_eq(NeveraDerivaView.bob_px(0.7), 1.0)
	assert_eq(NeveraDerivaView.bob_px(0.9), 0.0, "and settling")
	assert_eq(NeveraDerivaView.bob_px(1.6), 1.0, "every 1.6 s")
	keeper.take_off()
	assert_false(view.visible, "gone when taken")


# --- the beer ---------------------------------------------------------------------------------------------

# One more player in `session`, as peer `peer`, at `at`.
func _join(peer: int, at: Vector2) -> PlayerBody:
	var body := session._spawn_player({"peer": peer, "position": at}) as PlayerBody
	session.players.add_child(body)
	body.player_input.enabled = false
	return body


func test_solo_the_beer_wets_a_little_and_cheers_the_one_who_drinks() -> void:
	_session()
	me.meters.set_value(M.THIRST, 50.0)
	me.meters.set_value(M.MORALE, 50.0)
	me.inventory.add(BEER, 1)
	var slot: int = -1
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == BEER:
			slot = i
	assert_true(ItemUser.use(me, slot, 0), "drunk")
	assert_almost_eq(me.meters.value(M.THIRST), 55.0, 0.01, "5 thirst at once")
	assert_almost_eq(me.meters.value(M.MORALE), 60.0, 0.01, "10 Ánimo")
	assert_eq(me.inventory.count_id(BEER), 0, "the can is spent")


func test_one_can_goes_round_the_players_near() -> void:
	_session()
	me.global_position = Vector2(100.0, 100.0)
	var near := _join(2, me.global_position + Vector2(2.0 * TILE, 0.0))
	var far := _join(3, me.global_position + Vector2(0.0, 5.0 * TILE))
	for body: PlayerBody in [me, near, far]:
		body.meters.set_value(M.MORALE, 50.0)
		body.meters.set_value(M.THIRST, 50.0)
	me.inventory.add(BEER, 1)
	var slot: int = -1
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == BEER:
			slot = i
	assert_true(ItemUser.use(me, slot, 0))
	assert_almost_eq(me.meters.value(M.MORALE), 60.0, 0.01, "the one who drank")
	assert_almost_eq(near.meters.value(M.MORALE), 60.0, 0.01, "2 tiles off")
	assert_almost_eq(far.meters.value(M.MORALE), 50.0, 0.01, "5 tiles off: nothing")
	assert_almost_eq(near.meters.value(M.THIRST), 50.0, 0.01, "only the drinker's thirst moves")

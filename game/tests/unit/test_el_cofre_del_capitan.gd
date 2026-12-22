extends GutTest
## el-cofre-del-capitan (island-generation "Set pieces aboard a ship", "The captain's chest"; content-data
## "The captain's chest as data"; crafting-inventory "The solar charger in the sun"): the chest stands in
## the cabin of every generated shipwreck reef, at the plan's spot, dry and reached on foot, with nothing
## laid on its cell; the island's text needs no line for it and a layout read back from its text stands it
## at the same place; a chain without a ship stands none. Its three drawers give the binoculars, the cast
## net and the solar charger, one each, and close the piece. A plan that names a spot out of any room says
## so. The charger's use wants the sun and lifts the players near it once a day.

const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const PIECE: StringName = &"cofre_del_capitan"
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 6]

var chain: ChainData
var catalog: ContentCatalog


func before_all() -> void:
	catalog = GameState.content
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func test_the_chest_stands_in_the_cabin_of_every_ship() -> void:
	var plan: HullPlanData = chain.hull
	assert_eq(plan.problems(), PackedStringArray())
	assert_eq(plan.room_at(plan.spot(&"cofre")), &"camarote")
	for seed_value: int in SEEDS:
		var island := IslandGenerator.generate(seed_value, 5, chain, catalog)
		var cells: Dictionary[StringName, Vector2i] = island.layout.set_piece_cells
		assert_eq(cells.keys(), [PIECE] as Array[StringName], "seed %d: one set piece aboard" % seed_value)
		if not cells.has(PIECE):
			continue
		var at: Vector2i = cells[PIECE]
		assert_eq(plan.room_on(at, island.layout.poi_cells[HULL]), &"camarote", "seed %d: in the cabin" % seed_value)
		assert_eq(island.built.terrain.terrain_at(at), DataEnums.Terrain.WRECK_INTERIOR, "seed %d: on a sound plate" % seed_value)
		assert_true(island.built.reachable_from(island.built.solo_spawn).has(at), "seed %d: reached on foot" % seed_value)
		for pickup: Dictionary in island.built.pickups:
			assert_ne(pickup["cell"], at, "seed %d: nothing lies on it" % seed_value)
			assert_ne(pickup["item_id"], &"binoculars", "seed %d: the binoculars are in the chest, not on the floor" % seed_value)


func test_the_text_carries_no_line_and_stands_it_all_the_same() -> void:
	var island := IslandGenerator.generate(3, 5, chain, catalog)
	var text: String = IslandLayoutWriter.write(island.layout)
	assert_false(text.contains(String(PIECE)), "the ship's place says where her chest is")
	var read := IslandLayoutWriter.parse(text, catalog)
	assert_not_null(read)
	if read != null:
		assert_eq(read.set_piece_cells, island.layout.set_piece_cells)
		assert_eq(IslandLayoutWriter.digest(read), IslandLayoutWriter.digest(island.layout))


func test_a_chain_with_no_ship_stands_nothing_of_hers() -> void:
	var reef := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	assert_not_null(reef)
	if reef != null:
		assert_true(IslandGenerator.generate(1, 3, reef, catalog).layout.set_piece_cells.is_empty())


func test_a_plan_that_stands_it_in_no_room_says_so() -> void:
	var plan := chain.hull.duplicate(true) as HullPlanData
	plan.spots[&"cofre"] = Vector2i(11, 0)
	assert_true("\n".join(plan.problems()).contains("cofre_del_capitan"), "a wall is no room")
	plan.spots.erase(&"cofre")
	assert_true("\n".join(plan.problems()).contains("cofre_del_capitan"), "and no spot is none")
	assert_false(plan.set_piece_cells(Vector2i(10, 10)).has(PIECE), "with no spot it stands nowhere")


func test_three_drawers_one_each_and_always_there() -> void:
	var piece := catalog.get_entry(&"set_pieces", PIECE) as SetPieceData
	assert_not_null(piece)
	if piece == null:
		return
	var given: Dictionary[StringName, StringName] = {}
	for choice: ChoiceData in piece.choices:
		assert_eq(choice.effects.size(), 1, "%s gives one thing" % choice.id)
		assert_eq(choice.effects[0].kind, EffectData.Kind.GIVE_ITEM)
		assert_eq(choice.effects[0].target, EffectData.Target.ACTOR, "into the hands of who opens it")
		assert_eq(choice.effects[0].count, 1)
		assert_true(choice.needs.is_empty() and choice.conditions.is_empty(), "%s: a lone player opens any of the three" % choice.id)
		given[choice.id] = choice.effects[0].ref_id
	assert_eq(given, {&"prismaticos": &"binoculars", &"atarraya": &"net", &"cargador": &"cargador_solar"} as Dictionary[StringName, StringName])
	SetPieceSites.unpin_all()
	for seed_value: int in SEEDS:
		assert_true(SetPieceSites.rolled(piece, seed_value, 5), "seed %d: it stands on every run" % seed_value)
	SetPieceSites.hold_off()
	for locale: String in ["es", "en"]:
		assert_true(SetPieceRows.fits(piece, locale), "its words fit the panel (%s)" % locale)


func test_the_look_has_a_frame_for_shut_and_one_a_drawer() -> void:
	var piece := catalog.get_entry(&"set_pieces", PIECE) as SetPieceData
	var look := piece.scene.instantiate() as SetPieceProp
	add_child_autofree(look)
	look.bind(null)
	look.show_state(&"")
	assert_eq(look.frame, 0, "shut")
	assert_eq(look.hframes, piece.choices.size() + 1)
	var frames: Array[int] = []
	for choice: ChoiceData in piece.choices:
		look.show_state(choice.id)
		assert_gt(look.frame, 0, "%s: a drawer is out" % choice.id)
		assert_false(frames.has(look.frame), "%s: its own drawer" % choice.id)
		frames.append(look.frame)


func test_the_charger_wants_the_sun_and_gives_its_music_once_a_day() -> void:
	var item := catalog.get_entry(&"items", &"cargador_solar") as ItemData
	assert_eq(item.uses.size(), 1)
	var use: ItemUseData = item.uses[0]
	assert_true(ItemUser.charges(use))
	assert_false(use.spends_use, "it is never spent (Yunior may still want it)")
	assert_eq(use.effects.size(), 1)
	assert_eq(use.effects[0].meter, DataEnums.Meter.MORALE)
	assert_eq(use.effects[0].target, EffectData.Target.NEARBY_PLAYERS)
	assert_eq(use.effects[0].limit, EffectData.Limit.ONCE_PER_DAY)

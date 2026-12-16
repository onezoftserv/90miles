extends GutTest
## la-trocha-y-el-alicate (player-movement "A trail cut through the mangrove"; island-generation "Nails
## pried from the freighter"; escape-routes "Pliers make repairs quicker"; content-data "Pry data",
## "The trail's data"), with exactly 1 player, offline, on a bare session: the machete cuts the mangrove
## cell the player stands on and wears a use every ten new cells; a cut cell, or the machete in hand,
## lets a player wade at the trail's share instead of half; the pliers pry two nails a pull out of the
## freighter's plates, four pulls, and bare hands do nothing; the pliers halve a broken well's and a cut
## generator's fix. The game-shell cases are in test_la_trocha_y_el_alicate_solo.gd, the network's in
## test_la_trocha_y_el_alicate_net.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const T := DataEnums.Terrain
const C := DataEnums.Capability
const HULL: StringName = &"casco_carguero"

var session: CoopSession
var me: PlayerBody
var words: HudText


func before_each() -> void:
	NetManager.start_solo()
	words = HudText.load_default()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	me.meters.energy = 80.0


func after_each() -> void:
	NetManager.leave()


func _slot_of(item_id: StringName) -> int:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _take_in_hand(item_id: StringName) -> int:
	me.inventory.add(item_id, 1)
	me.held_slot = _slot_of(item_id)
	return me.held_slot


func _uses_left(item_id: StringName) -> int:
	var slot: int = _slot_of(item_id)
	return me.inventory.slots[slot].uses_left if slot >= 0 else -1


# A 12x3 strip of mangrove with a row of beach above it, the keeper of it in the session.
func _roots() -> TrochaKeeper:
	var ground := GridTerrain.new()
	for x: int in 12:
		ground.cells[Vector2i(x, 0)] = T.BEACH
		for y: int in range(1, 4):
			ground.cells[Vector2i(x, y)] = T.MANGROVE
	return TrochaKeeper.furnish(session, ground)


func _stand_on(cell: Vector2i) -> void:
	me.global_position = IslandLayout.cell_center(cell)


func _hull() -> PoiData:
	return GameState.content.get_entry(&"pois", HULL) as PoiData


func _pry_spot() -> PrySpot:
	var spot := PrySpot.new()
	spot.name = PrySpot.NAME_PREFIX + String(HULL)
	session.add_child(spot)
	spot.setup(session, _hull())
	spot.position = me.position
	return spot


# --- data ---------------------------------------------------------------------------------------

func test_the_data_ships() -> void:
	var tuning := TrochaTuning.standard()
	assert_eq(tuning.problems(), PackedStringArray(), "the trail's tuning is sound")
	assert_eq(tuning.capability, C.CUT_PATH, "the machete's path")
	assert_eq(tuning.cut_terrain, T.MANGROVE)
	assert_almost_eq(tuning.trail_ground_factor, 0.8, 0.0001)
	assert_eq(tuning.cells_per_use, 10)
	var machete := GameState.content.get_entry(&"items", &"machete") as ItemData
	assert_true(machete.capabilities.has(tuning.capability), "the machete cuts it")
	var pry: PryData = _hull().pry
	assert_not_null(pry, "the freighter's hull names its nails")
	assert_eq(pry.item_id, &"nails")
	assert_eq(pry.per_pull, 2)
	assert_eq(pry.pulls, 4)
	var pliers := GameState.content.get_entry(&"items", &"pliers") as ItemData
	var verb := ToolVerbTable.standard().verb_for(pry.tool_kind, pliers.capabilities)
	assert_not_null(verb, "the pliers have a verb on the plates")
	assert_eq(verb.capability, C.PRY_NAILS)
	assert_almost_eq(verb.hold_time_s, 4.0, 0.0001)
	assert_eq(verb.wear, 1)
	var repair := ToolVerbTable.standard().verb_for(ToolVerbs.REPAIR_KIND, pliers.capabilities)
	assert_not_null(repair, "and on repairs")
	assert_eq(repair.capability, C.REPAIR)
	assert_eq(repair.wear, 0, "quicker repairs never wear them")
	assert_null(ToolVerbTable.standard().verb_for(pry.tool_kind, machete.capabilities), "a machete pries nothing")


func test_the_content_check_wants_a_sound_pry() -> void:
	assert_eq(ContentValidator._check_pry("pois/casco_carguero", _hull()), PackedStringArray(), "the shipped hull is sound")
	var poi := _hull().duplicate() as PoiData
	poi.pry = PryData.new()
	poi.pry.item_id = &""
	poi.pry.per_pull = 0
	poi.pry.pulls = 0
	poi.pry.tool_kind = &"no_such_kind"
	assert_eq(ContentValidator._check_pry("pois/x", poi).size(), 4, "no item, no count, no pulls, no tool for it")


# --- the trail ----------------------------------------------------------------------------------

func test_no_mangrove_no_keeper() -> void:
	var ground := GridTerrain.new()
	ground.cells[Vector2i(0, 0)] = T.BEACH
	assert_null(TrochaKeeper.furnish(session, ground), "nothing to cut")
	assert_almost_eq(TrochaKeeper.speed_factor(me, Vector2i(0, 0), T.MANGROVE), 1.0, 0.0001, "and no keeper changes no speed")


func test_bare_hands_cut_nothing_and_wade_at_half() -> void:
	var keeper := _roots()
	assert_not_null(keeper)
	_stand_on(Vector2i(3, 2))
	keeper.advance()
	assert_false(keeper.is_cut(Vector2i(3, 2)), "no machete, no trail")
	assert_almost_eq(TrochaKeeper.speed_factor(me, Vector2i(3, 2), T.MANGROVE), 1.0, 0.0001, "the roots' own half")
	_take_in_hand(&"pliers")
	keeper.advance()
	assert_false(keeper.is_cut(Vector2i(3, 2)), "pliers cut no path")


func test_the_machete_cuts_where_it_stands_and_wades_at_the_trails_share() -> void:
	var keeper := _roots()
	_take_in_hand(&"machete")
	_stand_on(Vector2i(3, 2))
	assert_almost_eq(TrochaKeeper.speed_factor(me, Vector2i(3, 2), T.MANGROVE), 0.8 / 0.5, 0.0001, "with the machete the roots give way")
	watch_signals(keeper)
	keeper.advance()
	assert_true(keeper.is_cut(Vector2i(3, 2)), "cut")
	assert_signal_emitted_with_parameters(keeper, "cut", [CoopSession.HOST_ID, Vector2i(3, 2)])
	keeper.advance()
	assert_signal_emit_count(keeper, "cut", 1, "a cell is cut once")
	assert_eq(keeper.cut_by.get(CoopSession.HOST_ID, 0), 1)
	_stand_on(Vector2i(3, 0))
	keeper.advance()
	assert_false(keeper.is_cut(Vector2i(3, 0)), "the beach is not cut")
	assert_almost_eq(TrochaKeeper.speed_factor(me, Vector2i(3, 0), T.BEACH), 1.0, 0.0001, "nor slowed")
	assert_eq(keeper.sent_count, 0, "solo: nothing sent")


func test_a_cut_cell_is_quick_for_anyone_after() -> void:
	var keeper := _roots()
	var slot: int = _take_in_hand(&"machete")
	_stand_on(Vector2i(5, 1))
	keeper.advance()
	me.inventory.slots[slot].clear()
	me.held_slot = -1
	assert_almost_eq(TrochaKeeper.speed_factor(me, Vector2i(5, 1), T.MANGROVE), 1.6, 0.0001, "the trail stays cut")
	assert_almost_eq(TrochaKeeper.speed_factor(me, Vector2i(6, 1), T.MANGROVE), 1.0, 0.0001, "the roots beside it do not")
	assert_almost_eq(TrochaKeeper.speed_factor(me, Vector2i(5, 1), T.SHALLOWS), 1.0, 0.0001, "flooded by the tide it is water")


func test_the_machete_wears_a_use_every_ten_new_cells() -> void:
	var keeper := _roots()
	_take_in_hand(&"machete")
	var full: int = _uses_left(&"machete")
	for x: int in 9:
		_stand_on(Vector2i(x, 1))
		keeper.advance()
	assert_eq(_uses_left(&"machete"), full, "nine cells cost nothing yet")
	_stand_on(Vector2i(9, 1))
	keeper.advance()
	assert_eq(_uses_left(&"machete"), full - 1, "the tenth costs a use")
	for x: int in 10:
		_stand_on(Vector2i(x, 1))
		keeper.advance()
	assert_eq(_uses_left(&"machete"), full - 1, "walking the trail again costs nothing")


func test_the_dead_and_the_gone_cut_nothing() -> void:
	var keeper := _roots()
	_take_in_hand(&"machete")
	_stand_on(Vector2i(2, 3))
	me.left_island = true
	keeper.advance()
	assert_false(keeper.is_cut(Vector2i(2, 3)), "off the island")
	me.left_island = false
	me.meters.dead = true
	keeper.advance()
	assert_false(keeper.is_cut(Vector2i(2, 3)), "dead")


# --- the nails ----------------------------------------------------------------------------------

func test_bare_hands_read_what_it_takes_and_pry_nothing() -> void:
	var spot := _pry_spot()
	assert_eq(spot.left, 8, "four pulls of two")
	assert_eq(spot.prompt_id_for(me), PrySpot.PROMPT_NO_TOOL)
	assert_eq(InteractPrompt.head_text(spot, me, "E", words, "es"), "[E] Hace falta un alicate pa' despegar las planchas del casco")
	assert_almost_eq(spot.hold_time_for(me), 0.0, 0.0001, "a press does nothing")
	spot.use(me)
	assert_eq(me.inventory.count_id(&"nails"), 0)
	assert_eq(spot.left, 8)
	_take_in_hand(&"machete")
	assert_eq(spot.prompt_id_for(me), PrySpot.PROMPT_NO_TOOL, "nor a machete")


func test_the_pliers_pry_two_a_pull_four_pulls_and_wear() -> void:
	var spot := _pry_spot()
	_take_in_hand(&"pliers")
	var full: int = _uses_left(&"pliers")
	assert_eq(spot.prompt_id_for(me), &"pry_nails")
	assert_eq(InteractPrompt.head_text(spot, me, "E", words, "es"), "[E] Sacarle clavos con el alicate al casco")
	assert_eq(InteractPrompt.head_text(spot, me, "E", words, "en"), "[E] Pry nails with the pliers from the hull")
	assert_almost_eq(spot.hold_time_for(me), 4.0, 0.0001)
	spot.use(me)
	assert_eq(me.inventory.count_id(&"nails"), 2)
	assert_eq(spot.left, 6)
	assert_eq(_uses_left(&"pliers"), full - 1, "a pull wears the pliers")
	assert_eq(spot.heads_shown(), 3)
	for i: int in 3:
		spot.use(me)
	assert_eq(me.inventory.count_id(&"nails"), 8)
	assert_true(spot.is_stripped())
	assert_eq(spot.heads_shown(), 0)
	assert_eq(spot.prompt_id_for(me), PrySpot.PROMPT_STRIPPED)
	assert_eq(InteractPrompt.head_text(spot, me, "E", words, "es"), "[E] Ya no quedan clavos en el casco")
	spot.use(me)
	assert_eq(me.inventory.count_id(&"nails"), 8, "nothing more")
	assert_eq(spot.pulled, 4)


# --- repairs ------------------------------------------------------------------------------------

func test_the_pliers_halve_a_repair_hold_and_nothing_else_does() -> void:
	assert_almost_eq(ToolVerbs.repair_share(me), 1.0, 0.0001, "bare hands")
	_take_in_hand(&"machete")
	assert_almost_eq(ToolVerbs.repair_share(me), 1.0, 0.0001, "a machete")
	_take_in_hand(&"pliers")
	assert_almost_eq(ToolVerbs.repair_share(me), 0.5, 0.0001, "the pliers")


func test_a_broken_well_is_fixed_in_half_the_hold_with_pliers() -> void:
	var well := Well.new()
	session.add_child(well)
	well.setup(session, GameState.content.get_entry(&"pois", &"lighthouse_well") as PoiData, true)
	me.inventory.add(&"rope", 1)
	assert_almost_eq(well.hold_time_for(me), 6.0, 0.0001, "the fix's own hold")
	var slot: int = _take_in_hand(&"pliers")
	assert_almost_eq(well.hold_time_for(me), 3.0, 0.0001, "half with pliers in hand")
	var pliers_uses: int = me.inventory.slots[slot].uses_left
	well.use(me)
	assert_false(well.broken, "fixed")
	assert_eq(me.inventory.slots[slot].uses_left, pliers_uses, "the pliers do not wear")


func test_a_cut_generator_is_fixed_in_half_the_hold_with_pliers() -> void:
	var generator := Generator.new()
	session.add_child(generator)
	generator.setup(session, GameState.content.get_entry(&"pois", &"planta_electrica") as PoiData)
	generator.state = Generator.State.CUT
	assert_almost_eq(generator.hold_time_for(me), 10.0, 0.0001)
	_take_in_hand(&"pliers")
	assert_almost_eq(generator.hold_time_for(me), 5.0, 0.0001)

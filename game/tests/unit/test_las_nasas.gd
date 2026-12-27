extends GutTest
## las-nasas, the content and the pure rules (no shell): Ramón's traps are an item with its own icon
## that no loot table rolls; his favours come in turn (the trap first, then the traps, asked right after
## the trap is paid and offered once to each player; a player who meets him with the four traps in hand
## hears him know them); the traps' favour takes four traps and pays three rope and La Esperanza II's
## ride (GRANT_ROUTE, which the effect lists read alike); his first reef's rule lays four traps on the
## shallows by the reef with a moray two tiles from two of them; the lay's cells (`pick_cells`,
## `guard_cells`) and its seed; and the granted boat's data, words and arrival lines. One offline
## player through the shell is in test_las_nasas_solo.gd, a host and a client in test_las_nasas_net.gd.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const RAMON: StringName = &"ramon"
const TRAP: StringName = &"nasa_de_ramon"
const NASA: StringName = &"ramon_la_nasa"
const NASAS: StringName = &"ramon_las_nasas"
const FOTO: StringName = &"ramon_la_foto"
const BOAT: StringName = &"esperanza_nasas"
const OFFER: Array[StringName] = [&"ramon_las_nasas_offer_1", &"ramon_las_nasas_offer_2"]
const OFFER_HELD: Array[StringName] = [&"ramon_las_nasas_offer_held_1", &"ramon_las_nasas_offer_held_2"]
const NASA_DONE: Array[StringName] = [&"ramon_la_nasa_done_1", &"ramon_la_nasa_done_2", &"ramon_la_nasa_done_teach", &"ramon_la_nasa_done_3"]
const DONE: Array[StringName] = [&"ramon_las_nasas_done_1", &"ramon_las_nasas_done_2", &"ramon_las_nasas_done_3"]
const SHALLOWS: DataEnums.Terrain = DataEnums.Terrain.SHALLOWS


func _npc() -> NpcData:
	return GameState.content.get_entry(&"npcs", RAMON) as NpcData


func _quest(id: StringName) -> QuestData:
	for quest: QuestData in _npc().quests:
		if quest.id == id:
			return quest
	return null


func _talk() -> NpcTalk:
	return NpcTalk.create(_npc(), GameState.content, 5)


func _body() -> PlayerBody:
	var body := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	PeopleRig.empty_hands(body)
	return body


func _first_reef_rule() -> NpcSpawnRuleData:
	for rule: NpcSpawnRuleData in _npc().spawn_rules:
		if rule.chain_ids.has(&"reef_traps"):
			return rule
	return null


# A map of `size` cells, all deep water but for the rects of `paint` ([Rect2i, Terrain] pairs, in order).
func _map(size: Vector2i, paint: Array) -> IslandLayout:
	var built := IslandLayout.new()
	built.size = size
	built.terrain.fill_rect(Rect2i(Vector2i.ZERO, size), DataEnums.Terrain.DEEP)
	for pair: Array in paint:
		built.terrain.fill_rect(pair[0] as Rect2i, pair[1] as DataEnums.Terrain)
	return built


# A reef edge: beach above row 10, a band of shallows on rows 10 to 13, reef flat on row 14, deep below.
func _reef_edge() -> IslandLayout:
	return _map(Vector2i(40, 24), [
		[Rect2i(0, 0, 40, 10), DataEnums.Terrain.BEACH],
		[Rect2i(0, 10, 40, 4), SHALLOWS],
		[Rect2i(0, 14, 40, 1), DataEnums.Terrain.REEF_FLAT],
	])


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# --- the traps -------------------------------------------------------------------------------------

func test_the_trap_is_an_item_with_its_own_icon_no_loot_table_rolls() -> void:
	var item := GameState.content.get_entry(&"items", TRAP) as ItemData
	assert_not_null(item, "resources/items/nasa_de_ramon.tres")
	if item == null:
		return
	assert_eq(item.category, ItemData.Category.MATERIAL)
	assert_eq(item.spawn_weight, 0.0, "no loot table rolls it: his rule lays it at the ask")
	assert_eq(item.stack_size, 4, "the four in one slot")
	assert_eq(item.weight, 2.5, "heavy and dripping")
	assert_true(item.uses.is_empty(), "no use: it is his")
	assert_eq(TradeValues.standard().value_of(item), 0, "and nobody buys it")
	assert_not_null(item.sprite, "its own icon")
	assert_eq([item.get_display_name("es"), item.get_display_name("en")], ["Nasa de Ramón", "Ramón's trap"])
	assert_false(item.description_es.is_empty() or item.description_en.is_empty())
	var tuning := load("res://resources/crafting_tuning.tres") as CraftingTuning
	assert_eq(tuning.harvest_hold(&"nasas_ramon", TRAP), 4.0, "a trap is hauled in four seconds")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_his_first_reef_lays_four_traps_by_the_reef_and_two_morays_at_the_ask() -> void:
	var rule := _first_reef_rule()
	assert_not_null(rule, "his first reef's rule")
	if rule == null:
		return
	assert_eq(rule.lays_for, NASAS, "it lays for the traps' favour")
	assert_eq(rule.lays.size(), 2)
	if rule.lays.size() != 2:
		return
	var traps: SpawnEntryData = rule.lays[0]
	assert_eq([traps.kind, traps.ref_id, traps.count], [SpawnEntryData.Kind.ITEM, TRAP, Vector2i(4, 4)])
	assert_eq(traps.on_terrain, [SHALLOWS] as Array[DataEnums.Terrain], "in the shallows")
	assert_eq(traps.beside_terrain, [DataEnums.Terrain.DEEP, DataEnums.Terrain.REEF_FLAT, DataEnums.Terrain.CORAL] as Array[DataEnums.Terrain], "at the reef's edge")
	assert_eq([traps.within_tiles, traps.apart_tiles, traps.group], [14, 4, &"nasas_ramon"])
	var morays: SpawnEntryData = rule.lays[1]
	assert_eq([morays.kind, morays.ref_id, morays.count, morays.within_tiles], [SpawnEntryData.Kind.CREATURE, &"morena", Vector2i(2, 2), 2])
	assert_not_null(GameState.content.get_entry(&"creatures", &"morena"))
	# ramon-manglar: the mangrove's island-3 rule lays the same favour by the roots
	# (test_ramon_manglar.gd); el-reparto: so does the rocky key's island-3 rule, with the reef's own
	# rows (test_ramon_piedra.gd); his cove and last-island rules lay nothing.
	for other: NpcSpawnRuleData in _npc().spawn_rules:
		if other != rule and not other.chain_ids.has(&"mangrove_maze") and not other.chain_ids.has(&"rock_colony"):
			assert_true(other.lays.is_empty(), "his other rules lay nothing")


# --- the favours, in turn --------------------------------------------------------------------------

func test_the_traps_favour_takes_four_and_pays_rope_and_the_boat() -> void:
	var npc := _npc()
	# las-nasas (2026-12-13): his list is the trap, the traps, then the photo.
	assert_eq(npc.quests.size(), 3)
	var ids: Array[StringName] = []
	for quest: QuestData in npc.quests:
		ids.append(quest.id)
	assert_eq(ids, [NASA, NASAS, FOTO] as Array[StringName], "the trap stays first, the photo last")
	var favour := _quest(NASAS)
	assert_eq([favour.name_es, favour.name_en], ["Las nasas", "The traps"])
	assert_eq(favour.steps.size(), 1)
	var asks: ConditionData = favour.steps[0].conditions[0]
	assert_eq([asks.kind, asks.ref_id, roundi(asks.amount), asks.scope], [ConditionData.Kind.HAS_ITEM, TRAP, 4, ConditionData.Scope.ACTOR])
	var takes: EffectData = favour.steps[0].on_complete[0]
	assert_eq([takes.kind, takes.ref_id, takes.count], [EffectData.Kind.TAKE_ITEM, TRAP, 4])
	var pays: Array = []
	for effect: EffectData in favour.rewards:
		pays.append([effect.kind, effect.ref_id, effect.count])
	assert_eq(pays, [[EffectData.Kind.GIVE_ITEM, &"rope", 3], [EffectData.Kind.GRANT_ROUTE, BOAT, 1]])
	assert_true(EffectApplier.INTERPRETED.has(EffectData.Kind.GRANT_ROUTE), "an effect anywhere grants a route")
	assert_true(EffectLine.HANDLED.has(EffectData.Kind.GRANT_ROUTE), "and the card says nothing of it")


func test_he_asks_the_traps_right_after_the_trap_is_paid_and_once_to_each() -> void:
	var talk := _talk()
	var body := _body()
	var met: Dictionary = talk.talk(1, true, body)
	assert_eq(met["lines"].slice(-2), [&"ramon_la_nasa_offer_1", &"ramon_la_nasa_offer_2"] as Array[StringName], "the trap first")
	assert_eq(met["asked"], &"", "the first favour is no ask in turn")
	assert_null(talk.asked_in_turn(), "nothing in turn before the trap is done")
	body.inventory.add(&"driftwood", 2)
	var paid: Dictionary = talk.talk(1, true, body)
	assert_eq(paid["quest"], NASA)
	assert_eq(paid["lines"], NASA_DONE + OFFER, "the trap's thanks, then the traps' ask")
	assert_eq(paid["asked"], NASAS)
	assert_eq(talk.asked_in_turn(), _quest(NASAS))
	assert_true(talk.was_asked(NASAS))
	assert_true(talk.has_heard(NASAS, 1))
	assert_false(talk.was_asked(FOTO), "the photo is never asked in turn")
	var again: Dictionary = talk.talk(1, false, body)
	assert_eq(again["asked"], &"", "asked once")
	assert_eq(again["lines"].size(), 2, "a chat line, then one about the open traps")
	assert_string_starts_with(String(again["lines"][0]), "ramon_chat_")
	assert_string_starts_with(String(again["lines"][1]), "ramon_las_nasas_active_")
	# Another player who never heard it: met after the trap, then asked on their next talk.
	var other := _body()
	var second_met: Dictionary = talk.talk(2, true, other)
	assert_eq(second_met["lines"].slice(-1), [&"ramon_la_nasa_met_after_1"] as Array[StringName], "the trap done by someone else")
	assert_false(talk.has_heard(NASAS, 2))
	var second_asked: Dictionary = talk.talk(2, true, other)
	assert_eq(second_asked["lines"], OFFER, "the ask alone")
	assert_eq(second_asked["asked"], NASAS)
	assert_true(talk.has_heard(NASAS, 2))


func test_four_traps_pay_the_favour_and_his_talk_closes_on_the_boat() -> void:
	var talk := _talk()
	var body := _body()
	talk.talk(1, false, body)
	talk.set_done(NASA, true)
	assert_eq(talk.talk(1, false, body)["lines"], OFFER)
	body.inventory.add(TRAP, 3)
	assert_null(talk.payable(body), "three traps are not his four")
	var short: Dictionary = talk.talk(1, true, body)
	assert_false(short["paid"])
	assert_string_starts_with(String(short["lines"][-1]), "ramon_las_nasas_active_", "three: he waits for the fourth")
	body.inventory.add(TRAP, 1)
	assert_eq(talk.payable(body), _quest(NASAS))
	assert_eq(talk.prompt_text("es", true, talk.payable(body)), "Darle las nasas a Ramón")
	assert_eq(talk.prompt_text("en", true, talk.payable(body)), "Give Ramón the traps")
	var paid: Dictionary = talk.talk(1, true, body)
	assert_eq(paid["quest"], NASAS)
	assert_eq(paid["lines"], DONE)
	assert_eq(paid["asked"], &"", "the photo is never asked in turn")
	assert_true(talk.is_done(NASAS))
	assert_eq(talk.done_flag(_quest(NASAS)), &"ramon_las_nasas_done")
	assert_null(talk.asked_in_turn())
	var after: Dictionary = talk.talk(1, false, body)
	assert_eq(after["lines"].size(), 2, "a chat line, then one about the boat")
	assert_string_starts_with(String(after["lines"][1]), "ramon_las_nasas_after_")
	assert_false(after["lines"].has(&"ramon_la_foto_offer_1"), "the photo is a favour taken by hand, never asked")


func test_a_first_meeting_with_the_four_traps_knows_them() -> void:
	var talk := _talk()
	talk.set_done(NASA, true)
	var body := _body()
	body.inventory.add(TRAP, 4)
	var met: Dictionary = talk.talk(3, true, body)
	assert_true(met["first"])
	assert_false(met["paid"], "a first talk never takes them")
	assert_eq(met["lines"].slice(-2), OFFER_HELD, "his greeting, then he knows his knot")
	assert_eq(met["asked"], NASAS)
	assert_eq(body.inventory.count_id(TRAP), 4)
	assert_eq(talk.talk(3, true, body)["quest"], NASAS, "the next hold pays them (the keeper takes the traps: test_las_nasas_solo.gd)")


func test_the_lines_fit_and_speak_cuban() -> void:
	assert_true(PeopleRig.new(self, "test_las_nasas").check_dialogue(&"ramon_talk", RAMON) > 0)
	var talk := _talk()
	for state: StringName in [&"ramon_las_nasas_offer", &"ramon_las_nasas_active", &"ramon_las_nasas_done", &"ramon_las_nasas_after", &"ramon_las_nasas_prompt"]:
		assert_false(talk.state_lines(state, 1).is_empty(), String(state))
	for state: StringName in [&"watched_ramon_las_nasas_offer", &"watched_ramon_las_nasas_active", &"watched_ramon_las_nasas_done"]:
		assert_false(talk.state_lines(state, 1).is_empty(), "%s: he whispers it while the inspector watches" % state)


# --- the lay ---------------------------------------------------------------------------------------

func test_the_traps_go_on_the_shallows_by_the_reef_within_reach_and_apart() -> void:
	var built := _reef_edge()
	var entry: SpawnEntryData = _first_reef_rule().lays[0]
	var anchor := Vector2i(20, 8)
	var taken: Array[Vector2i] = [Vector2i(20, 13)]
	var cells: Array[Vector2i] = FavourLays.pick_cells(built, entry, anchor, taken, 4, _rng(11))
	assert_eq(cells.size(), 4)
	for cell: Vector2i in cells:
		assert_eq(built.terrain.cells[cell], SHALLOWS, "%s in the shallows" % cell)
		assert_eq(cell.y, 13, "%s beside the reef flat" % cell)
		assert_lte(_chebyshev(cell, anchor), 14, "within his reach")
		assert_false(taken.has(cell), "never a taken cell")
	for i: int in cells.size():
		for j: int in range(i + 1, cells.size()):
			assert_gte(Vector2(cells[i] - cells[j]).length(), 4.0, "%s and %s apart" % [cells[i], cells[j]])
	assert_eq(FavourLays.pick_cells(built, entry, anchor, taken, 4, _rng(11)), cells, "the same seed lays the same cells")
	assert_ne(FavourLays.pick_cells(built, entry, anchor, taken, 4, _rng(12)), cells, "another seed, other cells")
	assert_eq(FavourLays.pick_cells(built, entry, anchor, taken, 0, _rng(11)), [] as Array[Vector2i])
	assert_eq(FavourLays.pick_cells(null, entry, anchor, taken, 4, _rng(11)), [] as Array[Vector2i])


func test_with_no_reef_beside_the_traps_still_go_down_then_without_the_spacing() -> void:
	# A lagoon: shallows ringed by beach, no reef or deep water beside any of it.
	var lagoon := _map(Vector2i(30, 30), [
		[Rect2i(0, 0, 30, 30), DataEnums.Terrain.BEACH],
		[Rect2i(10, 10, 8, 8), SHALLOWS],
	])
	var entry: SpawnEntryData = _first_reef_rule().lays[0]
	var anchor := Vector2i(14, 8)
	var cells: Array[Vector2i] = FavourLays.pick_cells(lagoon, entry, anchor, [] as Array[Vector2i], 4, _rng(3))
	assert_eq(cells.size(), 4, "laid without the side terrain")
	for cell: Vector2i in cells:
		assert_eq(lagoon.terrain.cells[cell], SHALLOWS)
	# A pond of four shallows in a row: no two four tiles apart, so the spacing goes too.
	var pond := _map(Vector2i(30, 30), [
		[Rect2i(0, 0, 30, 30), DataEnums.Terrain.BEACH],
		[Rect2i(12, 12, 4, 1), SHALLOWS],
	])
	var close: Array[Vector2i] = FavourLays.pick_cells(pond, entry, Vector2i(14, 10), [] as Array[Vector2i], 4, _rng(3))
	assert_eq(close.size(), 4, "laid without the spacing")
	# No shallows in reach: as many as fit, here none.
	var dry := _map(Vector2i(30, 30), [[Rect2i(0, 0, 30, 30), DataEnums.Terrain.BEACH]])
	assert_eq(FavourLays.pick_cells(dry, entry, Vector2i(14, 14), [] as Array[Vector2i], 4, _rng(3)), [] as Array[Vector2i])


func test_each_moray_lies_two_tiles_from_its_trap() -> void:
	var built := _reef_edge()
	var entry: SpawnEntryData = _first_reef_rule().lays[1]
	var items: Array[Vector2i] = [Vector2i(5, 13), Vector2i(12, 13), Vector2i(19, 13), Vector2i(26, 13)]
	var taken: Array[Vector2i] = items.duplicate()
	var cells: Array[Vector2i] = FavourLays.guard_cells(built, entry, items, taken, 2, _rng(5))
	assert_eq(cells.size(), 2, "two morays")
	for k: int in cells.size():
		assert_eq(_chebyshev(cells[k], items[k]), 2, "beside trap %d, two tiles off: it can be hauled from the far side" % k)
		assert_true([SHALLOWS, DataEnums.Terrain.REEF_FLAT, DataEnums.Terrain.CORAL].has(built.terrain.cells[cells[k]]), "in the water by the reef")
		assert_false(items.has(cells[k]), "never on a trap")
	assert_eq(FavourLays.guard_cells(built, entry, items, taken, 2, _rng(5)), cells, "the same seed, the same cells")
	assert_eq(FavourLays.guard_cells(built, entry, [] as Array[Vector2i], taken, 2, _rng(5)), [] as Array[Vector2i], "no traps, no morays")
	# Hemmed in at two tiles (every cell there taken), a moray lies nearer.
	var item := Vector2i(20, 12)
	var ring: Array[Vector2i] = [item]
	for y: int in range(item.y - 2, item.y + 3):
		for x: int in range(item.x - 2, item.x + 3):
			if _chebyshev(Vector2i(x, y), item) == 2:
				ring.append(Vector2i(x, y))
	var near: Array[Vector2i] = FavourLays.guard_cells(built, entry, [item] as Array[Vector2i], ring, 1, _rng(5))
	assert_eq(near.size(), 1)
	if near.size() == 1:
		assert_eq(_chebyshev(near[0], item), 1, "one tile off when two is full")


func test_the_lay_seed_follows_the_run_the_island_the_npc_and_the_favour() -> void:
	var seed_value: int = FavourLays.lay_seed(7, 3, RAMON, NASAS)
	assert_eq(FavourLays.lay_seed(7, 3, RAMON, NASAS), seed_value, "the same run lays the same")
	for other: int in [FavourLays.lay_seed(8, 3, RAMON, NASAS), FavourLays.lay_seed(7, 4, RAMON, NASAS), FavourLays.lay_seed(7, 3, &"papo", NASAS), FavourLays.lay_seed(7, 3, RAMON, NASA)]:
		assert_ne(other, seed_value)


# --- the boat --------------------------------------------------------------------------------------

func test_the_boat_is_la_esperanza_ii_with_no_price() -> void:
	var boat := GameState.content.get_entry(&"routes", BOAT) as RouteData
	var cove := GameState.content.get_entry(&"routes", &"esperanza_ii") as RouteData
	assert_not_null(boat, "resources/routes/esperanza_nasas.tres")
	if boat == null or cove == null:
		return
	assert_true(boat.requirements.is_empty(), "the traps were the fare")
	assert_eq(boat.starter_kind, RouteData.StarterKind.SIGHTING)
	assert_eq(boat.starter_id, cove.starter_id, "the same boat drawn")
	assert_eq([boat.capacity_mode, boat.capacity], [RouteData.CapacityMode.FIXED, 3], "she holds four and he counts himself")
	assert_true(boat.starts_discovered)
	assert_eq([boat.vessel, boat.vessel_kept_on_arrival, boat.duration_s], [cove.vessel, false, cove.duration_s], "the cove crossing's numbers")
	assert_eq(boat.offered_on_last_island, cove.offered_on_last_island, "offered where the cove boat is")
	assert_eq([boat.name_es, boat.name_en], ["La Esperanza II", "La Esperanza II"])
	var words := HudText.load_default()
	var prompt_id := StringName("route_%s" % BOAT)
	assert_eq([words.prompt_verb(prompt_id, "es"), words.prompt_label(prompt_id, "es")], ["Subir a", "La Esperanza II"])
	assert_eq([words.prompt_verb(prompt_id, "en"), words.prompt_label(prompt_id, "en")], ["Board", "La Esperanza II"])
	var arrivals := GameState.content.get_entry(&"dialogue", &"survivor_one_liners") as DialogueData
	var found: bool = false
	for state: DialogueStateData in arrivals.states:
		if state.state == BOAT:
			found = not state.lines.is_empty()
	assert_true(found, "arrival lines of its own")

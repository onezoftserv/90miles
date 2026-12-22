extends GutTest
## los-papeles-que-faltan (npcs-dialogue "The last found texts"; 1 player, offline): the four texts are
## handwritten, read by a use that spends nothing, and every page fits the card in both languages; each
## is laid where the run meets it (Ramón's libreta by his traps from island 3, the list by the tower, the menu by the tour boat); Yunior gives his notebook to
## whoever charges his phone; and a lone player lands on the lighthouse key and finds the list.

const RAMON: StringName = &"libreta_ramon"
const YUNIOR: StringName = &"cuaderno_yunior"
const LISTA: StringName = &"la_lista"
const MENU: StringName = &"menu_lancha"
const CHAIN: StringName = &"lighthouse_caridad"
const LAND_S: float = 20.0

var rig: PeopleRig = PeopleRig.new(self, "test_los_papeles_que_faltan")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	Journey.use(null)
	rig.after()


func _text(id: StringName) -> TextData:
	return GameState.content.get_entry(&"items", id) as TextData


func test_every_page_is_whole_and_fits_the_card() -> void:
	for id: StringName in [RAMON, YUNIOR, LISTA, MENU]:
		var text := _text(id)
		assert_not_null(text, "%s is a found text" % id)
		if text == null:
			continue
		assert_eq(text.generation, TextData.Generation.HANDWRITTEN)
		assert_eq(text.spawn_weight, 0.0, "%s is never a random spawn" % id)
		assert_eq(text.morale_on_first_read, 10)
		assert_eq(text.uses.size(), 1)
		assert_true(ItemUser.reads_text(text.uses[0], text), "%s is read" % id)
		assert_false(text.uses[0].spends_use, "reading %s spends nothing" % id)
		for entry: TextEntryData in text.entries:
			assert_false(entry.heading_es.is_empty() or entry.heading_en.is_empty(), "%s/%s has headings" % [id, entry.id])
			assert_false(entry.body_es.is_empty() or entry.body_en.is_empty(), "%s/%s has bodies" % [id, entry.id])
			for locale: String in ["es", "en"]:
				assert_lte(SignNote.wrap_count(Lectura.page_text(entry, locale)), SignNote.MAX_LINES, "%s/%s fits the card (%s)" % [id, entry.id, locale])


func test_each_is_laid_where_it_belongs() -> void:
	var homes: Dictionary[StringName, Array] = {}
	for page: FoundPage in FoundPageTable.standard().pages:
		var at: Array = homes.get_or_add(page.item_id, [])
		at.append(page.poi_id)
		if page.item_id == RAMON:
			assert_eq(page.from_island, 3, "from the island he stands on")
	assert_eq(homes.get(RAMON, []), [&"lobster_traps", &"hamaca_dura", &"flotsam_line"], "beside him on each look of island 3")
	assert_eq(homes.get(LISTA, []), [&"lighthouse_tower"])
	assert_eq(homes.get(MENU, []), [&"lancha_turistica"])
	assert_false(homes.has(YUNIOR), "his notebook is his to give")
	var yunior := GameState.content.get_entry(&"npcs", &"yunior") as NpcData
	assert_eq(yunior.quests[0].rewards.size(), 1)
	assert_eq(yunior.quests[0].rewards[0].ref_id, YUNIOR, "for charging his phone")


func test_solo_finds_the_list_at_the_lighthouse() -> void:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)
	var shell := rig.shell(3)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	await wait_process_frames(2)
	var found: WorldItem = null
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == LISTA:
			found = item
	assert_not_null(found, "the list lies on the key")
	if found == null:
		return
	var tower: Vector2i = shell.island.built.poi_cells[&"lighthouse_tower"]
	assert_lte(Vector2(CreatureNav.cell_of(found.position) - tower).length(), 8.0, "by the tower")
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.global_position = found.global_position
	found.interactable.use(body)
	var slot: int = body.inventory.slots.find_custom(func(held: InventorySlot) -> bool: return held.item_id == LISTA)
	assert_gte(slot, 0, "picked up")
	body.meters.morale = 50.0
	assert_true(shell.session.use_for(1, slot, 0, 0), "and read")
	assert_almost_eq(body.meters.morale, 60.0, 0.5, "+10 Ánimo the first time")

extends GutTest
## el-diario-y-el-sobre, data and logic (npcs-dialogue "Found texts", "The Special Period diary",
## "The envelope of three generations"; crafting-inventory "A found page's chance"): the two found
## texts (handwritten pages, a READ use that spends nothing, every page fits the sign-note card),
## the rows that lay them (the diary beside the mangrove's old camp; the envelope beside the keeper's
## house or that camp at 0.4, one island a run), the hammock read as the old camp, the found page's
## roll (the same for an island every time, about 40 in 100), ItemUser's read (a text with pages is
## read, spending nothing, and the session says so; one with none is nothing to do) and Lectura's
## pick modes. The runs
## through the shell are in test_el_diario_y_el_sobre_solo.gd, the host and client in _net.gd.

const DIARIO: StringName = &"diario_periodo_especial"
const SOBRE: StringName = &"sobre_tres_generaciones"
const HAMMOCK: StringName = &"hamaca_dura"
const KEEPERS_HOUSE: StringName = &"keepers_house"
const DIARY_PAGES: Array[StringName] = [&"apagon", &"milordo", &"bistec_de_toronja", &"bicicleta_china"]
const ENVELOPE_PAGES: Array[StringName] = [&"carta_1965", &"carta_1980", &"carta_1994", &"nota_2017", &"planilla"]
## The years each page's Spanish heading names (docs/LORE.md §2, §3, §4, §6).
const ENVELOPE_YEARS: Array[String] = ["1965", "1980", "1994", "2017", ""]
## The family's first names, the only names the envelope holds.
const FAMILY: Array[String] = ["Carmen", "Rafael", "Julio", "Alexis", "Daylin"]
const ROLL_SEEDS: int = 1000
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")


func after_each() -> void:
	NetManager.leave()


func _text(id: StringName) -> TextData:
	return GameState.content.get_entry(&"items", id) as TextData


func _ids(text: TextData) -> Array[StringName]:
	var ids: Array[StringName] = []
	for entry: TextEntryData in text.entries:
		ids.append(entry.id)
	return ids


# The rows of found_pages.tres that lay `item_id`.
func _rows(item_id: StringName) -> Array[FoundPage]:
	var rows: Array[FoundPage] = []
	for page: FoundPage in FoundPageTable.standard().pages:
		if page != null and page.item_id == item_id:
			rows.append(page)
	return rows


# A solo session (1 player, offline) and its player, the bag empty.
func _solo() -> Array:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.changed.emit()
	return [session, body]


# A hand-made text of three pages, a b c, with weights 1, 0 and 3.
func _abc(mode: TextData.PickMode) -> TextData:
	var text := TextData.new()
	text.id = &"abc"
	text.pick_mode = mode
	for pair: Array in [[&"a", 1.0], [&"b", 0.0], [&"c", 3.0]]:
		var entry := TextEntryData.new()
		entry.id = pair[0]
		entry.weight = pair[1]
		entry.heading_es = "Cabeza %s" % pair[0]
		entry.body_es = "Cuerpo %s" % pair[0]
		text.entries.append(entry)
	return text


func _picked(text: TextData, seen: Array, rng: RandomNumberGenerator = RandomNumberGenerator.new()) -> Array[StringName]:
	var ids: Array[StringName] = []
	for entry: TextEntryData in Lectura.pages_for(text, null, seen, rng):
		ids.append(entry.id)
	return ids


func test_the_two_texts_are_handwritten_found_texts_read_through_a_use() -> void:
	for id: StringName in [DIARIO, SOBRE]:
		var text := _text(id)
		assert_not_null(text, "%s is a found text (TextData)" % id)
		if text == null:
			continue
		assert_eq(text.category, ItemData.Category.TEXT, "%s is a text" % id)
		assert_eq(text.tags, [DataEnums.ItemTag.TEXT] as Array[DataEnums.ItemTag], "%s is tagged a text" % id)
		assert_eq(text.generation, TextData.Generation.HANDWRITTEN, "%s is handwritten (v1)" % id)
		assert_eq(text.morale_on_first_read, 10, "%s lifts Ánimo by 10 the first time" % id)
		assert_true(text.read_effects.is_empty(), "%s has no other effect" % id)
		assert_eq(text.spawn_weight, 0.0, "%s is never drawn by a tag spawn" % id)
		assert_not_null(text.sprite, "%s has its icon" % id)
		assert_false(text.name_es.is_empty() or text.name_en.is_empty() or text.description_es.is_empty() or text.description_en.is_empty())
		assert_eq(text.uses.size(), 1, "%s has one use" % id)
		if text.uses.size() != 1:
			continue
		var use: ItemUseData = text.uses[0]
		assert_eq(use.action, ItemUseData.UseAction.READ, "%s is read" % id)
		assert_false(use.spends_use, "reading %s spends nothing" % id)
		assert_true(use.effects.is_empty() and use.conditions.is_empty(), "%s's read has no effects or conditions of its own" % id)
		assert_true(ItemUser.reads_text(use, text), "ItemUser reads %s as a text" % id)
	var diario := _text(DIARIO)
	var sobre := _text(SOBRE)
	if diario == null or sobre == null:
		return
	assert_eq(diario.presentation, TextData.Presentation.DIARY)
	assert_eq(diario.pick_mode, TextData.PickMode.NEXT_UNREAD, "the diary shows a day a read")
	assert_eq(_ids(diario), DIARY_PAGES, "the diary's four days, in order")
	assert_eq(sobre.presentation, TextData.Presentation.LETTER)
	assert_eq(sobre.pick_mode, TextData.PickMode.ALL_IN_ORDER, "the envelope shows all its papers in order")
	assert_eq(_ids(sobre), ENVELOPE_PAGES, "the envelope's five papers, in order")


func test_item_user_reads_a_text_spending_nothing_and_refuses_one_with_no_pages() -> void:
	var made: Array = await _solo()
	var session: CoopSession = made[0]
	var body: PlayerBody = made[1]
	var heard: Array = []
	session.text_read.connect(func(player: PlayerBody, text_id: StringName) -> void: heard.append([player, text_id]))
	assert_eq(body.inventory.add(DIARIO, 1), 1)
	var slot: int = body.inventory.slots.find_custom(func(held: InventorySlot) -> bool: return held.item_id == DIARIO)
	assert_eq(ItemUser.check(body, slot, 0, null), ItemUser.Reason.OK, "a text with pages can be read")
	assert_true(session.use_for(CoopSession.HOST_ID, slot, 0, 0), "and is")
	assert_eq(heard, [[body, DIARIO]], "the session says who read which text")
	assert_eq(body.inventory.count_id(DIARIO), 1, "reading spends nothing")
	assert_true(session.use_for(CoopSession.HOST_ID, slot, 0, 0), "it can be read again")
	assert_eq(heard.size(), 2)
	# A text with no pages shows nothing: nothing to do (the catalog's diary, its pages put back after).
	var diario := _text(DIARIO)
	var pages: Array[TextEntryData] = diario.entries.duplicate()
	diario.entries.clear()
	assert_eq(ItemUser.check(body, slot, 0, null), ItemUser.Reason.NOTHING_TO_DO, "a text with no pages is nothing to do")
	assert_false(session.use_for(CoopSession.HOST_ID, slot, 0, 0))
	diario.entries = pages
	assert_eq(heard.size(), 2, "and the session heard of no read")
	assert_eq(diario.entries.size(), DIARY_PAGES.size(), "the diary's pages are back")


func test_every_page_has_both_languages_and_fits_the_sign_note_card() -> void:
	for id: StringName in [DIARIO, SOBRE]:
		var text := _text(id)
		if text == null:
			fail_test("no %s" % id)
			continue
		for entry: TextEntryData in text.entries:
			var name: String = "%s/%s" % [id, entry.id]
			assert_false(entry.heading_es.is_empty() or entry.heading_en.is_empty(), "%s has both headings" % name)
			assert_false(entry.body_es.is_empty() or entry.body_en.is_empty(), "%s has both bodies" % name)
			assert_true(entry.body_es_soft.is_empty() and entry.body_en_soft.is_empty(), "%s swears nowhere, so it has no soft body" % name)
			assert_true(entry.conditions.is_empty(), "%s shows to any reader" % name)
			for locale: String in ["es", "en"]:
				var page: String = Lectura.page_text(entry, locale)
				assert_lte(SignNote.wrap_count(page), SignNote.MAX_LINES, "%s fits the card (%s)" % [name, locale])


func test_the_diary_is_1993_and_the_envelope_holds_its_years_and_first_names_only() -> void:
	var diario := _text(DIARIO)
	var sobre := _text(SOBRE)
	if diario == null or sobre == null:
		fail_test("missing texts")
		return
	for entry: TextEntryData in diario.entries:
		assert_string_contains(entry.heading_es, "1993", "a 1993 day")
		assert_string_contains(entry.heading_en, "1993", "a 1993 day")
	for index: int in sobre.entries.size():
		var entry: TextEntryData = sobre.entries[index]
		if not ENVELOPE_YEARS[index].is_empty():
			assert_string_contains(entry.heading_es, ENVELOPE_YEARS[index], "%s's year" % entry.id)
	# Every letter names one of the family, by first name.
	for entry: TextEntryData in sobre.entries:
		var named: bool = false
		for first_name: String in FAMILY:
			named = named or entry.body_es.contains(first_name)
		assert_true(named, "%s names one of the family" % entry.id)


func test_the_rows_lay_the_diary_beside_the_old_camp_and_the_envelope_at_forty_percent() -> void:
	var diary_rows: Array[FoundPage] = _rows(DIARIO)
	assert_eq(diary_rows.size(), 1, "one row lays the diary")
	if diary_rows.size() == 1:
		var row: FoundPage = diary_rows[0]
		assert_eq(row.poi_id, HAMMOCK, "beside the hardwood hammock")
		assert_eq(row.chance, 1.0, "always")
		assert_eq(row.islands_per_run, 1)
		assert_false(row.scaled_by_finds, "one diary, whoever travels with the party")
		assert_eq(row.from_island, 1)
		assert_eq(row.while_flag, &"")
	var places: Array[StringName] = []
	for row: FoundPage in _rows(SOBRE):
		places.append(row.poi_id)
		assert_almost_eq(row.chance, 0.4, 0.0001, "the envelope's 40%% beside %s" % row.poi_id)
		assert_eq(row.islands_per_run, 1, "the rows share one island a run")
		assert_false(row.scaled_by_finds, "a family's one envelope")
		assert_eq(row.while_flag, &"")
	assert_eq(places.size(), 2, "two rows lay the envelope")
	assert_has(places, HAMMOCK, "one beside the old camp")
	assert_has(places, KEEPERS_HOUSE, "one beside the keeper's house")


func test_the_hammock_reads_as_the_old_camp() -> void:
	var hammock := GameState.content.get_entry(&"pois", HAMMOCK) as PoiData
	assert_not_null(hammock)
	if hammock == null:
		return
	assert_string_contains(hammock.description_es, "campamento")
	assert_string_contains(hammock.description_en, "camp")
	assert_string_contains(hammock.description_es, "hamaca podrida", "the rotten hammock is what is left of it")


func test_a_page_with_odds_rolls_the_same_for_an_island_and_comes_up_about_40_in_100() -> void:
	var page := FoundPage.new()
	page.item_id = SOBRE
	page.poi_id = HAMMOCK
	page.chance = 0.4
	var up: int = 0
	var unstable: int = 0
	var other_island_differs: int = 0
	for run_seed: int in range(1, ROLL_SEEDS + 1):
		var first: bool = FoundPages.comes_up(page, run_seed, 3)
		if FoundPages.comes_up(page, run_seed, 3) != first:
			unstable += 1
		if FoundPages.comes_up(page, run_seed, 4) != first:
			other_island_differs += 1
		if first:
			up += 1
	assert_eq(unstable, 0, "an island rolls the same every time")
	assert_between(up, 350, 450, "about 40 in 100 (%d)" % up)
	assert_gt(other_island_differs, 0, "another island rolls on its own")
	var keepers := page.duplicate() as FoundPage
	keepers.poi_id = KEEPERS_HOUSE
	var same: int = 0
	for run_seed: int in range(1, 201):
		if FoundPages.comes_up(keepers, run_seed, 3) == FoundPages.comes_up(page, run_seed, 3):
			same += 1
	assert_lt(same, 200, "each place rolls on its own")
	page.chance = 1.0
	assert_true(FoundPages.comes_up(page, 7, 3), "chance 1 always")
	page.chance = 0.0
	assert_false(FoundPages.comes_up(page, 7, 3), "chance 0 never")
	assert_false(FoundPages.comes_up(null, 7, 3))


func test_all_in_order_shows_every_page() -> void:
	assert_eq(_picked(_abc(TextData.PickMode.ALL_IN_ORDER), []), [&"a", &"b", &"c"] as Array[StringName])


func test_next_unread_shows_a_page_a_read_and_starts_over() -> void:
	var text := _abc(TextData.PickMode.NEXT_UNREAD)
	assert_eq(_picked(text, []), [&"a"] as Array[StringName])
	assert_eq(_picked(text, [&"a"]), [&"b"] as Array[StringName])
	assert_eq(_picked(text, [&"a", &"b"]), [&"c"] as Array[StringName])
	assert_eq(_picked(text, [&"c", &"a"]), [&"b"] as Array[StringName], "the first one not read")
	assert_eq(_picked(text, [&"a", &"b", &"c"]), [&"a"] as Array[StringName], "all read: the first again")


func test_random_one_draws_by_weight_and_never_a_page_of_weight_0() -> void:
	var text := _abc(TextData.PickMode.RANDOM_ONE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 90
	var counts: Dictionary[StringName, int] = {&"a": 0, &"b": 0, &"c": 0}
	for _i: int in 400:
		var picked: Array[StringName] = _picked(text, [], rng)
		assert_eq(picked.size(), 1)
		if picked.size() == 1:
			counts[picked[0]] += 1
	assert_eq(counts[&"b"], 0, "weight 0 never shows")
	assert_between(counts[&"a"], 60, 140, "a quarter of the draws (%d)" % counts[&"a"])
	for entry: TextEntryData in text.entries:
		entry.weight = 0.0
	assert_eq(_picked(text, [], rng), [] as Array[StringName], "nothing to draw")


func test_a_page_shows_its_heading_then_its_body_in_the_readers_language() -> void:
	var entry := TextEntryData.new()
	entry.id = &"x"
	entry.heading_es = "8 de marzo"
	entry.heading_en = "8 March"
	entry.body_es = "Hoy no hubo corriente."
	entry.body_en = "No power today."
	assert_eq(Lectura.page_text(entry, "es"), "8 de marzo\nHoy no hubo corriente.")
	assert_eq(Lectura.page_text(entry, "en"), "8 March\nNo power today.")
	entry.heading_es = ""
	entry.heading_en = ""
	assert_eq(Lectura.page_text(entry, "es"), "Hoy no hubo corriente.", "no heading, no first line")
	assert_eq(Lectura.page_text(null, "es"), "")

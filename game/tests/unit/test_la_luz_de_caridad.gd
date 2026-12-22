extends GutTest
## la-luz-de-caridad: the data and the pure rules (island-generation "What a chain variant changes", "The
## dark lighthouse's lamp"; npcs-dialogue "Caridad's list", "Alfredo at the dark house", "The found letter
## and the captain"; crafting-inventory "A found page of a chain variant"; content-data "The chain variant
## condition"; crossing "The unkept lamp's beam"; endings-progression "The dark lighthouse in the ending").

const DARK: StringName = &"apagado"
const LIST: StringName = &"lista_de_caridad"
const LETTER: StringName = &"carta_de_caridad"
const LAMP_FLAG: StringName = &"faro_prendido"
const FOUND_FLAG: StringName = &"caridad_carta_hallada"
const LANDINGS: Array[int] = [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO, DataEnums.Ending.EL_NINO]


func _line_es(id: StringName, dialogue_id: StringName = &"caridad_talk") -> String:
	var dialogue := GameState.content.get_entry(&"dialogue", dialogue_id) as DialogueData
	for state: DialogueStateData in dialogue.states:
		for line: DialogueLineData in state.lines:
			if line.id == id:
				return line.text_es
	return "no line %s" % id


func _pages(ending: int, raw: Array[StringName]) -> Array[String]:
	var flags: Dictionary[StringName, bool] = {}
	for flag: StringName in raw:
		flags[flag] = true
	var texts: Array[String] = []
	for page: Dictionary in EndingScene.pages(ending, GameState.content, "es", {}, DataEnums.Vessel.RAFT, 0, flags):
		texts.append(String(page["text"]))
	return texts


func test_the_list_is_four_pages_read_in_order_that_fit_the_card() -> void:
	var text := GameState.content.get_entry(&"items", LIST) as TextData
	assert_not_null(text)
	if text == null:
		return
	assert_eq(text.pick_mode, TextData.PickMode.ALL_IN_ORDER)
	assert_eq(text.entries.size(), 4)
	for entry: TextEntryData in text.entries:
		assert_false(entry.body_es.is_empty() or entry.body_en.is_empty(), "%s in both languages" % entry.id)
		# She writes a teacher's standard Spanish: none of the spoken contractions.
		for spoken: String in ["pa'", "'tá", "na'", "to'"]:
			assert_false(entry.body_es.contains(spoken), "%s spells it whole" % entry.id)
		for locale: String in ["es", "en"]:
			assert_lte(SignNote.wrap_count(Lectura.page_text(entry, locale)), SignNote.MAX_LINES, "%s fits (%s)" % [entry.id, locale])
	assert_string_contains(text.entries[3].body_es, "bidón", "the last page says what the lamp takes")


func test_both_things_lie_only_on_the_dark_lighthouse() -> void:
	var rows: Array[StringName] = []
	for page: FoundPage in FoundPageTable.standard().pages:
		if page.variant_id.is_empty():
			assert_false(page.item_id in [LIST, LETTER], "no other row lays them")
			continue
		assert_eq(page.variant_id, DARK)
		assert_eq(page.poi_id, &"keepers_house")
		assert_eq(page.islands_per_run, 1)
		assert_false(page.scaled_by_finds)
		rows.append(page.item_id)
	assert_eq(rows, [LIST, LETTER] as Array[StringName])


func test_the_lamp_is_the_towers_and_only_the_dark_islands() -> void:
	var tower := GameState.content.get_entry(&"pois", &"lighthouse_tower") as PoiData
	var lamp: GeneratorData = tower.generator
	assert_not_null(lamp)
	assert_eq([lamp.variant_id, lamp.start_flag, lamp.night_flag, lamp.fuel_item_id], [DARK, LAMP_FLAG, &"", &"bidon"])
	assert_true(lamp.fuel_in_hand, "anyone else climbs the tower")
	assert_false(lamp.stoppable)
	var jug := GameState.content.get_entry(&"items", &"bidon") as ItemData
	assert_almost_eq(lamp.run_s_for(jug.durability), 5.0 * DayClock.DAY_S, 0.01, "a jug is five days, as the list says")
	assert_eq(ContentValidator._check_generator(GameState.content, "pois/lighthouse_tower", tower), PackedStringArray())


func test_either_lamp_lights_the_beam() -> void:
	var tuning := EstrechoTuning.standard()
	var record := RunRecord.new()
	assert_false(tuning.lit_by(record))
	record.set_flag(LAMP_FLAG)
	assert_true(tuning.lit_by(record), "the lamp the party lit")
	var kept := RunRecord.new()
	kept.set_flag(&"caridad_lamp")
	assert_true(tuning.lit_by(kept), "Caridad's")


func test_the_endings_tell_the_unkept_lamp_and_the_found_letter() -> void:
	var lamp: String = _line_es(&"caridad_ending_lamp_unkept")
	var lamp_back: String = _line_es(&"caridad_ending_lamp_unkept_devuelto")
	var letter: String = _line_es(&"caridad_ending_letter_found")
	var letter_back: String = _line_es(&"caridad_ending_letter_found_devuelto")
	for ending: int in LANDINGS:
		var pages: Array[String] = _pages(ending, [LAMP_FLAG, FOUND_FLAG])
		assert_eq([pages.count(lamp), pages.count(letter), pages.count(lamp_back), pages.count(letter_back)], [1, 1, 0, 0], "ending %d" % ending)
		var only_letter: Array[String] = _pages(ending, [FOUND_FLAG])
		assert_true(only_letter.has(letter) and not only_letter.has(lamp), "the letter needs no lamp")
		var none: Array[String] = _pages(ending, [])
		assert_false(none.has(lamp) or none.has(letter))
		# Nothing that a living Caridad says or does.
		for line_id: StringName in [&"caridad_ending_credits_todos", &"caridad_ending_credits_los_que_llegamos", &"caridad_ending_credits_solo", &"caridad_ending_credits_el_nino", &"caridad_ending_letter_kept", &"caridad_ending_letter_told"]:
			assert_false(pages.has(_line_es(line_id)), "%s is for her alive" % line_id)
	var back: Array[String] = _pages(DataEnums.Ending.DEVUELTO, [LAMP_FLAG, FOUND_FLAG])
	assert_eq([back.count(lamp), back.count(letter), back.count(lamp_back), back.count(letter_back)], [0, 0, 1, 1])


func test_every_new_line_reads_in_both_languages() -> void:
	for dialogue_id: StringName in [&"caridad_talk", &"alfredo_talk", &"beat_la_captura"]:
		var dialogue := GameState.content.get_entry(&"dialogue", dialogue_id) as DialogueData
		for state: DialogueStateData in dialogue.states:
			for line: DialogueLineData in state.lines:
				var id: String = String(line.id)
				if id.contains("unkept") or id.contains("letter_found") or id.contains("greet_dark") or id in ["captura_trato_hallada", "captura_trato_gorra"]:
					assert_false(line.text_es.is_empty() or line.text_en.is_empty(), id)
					assert_null(RegEx.create_from_string("[0-9]").search(line.text_es + line.text_en), "%s spells its numbers" % id)

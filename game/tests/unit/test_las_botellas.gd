extends GutTest
## las-botellas, data (npcs-dialogue "The bottle of notes", "Invented slogans"): the bottle of notes is
## a handwritten found text of four papers read one a read in order (ninety miles, the cousin carried
## past Florida to Carolina, a packing list, a curse at the current), read through a use that spends
## nothing, every paper in both languages and fitting the sign-note card, the curse with soft bodies;
## one row lays it beside the flotsam line on one island a run; and no sign of any island layout or
## variant, and no slogan of the slogan walls, carries a real slogan. The run through the shell is in
## test_las_botellas_solo.gd.

const BOTTLE: StringName = &"bottle_note"
const PAGES: Array[StringName] = [&"noventa", &"nos_pasamos", &"la_lista", &"la_corriente"]
const FLOTSAM: StringName = &"flotsam_line"
const COAST_CAY: String = "res://resources/islands/coast_cay.tres"
const ISLAND_DIRS: Array[String] = ["res://resources/islands/", "res://resources/islands/variants/"]
## Real slogans and sayings of real people (docs/CHARACTERS.md "Wall slogans": invented, never real
## ones); none may stand on a wall of the game.
const REAL_SLOGANS: Array[String] = ["NO SE RINDE NADIE", "PATRIA O MUERTE", "VENCEREMOS", "HASTA LA VICTORIA", "SOCIALISMO O MUERTE", "SEREMOS COMO EL CHE", "QUE SE VAYAN", "QUE SE VAYA LA ESCORIA", "PIONEROS POR EL COMUNISMO"]
## Words the soft bodies leave out (las-malas-palabras).
const SWEARS: Array[String] = ["carajo", "Damn"]


func _text() -> TextData:
	return GameState.content.get_entry(&"items", BOTTLE) as TextData


func _ids(text: TextData) -> Array[StringName]:
	var ids: Array[StringName] = []
	for entry: TextEntryData in text.entries:
		ids.append(entry.id)
	return ids


func _rows() -> Array[FoundPage]:
	var rows: Array[FoundPage] = []
	for page: FoundPage in FoundPageTable.standard().pages:
		if page != null and page.item_id == BOTTLE:
			rows.append(page)
	return rows


func test_the_bottle_is_a_handwritten_found_text_of_four_papers_read_in_order() -> void:
	var text := _text()
	assert_not_null(text, "the bottle of notes is a found text (TextData)")
	if text == null:
		return
	assert_eq(text.category, ItemData.Category.TEXT)
	assert_eq(text.tags, [DataEnums.ItemTag.TEXT] as Array[DataEnums.ItemTag])
	assert_eq(text.generation, TextData.Generation.HANDWRITTEN, "handwritten in v1 (the AI's fallbacks in v2)")
	assert_eq(text.presentation, TextData.Presentation.NOTE)
	assert_eq(text.pick_mode, TextData.PickMode.NEXT_UNREAD, "a paper a read")
	assert_eq(_ids(text), PAGES, "the four papers, in order")
	assert_eq(text.morale_on_first_read, 10)
	assert_true(text.read_effects.is_empty())
	assert_eq(text.spawn_weight, 0.0, "never drawn by a tag spawn")
	assert_not_null(text.sprite, "its icon")
	assert_false(text.name_es.is_empty() or text.name_en.is_empty() or text.description_es.is_empty() or text.description_en.is_empty())
	assert_eq(text.uses.size(), 1)
	if text.uses.size() != 1:
		return
	var use: ItemUseData = text.uses[0]
	assert_eq(use.action, ItemUseData.UseAction.READ)
	assert_false(use.spends_use, "reading spends nothing")
	assert_true(use.effects.is_empty() and use.conditions.is_empty())
	assert_true(ItemUser.reads_text(use, text))


func test_every_paper_has_both_languages_and_fits_the_sign_note_card() -> void:
	var text := _text()
	if text == null:
		fail_test("no bottle of notes")
		return
	for entry: TextEntryData in text.entries:
		var name: String = String(entry.id)
		assert_false(entry.heading_es.is_empty() or entry.heading_en.is_empty(), "%s has both headings" % name)
		assert_false(entry.body_es.is_empty() or entry.body_en.is_empty(), "%s has both bodies" % name)
		assert_false(entry.tone.is_empty(), "%s has its tone" % name)
		assert_true(entry.conditions.is_empty(), "%s shows to any reader" % name)
		for locale: String in ["es", "en"]:
			var page: String = Lectura.page_text(entry, locale)
			assert_lte(SignNote.wrap_count(page), SignNote.MAX_LINES, "%s fits the card (%s)" % [name, locale])
		for soft: String in [entry.body_es_soft, entry.body_en_soft]:
			if not soft.is_empty():
				assert_lte(SignNote.wrap_count(entry.heading_es + "\n" + soft), SignNote.MAX_LINES, "%s's soft body fits" % name)


func test_the_curse_swears_and_its_soft_bodies_do_not() -> void:
	var text := _text()
	if text == null:
		fail_test("no bottle of notes")
		return
	for entry: TextEntryData in text.entries:
		var swears: bool = false
		for word: String in SWEARS:
			swears = swears or entry.body_es.contains(word) or entry.body_en.contains(word)
		if entry.id == &"la_corriente":
			assert_true(swears, "the curse at the current swears")
			assert_false(entry.body_es_soft.is_empty() or entry.body_en_soft.is_empty(), "and has soft bodies")
			for word: String in SWEARS:
				assert_false(entry.body_es_soft.contains(word) or entry.body_en_soft.contains(word), "the soft bodies leave out %s" % word)
		else:
			assert_false(swears, "%s does not swear" % entry.id)
			assert_true(entry.body_es_soft.is_empty() and entry.body_en_soft.is_empty(), "%s needs no soft body" % entry.id)


func test_the_papers_keep_to_the_lore() -> void:
	var text := _text()
	if text == null:
		fail_test("no bottle of notes")
		return
	var by_id: Dictionary[StringName, TextEntryData] = {}
	for entry: TextEntryData in text.entries:
		by_id[entry.id] = entry
	# docs/LORE.md §1: the Key West marker says ninety; the stream can carry a raft past Florida.
	assert_string_contains(by_id[&"noventa"].body_es, "noventa millas")
	assert_string_contains(by_id[&"nos_pasamos"].body_es, "Carolina")
	assert_string_contains(by_id[&"nos_pasamos"].body_es, "vivo", "the cousin lived: nothing jokes about the dead or missing")
	for entry: TextEntryData in text.entries:
		for digit: String in ["19", "20"]:
			assert_false(entry.body_es.contains(digit), "%s names no year (no incident retold with its date)" % entry.id)


func test_one_row_lays_the_bottle_beside_the_flotsam_line_on_one_island_a_run() -> void:
	var rows: Array[FoundPage] = _rows()
	assert_eq(rows.size(), 1, "one row")
	if rows.size() != 1:
		return
	var row: FoundPage = rows[0]
	assert_eq(row.poi_id, FLOTSAM, "where the sea leaves things")
	assert_eq(row.islands_per_run, 1)
	assert_eq(row.from_island, 1)
	assert_true(row.scaled_by_finds, "a companion who finds texts finds a second")
	assert_eq(row.chance, 1.0, "always on the first flotsam line of a run")
	assert_true(row.while_flag.is_empty())
	assert_true(FoundPages.due(row, 3, [], 1.0), "due on the first island that has the line")
	assert_false(FoundPages.due(row, 4, [3], 1.0), "and on no second")
	assert_true(FoundPages.due(row, 4, [3], 2.0), "unless a companion who finds texts travels along")


func test_a_read_shows_the_next_paper_and_starts_over_after_the_last() -> void:
	var text := _text()
	if text == null:
		fail_test("no bottle of notes")
		return
	var seen: Array = []
	for index: int in PAGES.size():
		var shown: Array[TextEntryData] = Lectura.pages_for(text, null, seen, RandomNumberGenerator.new())
		assert_eq(shown.size(), 1, "one paper a read")
		if shown.size() != 1:
			return
		assert_eq(shown[0].id, PAGES[index], "paper %d" % (index + 1))
		seen.append(shown[0].id)
	var again: Array[TextEntryData] = Lectura.pages_for(text, null, seen, RandomNumberGenerator.new())
	assert_eq(again.size(), 1)
	if again.size() == 1:
		assert_eq(again[0].id, PAGES[0], "the first again after the last")


func test_the_coast_cay_post_wall_is_invented_and_tells_of_gusano_and_mariposa() -> void:
	var layout := load(COAST_CAY) as IslandLayoutData
	assert_not_null(layout)
	if layout == null:
		return
	var post: IslandSignData = null
	for sign_data: IslandSignData in layout.signs:
		if sign_data != null and sign_data.glyph == "a":
			post = sign_data
	assert_not_null(post, "the post's first slogan")
	if post == null:
		return
	assert_string_contains(post.text_es, "GUSANO")
	assert_string_contains(post.text_es, "mariposa", "the reply: back as a butterfly (docs/LORE.md §2)")
	assert_string_contains(post.text_en, "butterfly")


func test_no_wall_carries_a_real_slogan() -> void:
	var lines: Array[String] = []
	for dir: String in ISLAND_DIRS:
		for file: String in DirAccess.get_files_at(dir):
			if not file.ends_with(".tres"):
				continue
			var layout := load(dir + file) as IslandLayoutData
			if layout == null:
				continue
			for sign_data: IslandSignData in layout.signs:
				if sign_data != null:
					lines.append(sign_data.text_es)
	var table := load("res://resources/consignas.tres") as ConsignaTable
	assert_not_null(table, "the slogan walls' table")
	if table != null:
		for consigna: ConsignaData in table.slogans:
			if consigna != null:
				lines.append(consigna.text_es)
	assert_gt(lines.size(), 5, "the walls were read")
	for line: String in lines:
		for real: String in REAL_SLOGANS:
			assert_false(line.to_upper().contains(real), "no real slogan on a wall: %s" % line)

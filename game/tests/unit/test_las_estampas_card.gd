extends GutTest
## las-estampas (endings-progression "The ending's picture", "The ending scene"): the landing card
## handed a picture shows it behind a clear shade and writes the scene's pages on a caption low in the
## middle, the title as its heading and the last two lines on show; the first page after the scene
## hides the caption, brings the shade down over the picture and goes on the libreta; timings,
## presses and `texts()` are those of a card with no picture; a picture with no scene is not drawn,
## and the picture goes with the card. The summary screen builds the picture of the run's ending from
## its own summary, for a landing and for Devuelto; the longest caption keeps to the lower half.

const ENDING_SCENE: PackedScene = preload("res://scenes/shell/libreta_ending.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")

var now_s: float = 0.0


func before_each() -> void:
	now_s = 0.0


func _pages_of(prefix: String, count: int) -> Array[Dictionary]:
	var made: Array[Dictionary] = []
	for index: int in count:
		made.append({"header": "", "text": "%s%d %s" % [prefix, index, "x".repeat(10)]})
	return made


func _new_card() -> LibretaEnding:
	var made := ENDING_SCENE.instantiate() as LibretaEnding
	add_child_autofree(made)
	made.set_process(false)
	return made


func _run_of(ending: int, players: int = 1) -> RunSummary:
	var made := RunSummary.new()
	made.ending_id = ending
	made.landed = ending != DataEnums.Ending.DEVUELTO
	made.ending = made.landed
	for peer: int in range(1, players + 1):
		made.entries.append({"name": "P%d" % peer, "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": peer, "route": "Balsa", "route_id": &"raft"})
		made.looks[peer] = {"slot": peer - 1, "pinta": ""}
	return made


func _drawn_for(ending: int = DataEnums.Ending.TODOS) -> EndingPicture:
	var made := EndingPicture.new()
	made.build(EndingArtData.of(ending), _run_of(ending), GameState.content)
	return made


# Writes the next page now (past the press gate).
func _press(card: LibretaEnding) -> void:
	card.advance(LibretaEnding.ACCEPT_DELAY_S)
	card.skip()


func test_the_scene_is_written_on_the_caption_over_the_picture() -> void:
	var card := _new_card()
	var picture := _drawn_for()
	card.play(_pages_of("s", 4) + _pages_of("l", 2), 4, picture)
	assert_true(card.in_scene(), "the caption is up")
	assert_true(card.picture_view.visible, "over the picture")
	assert_eq(picture.get_parent(), card.picture_view.get_child(0), "drawn in the card's view")
	assert_false(card.card.is_visible_in_tree(), "the libreta waits")
	assert_eq(card.shade.color.a, 0.0, "the shade is clear")
	assert_eq(card.caption_texts(), ["s0 xxxxxxxxxx"] as Array[String], "the title is the caption's heading")
	_press(card)
	assert_eq(card.caption_texts(), ["s0 xxxxxxxxxx", "s1 xxxxxxxxxx"] as Array[String])
	_press(card)
	_press(card)
	assert_eq(card.caption_texts(), ["s0 xxxxxxxxxx", "s2 xxxxxxxxxx", "s3 xxxxxxxxxx"] as Array[String], "the last two lines on show")
	assert_eq(card.texts().size(), 4, "every page written counts")
	assert_true(card.card_texts().is_empty(), "nothing on the libreta yet")


func test_the_first_page_after_the_scene_closes_it_and_brings_the_shade_down() -> void:
	var card := _new_card()
	card.play(_pages_of("s", 2) + _pages_of("l", 2), 2, _drawn_for())
	_press(card)
	assert_true(card.in_scene())
	_press(card)
	assert_false(card.in_scene(), "the caption goes")
	assert_true(card.card.is_visible_in_tree(), "the libreta comes")
	assert_eq(card.card_texts(), ["l0 xxxxxxxxxx"] as Array[String], "and goes on with the libreta")
	assert_almost_eq(card.shade.color.a, 0.0, 0.01, "the shade starts clear")
	card.advance(LibretaEnding.SHADE_S * 0.5)
	assert_almost_eq(card.shade.color.a, LibretaEnding.SHADE_ALPHA * 0.5, 0.02, "halfway down")
	card.advance(LibretaEnding.SHADE_S)
	assert_almost_eq(card.shade.color.a, LibretaEnding.SHADE_ALPHA, 0.001, "down over the picture")
	assert_true(card.picture_view.visible, "the picture stays under it")


func test_timings_and_presses_are_those_of_a_card_with_no_picture() -> void:
	var pages: Array[Dictionary] = _pages_of("s", 3) + _pages_of("l", 3)
	var plain := _new_card()
	var drawn := _new_card()
	watch_signals(plain)
	watch_signals(drawn)
	plain.play(pages.duplicate())
	drawn.play(pages.duplicate(), 3, _drawn_for())
	plain.skip()
	drawn.skip()
	assert_eq(drawn.shown_count(), plain.shown_count(), "a held press skips nothing on either")
	for step: int in 40:
		plain.advance(0.37)
		drawn.advance(0.37)
		assert_eq(drawn.shown_count(), plain.shown_count(), "the same page at %.2f s" % (0.37 * (step + 1)))
		assert_eq(drawn.texts(), plain.texts())
		assert_eq(drawn.is_playing(), plain.is_playing())
	assert_signal_emitted(drawn, "finished")
	assert_signal_emitted(plain, "finished")


func test_a_card_with_no_picture_is_as_before() -> void:
	var card := _new_card()
	card.play(_pages_of("l", 2))
	assert_false(card.in_scene())
	assert_false(card.picture_view.visible)
	assert_true(card.card.is_visible_in_tree())
	assert_almost_eq(card.shade.color.a, LibretaEnding.SHADE_ALPHA, 0.001, "the shade as before")
	assert_eq(card.card_texts(), ["l0 xxxxxxxxxx"] as Array[String])


func test_a_picture_with_no_scene_is_not_drawn() -> void:
	var card := _new_card()
	var picture := _drawn_for()
	card.play(_pages_of("l", 2), 0, picture)
	assert_null(card.picture)
	assert_false(is_instance_valid(picture), "it goes at once")
	assert_false(card.picture_view.visible)
	assert_true(card.card.is_visible_in_tree())


func test_the_picture_goes_with_the_card() -> void:
	var card := ENDING_SCENE.instantiate() as LibretaEnding
	add_child(card)
	card.set_process(false)
	var picture := _drawn_for(DataEnums.Ending.SOLO)
	card.play(_pages_of("s", 2), 2, picture)
	await wait_process_frames(1)
	assert_true(picture.is_inside_tree())
	card.free()
	assert_false(is_instance_valid(picture), "freed with the card")


func test_the_summary_screen_hands_the_card_its_endings_picture() -> void:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	screen.clock = func() -> float: return now_s
	add_child_autofree(screen)
	var made := _run_of(DataEnums.Ending.LOS_QUE_LLEGAMOS, 2)
	made.ending_pages = [{"header": "", "text": "Los que llegamos."}, {"header": "", "text": "Pisamos arena."}]
	made.libreta = [{"header": "Día 1 · Milla 6", "text": "uno"}]
	made.landing = [{"header": "Día 3 · Milla 90", "text": "tierra"}]
	screen.show_summary(made, "Otra vez")
	var card: LibretaEnding = screen.ending
	assert_not_null(card, "the card plays")
	card.set_process(false)
	assert_not_null(card.picture, "with the ending's picture")
	assert_eq(card.picture.art, EndingArtData.of(DataEnums.Ending.LOS_QUE_LLEGAMOS))
	assert_eq(card.picture.figures().size(), 2, "both players on the pier")
	assert_eq(card.scene_count, 2, "the scene's pages are the caption's")
	assert_true(card.in_scene())
	_press(card)
	_press(card)
	assert_false(card.in_scene(), "the libreta goes on the card")
	assert_eq(card.card_texts(), ["uno"] as Array[String])
	card.advance(600.0)
	assert_null(screen.ending, "the card ended")
	assert_true(screen.panel.visible, "then the summary shows")


func test_a_devuelto_card_is_its_scene_over_the_picture() -> void:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	screen.clock = func() -> float: return now_s
	add_child_autofree(screen)
	var made := _run_of(DataEnums.Ending.DEVUELTO, 2)
	made.ending_pages = [{"header": "", "text": "Devuelto."}, {"header": "", "text": "La próxima vez."}]
	screen.show_summary(made, "Otra vez")
	var card: LibretaEnding = screen.ending
	assert_not_null(card)
	card.set_process(false)
	assert_not_null(card.picture, "the cutter's deck at night")
	assert_eq(card.picture.figures().size(), 2 + card.picture.art.guards.size())
	assert_true(card.in_scene())
	card.advance(600.0)
	assert_null(screen.ending, "the scene is the whole card")


func test_an_ending_with_no_scene_gets_no_picture() -> void:
	var made := _run_of(DataEnums.Ending.SOLO)
	assert_null(SummaryScreen.picture_for(made), "no pages, no picture")
	made.ending_pages = [{"header": "", "text": "Solo."}]
	made.ending_id = EndingScene.NONE
	assert_null(SummaryScreen.picture_for(made), "no ending, no picture")
	made.ending_id = DataEnums.Ending.SOLO
	var picture := SummaryScreen.picture_for(made)
	assert_not_null(picture)
	picture.free()


# Every line an ending's scene can write, in both languages: its own states and every NPC's
# ending-role states.
func _every_scene_text() -> Array[String]:
	var found: Array[String] = []
	var dialogues: Array[Dictionary] = []
	for ending: int in EndingScene.IDS:
		dialogues.append({"id": EndingScene.IDS[ending], "state": &""})
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		for role: EndingRoleData in npc.ending_roles:
			if role != null and not role.dialogue_state.is_empty():
				dialogues.append({"id": npc.dialogue_id if not npc.dialogue_id.is_empty() else id, "state": role.dialogue_state})
	for wanted: Dictionary in dialogues:
		var dialogue := GameState.content.get_entry(EndingScene.CONTENT_TYPE, wanted["id"]) as DialogueData
		if dialogue == null:
			continue
		for state: DialogueStateData in dialogue.states:
			if state == null or (wanted["state"] != &"" and state.state != wanted["state"]):
				continue
			for line: DialogueLineData in state.lines:
				if line != null:
					found.append_array([line.text_es, line.text_en])
	found.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	return found


func test_the_longest_caption_keeps_to_the_lower_half() -> void:
	await _check_the_longest_caption()


# la-libreta-de-vuelta: with the large letters too.
func test_the_longest_caption_in_large_keeps_to_the_lower_half() -> void:
	Letra.size = Letra.Size.LARGE
	await _check_the_longest_caption()
	Letra.size = Letra.Size.NORMAL


func _check_the_longest_caption() -> void:
	var texts: Array[String] = _every_scene_text()
	assert_gt(texts.size(), 20, "the scenes' lines were found")
	var card := _new_card()
	var pages: Array[Dictionary] = [{"header": "", "text": "Los que llegamos."}]
	for text: String in texts.slice(0, LibretaEnding.CAPTION_LINES):
		pages.append({"header": "", "text": text})
	card.play(pages, pages.size(), _drawn_for(DataEnums.Ending.LOS_QUE_LLEGAMOS))
	for index: int in pages.size() - 1:
		_press(card)
	assert_true(card.in_scene())
	await wait_process_frames(3)
	var rect: Rect2 = card.caption.get_global_rect()
	var view: Rect2 = get_viewport().get_visible_rect()
	assert_true(view.encloses(rect), "the caption %s is inside the screen %s" % [rect, view])
	assert_lte(rect.end.y, view.end.y - 20.0, "clear of the hint line under it")
	assert_gte(rect.position.y, view.size.y * 0.5, "and under the people, in the lower half")


# renglones-parejos (solo: the scene of one survivor): each line of every scene keeps to the caption, and
# its last row is never one word under a full one.
func test_solo_the_scenes_lines_are_in_even_rows() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		var card := _new_card()
		var pages: Array[Dictionary] = [{"header": "", "text": "Solo."}]
		for text: String in _every_scene_text():
			# A slot's own line is empty: its companions' lines fill it.
			if not text.is_empty():
				pages.append({"header": "", "text": text})
		card.play(pages, pages.size(), _drawn_for(DataEnums.Ending.SOLO))
		await wait_process_frames(2)
		var broken: int = 0
		var longer: int = 0
		for index: int in range(1, pages.size()):
			_press(card)
			var line := card._scene_lines.get_child(-1).get_child(-1) as Label
			await wait_process_frames(1)
			assert_lte(line.size.x, card.caption_text_px(), line.text)
			# One that fits its last row to the pixel may take one more.
			var more: int = line.get_line_count() - _rows_across(line, card.caption_text_px())
			assert_lte(more, 1, line.text)
			longer += more
			if line.get_line_count() == 2:
				broken += 1
				var rows: PackedStringArray = Letra.balance(line.text, line.size.x)
				assert_gt(Letra.width_px(rows[1]), Letra.width_px(rows[0]) * 0.5, "a last row as long as its first: %s" % [rows])
		assert_gt(broken, 3, "some lines take two rows")
		assert_lt(longer, pages.size() / 20, "hardly any takes more rows than before")
	Letra.size = Letra.Size.NORMAL


# How many rows `line` takes when it is as wide as the caption lets it be.
func _rows_across(line: Label, width: float) -> int:
	var wide := line.duplicate() as Label
	wide.custom_minimum_size.x = width
	wide.size = Vector2(width, 0.0)
	add_child(wide)
	var rows: int = wide.get_line_count()
	wide.free()
	return rows


# renglones-parejos (solo, a landing on light sand): what to press stands on a plate as wide as it is, in the middle,
# clear of the caption and of the view's edge, in both languages and both sizes of letter.
func test_solo_what_to_press_has_a_plate() -> void:
	var view: Rect2 = get_viewport().get_visible_rect()
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for language: String in ["es", "en"]:
			Habla.set_locale(language)
			var card := _new_card()
			card.play(_pages_of("Esc", 1), 1, _drawn_for(DataEnums.Ending.SOLO))
			card.advance(LibretaEnding.ACCEPT_DELAY_S)
			await wait_process_frames(2)
			var plate := card.hint.get_parent().get_parent() as PanelContainer
			assert_eq(plate.theme_type_variation, &"HudPanelThin")
			var stands: Rect2 = plate.get_global_rect()
			assert_true(stands.encloses(card.hint.get_global_rect()), "%s: the words are on it" % language)
			assert_lt(stands.size.x, Letra.width_px(card.hint.text) + 20.0, "as wide as they are")
			assert_almost_eq(stands.get_center().x, view.get_center().x, 1.0, "in the middle")
			assert_false(stands.intersects(card.caption.get_global_rect()), "clear of the caption")
			assert_true(view.grow(-2.0).encloses(stands), "and of the view's edge")
	Habla.set_locale("es")
	Letra.size = Letra.Size.NORMAL

extends GutTest
## la-travesia "The story: la libreta": the notebook's rules and its words, with no session at all
## (one balsero, offline): the promise comes from the run seed and differs by slot; each island
## writes one line and never two; a death, a worn raft and a night arrival are answered; the landing
## writes its line once; every line has both languages and fits the paper card; the profile keeps
## the last line across runs in a scratch file; the HUD card and the landing card keep their time.

const DATA_PATH: String = "res://resources/dialogue/libreta_lines.tres"
const CARD_SCENE: PackedScene = preload("res://scenes/ui/libreta_card.tscn")
const ENDING_SCENE: PackedScene = preload("res://scenes/shell/libreta_ending.tscn")
## The caps every text is held to, in characters and in lines of the card (232 px of text).
const PROMISE_CHARS: int = 180
const LINE_CHARS: int = 125
const LINE_WRAP: int = 5
## Pools that are not libreta lines: the sandbar note's frame.
const FRAMES: Array[StringName] = [Libreta.LEFT_NOTE]

var perfil_path: String = UserTmp.path("test_libreta_perfil.cfg")
var _data: DialogueData
var _lines: DeathLines


func before_each() -> void:
	_data = load(DATA_PATH) as DialogueData
	_lines = DeathLines.from_dialogue(_data)
	_forget_profile()


func after_each() -> void:
	_forget_profile()


func _forget_profile() -> void:
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


func _book(seed_value: int = 0, slot: int = 0) -> Libreta:
	return Libreta.open(seed_value, slot, _lines)


func test_the_promise_comes_from_the_seed_and_differs_by_slot() -> void:
	assert_eq(_book(41).promise().id, _book(41).promise().id, "the same seed, the same promise")
	var seen: Dictionary = {}
	for slot: int in 4:
		seen[_book(41, slot).promise().id] = true
	assert_eq(seen.size(), 4, "four players, four promises")
	assert_ne(_book(41).promise().id, _book(42).promise().id, "another seed, another promise")
	var opening: Dictionary = _book(41).promise_entry()
	assert_eq(Libreta.header(opening), "Día 1 · Milla 0")
	assert_eq(Libreta.header(opening, "en"), "Day 1 · Mile 0")
	assert_true(Libreta.text(opening).ends_with("Son noventa millas."), "it ends on the journey")


func test_each_promise_has_its_answer() -> void:
	# otra-vez-en-la-libreta (2026-12-23): sixteen, where there were eight; cada-viaje-su-promesa, eighteen.
	assert_eq(_lines.count(Libreta.PROMISE), 18, "eighteen promises")
	assert_eq(_lines.count(Libreta.PROMISE_KEPT), 18, "and an answer for each")
	for n: int in 18:
		assert_eq(String(_book(n).promise().id).get_slice("_", 2), String(_book(n).promise_kept().id).get_slice("_", 3), "promise %d and its answer share a number" % n)


func test_an_island_writes_one_line_and_never_two() -> void:
	var book := _book(7)
	assert_true(book.write_arrival(1, 1).is_empty(), "island 1 opens on the promise, no line")
	var second: Dictionary = book.write_arrival(2, 1)
	assert_false(second.is_empty(), "island 2 writes")
	assert_eq(Libreta.header(second), "Día 1 · Milla %d" % Journey.mile_at(2))
	assert_true(book.write_arrival(2, 2).is_empty(), "restarted after a capture: nothing more")
	book.write_arrival(3, 2)
	assert_true(book.write_arrival(2, 3).is_empty(), "sent back to island 2: nothing more")
	assert_eq(book.entries.size(), 2)
	assert_eq(book.entries[0]["index"], 2, "kept in order")
	assert_eq(book.entries[1]["index"], 3)
	assert_true(String(book.entries[1]["id"]).begins_with("libreta_stop_3_"), "from the stop's own pool")


func test_the_same_run_reads_the_same_and_runs_differ() -> void:
	var first := _book(1234, 1)
	var again := _book(1234, 1)
	var texts: Dictionary = {}
	for index: int in range(2, Journey.island_count() + 1):
		assert_eq(first.write_arrival(index, index)["id"], again.write_arrival(index, index)["id"])
	for seed_value: int in 40:
		var book := _book(seed_value)
		var run: String = ""
		for index: int in range(2, Journey.island_count() + 1):
			run += String(book.write_arrival(index, 1)["id"]) + " "
		texts[run] = true
	assert_gt(texts.size(), 20, "40 seeds give more than 20 different libretas")


func test_a_stop_past_the_pools_reads_the_shared_lines() -> void:
	var entry: Dictionary = _book(3).write_arrival(40, 9)
	assert_true(String(entry["id"]).begins_with("libreta_other_"))


func test_a_death_is_written_with_respect_once_per_death() -> void:
	var book := _book(5)
	var first: Dictionary = book.write_arrival(2, 1, {"deaths": 1, "worn": true, "night": true})
	assert_true(String(first["id"]).begins_with("libreta_mourning_"), "the death comes first")
	var second: Dictionary = book.write_arrival(3, 2, {"deaths": 1})
	assert_true(String(second["id"]).begins_with("libreta_stop_3_"), "the same death is not written again")
	var third: Dictionary = book.write_arrival(4, 3, {"deaths": 2})
	assert_true(String(third["id"]).begins_with("libreta_mourning_"), "another death is")
	assert_ne(third["id"], first["id"], "in other words")


func test_a_worn_raft_and_a_night_arrival_are_written_once_each() -> void:
	var book := _book(5)
	assert_true(String(book.write_arrival(2, 1, {"worn": true, "night": true})["id"]).begins_with("libreta_worn_"))
	assert_true(String(book.write_arrival(3, 1, {"worn": true, "night": true})["id"]).begins_with("libreta_night_"))
	assert_true(String(book.write_arrival(4, 2, {"worn": true, "night": true})["id"]).begins_with("libreta_stop_4_"))


func test_the_landing_writes_its_line_once() -> void:
	var book := _book(9)
	assert_true(book.last_entry().is_empty(), "an empty libreta has no last line")
	book.write_arrival(2, 1)
	assert_eq(book.last_entry()["index"], 2)
	assert_false(book.landed())
	var land: Dictionary = book.write_landing(4)
	assert_true(String(land["id"]).begins_with("libreta_landing_"))
	assert_eq(Libreta.header(land), "Día 4 · Milla %d" % Journey.total_miles())
	assert_eq(book.write_landing(5)["day"], 4, "written once")
	assert_eq(book.last_entry()["id"], land["id"], "the landing is the last line")


# letra-fresca: the ending's own scene says that the papers are next, a page before; the libreta says other things.
func test_no_landing_line_repeats_the_papers_of_the_scene() -> void:
	for line: DialogueLineData in _lines.pool(Libreta.LANDING):
		assert_false(line.text_es.contains("papeles") or line.text_en.contains("papers"), line.id)
	assert_eq(_lines.count(Libreta.LANDING), 9)


func test_every_stop_of_the_journey_has_eight_lines() -> void:
	for index: int in range(Libreta.FIRST_STOP, Journey.island_count() + 1):
		assert_gte(_lines.count(StringName(Libreta.STOP_STATE % index)), 8, "island %d" % index)
	assert_gte(_lines.count(DeathCause.OTHER), 4)
	assert_gte(_lines.count(Libreta.MOURNING), 2)


func test_every_line_has_both_languages_and_fits_the_card() -> void:
	var ids: Dictionary = {}
	for state: DialogueStateData in _data.states:
		var promise: bool = state.state == Libreta.PROMISE
		for line: DialogueLineData in state.lines:
			assert_false(ids.has(line.id), "%s is one line" % line.id)
			ids[line.id] = true
			assert_false(line.text_es.strip_edges().is_empty(), "%s in Spanish" % line.id)
			assert_false(line.text_en.strip_edges().is_empty(), "%s in English" % line.id)
			if FRAMES.has(state.state):
				continue
			for text: String in [line.text_es, line.text_en]:
				assert_lte(text.length(), PROMISE_CHARS if promise else LINE_CHARS, "%s: %d characters" % [line.id, text.length()])
				assert_lte(SignNote.wrap_count(text), LibretaCard.MAX_LINES if promise else LINE_WRAP, "%s wraps to fit" % line.id)


func test_the_sandbar_note_fits_the_sign_note_with_any_line() -> void:
	var longest: Dictionary = {"es": "", "en": ""}
	for state: DialogueStateData in _data.states:
		if state.state == Libreta.PROMISE or state.state == Libreta.PROMISE_KEPT or FRAMES.has(state.state):
			continue
		for line: DialogueLineData in state.lines:
			if line.text_es.length() > (longest["es"] as String).length():
				longest["es"] = line.text_es
			if line.text_en.length() > (longest["en"] as String).length():
				longest["en"] = line.text_en
	for locale: String in ["es", "en"]:
		var note: String = Libreta.left_note(_lines, locale, longest["es"], longest["en"])
		assert_string_contains(note, longest[locale])
		assert_lte(SignNote.wrap_count(note), SignNote.MAX_LINES, "the note in %s" % locale)
	var first: String = Libreta.left_note(_lines, "es")
	assert_string_contains(first, "todavía mojá")
	assert_string_contains(first, _lines.line_for(Libreta.LEFT_DEFAULT, 0, 0).text_es)


func test_the_profile_keeps_the_last_line_across_runs() -> void:
	var fresh := Perfil.load_from(perfil_path)
	assert_false(fresh.has_line(), "nothing before the first run")
	assert_true(fresh.keep_line("Hoy no pasó na'.", "Nothing happened today."))
	var back := Perfil.load_from(perfil_path)
	assert_eq(back.last_line_es, "Hoy no pasó na'.")
	assert_eq(back.last_line_en, "Nothing happened today.")
	assert_false(back.keep_line("", ""), "a run with no line keeps the one before")
	assert_eq(Perfil.load_from(perfil_path).last_line_es, "Hoy no pasó na'.")
	var config := ConfigFile.new()
	config.load(perfil_path)
	assert_eq(config.get_value(Perfil.META, "version"), Perfil.VERSION)
	# guardado-entero: between the marks of a whole file.
	assert_eq(Array(config.get_sections()), [SafeConfig.HEAD_SECTION, "perfil", "libreta", SafeConfig.TAIL_SECTION], "a version and the line: no name, nothing else")
	assert_eq(Array(config.get_section_keys(Perfil.SECTION)), ["last_line_es", "last_line_en"])


func test_a_profile_from_a_newer_version_reads_as_empty() -> void:
	var config := ConfigFile.new()
	config.set_value(Perfil.META, "version", Perfil.VERSION + 1)
	config.set_value(Perfil.SECTION, "last_line_es", "del futuro")
	config.save(perfil_path)
	assert_false(Perfil.load_from(perfil_path).has_line())
	var base: String = UserTmp.path("x_settings.cfg")
	assert_eq(Perfil.path_beside(base), base.get_base_dir().path_join("x_settings_perfil.cfg"), "a scratch settings file has its own profile")
	assert_eq(Perfil.path_beside(GameSettings.DEFAULT_PATH), Perfil.DEFAULT_PATH)


func test_the_card_shows_a_page_for_its_reading_time_then_the_next() -> void:
	var card := CARD_SCENE.instantiate() as LibretaCard
	add_child_autofree(card)
	card.set_process(false)
	assert_false(card.visible)
	var body: String = "x".repeat(30)
	card.show_page("Día 2 · Milla 20", body)
	card.show_page("Día 3 · Milla 35", "y")
	assert_true(card.visible)
	assert_eq(card.header_shown(), "Día 2 · Milla 20")
	assert_eq(card.text_shown(), body)
	assert_almost_eq(card.time_left(), 3.0, 0.001, "1 s plus 1 s per 15 characters")
	assert_eq(card.card_rect().position.y, LibretaCard.UNDER_ROWS.y, "under the objective row")
	assert_almost_eq(card.card_rect().get_center().x, 320.0, 1.0, "in the middle of the view")
	assert_lt(card.card_rect().size.x, SignNote.WIDTH, "lo-justo: as wide as its words")
	card._process(2.9)
	assert_eq(card.text_shown(), body, "still there")
	card._process(0.2)
	assert_eq(card.text_shown(), "y", "the next page")
	card.dismiss()
	assert_false(card.visible, "nothing waits: the card is gone")
	assert_eq(card.mouse_filter, Control.MOUSE_FILTER_IGNORE, "it never takes the pointer")


# libreta-page design D6: ashore the card leaves the journey and objective rows in view. Its
# tallest page (7 lines, the promises' cap) stays right of the meters window, left of the
# teammates (x 502) and above the player at the view's centre.
func test_the_card_sits_under_the_rows_clear_of_the_other_windows() -> void:
	var card := CARD_SCENE.instantiate() as LibretaCard
	add_child_autofree(card)
	card.set_process(false)
	card.show_page("Día 1 · Milla 0", "\n".join(PackedStringArray(["x".repeat(36), "x", "x", "x", "x", "x", "x"])))
	assert_eq(card.line_count(), LibretaCard.MAX_LINES)
	var rect: Rect2 = card.card_rect()
	assert_between(rect.size.x, 220.0, SignNote.WIDTH, "about as wide as a card may be: %s" % rect)
	assert_eq(rect.position.y, 44.0)
	assert_lte(rect.size.y, 108.0, "the tallest card: %s" % rect)
	assert_false(rect.intersects(RunHud.ROWS_BAND), "the miles and the goal stay in view")
	assert_false(rect.intersects(Rect2(4.0, 4.0, 132.0, 356.0)), "right of the meters window and the raft chip")
	assert_false(rect.intersects(Rect2(502.0, 0.0, 138.0, 360.0)), "left of the teammates")
	assert_lt(rect.end.y, 180.0 - 32.0, "above the player's figure at the centre")
	assert_true(card.card.is_in_group(RunHud.AVOID_GROUP), "the interact prompt keeps clear of it")
	assert_eq(LibretaCard.AVOID_GROUP, RunHud.AVOID_GROUP)


## The HUD as the card asks it: whether the viewer rides a crossing, and its note label.
class FakeHud extends Control:
	var sea: Node = null
	var note_label: Control = Control.new()

	func _init() -> void:
		note_label.visible = false
		note_label.position = Vector2(140.0, 46.0)
		note_label.size = Vector2(360.0, 20.0)
		add_child(note_label)

	func viewer_crossing_hud() -> Node:
		return sea


func test_at_sea_the_card_sits_low() -> void:
	var hud := FakeHud.new()
	add_child_autofree(hud)
	var card := CARD_SCENE.instantiate() as LibretaCard
	hud.add_child(card)
	card.set_process(false)
	card.show_page("Día 2 · Milla 20", "Son noventa millas.")
	var ashore: Vector2 = card.card_rect().position
	assert_eq(ashore.y, LibretaCard.UNDER_ROWS.y, "ashore")
	hud.sea = Node.new()
	hud.add_child(hud.sea)
	card._process(0.1)
	# letra-clara: at sea it sits low, so the water the rocks come down through stays clear.
	assert_eq(card.card_rect().position.x, ashore.x)
	assert_eq(card.card_rect().end.y, LibretaCard.SEA_BOTTOM_Y, "its bottom over the strip's lines")
	assert_false(card.card_rect().intersects(RunHud.ROWS_BAND), "the rows stay in view")
	assert_false(card.card_rect().intersects(Rect2(220.0, 68.0, 200.0, 12.0)), "clear of the crossing's strip")
	hud.sea.free()
	hud.sea = null
	card._process(0.1)
	assert_eq(card.card_rect().position, ashore, "ashore again")
	assert_eq(card.text_shown(), "Son noventa millas.", "the page is the same")


func test_the_card_sits_under_the_note_label_while_it_shows() -> void:
	var hud := FakeHud.new()
	add_child_autofree(hud)
	var card := CARD_SCENE.instantiate() as LibretaCard
	hud.add_child(card)
	card.set_process(false)
	hud.note_label.visible = true
	card.show_page("Día 2 · Milla 20", "Son noventa millas.")
	assert_eq(card.card_rect().position.y, 68.0, "2 px under the label's (140,46)-(500,66)")
	assert_false(card.card_rect().intersects(hud.note_label.get_global_rect()))


func test_an_interact_press_dismisses_the_card_and_still_reaches_the_game() -> void:
	var card := CARD_SCENE.instantiate() as LibretaCard
	add_child_autofree(card)
	card.set_process(false)
	card.show_page("", "Son noventa millas.")
	# The viewport remembers that its last event was handled until the next one comes, and that one may
	# be an earlier script's (test_el_mapa_solo's map key): an event nobody takes starts it clean.
	get_viewport().push_input(InputEventAction.new())
	assert_false(get_viewport().is_input_handled(), "nothing handled yet")
	var press := InputEventAction.new()
	press.action = LibretaCard.DISMISS_ACTION
	press.pressed = true
	card._input(press)
	assert_true(card.is_showing(), "a press already under way dismisses nothing")
	card._process(LibretaCard.DISMISS_AFTER_S)
	card._input(press)
	assert_false(card.is_showing())
	assert_false(get_viewport().is_input_handled(), "the press is not taken")


func test_the_landing_card_reads_the_pages_back_one_at_a_time() -> void:
	var ending := ENDING_SCENE.instantiate() as LibretaEnding
	add_child_autofree(ending)
	ending.set_process(false)
	watch_signals(ending)
	var pages: Array[Dictionary] = [
		{"header": "Día 1 · Milla 6", "text": "a".repeat(15)},
		{"header": "Día 2 · Milla 90", "text": "b".repeat(15)},
		{"header": "", "text": "c".repeat(15)},
	]
	ending.play(pages)
	assert_eq(ending.texts(), ["a".repeat(15)] as Array[String], "the first at once")
	ending.skip()
	assert_eq(ending.shown_count(), 1, "a press held from the run skips nothing")
	ending.advance(1.9)
	assert_eq(ending.shown_count(), 1)
	ending.advance(0.2)
	assert_eq(ending.shown_count(), 2, "the next after 2 s of reading")
	ending.skip()
	assert_eq(ending.shown_count(), 3, "a press writes the next at once")
	ending.advance(2.0 + LibretaEnding.END_HOLD_S - 0.1)
	assert_signal_not_emitted(ending, "finished")
	ending.advance(0.2)
	assert_signal_emitted(ending, "finished")
	assert_false(ending.is_playing())


func _longest(state: StringName) -> String:
	var found: String = ""
	for n: int in _lines.count(state):
		var line := _lines.line_for(state, n, 0)
		for text: String in [line.text_es, line.text_en]:
			if text.length() > found.length():
				found = text
	return found


func test_the_longest_libreta_fits_the_landing_card_on_screen() -> void:
	var ending := ENDING_SCENE.instantiate() as LibretaEnding
	add_child_autofree(ending)
	ending.set_process(false)
	var pages: Array[Dictionary] = []
	for index: int in range(Libreta.FIRST_STOP, Journey.island_count() + 1):
		pages.append({"header": "Día 30 · Milla 66", "text": _longest(StringName(Libreta.STOP_STATE % index))})
	pages.append({"header": "Día 30 · Milla 90", "text": _longest(Libreta.LANDING)})
	pages.append({"header": "", "text": _longest(Libreta.PROMISE_KEPT)})
	ending.play(pages, 0, null, pages.size() - 2)
	ending.advance(1000.0)
	await wait_process_frames(3)
	assert_eq(ending.card_texts().size(), pages.size(), "all of it on one open pair")
	var rect: Rect2 = ending.card.get_global_rect()
	var view: Rect2 = get_viewport().get_visible_rect()
	assert_true(view.encloses(rect), "the card %s is inside the screen %s" % [rect, view])
	assert_lte(rect.end.y, view.end.y - 20.0, "and clear of the hint line under it")

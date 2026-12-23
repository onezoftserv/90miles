extends GutTest
## libreta-page, ui-shell "Libreta page": the run menu's "Libreta" opens a paper page with the
## promise, every libreta line so far under its header, and the route (a mark and its miles per
## stop, the acts' names, the party in red). Read-only and local. Every test here has exactly 1
## player, offline; the host and client case is in test_journey_hud_net.gd.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const S := JourneyRow.Stop
const COAST: StringName = &"coast_cay"

var settings_path: String = UserTmp.path("test_libreta_page_settings.cfg")
var now_s: float = 0.0


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Journey.use(null)
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _page() -> LibretaPage:
	var page := PAGE_SCENE.instantiate() as LibretaPage
	add_child_autofree(page)
	return page


# A libreta of seed 3 that reached island `upto`, a day per island.
func _book(upto: int) -> Libreta:
	var book := Libreta.open(3, 0)
	for index: int in range(2, upto + 1):
		book.write_arrival(index, index, {})
	return book


func _shell(seed_value: int = 3) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.clock = func() -> float: return now_s
	shell.seed_source = func() -> int: return seed_value
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event)


func test_the_page_reads_the_promise_and_every_line_under_its_header() -> void:
	var page := _page()
	var book := _book(3)
	page.show_state(book, 3, -1.0)
	assert_eq(page.title_label.text, "La libreta")
	assert_eq(page.headers(), PackedStringArray(["Día 1 · Milla 0", "Día 2 · Milla 6", "Día 3 · Milla 20"]))
	assert_eq(page.texts()[0], book.promise().text_es, "the promise first")
	assert_eq(page.texts()[1], book.entries[0]["es"])
	assert_eq(page.texts()[2], book.entries[1]["es"])
	var written := PackedStringArray()
	for label: Label in page.scroll.find_children("*", "Label", true, false):
		written.append(label.text)
	assert_eq(written.size(), 6, "a header and a line per entry")
	assert_true(written.has(book.promise().text_es) and written.has("Día 3 · Milla 20"), "on the page as labels")


func test_the_route_marks_every_stop_with_its_miles_and_the_party() -> void:
	var page := _page()
	page.show_state(_book(3), 3, -1.0)
	await wait_process_frames(2)
	assert_eq(page.route_title.text, "La ruta")
	assert_eq(page.where_label.text, "Milla 20 de 90")
	assert_eq(page.act_label.text, "Los cayos")
	var marks: Array[Dictionary] = page.stop_marks()
	assert_eq(marks.size(), Journey.island_count(), "a mark per stop")
	var labels := PackedStringArray()
	var states: Array[JourneyRow.Stop] = []
	for mark: Dictionary in marks:
		labels.append(mark["label"])
		states.append(mark["state"])
	assert_eq(labels, PackedStringArray(["Milla 0", "Milla 6", "Milla 20", "Milla 35", "Milla 52", "Milla 70"]))
	assert_eq(states, [S.REACHED, S.REACHED, S.CURRENT, S.AHEAD, S.AHEAD, S.AHEAD] as Array[JourneyRow.Stop])
	assert_eq(states, JourneyRow.stop_states(3, false), "the journey row's own rule")
	assert_eq(page.act_names(), PackedStringArray(["La costa", "Los cayos", "La corriente"]))
	assert_eq(page.party_rect().get_center().y, marks[2]["y"] + 0.5, "the party stands on island 3's mark")
	# To scale, Cuba at the bottom: each stop is above the one before with room for its label.
	var last: float = INF
	for mark: Dictionary in marks:
		assert_lte(mark["y"], last - LibretaPage.LINE_HEIGHT, "%s clear of the stop before" % mark["label"])
		last = mark["y"]
	assert_lte(page.mile_y(90.0), last - LibretaPage.LINE_HEIGHT, "land above the last stop")
	var shown := PackedStringArray()
	for label: Label in page.route_labels():
		shown.append(label.text)
		assert_true(page.page_rect().encloses(label.get_global_rect()), "'%s' on the paper: %s" % [label.text, label.get_global_rect()])
		assert_lte(label.get_minimum_size().x, label.size.x, "'%s' fits its column" % label.text)
	assert_true(shown.has("Milla 90 · Tierra"), "land is named")


func test_the_page_fits_the_view() -> void:
	var page := _page()
	page.show_state(_book(6), 6, -1.0)
	await wait_process_frames(2)
	assert_true(VIEW.encloses(page.page_rect()), "the paper inside 640x360: %s" % page.page_rect())
	assert_true(VIEW.encloses(page.back_button.get_global_rect()))
	assert_false(page.page_rect().intersects(page.back_button.get_global_rect()), "Volver under the paper")
	assert_true(page.page_rect().encloses(page.track_rect()))
	assert_eq(page.page.theme_type_variation, &"PaperOver", "the cover and the paper are the picture behind it")
	assert_eq(get_viewport().gui_get_focus_owner(), page.back_button, "Volver focused")


func test_at_sea_the_party_is_between_two_stops() -> void:
	var page := _page()
	page.show_state(_book(3), 3, 0.5)
	await wait_process_frames(2)
	assert_eq(page.where_label.text, "Milla 28 de 90", "half of the 15 miles from 20 to 35")
	assert_eq(page.act_label.text, "En el mar")
	var marks: Array[Dictionary] = page.stop_marks()
	assert_eq(marks[2]["state"], S.REACHED, "the island left is reached and none is current")
	var y: float = page.party_rect().get_center().y
	assert_lt(y, marks[2]["y"], "past island 3")
	assert_gt(y, marks[3]["y"], "short of island 4")
	# A crossing off the journey (RunHud gives it progress 0) rests on the stop left.
	page.show_state(_book(3), 3, 0.0)
	assert_eq(page.where_label.text, "Milla 20 de 90")
	assert_almost_eq(page.party_rect().get_center().y, float(marks[2]["y"]), 1.0)


func test_english() -> void:
	var page := _page()
	var book := _book(2)
	page.show_state(book, 2, -1.0, "en")
	assert_eq(page.title_label.text, "The libreta")
	assert_eq(page.route_title.text, "The route")
	assert_eq(page.headers(), PackedStringArray(["Day 1 · Mile 0", "Day 2 · Mile 6"]))
	assert_eq(page.texts()[0], book.promise().text_en)
	assert_eq(page.where_label.text, "Mile 6 of 90")
	assert_eq(page.act_label.text, "The coast")
	assert_eq(page.stop_marks()[1]["label"], "Mile 6")
	assert_eq(page.act_names()[2], "The current")


func test_another_journey_is_a_data_edit() -> void:
	var short := JourneyData.new()
	short.total_miles = 40
	short.islands = [&"sandbar", &"coast_cay", &"reef_traps"] as Array[StringName]
	short.island_miles = PackedInt32Array([0, 10, 25])
	short.act_starts = PackedInt32Array([1, 3])
	short.act_names_es = PackedStringArray(["La costa", "El arrecife"])
	short.act_names_en = PackedStringArray(["The coast", "The reef"])
	Journey.use(short)
	var page := _page()
	page.show_state(null, 2, -1.0)
	assert_eq(page.stop_marks().size(), 3)
	assert_eq(page.where_label.text, "Milla 10 de 40")
	assert_eq(page.act_names(), PackedStringArray(["La costa", "El arrecife"]))
	assert_true(page.headers().is_empty(), "without a libreta the route still shows")


func test_a_long_libreta_scrolls_with_up_and_down() -> void:
	var page := _page()
	var book := _book(6)
	for extra: int in 8:
		book.entries.append({"index": 6, "day": 7 + extra, "mile": 66, "id": &"x", "es": "Una línea más que no cabe en la hoja, pa' que haya que bajar. " + str(extra), "en": "", "note": StringName("n%d" % extra)})
	page.show_state(book, 6, -1.0)
	await wait_process_frames(3)
	assert_eq(page.headers().size(), 14)
	assert_gt(page.scroll.get_v_scroll_bar().max_value, page.scroll.size.y, "more than the page holds")
	assert_eq(page.scroll.scroll_vertical, 0, "it opens on the promise")
	_press(LibretaPage.SCROLL_DOWN)
	_press(LibretaPage.SCROLL_DOWN)
	assert_eq(page.scroll.scroll_vertical, 2 * LibretaPage.SCROLL_STEP_PX, "the down key and the D-pad scroll it")
	_press(LibretaPage.SCROLL_UP)
	assert_eq(page.scroll.scroll_vertical, LibretaPage.SCROLL_STEP_PX)
	assert_eq(get_viewport().gui_get_focus_owner(), page.back_button, "the focus stays on Volver")


func test_volver_and_esc_close_it() -> void:
	var page := _page()
	watch_signals(page)
	page.back_button.pressed.emit()
	assert_signal_emit_count(page, "back_requested", 1)
	_press(&"ui_cancel")
	assert_signal_emit_count(page, "back_requested", 2)


func test_the_menu_opens_it_paused_in_a_solo_run_and_esc_goes_back() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	keeper.card.clear()
	await wait_process_frames(2)
	var menu: PauseMenu = shell.hud.pause_menu
	assert_true(menu.open())
	assert_true(get_tree().paused, "a solo run is frozen under the menu")
	assert_eq(menu.libreta_button.text, "Libreta")
	menu.libreta_button.pressed.emit()
	await wait_process_frames(2)
	var page := menu.view as LibretaPage
	assert_not_null(page, "the page is the menu's view")
	assert_false(menu.frame.visible, "the buttons give way to it")
	assert_true(page.can_process(), "it runs while the run is paused")
	assert_eq(page.headers(), PackedStringArray(["Día 1 · Milla 0"]))
	assert_eq(page.texts()[0], keeper.book().promise().text_es, "this player's promise")
	assert_eq(page.where_label.text, "Milla 0 de 90")
	assert_eq(page.act_label.text, "La costa")
	assert_eq(page.stop_marks()[0]["state"], S.CURRENT)
	assert_true(get_tree().paused, "still paused")
	_press(&"ui_cancel")
	await wait_process_frames(1)
	assert_null(menu.view, "the back action closes the page")
	assert_true(menu.visible, "back on the menu")
	assert_eq(get_viewport().gui_get_focus_owner(), menu.libreta_button, "Libreta focused again")
	menu.libreta_button.pressed.emit()
	_press(PauseMenu.ACTION)
	assert_null(menu.view, "Esc and Start close it too")
	menu.resume()
	assert_false(get_tree().paused)


func test_it_follows_the_run_and_changes_nothing() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	keeper.card.clear()
	var entries_before: Array[Dictionary] = keeper.book().entries.duplicate(true)
	var state_before: Dictionary = shell.session.world_state.duplicate(true)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_libreta()
	await wait_process_frames(2)
	var page := menu.view as LibretaPage
	assert_eq(page.headers(), PackedStringArray(["Día 1 · Milla 0", "Día 1 · Milla %d" % Journey.mile_at(2)]))
	assert_eq(page.texts()[1], keeper.book().entries[0]["es"], "island 2's line")
	assert_eq(page.where_label.text, "Milla 6 de 90")
	assert_eq(page.stop_marks()[1]["state"], S.CURRENT)
	assert_false(keeper.card.is_showing(), "it shows no card")
	assert_eq(keeper.book().entries, entries_before, "it writes nothing")
	assert_eq(shell.session.world_state, state_before, "and changes nothing of the run")
	assert_false(FileAccess.file_exists(Perfil.path_beside(settings_path)), "the profile is not touched")
	menu.resume()


func test_a_bare_session_has_the_route_and_no_lines() -> void:
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var menu := (load("res://scenes/ui/pause_menu.tscn") as PackedScene).instantiate() as PauseMenu
	menu.session = session
	add_child_autofree(menu)
	menu.open()
	menu.open_libreta()
	await wait_process_frames(2)
	var page := menu.view as LibretaPage
	assert_true(page.headers().is_empty(), "no libreta keeper, no line")
	assert_eq(page.where_label.text, "Milla 0 de 90")
	assert_eq(page.stop_marks().size(), Journey.island_count())
	menu.resume()

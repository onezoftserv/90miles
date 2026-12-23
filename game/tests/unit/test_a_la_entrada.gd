extends GutTest
## a-la-entrada (ui-shell "Title screen", "Settings", "Menu windows", "Run menu", "Controles card"): the
## logo and a picture on every button of the title and the run menu, the hint beside the focused button,
## the settings with each choice beside its name, the volumes as cells, and the keys as caps. Exactly 1
## player, offline, in both languages.

const TITLE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const SETTINGS: PackedScene = preload("res://scenes/shell/settings_screen.tscn")
const SOUND: PackedScene = preload("res://scenes/shell/sound_screen.tscn")
const CARD: PackedScene = preload("res://scenes/shell/controls_card.tscn")
const JOIN: PackedScene = preload("res://scenes/shell/join_screen.tscn")
const PAUSE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)

var settings_path: String = UserTmp.path("test_a_la_entrada_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	Habla.set_locale("es")
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func _title() -> TitleScreen:
	var title := TITLE.instantiate() as TitleScreen
	add_child_autofree(title)
	return title


func test_every_button_of_the_title_has_its_own_picture_and_room_for_its_words() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var title := _title()
		title.offer_run(3, 4)
		await wait_process_frames(2)
		var pictures: Dictionary[Texture2D, bool] = {}
		assert_eq(title.buttons().size(), 9)
		for button: Button in title.buttons():
			assert_not_null(button.icon, button.text)
			assert_false(pictures.has(button.icon), "'%s' has a picture of its own" % button.text)
			pictures[button.icon] = true
			assert_gte(button.size.x, button.get_minimum_size().x, "'%s' is whole" % button.text)
			assert_lt(button.get_global_rect().end.y, TitleScreen.HINT_BOTTOM, "'%s' over the version" % button.text)


func test_the_hint_stands_beside_the_focused_button_and_inside_the_view() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var title := _title()
		title.offer_run(3, 4)
		title.show_error("No se pudo abrir el puerto 7777.")
		for button: Button in title.buttons():
			button.grab_focus()
			await wait_process_frames(2)
			var hint: Rect2 = title.hint.get_global_rect()
			var row: Rect2 = button.get_global_rect()
			assert_true(VIEW.encloses(hint), "'%s': %s" % [button.text, hint])
			assert_lte(hint.end.y, TitleScreen.HINT_BOTTOM, button.text)
			assert_gt(hint.position.x, (title.get_node(^"%Menu") as Control).get_global_rect().end.x, "clear of the menu")
			assert_lte(hint.position.y, row.position.y, button.text)
			assert_gt(hint.end.y, row.position.y, "level with '%s'" % button.text)
			assert_true(title.status.is_visible_in_tree(), "the red band goes with it")


func test_a_gamepad_walks_from_the_ways_to_play_to_the_rest_and_back() -> void:
	var title := _title()
	await wait_process_frames(2)
	var menu: Array[Button] = title.buttons()
	assert_eq(menu[3].find_valid_focus_neighbor(SIDE_BOTTOM), menu[4], "Recuerdos, down: Ajustes")
	assert_eq(menu[4].find_valid_focus_neighbor(SIDE_RIGHT), menu[5], "right: Controles")
	assert_eq(menu[5].find_valid_focus_neighbor(SIDE_BOTTOM), menu[7], "down: Salir")
	assert_eq(menu[7].find_valid_focus_neighbor(SIDE_LEFT), menu[6], "left: Créditos")
	assert_eq(menu[5].find_valid_focus_neighbor(SIDE_TOP), menu[3], "and up again")


func test_a_volume_is_as_many_cells_as_tens() -> void:
	var screen := SOUND.instantiate() as SoundScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new(settings_path))
	assert_eq(screen.bars[&"volume"].level, 8)
	assert_eq(screen.bars[&"music"].level, 10)
	screen.step(&"music", -1)
	assert_eq(screen.bars[&"music"].level, 9)
	assert_eq(screen.bars[&"music"].most, GameSettings.MAX_VOLUME)
	var settings := SETTINGS.instantiate() as SettingsScreen
	add_child_autofree(settings)
	settings.bind(GameSettings.new(settings_path))
	settings.step_volume(-1)
	assert_eq(settings.volume_bar.level, settings.settings.volume)


func test_the_settings_are_as_wide_in_a_run_and_stay_in_the_middle() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var paper := SETTINGS.instantiate() as SettingsScreen
		add_child_autofree(paper)
		paper.bind(GameSettings.new(settings_path))
		var dark := SETTINGS.instantiate() as SettingsScreen
		add_child_autofree(dark)
		dark.bind(GameSettings.new(settings_path))
		dark.hide_name()
		MenuLook.to_run(dark)
		await wait_process_frames(2)
		assert_eq(dark.panel.size.x, paper.panel.size.x, locale)
		assert_lt(dark.panel.size.y, paper.panel.size.y, "it ends where its rows do")
		for screen: SettingsScreen in [paper, dark]:
			assert_true(VIEW.encloses(screen.panel.get_global_rect()), "%s: %s" % [locale, screen.panel.get_global_rect()])
			assert_almost_eq(screen.panel.get_global_rect().get_center(), Vector2(320.0, 180.0), Vector2(1.0, 1.0))
		assert_eq(dark.volume_bar.theme_type_variation, MenuLook.LEVEL, "dark in a run")
		var scale_name := paper.get_node(^"%Rows/ScaleRow/ScaleLabel") as Label
		assert_almost_eq(scale_name.get_global_rect().get_center().y, paper.scale_picker.get_global_rect().get_center().y, 1.0, "a choice beside its name")


func test_the_card_draws_each_key_as_a_cap() -> void:
	var card := CARD.instantiate() as ControlsCard
	add_child_autofree(card)
	await wait_process_frames(2)
	var written := PackedStringArray()
	for cell: Label in card.grid.get_children():
		written.append(cell.text)
	for cap: String in ["[W] [A] [S] [D]", "[E]", "[Ctrl] / [C]", "[1] … [=]", "[F11] / [Alt]+[Intro]", "[Palanca izq.]", "[Cruz ←] [Cruz →]", "[B] / [LT]", "—"]:
		assert_has(written, cap)
	assert_eq(card.shown[&"pick_item"][2], "Cruz ← →", "in plain words the row stays as it was")
	assert_true(VIEW.encloses(card.panel.get_global_rect()))


func test_the_join_window_has_no_hole_and_the_caret_waits_after_the_words() -> void:
	var join := JOIN.instantiate() as JoinScreen
	add_child_autofree(join)
	await wait_process_frames(1)
	assert_false(join.status.visible, "nothing to say")
	join.show_failed()
	assert_true(join.status.visible)
	var settings := SETTINGS.instantiate() as SettingsScreen
	add_child_autofree(settings)
	var kept := GameSettings.new(settings_path)
	kept.player_name = "Yuni"
	settings.bind(kept)
	assert_eq(settings.name_field.caret_column, 4)


func test_every_button_of_the_run_menu_has_its_picture_in_one_window() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var menu := PAUSE.instantiate() as PauseMenu
		add_child_autofree(menu)
		menu.visible = true
		menu.leave_button.visible = true
		menu.invite_button.visible = true
		menu.line.visible = true
		await wait_process_frames(2)
		assert_true(VIEW.encloses(menu.frame.get_global_rect()), "%s" % menu.frame.get_global_rect())
		var box := menu.get_node(^"%Box") as Control
		for button: Button in box.find_children("*", "Button", false):
			assert_not_null(button.icon, button.text)
			assert_gte(button.size.x, button.get_minimum_size().x, "'%s' is whole" % button.text)

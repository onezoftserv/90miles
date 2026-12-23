extends GutTest
## las-licencias: on a phone the credits open a page with every licence the copy carries, whole, and one player
## alone and offline reads them with a finger; on a computer they are files beside the program.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const CREDITS_SCENE: PackedScene = preload("res://scenes/shell/credits_screen.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)

var settings_path: String = UserTmp.path("test_las_licencias.cfg")
var window_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Input.emulate_touch_from_mouse = false
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	Habla.set_locale("es")
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _frame(screen: Vector2i = WIDE_PHONE) -> PhoneFrame:
	get_window().size = screen
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	# A headless screen counts as one a finger drags only with this.
	Input.emulate_touch_from_mouse = true
	return frame


func _touch(frame: PhoneFrame, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	get_window().push_input(event, true)


func _tap_on(frame: PhoneFrame, button: Button) -> void:
	for down: bool in [true, false]:
		_touch(frame, button.get_global_rect().get_center(), down)
		await _frames(1)


func _is_for_a_finger(screen: Control, what: String) -> void:
	await _frames(3)
	assert_eq(FingerChecks.slips(screen), PackedStringArray(), what)


func _squeezed(words: String) -> String:
	return " ".join(words.replace("\n", " ").replace("\t", " ").split(" ", false))


func _licences(frame: PhoneFrame) -> LicencesPage:
	frame.shell.show_credits()
	await _frames(3)
	await _tap_on(frame, frame.shell.screen.find_child("Licences", true, false) as Button)
	await _frames(3)
	return frame.shell.screen.find_children("*", "LicencesPage", true, false)[0] as LicencesPage


func test_every_licence_is_there_word_for_word_with_whose_things_it_is_for() -> void:
	var said: Dictionary[String, String] = {}
	for row: PackedStringArray in LicencesPage.everything():
		said[row[0]] = _squeezed(row[1])
	assert_eq(said[LicencesPage.ENGINE], _squeezed(Engine.get_license_text()))
	assert_eq(said["PressStart2P"], _squeezed(FileAccess.get_file_as_string("res://assets/fonts/PressStart2P-OFL.txt")))
	var texts: Dictionary = Engine.get_license_info()
	for licence: String in texts:
		assert_true(said[LicencesPage.KNOWN_AS.get(licence, licence)].ends_with(_squeezed(texts[licence])), licence)
	var all: String = " ".join(said.values())
	for part: Dictionary in Engine.get_copyright_info():
		for piece: Dictionary in part["parts"]:
			for owner: String in piece["copyright"]:
				assert_true(all.contains(_squeezed(owner)), "%s, of %s" % [part["name"], owner])
	for one: Array in LicencesPage.OF_THE_PHONE:
		assert_true(said[one[2]].contains("%s © %s" % [one[0], one[1]]), one[0])


func test_a_phones_copy_takes_the_fonts_licence_along() -> void:
	var presets := ConfigFile.new()
	assert_eq(presets.load("res://export_presets.cfg"), OK)
	for section: String in presets.get_sections():
		if presets.get_value(section, "platform", "") == "Android":
			var taken: String = presets.get_value(section, "include_filter")
			assert_true("assets/fonts/PressStart2P-OFL.txt".match(taken), taken)
			return
	fail_test("no Android preset")


func test_every_licence_fits_a_finger() -> void:
	for screen: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		var frame := _frame(screen)
		if screen == WIDE_PHONE:
			Habla.set_locale("en")
		var page: LicencesPage = await _licences(frame)
		assert_gt(page.rows().size(), 15)
		for index: int in page.rows().size():
			page.show_row(index)
			await _is_for_a_finger(page, page.rows()[index].text)
		frame.free()


func test_dragging_the_list_leaves_the_text_where_it_is() -> void:
	var frame := _frame()
	var page: LicencesPage = await _licences(frame)
	await _tap_on(frame, page.rows()[2])
	var scroll := page.text.get_parent() as ScrollContainer
	await _frames(2)
	scroll.scroll_vertical = 100
	var at: Vector2 = page.rows()[4].get_global_rect().get_center()
	_touch(frame, at, true)
	for step: int in 6:
		at.y -= 12.0
		var moved := InputEventScreenDrag.new()
		moved.position = frame.picture.position + at * frame.fit.scale
		moved.relative = Vector2(0.0, -12.0) * frame.fit.scale
		get_window().push_input(moved, true)
		await _frames(1)
	_touch(frame, at, false)
	await _frames(2)
	assert_gt((page.list.get_parent() as ScrollContainer).scroll_vertical, 0, "the list was dragged")
	assert_true(page.rows()[2].button_pressed)
	assert_eq(scroll.scroll_vertical, 100)


func test_on_a_computer_the_credits_have_no_such_page() -> void:
	assert_false(TouchNames.on)
	var credits := CREDITS_SCENE.instantiate() as CreditsScreen
	add_child_autofree(credits)
	assert_null(credits.find_child("Licences", true, false))


func test_alone_a_finger_reads_one_and_goes_back_to_the_credits() -> void:
	var frame := _frame()
	assert_eq(multiplayer.get_peers().size(), 0)
	var page: LicencesPage = await _licences(frame)
	var credits := frame.shell.screen as CreditsScreen
	assert_false((credits.get_node(^"Panel") as Control).visible)
	assert_eq(page.text.text, LicencesPage.everything()[0][1])
	await _tap_on(frame, page.rows()[2])
	assert_eq(page.text.text, LicencesPage.everything()[2][1])
	assert_eq(page.rows().map(func(row: Button) -> bool: return row.button_pressed).count(true), 1)
	assert_true(page.rows()[2].button_pressed, "and which one it is shows")
	var scroll := page.text.get_parent() as ScrollContainer
	await _frames(2)
	scroll.scroll_vertical = 200
	await _tap_on(frame, page.rows()[3])
	assert_eq(scroll.scroll_vertical, 0, "another one is read from its top")
	await _tap_on(frame, page.back_button)
	await _frames(2)
	assert_false(is_instance_valid(page))
	assert_true((credits.get_node(^"Panel") as Control).visible)
	page = await _licences(frame)
	credits = frame.shell.screen as CreditsScreen
	frame.go_back()
	await _frames(8)
	assert_false(is_instance_valid(page), "the phone's back closes it")
	assert_eq(frame.shell.screen, credits, "and only it")

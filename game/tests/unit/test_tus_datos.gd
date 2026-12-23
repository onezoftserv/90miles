extends GutTest
## tus-datos: on a phone the credits open a page that says what the game knows of a player, one player alone and
## offline reads it with a finger, and what it promises is what the code does.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const CREDITS_SCENE: PackedScene = preload("res://scenes/shell/credits_screen.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)

var settings_path: String = UserTmp.path("test_tus_datos.cfg")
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


func _page(frame: PhoneFrame) -> LicencesPage:
	frame.shell.show_credits()
	await _frames(3)
	await _tap_on(frame, frame.shell.screen.find_child("YourData", true, false) as Button)
	await _frames(3)
	return frame.shell.screen.find_children("*", "LicencesPage", true, false)[0] as LicencesPage


func test_alone_a_finger_reads_it_all_and_goes_back_to_the_credits() -> void:
	for screen: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		for english: bool in [false, true]:
			var frame := _frame(screen)
			Habla.set_locale("en" if english else "es")
			assert_eq(multiplayer.get_peers().size(), 0)
			var page: LicencesPage = await _page(frame)
			assert_eq(page.text.text, "\n\n".join(PhonePrivacy.lines(english)))
			assert_false(page.list.is_visible_in_tree(), "one text needs no list")
			await _is_for_a_finger(page, "%s, english %s" % [screen, english])
			var scroll := page.text.get_parent() as ScrollContainer
			scroll.scroll_vertical = 100000
			await _frames(2)
			assert_lte(page.text.get_global_rect().end.y, scroll.get_global_rect().end.y, "to its last line")
			frame.go_back()
			await _frames(8)
			assert_false(is_instance_valid(page), "the phone's back closes it")
			assert_true(frame.shell.screen is CreditsScreen, "and only it")
			frame.free()


func test_on_a_computer_the_credits_have_no_such_page() -> void:
	assert_false(TouchNames.on)
	var credits := CREDITS_SCENE.instantiate() as CreditsScreen
	add_child_autofree(credits)
	assert_null(credits.find_child("YourData", true, false))


func test_the_page_on_the_web_says_the_same() -> void:
	var page: String = FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/release/privacy.md"))
	assert_false(page.is_empty())
	for english: bool in [false, true]:
		for line: String in PhonePrivacy.lines(english):
			assert_true(page.contains("\n%s\n" % line), line.left(60))


# --- what it promises -------------------------------------------------------------------------------

func test_the_copy_asks_for_what_the_text_names_and_the_phones_backup_is_named() -> void:
	var presets := ConfigFile.new()
	assert_eq(presets.load("res://export_presets.cfg"), OK)
	for section: String in presets.get_sections():
		if presets.get_value(section, "platform", "") != "Android":
			continue
		var options: String = section + ".options"
		var asked: Array[String] = []
		for key: String in presets.get_section_keys(options):
			if key.begins_with("permissions/") and presets.get_value(options, key):
				asked.append(key)
		assert_eq(asked, ["permissions/internet", "permissions/vibrate"] as Array[String], "a new one goes into PhonePrivacy too")
		# telefono-nuevo: the phone's own backup may take the files along, and the text says so.
		assert_true(presets.get_value(options, "user_data_backup/allow"))
		assert_string_contains(PhonePrivacy.TEXT[2][0], "copia de seguridad de Android")
		assert_string_contains(PhonePrivacy.TEXT[2][1], "Android's backup")
		assert_false(presets.get_value(options, "package/retain_data_on_uninstall"))
		return
	fail_test("no Android preset")


func test_nothing_in_the_game_calls_the_web() -> void:
	var calls := RegEx.create_from_string("HTTPRequest|HTTPClient|WebSocket|StreamPeerTLS|shell_open|https?://")
	var read: int = 0
	for folder: String in ["res://scripts", "res://scenes"]:
		for path: String in _scripts_in(folder):
			read += 1
			for line: String in FileAccess.get_file_as_string(path).split("\n"):
				if not line.strip_edges().begins_with("#") and calls.search(line) != null:
					fail_test("%s: %s" % [path, line.strip_edges()])
	assert_gt(read, 300)


func _scripts_in(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			found.append(folder.path_join(file))
	for inside: String in DirAccess.get_directories_at(folder):
		found.append_array(_scripts_in(folder.path_join(inside)))
	return found

extends GutTest
## la-libreta-al-dedo: on a phone the libreta's route is read in large letters, its writing moves under a finger
## and its notes are pressed with one. Everything here is 1 player, offline.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const LIBRETA_SCENE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const SCREENS: Array[Vector2i] = [Vector2i(2400, 1080), Vector2i(1920, 1080)]
const SEEDS: int = 12

var settings_path: String = UserTmp.path("test_la_libreta_al_dedo.cfg")
var window_size: Vector2i = Vector2i.ZERO
var frame: PhoneFrame = null
var page: LibretaPage = null


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale("es")
	get_window().size = window_size
	get_tree().paused = false
	NetManager.leave()
	WeatherManager.stop()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A run of one on a phone, with the libreta open from the menu.
func _open(screen: Vector2i = SCREENS[0]) -> void:
	get_window().size = screen
	frame = FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	await _frames(2)
	(frame.shell.screen as TitleScreen).solo_requested.emit()
	await FingerChecks.loaded(frame)
	frame.go_back()
	await _frames(2)
	var menu: PauseMenu = frame.shell.hud.pause_menu
	menu.open_libreta()
	page = menu.view as LibretaPage
	await _frames(3)


# The page on island `island` of the run dealt from `book_seed`, with every fork known and notes taken.
func _show(island: int, book_seed: int, locale: String, sea: float = -1.0) -> void:
	page.session = null
	var book := Libreta.open(book_seed, 0)
	var path: Dictionary = {}
	for stop: int in range(1, island + 1):
		if stop > 1:
			book.write_arrival(stop, stop, {})
		path[stop] = Journey.offers(stop, book_seed)[0]
	book.see_ahead(Journey.island_count())
	var notes := Apuntes.new()
	for id: StringName in [&"land_crab", &"reef_shark", &"soldier"]:
		notes.observe([id] as Array[StringName], notes.table.watch_s)
	page.apuntes = notes
	page.way_out = PackedStringArray(["La balsa: 0/6 Madera de la costa, 0/2 Cámara, 0/3 Soga."])
	page.show_state(book, island, sea, locale, path)
	await _frames(3)


func _frames(count: int) -> void:
	for index: int in count:
		await get_tree().process_frame


func _touch(at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	Input.parse_input_event(event)
	await _frames(2)


func test_all_of_it_is_read_and_pressed_in_both_languages_whatever_the_run_dealt() -> void:
	for screen: Vector2i in SCREENS:
		await _open(screen)
		assert_eq(FingerChecks.slips(page), PackedStringArray(), "just begun")
		for book_seed: int in SEEDS:
			for locale: String in ["es", "en"]:
				await _show(1 + book_seed % Journey.island_count(), book_seed, locale, 0.4 if book_seed % 3 == 0 and book_seed % Journey.island_count() < 5 else -1.0)
				assert_eq(FingerChecks.slips(page), PackedStringArray(), "%s, seed %d in %s" % [screen, book_seed, locale])
		frame.free()


func test_the_route_is_in_large_letters_beside_its_marks() -> void:
	await _open()
	await _show(4, 5, "es")
	for label: Label in page.route_labels() + page.fork_labels():
		assert_eq(label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
		assert_true(page.track_rect().encloses(label.get_global_rect()), "%s is on the route" % label.text)
	var marks: Array[Dictionary] = page.stop_marks()
	for i: int in marks.size():
		var label: Label = page.route_labels()[i]
		assert_almost_eq(label.position.y + label.size.y / 2.0, float(marks[i]["y"]), 3.0, "%s by its island" % label.text)


func test_a_finger_takes_a_note_out_of_use_and_puts_it_back() -> void:
	await _open()
	await _show(4, 5, "es")
	page.scroll.ensure_control_visible(page.apunte_buttons()[0])
	await _frames(2)
	var note: Button = page.apunte_buttons()[0]
	assert_gte(note.size.y, FingerMenus.TALL)
	var of: StringName = note.get_meta(&"apunte")
	for turn: int in 2:
		var used: bool = page.apuntes.in_use.has(of)
		var at: Vector2 = FingerChecks.seen(page.apunte_buttons()[0]).get_center()
		await _touch(at, true)
		await _touch(at, false)
		assert_ne(page.apuntes.in_use.has(of), used)
	assert_gte(page.back_button.size.y, FingerMenus.TALL)
	await _touch(page.back_button.get_global_rect().get_center(), true)
	await _touch(page.back_button.get_global_rect().get_center(), false)
	assert_null(frame.shell.hud.pause_menu.view, "and the way out is at the foot")


func test_a_computer_has_the_page_its_scene_draws() -> void:
	var plain := LIBRETA_SCENE.instantiate() as LibretaPage
	add_child_autofree(plain)
	await _frames(2)
	assert_true(plain.route_title.visible)
	assert_true(plain.act_label.visible)
	assert_eq(plain.line_px, 10.0)
	assert_eq(plain.words_y, 0.0)

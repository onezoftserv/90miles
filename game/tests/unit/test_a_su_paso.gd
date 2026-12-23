extends GutTest
## a-su-paso: a phone that cannot draw 60 pictures a second draws 30 at an even pace, and one whose owner
## wants the battery to last draws 30 from the start. A computer draws what it drew.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)

var settings_path: String = UserTmp.path("test_a_su_paso.cfg")
var window_size: Vector2i = Vector2i.ZERO
var now_us: int = 0


func before_each() -> void:
	window_size = get_window().size
	now_us = 0
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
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
	return frame


# `seconds` of pictures, each `ms` after the one before.
func _draw(pace: PhonePace, seconds: float, ms: float, playing: bool = true) -> void:
	for picture: int in ceili(seconds * 1000.0 / ms):
		now_us += int(ms * 1000.0)
		pace.drawn(now_us, playing)


# --- what it decides ----------------------------------------------------------------------------------

func test_a_phone_that_holds_sixty_keeps_them() -> void:
	var pace := PhonePace.new()
	_draw(pace, 60.0, 1000.0 / 60.0)
	assert_eq(pace.limit(), PhonePace.FULL)
	_draw(pace, 60.0, 18.5)
	assert_eq(pace.limit(), PhonePace.FULL, "54 a second is close enough")


func test_a_phone_that_cannot_goes_to_an_even_thirty_and_stays() -> void:
	var pace := PhonePace.new()
	_draw(pace, PhonePace.WINDOW_S * (PhonePace.SLOW_WINDOWS - 1), 24.0)
	assert_eq(pace.limit(), PhonePace.FULL, "not at the first stumble")
	_draw(pace, PhonePace.WINDOW_S * 2.0, 24.0)
	assert_eq(pace.limit(), PhonePace.EVEN)
	_draw(pace, 60.0, 1000.0 / 30.0)
	assert_eq(pace.limit(), PhonePace.EVEN, "it never goes up and down")


func test_a_stop_now_and_then_is_no_slow_phone() -> void:
	var pace := PhonePace.new()
	for turn: int in 10:
		_draw(pace, 6.0, 1000.0 / 60.0)
		_draw(pace, 0.7, 700.0)
	assert_eq(pace.limit(), PhonePace.FULL)


func test_menus_and_loads_say_nothing_of_a_phone() -> void:
	var pace := PhonePace.new()
	_draw(pace, 60.0, 40.0, false)
	assert_eq(pace.limit(), PhonePace.FULL)
	for turn: int in 10:
		_draw(pace, PhonePace.WINDOW_S * 0.9, 40.0)
		_draw(pace, 1.0, 40.0, false)
	assert_eq(pace.limit(), PhonePace.FULL, "nor the pieces of play between them")


func test_whoever_saves_battery_has_thirty_at_once_and_sixty_back() -> void:
	var pace := PhonePace.new()
	pace.saves = true
	assert_eq(pace.limit(), PhonePace.EVEN)
	_draw(pace, 30.0, 1000.0 / 30.0)
	pace.saves = false
	assert_eq(pace.limit(), PhonePace.FULL, "thirty that were asked for are not a slow phone's")


# --- the phone ----------------------------------------------------------------------------------------

func test_a_run_alone_on_a_slow_phone_is_drawn_at_an_even_pace() -> void:
	var before: int = Engine.max_fps
	var frame := _frame()
	await _frames(2)
	assert_eq(Engine.max_fps, PhonePace.FULL)
	frame.shell.start_solo()
	await _frames(4)
	assert_eq(frame.shell.session.peer_ids().size(), 1)
	assert_true(frame.is_played())
	now_us = Time.get_ticks_usec()
	_draw(frame.pace, PhonePace.WINDOW_S * (PhonePace.SLOW_WINDOWS + 1), 30.0)
	await _frames(1)
	assert_eq(Engine.max_fps, PhonePace.EVEN)
	frame.go_back()
	await _frames(4)
	assert_false(frame.is_played(), "its menu")
	frame.free()
	assert_eq(Engine.max_fps, before, "a computer's is what it was")


func test_comodidad_has_a_box_for_the_battery_that_is_kept() -> void:
	for screen: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		for language: String in ["es", "en"]:
			var frame := _frame(screen)
			Habla.set_locale(language)
			frame.shell.show_settings()
			var ajustes := frame.shell.screen as SettingsScreen
			ajustes.open_comfort()
			await _frames(3)
			assert_eq(FingerChecks.slips(ajustes.comfort_screen), PackedStringArray(), language)
			var box := ajustes.comfort_screen.find_child("Battery", true, false) as CheckBox
			assert_false(box.button_pressed)
			box.button_pressed = true
			await _frames(1)
			assert_eq(Engine.max_fps, PhonePace.EVEN)
			assert_true(GameSettings.load_from(settings_path).saves_battery)
			ajustes._on_comfort_closed()
			ajustes.open_comfort()
			await _frames(3)
			box = ajustes.comfort_screen.find_child("Battery", true, false) as CheckBox
			assert_true(box.button_pressed, "it says what was chosen")
			box.button_pressed = false
			await _frames(1)
			assert_eq(Engine.max_fps, PhonePace.FULL)
			frame.free()


func test_a_computer_has_no_such_box() -> void:
	var screen := (load("res://scenes/shell/comfort_screen.tscn") as PackedScene).instantiate() as ComfortScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new(settings_path))
	await _frames(2)
	assert_null(screen.find_child("Battery", true, false))

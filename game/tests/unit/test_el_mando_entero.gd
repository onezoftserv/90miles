extends GutTest
## el-mando-entero: the menus with a gamepad alone, and the run that waits when the player cannot be
## playing. Every test here is exactly 1 player, offline, in the real shell with real input events;
## the co-op half is test_run_menu_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_el_mando_entero.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	_clear_files()
	var settings := GameSettings.new(settings_path)
	settings.player_name = "Yuni"
	settings.name_asked = true
	settings.save()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	await wait_process_frames(2)


func after_each() -> void:
	get_tree().paused = false
	NetManager.leave()
	_clear_files()


func _clear_files() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A gamepad button pressed and let go, as the pad sends it.
func _tap(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		await wait_process_frames(2)


func _focused() -> Control:
	return get_viewport().gui_get_focus_owner()


# Every control the D-pad reaches from the focused one.
func _reached() -> Array[Control]:
	var seen: Array[Control] = []
	var queue: Array[Control] = [_focused()]
	while not queue.is_empty():
		var at: Control = queue.pop_front()
		if at == null or seen.has(at):
			continue
		seen.append(at)
		for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			queue.append(at.find_valid_focus_neighbor(side))
	return seen


func test_a_presses_and_b_goes_back() -> void:
	(shell.screen as TitleScreen).focus_button(&"Controls")
	await _tap(JOY_BUTTON_A)
	assert_eq(shell.flow, GameShell.Flow.CONTROLS, "A opens Controles")
	await _tap(JOY_BUTTON_B)
	assert_eq(shell.flow, GameShell.Flow.TITLE, "B goes back")


func test_a_solo_run_starts_pauses_and_goes_on_with_the_gamepad_alone() -> void:
	(shell.screen as TitleScreen).focus_button(&"Solo")
	await _tap(JOY_BUTTON_A)
	if shell.flow == GameShell.Flow.TITLE:
		await _tap(JOY_BUTTON_A)
	assert_eq(shell.flow, GameShell.Flow.RUN, "A starts the run (the oficio window first)")
	if shell.hud == null:
		return
	await _tap(JOY_BUTTON_START)
	var menu: PauseMenu = shell.hud.pause_menu
	assert_true(menu.visible, "Start opens the menu")
	await _tap(JOY_BUTTON_DPAD_DOWN)
	assert_eq(_focused(), menu.libreta_button, "the D-pad moves down")
	await _tap(JOY_BUTTON_A)
	assert_not_null(menu.view, "A opens the libreta")
	await _tap(JOY_BUTTON_B)
	assert_null(menu.view, "B closes it")
	await _tap(JOY_BUTTON_DPAD_UP)
	await _tap(JOY_BUTTON_A)
	assert_false(menu.visible, "A on Seguir goes on")
	assert_false(get_tree().paused)


func test_the_dpad_reaches_every_setting_and_stays_in_the_window_on_top() -> void:
	shell.show_settings()
	await wait_process_frames(3)
	var screen := shell.screen as SettingsScreen
	assert_true(_reached().has(screen.volume_up), "the louder button too")
	assert_true(_reached().has(screen.back_button))
	screen.open_oficio()
	await wait_process_frames(3)
	for control: Control in _reached():
		assert_true(screen.oficio_screen.is_ancestor_of(control), "%s is in the oficio window" % control.name)
	await _tap(JOY_BUTTON_B)
	assert_null(screen.oficio_screen)
	assert_eq(_focused(), screen.oficio_button)
	assert_true(_reached().has(screen.back_button), "and the settings take the focus again")


func test_f11_shows_in_an_open_ajustes() -> void:
	shell.show_settings()
	await wait_process_frames(2)
	var screen := shell.screen as SettingsScreen
	assert_false(screen.fullscreen_box.button_pressed)
	var event := InputEventKey.new()
	event.physical_keycode = KEY_F11
	event.keycode = KEY_F11
	event.pressed = true
	Input.parse_input_event(event)
	await wait_process_frames(2)
	assert_true(shell.settings.fullscreen)
	assert_true(screen.fullscreen_box.button_pressed, "the box follows F11")


func test_a_solo_run_waits_when_the_window_loses_the_focus() -> void:
	shell.start_solo()
	await wait_process_frames(3)
	var menu: PauseMenu = shell.hud.pause_menu
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_true(menu.visible, "the menu opened")
	assert_true(get_tree().paused, "and the run stopped")
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert_true(get_tree().paused, "coming back does not start it by itself")
	menu.resume()
	assert_false(get_tree().paused)
	# The gamepad goes away.
	Input.joy_connection_changed.emit(0, true)
	assert_false(menu.visible, "plugging one in stops nothing")
	Input.joy_connection_changed.emit(0, false)
	assert_true(menu.visible, "an unplugged gamepad stops the run")


func test_the_pixel_filter_leaves_the_window_alone() -> void:
	shell.settings.ui_scale = 2
	shell.apply_display()
	var fitted: Vector2i = shell._display_applied
	shell.settings.pixel_filter = PixelFilter.Mode.SMOOTH
	assert_eq(shell._display_wanted(), fitted, "a filter is no reason to size the window")
	shell.settings.ui_scale = 1
	assert_ne(shell._display_wanted(), fitted, "a scale is")


# la-clave (ui-shell "Tengo una clave"): the clave's window with a gamepad and no keyboard.
func test_the_dpad_reaches_the_clave_and_start_takes_it() -> void:
	(shell.screen as TitleScreen).focus_button(&"Solo")
	await _tap(JOY_BUTTON_A)
	var title := shell.screen as TitleScreen
	var oficio: OficioScreen = title.oficio_screen
	assert_not_null(oficio)
	if oficio == null:
		return
	assert_has(_reached(), oficio.clave_button, "the D-pad gets to it")
	oficio.clave_button.grab_focus()
	await _tap(JOY_BUTTON_A)
	var window: ClaveScreen = oficio.clave_screen
	assert_eq(_focused(), window.field)
	var reached := _reached()
	for button: Button in [window.paste_button, window.back_button]:
		assert_has(reached, button)
	assert_true(reached.all(func(at: Control) -> bool: return window.is_ancestor_of(at)), "and stays in the window")
	await _tap(JOY_BUTTON_A)
	var letters: PadKeyboard = null
	for child: Node in window.get_children():
		if child is PadKeyboard:
			letters = child as PadKeyboard
	assert_not_null(letters, "A on the field opens the letters")
	if letters == null:
		return
	for letter: String in "guagua mango chancleta bolero":
		letters.write(letter)
	await _tap(JOY_BUTTON_START)
	assert_eq(title.clave, 1922252571, "Start is Enter")
	assert_null(oficio.clave_screen)
	assert_eq(_focused(), oficio.clave_button)
	await _tap(JOY_BUTTON_A)
	assert_eq(oficio.clave, 0, "and the same button drops it")

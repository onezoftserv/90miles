extends GutTest
## las-teclas-tuyas: changing keys and gamepad buttons (KeyBinds, KeysScreen). Exactly 1 player,
## offline, in the real shell with real input events. The input map belongs to one install, so a
## co-op run sees nothing of it.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)

var settings_path: String = UserTmp.path("test_las_teclas_tuyas.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	_clear_files()


func after_each() -> void:
	KeyBinds.apply({}, {})
	get_tree().paused = false
	NetManager.leave()
	_clear_files()


func _clear_files() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _open_shell() -> void:
	var settings := GameSettings.load_from(settings_path)
	settings.player_name = "Yuni"
	settings.name_asked = true
	settings.save()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	await wait_process_frames(2)


func _open_keys() -> KeysScreen:
	shell.show_controls()
	await wait_process_frames(2)
	var card := shell.screen as ControlsCard
	card.open_keys()
	await wait_process_frames(2)
	return card.keys_screen


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	await wait_process_frames(2)


func _button(button: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = down
	Input.parse_input_event(event)
	await wait_process_frames(2)


func _codes(action: StringName) -> PackedStringArray:
	var found := PackedStringArray()
	for event: InputEvent in InputMap.action_get_events(action):
		found.append(KeyBinds.code_of(event))
	return found


func test_a_new_key_works_is_named_and_is_kept() -> void:
	await _open_shell()
	var screen := await _open_keys()
	screen.key_buttons[&"interact"].pressed.emit()
	await _key(KEY_T, true)
	await _key(KEY_T, false)
	assert_eq(screen.waiting, &"")
	assert_eq(screen.key_buttons[&"interact"].text, "T")
	assert_eq((shell.screen as ControlsCard).shown[&"interact"][1], "T", "the card names it")
	assert_eq(InputLabels.label_for(&"interact", InputLabels.Device.KEYBOARD), "T", "and so does every prompt")
	assert_eq(InputLabels.label_for(&"interact", InputLabels.Device.GAMEPAD), "A", "the gamepad keeps its button")
	await _key(KEY_T, true)
	assert_true(Input.is_action_pressed(&"interact"), "T interacts")
	await _key(KEY_T, false)
	await _key(KEY_E, true)
	assert_false(Input.is_action_pressed(&"interact"), "E no longer does")
	await _key(KEY_E, false)
	# The next launch.
	KeyBinds.apply({}, {})
	assert_eq(_codes(&"interact")[0], "k%d" % KEY_E)
	shell.free()
	await _open_shell()
	assert_eq(_codes(&"interact")[0], "k%d" % KEY_T, "kept")


func test_a_used_key_is_swapped_and_nothing_stays_pressed() -> void:
	await _open_shell()
	var screen := await _open_keys()
	screen.key_buttons[&"interact"].pressed.emit()
	await _key(KEY_F, true)
	await _key(KEY_F, false)
	assert_eq(screen.key_buttons[&"interact"].text, "F")
	assert_eq(screen.key_buttons[&"use_item"].text, "E", "F was for using: the two swap")
	assert_eq(screen.hint.text, "Se cambió con: Usar objeto")
	for action: StringName in KeyBinds.KEY_ACTIONS:
		assert_false(Input.is_action_pressed(action), "%s is not left pressed" % action)


func test_the_menus_keep_their_keys_and_esc_changes_nothing() -> void:
	await _open_shell()
	var screen := await _open_keys()
	screen.key_buttons[&"run"].pressed.emit()
	for code: Key in [KEY_ENTER, KEY_F11, KEY_1]:
		await _key(code, true)
		await _key(code, false)
		assert_eq(screen.waiting, &"run", "%s is refused and the row still waits" % OS.get_keycode_string(code))
	assert_false(shell.settings.fullscreen, "F11 was only refused")
	await _key(KEY_ESCAPE, true)
	await _key(KEY_ESCAPE, false)
	assert_eq(screen.waiting, &"")
	assert_true(shell.settings.keys.is_empty())
	assert_eq(shell.flow, GameShell.Flow.CONTROLS, "Esc only gave up the change")


func test_a_gamepad_button_and_the_reset() -> void:
	await _open_shell()
	var screen := await _open_keys()
	screen.pad_buttons[&"interact"].grab_focus()
	await _button(JOY_BUTTON_A, true)
	await _button(JOY_BUTTON_A, false)
	assert_eq(screen.waiting, &"interact", "A on the row asks for the new button")
	await _button(JOY_BUTTON_X, true)
	await _button(JOY_BUTTON_X, false)
	assert_eq(screen.pad_buttons[&"interact"].text, "X")
	assert_eq(screen.pad_buttons[&"use_item"].text, "A")
	screen.pad_buttons[&"run"].grab_focus()
	await _button(JOY_BUTTON_A, true)
	await _button(JOY_BUTTON_A, false)
	assert_eq(screen.waiting, &"run", "A still works the menus")
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_LEFT
	trigger.axis_value = 0.9
	Input.parse_input_event(trigger)
	await wait_process_frames(2)
	assert_eq(screen.pad_buttons[&"run"].text, "LT")
	screen.reset_button.pressed.emit()
	assert_eq(screen.pad_buttons[&"interact"].text, "A")
	assert_eq(screen.pad_buttons[&"run"].text, "LB")
	for action: StringName in KeyBinds.KEY_ACTIONS:
		assert_eq(InputMap.action_get_events(action).size(), KeyBinds.default_events(action).size(), "%s is as it came" % action)
	assert_true(GameSettings.load_from(settings_path).pads.is_empty(), "kept")


# Any order of choices leaves every action with an input of its own.
func test_no_action_is_ever_left_without_a_key_or_shares_one() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 90
	for keyboard: bool in [true, false]:
		var actions: Array[StringName] = KeyBinds.KEY_ACTIONS if keyboard else KeyBinds.PAD_ACTIONS
		var pool := PackedStringArray(["k90", "k88", "k73", "k79", "b15", "a4"])
		for action: StringName in actions:
			for event: InputEvent in KeyBinds.default_events(action):
				pool.append(KeyBinds.code_of(event))
		var chosen: Dictionary[StringName, String] = {}
		for turn: int in 400:
			var code: String = pool[dice.randi_range(0, pool.size() - 1)]
			if code.is_empty() or code.begins_with("k") != keyboard:
				continue
			KeyBinds.choose(chosen, actions[dice.randi_range(0, actions.size() - 1)], code)
			var used: Dictionary[String, StringName] = {}
			var fair: bool = true
			for action: StringName in actions:
				var codes: PackedStringArray = KeyBinds.codes_for(chosen, action, keyboard)
				fair = fair and not codes.is_empty()
				for one: String in codes:
					fair = fair and (one.is_empty() or not used.has(one))
					used[one] = action
			assert_true(fair, "turn %d: %s" % [turn, chosen])
			if not fair:
				return
			var raw: Dictionary = {}
			for action: StringName in chosen:
				raw[String(action)] = chosen[action]
			if KeyBinds.checked(raw, keyboard) != chosen:
				fail_test("turn %d is not read back: %s" % [turn, chosen])
				return


func test_a_spoiled_file_gives_the_games_own_keys() -> void:
	for raw: Dictionary in [{"interact": "k0"}, {"interact": 5}, {"fly": "k69"}, {"interact": "k%d" % KEY_ESCAPE}, {"interact": "k70", "run": "k70"}, {"interact": "b2"}, {"interact": "k%d" % KEY_F}]:
		assert_true(KeyBinds.checked(raw, true).is_empty(), str(raw))
	assert_eq(KeyBinds.checked({"interact": "k%d" % KEY_T}, true).size(), 1)


func test_in_a_solo_run_the_strip_and_the_window() -> void:
	await _open_shell()
	shell.start_solo()
	await wait_process_frames(5)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_controls()
	var card := menu.view as ControlsCard
	card.open_keys()
	await wait_process_frames(3)
	var screen: KeysScreen = card.keys_screen
	assert_true(screen.key_buttons.has(&"give_item"), "a solo run sets things down with it")
	assert_false(screen.key_buttons.has(&"quick_chat"), "and has nobody to talk to")
	assert_true(VIEW.encloses((screen.get_node(^"Panel") as Control).get_global_rect()))
	screen.key_buttons[&"use_item"].pressed.emit()
	await _key(KEY_T, true)
	await _key(KEY_T, false)
	assert_eq(shell.hud.strip._use_key, "T", "the strip names the new key at once")
	assert_true(get_tree().paused)
	await _key(KEY_ESCAPE, true)
	await _key(KEY_ESCAPE, false)
	assert_null(card.keys_screen, "Esc closes the window")
	assert_eq(menu.view, card, "and leaves Controles open")


# lo-chiquito: the window is drawn as the Controles card is.
func test_each_key_is_a_key_under_its_heading_and_the_one_that_waits_is_down() -> void:
	await _open_shell()
	var screen := await _open_keys()
	await wait_process_frames(2)
	var run: Button = screen.key_buttons[&"run"]
	var pad: Button = screen.pad_buttons[&"run"]
	assert_eq([run.theme_type_variation, pad.theme_type_variation], [KeysScreen.KEY_CAP, KeysScreen.KEY_CAP])
	for pair: Array in [[screen.heads.get_child(1), run], [screen.heads.get_child(2), pad]]:
		var head := pair[0] as Label
		assert_almost_eq(head.get_global_rect().get_center().x, (pair[1] as Button).get_global_rect().get_center().x, 1.0, "%s stands over its keys" % head.text)
	assert_eq(screen.list.get_child_count() % screen.list.columns, 0, "whole rows")
	run.pressed.emit()
	assert_eq(run.theme_type_variation, KeysScreen.KEY_CAP_WAITING)
	await _key(KEY_ESCAPE, true)
	await _key(KEY_ESCAPE, false)
	assert_eq(run.theme_type_variation, KeysScreen.KEY_CAP, "up again")
	for action: StringName in screen.key_buttons:
		var button: Button = screen.key_buttons[action]
		assert_gte(button.size.x, HudStyle.text_px(button.text), "%s shows its key whole" % action)
		assert_lte(button.size.x, KeysScreen.CELL_WIDTH, "%s keeps to its column" % action)

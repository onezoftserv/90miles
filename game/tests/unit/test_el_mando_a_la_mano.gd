extends GutTest
## el-mando-a-la-mano: a whole run in the hands of a gamepad: the map on its own button, B closes every
## window of a run, crouch on a trigger too, the names its maker prints on it and from the first frame.
## Exactly 1 player, offline, in the real shell with real input events. Input and labels belong to one
## install, so a co-op run sees nothing of it.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const PAD := InputLabels.Device.GAMEPAD
const XBOX := InputLabels.Pad.XBOX
const PLAYSTATION := InputLabels.Pad.PLAYSTATION
const NINTENDO := InputLabels.Pad.NINTENDO

var settings_path: String = UserTmp.path("test_el_mando_a_la_mano.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	_clear_files()


func after_each() -> void:
	for button: JoyButton in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_BACK]:
		_press(button, false)
	_pull(JOY_AXIS_TRIGGER_LEFT, 0.0)
	KeyBinds.apply({}, {})
	PlayerInput.toggles_pace = false
	InputLabels.forget()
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


# A solo run, with whatever the last island left on the screen gone.
func _run() -> PlayerBody:
	await _open_shell()
	shell.start_solo()
	await wait_process_frames(3)
	return shell.session.body(1)


func _press(button: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _pull(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap(button: JoyButton) -> void:
	for down: bool in [true, false]:
		_press(button, down)
		await wait_physics_frames(2)
		await wait_process_frames(1)


func test_the_view_button_opens_the_map_and_b_puts_it_away() -> void:
	await _run()
	var menu: PauseMenu = shell.hud.pause_menu
	await _tap(JOY_BUTTON_BACK)
	assert_true(menu.view is MapPage, "one press shows the map")
	await _tap(JOY_BUTTON_BACK)
	assert_false(menu.visible, "and another goes on")
	assert_false(get_tree().paused)
	await _tap(JOY_BUTTON_BACK)
	assert_true(menu.view is MapPage)
	await _tap(JOY_BUTTON_B)
	assert_false(menu.visible, "B goes on too")
	await wait_physics_frames(3)
	assert_false(shell.session.body(1).intent.crouch, "and is no crouch")


# la-b-no-agacha: with "Agacharse y correr con un toque" one press ducks until the next one, so the B that
# put the map or the menu away left the player crouched, and slow, with nothing on screen to say why.
func test_b_puts_the_map_and_the_menu_away_and_nobody_ducks() -> void:
	var body: PlayerBody = await _run()
	for by_touch: bool in [false, true]:
		PlayerInput.toggles_pace = by_touch
		for opener: JoyButton in [JOY_BUTTON_BACK, JOY_BUTTON_START]:
			await _tap(opener)
			assert_true(shell.hud.pause_menu.visible)
			_press(JOY_BUTTON_B, true)
			await wait_physics_frames(3)
			assert_false(shell.hud.pause_menu.visible, "B goes on")
			assert_false(body.intent.crouch, "and is no crouch while it is still down")
			_press(JOY_BUTTON_B, false)
			await wait_physics_frames(3)
			assert_false(body.intent.crouch, "nor after")
	_press(JOY_BUTTON_B, true)
	await wait_physics_frames(3)
	assert_true(body.intent.crouch, "the next one is")
	_press(JOY_BUTTON_B, false)
	await wait_physics_frames(3)
	assert_true(body.intent.crouch, "by one touch")


func test_a_crouch_held_through_the_menu_goes_on() -> void:
	var body: PlayerBody = await _run()
	_pull(JOY_AXIS_TRIGGER_LEFT, 0.9)
	await wait_physics_frames(3)
	assert_true(body.intent.crouch)
	await _tap(JOY_BUTTON_START)
	await _tap(JOY_BUTTON_B)
	await wait_physics_frames(3)
	assert_true(body.intent.crouch, "still held")


func test_b_closes_the_crafting_list_and_the_player_does_not_duck() -> void:
	var body: PlayerBody = await _run()
	var bench := shell.session.get_node("HutWorkbench") as Workbench
	body.global_position = bench.global_position + Vector2(0.0, 10.0)
	shell.hud.craft_list.open(bench)
	await wait_process_frames(2)
	assert_true(shell.hud.craft_list.is_open())
	_press(JOY_BUTTON_B, true)
	await wait_physics_frames(3)
	assert_false(shell.hud.craft_list.is_open(), "B closed it")
	assert_false(body.intent.crouch, "and is no crouch while it is still down")
	assert_false(shell.hud.pause_menu.visible)
	_press(JOY_BUTTON_B, false)
	await wait_physics_frames(2)
	_press(JOY_BUTTON_B, true)
	await wait_physics_frames(2)
	assert_true(body.intent.crouch, "the next press crouches")


func test_start_still_closes_the_list_before_it_pauses() -> void:
	var body: PlayerBody = await _run()
	var bench := shell.session.get_node("HutWorkbench") as Workbench
	body.global_position = bench.global_position + Vector2(0.0, 10.0)
	shell.hud.craft_list.open(bench)
	await wait_process_frames(2)
	await _tap(JOY_BUTTON_START)
	assert_false(shell.hud.craft_list.is_open())
	assert_false(shell.hud.pause_menu.visible, "the first press only closes the list")


func test_b_given_to_interact_chooses_in_the_list() -> void:
	KeyBinds.apply({}, {&"interact": "b%d" % JOY_BUTTON_B, &"crouch": "b%d" % JOY_BUTTON_A})
	var body: PlayerBody = await _run()
	KeyBinds.apply({}, {&"interact": "b%d" % JOY_BUTTON_B, &"crouch": "b%d" % JOY_BUTTON_A})
	var bench := shell.session.get_node("HutWorkbench") as Workbench
	body.global_position = bench.global_position + Vector2(0.0, 10.0)
	# con-algo-en-la-mano: a stick to begin the first row's fire with.
	body.inventory.add(&"driftwood", 1)
	shell.hud.craft_list.open(bench)
	await wait_process_frames(2)
	watch_signals(shell.hud.craft_list)
	await _tap(JOY_BUTTON_B)
	assert_signal_emitted(shell.hud.craft_list, "craft_sent", "it chose, and did not only close")


func test_the_trigger_crouches_and_leaves_the_thumb_free() -> void:
	var body: PlayerBody = await _run()
	# a-la-mano: a hand reaches the camp's bench from the landing spot, and A would open its list.
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		(node as Interactable).enabled = false
	_pull(JOY_AXIS_TRIGGER_LEFT, 0.9)
	await wait_physics_frames(2)
	assert_true(body.intent.crouch)
	_press(JOY_BUTTON_A, true)
	await wait_physics_frames(2)
	assert_true(body.intent.crouch and body.intent.interact_held, "A works at the same time")
	_pull(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await wait_physics_frames(2)
	assert_false(body.intent.crouch)


func test_a_run_begun_with_the_gamepad_names_its_buttons_from_the_first_frame() -> void:
	await _open_shell()
	(shell.screen as TitleScreen).focus_button(&"Solo")
	await _tap(JOY_BUTTON_A)
	if shell.flow == GameShell.Flow.TITLE:
		await _tap(JOY_BUTTON_A)
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_eq(shell.hud.device, PAD)
	assert_eq(shell.hud.strip.device, PAD)
	assert_eq(shell.hud.prompt.device, PAD)
	assert_true(shell.pointer_hidden, "nobody is holding the mouse")
	var moved := InputEventMouseMotion.new()
	moved.relative = Vector2(3.0, 0.0)
	Input.parse_input_event(moved)
	Input.flush_buffered_events()
	assert_false(shell.pointer_hidden, "until it moves")


func test_a_gamepad_goes_by_its_makers_names() -> void:
	assert_eq(InputLabels.pad_of("Anything", {"vendor_id": str(0x054C)}), PLAYSTATION, "Sony's id")
	assert_eq(InputLabels.pad_of("Anything", {"vendor_id": 0x057E}), NINTENDO, "Nintendo's id")
	assert_eq(InputLabels.pad_of("PS5 Controller"), PLAYSTATION)
	assert_eq(InputLabels.pad_of("DualSense Wireless Controller"), PLAYSTATION)
	assert_eq(InputLabels.pad_of("Nintendo Switch Pro Controller"), NINTENDO)
	for called: String in ["Xbox Series Controller", "XInput Gamepad 1", "8BitDo Pro 2", ""]:
		assert_eq(InputLabels.pad_of(called), XBOX, called)
	assert_eq(InputLabels.pad(), XBOX, "none plugged in")


func test_the_same_button_by_each_maker() -> void:
	var text := HudText.load_default()
	for whose: Array in [[XBOX, "A", "B", "X", "LT"], [PLAYSTATION, "✕", "○", "□", "L2"], [NINTENDO, "B", "A", "Y", "ZL"]]:
		InputLabels.picked_pad = whose[0]
		assert_eq(InputLabels.label_for(&"interact", PAD), whose[1])
		assert_eq(InputLabels.close_label(PAD), whose[2])
		assert_eq(InputLabels.label_for(&"use_item", PAD), whose[3])
		assert_eq(InputLabels.pad_labels(&"crouch", text), PackedStringArray([whose[2], whose[4]]))
	assert_eq(InputLabels.close_label(InputLabels.Device.KEYBOARD), InputLabels.key_label(KEY_ESCAPE))


func test_every_name_is_one_button_and_can_be_drawn() -> void:
	var text := HudText.load_default()
	for whose: InputLabels.Pad in InputLabels.Pad.values():
		var seen := PackedStringArray()
		for index: int in KeyBinds.LAST_BUTTON + 1:
			seen.append(text.joy_button(index, "es", whose))
		for axis: JoyAxis in KeyBinds.TRIGGERS:
			seen.append(text.joy_axis(axis, "es", whose))
		for i: int in seen.size():
			assert_false(seen[i].is_empty())
			assert_eq(seen.find(seen[i]), i, "%s names one button" % seen[i])
			for at: int in seen[i].length():
				assert_true(ControlsCard.body_font_has(seen[i][at]), "the small font draws %s" % seen[i][at])
				assert_true(seen[i][at] == " " or Letra.large_font().has_char(seen[i].unicode_at(at)), "the large font draws %s" % seen[i][at])


func test_the_picked_names_show_at_once_and_are_kept() -> void:
	await _open_shell()
	shell.show_controls()
	await wait_process_frames(2)
	(shell.screen as ControlsCard).open_keys()
	await wait_process_frames(2)
	var screen: KeysScreen = (shell.screen as ControlsCard).keys_screen
	assert_eq(screen.pad_buttons[&"map"].text, "Back", "the map's button can be changed too")
	screen.names_picker.select(1 + PLAYSTATION)
	screen.names_picker.item_selected.emit(1 + PLAYSTATION)
	assert_eq(screen.pad_buttons[&"use_item"].text, "□")
	assert_eq((shell.screen as ControlsCard).shown[&"use_item"][2], "□", "the card behind names it so")
	assert_true(VIEW.encloses((screen.get_node("Panel") as Control).get_global_rect()))
	shell.free()
	assert_eq(InputLabels.picked_pad, -1, "the shell takes its choice with it")
	await _open_shell()
	assert_eq(shell.settings.pad_names, 1 + PLAYSTATION)
	assert_eq(InputLabels.label_for(&"use_item", PAD), "□", "kept")


func test_a_page_closed_with_b_leaves_the_title_on_the_button_that_opened_it() -> void:
	await _open_shell()
	for named: StringName in [&"Settings", &"Credits", &"Controls", &"Recuerdos"]:
		(shell.screen as TitleScreen).focus_button(named)
		await _tap(JOY_BUTTON_A)
		await wait_process_frames(2)
		assert_ne(shell.flow, GameShell.Flow.TITLE, "%s opens" % named)
		await _tap(JOY_BUTTON_B)
		await wait_process_frames(2)
		assert_eq(shell.flow, GameShell.Flow.TITLE, "B closes %s" % named)
		var focused: Control = shell.get_viewport().gui_get_focus_owner()
		assert_eq(focused.name if focused != null else &"", named)

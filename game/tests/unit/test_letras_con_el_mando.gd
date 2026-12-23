extends GutTest
## letras-con-el-mando: a name and an address written with a gamepad alone, from real button events, and
## the address tried last kept for the next time. 1 player, offline.

const NAME_PROMPT: PackedScene = preload("res://scenes/shell/name_prompt.tscn")
const JOIN: PackedScene = preload("res://scenes/shell/join_screen.tscn")

var settings_path: String = UserTmp.path("test_letras_settings.cfg")


func after_each() -> void:
	InputLabels.forget()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func _press(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await get_tree().process_frame


func _type(text: String) -> void:
	var event := InputEventKey.new()
	event.unicode = text.unicode_at(0)
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await get_tree().process_frame


func _letters(of: Node) -> PadKeyboard:
	for child: Node in of.get_children():
		if child is PadKeyboard and not child.is_queued_for_deletion():
			return child as PadKeyboard
	return null


# Walks the focus to the key `letter` with the D-pad alone and presses it.
func _write(letters: PadKeyboard, letter: String) -> void:
	for _row: int in PadKeyboard.ROWS[letters.kind].size() + 1:
		for _column: int in 10:
			var on := get_viewport().gui_get_focus_owner() as Button
			if on != null and on.text.to_lower() == letter.to_lower():
				await _press(JOY_BUTTON_A)
				return
			await _press(JOY_BUTTON_DPAD_RIGHT)
		await _press(JOY_BUTTON_DPAD_DOWN)
	fail_test("no key %s" % letter)


func test_a_name_written_with_the_gamepad() -> void:
	var prompt := NAME_PROMPT.instantiate() as NamePrompt
	add_child_autofree(prompt)
	prompt.ask(GameSettings.new(settings_path))
	watch_signals(prompt)
	await _press(JOY_BUTTON_A)
	var letters := _letters(prompt)
	assert_not_null(letters, "A on the field opens the letters")
	assert_eq(letters.heading.text, "¿Cómo te llamas?")
	for letter: String in ["ñ", "i", "c"]:
		await _write(letters, letter)
	assert_eq(prompt.field.text, "Ñic", "the first one large")
	await _press(JOY_BUTTON_X)
	await _press(JOY_BUTTON_Y)
	await _write(letters, "o")
	assert_eq(prompt.field.text, "Ñi O")
	await _press(JOY_BUTTON_START)
	assert_signal_emit_count(prompt, "closed", 1, "Start is Enter")
	assert_eq(prompt.settings.player_name, "Ñi O")


func test_b_goes_back_to_the_field_and_keeps_the_window() -> void:
	var prompt := NAME_PROMPT.instantiate() as NamePrompt
	add_child_autofree(prompt)
	prompt.ask(GameSettings.new(settings_path))
	watch_signals(prompt)
	await _press(JOY_BUTTON_A)
	await _type("A")
	assert_eq(prompt.field.text, "A", "a keyboard writes in it too")
	await _press(JOY_BUTTON_B)
	assert_null(_letters(prompt))
	assert_signal_emit_count(prompt, "closed", 0)
	assert_true(prompt.field.has_focus())
	assert_eq(prompt.field.text, "A")
	await _press(JOY_BUTTON_DPAD_DOWN)
	assert_true(prompt.done_button.has_focus(), "and the window goes on as before")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	assert_true(prompt.language_button.has_focus(), "the other language is beside it")


func test_a_name_has_its_length_and_a_held_button_goes_on() -> void:
	var prompt := NAME_PROMPT.instantiate() as NamePrompt
	add_child_autofree(prompt)
	prompt.ask(GameSettings.new(settings_path))
	var letters := PadKeyboard.open(prompt.field, PadKeyboard.Kind.NAME, "")
	for _i: int in 20:
		letters.write("a")
	assert_eq(prompt.field.text.length(), GameSettings.MAX_NAME_LENGTH)
	letters.set_process(false)
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_X
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	for _i: int in 10:
		letters._process(0.1)
	assert_between(prompt.field.text.length(), 5, 10, "held, it goes on deleting")
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	var left: int = prompt.field.text.length()
	letters._process(1.0)
	assert_eq(prompt.field.text.length(), left)


func test_an_address_written_with_the_gamepad() -> void:
	var join := JOIN.instantiate() as JoinScreen
	add_child_autofree(join)
	watch_signals(join)
	await _press(JOY_BUTTON_A)
	var letters := _letters(join)
	assert_false(letters.space_button.visible, "an address has no spaces")
	for letter: String in ["1", "0", ".", "0", ".", "0", ".", "7", ":", "8", "1"]:
		await _write(letters, letter)
	await _press(JOY_BUTTON_START)
	assert_signal_emitted_with_parameters(join, "connect_requested", ["10.0.0.7", 81])
	assert_null(_letters(join))


func test_the_last_address_waits_for_the_next_time() -> void:
	var settings := GameSettings.new(settings_path)
	settings.last_address = "192.168.1.20:7000"
	settings.save()
	settings = GameSettings.load_from(settings_path)
	assert_eq(settings.last_address, "192.168.1.20:7000")
	var join := JOIN.instantiate() as JoinScreen
	add_child_autofree(join)
	join.remember(settings.last_address)
	assert_true(join.address_field.has_focus(), "at a keyboard it is there to be written over")
	assert_eq(join.address_field.get_selected_text(), "192.168.1.20:7000")
	InputLabels.current = InputLabels.Device.GAMEPAD
	join.remember(settings.last_address)
	watch_signals(join)
	await _press(JOY_BUTTON_A)
	assert_signal_emitted_with_parameters(join, "connect_requested", ["192.168.1.20", 7000])
	var config := ConfigFile.new()
	config.set_value("play", "last_address", "no es una dirección")
	config.save(settings_path)
	assert_eq(GameSettings.load_from(settings_path).last_address, "")
	assert_eq(NetPeers.read_address(NetPeers.spoken_address("fe80::1", 81))["address"], "fe80::1")


func test_the_large_font_draws_its_letters_apart() -> void:
	var font := load("res://assets/fonts/NoventaGrande.ttf") as Font
	var shaper: TextServer = TextServerManager.get_primary_interface()
	var line: RID = shaper.create_shaped_text()
	shaper.shaped_text_add_string(line, "fi fl ff", font.get_rids(), 16)
	shaper.shaped_text_shape(line)
	assert_eq(shaper.shaped_text_get_glyphs(line).size(), 8, "no two letters in one shape")
	shaper.free_rid(line)

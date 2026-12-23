extends GutTest
## del-campo-se-sale with exactly 1 player, offline (ui-shell "Leaving a text field with the keyboard"): the
## first window of the game asks for a name; an English speaker presses Down and then Right, and the language
## is under the next press. Esc in "Unirse" and in "Ajustes" goes back at the first press, with the caret in
## the field as those windows open. What is written stays. Nothing needs a teammate.

const NAME: PackedScene = preload("res://scenes/shell/name_prompt.tscn")
const JOIN: PackedScene = preload("res://scenes/shell/join_screen.tscn")
const SETTINGS: PackedScene = preload("res://scenes/shell/settings_screen.tscn")

var settings_path: String = UserTmp.path("test_del_campo_se_sale_settings.cfg")


func after_each() -> void:
	Habla.set_locale("es")
	InputLabels.forget()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


# One press of a key of the keyboard, through Input, which a field asks which arrows are down.
func _press(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await wait_process_frames(1)


# One letter typed.
func _type(letter: String) -> void:
	var event := InputEventKey.new()
	event.unicode = letter.unicode_at(0)
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await wait_process_frames(1)


func _focused() -> Control:
	return get_viewport().gui_get_focus_owner()


func test_down_leaves_the_name_for_the_buttons_under_it() -> void:
	var prompt := NAME.instantiate() as NamePrompt
	add_child_autofree(prompt)
	prompt.ask(GameSettings.new(settings_path))
	await wait_process_frames(1)
	assert_true(prompt.field.is_editing(), "the caret waits in the field")
	prompt.field.text = "Yuni"
	await _press(KEY_DOWN)
	assert_same(_focused(), prompt.done_button, "Down: the buttons")
	await _press(KEY_RIGHT)
	assert_same(_focused(), prompt.language_button, "Right: the other language")
	assert_eq(prompt.field.text, "Yuni", "what was written stays")
	await _press(KEY_UP)
	assert_same(_focused(), prompt.field)
	assert_true(prompt.field.is_editing(), "and back up it is written in again")
	await _type("s")
	assert_eq(prompt.field.text, "Yunis", "after what was there")


func test_down_reaches_the_buttons_of_the_join_window() -> void:
	var join := JOIN.instantiate() as JoinScreen
	add_child_autofree(join)
	await wait_process_frames(1)
	assert_true(join.address_field.is_editing())
	await _press(KEY_DOWN)
	assert_true(_focused() is Button, "a button under the field")
	join.address_field.text = "192.168."
	await _press(KEY_UP)
	assert_same(_focused(), join.address_field)
	await _type("1")
	assert_eq(join.address_field.text, "192.168.1", "the half written address is not wiped")


func test_one_escape_goes_back_from_a_window_with_the_caret_in_a_field() -> void:
	var join := JOIN.instantiate() as JoinScreen
	add_child_autofree(join)
	watch_signals(join)
	await wait_process_frames(1)
	await _press(KEY_ESCAPE)
	assert_signal_emit_count(join, "back_requested", 1, "Unirse")
	join.address_field.release_focus()
	join.visible = false
	join.set_process_unhandled_input(false)
	var settings := SETTINGS.instantiate() as SettingsScreen
	add_child_autofree(settings)
	settings.bind(GameSettings.new(settings_path))
	watch_signals(settings)
	await wait_process_frames(1)
	# a-la-primera: the window opens on the languages; whoever changes the name goes to it.
	settings.name_field.grab_focus()
	settings.name_field.edit()
	assert_true(settings.name_field.is_editing())
	settings.name_field.text = "Yuni"
	await _press(KEY_ESCAPE)
	assert_signal_emit_count(settings, "back_requested", 1, "Ajustes")
	assert_eq(settings.settings.player_name, "Yuni", "what was written is kept")

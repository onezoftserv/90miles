extends GutTest
## coop-networking "Quick chat": the radial wheel, opened by holding the quick-chat button;
## 8 sectors of 45° clockwise from north.

const WHEEL_SCENE: PackedScene = preload("res://scenes/ui/quick_chat_wheel.tscn")


func _wheel() -> QuickChatWheel:
	var wheel := WHEEL_SCENE.instantiate() as QuickChatWheel
	wheel.phrases = QuickChatPhrases.from_catalog(ContentCatalog.new())
	add_child_autofree(wheel)
	return wheel


func test_eight_sectors_clockwise_from_north() -> void:
	var directions: Array[Vector2] = [
		Vector2.UP, Vector2(1, -1), Vector2.RIGHT, Vector2(1, 1),
		Vector2.DOWN, Vector2(-1, 1), Vector2.LEFT, Vector2(-1, -1),
	]
	for slot: int in directions.size():
		assert_eq(QuickChatWheel.slot_for(directions[slot]), slot, "direction %s" % directions[slot])


func test_sector_edges_are_22_5_degrees_either_side() -> void:
	assert_eq(QuickChatWheel.slot_for(Vector2.UP.rotated(deg_to_rad(22.0))), 0)
	assert_eq(QuickChatWheel.slot_for(Vector2.UP.rotated(deg_to_rad(23.0))), 1)
	assert_eq(QuickChatWheel.slot_for(Vector2.UP.rotated(deg_to_rad(-23.0))), 7)


func test_the_center_picks_nothing() -> void:
	assert_eq(QuickChatWheel.slot_for(Vector2.ZERO), -1)
	assert_eq(QuickChatWheel.slot_for(Vector2(0.1, 0.1)), -1)


func test_the_wheel_shows_the_phrase_file_text() -> void:
	var wheel := _wheel()
	for slot: int in QuickChatPhrases.SLOTS:
		assert_eq(wheel.slot_label(slot).text, wheel.phrases.text(slot))
	# ultima-vuelta: and in the language chosen in the middle of a run.
	Habla.set_locale("en")
	wheel.say_again()
	var english: int = 0
	for slot: int in QuickChatPhrases.SLOTS:
		assert_eq(wheel.slot_label(slot).text, wheel.phrases.text(slot, "en"))
		english += int(wheel.phrases.text(slot, "en") != wheel.phrases.text(slot, "es"))
	assert_gt(english, 3)
	Habla.set_locale("es")


## lo-justo: each phrase in a window of its own, none touching another, the disc or the hint, in both
## languages and with large letters.
func test_the_phrases_stand_clear_of_each_other() -> void:
	var wheel := _wheel()
	wheel.position = Vector2(320.0, 180.0)
	for large: bool in [false, true]:
		Letra.size = Letra.Size.LARGE if large else Letra.Size.NORMAL
		for locale: String in ["es", "en"]:
			for slot: int in wheel.phrases.size():
				wheel.slot_label(slot).text = wheel.phrases.text(slot, locale)
			wheel.lay_out()
			var windows: Array[Rect2] = [Rect2(wheel.position, Vector2.ZERO).grow(wheel._disc_px()), wheel._hint.get_global_rect()]
			for chip: PanelContainer in wheel._chips:
				windows.append(chip.get_global_rect())
			for one: int in windows.size():
				assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(windows[one]), "%s in the view" % windows[one])
				for other: int in range(one + 1, windows.size()):
					assert_false(windows[one].intersects(windows[other]), "%d and %d (%s, large %s): %s %s" % [one, other, locale, large, windows[one], windows[other]])
			for slot: int in wheel.phrases.size():
				var label := wheel.slot_label(slot)
				assert_lte(Letra.width_px(label.text), label.size.x, label.text)
	Letra.size = Letra.Size.NORMAL


func test_the_picked_phrase_is_lit_and_a_mouse_over_one_finds_it() -> void:
	var wheel := _wheel()
	wheel.position = Vector2(320.0, 180.0)
	wheel.open()
	wheel.aim(Vector2.RIGHT)
	for slot: int in wheel.phrases.size():
		assert_eq(wheel._chips[slot].theme_type_variation, QuickChatWheel.CHIP_LIT if slot == 2 else QuickChatWheel.CHIP)
		assert_eq(wheel.slot_under(wheel._chips[slot].get_global_rect().get_center()), slot)
	assert_eq(wheel.slot_under(wheel.position), -1, "the disc is no phrase")


func test_it_is_hidden_until_opened() -> void:
	var wheel := _wheel()
	assert_false(wheel.visible)
	wheel.open()
	assert_true(wheel.visible)


func test_releasing_over_a_phrase_picks_it() -> void:
	var wheel := _wheel()
	watch_signals(wheel)
	wheel.open()
	wheel.aim(Vector2.RIGHT)
	assert_eq(wheel.selected, 2)
	assert_eq(wheel.release(), 2)
	assert_signal_emitted_with_parameters(wheel, "phrase_picked", [2])
	assert_false(wheel.visible)


func test_releasing_in_the_center_picks_nothing() -> void:
	var wheel := _wheel()
	watch_signals(wheel)
	wheel.open()
	wheel.aim(Vector2.ZERO)
	assert_eq(wheel.release(), -1)
	assert_signal_not_emitted(wheel, "phrase_picked")


func test_holding_the_button_opens_the_wheel() -> void:
	var wheel := _wheel()
	Input.action_press(QuickChatWheel.ACTION)
	wheel._process(0.0)
	assert_false(wheel.visible, "a press may still be a quick one")
	wheel._process(QuickChatWheel.TAP_S)
	Input.action_release(QuickChatWheel.ACTION)
	assert_true(wheel.visible)


func test_a_quick_press_points_and_opens_nothing() -> void:
	var wheel := _wheel()
	watch_signals(wheel)
	Input.action_press(QuickChatWheel.ACTION)
	wheel._process(0.0)
	wheel._process(0.1)
	Input.action_release(QuickChatWheel.ACTION)
	wheel._process(0.016)
	wheel._process(0.016)
	assert_false(wheel.visible)
	assert_signal_emit_count(wheel, "pointed", 1)
	assert_signal_not_emitted(wheel, "phrase_picked")


func test_typing_a_q_in_a_text_field_does_not_open_the_wheel() -> void:
	var wheel := _wheel()
	var field := LineEdit.new()
	add_child_autofree(field)
	field.grab_focus()
	Input.action_press(QuickChatWheel.ACTION)
	wheel._process(0.0)
	Input.action_release(QuickChatWheel.ACTION)
	assert_false(wheel.visible)


func test_the_quick_chat_button_is_q_and_the_right_shoulder() -> void:
	assert_true(InputMap.has_action(&"quick_chat"))
	var keys: Array[int] = []
	var buttons: Array[int] = []
	for event: InputEvent in InputMap.action_get_events(&"quick_chat"):
		if event is InputEventKey:
			keys.append((event as InputEventKey).physical_keycode)
		elif event is InputEventJoypadButton:
			buttons.append((event as InputEventJoypadButton).button_index)
	assert_eq(keys, [KEY_Q] as Array[int])
	assert_eq(buttons, [JOY_BUTTON_RIGHT_SHOULDER] as Array[int])


func test_a_pad_points_with_its_stick_and_never_with_the_mouse_beside_it() -> void:
	var wheel := _wheel()
	var before: InputLabels.Device = InputLabels.current
	wheel.position = wheel.get_global_mouse_position() + Vector2(0.0, 80.0)
	watch_signals(wheel)
	Input.action_press(QuickChatWheel.ACTION)
	InputLabels.current = InputLabels.Device.KEYBOARD
	wheel._process(0.0)
	wheel._process(QuickChatWheel.TAP_S)
	assert_eq(wheel.selected, 0, "the mouse lies over the first phrase")
	InputLabels.current = InputLabels.Device.GAMEPAD
	wheel._process(0.1)
	assert_eq(wheel.selected, -1, "the stick is at its centre")
	Input.action_release(QuickChatWheel.ACTION)
	wheel._process(0.1)
	InputLabels.current = before
	assert_false(wheel.visible)
	assert_signal_not_emitted(wheel, "phrase_picked")


func test_with_one_press_the_phrase_stays_a_moment_after_the_stick_springs_back() -> void:
	var wheel := _wheel()
	wheel.open()
	wheel.aim_stick(Vector2.RIGHT, 0.1)
	wheel.aim_stick(Vector2.ZERO, 0.1)
	assert_eq(wheel.selected, -1, "holding the button, the stick is held too")
	PlayerInput.one_press = true
	wheel.aim_stick(Vector2.RIGHT, 0.1)
	wheel.aim_stick(Vector2.ZERO, QuickChatWheel.KEEP_S * 0.5)
	assert_eq(wheel.selected, 2, "one hand presses after it pointed")
	wheel.aim_stick(Vector2.LEFT, 0.1)
	wheel.aim_stick(Vector2.ZERO, QuickChatWheel.KEEP_S * 0.9)
	assert_eq(wheel.selected, 6, "each pointing counts from its own end")
	wheel.aim_stick(Vector2.ZERO, QuickChatWheel.KEEP_S * 0.2)
	PlayerInput.one_press = false
	assert_eq(wheel.selected, -1, "and then nothing is picked")

extends GutTest
## con-mando-y-teclas: on a phone a real gamepad or a keyboard puts the glass's buttons away, and a finger brings
## them back. Events come in as the phone gives them, before the game's own view hears them.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PAD: int = 0

var settings_path: String = UserTmp.path("test_con_mando_y_teclas.cfg")
var window_size: Vector2i = Vector2i.ZERO
var frame: PhoneFrame = null


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	TouchNames.away = false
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


func _title() -> TitleScreen:
	get_window().size = WIDE_PHONE
	frame = FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	return frame.shell.screen as TitleScreen


# One player, offline, on an island.
func _run() -> void:
	var title := _title()
	if title.name_prompt != null:
		title.name_prompt.skip()
	frame.shell.start_solo()
	await FingerChecks.loaded(frame)
	await _frames(4)
	assert_eq(frame.shell.session.peer_ids().size(), 1)


func _hear(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _button(button: JoyButton, down: bool, device: int = PAD) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	event.pressed = down
	return event


func _pull(axis: JoyAxis, to: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.device = PAD
	event.axis = axis
	event.axis_value = to
	return event


func _key(code: Key, down: bool = true) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	return event


func _touch(at: Vector2, down: bool) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = down
	return event


func _hand_at() -> Vector2:
	return frame.controls.button(&"hand").center * frame.fit.scale


# --- what counts ------------------------------------------------------------------------------------

func test_a_press_of_something_real_counts_and_nothing_else_does() -> void:
	assert_true(PhoneHands.picks_up(_button(JOY_BUTTON_A, true), false))
	assert_false(PhoneHands.picks_up(_button(JOY_BUTTON_A, false), false), "let go")
	assert_false(PhoneHands.picks_up(_button(JOY_BUTTON_A, true, TouchNames.DEVICE), false), "the glass itself")
	assert_true(PhoneHands.picks_up(_pull(JOY_AXIS_LEFT_X, -0.8), false))
	assert_false(PhoneHands.picks_up(_pull(JOY_AXIS_LEFT_X, 0.2), false), "a stick that drifts")
	assert_true(PhoneHands.picks_up(_key(KEY_E), false))
	assert_false(PhoneHands.picks_up(_key(KEY_E), true), "the phone's own keyboard, writing a name")
	assert_false(PhoneHands.picks_up(_key(KEY_E, false), false))
	assert_false(PhoneHands.picks_up(_key(KEY_VOLUMEUP), false), "a key of the phone's own")
	assert_false(PhoneHands.picks_up(_touch(Vector2.ZERO, true), false))
	assert_false(PhoneHands.picks_up(InputEventMouseButton.new(), false))
	for id: StringName in [&"hand", &"attack"]:
		assert_eq(TouchButton.of_button(id, JOY_BUTTON_A).event(true).device, TouchNames.DEVICE)
		assert_eq(TouchButton.of_trigger(id, JOY_AXIS_TRIGGER_RIGHT).event(true).device, TouchNames.DEVICE)


# --- one player -------------------------------------------------------------------------------------

func test_a_gamepad_puts_the_buttons_away_and_is_named() -> void:
	var arrows: String = HudText.load_default().line(&"sky_arrows_gamepad", "es")
	await _run()
	var hud: RunHud = frame.shell.hud
	assert_true(TouchNames.has(InputLabels.label_for(&"interact", hud.device)))
	assert_false(hud.strip.slot_view(0).is_visible_in_tree(), "the bag is on the glass")
	assert_eq(HudText.load_default().line(&"sky_arrows_gamepad", "es"), "Dedo")
	frame.controls.body().inventory.add(&"coco")
	await _frames(2)
	assert_true(TouchNames.has(hud.strip.item_line.text), hud.strip.item_line.text)
	_hear(_touch(frame.controls.stick_rest() * frame.fit.scale, true))
	_hear(_pull(JOY_AXIS_LEFT_X, 1.0))
	await _frames(2)
	assert_true(TouchNames.away)
	assert_false(frame.controls.is_visible_in_tree())
	assert_eq(frame.controls._stick_finger, -1, "no thumb is left on the stick")
	assert_eq(hud.device, InputLabels.Device.GAMEPAD)
	assert_eq(InputLabels.label_for(&"interact", hud.device), HudText.load_default().joy_button(JOY_BUTTON_A, "es", InputLabels.pad()))
	assert_true(hud.strip.slot_view(0).is_visible_in_tree(), "and the strip has its bag back")
	assert_false(TouchNames.has(hud.strip.item_line.text), hud.strip.item_line.text)
	assert_eq(HudText.load_default().line(&"sky_arrows_gamepad", "es"), arrows, "the stars are pointed at with its cross")
	assert_eq(SiteArrow.frame, SiteArrow.FRAME)
	var body: PlayerBody = frame.controls.body()
	var from: Vector2 = body.global_position
	for i: int in 30:
		await get_tree().physics_frame
	assert_gt(body.global_position.x, from.x + 4.0, "it walks with the stick")
	_hear(_pull(JOY_AXIS_LEFT_X, 0.0))
	# Held, as with any gamepad: on the glass a tap crouches.
	_hear(_button(JOY_BUTTON_B, true))
	await wait_physics_frames(3)
	assert_true(body.intent.crouch)
	_hear(_button(JOY_BUTTON_B, false))
	await wait_physics_frames(3)
	assert_false(body.intent.crouch)


func test_the_first_finger_brings_them_back_and_presses_nothing_unseen() -> void:
	await _run()
	_hear(_button(JOY_BUTTON_DPAD_UP, true))
	_hear(_button(JOY_BUTTON_DPAD_UP, false))
	await _frames(2)
	assert_true(TouchNames.away)
	_hear(_touch(_hand_at(), true))
	assert_false(TouchNames.away)
	assert_true(frame.controls.visible)
	assert_false(frame.controls.button(&"hand").down, "it was not there to be aimed at")
	assert_eq(SiteArrow.frame, frame.controls.arrow_frame())
	_hear(_touch(_hand_at(), false))
	await _frames(2)
	_hear(_touch(_hand_at(), true))
	assert_true(frame.controls.button(&"hand").down)
	_hear(_touch(_hand_at(), false))
	await _frames(6)
	assert_true(TouchNames.has(InputLabels.label_for(&"interact", frame.shell.hud.device)))


func test_nor_does_it_in_a_window_of_the_run() -> void:
	await _run()
	frame.shell.hud.list_open = true
	await _frames(3)
	assert_eq(frame.controls.mode, TouchControls.Mode.WINDOW)
	_hear(_button(JOY_BUTTON_DPAD_DOWN, true))
	_hear(_button(JOY_BUTTON_DPAD_DOWN, false))
	await _frames(2)
	_hear(_touch(_hand_at(), true))
	assert_false(TouchNames.away)
	assert_false(frame.controls.button(&"hand").down)
	_hear(_touch(_hand_at(), false))
	await _frames(2)
	_hear(_touch(_hand_at(), true))
	assert_true(frame.controls.button(&"hand").down)
	_hear(_touch(_hand_at(), false))
	await _frames(6)


func test_alone_the_line_over_the_bag_names_no_button_under_an_open_list() -> void:
	await _run()
	var hud: RunHud = frame.shell.hud
	var body: PlayerBody = frame.controls.body()
	body.inventory.add(&"coco")
	hud.strip.select(body.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == &"coco"))
	await _frames(2)
	var in_play: String = hud.strip.item_line.text
	assert_true(TouchNames.has(in_play), in_play)
	for node: Node in frame.shell.session.find_children("*", "Workbench", true, false):
		body.global_position = (node as Node2D).global_position + Vector2(0.0, 16.0)
		hud.craft_list.open(node as Workbench)
		break
	await _frames(3)
	assert_eq(frame.controls.mode, TouchControls.Mode.WINDOW, "use, give and attack are off the glass")
	assert_eq(hud.strip.item_line.text, "Coco")
	_hear(_button(JOY_BUTTON_DPAD_DOWN, true))
	_hear(_button(JOY_BUTTON_DPAD_DOWN, false))
	await _frames(2)
	assert_string_contains(hud.strip.item_line.text, "Beber", "a gamepad's line is a computer's: its buttons are always there")
	_hear(_touch(_hand_at(), true))
	_hear(_touch(_hand_at(), false))
	hud.craft_list.close()
	await _frames(3)
	assert_eq(hud.strip.item_line.text, in_play, "and back once it closes")


func test_keys_are_named_as_keys_and_the_phones_back_still_opens_the_menu() -> void:
	await _run()
	_hear(_key(KEY_D))
	assert_true(TouchNames.away)
	assert_eq(frame.shell.hud.device, InputLabels.Device.KEYBOARD, "from the first one")
	assert_eq(InputLabels.label_for(&"interact", frame.shell.hud.device), "E")
	_hear(_key(KEY_D, false))
	await _frames(2)
	frame.go_back()
	await _frames(6)
	assert_eq(frame.controls.mode, TouchControls.Mode.MENU, "the menu is open")
	assert_true(TouchNames.away)
	assert_eq(frame.shell.hud.device, InputLabels.Device.KEYBOARD)


func test_a_gamepad_that_goes_leaves_its_player_the_glass() -> void:
	await _run()
	_hear(_button(JOY_BUTTON_A, true))
	_hear(_button(JOY_BUTTON_A, false))
	assert_true(TouchNames.away)
	Input.joy_connection_changed.emit(PAD, false)
	assert_false(TouchNames.away)
	assert_true(frame.controls.visible)
	_hear(_key(KEY_D))
	_hear(_key(KEY_D, false))
	Input.joy_connection_changed.emit(PAD, false)
	assert_true(TouchNames.away, "whoever plays with keys lost nothing")


func test_it_is_the_gamepad_that_shakes() -> void:
	_title()
	var felt: Array[int] = []
	var motor: Callable = PhoneShake.motor
	PhoneShake.motor = func(ms: int, _strength: float) -> void: felt.append(ms)
	PadShake.shake(Vector2(0.5, 1.0), 0.2)
	assert_eq(felt.size(), 1)
	_hear(_button(JOY_BUTTON_DPAD_DOWN, true))
	_hear(_button(JOY_BUTTON_DPAD_DOWN, false))
	PadShake.shake(Vector2(0.5, 1.0), 0.2)
	assert_eq(felt.size(), 1)
	PhoneShake.motor = motor


# --- the menus --------------------------------------------------------------------------------------

func test_in_a_menu_the_first_finger_is_a_tap_like_any_other() -> void:
	var title := _title()
	if title.name_prompt != null:
		title.name_prompt.skip()
	await _frames(2)
	_hear(_button(JOY_BUTTON_DPAD_DOWN, true))
	_hear(_button(JOY_BUTTON_DPAD_DOWN, false))
	await _frames(2)
	assert_true(TouchNames.away)
	var solo: Vector2 = frame.picture.position + title.buttons()[0].get_global_rect().get_center() * frame.fit.scale
	_hear(_touch(solo, true))
	await _frames(2)
	_hear(_touch(solo, false))
	await _frames(2)
	assert_false(TouchNames.away)
	assert_not_null(title.oficio_screen)


func test_writing_a_name_on_the_phones_keyboard_changes_nothing() -> void:
	var title := _title()
	await _frames(2)
	assert_not_null(title.name_prompt)
	assert_true(frame.view.gui_get_focus_owner() is LineEdit)
	_hear(_key(KEY_E))
	_hear(_key(KEY_E, false))
	assert_false(TouchNames.away)


func test_controles_lists_what_a_gamepad_and_the_keys_do_when_one_is_in_hand() -> void:
	_title()
	for held: bool in [false, true]:
		TouchNames.away = held
		var card := (load("res://scenes/shell/controls_card.tscn") as PackedScene).instantiate() as ControlsCard
		frame.view.add_child(card)
		await _frames(2)
		assert_eq(card.grid.visible, held)
		assert_eq(card.find_child("Glass", true, false) == null, held)
		if held:
			assert_eq(card.grid.columns, 3)
			assert_false(card.shown.has(&"fullscreen"), "a phone's picture always fills its glass")
			for id: Variant in card.shown:
				assert_false(TouchNames.has(" ".join(card.shown[id])), str(id))
			assert_true(Rect2(Vector2.ZERO, PhoneFit.BASE).encloses(card.panel.get_global_rect()), "all of it is on the picture")
		card.queue_free()
		await _frames(1)


func test_the_first_steps_page_names_what_is_in_the_hand_now() -> void:
	await _run()
	var card: LibretaCard = LibretaKeeper.of(frame.shell.session).card
	card.clear()
	var named := func() -> String: return InputLabels.label_for(&"interact", InputLabels.current)
	card.show_page("Cómo se juega", named.call() as String, 30.0, false, true, named)
	# It waits for the run's first picture to be in, and is worded for the hand as it shows.
	assert_true(await wait_until(func() -> bool: return card.visible, 10.0))
	await _frames(2)
	assert_true(TouchNames.has(card.text_shown()), card.text_shown())
	_hear(_button(JOY_BUTTON_DPAD_UP, true))
	_hear(_button(JOY_BUTTON_DPAD_UP, false))
	await _frames(3)
	assert_true(TouchNames.away)
	assert_false(TouchNames.has(card.text_shown()), "the gamepad's: " + card.text_shown())
	_hear(_touch(Vector2(1200.0, 300.0), true))
	_hear(_touch(Vector2(1200.0, 300.0), false))
	await _frames(6)
	assert_true(TouchNames.has(card.text_shown()), "and the glass's again: " + card.text_shown())


func test_a_stick_that_drifts_is_nobody_there() -> void:
	_title()
	await _frames(2)
	frame.nap._still_s = PhoneNap.LEFT_ALONE_S
	frame._stirred = false
	frame._watch_hands(_pull(JOY_AXIS_LEFT_X, 0.05))
	assert_eq(frame.nap._still_s, PhoneNap.LEFT_ALONE_S, "the phone may still sleep")
	assert_false(frame._stirred)
	frame._watch_hands(_pull(JOY_AXIS_LEFT_X, 0.8))
	assert_eq(frame.nap._still_s, 0.0)
	assert_true(frame._stirred)


func test_a_computer_puts_nothing_away() -> void:
	assert_false(TouchNames.glass())
	assert_eq(InputLabels.device_after(_key(KEY_E), InputLabels.Device.GAMEPAD), InputLabels.Device.KEYBOARD)
	assert_eq(InputLabels.device_after(_button(JOY_BUTTON_A, true), InputLabels.Device.KEYBOARD), InputLabels.Device.GAMEPAD)


# --- every button is reached without a finger ---------------------------------------------------------

func _press(button: JoyButton) -> void:
	_hear(_button(button, true))
	_hear(_button(button, false))
	await _frames(1)


func _focused() -> Control:
	return frame.shell.get_viewport().gui_get_focus_owner()


func test_alone_with_a_gamepad_the_credits_licences_are_opened_and_read_to_their_end() -> void:
	var title := _title()
	if title.name_prompt != null:
		title.name_prompt.skip()
	await _press(JOY_BUTTON_DPAD_DOWN)
	assert_false(TouchNames.glass())
	frame.shell.show_credits()
	await _frames(3)
	var credits := frame.shell.screen as CreditsScreen
	assert_eq(_focused(), credits.back_button, "moved to the foot, it keeps the focus")
	var door := credits.find_child("Licences", true, false) as Button
	for step: int in 2:
		if _focused() != door:
			await _press(JOY_BUTTON_DPAD_LEFT)
	assert_eq(_focused(), door)
	await _press(JOY_BUTTON_A)
	await _frames(3)
	var page := credits.find_children("*", "LicencesPage", true, false)[0] as LicencesPage
	var scroll := page.text.get_parent() as ScrollContainer
	await _press(JOY_BUTTON_DPAD_UP)
	assert_eq(_focused(), scroll)
	await _press(JOY_BUTTON_DPAD_LEFT)
	var row: int = page.rows().find(_focused())
	assert_gt(row, 0)
	assert_eq(page.text.text, LicencesPage.everything()[row][1], "the one reached is the one read")
	await _press(JOY_BUTTON_DPAD_RIGHT)
	assert_eq(_focused(), scroll)
	for press: int in 200:
		if _focused() != scroll:
			break
		await _press(JOY_BUTTON_DPAD_DOWN)
	assert_lte(page.text.get_global_rect().end.y, scroll.get_global_rect().end.y, "to its last line")
	assert_eq(_focused(), page.back_button, "and then on to what is below")
	await _press(JOY_BUTTON_B)
	await _frames(2)
	assert_eq(_focused(), door, "back where it was opened")


func test_a_gamepad_reads_your_data_from_the_first_press() -> void:
	var title := _title()
	if title.name_prompt != null:
		title.name_prompt.skip()
	await _press(JOY_BUTTON_DPAD_DOWN)
	frame.shell.show_credits()
	await _frames(3)
	(frame.shell.screen.find_child("YourData", true, false) as Button).pressed.emit()
	await _frames(3)
	var page := frame.shell.screen.find_children("*", "LicencesPage", true, false)[0] as LicencesPage
	var scroll := page.text.get_parent() as ScrollContainer
	await _press(JOY_BUTTON_DPAD_DOWN)
	assert_eq(scroll.scroll_vertical, LicencesPage.SCROLL_STEP_PX)
	await _press(JOY_BUTTON_DPAD_UP)
	assert_eq(scroll.scroll_vertical, 0)


func test_the_row_at_the_titles_foot_is_left_upwards() -> void:
	var title := _title()
	if title.name_prompt != null:
		title.name_prompt.skip()
	await _press(JOY_BUTTON_DPAD_DOWN)
	for name_: String in ["Settings", "Controls", "Credits", "Quit"]:
		var button := title.find_child(name_, true, false) as Button
		button.grab_focus()
		await _press(JOY_BUTTON_DPAD_UP)
		assert_lt(_focused().get_global_rect().end.y, button.get_global_rect().position.y, "up from %s" % name_)


func test_after_a_tap_on_nothing_a_gamepad_still_has_a_button_to_start_from() -> void:
	var title := _title()
	if title.name_prompt != null:
		title.name_prompt.skip()
	await _frames(3)
	var held: Control = _focused()
	assert_not_null(held)
	for down: bool in [true, false]:
		var tap := InputEventScreenTouch.new()
		tap.position = Vector2(WIDE_PHONE.x / 2.0, 30.0)
		tap.pressed = down
		_hear(tap)
		await _frames(2)
	assert_eq(_focused(), held)
	await _press(JOY_BUTTON_DPAD_DOWN)
	assert_ne(_focused(), held)
	assert_true(title.is_ancestor_of(_focused()))

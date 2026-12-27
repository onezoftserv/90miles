extends GutTest
## con-los-dedos: the phone's frame and its touch buttons, and that a computer's game never meets them.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
# Where tools/build/check_android.py taps to go on with a run (GO_ON).
const CHECKS_GO_ON: Vector2 = Vector2(108.0, 220.0)
const WIDE_PHONE: Vector2 = Vector2(2400.0, 1080.0)

var settings_path: String = UserTmp.path("test_con_los_dedos.cfg")
var sent: Array[InputEvent] = []
var window_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	sent.clear()
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	# A phone's first launch chose these for the whole program.
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	# A run left with its pause menu open keeps the whole tree still.
	get_tree().paused = false
	NetManager.leave()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _controls(screen: Vector2 = WIDE_PHONE) -> TouchControls:
	var controls := TouchControls.new()
	controls.send = func(event: InputEvent) -> void: sent.append(event)
	add_child_autofree(controls)
	controls.set_process(false)
	controls.lay_out(PhoneFit.new(screen))
	controls.set_mode(TouchControls.Mode.PLAY)
	return controls


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


# Every press of `button` in what was sent, in order.
func _presses(button: JoyButton) -> Array[bool]:
	var found: Array[bool] = []
	for event: InputEvent in sent:
		var press := event as InputEventJoypadButton
		if press != null and press.button_index == button:
			found.append(press.pressed)
	return found


func _axis(axis: JoyAxis) -> float:
	var value: float = 0.0
	for event: InputEvent in sent:
		var pull := event as InputEventJoypadMotion
		if pull != null and pull.axis == axis:
			value = pull.axis_value
	return value


# --- a computer -------------------------------------------------------------------------------------

func test_a_computer_starts_the_shell_and_only_a_phone_the_frame() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://scenes/shell/game_shell.tscn")
	assert_eq(PhoneDoor.GAME, FRAME_SCENE.resource_path, "a phone's own first scene opens on it (se-ve-que-abre)")


func test_off_a_phone_no_name_and_no_device_changes() -> void:
	assert_false(TouchNames.on)
	for action: StringName in TouchNames.ACTIONS:
		assert_eq(TouchNames.of(action), "", action)
		for device: InputLabels.Device in [InputLabels.Device.KEYBOARD, InputLabels.Device.GAMEPAD]:
			assert_false(TouchNames.has(InputLabels.label_for(action, device)), action)
	var key := InputEventKey.new()
	key.pressed = true
	assert_eq(InputLabels.device_after(key, InputLabels.Device.GAMEPAD), InputLabels.Device.KEYBOARD)


# --- the glass --------------------------------------------------------------------------------------

func test_the_picture_keeps_whole_pixels_in_the_middle_of_any_glass() -> void:
	for case: Array in [
		[Vector2(2400.0, 1080.0), 3, 80.0], [Vector2(2340.0, 1080.0), 3, 70.0], [Vector2(1920.0, 1080.0), 3, 0.0],
		[Vector2(1600.0, 720.0), 2, 80.0], [Vector2(2560.0, 1600.0), 4, 0.0], [Vector2(3120.0, 1440.0), 4, 70.0],
	]:
		var fit := PhoneFit.new(case[0])
		assert_eq(fit.scale, case[1], str(case[0]))
		assert_almost_eq(fit.bar(), case[2], 0.01, str(case[0]))
		var picture: Rect2 = fit.picture()
		assert_true(Rect2(Vector2.ZERO, case[0]).encloses(picture), str(case[0]))
		assert_eq(fit.to_picture(picture.position), Vector2.ZERO)
		assert_eq(fit.to_picture(picture.end), PhoneFit.BASE)


func test_a_camera_hole_moves_the_buttons_and_not_the_picture() -> void:
	var clear := PhoneFit.new(WIDE_PHONE)
	var holed := PhoneFit.new(WIDE_PHONE, Rect2(90.0, 0.0, 2310.0, 1080.0))
	assert_eq(holed.picture(), clear.picture())
	assert_eq(holed.left(), clear.left() + 30.0)
	assert_eq(holed.right(), clear.right())
	# The camera of a Pixel 6 takes 128 of its screen's pixels: there is still room beside the picture.
	for safe: Rect2 in [Rect2(128.0, 0.0, 2272.0, 1080.0), Rect2(0.0, 0.0, 2272.0, 1080.0)]:
		var pixel := PhoneFit.new(WIDE_PHONE, safe)
		assert_true(pixel.has_bars())
		var controls := _controls()
		controls.lay_out(pixel)
		for made: TouchButton in controls.buttons:
			assert_between(made.center.x - made.radius, pixel.left() - 0.01, pixel.right(), String(made.id))
			assert_lte(made.center.x + made.radius, pixel.right() + 0.01, String(made.id))
		for id: StringName in [&"menu", &"map", &"rest"]:
			assert_lte(controls._by_id[id].center.x + controls._by_id[id].radius, pixel.bar() + 4.0, "%s off the meters" % id)
	assert_false(PhoneFit.new(Vector2(1600.0, 720.0), Rect2(128.0, 0.0, 1472.0, 720.0)).has_bars())


func test_every_button_is_on_the_glass_finger_sized_and_apart() -> void:
	for screen: Vector2 in [WIDE_PHONE, Vector2(1920.0, 1080.0), Vector2(2340.0, 1080.0), Vector2(2560.0, 1600.0)]:
		var controls := _controls(screen)
		for mode: TouchControls.Mode in [TouchControls.Mode.PLAY, TouchControls.Mode.WINDOW]:
			controls.set_mode(mode)
			var shown: Array[TouchButton] = controls.buttons.filter(func(made: TouchButton) -> bool: return made.shown)
			for made: TouchButton in shown:
				var label: String = "%s on %s" % [made.id, screen]
				assert_gte(made.radius * 2.0, 32.0, label)
				var box := Rect2(made.center - Vector2(made.radius, made.radius), Vector2(made.radius, made.radius) * 2.0)
				assert_true(Rect2(Vector2.ZERO, controls.fit.size()).encloses(box), label)
				for other: TouchButton in shown:
					if other != made:
						assert_gte(made.center.distance_to(other.center), made.radius + other.radius, "%s and %s" % [label, other.id])


func test_every_button_has_its_picture_and_every_name_its_letter() -> void:
	for made: TouchButton in _controls().buttons:
		assert_has(TouchNames.PICTURES, made.id)
	for picture: StringName in TouchNames.PICTURES:
		for path: String in [TouchNames.SYMBOLS_PATH, TouchNames.LARGE_SYMBOLS_PATH]:
			assert_true((load(path) as Font).has_char(TouchNames.letter(picture).unicode_at(0)), "%s in %s" % [picture, path])
	var icons: Texture2D = _frame().controls.icons
	assert_eq(icons.get_width(), TouchNames.PICTURES.size() * int(TouchControls.ICON_PX))
	TouchNames.on = true
	for action: StringName in TouchNames.ACTIONS:
		assert_true(InputMap.has_action(action), action)
		assert_eq(InputLabels.label_for(action, InputLabels.Device.GAMEPAD), TouchNames.letter(TouchNames.ACTIONS[action]))


# --- fingers ----------------------------------------------------------------------------------------

func test_the_stick_walks_runs_past_its_ring_and_stops_when_let_go() -> void:
	var controls := _controls()
	var rest: Vector2 = controls.stick_rest()
	assert_true(controls.press(0, rest))
	controls.drag(0, rest + Vector2(30.0, 0.0))
	assert_almost_eq(_axis(JOY_AXIS_LEFT_X), 1.0, 0.001)
	assert_eq(_presses(TouchControls.RUN_BUTTON), [] as Array[bool], "a short push walks")
	controls.drag(0, rest + Vector2(0.0, -60.0))
	assert_almost_eq(_axis(JOY_AXIS_LEFT_Y), -1.0, 0.001)
	assert_eq(_presses(TouchControls.RUN_BUTTON), [true] as Array[bool], "a long one runs")
	controls.release(0)
	assert_eq([_axis(JOY_AXIS_LEFT_X), _axis(JOY_AXIS_LEFT_Y)], [0.0, 0.0])
	assert_eq(_presses(TouchControls.RUN_BUTTON), [true, false] as Array[bool])


func test_a_quick_tap_stays_down_long_enough_to_be_seen() -> void:
	var controls := _controls()
	var hand: Vector2 = controls.button(&"hand").center
	controls.press(1, hand)
	controls.release(1)
	assert_eq(_presses(JOY_BUTTON_A), [true] as Array[bool], "still down")
	controls.set_process(true)
	await _frames(TouchControls.MIN_FRAMES + 2)
	assert_eq(_presses(JOY_BUTTON_A), [true, false] as Array[bool])
	# Two quick taps are two presses.
	sent.clear()
	controls.set_process(false)
	controls.set_mode(TouchControls.Mode.PLAY)
	for i: int in 2:
		controls.press(1, hand)
		controls.release(1)
	controls.set_process(true)
	await _frames(2 * TouchControls.MIN_FRAMES + TouchControls.UP_FRAMES + 2)
	assert_eq(_presses(JOY_BUTTON_A), [true, false, true, false] as Array[bool])


func test_the_game_sees_every_one_of_the_quickest_taps_of_a_slow_phone() -> void:
	var controls := _controls()
	var hand: Vector2 = controls.button(&"hand").center
	var frames: Array[int] = []
	controls.send = func(_event: InputEvent) -> void: frames.append(Engine.get_process_frames())
	get_tree().process_frame.connect(controls._be_seen)
	for tap: int in 4:
		# A whole tap in one picture, and the next one in the next: as quick as a finger gets at 15 a second.
		controls.press(1, hand)
		await _frames(1)
		controls.release(1)
		await _frames(TouchControls.MIN_FRAMES + (tap % 2))
	await _frames(12)
	assert_eq(frames.size() % 2, 0, "nothing stays down")
	assert_gt(frames.size(), 4)
	for i: int in frames.size() - 1:
		assert_gte(frames[i + 1] - frames[i], TouchControls.MIN_FRAMES if i % 2 == 0 else TouchControls.UP_FRAMES, "event %d, frames %s" % [i, frames])
	# A press that never got its turn, because a menu came, says nothing.
	frames.clear()
	controls.press(1, hand)
	await _frames(TouchControls.MIN_FRAMES)
	controls.release(1)
	controls.press(1, hand)
	controls.set_mode(TouchControls.Mode.MENU)
	controls.let_all_go()
	await _frames(4)
	assert_eq(frames.size(), 2)
	assert_false(controls.button(&"hand").down)
	get_tree().process_frame.disconnect(controls._be_seen)


func test_the_thumb_runs_every_way_from_where_the_stick_rests() -> void:
	for glass: Vector2 in [WIDE_PHONE, Vector2(1920.0, 1080.0), Vector2(1600.0, 720.0)]:
		var controls := _controls(glass)
		for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN, Vector2(-1.0, 1.0).normalized()]:
			var rest: Vector2 = controls.stick_rest()
			var edge: Vector2 = (rest + way * 60.0).clamp(Vector2(2.0, 0.0), controls.fit.size() - Vector2(0.0, 2.0))
			controls.press(0, rest)
			controls.drag(0, rest + way * 25.0)
			assert_false(controls._running, "a short push %s walks on %s" % [way, glass])
			controls.drag(0, edge)
			assert_true(controls._running, "to the edge %s runs on %s" % [way, glass])
			controls.release(0)


func test_a_thumb_on_the_stick_walks_on_after_a_window_closes() -> void:
	var controls := _controls()
	controls.press(0, controls.stick_rest())
	controls.drag(0, controls.stick_rest() + Vector2(30.0, 0.0))
	controls.set_mode(TouchControls.Mode.WINDOW)
	assert_eq(_axis(JOY_AXIS_LEFT_X), 0.0, "nobody walks under a window")
	assert_true(controls.drag(0, controls.stick_rest() + Vector2(0.0, -30.0)), "still the stick's finger")
	assert_eq(_axis(JOY_AXIS_LEFT_Y), 0.0)
	controls.set_mode(TouchControls.Mode.PLAY)
	assert_almost_eq(_axis(JOY_AXIS_LEFT_Y), -1.0, 0.001)
	controls.set_mode(TouchControls.Mode.MENU)
	controls.release(0)
	controls.set_mode(TouchControls.Mode.PLAY)
	assert_eq(_axis(JOY_AXIS_LEFT_Y), 0.0, "lifted under the menu")


func test_another_finger_does_not_change_the_phrase_the_chats_finger_points_at() -> void:
	var controls := _controls()
	var chat: TouchButton = controls.button(&"chat")
	chat.shown = true
	controls.press(1, chat.center)
	controls.drag(1, chat.center + Vector2(0.0, 20.0))
	var pointed: Vector2 = Vector2(_axis(JOY_AXIS_RIGHT_X), _axis(JOY_AXIS_RIGHT_Y))
	assert_gt(pointed.y, 0.5)
	controls.press(2, controls.button(&"map").center)
	controls.drag(1, chat.center + Vector2(0.0, 20.0))
	assert_eq(Vector2(_axis(JOY_AXIS_RIGHT_X), _axis(JOY_AXIS_RIGHT_Y)), pointed)


func test_two_thumbs_and_the_picture_each_keep_their_finger() -> void:
	var controls := _controls()
	assert_true(controls.press(0, controls.stick_rest()))
	assert_true(controls.press(1, controls.button(&"attack").center))
	assert_false(controls.press(2, controls.fit.size() / 2.0), "the picture's")
	assert_false(controls.release(2))
	assert_true(controls.release(1))
	assert_true(controls.drag(0, Vector2.ZERO), "the stick is still held")


func test_nothing_stays_pressed_when_the_run_is_left() -> void:
	var controls := _controls()
	controls.press(0, controls.stick_rest() + Vector2(20.0, 0.0))
	controls.drag(0, controls.stick_rest() + Vector2(90.0, 0.0))
	controls.press(1, controls.button(&"crouch").center)
	controls.press(2, controls.button(&"attack").center)
	controls.let_all_go()
	assert_eq(_axis(JOY_AXIS_LEFT_X), 0.0)
	assert_eq(_axis(JOY_AXIS_TRIGGER_LEFT), 0.0)
	assert_eq(_axis(JOY_AXIS_TRIGGER_RIGHT), 0.0)
	assert_eq(_presses(TouchControls.RUN_BUTTON).back(), false)


# --- the frame, with exactly 1 player ----------------------------------------------------------------

func _frame() -> PhoneFrame:
	# The headless window is 64 pixels wide.
	get_window().size = Vector2i(WIDE_PHONE)
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	return frame


func test_the_frame_hosts_the_same_shell_and_puts_everything_back() -> void:
	var api := multiplayer as SceneMultiplayer
	var before: Array = [api.root_path, Engine.max_fps, get_tree().quit_on_go_back, get_window().content_scale_mode]
	var frame := _frame()
	assert_eq(api.root_path, frame.view.get_path())
	# A computer's shell is a child of the root, and messages name nodes by the way from there.
	assert_eq(str(frame.view.get_path_to(frame.shell)), "GameShell")
	assert_eq(frame.view.size, Vector2i(PhoneFit.BASE))
	assert_eq(get_window().content_scale_mode, Window.CONTENT_SCALE_MODE_DISABLED)
	assert_eq(InputLabels.current, InputLabels.Device.GAMEPAD)
	remove_child(frame)
	assert_eq([api.root_path, Engine.max_fps, get_tree().quit_on_go_back, get_window().content_scale_mode], before)
	assert_false(TouchNames.on)
	add_child(frame)


func test_a_first_launch_reads_large_and_needs_one_press() -> void:
	var frame := _frame()
	assert_eq(frame.shell.settings.text_size, Letra.Size.LARGE)
	assert_true(frame.shell.settings.one_press)
	# Only the first: what the player chose since stays.
	frame.shell.settings.one_press = false
	frame.shell.settings.save()
	remove_child(frame)
	add_child(frame)
	assert_false(GameSettings.load_from(settings_path).one_press)


func test_alone_with_fingers_from_the_title_to_a_run_kept_on_leaving() -> void:
	var frame := _frame()
	var shell: GameShell = frame.shell
	var title := shell.screen as TitleScreen
	await _frames(2)
	frame.go_back()
	await _frames(TouchControls.MIN_FRAMES + 2)
	assert_null(title.name_prompt, "the phone's back closes the name window")
	assert_eq(title.buttons()[0].text, "Jugar a solas")
	await _tap(frame, title.buttons()[0])
	assert_not_null(title.oficio_screen)
	var oficio: OficioScreen = title.oficio_screen
	var other: Button = oficio.buttons()[0]
	var id: StringName = oficio.ids[0]
	assert_ne(id, shell.settings.background_id)
	await _tap(frame, other)
	assert_eq(shell.flow, GameShell.Flow.TITLE, "the first tap only shows it")
	await _tap(frame, other)
	await FingerChecks.loaded(frame)
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_eq(shell.settings.background_id, id)
	assert_eq(frame.controls.mode, TouchControls.Mode.PLAY)
	assert_true(shell.saves_runs())
	shell.run_save().forget()
	assert_true(shell.run_save().read().is_empty())
	frame.notification(NOTIFICATION_APPLICATION_PAUSED)
	assert_false(shell.run_save().read().is_empty(), "the phone may end the game now")
	shell.run_save().forget()
	frame.go_back()
	await _frames(TouchControls.MIN_FRAMES + 2)
	assert_true(shell.hud.pause_menu.visible)
	assert_eq(frame.controls.mode, TouchControls.Mode.MENU)


# phone "The phone's own way back": every window over the title is put away with the button on the glass, and the
# title itself, which has nothing behind it, shows none (la-otra-mitad).
func test_the_glass_has_its_way_back_from_a_window_over_the_title() -> void:
	var frame := _frame()
	var title := frame.shell.screen as TitleScreen
	await _frames(TouchControls.MIN_FRAMES + 2)
	var back: TouchButton = frame.controls.button(&"back")
	assert_true(frame.controls.fit.has_bars(), "this phone has room beside the picture")
	assert_not_null(title.name_prompt)
	assert_true(back.shown, "over the name")
	await _tap_glass(frame, &"back")
	assert_null(title.name_prompt)
	assert_false(back.shown, "the title: nowhere to go back to")
	await _tap(frame, title.buttons()[0])
	assert_not_null(title.oficio_screen)
	await _frames(2)
	assert_true(back.shown, "over the trades")
	await _tap_glass(frame, &"back")
	assert_null(title.oficio_screen)
	assert_eq(frame.shell.flow, GameShell.Flow.TITLE)
	assert_false(back.shown)


# A frame with a run begun, alone, from the title.
func _alone() -> PhoneFrame:
	var frame := _frame()
	await _frames(2)
	frame.go_back()
	await _frames(TouchControls.MIN_FRAMES + 2)
	var title := frame.shell.screen as TitleScreen
	await _tap(frame, title.buttons()[0])
	var kept: Button = title.oficio_screen.buttons()[0]
	await _tap(frame, kept)
	await _tap(frame, kept)
	await FingerChecks.loaded(frame)
	return frame


func _tap_glass(frame: PhoneFrame, id: StringName) -> void:
	var at: Vector2 = frame.controls.button(id).center
	assert_true(frame.controls.press(5, at), String(id))
	frame.controls.release(5)
	await _frames(TouchControls.MIN_FRAMES + 2)
	await get_tree().physics_frame
	await get_tree().physics_frame


func test_alone_a_run_the_phone_ended_is_gone_on_with() -> void:
	var frame := await _alone()
	var at: Vector2 = frame.controls.body().global_position
	assert_true((frame.shell.screen == null))
	frame.notification(NOTIFICATION_APPLICATION_PAUSED)
	frame.free()
	await _frames(2)
	frame = _frame()
	await _frames(2)
	var title := frame.shell.screen as TitleScreen
	assert_null(title.name_prompt, "the name was asked once")
	var first: Button = title.buttons()[0]
	assert_eq(first.text, "Seguir el viaje")
	assert_true(first.get_global_rect().has_point(CHECKS_GO_ON), str(first.get_global_rect()))
	await _tap_at(frame, CHECKS_GO_ON)
	await FingerChecks.loaded(frame)
	assert_eq(frame.shell.flow, GameShell.Flow.RUN)
	assert_lt(frame.controls.body().global_position.distance_to(at), 32.0)
	assert_eq(frame.controls.mode, TouchControls.Mode.PLAY)
	frame.shell.run_save().forget()


func test_alone_the_menu_stops_the_run_as_it_does_on_a_computer() -> void:
	var frame := await _alone()
	assert_true(frame.shell.session.can_process())
	frame.go_back()
	await _frames(TouchControls.MIN_FRAMES + 2)
	assert_true(get_tree().paused)
	assert_false(frame.shell.session.can_process(), "the sun, the hunger and the crabs wait")
	assert_true(frame.can_process(), "the glass still answers")
	frame.go_back()
	await _frames(TouchControls.MIN_FRAMES + 2)
	assert_false(get_tree().paused)
	assert_true(frame.shell.session.can_process())


# piedra-papel-al-dedo. Rock, paper, scissors holds the hand as a window does, and its keys are three buttons.
func test_the_three_hands_are_on_the_glass_and_alone_nothing_lights() -> void:
	var frame := await _alone()
	var strip: InventoryStrip = frame.shell.hud.strip
	var three: Array[StringName] = [&"hand", &"use", &"give"]
	for id: StringName in three:
		assert_false(frame.controls.button(id).lit, "%s alone" % id)
	for slot: int in strip.slot_count():
		if ItemUser.item_at(strip.body, slot) == null:
			strip.select(slot)
	await _frames(2)
	assert_false(frame.controls.button(&"give").useful, "nobody to dare and nothing to give")
	strip.hands_taken = true
	strip.body.hold_interact(self)
	await _frames(2)
	assert_eq(frame.controls.mode, TouchControls.Mode.PLAY)
	for id: StringName in three:
		assert_true(frame.controls.button(id).shown and frame.controls.button(id).lit, String(id))
	strip.hands_taken = false
	await _frames(2)
	assert_eq(frame.controls.mode, TouchControls.Mode.WINDOW, "any other window")
	strip.body.release_interact(self)
	await _frames(2)
	assert_eq(frame.controls.mode, TouchControls.Mode.PLAY)
	for id: StringName in three:
		assert_false(frame.controls.button(id).lit, "%s afterwards" % id)


func test_a_tap_crouches_until_the_next_whatever_opens_between() -> void:
	var frame := await _alone()
	var input: PlayerInput = frame.controls.body().player_input
	var crouch: TouchButton = frame.controls.button(&"crouch")
	# The option for a computer's keys changes nothing here.
	for toggles: bool in [false, true]:
		PlayerInput.toggles_pace = toggles
		await _tap_glass(frame, &"crouch")
		assert_true(input.build_intent().crouch)
		assert_true(crouch.lit)
		assert_false(crouch.down)
		await _tap_glass(frame, &"map")
		assert_eq(frame.controls.mode, TouchControls.Mode.MENU)
		await _tap_glass(frame, &"back")
		assert_eq(frame.controls.mode, TouchControls.Mode.PLAY)
		assert_true(input.build_intent().crouch, "after the map")
		await _tap_glass(frame, &"menu")
		assert_true(get_tree().paused)
		await _tap_glass(frame, &"back")
		assert_true(input.build_intent().crouch, "after the menu")
		var sign := IslandSign.new()
		sign.position = frame.controls.body().global_position
		frame.controls.body().get_parent().add_child(sign)
		frame.shell.hud.sign_note.open(sign)
		await _frames(2)
		assert_eq(frame.controls.mode, TouchControls.Mode.WINDOW)
		await _tap_glass(frame, &"back")
		assert_false(frame.shell.hud.sign_note.is_open())
		assert_true(input.build_intent().crouch, "after a note")
		sign.queue_free()
		frame.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		await _frames(2)
		assert_true(input.build_intent().crouch, "after leaving the game for a moment")
		await _tap_glass(frame, &"crouch")
		assert_false(input.build_intent().crouch)
		assert_false(crouch.lit)
		frame.controls.press(0, frame.controls.stick_rest())
		frame.controls.drag(0, frame.controls.stick_rest() + Vector2(0.0, -60.0))
		await _frames(2)
		assert_true(input.build_intent().run)
		frame.controls.drag(0, frame.controls.stick_rest() + Vector2(0.0, -20.0))
		await _frames(2)
		assert_false(input.build_intent().run, "back inside the ring it walks")
		frame.controls.release(0)
		await _frames(2)
	PlayerInput.toggles_pace = false


func test_a_finger_on_the_name_writes_it_and_does_not_press_listo() -> void:
	var frame := _frame()
	await _frames(2)
	var prompt: NamePrompt = (frame.shell.screen as TitleScreen).name_prompt
	var field: Rect2 = prompt.field.get_global_rect()
	assert_false(prompt.field.virtual_keyboard_enabled, "the phone's keyboard waits for a finger")
	for at: Vector2 in [field.get_center(), Vector2(field.get_center().x, field.end.y - 1.0)]:
		assert_eq(frame._aimed(at), at, "\"Listo\" is a finger's width below")
	await _tap_at(frame, field.get_center())
	assert_true(is_instance_valid(prompt) and prompt.is_inside_tree() and prompt.visible, "still asking")
	assert_true(prompt.field.virtual_keyboard_enabled)
	assert_true(prompt.field.is_editing())
	await _tap(frame, prompt.done_button)
	assert_null((frame.shell.screen as TitleScreen).name_prompt)


func test_a_finger_a_little_off_a_button_presses_it_and_one_far_off_does_not() -> void:
	var frame := _frame()
	await _frames(2)
	frame.go_back()
	await _frames(TouchControls.MIN_FRAMES + 2)
	var title := frame.shell.screen as TitleScreen
	var names: Array = title.buttons().map(func(button: Button) -> String: return button.text)
	var settings: Rect2 = title.buttons()[names.find("Ajustes")].get_global_rect()
	# Off its left side: "Controles" stands at its right (a-la-entrada).
	var beside: Vector2 = Vector2(settings.position.x - PhoneFrame.TAP_REACH + 2.0, settings.get_center().y)
	assert_eq(frame._aimed(Vector2(settings.position.x - PhoneFrame.TAP_REACH - 6.0, beside.y)).x, settings.position.x - PhoneFrame.TAP_REACH - 6.0)
	assert_true(settings.has_point(frame._aimed(beside)))
	await _tap_at(frame, beside)
	assert_eq(frame.shell.flow, GameShell.Flow.SETTINGS)


# Two buttons and a picker of a window of their own, over the shell; `behind` stands under them.
func _window(frame: PhoneFrame) -> Control:
	var canvas := CanvasLayer.new()
	canvas.layer = 90
	var behind := Button.new()
	behind.name = "Behind"
	behind.position = Vector2(100.0, 96.0)
	behind.size = Vector2(80.0, 40.0)
	canvas.add_child(behind)
	var window := Panel.new()
	window.position = Vector2(100.0, 50.0)
	window.size = Vector2(200.0, 200.0)
	canvas.add_child(window)
	for i: int in 2:
		var button := Button.new()
		button.name = "Row%d" % i
		button.position = Vector2(20.0, 20.0 + i * 24.0)
		button.size = Vector2(80.0, 22.0)
		button.toggle_mode = true
		window.add_child(button)
	var picker := OptionButton.new()
	picker.name = "Picker"
	picker.position = Vector2(20.0, 120.0)
	picker.size = Vector2(80.0, 20.0)
	for word: String in ["uno", "dos"]:
		picker.add_item(word)
	window.add_child(picker)
	frame.view.add_child(canvas)
	return window


func test_a_tap_goes_to_what_is_seen_there_and_not_past_it() -> void:
	var frame := _frame()
	var window := _window(frame)
	await _frames(2)
	var rows: Array[Button] = [window.get_node("Row0") as Button, window.get_node("Row1") as Button]
	var under: Vector2 = Vector2(150.0, rows[1].get_global_rect().end.y + 4.0)
	assert_true((window.get_parent().get_node("Behind") as Button).get_global_rect().has_point(under))
	assert_true(rows[1].get_global_rect().has_point(frame._aimed(under)), "a button that the window covers takes nothing")
	rows[0].disabled = true
	await _tap(frame, rows[0])
	await _tap_at(frame, rows[0].get_global_rect().end - Vector2(20.0, 2.0))
	assert_false(rows[1].button_pressed, "one that cannot be pressed now does not pass its tap on")
	# A fingertip lands on the last row of pixels of one and lifts on the next.
	rows[0].disabled = false
	var low: Vector2 = rows[0].get_global_rect().end - Vector2(40.0, 1.0)
	var glass := func(at: Vector2) -> Vector2: return frame.picture.position + at * frame.fit.scale
	get_window().push_input(_touch_event(glass.call(low), true), true)
	await _frames(1)
	get_window().push_input(_touch_event(glass.call(low + Vector2(0.0, 5.0)), false), true)
	await _frames(1)
	assert_eq([rows[0].button_pressed, rows[1].button_pressed], [true, false])
	# And one that slides far away chose nothing.
	get_window().push_input(_touch_event(glass.call(low), true), true)
	await _frames(1)
	get_window().push_input(_touch_event(glass.call(low + Vector2(150.0, 0.0)), false), true)
	await _frames(1)
	assert_true(rows[0].button_pressed)


func test_a_tap_beside_an_open_list_only_closes_it() -> void:
	var frame := _frame()
	var window := _window(frame)
	await _frames(2)
	var picker := window.get_node("Picker") as OptionButton
	var row := window.get_node("Row0") as Button
	await _tap(frame, picker)
	assert_true(picker.get_popup().visible)
	await _tap(frame, row)
	assert_false(picker.get_popup().visible)
	assert_false(row.button_pressed)
	await _tap(frame, row)
	assert_true(row.button_pressed)
	await _tap(frame, picker)
	var list: PopupMenu = picker.get_popup()
	await _tap_at(frame, Vector2(list.position) + Vector2(20.0, list.size.y * 0.75))
	assert_eq(picker.selected, 1)
	assert_false(list.visible)


func test_the_phone_turned_round_moves_the_buttons_off_the_camera() -> void:
	var frame := _frame()
	frame.safe_area = func() -> Rect2: return Rect2(128.0, 0.0, 2272.0, 1080.0)
	await wait_seconds(PhoneFrame.SAFE_S + 0.2)
	assert_almost_eq(frame.fit.inset_left, 128.0 / 3.0, 0.01)
	frame.safe_area = func() -> Rect2: return Rect2(0.0, 0.0, 2272.0, 1080.0)
	await wait_seconds(PhoneFrame.SAFE_S + 0.2)
	assert_eq(frame.fit.inset_left, 0.0)
	var hand: TouchButton = frame.controls.button(&"hand")
	assert_lte(hand.center.x + hand.radius, 2272.0 / 3.0)


func test_a_finger_drags_a_list_and_a_finger_taken_away_chooses_nothing() -> void:
	var frame := _frame()
	await _frames(2)
	frame.go_back()
	await _frames(TouchControls.MIN_FRAMES + 2)
	var moved: Array[Vector2] = []
	var catcher := Control.new()
	catcher.size = PhoneFit.BASE
	catcher.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion and event.button_mask != 0:
			moved.append(event.relative))
	var canvas := CanvasLayer.new()
	canvas.layer = 90
	canvas.add_child(catcher)
	frame.view.add_child(canvas)
	var from: Vector2 = frame.picture.position + Vector2(300.0, 200.0) * frame.fit.scale
	get_window().push_input(_touch_event(from, true), true)
	var drag := InputEventScreenDrag.new()
	drag.position = from + Vector2(0.0, -20.0 * frame.fit.scale)
	get_window().push_input(drag, true)
	assert_eq(moved, [Vector2(0.0, -20.0)] as Array[Vector2])
	get_window().push_input(_touch_event(drag.position, false), true)
	canvas.queue_free()
	await _frames(2)
	var title := frame.shell.screen as TitleScreen
	var at: Vector2 = frame.picture.position + title.buttons()[0].get_global_rect().get_center() * frame.fit.scale
	get_window().push_input(_touch_event(at, true), true)
	await _frames(2)
	assert_eq(frame._pressed, title.buttons()[0], "the finger is on it")
	var gone := _touch_event(at, false)
	gone.canceled = true
	get_window().push_input(gone, true)
	await _frames(2)
	assert_null(title.oficio_screen)
	get_window().push_input(_touch_event(at, true), true)
	await _frames(2)
	frame.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await _frames(2)
	assert_null(title.oficio_screen, "a call takes the finger away too")


func test_only_a_copy_to_try_says_how_fast_it_goes() -> void:
	var frame := _frame()
	assert_false(frame.readout.visible)
	assert_null(frame._speed)
	frame.say_speed()
	await _frames(2)
	assert_true(frame.readout.text.contains("fps/60\n"), frame.readout.text)
	var top: Vector2 = frame.readout_numbers().get_center()
	for glass: Vector2 in [Vector2(1920.0, 1080.0), WIDE_PHONE]:
		frame.fit = PhoneFit.new(glass)
		frame.controls.lay_out(frame.fit)
		var numbers := Rect2(frame.readout_numbers().position / frame.fit.scale, PhoneFrame.READOUT_NUMBERS)
		for made: TouchButton in frame.controls.buttons:
			assert_false(numbers.intersects(Rect2(made.center, Vector2.ZERO).grow(made.radius)), "%s is under the numbers at %s" % [made.id, glass])
	assert_true(Rect2(Vector2.ZERO, frame.fit.screen).encloses(frame.readout.get_global_rect()))
	# On the title they start the measure instead (telefono-humilde).
	(frame.shell.screen as TitleScreen).solo_requested.emit()
	assert_true(await wait_until(func() -> bool: return frame.shell.session != null and not frame.shell.load_wait.is_up(), 10.0))
	for fps: int in [PhonePace.EVEN, PhonePace.FULL]:
		for down: bool in [true, false]:
			get_window().push_input(_touch_event(top, down), true)
		await _frames(2)
		assert_eq(Engine.max_fps, fps, "a tap on the numbers changes how many pictures it asks for")
	var speed := PhoneSpeed.new()
	var at_us: int = 5_000_000
	speed.frame(at_us, 300)
	# Two seconds of 30 pictures, one of them late, and the world a tenth slow.
	for i: int in 60:
		at_us += 80_000 if i == 7 else 33_000
		speed.frame(at_us, 300 + roundi((i + 1) * 1.8))
	assert_between(speed.fps, 29, 30)
	assert_almost_eq(speed.worst_ms, 80.0, 0.01)
	assert_between(speed.pace, 88, 91)
	assert_eq(speed.trouble(), "")
	speed._log_error("f", "res://a/b.gd", 12, "code", "it broke", false, Logger.ERROR_TYPE_WARNING, [])
	assert_eq(speed.trouble(), "", "a warning is no trouble")
	speed._log_error("f", "res://a/b.gd", 12, "code", "it broke", false, Logger.ERROR_TYPE_SCRIPT, [])
	assert_eq(speed.trouble(), "1: b.gd:12 it broke")


func _back() -> InputEventAction:
	var back := InputEventAction.new()
	back.action = &"ui_cancel"
	back.pressed = true
	return back


func test_back_leaves_the_lobby_and_on_a_phone_the_summary() -> void:
	for phone: bool in [false, true]:
		TouchNames.on = phone
		var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
		add_child_autofree(lobby)
		watch_signals(lobby)
		lobby._unhandled_input(_back())
		assert_signal_emit_count(lobby, "back_requested", 1, "a-la-primera: Esc too, as Salir does")
		var summary := (load("res://scenes/shell/summary_screen.tscn") as PackedScene).instantiate() as SummaryScreen
		var now: Array[float] = [0.0]
		summary.clock = func() -> float: return now[0]
		add_child_autofree(summary)
		watch_signals(summary)
		summary._unhandled_input(_back())
		assert_signal_emit_count(summary, "home_requested", 0, "not while the last press of the run may still come")
		now[0] = SummaryScreen.ACCEPT_DELAY_S + 0.1
		summary._unhandled_input(_back())
		assert_signal_emit_count(summary, "home_requested", 1 if phone else 0)


func test_an_oficio_that_is_closed_does_not_ask_for_another_tap() -> void:
	TouchNames.on = true
	var oficio := (load("res://scenes/shell/oficio_screen.tscn") as PackedScene).instantiate() as OficioScreen
	add_child_autofree(oficio)
	oficio.ask(GameSettings.new(settings_path))
	var open: Array[StringName] = oficio.ids.filter(func(id: StringName) -> bool: return not oficio.is_locked(id))
	var closed: Array[StringName] = oficio.ids.filter(func(id: StringName) -> bool: return oficio.is_locked(id))
	oficio._on_pressed(open[0])
	assert_eq(oficio.heading.text, Habla.t(OficioScreen.AGAIN_HEADING))
	oficio._on_pressed(closed[0])
	assert_eq(oficio.heading.text, oficio.heading_text)


# algo-que-querer: the summary opens it on another oficio than the saved one, and that is the one already read.
func test_an_oficio_the_window_opens_on_takes_one_tap() -> void:
	TouchNames.on = true
	var oficio := (load("res://scenes/shell/oficio_screen.tscn") as PackedScene).instantiate() as OficioScreen
	add_child_autofree(oficio)
	var kept := GameSettings.new(settings_path)
	var other: StringName = &"mecanico"
	assert_ne(kept.background_id, other)
	oficio.open_on = other
	watch_signals(oficio)
	oficio.ask(kept)
	oficio._on_pressed(kept.background_id)
	assert_signal_not_emitted(oficio, "picked", "the saved one is only read")
	assert_eq(oficio.heading.text, Habla.t(OficioScreen.AGAIN_HEADING))
	oficio.ask(kept)
	oficio._on_pressed(other)
	assert_signal_emitted_with_parameters(oficio, "picked", [other])


func test_ajustes_and_controles_leave_out_what_a_phone_has_not() -> void:
	TouchNames.on = true
	var screen := (load("res://scenes/shell/settings_screen.tscn") as PackedScene).instantiate() as SettingsScreen
	add_child_autofree(screen)
	screen.bind(GameSettings.new(settings_path))
	for row: Control in [screen.fullscreen_box, screen.scale_picker, screen.filter_picker]:
		assert_false(row.visible)
	screen.hide_name()
	assert_true(screen.language_picker.has_focus(), "its first row, as on a computer")
	var comfort := (load("res://scenes/shell/comfort_screen.tscn") as PackedScene).instantiate() as ComfortScreen
	add_child_autofree(comfort)
	assert_false(comfort.pace_box.visible, "the glass has its own way to crouch and run")
	var card := (load("res://scenes/shell/controls_card.tscn") as PackedScene).instantiate() as ControlsCard
	add_child_autofree(card)
	card.offer_keys(GameSettings.new(settings_path))
	assert_false(card.change_button.visible)
	assert_false(card.shown.has(&"fullscreen"))
	assert_true(TouchNames.has(card.shown[&"interact"][1]))


func _tap(frame: PhoneFrame, button: Button) -> void:
	await _tap_at(frame, button.get_global_rect().get_center())


func _tap_at(frame: PhoneFrame, at: Vector2) -> void:
	for down: bool in [true, false]:
		get_window().push_input(_touch_event(frame.picture.position + at * frame.fit.scale, down), true)
		await _frames(2)


func _touch_event(at: Vector2, down: bool) -> InputEventScreenTouch:
	var touch := InputEventScreenTouch.new()
	touch.position = at
	touch.pressed = down
	return touch


# hasta-aqui: the row asks a fallen player to hold the hand, so the hand is bright.
func test_the_hand_is_bright_when_it_ends_the_wait_on_the_ground() -> void:
	var frame := await _alone()
	var session: CoopSession = frame.shell.session
	var body := session.body(CoopSession.HOST_ID)
	session._add_player(7)
	var friend := session.body(7)
	for one: PlayerBody in [body, friend]:
		one.meters.solo = false
		for slot: InventorySlot in one.inventory.slots:
			slot.clear()
	body.meters.add(DataEnums.Meter.HEALTH, -100.0)
	await _frames(2)
	assert_false(frame.controls.button(&"hand").useful, "a friend on their feet may still come")
	friend.meters.add(DataEnums.Meter.HEALTH, -100.0)
	await _frames(2)
	assert_true(UsePlan.may_let_go(body, session))
	assert_true(frame.controls.button(&"hand").useful)

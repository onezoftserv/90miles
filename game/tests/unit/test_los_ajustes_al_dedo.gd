extends GutTest
## los-ajustes-al-dedo: Ajustes and what it opens, Unirse, the credits and the lost connection under a finger,
## from the title and in a run played alone, and on a computer as their scenes draw them.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const HOST_LOST_SCENE: PackedScene = preload("res://scenes/ui/host_lost_screen.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)

var settings_path: String = UserTmp.path("test_los_ajustes_al_dedo.cfg")
var window_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Input.emulate_touch_from_mouse = false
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
	# A headless screen counts as one a finger drags only with this.
	Input.emulate_touch_from_mouse = true
	return frame


func _touch(frame: PhoneFrame, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	get_window().push_input(event, true)


func _tap_on(frame: PhoneFrame, button: Button) -> void:
	for down: bool in [true, false]:
		_touch(frame, button.get_global_rect().get_center(), down)
		await _frames(1)


func _is_for_a_finger(screen: Control, what: String) -> void:
	await _frames(3)
	assert_eq(FingerChecks.slips(screen), PackedStringArray(), what)


func _with_what_it_opens(screen: SettingsScreen, what: String) -> void:
	await _is_for_a_finger(screen, "Ajustes, %s" % what)
	screen.open_sound()
	await _is_for_a_finger(screen.sound_screen, "Sonido, %s" % what)
	screen._on_sound_closed()
	screen.open_comfort()
	for size: int in Letra.LABELS.size():
		screen.comfort_screen.settings.text_size = size as Letra.Size
		screen.comfort_screen._keep()
		await _is_for_a_finger(screen.comfort_screen, "Comodidad with letters %d, %s" % [size, what])
	screen._on_comfort_closed()


# --- every window, in both languages ------------------------------------------------------------------

func test_ajustes_and_what_it_opens_fit_a_finger() -> void:
	for screen: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		for language: String in ["es", "en"]:
			var frame := _frame(screen)
			Habla.set_locale(language)
			frame.shell.show_settings()
			await _with_what_it_opens(frame.shell.screen as SettingsScreen, language)
			frame.free()


func test_joining_fits_a_finger_whatever_it_says() -> void:
	for language: String in ["es", "en"]:
		var frame := _frame()
		Habla.set_locale(language)
		frame.shell.show_join()
		var join := frame.shell.screen as JoinScreen
		await _is_for_a_finger(join, "Unirse, %s" % language)
		var lines: Array[String] = [JoinScreen.CONNECTING, JoinScreen.FAILED, JoinScreen.NOTHING_TO_PASTE]
		lines.append_array(JoinScreen.SLIPS.values())
		var said: Dictionary = load(NetBackendTable.PATH).get(&"failure_texts")
		for reason: int in said:
			lines.append(HudText.pick(said[reason], language).replace("%d", "7777"))
		assert_gt(lines.size(), 8)
		for line: String in lines:
			join.show_failed(line)
			await _is_for_a_finger(join, "%s, %s" % [line, language])
		# toc-toc and palabra-de-balsero: the two longest, with one button more.
		for line: String in ["%s %s" % [Habla.t(JoinScreen.NOT_OPEN_YET), Habla.t(JoinScreen.PORT_AGAIN)], Habla.t(JoinScreen.NOT_BACK_YET)]:
			join.show_failed(line, NetFailure.Reason.NO_ANSWER_OUTSIDE, true)
			assert_true(join.knock_button.visible)
			await _is_for_a_finger(join, "%s, %s" % [line, language])
		frame.free()


func test_the_credits_are_read_with_a_finger() -> void:
	for language: String in ["es", "en"]:
		var frame := _frame(PHONE_WITH_NO_BARS)
		Habla.set_locale(language)
		frame.shell.show_credits()
		var credits := frame.shell.screen as CreditsScreen
		await _is_for_a_finger(credits, "the credits, %s" % language)
		assert_true(credits.more.visible)
		var from: Vector2 = credits.scroll.get_global_rect().get_center()
		_touch(frame, from, true)
		for step: int in 10:
			var drag := InputEventScreenDrag.new()
			drag.position = frame.picture.position + (from - Vector2(0.0, 10.0 * (step + 1))) * frame.fit.scale
			get_window().push_input(drag, true)
			await _frames(1)
		_touch(frame, from - Vector2(0.0, 100.0), false)
		await _frames(1)
		assert_gt(credits.scroll.scroll_vertical, 60)
		credits.scroll.scroll_vertical = 1000000
		await _is_for_a_finger(credits, "their end, %s" % language)
		assert_false(credits.more.visible)
		frame.free()


func test_a_lost_connection_fits_a_finger() -> void:
	for language: String in ["es", "en"]:
		var frame := _frame()
		Habla.set_locale(language)
		for told: String in ["", "offer_return", "tell_put_away", "tell_away"]:
			var lost := HOST_LOST_SCENE.instantiate() as HostLostScreen
			frame.shell.add_child(lost)
			if not told.is_empty():
				lost.call(told)
			if told == "tell_away":
				# Its way out comes after a while.
				lost.back_button.show()
			await _is_for_a_finger(lost.get_node(^"%Frame") as Control, "%s, %s" % [told, language])
			lost.free()
		frame.free()


# --- a volume ------------------------------------------------------------------------------------------

func test_a_volumes_cells_grow_with_its_buttons() -> void:
	var frame := _frame()
	frame.shell.show_settings()
	var screen := frame.shell.screen as SettingsScreen
	await _frames(3)
	var bar: Rect2 = screen.volume_bar.get_global_rect()
	assert_eq(bar.size, screen.volume_bar.custom_minimum_size * FingerMenus.LEVEL_SCALE)
	assert_gte(bar.position.x, screen.volume_down.get_global_rect().end.x)
	assert_lte(bar.end.x, screen.volume_up.get_global_rect().position.x)
	screen.open_sound()
	await _frames(3)
	for part: StringName in SoundScreen.ROWS:
		assert_eq(screen.sound_screen.bars[part].get_global_rect().size, bar.size, String(part))


# al-alcance-del-dedo: the first and the last cell are beside a button, and the last row is over a box.
func test_a_finger_on_the_cells_picks_the_level_and_nothing_beside_it() -> void:
	for size: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		var frame := _frame(size)
		frame.shell.show_settings()
		var screen := frame.shell.screen as SettingsScreen
		await _frames(3)
		var soft: bool = screen.soft_speech_box.button_pressed
		await _picks(frame, screen.volume_bar, func() -> int: return screen.volume_bar.level)
		assert_eq(screen.soft_speech_box.button_pressed, soft, "the box under it")
		screen.open_sound()
		await _frames(3)
		var sound: SoundScreen = screen.sound_screen
		var written: bool = sound.written_box.button_pressed
		for part: StringName in SoundScreen.ROWS:
			await _picks(frame, sound.bars[part], func() -> int: return (sound.bars[part] as LevelBar).level)
		assert_eq(sound.written_box.button_pressed, written, "the box under the last one")
		frame.free()


func _picks(frame: PhoneFrame, bar: LevelBar, level: Callable) -> void:
	var there: Rect2 = bar.get_global_rect()
	for case: Array in [[there.end - Vector2(3.0, 11.0), 10], [there.position + Vector2(5.0, 11.0), 1], [there.end - Vector2(2.0, 2.0), 10], [Vector2(there.position.x + 5.0, there.end.y - 2.0), 1]]:
		_touch(frame, case[0], true)
		await _frames(2)
		_touch(frame, case[0], false)
		await _frames(2)
		assert_eq(level.call(), case[1], "%s: %s in %s" % [bar.get_path().get_concatenated_names().right(40), case[0], there])


# --- a computer ----------------------------------------------------------------------------------------

func test_on_a_computer_these_windows_are_the_ones_their_scenes_draw() -> void:
	assert_false(TouchNames.on)
	for path: String in ["settings_screen", "sound_screen", "comfort_screen", "join_screen", "credits_screen"]:
		var made := (load("res://scenes/shell/%s.tscn" % path) as PackedScene).instantiate() as Control
		assert_true(FingerMenus.knows(made), path)
		var panel := made.get_node(^"Panel") as Control
		var drawn: Array = [panel.offset_left, panel.offset_top, panel.offset_right, panel.offset_bottom]
		add_child_autofree(made)
		assert_null(made.theme, path)
		assert_eq([panel.offset_left, panel.offset_top, panel.offset_right, panel.offset_bottom], drawn, path)
	var lost := HOST_LOST_SCENE.instantiate() as HostLostScreen
	assert_true(FingerMenus.knows(lost))
	add_child_autofree(lost)
	assert_null((lost.get_node(^"%Frame") as Control).theme)


# --- one player ----------------------------------------------------------------------------------------

func test_alone_in_a_run_the_volume_goes_down_with_a_finger() -> void:
	var frame := _frame()
	var shell: GameShell = frame.shell
	shell.start_solo()
	await FingerChecks.loaded(frame)
	assert_eq(shell.session.peer_ids().size(), 1)
	frame.go_back()
	await _frames(6)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open_settings()
	var screen := menu.view as SettingsScreen
	await _with_what_it_opens(screen, "in a run")
	var before: int = shell.settings.volume
	await _frames(2)
	await _tap_on(frame, screen.volume_down)
	assert_eq(shell.settings.volume, before - 1)
	assert_eq(screen.volume_bar.level, before - 1)
	await _tap_on(frame, screen.soft_speech_box)
	assert_true(shell.settings.soft_speech)
	await _tap_on(frame, screen.back_button)
	assert_null(menu.view)
	assert_true(menu.visible, "and the pause menu is there again")

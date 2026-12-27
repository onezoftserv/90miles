extends GutTest
## la-entrada-al-dedo: the title, the lobby and the pause menu under a finger, with everything that may be in
## them at once, and on a computer as their scenes draw them. One test goes on with a run alone.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const PAUSE_SCENE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)
const CREW: Dictionary[int, String] = {1: "Yusimí", 2: "Maikel Wilfredo", 3: "Dayana", 4: "Primo Esquina"}
# al-bote: the friends who still read what they won.
const READING: Dictionary[int, bool] = {2: true, 3: true, 4: true}
# Where tools/build/check_android.py taps (SOLO and GO_ON).
const CHECKS_FIRST: Vector2 = Vector2(108.0, 220.0)

var settings_path: String = UserTmp.path("test_la_entrada_al_dedo.cfg")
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


# Both kinds of glass and both languages, one after another.
func _each_glass(look: Callable) -> void:
	for screen: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		for language: String in ["es", "en"]:
			var frame := _frame(screen)
			Habla.set_locale(language)
			await look.call(frame, language)
			frame.free()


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


# --- the title -----------------------------------------------------------------------------------------

func test_the_title_fits_a_finger_with_all_it_may_say() -> void:
	await _each_glass(func(frame: PhoneFrame, language: String) -> void:
		var title := frame.shell.screen as TitleScreen
		await _is_for_a_finger(title, "the first title, %s" % language)
		assert_eq(title.description.text, TitleScreen.DESCRIPTIONS[0])
		for trouble: String in [TitleScreen.CRASHED, TitleScreen.HOST_DESCRIPTION]:
			title.show_error(trouble)
			await _is_for_a_finger(title, "%s, %s" % [trouble, language])
		title.offer_run(6, 123)
		title.offer_group_run(6, 123, CREW.values())
		title.say_goal("Pa' la próxima, un recuerdo: Foto de la familia. Termina tu primera travesía, como sea, y con todos los que salieron contigo de la orilla.")
		await _is_for_a_finger(title, "an old player's, %s" % language)
		assert_lte(title.goal.get_line_count(), 2)
		for button: Button in title.buttons():
			button.grab_focus()
			await _is_for_a_finger(title, "%s said, %s" % [button.name, language]))


# The first thing a new player sees is a window over the title: nothing of the menu stands round it.
func test_what_the_title_says_goes_out_of_sight_with_its_menu() -> void:
	get_window().size = WIDE_PHONE
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	assert_not_null(title.name_prompt)
	title.show_error(TitleScreen.CRASHED)
	await _frames(3)
	assert_false(title.description.is_visible_in_tree())
	assert_false(title.status.is_visible_in_tree())
	title.name_prompt.skip()
	await _frames(3)
	assert_true(title.description.is_visible_in_tree())
	assert_true(title.status.is_visible_in_tree())


func test_every_goal_there_is_fits_over_the_menu() -> void:
	var frame := _frame()
	var title := frame.shell.screen as TitleScreen
	title.offer_run(3, 12)
	title.show_error(TitleScreen.CRASHED)
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		for keepsake: KeepsakeData in Recuerdos.all():
			var perfil := Perfil.new(Perfil.path_beside(settings_path))
			perfil.runs = 3
			for other: KeepsakeData in Recuerdos.all():
				if other != keepsake:
					perfil.keepsakes.append(String(other.id))
			title.show_goal(perfil)
			await _is_for_a_finger(title, "%s, %s" % [title.goal.text, language])


func test_alone_is_at_the_left_and_with_others_at_the_right() -> void:
	var frame := _frame()
	var title := frame.shell.screen as TitleScreen
	title.offer_run(3, 12)
	await _frames(3)
	var side := func(name: String) -> float: return (title.find_child(name) as Button).get_global_rect().get_center().x
	for name: String in ["GoOn", "Solo", "Recuerdos"]:
		assert_lt(side.call(name), 220.0, name)
	for name: String in ["Host", "Join"]:
		assert_gt(side.call(name), 420.0, name)
	# Whoever comes back from a screen finds the button they pressed.
	title.focus_button(&"Join")
	assert_true((title.find_child("Join") as Button).has_focus())
	title.focus_button(&"Settings")
	assert_true((title.find_child("Settings") as Button).has_focus())


# --- the lobby and the pause menu ----------------------------------------------------------------------

func test_the_lobby_fits_a_finger_with_all_it_may_hold() -> void:
	await _each_glass(func(frame: PhoneFrame, language: String) -> void:
		frame.shell.start_host()
		var lobby := frame.shell.screen as LobbyScreen
		await _is_for_a_finger(lobby, "the lobby, %s" % language)
		lobby.show_turned_away(NetFailure.Reason.BUILD_DIFFERS, "")
		await _is_for_a_finger(lobby, "somebody knocks, %s" % language)
		lobby.show_roster({1: "Yusimí", 2: "Dayana"} as Dictionary[int, String])
		assert_true(lobby.note.visible)
		assert_false(lobby.knock.visible or lobby.rematch_line.visible, "a first journey has no such line")
		lobby.show_line("El viaje del grupo: isla 6, día 123. Los que faltan entran por la orilla.")
		lobby.show_roster(CREW)
		for addresses: PackedStringArray in [["192.168.100.123", "10.0.0.17", "172.16.254.113"], ["192.168.100.123"], []] as Array[PackedStringArray]:
			lobby.set_addresses(addresses, 47777)
			await _is_for_a_finger(lobby, "with %d addresses, %s" % [addresses.size(), language])
		assert_true(lobby.recuerdos_button.is_visible_in_tree())
		lobby.show_roster(CREW, 1, {} as Dictionary[int, Array], READING)
		lobby.set_addresses(["192.168.100.123", "10.0.0.17", "172.16.254.113"], 47777)
		await _is_for_a_finger(lobby, "with three who still read, %s" % language)
		for reason: NetFailure.Reason in [NetFailure.Reason.FULL, NetFailure.Reason.VERSION_DIFFERS, NetFailure.Reason.BUILD_DIFFERS]:
			lobby.show_turned_away(reason, "Yusimí la de Regla" if reason == NetFailure.Reason.FULL else "1.5.10")
			await _is_for_a_finger(lobby, "and one more who knocked (%d), %s" % [reason, language])
			assert_true(lobby.knock.is_visible_in_tree())
			assert_false(lobby.note.visible, "in the place of the note")
			assert_true(lobby.panel.get_global_rect().encloses(lobby.knock.get_global_rect()))
		# The network changes while it is told; and somebody leaves, so there is room again.
		lobby.set_addresses(["192.168.100.123"], 47777)
		assert_false(lobby.note.visible)
		lobby.show_roster({1: "Yusimí", 2: "Maikel Wilfredo"} as Dictionary[int, String])
		await _is_for_a_finger(lobby, "and one left, %s" % language)
		assert_true(lobby.note.visible and lobby.rematch_line.visible and not lobby.knock.visible)
		frame.shell.back_to_title())


func test_a_guests_lobby_fits_a_finger() -> void:
	for language: String in ["es", "en"]:
		var frame := _frame(PHONE_WITH_NO_BARS)
		Habla.set_locale(language)
		var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
		lobby.is_host = false
		lobby.settings = frame.shell.settings
		frame.shell.screen.add_child(lobby)
		lobby.show_roster(CREW)
		await _is_for_a_finger(lobby, language)
		frame.free()


func test_the_pause_menu_fits_a_finger_with_every_button() -> void:
	await _each_glass(func(frame: PhoneFrame, language: String) -> void:
		var menu := PAUSE_SCENE.instantiate() as PauseMenu
		frame.shell.add_child(menu)
		menu.show()
		menu.practica_row.text = "Pes 5 · Con 5 · Med 5 · Nav 5"
		for all: bool in [false, true]:
			for part: CanvasItem in [menu.line, menu.practica_row, menu.invite_button, menu.leave_button]:
				part.visible = all
			for line: String in [PauseMenu.COOP_LINE, RunSaveKeeper.AT_SEA, RunSaveKeeper.CAUGHT, RunSaveKeeper.FALLEN, RunSaveKeeper.REFUSED]:
				menu.line.text = line
				await _is_for_a_finger(menu.frame, "every button %s, %s, %s" % [all, line, language])
				assert_lte(menu.frame.size.x, 440.0, line)
		menu.free())


# --- a computer ----------------------------------------------------------------------------------------

func test_on_a_computer_these_windows_are_the_ones_their_scenes_draw() -> void:
	assert_false(TouchNames.on)
	var title := (load("res://scenes/shell/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	assert_true(FingerMenus.knows(title))
	add_child_autofree(title)
	assert_null(title.theme)
	assert_true(title.hint.visible)
	assert_eq((title.get_node(^"%Menu") as Control).position, Vector2(72.0, 168.0))
	assert_eq((title.get_node(^"%More") as GridContainer).columns, 2)
	var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
	assert_true(FingerMenus.knows(lobby))
	add_child_autofree(lobby)
	assert_null(lobby.theme)
	var menu := PAUSE_SCENE.instantiate() as PauseMenu
	assert_true(FingerMenus.knows(menu))
	add_child_autofree(menu)
	assert_null(menu.frame.theme)
	assert_eq(menu.resume_button.get_parent(), menu.abandon_button.get_parent(), "one column")


# --- one player ----------------------------------------------------------------------------------------

func test_alone_a_run_is_left_from_the_pause_menu_and_gone_on_with_from_the_title() -> void:
	var frame := _frame()
	var shell: GameShell = frame.shell
	await _frames(3)
	var title := shell.screen as TitleScreen
	assert_true(title.buttons()[0].get_global_rect().has_point(CHECKS_FIRST))
	shell.start_solo()
	await FingerChecks.loaded(frame)
	assert_eq(shell.session.peer_ids().size(), 1)
	frame.go_back()
	await _frames(6)
	var menu: PauseMenu = shell.hud.pause_menu
	assert_true(menu.leave_button.visible)
	await _is_for_a_finger(menu.frame, "the pause menu of a run alone")
	await _tap_on(frame, menu.leave_button)
	await _is_for_a_finger(menu.view, "the question")
	await _tap_on(frame, (menu.view as ConfirmBox).confirm_button)
	await _frames(6)
	title = shell.screen as TitleScreen
	assert_not_null(title)
	assert_true(title.go_on.visible)
	assert_true(title.go_on.get_global_rect().has_point(CHECKS_FIRST))
	await _is_for_a_finger(title, "the title with a run to go on with")
	# de-una-pantalla-a-otra: the run leaves through a fade, and a tap picks nothing until the title is seen.
	assert_true(await wait_until(func() -> bool: return not shell.fade.is_busy(), 6.0), "the title is in sight")
	await _tap_on(frame, title.go_on)
	await FingerChecks.loaded(frame)
	assert_eq(shell.flow, GameShell.Flow.RUN)

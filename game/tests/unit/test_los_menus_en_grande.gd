extends GutTest
## los-menus-en-grande: on a computer, whoever picked the large letters reads every window of the shell from the sofa,
## with keys, a gamepad or a mouse; with "Normal" each one is the one its scene draws. In both languages; the runs are
## of one player, offline.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAUSE_SCENE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const RECUERDOS_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const CREW: Dictionary[int, String] = {1: "Yusimí", 2: "Maikel Wilfredo", 3: "Dayana", 4: "Primo Esquina"}
const READING: Dictionary[int, bool] = {2: true, 3: true, 4: true}
# Every window that is laid out again, by its scene.
const WINDOWS: Array[String] = [
	"shell/name_prompt", "shell/oficio_screen", "shell/pinta_screen", "shell/invite_screen", "shell/toc_toc_screen",
	"shell/recuerdos_screen", "shell/summary_screen", "shell/libreta_ending", "shell/report_screen", "shell/settings_screen",
	"shell/sound_screen", "shell/comfort_screen", "shell/join_screen", "shell/credits_screen", "shell/title_screen",
	"shell/lobby_screen", "shell/controls_card", "shell/map_page", "shell/libreta_page", "ui/confirm_box",
	"ui/host_lost_screen", "ui/pause_menu",
]

var settings_path: String = UserTmp.path("test_los_menus_en_grande.cfg")


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	TouchNames.on = false
	Letra.size = Letra.Size.NORMAL
	InputLabels.forget()
	get_tree().paused = false
	NetManager.leave()
	WeatherManager.stop()
	Habla.set_locale("es")
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


# The game on a computer whose player picked `letters`; `asked`: past the first launch.
func _shell(letters: Letra.Size = Letra.Size.LARGE, asked: bool = true, language: String = "es") -> GameShell:
	var kept := GameSettings.new(settings_path)
	kept.text_size = letters
	kept.name_asked = asked
	kept.language = language
	kept.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	return shell


func _is_read(screen: Control, what: String) -> void:
	await _frames(3)
	assert_eq(FingerChecks.slips(screen), PackedStringArray(), what)
	for node: Node in screen.find_children("*", "Control", true, false):
		var words := node as Control
		if (words is Label or words is Button or words is LineEdit) and words.is_visible_in_tree() and not String(words.get(&"text")).is_empty():
			assert_gte(words.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, "%s, %s" % [FingerChecks.named(words), what])


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		get_viewport().push_input(event)
		await _frames(1)


# --- with "Normal" nothing changes -------------------------------------------------------------------

# What a window looks like: every piece of it with its place, its size at least and whether it shows.
func _looks(window: Node) -> Array:
	var found: Array = []
	for node: Node in [window] + window.find_children("*", "", true, false):
		var piece := node as Control
		if piece != null:
			# What a script makes has another number each time.
			found.append(["" if piece.name.begins_with("@") else String(piece.name), piece.theme, piece.visible, piece.custom_minimum_size, piece.offset_left, piece.offset_top, piece.offset_right,
					piece.offset_bottom, piece.get_theme_font_size(&"font_size"), piece.get_theme_constant(&"separation")])
	return found


func _made(path: String) -> Node:
	var made: Node = (load("res://scenes/%s.tscn" % path) as PackedScene).instantiate()
	add_child(made)
	return made


func test_with_normal_every_window_is_the_one_its_scene_draws() -> void:
	var alone: Array = []
	for path: String in WINDOWS:
		var made := _made(path)
		assert_true(FingerMenus.knows(made), path)
		alone.append(_looks(made))
		made.free()
	_shell(Letra.Size.NORMAL)
	for i: int in WINDOWS.size():
		var made := _made(WINDOWS[i])
		assert_eq(_looks(made), alone[i], WINDOWS[i])
		made.free()


# --- with "Grande" every window is read, in both languages --------------------------------------------

func test_the_title_and_the_questions_over_it() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		var title := shell.screen as TitleScreen
		await _is_read(title, "the first title, %s" % language)
		title.look_again = Callable()
		title.offer_run(6, 123)
		title.show_error(TitleScreen.CRASHED)
		title.say_goal("Pa' la próxima, un recuerdo: Foto de la familia. Termina tu primera travesía, como sea, y con todos los que salieron contigo de la orilla.")
		for button: Button in title.buttons():
			button.grab_focus()
			await _is_read(title, "%s said, %s" % [button.name, language])
		title.ask_solo()
		await _is_read(title._question, "the question, %s" % language)
		title._close_question(&"Solo")
		title.offer_group_run(4, 23, ["Yusimí", "Maikel", "Dayana"])
		title.ask_host()
		await _is_read(title._question, "with three answers, %s" % language)
		title._close_question(&"Host")
		title.ask_oficio()
		if title.oficio_screen == null:
			title._ask_new_run(false, title.ask_oficio)
		shell.free()


func test_ajustes_and_what_it_opens() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		shell.show_settings()
		var screen := shell.screen as SettingsScreen
		await _is_read(screen, "Ajustes, %s" % language)
		assert_true(screen.scale_picker.is_visible_in_tree() and screen.fullscreen_box.is_visible_in_tree(), "a computer's own rows too")
		screen.open_sound()
		await _is_read(screen.sound_screen, "Sonido, %s" % language)
		screen._on_sound_closed()
		screen.open_comfort()
		await _is_read(screen.comfort_screen, "Comodidad, %s" % language)
		assert_true(screen.comfort_screen.pace_box.is_visible_in_tree())
		for of_a_phone: String in ["LeftHand", "Battery"]:
			assert_eq(screen.comfort_screen.find_children(of_a_phone, "", true, false).size(), 0, of_a_phone)
		screen._on_comfort_closed()
		screen.open_oficio()
		for id: StringName in screen.oficio_screen.ids:
			screen.oficio_screen.describe(id)
			await _is_read(screen.oficio_screen, "%s, %s" % [id, language])
		screen.oficio_screen.close()
		screen.open_pinta()
		await _is_read(screen.pinta_screen, "Tu pinta, %s" % language)
		assert_not_null((screen.pinta_screen.rows()[0] as StepRow).arrow, "with the arrows a computer draws")
		screen.pinta_screen.closed.emit()
		screen.open_report()
		await _is_read(screen.report_screen, "Contar un fallo, %s" % language)
		assert_true(screen.report_screen.save_button.is_visible_in_tree())
		shell.free()


func test_the_controls_with_every_key_and_the_credits() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		shell.show_controls()
		var card := shell.screen as ControlsCard
		await _is_read(card, "Controles, %s" % language)
		assert_eq(card.shown.size(), ControlsCard.ROWS.size(), "every row, in sight")
		assert_true(card.grid.is_visible_in_tree())
		card.open_keys()
		await _is_read(card.keys_screen, "Cambiar teclas, %s" % language)
		shell.show_credits()
		await _is_read(shell.screen, "Créditos, %s" % language)
		for of_a_phone: String in ["Licences", "YourData"]:
			assert_eq(shell.screen.find_children(of_a_phone, "", true, false).size(), 0, of_a_phone)
		shell.free()


func test_joining_and_a_lost_connection() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		shell.show_join()
		var join := shell.screen as JoinScreen
		await _is_read(join, "Unirse, %s" % language)
		for line: String in ["%s %s" % [Habla.t(JoinScreen.NOT_OPEN_YET), Habla.t(JoinScreen.PORT_AGAIN)], Habla.t(JoinScreen.NOT_BACK_YET)]:
			join.show_failed(line, NetFailure.Reason.NO_ANSWER_OUTSIDE, true)
			await _is_read(join, "%s, %s" % [line, language])
		for told: String in ["", "offer_return", "tell_put_away", "tell_away"]:
			var lost := (load("res://scenes/ui/host_lost_screen.tscn") as PackedScene).instantiate() as HostLostScreen
			shell.add_child(lost)
			if not told.is_empty():
				lost.call(told)
			await _is_read(lost.get_node(^"%Frame") as Control, "%s, %s" % [told, language])
			lost.free()
		shell.free()


func test_the_lobby_and_the_friends_in_other_houses() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
		lobby.is_host = true
		lobby.settings = shell.settings
		shell.screen.add_child(lobby)
		lobby.show_line("El viaje del grupo: isla 6, día 123. Los que faltan entran por la orilla.")
		lobby.show_roster(CREW, 1, {} as Dictionary[int, Array], READING)
		lobby.set_addresses(["192.168.100.123", "10.0.0.17", "172.16.254.113"], 47777)
		await _is_read(lobby, "the lobby, %s" % language)
		assert_eq(lobby.copy_button.text, LobbyScreen.COPY_TEXT)
		lobby.show_turned_away(NetFailure.Reason.BUILD_DIFFERS, "1.5.10")
		await _is_read(lobby, "and one more who knocked, %s" % language)
		assert_true(lobby.knock.is_visible_in_tree() and lobby.rematch_line.is_visible_in_tree(), "the group's trip stays in sight")
		# All a computer's lobby may hold: long names still reading what they won, the trip, the address and who knocked.
		lobby.perfil_source = func() -> Perfil: return Perfil.new(Perfil.path_beside(settings_path))
		lobby.show_line(Habla.t(LobbyScreen.PARTY_LANDED_TIMES) % [112, 14])
		lobby.show_roster({1: "Yusimí Caridad", 2: "Maikel Wilfredo", 3: "Dayana Milagros", 4: "Primo de Esquina"} as Dictionary[int, String], 1, {} as Dictionary[int, Array], READING)
		for reason: NetFailure.Reason in [NetFailure.Reason.BUILD_DIFFERS, NetFailure.Reason.FULL] as Array[NetFailure.Reason]:
			lobby.show_turned_away(reason, "Primo de Esquina")
			await _is_read(lobby, "the fullest of all, %d, %s" % [reason, language])
		# Alone with a trip to go on with, its three friends called for, and nobody comes in.
		lobby.show_line(Habla.t(LobbyScreen.KEPT_LINE) % [6, 123] + "\n" + Habla.t(LobbyScreen.MISSING_LINE) % ", ".join(["Maikel Wilfredo", "Dayana Milagros", "Primo de Esquina"]))
		lobby.show_roster({1: "Yusimí Caridad"} as Dictionary[int, String])
		lobby.note.text = LobbyScreen.NOBODY_COMES
		await _is_read(lobby, "alone, with the trip's friends called for, %s" % language)
		assert_true(lobby.recuerdos_button.is_visible_in_tree() and lobby.note.is_visible_in_tree())
		lobby.free()
		var invite := (load("res://scenes/shell/invite_screen.tscn") as PackedScene).instantiate() as InviteScreen
		shell.screen.add_child(invite)
		invite.bind(shell.settings, 7777, "192.168.100.123")
		for said: RouterPort.State in InviteScreen.ROUTER_LINES:
			invite._router.state = said
			invite._show_router()
			await _is_read(invite, "the invitation with the router's line %d, %s" % [said, language])
		invite._router.state = RouterPort.State.CLOSED
		assert_ne(invite.copy_button.text, PhoneNet.SEND_TEXT, "a computer copies")
		invite.free()
		var knock := (load("res://scenes/shell/toc_toc_screen.tscn") as PackedScene).instantiate() as TocTocScreen
		shell.screen.add_child(knock)
		knock.bind(shell.settings, HouseNote.of(HouseNote.Kind.INVITES, "203.0.113.5", [], 7777), "203.0.113.5")
		for said: RouterPort.State in TocTocScreen.ROUTER_LINES:
			knock._router.state = said
			knock._show_router()
			knock.show_failed(NetManager.failure_text(NetFailure.Reason.NOBODY_CALLED, [], language))
			await _is_read(knock, "toc, toc with the router's line %d, %s" % [said, language])
		knock._router.state = RouterPort.State.CLOSED
		assert_ne(knock.copy_button.text, TocTocScreen.SEND_TEXT)
		shell.free()


# The letters a gamepad writes with, over a window of the shell.
func test_the_gamepads_letters() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		shell.show_join()
		var address := PadKeyboard.open((shell.screen as JoinScreen).address_field, PadKeyboard.Kind.ADDRESS, JoinScreen.ASKS)
		await _is_read(address, "an address, %s" % language)
		shell.show_settings()
		var field: LineEdit = (shell.screen as SettingsScreen).name_field
		var letters := PadKeyboard.open(field, PadKeyboard.Kind.NAME, NamePrompt.QUESTION)
		await _is_read(letters, "a name, %s" % language)
		shell.free()


func _long_played() -> Perfil:
	var perfil := Perfil.new(Perfil.path_beside(settings_path))
	perfil.runs = 23
	perfil.landings = 4
	perfil.best_mile = 90
	perfil.puntos = 7
	perfil.experiencia_level = 5
	for keepsake: KeepsakeData in Recuerdos.all():
		perfil.keepsakes.append(String(keepsake.id))
	perfil.endings.append(String(Finales.ids()[0]))
	perfil.run_log.assign([
		{"number": 23, "landed": true, "days": 14, "islands": 6, "end": "", "ending": String(Finales.ids()[0])},
		{"number": 22, "landed": false, "days": 9, "islands": 4, "end": "Sed", "ending": ""},
	])
	# As many as the page tells.
	for before: int in RecuerdosScreen.LOG_SHOWN - 2:
		perfil.run_log.append({"number": 21 - before, "landed": false, "days": 9, "islands": 4, "end": "Sed", "ending": ""})
	return perfil


# The names of the raft's page all bought, with the tenth on the raft.
func _tenth_name() -> Perfil:
	var perfil := _long_played()
	for ware: RaftWare in LaBalsa.wares().names:
		perfil.raft_wares.append(String(ware.id))
	perfil.raft_name = String(LaBalsa.wares().names[9].id)
	return perfil


func test_a_page_opens_on_its_row_in_sight() -> void:
	for letters: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		var shell := _shell(letters)
		var screen := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
		shell.screen.add_child(screen)
		screen.show_profile(_tenth_name())
		await _frames(3)
		screen.show_side(RecuerdosScreen.PageSide.RAFT)
		await _frames(5)
		var row: Button = screen.raft_page.buttons()[9]
		assert_true(row.has_focus(), "the name the raft has, %d" % letters)
		assert_true(_whole_in(screen.raft_page.scroll, row), "in sight, %d" % letters)
		if letters == Letra.Size.NORMAL:
			assert_eq(screen.raft_page.scroll.scroll_vertical, 0, "and the heading with it")
		for sight: Sight in LoVisto.isles().slice(0, 9):
			screen.perfil.add_count(sight.keys[0])
		screen.show_profile(screen.perfil)
		screen.show_side(RecuerdosScreen.PageSide.SEEN)
		await _frames(5)
		row = screen.seen_page.buttons()[9]
		assert_true(row.has_focus(), "the first cay still to see, %d" % letters)
		assert_true(_whole_in(screen.seen_page.scroll, row), "in sight, %d" % letters)
		shell.free()


func _whole_in(list: ScrollContainer, row: Control) -> bool:
	return list.get_global_rect().grow(0.5).encloses(row.get_global_rect())


func test_recuerdos_on_every_side() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		for old: bool in [false, true]:
			var screen := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
			shell.screen.add_child(screen)
			screen.show_profile(_long_played() if old else Perfil.new(Perfil.path_beside(settings_path)))
			await _is_read(screen, "the keepsakes, %s" % language)
			for boost: StringName in Puntos.tuning().boosts:
				screen.describe_boost(boost)
				await _is_read(screen, "%s, %s" % [boost, language])
			screen.turn_page(true)
			for id: StringName in screen.ending_ids:
				screen.describe_ending(id)
				await _is_read(screen, "%s, %s" % [id, language])
			screen.show_side(RecuerdosScreen.PageSide.SEEN)
			for sight: Sight in screen.seen_page.sights:
				screen.seen_page.describe(sight)
				await _is_read(screen, "%s, %s" % [sight.name, language])
			screen.show_side(RecuerdosScreen.PageSide.RAFT)
			await _is_read(screen, "the raft, %s" % language)
			screen.free()
		shell.free()


# The summary has the picture to itself, as after a run.
func _ended(shell: GameShell, players: int) -> SummaryScreen:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	var now: Array[float] = [0.0]
	screen.clock = func() -> float: return now[0]
	shell.screen.hide()
	shell.add_child(screen)
	screen.perfil = Perfil.new(Perfil.path_beside(settings_path))
	screen.settings = shell.settings
	screen.show_summary(FullSummary.make(true, players), "Otra vez")
	now[0] = SummaryScreen.ACCEPT_DELAY_S + 0.1
	screen.show_all_prizes()
	now[0] += SummaryScreen.ACCEPT_DELAY_S + 0.1
	return screen


func test_the_summary_is_read_to_its_end_with_the_keys() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		for players: int in [1, 4]:
			var screen := _ended(shell, players)
			await _is_read(screen, "%d players, %s" % [players, language])
			assert_true(screen.restart_button.has_focus())
			var last: int = int(screen.scroll.get_v_scroll_bar().max_value - screen.scroll.size.y)
			assert_gt(last, 100)
			for press: int in 60:
				await _press(&"ui_down")
			assert_almost_eq(screen.scroll.scroll_vertical, last, 2, "down goes to the end")
			screen.free()
		shell.free()


func test_the_landing_read_back_in_the_libreta() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
		shell.screen.add_child(screen)
		screen.perfil = Perfil.new(Perfil.path_beside(settings_path))
		screen.settings = shell.settings
		var made := FullSummary.landed()
		screen.show_summary(made, "Otra vez")
		var card: LibretaEnding = screen.ending
		assert_not_null(card)
		card.set_process(false)
		card.advance(LibretaEnding.ACCEPT_DELAY_S)
		var pages: int = made.ending_pages.size() + made.libreta.size() + made.landing.size()
		while card.shown_count() < pages:
			card.skip()
			await wait_seconds(0.3)
			await _is_read(card, "page %d of the ending, %s" % [card.shown_count(), language])
		shell.free()


# --- keys and a gamepad ------------------------------------------------------------------------------

func test_the_arrows_go_round_the_title() -> void:
	var shell := _shell()
	var title := shell.screen as TitleScreen
	title.look_again = Callable()
	title.offer_run(3, 12)
	await _frames(3)
	var button := func(called: String) -> Button: return title.find_child(called) as Button
	for step: Array in [
		["GoOn", SIDE_BOTTOM, "Solo"], ["Solo", SIDE_BOTTOM, "Recuerdos"], ["Recuerdos", SIDE_BOTTOM, "Settings"],
		["Host", SIDE_BOTTOM, "Join"], ["Join", SIDE_TOP, "Host"], ["GoOn", SIDE_RIGHT, "Host"], ["Solo", SIDE_RIGHT, "Join"], ["Recuerdos", SIDE_RIGHT, "Join"], ["Host", SIDE_LEFT, "GoOn"], ["Join", SIDE_LEFT, "Solo"],
		["Settings", SIDE_RIGHT, "Controls"], ["Controls", SIDE_RIGHT, "Credits"], ["Credits", SIDE_RIGHT, "Quit"], ["Settings", SIDE_TOP, "Recuerdos"],
		["Quit", SIDE_TOP, "Join"],
	]:
		var from: Button = button.call(step[0])
		assert_not_null(from, step[0])
		assert_eq(from.find_valid_focus_neighbor(step[1]), button.call(step[2]), "%s, side %d" % [step[0], step[1]])
	title.offer_no_run()
	await _frames(3)
	assert_eq((button.call("Host") as Button).find_valid_focus_neighbor(SIDE_LEFT), button.call("Solo"), "with no run to go on with")
	assert_eq((button.call("Join") as Button).find_valid_focus_neighbor(SIDE_LEFT), button.call("Recuerdos"))


# Every button of a window is reached from the one that has the focus as it opens.
func _all_are_reached(window: Control, what: String) -> void:
	await _frames(3)
	var from: Control = get_viewport().gui_get_focus_owner()
	assert_not_null(from, what)
	if from == null:
		return
	assert_true(window.is_ancestor_of(from), what)
	var reached: Dictionary[Control, bool] = {from: true}
	var next: Array[Control] = [from]
	while not next.is_empty():
		var at: Control = next.pop_back()
		for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM] as Array[Side]:
			var there: Control = at.find_valid_focus_neighbor(side)
			if there != null and not reached.has(there):
				reached[there] = true
				next.append(there)
	for node: Node in window.find_children("*", "BaseButton", true, false):
		var button := node as BaseButton
		if button.is_visible_in_tree() and not button.disabled and button.focus_mode == Control.FOCUS_ALL:
			assert_true(reached.has(button), "%s, %s" % [FingerChecks.named(button), what])


func test_every_button_is_reached_with_the_arrows() -> void:
	var shell := _shell()
	shell.show_settings()
	var screen := shell.screen as SettingsScreen
	await _all_are_reached(screen, "Ajustes")
	screen.open_comfort()
	await _all_are_reached(screen.comfort_screen, "Comodidad")
	screen._on_comfort_closed()
	screen.open_oficio()
	await _all_are_reached(screen.oficio_screen, "the oficios")
	screen.oficio_screen.close()
	screen.open_pinta()
	await _all_are_reached(screen.pinta_screen, "Tu pinta")
	shell.show_controls()
	await _all_are_reached(shell.screen, "Controles")
	shell.show_recuerdos()
	await _all_are_reached(shell.screen, "Recuerdos")
	shell.show_join()
	await _all_are_reached(shell.screen, "Unirse")
	shell.show_credits()
	await _all_are_reached(shell.screen, "Créditos")


func test_every_button_of_what_opens_over_a_window_is_reached() -> void:
	var shell := _shell()
	shell.show_settings()
	var screen := shell.screen as SettingsScreen
	screen.open_sound()
	await _all_are_reached(screen.sound_screen, "Sonido")
	screen._on_sound_closed()
	screen.open_report()
	await _all_are_reached(screen.report_screen, "Contar un fallo")
	shell.show_controls()
	(shell.screen as ControlsCard).open_keys()
	await _all_are_reached((shell.screen as ControlsCard).keys_screen, "Cambiar teclas")
	shell.show_title()
	var title := shell.screen as TitleScreen
	title.look_again = Callable()
	title.offer_run(6, 123)
	title.ask_solo()
	await _all_are_reached(title._question, "a question")
	shell.show_recuerdos()
	var album := shell.screen as RecuerdosScreen
	album.show_profile(_long_played())
	for side: RecuerdosScreen.PageSide in RecuerdosScreen.PageSide.values():
		album.show_side(side)
		await _all_are_reached(album, "side %d of Recuerdos" % side)


func test_every_button_of_a_group_and_of_an_ended_run_is_reached() -> void:
	var shell := _shell()
	var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
	lobby.is_host = true
	lobby.settings = shell.settings
	shell.screen.add_child(lobby)
	lobby.show_roster(CREW, 1, {} as Dictionary[int, Array], READING)
	lobby.set_addresses(["192.168.100.123"], 47777)
	await _frames(3)
	lobby.start_button.grab_focus()
	await _all_are_reached(lobby, "the lobby")
	lobby.free()
	var invite := (load("res://scenes/shell/invite_screen.tscn") as PackedScene).instantiate() as InviteScreen
	shell.screen.add_child(invite)
	invite.bind(shell.settings, 7777, "192.168.100.123")
	await _all_are_reached(invite, "the invitation")
	invite.free()
	var knock := (load("res://scenes/shell/toc_toc_screen.tscn") as PackedScene).instantiate() as TocTocScreen
	shell.screen.add_child(knock)
	knock.bind(shell.settings, HouseNote.of(HouseNote.Kind.INVITES, "203.0.113.5", [], 7777), "203.0.113.5")
	await _all_are_reached(knock, "toc, toc")
	knock.free()
	var ended: SummaryScreen = _ended(shell, 1)
	await _all_are_reached(ended, "the summary")


func test_alone_in_a_run_every_button_is_reached() -> void:
	var shell := _shell()
	shell.start_solo()
	await _frames(4)
	assert_eq(shell.session.peer_ids().size(), 1)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	await _all_are_reached(menu.frame, "the run's menu")
	menu.open_map()
	await _all_are_reached(menu.view, "the map")
	menu.close_view()
	menu.open_libreta()
	await _all_are_reached(menu.view, "the libreta")


# A list cuts what is drawn outside it, the ring of the button in it too.
func test_the_ring_of_whoever_has_the_focus_is_whole_in_a_list() -> void:
	# On a phone too, where a gamepad may be in hand.
	TouchNames.on = true
	var rows := VBoxContainer.new()
	var row := Button.new()
	rows.add_child(row)
	var held := VBoxContainer.new()
	held.add_child(rows)
	add_child_autofree(held)
	FingerMenus.scrolled(rows)
	assert_eq((row.get_theme_stylebox(&"focus") as StyleBoxTexture).get_expand_margin(SIDE_TOP), 0.0, "a phone's list")
	TouchNames.on = false
	var shell := _shell()
	shell.show_settings()
	var lists: int = 0
	for node: Node in shell.screen.find_children("*", "ScrollContainer", true, false):
		lists += 1
		for kind: String in ["Button", "LineEdit"]:
			for inside: Node in node.find_children("*", kind, true, false):
				var ring: StyleBox = (inside as Control).get_theme_stylebox(&"focus")
				for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM] as Array[Side]:
					if ring is StyleBoxTexture:
						assert_eq((ring as StyleBoxTexture).get_expand_margin(side), 0.0, FingerChecks.named(inside as Control))
	assert_gt(lists, 0)


# The left stick at `down`, as the game hears it.
func _stick(down: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_LEFT_Y
	event.axis_value = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _frames(1)


# A stick on its way down tells of itself many times.
func _one_push() -> void:
	for down: float in [0.2, 0.55, 0.7, 0.85, 1.0, 0.95]:
		await _stick(down)
	await _stick(0.0)


func test_one_push_of_a_stick_is_one_step_with_either_size() -> void:
	for letters: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		var shell := _shell(letters)
		shell.show_credits()
		var credits := shell.screen as CreditsScreen
		await _frames(3)
		await _one_push()
		assert_eq(credits.scroll.scroll_vertical, CreditsScreen.SCROLL_STEP_PX, "the credits, %d" % letters)
		shell.free()
	var large := _shell()
	var screen := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
	large.screen.add_child(screen)
	screen.show_profile(_long_played())
	await _frames(3)
	screen.buttons()[3].grab_focus()
	await _press(&"ui_right")
	var box := get_viewport().gui_get_focus_owner() as ScrollContainer
	assert_not_null(box)
	await _one_push()
	assert_eq(box.scroll_vertical, FingerMenus.READ_ON_ROWS * Letra.ROW_PX[Letra.Size.LARGE], "a text of Recuerdos")
	assert_true(box.has_focus())


func test_a_stick_held_down_goes_on_reading_and_stops_with_it() -> void:
	var shell := _shell()
	shell.show_credits()
	var credits := shell.screen as CreditsScreen
	await _frames(3)
	await _stick(1.0)
	assert_eq(InputLabels.current, InputLabels.Device.GAMEPAD)
	await wait_seconds(ReadOn.AFTER_S + 0.3)
	var read: int = credits.scroll.scroll_vertical
	assert_gt(read, CreditsScreen.SCROLL_STEP_PX, "it goes on by itself")
	await _stick(0.0)
	read = credits.scroll.scroll_vertical
	await wait_seconds(0.2)
	assert_eq(credits.scroll.scroll_vertical, read, "and stops with the stick")
	# Wherever a push counts as a step, holding it goes on.
	credits.scroll.scroll_vertical = 0
	await _stick(0.6)
	await wait_seconds(ReadOn.AFTER_S + 0.3)
	assert_gt(credits.scroll.scroll_vertical, CreditsScreen.SCROLL_STEP_PX, "a stick halfway too")
	# "Licencias" covers them on a phone.
	(credits.get_node(^"Panel") as Control).hide()
	read = credits.scroll.scroll_vertical
	await wait_seconds(ReadOn.AFTER_S + 0.3)
	assert_eq(credits.scroll.scroll_vertical, read, "not under a page")
	await _stick(0.0)
	await _one_push()
	assert_eq(credits.scroll.scroll_vertical, read, "nor with another push")


# With "Normal" the five buttons of the summary stand in one row, and the list is read from any of them.
func test_the_summary_goes_on_from_any_button_of_its_row() -> void:
	var shell := _shell(Letra.Size.NORMAL)
	var screen := _ended(shell, 4)
	await _frames(3)
	for button: Button in [screen.restart_button, screen.home_button, screen.recuerdos_button, screen.oficio_button, screen.pinta_button]:
		button.show()
		button.grab_focus()
		screen.scroll.scroll_vertical = 0
		await _stick(1.0)
		await wait_seconds(ReadOn.AFTER_S + 0.2)
		assert_gt(screen.scroll.scroll_vertical, SummaryScreen.SCROLL_STEP_PX, button.name)
		await _stick(0.0)


# A key of the keyboard, as the game hears it: pressed, repeated while it is held (`echo`), let go.
func _key(code: Key, pressed: bool, echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	event.echo = echo
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _frames(2)


# The same with the arrows, which may be the keys to walk with: neither the list nor the focus moves.
func test_a_key_held_from_before_the_summary_does_not_move_it() -> void:
	for letters: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		for held: Key in [KEY_DOWN, KEY_RIGHT, KEY_UP] as Array[Key]:
			var shell := _shell(letters)
			await _key(held, true)
			var screen := _ended(shell, 4)
			await wait_seconds(SummaryScreen.ACCEPT_DELAY_S + 0.2)
			assert_true(screen.accepts_presses())
			for repeat: int in 4:
				await _key(held, true, true)
			assert_eq(screen.scroll.scroll_vertical, 0, "%s, %d" % [OS.get_keycode_string(held), letters])
			assert_true(screen.restart_button.has_focus(), "%s, %d" % [OS.get_keycode_string(held), letters])
			await _key(held, false)
			await _key(KEY_DOWN, true)
			for repeat: int in 4:
				await _key(KEY_DOWN, true, true)
			assert_gt(screen.scroll.scroll_vertical, SummaryScreen.SCROLL_STEP_PX, "let go and pressed again it reads on, %d" % letters)
			await _key(KEY_DOWN, false)
			shell.free()


# endings-progression "No skipping the summary": whoever dies walking still pushes the stick.
func test_what_was_held_from_before_the_summary_does_not_move_it() -> void:
	for letters: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE] as Array[Letra.Size]:
		var shell := _shell(letters)
		await _stick(1.0)
		var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
		var now: Array[float] = [0.0]
		screen.clock = func() -> float: return now[0]
		shell.screen.hide()
		shell.add_child(screen)
		screen.show_summary(FullSummary.make(true, 1), "Otra vez")
		await wait_seconds(ReadOn.AFTER_S + 0.2)
		assert_eq(screen.scroll.scroll_vertical, 0, "nothing moves before a press counts, %d" % letters)
		now[0] = SummaryScreen.ACCEPT_DELAY_S + 0.1
		screen.show_all_prizes()
		now[0] += SummaryScreen.ACCEPT_DELAY_S + 0.1
		await wait_seconds(SummaryScreen.ACCEPT_DELAY_S + ReadOn.AFTER_S + 0.2)
		assert_true(screen.restart_button.has_focus())
		assert_eq(screen.scroll.scroll_vertical, 0, "nor after, with the same push, %d" % letters)
		await _stick(0.0)
		await _frames(2)
		await _stick(1.0)
		await wait_seconds(ReadOn.AFTER_S + 0.2)
		assert_gt(screen.scroll.scroll_vertical, SummaryScreen.SCROLL_STEP_PX, "a new one reads on, %d" % letters)
		await _stick(0.0)
		shell.free()


# What the page tells at its right is longer than its room: to the right from a row, and down.
func test_a_text_that_does_not_fit_is_read_on_with_the_keys() -> void:
	var shell := _shell()
	var screen := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
	shell.screen.add_child(screen)
	screen.show_profile(_long_played())
	await _frames(3)
	screen.buttons()[3].grab_focus()
	await _press(&"ui_right")
	var box := get_viewport().gui_get_focus_owner() as ScrollContainer
	assert_not_null(box, "the text has the focus")
	if box == null:
		return
	assert_true(box.is_ancestor_of(screen.log_label))
	for press: int in 20:
		if get_viewport().gui_get_focus_owner() != box:
			break
		await _press(&"ui_down")
	assert_almost_eq(box.scroll_vertical, box.get_v_scroll_bar().max_value - box.size.y, 1.0)
	assert_ne(get_viewport().gui_get_focus_owner(), box, "and then down goes on to the buttons")


# The log of the last runs stands under the endings there.
func test_the_log_under_the_endings_is_read_to_its_end() -> void:
	var shell := _shell()
	var screen := RECUERDOS_SCENE.instantiate() as RecuerdosScreen
	shell.screen.add_child(screen)
	screen.show_profile(_long_played())
	screen.turn_page(true)
	await _is_read(screen, "the endings and seven runs")
	screen.ending_buttons()[-1].grab_focus()
	await _press(&"ui_down")
	var box := get_viewport().gui_get_focus_owner() as ScrollContainer
	assert_not_null(box, "the log has the focus")
	if box == null:
		return
	assert_true(box.is_ancestor_of(screen.endings_log))
	for press: int in 20:
		if get_viewport().gui_get_focus_owner() != box:
			break
		await _press(&"ui_down")
	assert_almost_eq(box.scroll_vertical, box.get_v_scroll_bar().max_value - box.size.y, 1.0)
	assert_ne(get_viewport().gui_get_focus_owner(), box, "and then down goes on to the buttons")
	# Back to the keepsakes, and what is pressed is there again.
	screen.turn_page(false)
	await _is_read(screen, "the keepsakes again")
	assert_true(screen.buttons()[0].is_visible_in_tree())


# --- from one size to the other ------------------------------------------------------------------------

func test_the_size_picked_in_comodidad_is_seen_at_once_and_goes_back() -> void:
	var shell := _shell(Letra.Size.NORMAL)
	shell.show_settings()
	await _frames(2)
	var usual: Array = _looks(shell.screen)
	(shell.screen as SettingsScreen).open_comfort()
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		var comfort: ComfortScreen = (shell.screen as SettingsScreen).comfort_screen
		comfort.size_picker.select(size)
		comfort.size_picker.item_selected.emit(size)
		await _frames(3)
		var made: ComfortScreen = (shell.screen as SettingsScreen).comfort_screen
		assert_ne(made, comfort, "made again")
		assert_true(made.size_picker.has_focus(), "where the player was")
		assert_eq(made.size_picker.selected, int(size))
		assert_eq(shell.screen.theme != null, size == Letra.Size.LARGE)
		if size == Letra.Size.LARGE:
			await _is_read(made, "large at once")
			# Any other choice leaves the window alone.
			made.hold_box.button_pressed = not made.hold_box.button_pressed
			await _frames(3)
			assert_same((shell.screen as SettingsScreen).comfort_screen, made)
	assert_eq(GameSettings.load_from(settings_path).text_size, Letra.Size.NORMAL)
	(shell.screen as SettingsScreen)._on_comfort_closed()
	await _frames(2)
	assert_eq(_looks(shell.screen), usual, "as it was")


func test_alone_in_a_run_the_menu_goes_to_the_large_letters_and_back() -> void:
	var shell := _shell(Letra.Size.NORMAL)
	shell.start_solo()
	await _frames(4)
	assert_eq(shell.session.peer_ids().size(), 1)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	await _frames(30)
	var usual: Array = _looks(menu)
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		menu.open_settings()
		(menu.view as SettingsScreen).open_comfort()
		var comfort: ComfortScreen = (menu.view as SettingsScreen).comfort_screen
		comfort.size_picker.item_selected.emit(size)
		await _frames(3)
		var made: ComfortScreen = (menu.view as SettingsScreen).comfort_screen
		assert_true(made != comfort and made.size_picker.has_focus())
		menu.close_view()
		await _frames(30)
		assert_true(menu.settings_button.has_focus())
		if size == Letra.Size.LARGE:
			await _is_read(menu.frame, "the run's menu")
		else:
			assert_eq(_looks(menu), usual, "as it was")


func test_the_runs_menu_holds_every_button_it_may_have() -> void:
	for language: String in ["es", "en"]:
		var shell := _shell(Letra.Size.LARGE, true, language)
		var menu := PAUSE_SCENE.instantiate() as PauseMenu
		shell.add_child(menu)
		menu.show()
		menu.practica_row.text = "Pes 5 · Con 5 · Med 5 · Nav 5"
		for part: CanvasItem in [menu.line, menu.practica_row, menu.invite_button, menu.leave_button]:
			part.show()
		for line: String in [PauseMenu.COOP_LINE, RunSaveKeeper.AT_SEA, RunSaveKeeper.CAUGHT, RunSaveKeeper.FALLEN, RunSaveKeeper.REFUSED]:
			menu.line.text = line
			await _is_read(menu.frame, "%s, %s" % [line, language])
		# And the longest questions over it.
		for asked: Array in [
			[PauseMenu.LEAVE_QUESTION, PauseMenu.HERE_NEW, PauseMenu.LEAVE_LINE, PauseMenu.LEAVE_ACTION],
			[PauseMenu.LEAVE_QUESTION, PauseMenu.HERE_NEW_HOST, PauseMenu.LEAVE_LINE_HOST, PauseMenu.LEAVE_ACTION],
			[PauseMenu.ABANDON_QUESTION, PauseMenu.ABANDON_LINE_HELD, PauseMenu.SAVE_INSTEAD, PauseMenu.ABANDON_ACTION],
		]:
			var box := (load("res://scenes/ui/confirm_box.tscn") as PackedScene).instantiate() as ConfirmBox
			menu.add_child(box)
			box.ask(asked[0], "%s %s" % [Habla.t(asked[1]), Habla.t(asked[2])], asked[3])
			await _is_read(box, "%s, %s" % [asked[2], language])
			box.free()
		menu.free()
		shell.free()


# --- the first window ----------------------------------------------------------------------------------

func test_the_first_window_offers_the_large_letters_and_the_way_back() -> void:
	var shell := _shell(Letra.Size.NORMAL, false)
	var prompt: NamePrompt = (shell.screen as TitleScreen).name_prompt
	assert_not_null(prompt)
	assert_eq(prompt.letters_button.text, NamePrompt.LARGER)
	assert_eq(prompt.letters_button.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX, "read from the sofa before it is pressed")
	assert_true(prompt.field.has_focus(), "the name first, as ever")
	prompt.field.text = "Yuni"
	await _frames(2)
	assert_eq(prompt.done_button.find_valid_focus_neighbor(SIDE_BOTTOM), prompt.letters_button)
	assert_eq(prompt.language_button.find_valid_focus_neighbor(SIDE_BOTTOM), prompt.letters_button)
	prompt.letters_button.pressed.emit()
	await _frames(3)
	var large: NamePrompt = (shell.screen as TitleScreen).name_prompt
	assert_ne(large, prompt)
	await _is_read(large, "the first window")
	assert_eq([large.field.text, large.letters_button.text, large.letters_button.has_focus()], ["Yuni", NamePrompt.SMALLER, true])
	assert_eq(large.letters_button.find_valid_focus_neighbor(SIDE_TOP), large.done_button)
	assert_eq(GameSettings.load_from(settings_path).text_size, Letra.Size.LARGE)
	large.letters_button.pressed.emit()
	await _frames(3)
	var back: NamePrompt = (shell.screen as TitleScreen).name_prompt
	assert_null(back.theme)
	assert_eq([back.field.text, back.letters_button.text], ["Yuni", NamePrompt.LARGER])
	assert_eq(GameSettings.load_from(settings_path).text_size, Letra.Size.NORMAL)
	back.give()
	assert_eq(shell.settings.player_name, "Yuni")


func test_the_first_window_in_english_and_the_line_under_it_is_kept() -> void:
	var shell := _shell(Letra.Size.NORMAL, false, "en")
	var title := shell.screen as TitleScreen
	title.show_error(TitleScreen.CRASHED)
	assert_ne(title.name_prompt.letters_button.tr(NamePrompt.LARGER), NamePrompt.LARGER, "translated")
	title.name_prompt.letters_button.pressed.emit()
	await _frames(3)
	var large := shell.screen as TitleScreen
	await _is_read(large.name_prompt, "the first window, en")
	assert_eq(large.status.text, TitleScreen.CRASHED, "nobody has read it yet")


# --- the map ---------------------------------------------------------------------------------------------

func test_the_map_shows_the_whole_island_with_its_names() -> void:
	var shell := _shell()
	shell.start_solo()
	await _frames(4)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_map()
	var page := menu.view as MapPage
	var map := page.find_children("*", "FingerMap", true, false)[0] as FingerMap
	var data := IslandSource.resolve(&"reef_traps", 5, 7)["layout"] as IslandLayoutData
	page.keeper.use(IslandLayout.build(data), data)
	page.keeper.chart()
	for language: String in ["es", "en"]:
		page.session = null
		page.locale = language
		page.follow()
		await _is_read(page, "the map, %s" % language)
		assert_eq(map.cell_px(), map.whole_px(), "nothing to drag")
		assert_true(map.nearer == null and map.farther == null)
	assert_gt(map.names.get_child_count(), 0)
	var named := map.names.get_child(0) as Button
	named.grab_focus()
	await _press(&"ui_accept")
	assert_eq(map.lit, named.name, "a name rings its marks, with the keys too")
	assert_false(map.rings().is_empty())


func test_the_libreta_has_the_large_words() -> void:
	var shell := _shell()
	shell.start_solo()
	await _frames(4)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_libreta()
	var page := menu.view as LibretaPage
	await _frames(3)
	assert_eq(FingerChecks.slips(page), PackedStringArray())
	assert_true(page.back_button.has_focus())
	page.session = null
	var notes := Apuntes.new()
	for id: StringName in [&"land_crab", &"reef_shark", &"soldier"]:
		notes.observe([id] as Array[StringName], notes.table.watch_s)
	page.apuntes = notes
	for language: String in ["es", "en"]:
		for island: int in range(1, Journey.island_count() + 1):
			var book := Libreta.open(island, 0)
			var path: Dictionary = {}
			for stop: int in range(1, island + 1):
				if stop > 1:
					book.write_arrival(stop, stop, {})
				path[stop] = Journey.offers(stop, island)[0]
			book.see_ahead(Journey.island_count())
			page.show_state(book, island, -1.0, language, path)
			await _is_read(page, "on island %d, %s" % [island, language])
	# The notes are walked to with the arrows, and one press puts one away.
	var note: Button = page.apunte_buttons()[0]
	assert_gte(note.size.y, FingerMenus.ROW)
	page.back_button.grab_focus()
	await _press(&"ui_right")
	assert_true(note.has_focus())
	var used: int = notes.in_use.size()
	await _press(&"ui_accept")
	assert_eq(notes.in_use.size(), used - 1)

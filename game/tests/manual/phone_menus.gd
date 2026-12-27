extends "res://tests/manual/phone_tour.gd"
## a-la-medida-del-dedo: every menu of the phone's version, opened one after another, measured
## (FingerChecks) and with a picture of each:
##   xvfb-run -a -s "-screen 0 2400x1080x24" godot --path game --rendering-driver opengl3 \
##     --resolution 2400x1080 res://tests/manual/phone_menus.tscn -- --out=<folder> [--lang=en] [--only=recuerdos|summary|report|settings|front|houses|map|libreta]


# A picture of what is on, and what a finger cannot use in it.
func look(called: String, screen: Control) -> void:
	await wait(0.2)
	await shot(called)
	await measure(called, screen)


func measure(called: String, screen: Control) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var slips: PackedStringArray = FingerChecks.slips(screen)
	check(slips.is_empty(), "%s %s" % [called, "" if slips.is_empty() else "\n    " + "\n    ".join(slips)])
	# The libreta's last leaves have no button: any press turns them.
	check(screen is LibretaEnding or screen.get_viewport().gui_get_focus_owner() != null, "%s: a gamepad has where to start" % called)


func tour() -> void:
	# A computer's screen counts as one a finger drags only with this.
	Input.emulate_touch_from_mouse = true
	var shell: GameShell = frame.shell
	if "--only=summary" in OS.get_cmdline_user_args():
		(shell.screen as TitleScreen).name_prompt.skip()
		await _summary(shell)
		return
	for page: Array in [["--only=recuerdos", _recuerdos], ["--only=report", _report], ["--only=settings", _settings], ["--only=front", _front], ["--only=houses", _houses]]:
		if page[0] in OS.get_cmdline_user_args():
			(shell.screen as TitleScreen).name_prompt.skip()
			await (page[1] as Callable).call(shell)
			return
	for page: Array in [["--only=map", _map], ["--only=libreta", _libreta]]:
		if page[0] in OS.get_cmdline_user_args():
			(shell.screen as TitleScreen).name_prompt.skip()
			(shell.screen as TitleScreen).solo_requested.emit()
			await wait(4.0)
			await (page[1] as Callable).call(shell.hud.pause_menu)
			return
	var title := shell.screen as TitleScreen
	await look("name", title.name_prompt)
	title.name_prompt.skip()
	await _oficios(title)
	await _recuerdos(shell)
	title = shell.screen as TitleScreen
	# Runs only made up: the title is not to look for them.
	title.look_again = Callable()
	title.offer_run(3, 12)
	title.ask_solo()
	await look("question", title._question)
	title._close_question(&"Solo")
	title.offer_group_run(4, 23, ["Yusimí", "Maikel", "Dayana"])
	title.ask_host()
	await look("question_of_three", title._question)
	title._close_question(&"Host")
	title.host_requested.emit()
	await _lobby(shell)
	shell.back_to_title()
	await wait(0.5)
	await _summary(shell)
	await _report(shell)


# Ajustes and what it opens, from the title and in a run; then Unirse, the credits and the lost connection.
func _settings(shell: GameShell) -> void:
	shell.show_settings()
	await _settings_over(shell.screen as SettingsScreen, "settings")
	shell.show_join()
	var join := shell.screen as JoinScreen
	await look("join", join)
	join.address_field.text = "esto no es una dirección"
	await tap_button(join.connect_button)
	await look("join_wrong", join)
	shell.show_credits()
	var credits := shell.screen as CreditsScreen
	await look("credits", credits)
	(credits.get_node(^"%Scroll") as ScrollContainer).scroll_vertical = 100000
	await look("credits_end", credits)
	await tap_button(credits.find_child("Licences", true, false) as Button)
	var licences := credits.find_children("*", "LicencesPage", true, false)[0] as LicencesPage
	await look("licences", licences)
	await tap_button(licences.rows()[2])
	await look("licences_long", licences)
	# As a gamepad has it: the text is what up and down move.
	(licences.text.get_parent() as ScrollContainer).grab_focus()
	await look("licences_held", licences)
	licences.closed.emit()
	await tap_button(credits.find_child("YourData", true, false) as Button)
	await look("your_data", credits.find_children("*", "LicencesPage", true, false).back() as LicencesPage)
	var lost := GameShell.HOST_LOST_SCENE.instantiate() as HostLostScreen
	shell.add_child(lost)
	lost.offer_return()
	await look("host_lost", lost.get_node(^"%Frame") as Control)
	lost.free()
	shell.show_controls()
	await look("controls", shell.screen)
	shell.start_solo()
	await wait(3.0)
	frame.go_back()
	await wait(0.3)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open_settings()
	await _settings_over(menu.view as SettingsScreen, "settings_run")
	menu.open_controls()
	await look("controls_run", menu.view)


func _settings_over(screen: SettingsScreen, called: String) -> void:
	await look(called, screen)
	screen.open_sound()
	await look(called + "_sound", screen.sound_screen)
	screen._on_sound_closed()
	screen.open_comfort()
	await look(called + "_comfort", screen.comfort_screen)
	screen._on_comfort_closed()


# What the game opens on: the title as a new player and an old one sees it, the lobby and the pause menu.
func _front(shell: GameShell) -> void:
	var title := shell.screen as TitleScreen
	await look("title", title)
	var perfil := Perfil.new("user://phone_menus_perfil.cfg")
	perfil.runs = 3
	title.show_goal(perfil)
	title.offer_run(3, 12)
	title.show_error(TitleScreen.CRASHED)
	await look("title_old", title)
	shell.start_host()
	var lobby := shell.screen as LobbyScreen
	await look("lobby", lobby)
	lobby.show_roster({1: "Yusimí", 2: "Maikel", 3: "Dayana", 4: "Primo Esquina"} as Dictionary[int, String])
	await look("lobby_full", lobby)
	lobby.show_line("El viaje del grupo: isla 6, día 123.")
	lobby.set_addresses(["192.168.100.123", "10.0.0.17", "172.16.254.113"], 47777)
	await look("lobby_everything", lobby)
	lobby.show_roster({1: "Yusimí", 2: "Maikel Wilfredo", 3: "Dayana", 4: "Primo Esquina"} as Dictionary[int, String], 1, {} as Dictionary[int, Array], {2: true, 3: true, 4: true} as Dictionary[int, bool])
	await look("lobby_reading", lobby)
	shell.back_to_title()
	shell.start_solo()
	await wait(3.0)
	frame.go_back()
	await look("pause", shell.hud.pause_menu.get_node(^"Frame") as Control)


# Two houses (toc-toc): the invitation of the host's lobby, and the window of a friend whom it did not let in.
func _houses(shell: GameShell) -> void:
	var hand_over: Callable = PhoneNet.hand_over
	PhoneNet.hand_over = func(_text: String) -> bool: return true
	shell.start_host()
	await wait(0.5)
	var lobby := shell.screen as LobbyScreen
	lobby.ask_invite()
	var invite: InviteScreen = lobby.invite_screen
	invite.field.text = ""
	await look("invite", invite)
	invite._router.state = RouterPort.State.REFUSED
	invite._show_router()
	await look("invite_refused", invite)
	invite.field.text = "203.0.113.5"
	await tap_button(invite.copy_button)
	await look("invite_sent", invite)
	var note: HouseNote = HouseNote.of(HouseNote.Kind.KNOCKS, "203.0.113.77", PackedStringArray(), 23456)
	invite.clipboard = func() -> String: return NetPeers.knock(note.word())
	await tap_button(invite.knock_button)
	await look("invite_calling", invite)
	invite._router.state = RouterPort.State.CLOSED
	shell.back_to_title()
	shell.show_join()
	var join := shell.screen as JoinScreen
	join.address_field.text = "203.0.113.5"
	join.show_failed(NetManager.failure_text(NetFailure.Reason.NO_ANSWER_OUTSIDE, [7777]), NetFailure.Reason.NO_ANSWER_OUTSIDE)
	await look("join_outside", join)
	await tap_button(join.knock_button)
	var knock: TocTocScreen = join.knock_screen
	await look("knock", knock)
	var networks: Callable = knock._router.networks
	knock._router.networks = func() -> PackedStringArray: return PackedStringArray()
	knock.look_again()
	await look("knock_data", knock)
	knock._router.networks = networks
	knock.look_again()
	knock.field.text = "198.51.100.7"
	await tap_button(knock.copy_button)
	await look("knock_sent", knock)
	frame.go_back()
	await look("knock_leaving", knock)
	knock.show_failed(NetManager.failure_text(NetFailure.Reason.NOBODY_CALLED))
	await look("knock_nobody", knock)
	PhoneNet.hand_over = hand_over


# "Contar un fallo" from the title, and in a run.
func _report(shell: GameShell) -> void:
	var hand_over: Callable = PhoneNet.hand_over
	PhoneNet.hand_over = func(_text: String) -> bool: return true
	shell.show_settings()
	await wait(0.3)
	await _report_over(shell.screen as SettingsScreen, "report")
	shell.start_solo()
	await wait(3.0)
	frame.go_back()
	await wait(0.3)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open_settings()
	await wait(0.3)
	await _report_over(menu.view as SettingsScreen, "report_run")
	# Godot breaks as it closes on a lambda of this script that a static variable still holds.
	PhoneNet.hand_over = hand_over
	shell.back_to_title()


func _report_over(settings: SettingsScreen, called: String) -> void:
	settings.open_report()
	var screen: ReportScreen = settings.report_screen
	await look(called, screen)
	screen.scroll.scroll_vertical = 100000
	await look(called + "_end", screen)
	await tap_button(screen.copy_button)
	await look(called + "_sent", screen)
	await tap_button(screen.back_button)
	check(settings.report_screen == null, "%s: back to Ajustes" % called)


func _oficios(title: TitleScreen) -> void:
	title.ask_oficio()
	var screen: OficioScreen = title.oficio_screen
	for button: Button in screen.buttons():
		button.grab_focus()
		await look("oficio_%d" % button.get_index(), screen)
	screen.close()


func _lobby(shell: GameShell) -> void:
	await wait(0.5)
	var lobby := shell.screen as LobbyScreen
	check(lobby != null, "the lobby opens")
	if lobby == null:
		return
	lobby.ask_pinta()
	await look("pinta", lobby.pinta_screen)
	lobby.pinta_screen.step(2, 1)
	await look("pinta_own", lobby.pinta_screen)
	lobby.pinta_screen.close()
	lobby.ask_invite()
	await look("invite", lobby.invite_screen)
	lobby.invite_screen.give()
	await look("invite_blank", lobby.invite_screen)
	# What the router says, longest first, with the steps by hand under it when it is no help.
	for state: RouterPort.State in [RouterPort.State.NO_ROUTER, RouterPort.State.SHARED, RouterPort.State.OPEN]:
		lobby.invite_screen._router.state = state
		lobby.invite_screen._show_router()
		await look("invite_router_%d" % state, lobby.invite_screen)
	lobby.invite_screen._router.state = RouterPort.State.CLOSED
	lobby.invite_screen.back_requested.emit()
	lobby.ask_close()
	await look("close_lobby", lobby.confirm)
	lobby.confirm.confirmed.emit()
	await wait(0.5)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait(3.0)
	var menu: PauseMenu = shell.hud.pause_menu
	frame.go_back()
	await wait(0.3)
	for button: Button in [menu.leave_button, menu.abandon_button]:
		button.pressed.emit()
		await wait(0.1)
		for box: Node in menu.find_children("*", "ConfirmBox", true, false):
			await look("run_" + String(button.name).to_lower(), box as Control)
			(box as ConfirmBox).cancelled.emit()
	await _map(menu)
	await _libreta(menu)
	shell.back_to_title()
	await wait(0.5)


# A run just begun, and one on its fourth island with something under every heading; then at sea.
func _libreta(menu: PauseMenu) -> void:
	if not menu.visible:
		frame.go_back()
		await wait(0.3)
	menu.open_libreta()
	var page := menu.view as LibretaPage
	await look("libreta_new", page)
	var book := LibretaKeeper.of(menu.session).book()
	for island: int in [2, 3, 4]:
		book.write_arrival(island, island, {})
	page.session = null
	var notes := page.apuntes if page.apuntes != null else Apuntes.new()
	for id: StringName in [&"land_crab", &"reef_shark", &"soldier"]:
		notes.observe([id] as Array[StringName], notes.table.watch_s)
	page.apuntes = notes
	var album := Perfil.new("user://phone_menus_perfil.cfg")
	for id: StringName in [&"land_crab", &"reef_shark", &"morena", &"hutia", &"pelican"]:
		album.keep_seen(id)
	page.album = album
	page.way_out = PackedStringArray(["La balsa: 0/6 Madera de la costa, 0/2 Cámara, 0/3 Soga."])
	page.make_here = PackedStringArray(["· Fogatica: 0/2 Madera de la costa, 0/1 Yesca."])
	book.seen_to = 6
	var path: Dictionary = {}
	for stop: int in range(1, 5):
		path[stop] = Journey.offers(stop, book.run_seed)[0]
	page.show_state(book, 4, -1.0, page.locale, path)
	await look("libreta", page)
	page.scroll.scroll_vertical = 500
	await look("libreta_further", page)
	page.scroll.ensure_control_visible(page.apunte_buttons()[0])
	await look("libreta_notes", page)
	await tap_button(page.apunte_buttons()[1])
	await look("libreta_note_in_use", page)
	page.scroll.scroll_vertical = 100000
	await look("libreta_end", page)
	page.show_state(book, 4, 0.4, page.locale, path)
	await look("libreta_sea", page)
	page.back_requested.emit()


# The first island as a walk has shown it and whole, then a wide one: seen whole, near, and with marks lit.
func _map(menu: PauseMenu) -> void:
	if not menu.visible:
		frame.go_back()
		await wait(0.3)
	menu.open_map()
	var page := menu.view as MapPage
	await look("map", page)
	page.keeper.chart()
	await look("map_charted", page)
	for island: int in [3, 5]:
		var chain: StringName = Journey.offers(island, 5)[0]
		var wide: Dictionary = IslandSource.resolve(chain, island, 5)
		page.keeper.use(IslandLayout.build(wide["layout"]), wide["layout"])
		page.keeper.chart()
		await look("map_%d_%s" % [island, chain], page)
	var map := page.find_children("*", "FingerMap", true, false)[0] as FingerMap
	for button: Button in map.names.get_children():
		button.pressed.emit()
		button.button_pressed = true
		await look("map_lit_" + String(button.name), page)
	for turn: int in 2:
		map.nearer.pressed.emit()
	await look("map_near", page)
	var from: Vector2 = on_picture(map.get_global_rect().get_center())
	touch(0, from, true)
	touch(1, from + Vector2(60.0, 0.0) * frame.fit.scale, true)
	for turn: int in 10:
		slide(1, from + Vector2(60.0 + turn * 8.0, 0.0) * frame.fit.scale)
		await get_tree().process_frame
	touch(1, from + Vector2(140.0, 0.0) * frame.fit.scale, false)
	touch(0, from, false)
	await look("map_pinched", page)
	page.back_requested.emit()


# The fullest summary, a short one, and what opens over it.
func _summary(shell: GameShell) -> void:
	var landing := preload("res://scenes/shell/summary_screen.tscn").instantiate() as SummaryScreen
	shell.screen.add_child(landing)
	landing.show_summary(FullSummary.landed(), "Otra vez")
	for page: int in 40:
		if landing.ending == null:
			break
		await wait(LibretaEnding.ACCEPT_DELAY_S + 0.1 if page == 0 else 0.2)
		if page % 3 == 0:
			await look("ending_%d" % page, landing.ending)
		landing.ending.skip()
	landing.free()
	for full: bool in [true, false]:
		var screen := preload("res://scenes/shell/summary_screen.tscn").instantiate() as SummaryScreen
		shell.screen.add_child(screen)
		if full:
			screen.perfil = Perfil.load_from(Perfil.path_beside(frame.settings_path))
			screen.settings = shell.settings
		screen.show_summary(FullSummary.make(full, 4 if full else 2), "Otra vez" if full else "")
		if not full:
			screen.show_waiting_for_host()
		await wait(3.0)
		var called: String = "summary" if full else "summary_guest"
		await look(called, screen)
		screen.scroll.scroll_vertical = 220
		await look(called + "_further", screen)
		screen.scroll.scroll_vertical = 100000
		await look(called + "_end", screen)
		if full:
			screen.show_boat_ready()
			await look("summary_boat", screen)
		screen.free()


# A new player's page, and one of somebody who has played for long.
func _recuerdos(shell: GameShell) -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(frame.settings_path))
	for old: bool in [false, true]:
		if old:
			_long_played(perfil)
		var screen := preload("res://scenes/shell/recuerdos_screen.tscn").instantiate() as RecuerdosScreen
		shell.screen.add_child(screen)
		screen.show_profile(perfil)
		var called: String = "recuerdos_old" if old else "recuerdos_new"
		await look(called, screen)
		for id: StringName in screen.ids:
			screen.describe(id)
			await measure("%s %s" % [called, id], screen)
		screen.boost_buttons()[-1].grab_focus()
		await look(called + "_boosts", screen)
		if old:
			await _drag(screen)
		screen.turn_page(true)
		await look(called + "_finales", screen)
		for id: StringName in screen.ending_ids:
			screen.describe_ending(id)
			await measure("%s %s" % [called, id], screen)
		screen.show_side(RecuerdosScreen.PageSide.SEEN)
		await look(called + "_seen", screen)
		for sight: Sight in screen.seen_page.sights:
			screen.seen_page.describe(sight)
			await measure("%s %s" % [called, sight.name], screen)
		screen.seen_page.buttons()[-1].grab_focus()
		await look(called + "_seen_person", screen)
		screen.free()


# A finger that starts on a button drags the list and presses nothing; one that stays presses.
func _drag(screen: RecuerdosScreen) -> void:
	screen.buttons()[0].grab_focus()
	await wait(0.2)
	var list := screen.buttons()[0].get_parent().get_parent().get_parent() as ScrollContainer
	var from: int = list.scroll_vertical
	var at: Vector2 = on_picture(screen.buttons()[4].get_global_rect().get_center())
	touch(0, at, true)
	for step: int in 12:
		slide(0, at - Vector2(0.0, 10.0 * (step + 1) * frame.fit.scale))
		await get_tree().process_frame
	touch(0, at - Vector2(0.0, 120.0 * frame.fit.scale), false)
	await wait(0.2)
	check(list.scroll_vertical > from + 90, "a finger drags the list (%d to %d)" % [from, list.scroll_vertical])
	check(screen.perfil.chosen().is_empty(), "and chooses nothing on its way")
	await shot("recuerdos_dragged")
	await wait(1.0)
	for button: Button in screen.buttons():
		if FingerChecks.seen(button).size.y >= button.size.y:
			await tap_button(button)
			break
	check(screen.perfil.chosen().size() == 1, "a tap chooses one")


func _long_played(perfil: Perfil) -> void:
	perfil.runs = 23
	perfil.landings = 4
	perfil.best_mile = 90
	perfil.puntos = 7
	perfil.experiencia_level = 5
	for keepsake: KeepsakeData in Recuerdos.all():
		perfil.keepsakes.append(String(keepsake.id))
	for id: StringName in Finales.ids().slice(0, 4):
		perfil.endings.append(String(id))
	for sight: Sight in LoVisto.isles() + LoVisto.ways() + LoVisto.people(perfil):
		perfil.add_count(sight.keys[0])
	perfil.run_log.assign([
		{"number": 23, "landed": true, "days": 14, "islands": 6, "end": "", "ending": String(Finales.ids()[0])},
		{"number": 22, "landed": false, "days": 9, "islands": 4, "end": "Se lo llevó la corriente", "ending": ""},
		{"number": 21, "landed": false, "days": 2, "islands": 1, "end": "Sed", "ending": ""},
		{"number": 20, "landed": true, "days": 1, "islands": 6, "end": "", "ending": ""},
	])

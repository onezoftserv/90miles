extends Node
## Manual captures of the menus for run-menu and menu-clarity (their tasks' capture steps), run
## windowed, because headless draws nothing:
##   godot --path game res://tests/manual/capture_menus.tscn -- --out=<dir> [--only=<a,b>] [--locale=en] [--large]
## <dir> defaults to the repository's docs/menu-clarity/after/. The game shell starts at 1x
## (640x360) with its own settings file in user://; each shot is the whole 640x360 picture enlarged
## ×2 with nearest filtering. The machine's LAN addresses are replaced by an example so the
## pictures can be shared. Shots (names are stable across runs, so before/after pairs line up):
##   menu_name_prompt (a first launch), menu_title, menu_settings, menu_controls, menu_keys, menu_keys_waiting, menu_credits,
##   menu_join, menu_join_failed, menu_lobby_host, menu_pause_solo, menu_run_settings,
##   menu_run_controls, menu_run_abandon, menu_summary_death, menu_pause_coop (a host alone in a
##   run), menu_host_lost; menu-clarity adds menu_title_error, menu_lobby_rematch (a staged
##   two-player roster), menu_lobby_full (four, each in their own look), menu_lobby_confirm and menu_summary_arrival (a staged raft survivor).
## a-la-entrada adds menu_title_run (a run waits), menu_oficio, menu_comfort and menu_sound.
## toc-toc adds menu_toc_toc, menu_toc_toc_waiting, menu_invite_calling and menu_invite_windows (Windows shutting the game out, staged).
## desde-que-abre adds boot_splash, only when --only names it: the title without its words and buttons, 640x360,
## which is the picture the program opens on. After a change to the title's picture, run it with
## --out=<game/assets/art/ui> and check the folder with tools/art/check.py.
## The solo run is started through the shell; its player is killed with a thirst hit by a hook. The
## host-lost screen is shown by calling the shell's handler, as a client's session would.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const BASE: Vector2i = Vector2i(640, 360)
const SCALE: int = 2
const EXAMPLE_ADDRESS: String = "192.168.1.70"
const WATCHDOG_S: float = 300.0
const RUN_WAIT_S: float = 15.0

var out_dir: String = ""
var only: PackedStringArray = []
var shell: GameShell


func _ready() -> void:
	out_dir = ProjectSettings.globalize_path("res://").path_join("../docs/menu-clarity/after").simplify_path()
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=").split(",", false)
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_tree().create_timer(WATCHDOG_S).timeout.connect(func() -> void:
		push_error("capture_menus: the watchdog fired")
		get_tree().quit(2))
	var settings_path: String = "user://capture_menus.cfg"
	var config := ConfigFile.new()
	# A first launch: the default name, never asked (run-menu "First-launch name").
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 1)
	config.set_value("display", "pixel_filter", 0)
	config.set_value("text", "language", "en" if OS.get_cmdline_user_args().has("--locale=en") else "es")
	config.set_value("text", "size", Letra.Size.LARGE if OS.get_cmdline_user_args().has("--large") else Letra.Size.NORMAL)
	config.save(settings_path)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	await _frames(20)
	await _menus()
	await _run()
	if shell.flow == GameShell.Flow.RUN or shell.session != null:
		shell.back_to_title()
	await _frames(2)
	print("capture_menus: done, pictures in %s" % out_dir)
	get_tree().quit()


func _menus() -> void:
	var title := shell.screen as TitleScreen
	if title != null and title.name_prompt != null:
		title.name_prompt.field.text = "Yuni"
		title.name_prompt.field.caret_column = 4
		await _frames(4)
		await _shot("menu_name_prompt")
		var letters: PadKeyboard = PadKeyboard.open(title.name_prompt.field, PadKeyboard.Kind.NAME, Habla.t("¿Cómo te llamas?"))
		await _frames(4)
		await _shot("menu_letters_name")
		letters.queue_free()
		title.name_prompt.give()
		await _frames(4)
	await _shot("menu_title")
	if only.has("boot_splash"):
		await _splash(shell.screen as TitleScreen)
	if _wanted("menu_title_error") and (shell.screen as TitleScreen).has_method("show_error"):
		(shell.screen as TitleScreen).call("show_error", "No se pudo abrir el puerto 7777.")
		await _frames(4)
		await _shot("menu_title_error")
	if _wanted("menu_title_run"):
		var keepsake: KeepsakeData = Recuerdos.all()[2]
		(shell.screen as TitleScreen).say_goal(Habla.t(Recuerdos.CLOSEST) % [Habla.field(keepsake, "name"), Habla.field(keepsake, "unlock_hint")])
		(shell.screen as TitleScreen).offer_run(3, 5)
		await _frames(4)
		await _shot("menu_title_run")
	if _wanted("menu_oficio"):
		# An install that landed as a Pescador, for the flags and the line that counts them.
		var perfil := Perfil.load_from(Perfil.path_beside(shell.settings.path))
		perfil.runs = 5
		perfil.landings = 2
		perfil.add_count(Perfil.LANDED_AS_COUNT % "pescador", 2)
		perfil.save()
		(shell.screen as TitleScreen).ask_oficio()
		await _frames(6)
		await _shot("menu_oficio")
		# cada-oficio-su-lugar: every oficio by itself.
		var oficios: OficioScreen = (shell.screen as TitleScreen).oficio_screen
		for at: int in oficios.ids.size():
			oficios.buttons()[at].grab_focus()
			await _frames(4)
			await _shot("menu_oficio_%s" % oficios.ids[at])
		DirAccess.remove_absolute(Perfil.path_beside(shell.settings.path))
		shell.show_title()
		await _frames(4)
	shell.show_settings()
	await _frames(10)
	await _shot("menu_settings")
	if _wanted("menu_pinta") and shell.screen is SettingsScreen:
		var picker_over := shell.screen as SettingsScreen
		picker_over.open_pinta()
		await _frames(6)
		await _shot("menu_pinta")
		picker_over.pinta_screen.step(2, 1)
		await _frames(4)
		await _shot("menu_pinta_own")
		picker_over.pinta_screen.use_slot_look()
		picker_over.pinta_screen.close()
		await _frames(4)
	var settings := shell.screen as SettingsScreen
	if settings != null:
		for window: String in ["comfort", "sound", "report"]:
			settings.call("open_%s" % window)
			await _frames(6)
			await _shot("menu_%s" % window)
			settings.call("_on_%s_closed" % window)
			await _frames(4)
	if shell.has_method("show_controls"):
		shell.call("show_controls")
		await _frames(10)
		await _shot("menu_controls")
		var card := shell.screen as ControlsCard
		if card != null:
			card.open_keys()
			await _frames(6)
			await _shot("menu_keys")
			card.keys_screen.wait_for(&"move_down", true)
			await _frames(4)
			await _shot("menu_keys_waiting")
	shell.show_credits()
	await _frames(10)
	await _shot("menu_credits")
	shell.show_title()
	await _frames(4)
	shell.show_join()
	await _frames(10)
	await _shot("menu_join")
	var join := shell.screen as JoinScreen
	if join != null:
		join.address_field.text = EXAMPLE_ADDRESS
		var letters: PadKeyboard = PadKeyboard.open(join.address_field, PadKeyboard.Kind.ADDRESS, Habla.t("Unirse"))
		await _frames(4)
		await _shot("menu_letters_address")
		letters.queue_free()
		join.address_field.text = EXAMPLE_ADDRESS + ":7777"
		join.show_failed()
		await _frames(6)
		await _shot("menu_join_failed")
		join.show_failed(NetManager.failure_text(NetFailure.Reason.NO_ANSWER_OUTSIDE, [7777]), NetFailure.Reason.NO_ANSWER_OUTSIDE)
		await _frames(6)
		await _shot("menu_join_outside")
		join.address_field.text = "203.0.113.5"
		join.ask_knock()
		await _frames(4)
		await _shot("menu_toc_toc")
		join.knock_screen.copy = func(_text: String) -> void: pass
		join.knock_screen.field.text = "198.51.100.7"
		join.knock_screen.give()
		await _frames(4)
		await _shot("menu_toc_toc_waiting")
		join._on_knock_closed()
	shell.back_to_title()
	await _frames(4)
	shell.port = 0
	shell.start_host()
	await _frames(20)
	var lobby := shell.screen as LobbyScreen
	if lobby != null:
		if not lobby.addresses.text.is_empty():
			lobby.set_addresses(PackedStringArray([EXAMPLE_ADDRESS, "172.17.0.1"]))
		await _frames(4)
		await _shot("menu_lobby_host")
		lobby.ask_invite()
		await _frames(4)
		await _shot("menu_invite")
		lobby.invite_screen.field.text = "192.168.1.70"
		lobby.invite_screen.give()
		await _frames(4)
		await _shot("menu_invite_wrong")
		lobby.invite_screen.copy = func(_text: String) -> void: pass
		lobby.invite_screen.field.text = "203.0.113.5"
		lobby.invite_screen.give()
		await _frames(4)
		await _shot("menu_invite_copied")
		NetManager.backend.host_calls().send = func(_address: String, _port: int, _bytes: PackedByteArray) -> void: pass
		lobby.invite_screen.clipboard = func() -> String:
			return NetPeers.knock(HouseNote.of(HouseNote.Kind.KNOCKS, "198.51.100.7", PackedStringArray(), 21345).word())
		lobby.invite_screen.take_knock()
		await _frames(4)
		await _shot("menu_invite_calling")
		lobby.invite_screen.clipboard = func() -> String: return HouseNote.of(HouseNote.Kind.KNOCKS, "198.51.100.7", [], 21345).word()
		lobby.invite_screen.take_knock()
		lobby.invite_screen.windows.state = WindowsDoor.State.SHUT
		lobby.invite_screen._show_windows()
		await _frames(4)
		await _shot("menu_invite_windows")
		lobby._on_invite_closed()
		if lobby.has_method("ask_close"):
			lobby.set("rematch", true)
			lobby.show_roster({1: "Yuni", 5: "Papo"} as Dictionary[int, String])
			await _frames(4)
			await _shot("menu_lobby_rematch")
			lobby.show_roster({1: "Yuni", 5: "Papo", 6: "Dayana", 7: "El Flaco de la B"} as Dictionary[int, String], 1,
				{1: [0, ""], 5: [1, "body_man:2:hair_5"], 6: [2, "body_woman:1:hair_3"], 7: [3, ""]} as Dictionary[int, Array])
			await _frames(4)
			await _shot("menu_lobby_full")
			lobby.show_roster({1: "Yuni", 5: "Papo", 6: "Dayana", 7: "El Flaco de la B"} as Dictionary[int, String], 1,
				{1: [0, ""], 5: [1, "body_man:2:hair_5"], 6: [2, "body_woman:1:hair_3"], 7: [3, ""]} as Dictionary[int, Array], {7: true} as Dictionary[int, bool])
			await _frames(4)
			await _shot("menu_lobby_reading")
			lobby.call("ask_close")
			await _frames(4)
			await _shot("menu_lobby_confirm")
	shell.back_to_title()
	await _frames(6)


func _run() -> void:
	if not (_wanted("menu_pause_solo") or _wanted("menu_summary_death")):
		return
	shell.start_solo()
	var deadline: int = Time.get_ticks_msec() + int(RUN_WAIT_S * 1000.0)
	while (shell.flow != GameShell.Flow.RUN or shell.hud == null) and Time.get_ticks_msec() < deadline:
		await _frames(1)
	if shell.flow != GameShell.Flow.RUN:
		push_error("capture_menus: the solo run did not start")
		return
	await _frames(30)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	await _frames(6)
	await _shot("menu_pause_solo")
	if menu.has_method("open_settings"):
		menu.call("open_settings")
		await _frames(6)
		await _shot("menu_run_settings")
		menu.call("open_controls")
		await _frames(6)
		await _shot("menu_run_controls")
		menu.call("ask_abandon")
		await _frames(6)
		await _shot("menu_run_abandon")
	menu.resume()
	await _frames(6)
	var body: PlayerBody = shell.session.body(multiplayer.get_unique_id())
	body.meters.harm(1000.0, &"thirst")
	deadline = Time.get_ticks_msec() + int(RUN_WAIT_S * 1000.0)
	while (shell.flow != GameShell.Flow.SUMMARY or shell.fade.is_busy()) and Time.get_ticks_msec() < deadline:
		await _frames(1)
	await _frames(10)
	await _shot("menu_summary_death")
	var summary := shell.screen as SummaryScreen
	if summary != null and _wanted("menu_summary_arrival"):
		var made := RunSummary.new()
		made.islands_reached = 2
		made.days = 3
		made.length_s = 1260.0
		var arrivals := DeathLines.from_catalog(GameState.content, &"survivor_one_liners")
		made.add_survivor("Yuni", 1, &"raft", 0, arrivals, GameState.content)
		summary.show_summary(made, "Otra vez", 1)
		await _frames(6)
		await _shot("menu_summary_arrival")
		summary.show_waiting_for_host()
		summary.show_boat_ready()
		await _frames(6)
		await _shot("menu_summary_boat")
		made.cut_short()
		summary.show_summary(made, "", 1)
		summary.show_host_left(SummaryScreen.CUT_NOTE)
		await _frames(6)
		await _shot("menu_summary_cut")
	await _host_alone()


func _host_alone() -> void:
	if not (_wanted("menu_pause_coop") or _wanted("menu_host_lost")):
		return
	shell.back_to_title()
	await _frames(4)
	shell.port = 0
	shell.start_host()
	await _frames(10)
	if shell.session == null or not shell.session.begin_run():
		push_error("capture_menus: the host's run did not start")
		return
	var deadline: int = Time.get_ticks_msec() + int(RUN_WAIT_S * 1000.0)
	while (shell.flow != GameShell.Flow.RUN or shell.hud == null) and Time.get_ticks_msec() < deadline:
		await _frames(1)
	await _frames(30)
	shell.hud.pause_menu.open()
	await _frames(6)
	await _shot("menu_pause_coop")
	shell.call("_on_host_lost")
	await _frames(10)
	await _shot("menu_host_lost")


func _splash(title: TitleScreen) -> void:
	var words: Array[CanvasItem] = [title.flavour, title.hint, title.version, title.buttons()[0].get_parent() as CanvasItem]
	for part: CanvasItem in words:
		part.visible = false
	title.raft_frame(0)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.save_png(out_dir.path_join("boot_splash.png"))
	for part: CanvasItem in words:
		part.visible = true


func _wanted(file: String) -> bool:
	return only.is_empty() or only.has(file)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _shot(file: String) -> void:
	print("capture_menus: at %s (flow %s, %d ms)" % [file, GameShell.Flow.keys()[shell.flow], Time.get_ticks_msec()])
	if not _wanted(file):
		return
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	if image.get_size() != BASE:
		image.resize(BASE.x, BASE.y, Image.INTERPOLATE_NEAREST)
	image.resize(BASE.x * SCALE, BASE.y * SCALE, Image.INTERPOLATE_NEAREST)
	var path: String = out_dir.path_join(file + ".png")
	var err: Error = image.save_png(path)
	if err != OK:
		push_error("capture_menus: could not write %s (%d)" % [path, err])
	else:
		print("capture_menus: wrote %s" % path)

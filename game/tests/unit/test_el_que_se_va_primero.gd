extends GutTest
## el-que-se-va-primero with exactly 1 player at this machine: what "Guardar y salir" says of the evening, the
## word that a stop costs nothing, and a title that knows whose computer has the run left as a guest.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TITLE: PackedScene = preload("res://scenes/shell/title_screen.tscn")

var _path: String
var _now_s: float = 1000.0


func before_each() -> void:
	RunSave.enabled = true
	_now_s = 1000.0
	_path = UserTmp.path("test_el_que_se_va_primero.cfg")
	_forget()


func after_each() -> void:
	NetManager.leave()
	get_tree().paused = false
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	PartySave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _open() -> GameShell:
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = _path
	shell.port = 0
	shell.seed_source = func() -> int: return 7
	shell.clock = func() -> float: return _now_s
	add_child_autofree(shell)
	shell.settings.name_asked = true
	shell.settings.save()
	shell.show_title()
	return shell


func _says(shell: GameShell) -> String:
	var menu: PauseMenu = shell.hud.pause_menu
	assert_true(menu.open())
	menu.ask_leave()
	var words: String = (menu.view as ConfirmBox).line.text
	menu.resume()
	return words


func test_leaving_says_how_much_of_the_evening_goes() -> void:
	var shell := _open()
	shell.start_solo()
	assert_string_starts_with(_says(shell), PauseMenu.HERE_NEW)
	_now_s += 22.0 * 60.0 + 5.0
	assert_string_starts_with(_says(shell), "Llevas 22 minutos en esta isla. ")
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(3)
	assert_string_starts_with(_says(shell), PauseMenu.HERE_NEW, "the next island begins again")
	_now_s += 600.0
	shell._leave_for_later()
	assert_true(shell.go_on_solo())
	await wait_process_frames(3)
	assert_string_starts_with(_says(shell), PauseMenu.HERE_NEW, "and so does one gone back to")
	shell._end_run()


func test_a_party_of_one_reads_it_too() -> void:
	var shell := _open()
	shell.start_host()
	assert_true(shell.session.begin_run())
	_now_s += 300.0
	assert_string_starts_with(_says(shell), "Llevan 5 minutos en esta isla. ")
	shell._end_run()


func test_the_word_that_a_stop_costs_nothing() -> void:
	var shell := _open()
	shell.start_solo()
	_now_s += 600.0
	shell._offer_a_stop()
	assert_eq(shell._sat_down_s, 1000.0, "ten minutes are no evening")
	_now_s += GameShell.STOP_AFTER_S
	shell._offer_a_stop()
	assert_eq(shell._sat_down_s, _now_s, "said, and not again for as long")
	shell.hud.notice.clear()
	await wait_seconds(GameShell.STOP_WAITS_S + 0.3)
	assert_true(shell.hud.notice.has_line(GameShell.STOP_HERE))
	shell._end_run()


func test_a_title_that_knows_whose_run_it_is() -> void:
	var perfil := Perfil.new()
	perfil.path = Perfil.path_beside(_path)
	perfil.guest_run = {GuestBook.RUN: 9, GuestBook.ISLAND: 3, GuestBook.HOST: "Yuni", GuestBook.AT: Time.get_unix_time_from_system()}
	assert_true(perfil.save())
	var shell := _open()
	var title := shell.screen as TitleScreen
	title.focus_button(&"Join")
	assert_eq(title.description.text, TitleScreen.GUEST_WAITS % ["Yuni", 3])
	title.ask_host()
	assert_eq(shell.flow, GameShell.Flow.TITLE, "asked first")
	assert_eq(title._question.line.text, TitleScreen.GUEST_LINE % "Yuni")
	assert_true(title._question.cancel_button.has_focus())
	title._question.confirm_button.pressed.emit()
	await wait_process_frames(2)
	assert_eq(shell.flow, GameShell.Flow.LOBBY, "and then as they say")
	shell.back_to_title()
	(shell.screen as TitleScreen).ask_host()
	await wait_process_frames(2)
	assert_eq(shell.flow, GameShell.Flow.LOBBY, "once is enough")


func test_an_old_run_or_none_says_nothing() -> void:
	var now: float = Time.get_unix_time_from_system()
	assert_eq(GuestBook.whose({}), {})
	assert_eq(GuestBook.whose({GuestBook.RUN: 9, GuestBook.ISLAND: 3}), {}, "kept by an older game")
	assert_eq(GuestBook.whose({GuestBook.ISLAND: 3, GuestBook.HOST: "Yuni", GuestBook.AT: now - GuestBook.STALE_S - 1.0}), {})
	var title := TITLE.instantiate() as TitleScreen
	add_child_autofree(title)
	title.focus_button(&"Join")
	assert_eq(title.description.text, TitleScreen.DESCRIPTIONS[2])

extends GutTest
## quien-toca (ui-shell "Lobby", net-platform "Versions meet before the session", "Failure reasons") with
## exactly 1 player at this machine: a host alone reads who knocked and could not come in and, after a
## while with nobody aboard, where Windows keeps its permission; and they can always sail alone.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const WAIT_S: float = 5.0

var settings_path: String = UserTmp.path("test_quien_toca_settings.cfg")
var _shell: GameShell
var _guest: SceneMultiplayer


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = settings_path
	_shell.port = 0
	add_child(_shell)


func after_each() -> void:
	if _guest != null:
		_guest.multiplayer_peer = null
		_guest = null
	_shell._end_run()
	_shell.free()
	NetManager.leave()
	WeatherManager.stop()
	get_tree().paused = false
	Habla.locale = "es"
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _host() -> LobbyScreen:
	(_shell.screen as TitleScreen).host_requested.emit()
	return _shell.screen as LobbyScreen


# Another game knocks at this one and says `hello`.
func _knock(hello: PackedByteArray) -> void:
	_guest = SceneMultiplayer.new()
	_guest.auth_callback = func(_peer_id: int, _data: PackedByteArray) -> void: pass
	_guest.peer_authenticating.connect(func(peer_id: int) -> void: _guest.send_auth(peer_id, hello))
	_guest.multiplayer_peer = NetPeers.create_client("127.0.0.1", NetManager.host_info().port)


func _reads(lobby: LobbyScreen, text: String) -> bool:
	return await wait_until(func() -> bool:
		_guest.poll()
		return lobby.knock.visible and lobby.knock.text == text, WAIT_S)


func test_the_host_reads_that_an_older_copy_knocked() -> void:
	var lobby := _host()
	assert_false(lobby.knock.visible, "nobody has knocked")
	_knock(NetVersion.hello("9.9.850", "otro", []))
	assert_true(await _reads(lobby, NetFailure.KNOCK_VERSION % ["9.9.850", NetVersion.version()]))
	assert_eq(lobby.rows().size(), 1, "and it stays out")


func test_the_same_number_with_another_game_inside_has_its_own_line() -> void:
	var lobby := _host()
	_knock(NetVersion.hello(NetVersion.version(), "otro", []))
	assert_true(await _reads(lobby, NetFailure.KNOCK_BUILD))


func test_a_fifth_friend_is_named_until_somebody_leaves() -> void:
	var lobby := _host()
	lobby.show_roster({1: "Yuni", 2: "Papo", 3: "Dayana", 4: "Kiko"} as Dictionary[int, String])
	NetManager.turned_away.emit(NetFailure.Reason.FULL, "Quinto")
	assert_eq(lobby.knock.text, "Quinto quiso entrar, pero ya son cuatro.")
	lobby.show_roster({1: "Yuni", 2: "Papo", 3: "Dayana", 4: "Kiko"} as Dictionary[int, String])
	assert_true(lobby.knock.visible, "a new look is no news")
	lobby.show_roster({1: "Yuni", 2: "Papo", 3: "Dayana"} as Dictionary[int, String])
	assert_false(lobby.knock.visible)


func test_a_host_alone_for_a_while_reads_where_the_permission_is() -> void:
	var lobby := _host()
	var first: String = lobby.note.text
	lobby._process(LobbyScreen.ALONE_S - 1.0)
	assert_eq(lobby.note.text, first)
	lobby._process(1.1)
	assert_eq(lobby.note.text, LobbyScreen.NOBODY_COMES)
	assert_true(lobby.start_button.visible, "one player can sail as they are")
	lobby.show_roster({1: "Yuni", 2: "Papo"} as Dictionary[int, String])
	assert_eq(lobby.note.text, first, "somebody came in")


func test_with_a_friend_aboard_the_permission_is_no_question() -> void:
	var lobby := _host()
	var first: String = lobby.note.text
	lobby.show_roster({1: "Yuni", 2: "Papo"} as Dictionary[int, String])
	lobby._process(LobbyScreen.ALONE_S * 2.0)
	assert_eq(lobby.note.text, first)


func test_everything_at_once_fits_the_screen() -> void:
	for locale: String in ["es", "en"]:
		Habla.locale = locale
		TranslationServer.set_locale(locale)
		var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
		add_child_autofree(lobby)
		lobby.settings = GameSettings.new()
		lobby.show_roster({1: "Yuni"} as Dictionary[int, String])
		lobby.set_addresses(["192.168.100.200", "10.20.30.40", "172.16.100.200"], 7780)
		lobby.show_line("Sigue el viaje: isla 3, día 5.\nFaltan: Papo, Dayana. Pueden entrar después.")
		lobby._process(LobbyScreen.ALONE_S + 1.0)
		lobby.show_turned_away(NetFailure.Reason.VERSION_DIFFERS, "0.1.850")
		await wait_process_frames(3)
		assert_true(VIEW.encloses(lobby.panel.get_global_rect()), "%s: %s" % [locale, lobby.panel.get_global_rect()])
	TranslationServer.set_locale("es")


func test_a_host_who_left_has_only_not_opened_yet() -> void:
	var there := NetJoinTarget.at_address("127.0.0.1", 7999)
	_shell._was_in = there.label
	_shell._return_to_run(there)
	NetManager._fail_join(NetFailure.Reason.TIMED_OUT)
	assert_eq((_shell.screen as JoinScreen).status.text, JoinScreen.NOT_OPEN_YET)
	_shell._return_to_run(there)
	NetManager._fail_join(NetFailure.Reason.NO_ANSWER_OUTSIDE, [7999])
	assert_eq((_shell.screen as JoinScreen).status.text, "%s %s" % [JoinScreen.NOT_OPEN_YET, JoinScreen.PORT_AGAIN], "the port closed with the game")
	assert_eq(get_viewport().gui_get_focus_owner(), (_shell.screen as JoinScreen).connect_button)
	_shell._return_to_run(there)
	NetManager._fail_join(NetFailure.Reason.HOME_ADDRESS)
	assert_eq((_shell.screen as JoinScreen).status.text, "%s %s" % [JoinScreen.NOT_OPEN_YET, JoinScreen.SAME_NET], "not on the host's network now")
	_shell._return_to_run(there)
	NetManager._fail_join(NetFailure.Reason.VERSION_DIFFERS, ["0.1", "0.2"])
	assert_string_contains((_shell.screen as JoinScreen).status.text, "0.2", "an answer is told as it is")
	_shell._return_to_run(NetJoinTarget.at_address("127.0.0.1", 7998))
	NetManager._fail_join(NetFailure.Reason.TIMED_OUT)
	assert_string_contains((_shell.screen as JoinScreen).status.text, "Nadie respondió", "a door never opened may be shut")


func test_an_address_typed_on_a_spanish_number_pad() -> void:
	for typed: String in ["192,168,1,20:7780", "192.168.1.20;7780", "192,168,1.20;7780"]:
		var read: Dictionary = NetPeers.read_address(typed)
		assert_eq([read["address"], read["port"], read["slip"]], ["192.168.1.20", 7780, NetPeers.Slip.NONE], typed)
	assert_eq(NetPeers.read_address("192,168,1")["slip"], NetPeers.Slip.ADDRESS, "a piece is still a piece")
	assert_eq(NetPeers.read_address("casa,uno")["address"], "casa,uno", "a name is left as typed")

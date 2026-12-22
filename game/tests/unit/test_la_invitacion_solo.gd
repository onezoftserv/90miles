extends GutTest
## la-invitacion (ui-shell "Inviting from another house", "Join screen"; net-platform "Failure reasons")
## with exactly 1 player at this machine: a host alone copies an invitation for the house or for another
## one, a friend pastes it whole, and a join nobody answers says what that address needs. A solo run has
## nobody to invite.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
## Addresses kept for examples (RFC 5737): nobody has them.
const OUTSIDE: String = "203.0.113.5"

var settings_path: String = UserTmp.path("test_la_invitacion_settings.cfg")
var _shell: GameShell
var _copied: Array[String] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_copied.clear()
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = settings_path
	_shell.port = 0
	add_child(_shell)


func after_each() -> void:
	_shell._end_run()
	_shell.free()
	NetManager.leave()
	WeatherManager.stop()
	get_tree().paused = false
	Habla.locale = "es"
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _keep(text: String) -> void:
	_copied.append(text)


func test_the_address_comes_out_of_whatever_was_pasted() -> void:
	for locale: String in ["es", "en"]:
		Habla.locale = locale
		var read: Dictionary = NetPeers.read_address(NetPeers.invitation("%s:7780" % OUTSIDE))
		assert_eq([read["address"], read["port"], read["slip"]], [OUTSIDE, 7780, NetPeers.Slip.NONE], locale)
	assert_eq(NetPeers.find_address("Yuni: ven (versión 0.1.863), es 192.168.1.20."), "192.168.1.20", "a version is no address")
	assert_eq(NetPeers.find_address("[10:42] Yuni: 10.0.0.4:7777\n"), "10.0.0.4:7777", "nor is an hour")
	assert_eq(NetPeers.find_address("300.1.2.3 y 1.2.3"), "")
	assert_eq(NetPeers.read_address("hola qué tal")["slip"], NetPeers.Slip.ADDRESS)
	assert_eq(NetPeers.read_address(" 192.168.1.20:7780 ")["port"], 7780, "typed as before")


func test_which_addresses_only_work_in_a_house() -> void:
	for address: String in ["192.168.1.20", "10.1.2.3", "172.16.0.1", "172.31.9.9", "100.64.0.1", "127.0.0.1", "169.254.1.1"]:
		assert_true(NetPeers.is_home_address(address), address)
	for address: String in [OUTSIDE, "172.32.0.1", "100.128.0.1", "192.169.1.1", "2001:db8::1", "casa.example"]:
		assert_false(NetPeers.is_home_address(address), address)
	assert_true(NetPeers.shares_network("192.168.1.20", ["192.168.1.70"]))
	assert_false(NetPeers.shares_network("192.168.0.20", ["192.168.1.70"]))
	assert_true(NetPeers.shares_network("10.0.3.1", ["10.0.4.1"]))


func test_the_friend_pastes_the_invitation_and_connects() -> void:
	_shell.show_join()
	var join := _shell.screen as JoinScreen
	join.clipboard = func() -> String: return NetPeers.invitation("127.0.0.1:7790")
	join.paste_button.pressed.emit()
	assert_eq(join.address_field.text, "127.0.0.1:7790")
	assert_eq(get_viewport().gui_get_focus_owner(), join.connect_button, "one press more")
	join.address_field.text = NetPeers.invitation(OUTSIDE)
	join.address_field.text_changed.emit(join.address_field.text)
	assert_eq(join.address_field.text, OUTSIDE, "pasted into the field with the keyboard")
	join.clipboard = func() -> String: return "la lista de la bodega"
	join.paste_button.pressed.emit()
	assert_eq(join.status.text, JoinScreen.NOTHING_TO_PASTE)
	assert_eq(join.address_field.text, OUTSIDE, "what was there stays")


func test_a_join_nobody_answers_says_what_that_address_needs() -> void:
	var backend := EnetBackend.new()
	assert_eq(backend.silence_reason(NetJoinTarget.at_address("127.0.0.1", 7777)), NetFailure.Reason.TIMED_OUT)
	assert_eq(backend.silence_reason(NetJoinTarget.at_address("casa", 7777)), NetFailure.Reason.TIMED_OUT)
	var own: PackedStringArray = backend.own_addresses()
	var elsewhere: String = "192.168.%d.9" % (range(1, 200).filter(func(n: int) -> bool: return not NetPeers.shares_network("192.168.%d.9" % n, own))[0])
	assert_eq(backend.silence_reason(NetJoinTarget.at_address(elsewhere, 7777)), NetFailure.Reason.HOME_ADDRESS)
	if not own.is_empty() and NetPeers.is_home_address(own[0]):
		assert_eq(backend.silence_reason(NetJoinTarget.at_address(own[0], 7777)), NetFailure.Reason.TIMED_OUT)
	_shell.show_join()
	var join := _shell.screen as JoinScreen
	join.address_field.text = "%s:7780" % OUTSIDE
	join.connect_button.pressed.emit()
	assert_eq(join.status.text, JoinScreen.CONNECTING)
	NetManager._watch_left_s = 0.01
	assert_true(await wait_until(func() -> bool: return join.status.text != JoinScreen.CONNECTING, 3.0))
	assert_eq(join.status.text, NetManager.failure_text(NetFailure.Reason.NO_ANSWER_OUTSIDE, [7780]))
	assert_string_contains(join.status.text, "UDP 7780")
	assert_false(join.connect_button.disabled)
	assert_false(join.paste_button.disabled)
	await wait_process_frames(2)
	assert_true(VIEW.encloses((join.get_node(^"Panel") as Control).get_global_rect()), "the longest line fits")


func test_a_host_alone_invites_from_another_house() -> void:
	_shell.start_host()
	var lobby := _shell.screen as LobbyScreen
	lobby.set_addresses(PackedStringArray(["192.168.1.70"]), 7780)
	await wait_process_frames(2)
	assert_true(VIEW.encloses(lobby.panel.get_global_rect()), "the lobby fits")
	lobby.invite_button.pressed.emit()
	var invite: InviteScreen = lobby.invite_screen
	invite.copy = _keep
	assert_string_contains(invite.steps.text, "suele ser 192.168.1.1")
	assert_string_contains(invite.steps.text, "UDP 7780 para 192.168.1.70")
	for wrong: Array in [["", InviteScreen.BLANK], ["1.2.3", InviteScreen.WRONG], ["2001:db8::1", InviteScreen.WRONG], ["192.168.1.70", InviteScreen.INSIDE]]:
		invite.field.text = wrong[0]
		invite.copy_button.pressed.emit()
		assert_eq(invite.status.text, wrong[1], wrong[0])
	assert_eq(_copied.size(), 0, "nothing wrong is copied")
	invite.field.text = OUTSIDE
	invite.copy_button.pressed.emit()
	assert_eq(invite.status.text, InviteScreen.COPIED)
	assert_eq(_copied.size(), 1)
	var read: Dictionary = NetPeers.read_address(_copied[0])
	assert_eq([read["address"], read["port"]], [OUTSIDE, 7780], "the port this host opened")
	assert_eq(GameSettings.load_from(settings_path).public_address, OUTSIDE, "kept for next time")
	invite.field.text = OUTSIDE + ":9000"
	invite.give()
	assert_eq(NetPeers.read_address(_copied[1])["port"], 9000, "the port written wins")
	for locale: String in ["es", "en"]:
		Habla.locale = locale
		TranslationServer.set_locale(locale)
		invite.bind(_shell.settings, 65535, "192.168.100.200")
		invite._say(InviteScreen.WRONG, InviteScreen.ERROR_STYLE)
		await wait_process_frames(3)
		assert_true(VIEW.encloses((invite.get_node(^"%Panel") as Control).get_global_rect()), "fits in %s" % locale)
	TranslationServer.set_locale("es")
	var esc := InputEventAction.new()
	esc.action = &"ui_cancel"
	esc.pressed = true
	Input.parse_input_event(esc)
	await wait_process_frames(2)
	assert_null(lobby.invite_screen, "Esc closes the window")
	assert_eq(_shell.flow, GameShell.Flow.LOBBY, "and the lobby stays")
	assert_eq(get_viewport().gui_get_focus_owner(), lobby.invite_button)


func test_a_host_alone_invites_in_the_middle_of_a_run() -> void:
	_shell.start_host()
	assert_true(_shell.session.begin_run())
	assert_true(await wait_until(func() -> bool: return _shell.flow == GameShell.Flow.RUN and _shell.hud != null, 15.0))
	var menu: PauseMenu = _shell.hud.pause_menu
	menu.open()
	assert_true(menu.invite_button.visible)
	await wait_process_frames(2)
	assert_true(VIEW.encloses(menu.frame.get_global_rect()), "the menu fits with one button more")
	menu.invite_button.pressed.emit()
	var invite := menu.view as InviteScreen
	assert_not_null(invite)
	assert_string_contains(invite.steps.text, "UDP %d" % NetManager.host_info().port)
	invite.back_requested.emit()
	assert_null(menu.view)
	assert_true(menu.visible)


func test_a_solo_run_has_nobody_to_invite() -> void:
	_shell.start_solo()
	_shell.hud.pause_menu.open()
	assert_false(_shell.hud.pause_menu.invite_button.visible)

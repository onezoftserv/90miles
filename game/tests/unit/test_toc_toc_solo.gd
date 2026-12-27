extends GutTest
## toc-toc (ui-shell "Toc, toc", "Inviting from another house", "Opening the game to the internet") with exactly
## 1 player at this machine: a host alone pastes a friend's message and the friend comes in, a friend alone sends
## one and waits, both windows say what is what, and a solo run calls nobody. The other end is a bare backend on
## this computer's own network; no router is asked and nothing leaves the machine but what a public address that
## nobody has would get.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const HERE: String = "127.0.0.1"
const OUTSIDE: String = "203.0.113.5"
const HOST_OUTSIDE: String = "198.51.100.7"

var settings_path: String = UserTmp.path("test_toc_toc_settings.cfg")
var _shell: GameShell
var _other: EnetBackend
var _line: MultiplayerPeer
var _copied: Array[String] = []
var _send: Callable


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_copied.clear()
	_send = NetManager.backend.host_calls().send
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = settings_path
	_shell.port = 0
	add_child(_shell)
	_other = EnetBackend.new()


func after_each() -> void:
	if _line != null:
		_line.close()
	_line = null
	_other.leave()
	_other.quit()
	_shell._end_run()
	_shell.free()
	NetManager.leave()
	NetManager.backend.host_calls().send = _send
	NetManager.backend.router_port().finish()
	NetManager.backend.router_port().make_client = func() -> Object: return UPNP.new()
	WeatherManager.stop()
	get_tree().paused = false
	TranslationServer.set_locale("es")
	Habla.locale = "es"
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _keep(text: String) -> void:
	_copied.append(text)


func _poll_other() -> void:
	_other.poll(0.05)
	if _line != null and _line.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED:
		_line.poll()


func _open_invite() -> InviteScreen:
	_shell.start_host()
	var lobby := _shell.screen as LobbyScreen
	lobby.invite_button.pressed.emit()
	return lobby.invite_screen


# The friend's window, after a public address did not answer.
func _open_knock() -> TocTocScreen:
	_shell.show_join()
	var join := _shell.screen as JoinScreen
	assert_false(join.knock_button.visible, "not before anything failed")
	join.address_field.text = "%s:7780" % HOST_OUTSIDE
	join.connect_button.pressed.emit()
	NetManager._watch_left_s = 0.01
	assert_true(await wait_until(func() -> bool: return join.knock_button.visible, 3.0))
	assert_eq(get_viewport().gui_get_focus_owner(), join.knock_button, "one press more")
	join.knock_button.pressed.emit()
	join.knock_screen.copy = _keep
	return join.knock_screen


func test_a_host_alone_pastes_it_and_the_friend_comes_in() -> void:
	var invite: InviteScreen = _open_invite()
	var door: FriendDoor = FriendDoor.open(HouseNote.of(HouseNote.Kind.INVITES, HERE, [], NetManager.host_info().port))
	door.write(OUTSIDE, 0, [])
	var asked := NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_door(door, "casa"))
	_other.join(asked)
	var message: String = "[21:04] Yuni: " + NetPeers.knock(door.note.word())
	for wrong: Array in [["", InviteScreen.NO_KNOCK], ["la lista de la bodega", InviteScreen.NO_KNOCK],
			[NetPeers.invitation(OUTSIDE), InviteScreen.THAT_INVITES], [message.left(-3), InviteScreen.NO_KNOCK],
			[HouseNote.of(HouseNote.Kind.INVITES, OUTSIDE, [], 7780).word(), InviteScreen.THAT_INVITES]]:
		invite.clipboard = func() -> String: return wrong[0]
		invite.knock_button.pressed.emit()
		assert_eq(invite.status.text, wrong[1], wrong[0])
		assert_eq(invite.status.theme_type_variation, InviteScreen.ERROR_STYLE)
	assert_eq(NetManager.backend.host_calls().houses.size(), 0, "nobody was called for that")
	invite.clipboard = func() -> String: return message
	invite.knock_button.pressed.emit()
	assert_eq(invite.status.text, InviteScreen.CALL_LINES[HostCalls.State.CALLING])
	# The friend's house, on this same computer.
	NetManager.backend.host_calls().houses[0].note.four = HERE
	assert_true(await wait_until(func() -> bool:
		_poll_other()
		_line = asked.peer
		return invite.status.text == InviteScreen.CALL_LINES[HostCalls.State.INSIDE], 5.0), "the window says when they are in")
	assert_eq(_line.get_connection_status(), MultiplayerPeer.CONNECTION_CONNECTED)
	# In as far as the game, which may not have them.
	NetManager.turned_away.emit(NetFailure.Reason.VERSION_DIFFERS, "9.9.850")
	assert_eq(invite.status.text, NetFailure.turned_away_line(NetFailure.Reason.VERSION_DIFFERS, "9.9.850"))
	assert_eq(invite.status.theme_type_variation, InviteScreen.ERROR_STYLE)
	NetManager.leave()
	assert_eq(NetManager.backend.host_calls().houses.size(), 0, "over with the game")


func test_the_same_address_is_told_and_called_all_the_same() -> void:
	var invite: InviteScreen = _open_invite()
	invite.bind(null, NetManager.host_info().port, "192.168.1.70")
	invite.field.text = OUTSIDE
	NetManager.backend.host_calls().send = func(_address: String, _port: int, _bytes: PackedByteArray) -> void: pass
	invite.clipboard = func() -> String: return HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 21345).word()
	assert_true(invite.take_knock())
	assert_eq(invite.status.text, InviteScreen.SAME_ADDRESS_HERE % NetPeers.spoken_address("192.168.1.70", NetManager.host_info().port))
	assert_eq(NetManager.backend.host_calls().houses.size(), 1)
	NetManager.backend.host_calls().poll(HostCalls.OFTEN_FOR_S)
	assert_eq(NetManager.backend.host_calls().houses[0].state, HostCalls.State.UNANSWERED)
	assert_string_contains(invite.status.text, "192.168.1.70", "still what is wrong")
	invite.bind(null, NetManager.host_info().port, "")
	invite.field.text = OUTSIDE
	assert_true(invite.take_knock())
	assert_eq(invite.status.text, InviteScreen.SAME_ADDRESS, "a computer that knows no address of its own")


# "Pégalo aquí" was once what the window said, and there was a field right there.
func test_the_message_pasted_into_the_field_is_taken_and_the_address_stays() -> void:
	var invite: InviteScreen = _open_invite()
	NetManager.backend.host_calls().send = func(_address: String, _port: int, _bytes: PackedByteArray) -> void: pass
	invite.field.grab_focus()
	_type_over(invite.field, OUTSIDE)
	assert_eq(invite.field.text, OUTSIDE)
	_type_over(invite.field, OUTSIDE + "[21:04] Yuni: " + NetPeers.knock(HouseNote.of(HouseNote.Kind.KNOCKS, HOST_OUTSIDE, [], 21345).word()))
	assert_eq(invite.field.text, OUTSIDE)
	assert_eq(invite.status.text, InviteScreen.CALL_LINES[HostCalls.State.CALLING])
	assert_eq(NetManager.backend.host_calls().houses.size(), 1)
	_type_over(invite.field, NetPeers.invitation(OUTSIDE))
	assert_eq(NetManager.backend.host_calls().houses.size(), 1, "an invitation calls nobody")


# What a paste over the whole field does.
func _type_over(field: LineEdit, text: String) -> void:
	field.select_all()
	field.delete_text(0, field.text.length())
	field.insert_text_at_caret(text)
	field.text_changed.emit(field.text)


func test_a_friend_who_left_is_called_again_with_the_same_message() -> void:
	var invite: InviteScreen = _open_invite()
	var door: FriendDoor = FriendDoor.open(HouseNote.of(HouseNote.Kind.INVITES, HERE, [], NetManager.host_info().port))
	door.write(OUTSIDE, 0, [])
	var asked := NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_door(door, "casa"))
	_other.join(asked)
	var message: String = NetPeers.knock(door.note.word())
	invite.clipboard = func() -> String: return message
	assert_true(invite.take_knock())
	NetManager.backend.host_calls().houses[0].note.four = HERE
	assert_true(await wait_until(func() -> bool:
		_poll_other()
		_line = asked.peer
		return invite.status.text == InviteScreen.CALL_LINES[HostCalls.State.INSIDE], 5.0), "in")
	assert_true(invite.take_knock())
	assert_eq(invite.status.text, InviteScreen.CALL_LINES[HostCalls.State.INSIDE], "while they are, nobody is called")
	var enet := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	_line.close()
	_line = null
	assert_true(await wait_until(func() -> bool:
		return enet.host.get_peers().all(func(line: ENetPacketPeer) -> bool: return not line.is_active()), 5.0), "gone")
	assert_true(invite.take_knock())
	assert_eq(invite.status.text, InviteScreen.CALL_LINES[HostCalls.State.CALLING])


func test_a_friend_alone_sends_theirs_and_waits_until_the_host_calls() -> void:
	var knock: TocTocScreen = await _open_knock()
	assert_null(knock._door, "looking opens nothing")
	for wrong: Array in [["", InviteScreen.BLANK], ["192.168.1.70", InviteScreen.INSIDE], ["casa.example", InviteScreen.WRONG], ["2001:db8::1", InviteScreen.WRONG]]:
		knock.field.text = wrong[0]
		knock.copy_button.pressed.emit()
		assert_eq(knock.status.text, wrong[1], wrong[0])
	assert_eq(_copied.size(), 0)
	knock.field.text = OUTSIDE
	knock.copy_button.pressed.emit()
	assert_eq(knock.status.text, TocTocScreen.WAITING)
	var note: HouseNote = HouseNote.find(_copied[0])
	assert_eq([note.kind, note.four, note.port], [HouseNote.Kind.KNOCKS, OUTSIDE, knock._door.port])
	assert_eq(knock._door.house.port, 7780, "the host's port as it was written")
	assert_eq(GameSettings.load_from(settings_path).public_address, OUTSIDE, "kept for next time")
	assert_true(NetManager.pending_request() != null)
	assert_gt(NetManager._watch_left_s, 500.0, "the host has minutes to paste it")
	knock.copy_button.pressed.emit()
	assert_eq(_copied[1], _copied[0], "copied again it is the same message")
	assert_eq(get_viewport().gui_get_focus_owner(), knock.copy_button, "a second press does not throw it away")
	# The host, on this same computer: it pastes the message and calls here.
	var hosting := NetRequest.new(NetRequest.Kind.HOST, 0)
	_other.host(hosting, 0)
	_line = hosting.peer
	note.four = HERE
	_other.host_calls().add(note)
	assert_true(await wait_until(func() -> bool:
		_poll_other()
		return _other.host_calls().houses[0].state == HostCalls.State.INSIDE, 5.0), "in")
	assert_eq(_shell._request.target.port, NetPeers.bound_port(_line))
	assert_eq(_shell._request.target.from_port, note.port)


# In by a "Toc, toc", the line drops and the first try comes too soon: "Conectar" goes by the same way for as long as
# the body waits, and after that like anybody's.
func test_the_way_back_outlives_a_try_too_soon() -> void:
	var now: Array[float] = [1000.0]
	_shell.clock = func() -> float: return now[0]
	var way_in := NetJoinTarget.at_address(HOST_OUTSIDE, 7780)
	way_in.from_port = NetHarness.port_of_a_friend()
	_shell._way_in = way_in
	_shell._was_in = way_in.label
	_shell._way_back_until_s = now[0] + CoopSession.DISCONNECT_DOWNED_S
	_shell._return_to_run(way_in)
	NetManager._fail_join(NetFailure.Reason.UNREACHABLE)
	var join := _shell.screen as JoinScreen
	assert_eq(join.status.text, JoinScreen.NOT_BACK_YET)
	assert_eq(get_viewport().gui_get_focus_owner(), join.connect_button)
	join.connect_button.pressed.emit()
	assert_eq(_shell._request.target, way_in, "out of the port the host calls at")
	NetManager._fail_join(NetFailure.Reason.NO_ANSWER_OUTSIDE, [7780])
	assert_eq(join.status.text, JoinScreen.NOT_BACK_YET)
	assert_true(join.knock_button.visible, "and another message is there to be sent")
	now[0] += CoopSession.DISCONNECT_DOWNED_S
	join.connect_button.pressed.emit()
	assert_eq(_shell._request.target.from_port, 0, "nobody waits any more")
	NetManager._fail_join(NetFailure.Reason.NO_ANSWER_OUTSIDE, [7780])
	assert_eq(get_viewport().gui_get_focus_owner(), join.knock_button)


func test_the_hosts_house_is_known_another_evening() -> void:
	_shell.show_join()
	var word: String = HouseNote.of(HouseNote.Kind.INVITES, HOST_OUTSIDE, ["2001:db8::7"], 7780).word()
	var join := _shell.screen as JoinScreen
	join.clipboard = func() -> String: return NetPeers.invitation("%s:7780" % HOST_OUTSIDE, word)
	join.paste_button.pressed.emit()
	join.connect_button.pressed.emit()
	NetManager._fail_join(NetFailure.Reason.NO_ANSWER_OUTSIDE, [7780])
	assert_eq(GameSettings.load_from(settings_path).last_house, word)
	assert_true(FaultReport.names_of(_shell.settings).has(word), "and no report tells it")
	_shell.back_to_title()
	_shell.show_join()
	(_shell.screen as JoinScreen).ask_knock()
	assert_eq((_shell.screen as JoinScreen).knock_screen._host_house.addresses().size(), 2, "the IPv6 with it")


func test_a_friend_gives_up() -> void:
	var knock: TocTocScreen = await _open_knock()
	knock.field.text = OUTSIDE
	knock.copy_button.pressed.emit()
	var door: FriendDoor = knock._door
	assert_true(door.is_open())
	knock.back_button.pressed.emit()
	await wait_process_frames(2)
	assert_false(door.is_open())
	assert_null(NetManager.pending_request())
	var join := _shell.screen as JoinScreen
	assert_null(join.knock_screen)
	assert_true(join.panel.visible)
	assert_eq(join.address_field.text, "%s:7780" % HOST_OUTSIDE, "the join screen is as it was")
	assert_false(_shell._joining)
	join.knock_button.pressed.emit()
	assert_not_null(join.knock_screen, "and it can be tried again")


func test_nobody_called() -> void:
	var knock: TocTocScreen = await _open_knock()
	knock.field.text = OUTSIDE
	knock.copy_button.pressed.emit()
	NetManager._watch_left_s = 0.01
	assert_true(await wait_until(func() -> bool: return knock.status.text != TocTocScreen.WAITING, 3.0))
	assert_eq(knock.status.text, NetManager.failure_text(NetFailure.Reason.NOBODY_CALLED))
	assert_false(knock.copy_button.disabled)
	knock.copy_button.pressed.emit()
	assert_ne(_copied[1], _copied[0], "another try is another message")
	assert_eq(knock.status.text, TocTocScreen.WAITING)


# The friend's own router: told once, on a press, and shut on the way out.
func test_a_friend_asks_their_router() -> void:
	var house: Object = (load("res://tests/unit/test_abrir_por_internet_solo.gd") as GDScript).get_script_constant_map()["HouseRouter"].new()
	NetManager.backend.router_port().make_client = func() -> Object: return house
	var knock: TocTocScreen = await _open_knock()
	assert_eq(house.get(&"asked"), 0)
	knock.router_button.pressed.emit()
	assert_true(knock.copy_button.disabled, "until it answers")
	assert_true(await wait_until(func() -> bool: return not knock.copy_button.disabled, 5.0))
	assert_eq(knock.field.text, OUTSIDE)
	assert_eq(get_viewport().gui_get_focus_owner(), knock.copy_button)
	assert_eq((house.get(&"open") as Dictionary).keys(), [knock._door.port])
	knock.copy_button.pressed.emit()
	assert_true(_shell._request.target.by_router, "asked again if the line drops")
	NetManager._fail_join(NetFailure.Reason.NOBODY_CALLED)
	assert_eq(get_viewport().gui_get_focus_owner(), knock.router_button, "the next message needs the router asked again")
	assert_true(await wait_until(func() -> bool: return (house.get(&"open") as Dictionary).is_empty(), 5.0))
	# Asked again, the answer comes while they write: neither the text nor the focus is taken from them.
	knock.router_button.pressed.emit()
	knock.field.grab_focus()
	knock.field.text = "198.51"
	assert_true(await wait_until(func() -> bool: return not knock.copy_button.disabled, 5.0))
	assert_eq([knock.field.text, get_viewport().gui_get_focus_owner()], ["198.51", knock.field])
	knock.back_button.pressed.emit()
	assert_true(await wait_until(func() -> bool: return (house.get(&"open") as Dictionary).is_empty(), 5.0), "shut with the window")


func test_each_message_in_its_own_window() -> void:
	_shell.show_join()
	var join := _shell.screen as JoinScreen
	join.clipboard = func() -> String: return NetPeers.knock(HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 21345).word())
	join.paste_button.pressed.emit()
	assert_eq(join.status.text, JoinScreen.THAT_KNOCKS)
	var word: String = HouseNote.of(HouseNote.Kind.INVITES, HOST_OUTSIDE, ["2001:db8::7"], 7780).word()
	join.clipboard = func() -> String: return NetPeers.invitation("%s:7780" % HOST_OUTSIDE, word)
	join.paste_button.pressed.emit()
	assert_eq(join.address_field.text, "%s:7780" % HOST_OUTSIDE)
	join.ask_knock()
	assert_eq(join.knock_screen._host_house.addresses().size(), 2, "the host's IPv6 is called too")
	join._on_knock_closed()
	join.address_field.text = "%s:7781" % HOST_OUTSIDE
	join.ask_knock()
	assert_eq([join.knock_screen._host_house.port, join.knock_screen._host_house.six.size()], [7781, 0], "what is written by hand wins")


func test_the_windows_say_what_windows_does() -> void:
	var invite: InviteScreen = _open_invite()
	assert_false(invite.windows_line.visible, "nothing known, nothing said")
	var rules: Array[String] = ["x REG_SZ v2.33|Action=Block|Active=TRUE|Dir=In|Protocol=17|Profile=Public|App=C:\\90 Millas.exe|"]
	invite.windows.program = "C:/90 Millas.exe"
	invite.windows.read = func(_file: String) -> String: return rules[0]
	invite.windows.look()
	assert_true(await wait_until(func() -> bool: return invite.windows_line.visible, 3.0))
	assert_eq(invite.windows_line.text, InviteScreen.WINDOWS_LINES[WindowsDoor.State.SHUT])
	assert_true(invite.windows_button.visible)
	assert_false(invite.help.visible, "one thing at a time")
	await _all_fit(invite, "Windows shuts")
	invite.windows_button.grab_focus()
	rules[0] = rules[0].replace("Block", "Allow")
	invite.windows.look()
	assert_true(await wait_until(func() -> bool: return not invite.windows_line.visible, 3.0), "let in, and it says nothing more")
	assert_true(invite.help.visible)
	assert_true(get_viewport().gui_get_focus_owner() in [invite.field, invite.copy_button], "the button they pressed is gone, and the keys still go somewhere")


# Every line of the router with the longest status under it, in both languages.
func _all_fit(window: Control, what: String) -> void:
	var router: RouterPort = NetManager.backend.router_port()
	for state: RouterPort.State in RouterPort.State.values():
		for locale: String in ["es", "en"]:
			Habla.locale = locale
			TranslationServer.set_locale(locale)
			router.state = state
			window.call(&"_show_router")
			(window.get(&"status") as Label).text = InviteScreen.CALL_LINES[HostCalls.State.UNANSWERED] if window is InviteScreen else NetManager.failure_text(NetFailure.Reason.NOBODY_CALLED, [], locale)
			await wait_process_frames(3)
			var drawn: Rect2 = (window.get_node(^"%Panel") as Control).get_global_rect()
			assert_true(VIEW.encloses(drawn), "%s, %s fits in %s: %s" % [what, RouterPort.State.find_key(state), locale, drawn])
	router.state = RouterPort.State.CLOSED
	Habla.locale = "es"
	TranslationServer.set_locale("es")


func test_both_windows_fit() -> void:
	await _all_fit(_open_invite(), "the host's")
	NetManager.leave()
	await _all_fit(await _open_knock(), "the friend's")


func test_a_solo_run_calls_nobody() -> void:
	NetManager.start_solo()
	var calls: HostCalls = NetManager.backend.host_calls()
	var sent: Array[String] = []
	var before: Callable = calls.send
	calls.send = func(address: String, _port: int, _bytes: PackedByteArray) -> void: sent.append(address)
	for _i: int in 5:
		NetManager.backend.poll(1.0)
	calls.send = before
	assert_eq([sent.size(), calls.houses.size()], [0, 0])
	assert_null(NetBackend.new().host_calls(), "a backend with no such need has none")
	assert_eq(NetBackend.new().own_six().size(), 0)

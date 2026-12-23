extends GutTest
## la-direccion-buena: every way a join can fail ends in its own line on the join screen, with a way
## to try again, and the host reads which address to give. 1 player (nobody there, a bad address, a
## host alone) and host + client (versions that differ, a connection lost while joining).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_la_direccion_buena_settings.cfg")
var _shell: GameShell
var _branch: Node
var _host_api: SceneMultiplayer


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	if is_instance_valid(_shell):
		_shell._end_run()
		_shell.free()
	NetManager.leave()
	NetManager.use_backend(null)
	if _host_api != null:
		_host_api.multiplayer_peer.close()
		_host_api.multiplayer_peer = null
		get_tree().set_multiplayer(null, _branch.get_path())
		_host_api = null
	if is_instance_valid(_branch):
		_branch.free()
	WeatherManager.stop()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A host that is only a socket: it answers hellos with `hello` (nothing when empty), and lets in whoever has
# this copy's version when its own hello is this copy's, or anybody (`lets_in`).
func _socket_host(hello: PackedByteArray, lets_in: bool = false) -> int:
	_branch = Node.new()
	add_child(_branch)
	_host_api = SceneMultiplayer.new()
	_host_api.server_relay = false
	get_tree().set_multiplayer(_host_api, _branch.get_path())
	_host_api.auth_timeout = 0.0
	_host_api.auth_callback = func(peer_id: int, data: PackedByteArray) -> void:
		if NetVersion.compare(data) == NetFailure.Reason.NONE and (lets_in or hello == NetVersion.hello()):
			_host_api.complete_auth(peer_id)
	_host_api.peer_authenticating.connect(func(peer_id: int) -> void:
		if not hello.is_empty():
			_host_api.send_auth(peer_id, hello))
	_host_api.multiplayer_peer = NetPeers.create_server(0)
	return NetPeers.bound_port(_host_api.multiplayer_peer)


func _join_screen() -> JoinScreen:
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = settings_path
	_shell.port = 0
	add_child(_shell)
	_shell.show_join()
	return _shell.screen as JoinScreen


func _try(join: JoinScreen, address: String) -> void:
	join.address_field.text = address
	join.connect_button.pressed.emit()


func _said(reason: NetFailure.Reason, args: Array = []) -> Callable:
	return func() -> bool:
		var join := _shell.screen as JoinScreen
		return join != null and join.status.text == NetManager.failure_text(reason, args)


func _assert_can_try_again() -> void:
	var join := _shell.screen as JoinScreen
	assert_not_null(join, "back on the join screen")
	if join == null:
		return
	assert_eq(join.status.theme_type_variation, JoinScreen.ERROR_STYLE)
	assert_true(join.address_field.editable)
	assert_false(join.connect_button.disabled)
	assert_eq(get_viewport().gui_get_focus_owner(), join.connect_button, "one press tries again")
	assert_false(NetManager.is_online())
	assert_null(_shell.session)
	assert_null(_shell.host_lost_screen)


func test_a_typed_address_is_read_whole() -> void:
	var good: Dictionary[String, Array] = {
		"192.168.1.20": ["192.168.1.20", 7777],
		" 10.0.0.5:7780 ": ["10.0.0.5", 7780],
		"la-pc-de-papo.local": ["la-pc-de-papo.local", 7777],
		"localhost:80": ["localhost", 80],
		"::1": ["::1", 7777],
		"[::1]:7780": ["::1", 7780],
	}
	for text: String in good:
		var read: Dictionary = NetPeers.read_address(text)
		assert_eq([read["address"], read["port"], read["slip"]], good[text] + [NetPeers.Slip.NONE], text)
	var slips: Dictionary[String, NetPeers.Slip] = {
		"": NetPeers.Slip.BLANK, ":7777": NetPeers.Slip.BLANK, "[]": NetPeers.Slip.BLANK,
		"192.168.1": NetPeers.Slip.ADDRESS, "192.168.1.300": NetPeers.Slip.ADDRESS,
		"192,168,1,300": NetPeers.Slip.ADDRESS, "192.168. 1.20": NetPeers.Slip.ADDRESS,
		"0.0.0.0": NetPeers.Slip.ADDRESS, "http://papo": NetPeers.Slip.PORT, "papo/casa": NetPeers.Slip.ADDRESS,
		"1:2:3": NetPeers.Slip.ADDRESS, "10.0.0.5:0": NetPeers.Slip.PORT, "10.0.0.5:hola": NetPeers.Slip.PORT,
	}
	for text: String in slips:
		assert_eq(NetPeers.read_address(text)["slip"], slips[text], text)


func test_a_bad_address_is_told_before_anything_connects() -> void:
	var join := _join_screen()
	_try(join, "192.168.1")
	assert_eq(join.status.text, JoinScreen.SLIPS[NetPeers.Slip.ADDRESS])
	assert_false(join.connect_button.disabled)
	assert_false(NetManager.is_online())


func test_while_connecting_volver_has_the_focus_and_the_address_stays() -> void:
	var join := _join_screen()
	_try(join, "127.0.0.1:%d" % _socket_host(PackedByteArray()))
	assert_eq(join.status.text, JoinScreen.CONNECTING)
	assert_false(join.address_field.editable)
	assert_eq(get_viewport().gui_get_focus_owner(), join.back_button)
	join.back_button.pressed.emit()
	assert_eq(_shell.flow, GameShell.Flow.TITLE)
	assert_false(NetManager.is_online())


func test_nobody_there_is_told_in_the_timeout_not_in_half_a_minute() -> void:
	var join := _join_screen()
	assert_eq(NetManager.backend_profile().join_timeout_s, 10.0)
	NetManager.backend.profile = NetManager.backend.profile.duplicate() as NetBackendProfile
	NetManager.backend.profile.join_timeout_s = 0.3
	_try(join, "127.0.0.1:7999")
	assert_true(await wait_until(_said(NetFailure.Reason.TIMED_OUT), 3.0))
	_assert_can_try_again()


func test_a_name_nobody_knows_never_stops_the_game() -> void:
	var join := _join_screen()
	_try(join, "nadie.invalid")
	assert_not_null(NetManager.pending_request(), "looked up behind the game")
	assert_true(await wait_until(_said(NetFailure.Reason.NAME_UNKNOWN), 9.0))
	_assert_can_try_again()


func test_a_known_name_connects() -> void:
	NetManager.request_join(NetJoinTarget.at_address("localhost", _socket_host(NetVersion.hello())))
	watch_signals(NetManager)
	assert_true(await wait_for_signal(NetManager.joined, 5.0))


func test_another_version_names_both() -> void:
	var join := _join_screen()
	_try(join, "127.0.0.1:%d" % _socket_host(NetVersion.hello("9.9", "x")))
	assert_true(await wait_until(_said(NetFailure.Reason.VERSION_DIFFERS, [NetVersion.version(), "9.9"]), 3.0))
	assert_string_contains((_shell.screen as JoinScreen).status.text, "9.9")
	_assert_can_try_again()


# el-paquete: a build's number ends in its commit count; a copy run from the source has none.
func test_a_copy_from_the_source_meets_any_build_of_its_number() -> void:
	assert_true(NetVersion.same_version("0.1", "0.1.863"))
	assert_true(NetVersion.same_version("0.1.863-1a2b3c4", "0.1"))
	assert_true(NetVersion.same_version("0.1.863", "0.1.863"))
	assert_false(NetVersion.same_version("0.1.863", "0.1.864"), "two builds")
	assert_false(NetVersion.same_version("0.1.86", "0.1.86.3"), "only a source number opens the door")
	assert_false(NetVersion.same_version("0.1", "0.10.3"))
	assert_false(NetVersion.same_version("", "0.1"))
	var source: String = NetVersion.version()
	assert_eq(NetVersion.compare(NetVersion.hello("%s.863" % source)), NetFailure.Reason.NONE)
	assert_eq(NetVersion.compare(NetVersion.hello("%s.863" % source, "otro")), NetFailure.Reason.BUILD_DIFFERS)


# nos-entendemos: the newer of two builds names the older, and both answer the same.
func test_a_newer_build_meets_the_older_one_it_names() -> void:
	var old: String = "0.1.900"
	var newer: String = "0.1.950"
	var named := PackedStringArray(["0.1.920", old])
	var said_new: PackedByteArray = NetVersion.hello(newer, "nuevo", named)
	var said_old: PackedByteArray = NetVersion.hello(old, "viejo", [])
	assert_eq(NetVersion.compare(said_new, old, "viejo", []), NetFailure.Reason.NONE, "the older one believes it")
	assert_eq(NetVersion.compare(said_old, newer, "nuevo", named), NetFailure.Reason.NONE, "the newer one knows it")
	var stranger: String = "0.1.910"
	assert_eq(NetVersion.compare(said_new, stranger, "viejo", []), NetFailure.Reason.VERSION_DIFFERS)
	assert_eq(NetVersion.compare(NetVersion.hello(stranger, "viejo", []), newer, "nuevo", named), NetFailure.Reason.VERSION_DIFFERS)
	assert_eq(NetVersion.compare(NetVersion.hello(newer, "otro", named), newer, "nuevo", named), NetFailure.Reason.BUILD_DIFFERS,
			"one number with two games inside is still refused")
	assert_eq(NetVersion.compare(NetVersion.hello("", "x", [""]), old, "viejo", []), NetFailure.Reason.VERSION_DIFFERS)


func test_the_source_names_no_release() -> void:
	assert_false(ProjectSettings.has_setting(NetVersion.MEETS_SETTING), "build.py writes it into one build")
	assert_eq(NetVersion.meets(), PackedStringArray())


# A copy from before nos-entendemos says no list; one to come may say more than today's.
func test_a_hello_with_less_or_more_than_todays() -> void:
	var before: Dictionary = {"version": NetVersion.version(), "stamp": NetVersion.stamp()}
	assert_eq(NetVersion.compare(JSON.stringify(before).to_utf8_buffer()), NetFailure.Reason.NONE)
	var after: Dictionary = {"version": "9.9.1", "stamp": "x", "meets": [3, null, "0.1.900"], "more": "y".repeat(2000)}
	assert_eq(NetVersion.compare(JSON.stringify(after).to_utf8_buffer(), "0.1.900", "viejo", []), NetFailure.Reason.NONE)
	after["meets"] = "0.1.900"
	assert_eq(NetVersion.compare(JSON.stringify(after).to_utf8_buffer(), "0.1.900", "viejo", []), NetFailure.Reason.VERSION_DIFFERS)
	var most := PackedStringArray()
	most.resize(NetVersion.MAX_MEETS)
	most.fill("10.10.100000-1a2b3c4")
	assert_lt(NetVersion.hello("10.10.100000-1a2b3c4", NetVersion.stamp(), most).size(), NetVersion.MAX_HELLO_BYTES)


func test_joining_a_newer_host_that_names_this_copy() -> void:
	var named := PackedStringArray([NetVersion.version()])
	NetManager.request_join(NetJoinTarget.at_address("127.0.0.1", _socket_host(NetVersion.hello("9.9.1", "x", named), true)))
	watch_signals(NetManager)
	assert_true(await wait_for_signal(NetManager.joined, 5.0))


func test_the_same_number_with_another_game_inside() -> void:
	var join := _join_screen()
	_try(join, "127.0.0.1:%d" % _socket_host(NetVersion.hello(NetVersion.version(), "otro")))
	assert_true(await wait_until(_said(NetFailure.Reason.BUILD_DIFFERS), 3.0))
	_assert_can_try_again()


func test_a_host_from_before_versions_met() -> void:
	var join := _join_screen()
	NetManager.backend.profile = NetManager.backend.profile.duplicate() as NetBackendProfile
	NetManager.backend.profile.join_timeout_s = 0.5
	_try(join, "127.0.0.1:%d" % _socket_host(PackedByteArray()))
	assert_true(await wait_until(_said(NetFailure.Reason.BUILD_DIFFERS), 3.0))
	_assert_can_try_again()


func test_the_host_leaving_mid_join() -> void:
	# Once before the versions agree, once after (the session then waits for the lobby).
	for hello: PackedByteArray in [PackedByteArray(), NetVersion.hello()]:
		var join := _join_screen()
		var port: int = _socket_host(hello)
		var leave := func() -> void: _host_api.multiplayer_peer.close()
		if not hello.is_empty():
			NetManager.joined.connect(leave, CONNECT_ONE_SHOT)
		_try(join, "127.0.0.1:%d" % port)
		if hello.is_empty():
			assert_true(await wait_until(func() -> bool: return NetManager._met_host, 3.0))
			leave.call()
		assert_true(await wait_until(_said(NetFailure.Reason.JOIN_DROPPED), 3.0))
		await wait_process_frames(2)
		_assert_can_try_again()
		after_each()


func test_a_hello_is_read_with_care() -> void:
	assert_eq(NetVersion.compare(NetVersion.hello()), NetFailure.Reason.NONE)
	var big := PackedByteArray()
	big.resize(5000)
	for data: PackedByteArray in [PackedByteArray(), big, "[1]".to_utf8_buffer(), "{\"version\":3,\"stamp\":[]}".to_utf8_buffer()]:
		assert_eq(NetVersion.compare(data), NetFailure.Reason.BUILD_DIFFERS)
		assert_eq(NetVersion.version_in(data), "?")
	assert_lt(NetVersion.version_in(NetVersion.hello("9".repeat(100), "")).length(), 17)


func test_the_stamp_covers_messages_and_content_by_name() -> void:
	var messages: String = "\n".join(NetVersion.messages())
	assert_string_contains(messages, "CoopSession request_join 4 ")
	assert_false(messages.contains(" -1 "), "every message's arguments were counted")
	assert_gt(NetVersion.content_names().size(), 100)
	assert_eq(NetVersion.stamp().length(), 16)


func test_the_house_network_comes_before_virtual_adapters() -> void:
	var adapters: Array[Dictionary] = [
		{"name": "{A1}", "friendly": "vEthernet (WSL)", "addresses": ["172.20.0.1"]},
		{"name": "{B2}", "friendly": "VirtualBox Host-Only Network", "addresses": ["192.168.56.1"]},
		{"name": "{C3}", "friendly": "Wi-Fi", "addresses": ["fe80::1", "192.168.1.70"]},
		{"name": "{D4}", "friendly": "Tailscale", "addresses": ["100.90.1.2"]},
	]
	assert_eq(NetPeers.lan_addresses(adapters)[0], "192.168.1.70")
	assert_eq(NetPeers.lan_addresses(adapters).size(), 4)


func test_a_host_alone_reads_the_address_to_give() -> void:
	var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
	add_child_autofree(lobby)
	lobby.set_addresses(PackedStringArray(["192.168.1.70", "192.168.56.1"]), 7780)
	assert_eq(lobby.addresses.text, "Para unirse: 192.168.1.70:7780", "the port when it is not the usual one")
	assert_eq(lobby.other_addresses.text, "Si no entran con esa: 192.168.56.1:7780")
	assert_true(lobby.other_addresses.visible)
	assert_true(lobby.copy_button.visible)
	assert_eq(NetPeers.read_address(lobby._spoken)["port"], 7780, "what is copied can be typed")
	lobby.copy_button.pressed.emit()
	assert_eq(lobby.copy_button.text, LobbyScreen.COPIED_TEXT)
	lobby.set_addresses(PackedStringArray(["192.168.1.70"]))
	assert_eq(lobby.addresses.text, "Para unirse: 192.168.1.70")
	assert_false(lobby.other_addresses.visible)
	lobby.set_addresses(PackedStringArray())
	assert_eq(lobby.addresses.text, LobbyScreen.NO_NETWORK)
	assert_false(lobby.copy_button.visible)
	lobby.set_addresses(PackedStringArray(), 0)
	assert_false(lobby.address_row.visible, "joined by invite: no address to miss")

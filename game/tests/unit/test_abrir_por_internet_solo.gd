extends GutTest
## abrir-por-internet (ui-shell "Opening the game to the internet", net-platform "Opening the router's
## port") with exactly 1 player at this machine, hosting: one press asks the router, the address comes
## back written, and the port closes with the game. No router is asked here: a made-up one answers.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const OUTSIDE: String = "203.0.113.5"
const PORT: int = 7780


## A router and what Godot's UPNP does with it.
class HouseRouter:
	extends RefCounted
	var answers: bool = true
	var address: String = OUTSIDE
	var refuses: bool = false
	var only_for_good: bool = false
	## Outside ports another computer of the house has.
	var taken: Array[int] = []
	var wait_ms: int = 0
	var igd_status: int = UPNPDevice.IGD_STATUS_OK
	## Outside port to [inside port, seconds].
	var open: Dictionary[int, Array] = {}
	var asked: int = 0
	var renewed: int = 0

	func discover(_timeout_ms: int) -> int:
		asked += 1
		OS.delay_msec(wait_ms)
		return UPNP.UPNP_RESULT_SUCCESS if answers else UPNP.UPNP_RESULT_NO_DEVICES

	# As Godot's does: a router with a private address of its own is there, but is no gateway.
	func get_gateway() -> Object:
		return null if igd_status == UPNPDevice.IGD_STATUS_DISCONNECTED else self

	func get_device_count() -> int:
		return 1

	func get_device(_index: int) -> Object:
		return self

	func query_external_address() -> String:
		return address

	func add_port_mapping(outside: int, inside: int, _name: String, proto: String, seconds: int) -> int:
		if refuses or proto != "UDP":
			return UPNP.UPNP_RESULT_NOT_AUTHORIZED
		if outside in taken:
			return UPNP.UPNP_RESULT_CONFLICT_WITH_OTHER_MAPPING
		if only_for_good and seconds > 0:
			return UPNP.UPNP_RESULT_ONLY_PERMANENT_LEASE_SUPPORTED
		if open.has(outside):
			renewed += 1
		open[outside] = [inside, seconds]
		return UPNP.UPNP_RESULT_SUCCESS

	func delete_port_mapping(outside: int, _proto: String) -> int:
		open.erase(outside)
		return UPNP.UPNP_RESULT_SUCCESS


var settings_path: String = UserTmp.path("test_abrir_por_internet_settings.cfg")
var _house: HouseRouter
var _router: RouterPort


func before_each() -> void:
	_house = HouseRouter.new()
	_router = RouterPort.new()
	_router.make_client = func() -> Object: return _house


func after_each() -> void:
	_router.finish()
	NetManager.leave()
	WeatherManager.stop()
	get_tree().paused = false
	TranslationServer.set_locale("es")
	Habla.locale = "es"
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _settle(router: RouterPort) -> void:
	assert_true(await wait_until(func() -> bool:
		router.poll()
		return router._thread == null and router.state != RouterPort.State.ASKING, 5.0), "the router's answer is taken")


func test_nothing_is_asked_before_the_press_and_it_closes_after() -> void:
	for _i: int in 5:
		_router.poll()
	assert_eq(_house.asked, 0)
	_router.open(PORT)
	assert_eq(_router.state, RouterPort.State.ASKING)
	await _settle(_router)
	assert_eq([_router.state, _router.address, _router.outside_port], [RouterPort.State.OPEN, OUTSIDE, PORT])
	assert_eq(_house.open, {PORT: [PORT, RouterPort.LEASE_S]} as Dictionary[int, Array], "only the game's port, for a while")
	_router.close()
	await _settle(_router)
	assert_eq(_house.open.size(), 0)
	assert_eq([_router.state, _router.address, _router.outside_port], [RouterPort.State.CLOSED, "", 0])


func test_what_a_router_may_answer() -> void:
	_house.taken = [PORT, PORT + 1]
	_house.only_for_good = true
	_router.open(PORT)
	await _settle(_router)
	assert_eq(_router.outside_port, PORT + 2, "the next free one")
	assert_eq(_house.open[PORT + 2], [PORT, 0], "open for good where the router knows no other way")
	_router.finish()
	assert_eq(_house.open.size(), 0, "and closed all the same")
	_house.address = "100.64.3.2"
	_router.open(PORT)
	await _settle(_router)
	assert_eq(_router.state, RouterPort.State.SHARED)
	_house.address = OUTSIDE
	_house.igd_status = UPNPDevice.IGD_STATUS_DISCONNECTED
	_router.open(PORT)
	await _settle(_router)
	assert_eq(_router.state, RouterPort.State.SHARED, "said the way Godot says it")
	_house.igd_status = UPNPDevice.IGD_STATUS_OK
	_house.refuses = true
	_router.open(PORT)
	await _settle(_router)
	assert_eq(_router.state, RouterPort.State.REFUSED)
	_house.answers = false
	_router.open(PORT)
	await _settle(_router)
	assert_eq(_router.state, RouterPort.State.NO_ROUTER)
	assert_eq(_house.open.size(), 0)
	var asked: int = _house.asked
	for _i: int in 5:
		_router.poll()
	assert_eq(_house.asked, asked, "a no is not asked again by itself")


func test_the_last_word_wins_while_the_router_thinks() -> void:
	_house.wait_ms = 60
	_router.open(PORT)
	_router.close()
	await _settle(_router)
	_router.poll()
	await _settle(_router)
	assert_eq(_house.open.size(), 0, "closed before the answer came")
	assert_eq(_router.state, RouterPort.State.CLOSED)
	_router.open(PORT)
	_router.open(PORT + 5)
	await _settle(_router)
	assert_eq([_house.open.keys(), _router.state], [[PORT + 5], RouterPort.State.OPEN])
	_router.open(PORT)
	_router.finish()
	assert_eq(_house.open.size(), 0, "closing the game waits for the router")


func test_the_time_given_is_renewed() -> void:
	_router.open(PORT)
	await _settle(_router)
	_router.poll()
	assert_eq(_house.renewed, 0)
	_router._held_since_s -= RouterPort.RENEW_AFTER_S
	_router.poll()
	await _settle(_router)
	assert_eq(_house.renewed, 1)
	assert_eq(_router.state, RouterPort.State.OPEN)


func test_closed_and_opened_while_it_is_renewed() -> void:
	_router.open(PORT)
	await _settle(_router)
	_router._held_since_s -= RouterPort.RENEW_AFTER_S
	_router.poll()
	_router.close()
	_router.open(PORT)
	assert_eq(_router.state, RouterPort.State.ASKING)
	await _settle(_router)
	assert_eq([_router.state, _router.address, _router.outside_port], [RouterPort.State.OPEN, OUTSIDE, PORT])


# The router let the game in by another port and does not tell its address: the host writes that alone.
func test_the_invitation_carries_the_port_the_router_gave() -> void:
	_house.taken = [PORT]
	_house.address = ""
	_router.open(PORT)
	await _settle(_router)
	var invite := (load("res://scenes/shell/invite_screen.tscn") as PackedScene).instantiate() as InviteScreen
	add_child_autofree(invite)
	invite.bind(null, PORT, "192.168.1.70")
	invite._router = _router
	var copied: Array[String] = []
	invite.copy = func(text: String) -> void: copied.append(text)
	invite.field.text = OUTSIDE
	assert_true(invite.give())
	assert_eq(NetPeers.read_address(copied[0])["port"], PORT + 1)
	invite.field.text = OUTSIDE + ":9000"
	invite.give()
	assert_eq(NetPeers.read_address(copied[1])["port"], 9000, "a port the host writes wins")
	_router.close()
	invite.field.text = OUTSIDE
	invite.give()
	assert_eq(NetPeers.read_address(copied[2])["port"], PORT, "closed again: the port opened by hand")


func test_a_host_alone_opens_the_game_from_the_lobby() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.port = 0
	add_child(shell)
	shell.start_host()
	var router: RouterPort = NetManager.backend.router_port()
	router.make_client = _router.make_client
	var lobby := shell.screen as LobbyScreen
	lobby.invite_button.pressed.emit()
	var invite: InviteScreen = lobby.invite_screen
	var copied: Array[String] = []
	invite.copy = func(text: String) -> void: copied.append(text)
	await wait_process_frames(2)
	assert_eq(_house.asked, 0, "opening the window asks nothing")
	assert_eq(get_viewport().gui_get_focus_owner(), invite.router_button)
	for state: RouterPort.State in RouterPort.State.values():
		for locale: String in ["es", "en"]:
			Habla.locale = locale
			TranslationServer.set_locale(locale)
			invite.bind(shell.settings, 65535, "192.168.100.200")
			router.state = state
			invite._show_router()
			invite._say(InviteScreen.WRONG, InviteScreen.ERROR_STYLE)
			await wait_process_frames(3)
			assert_true(VIEW.encloses((invite.get_node(^"%Panel") as Control).get_global_rect()), "%s fits in %s" % [RouterPort.State.find_key(state), locale])
	router.state = RouterPort.State.CLOSED
	Habla.locale = "es"
	TranslationServer.set_locale("es")
	var port: int = NetManager.host_info().port
	invite.bind(shell.settings, port, "192.168.1.70")
	invite.router_button.pressed.emit()
	assert_true(invite.router_button.disabled)
	assert_true(await wait_until(func() -> bool: return router.state == RouterPort.State.OPEN, 5.0))
	assert_eq(invite.field.text, OUTSIDE)
	assert_eq(get_viewport().gui_get_focus_owner(), invite.copy_button)
	assert_false(invite.steps.visible, "nothing is left to do by hand")
	assert_false(invite.help.visible)
	invite.copy_button.pressed.emit()
	var read: Dictionary = NetPeers.read_address(copied[0])
	assert_eq([read["address"], read["port"]], [OUTSIDE, port])
	invite.back_requested.emit()
	assert_eq(_house.open.keys(), [port], "closing the window leaves it open")
	lobby.invite_button.pressed.emit()
	assert_eq(lobby.invite_screen.router_button.text, InviteScreen.CLOSE_IT)
	NetManager.leave()
	assert_true(await wait_until(func() -> bool: return _house.open.is_empty(), 5.0), "leaving the game closes it")
	shell._end_run()
	shell.free()
	router.finish()
	router.make_client = func() -> Object: return UPNP.new()


# A router that opens nothing may still tell the address, seconds later: what the host has done meanwhile stays.
func test_a_refusal_does_not_take_what_the_host_wrote() -> void:
	_house.refuses = true
	var invite := (load("res://scenes/shell/invite_screen.tscn") as PackedScene).instantiate() as InviteScreen
	add_child_autofree(invite)
	invite.bind(null, PORT, "192.168.1.70")
	invite._router = _router
	for each: Array in [["", "", OUTSIDE], ["198.51.100.9", "198.51.100.9", OUTSIDE], ["", "198.51", "198.51"], [OUTSIDE + ":9000", OUTSIDE + ":9000", OUTSIDE + ":9000"]]:
		invite.field.text = each[0]
		invite._on_router_pressed()
		invite._show_router()
		invite.field.text = each[1]
		await _settle(_router)
		assert_eq(_router.state, RouterPort.State.REFUSED)
		invite._show_router()
		assert_eq(invite.field.text, each[2], "%s, and then %s" % [each[0], each[1]])


func test_a_solo_run_opens_nothing() -> void:
	NetManager.start_solo()
	NetManager.backend.router_port().poll()
	assert_eq(NetManager.backend.router_port().state, RouterPort.State.CLOSED)
	assert_null(NetBackend.new().router_port(), "a backend that needs no port has no button")

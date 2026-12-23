extends GutTest
## hospeda-el-telefono: a phone that hosts gives an address a friend can reach, sends the invitation through
## the phone's own menu, and finds out when its owner shares their Wi-Fi. A computer hosts as it did.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE: Array[Dictionary] = [
	{"name": "lo", "friendly": "lo", "addresses": ["127.0.0.1"]},
	{"name": "rmnet_data1", "friendly": "rmnet_data1", "addresses": ["10.131.7.22"]},
	{"name": "v4-rmnet_data1", "friendly": "v4-rmnet_data1", "addresses": ["192.0.0.4"]},
	{"name": "wlan0", "friendly": "wlan0", "addresses": ["fe80::1", "192.168.1.40"]},
]
# Where tools/build/check_android.py taps (HOST and SEND) with the address an emulated phone has.
const EMULATOR_ADDRESSES: Array[String] = ["10.0.2.15", "10.0.2.16"]
const CHECKS_HOST: Vector2 = Vector2(160.0, 226.0)
const CHECKS_SEND: Vector2 = Vector2(464.0, 184.0)

var settings_path: String = UserTmp.path("test_hospeda_el_telefono.cfg")
var window_size: Vector2i = Vector2i.ZERO
var handed: PackedStringArray = []
var before: Callable = PhoneNet.hand_over


func before_each() -> void:
	window_size = get_window().size
	handed.clear()
	PhoneNet.hand_over = func(text: String) -> bool:
		handed.append(text)
		return true
	NetManager.start_solo()


func after_each() -> void:
	PhoneNet.hand_over = before
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	get_window().size = window_size
	NetManager.leave()
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _lobby() -> LobbyScreen:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	add_child_autofree(lobby)
	lobby.show_roster({1: "Yusimí"} as Dictionary[int, String])
	return lobby


func _frame() -> PhoneFrame:
	get_window().size = WIDE_PHONE
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	frame.shell.port = 0
	return frame


# --- a computer -------------------------------------------------------------------------------------

func test_a_computer_offers_what_it_did() -> void:
	assert_eq(NetPeers.own_addresses(), NetPeers.lan_addresses(IP.get_local_interfaces()))
	assert_has(NetPeers.lan_addresses(PHONE), "10.131.7.22", "a computer hides no network of its own")
	var lobby := _lobby()
	var said: String = lobby.note.text
	assert_ne(said, PhoneNet.LOBBY_NOTE)
	lobby.set_addresses(PackedStringArray(["192.168.1.40"]))
	assert_eq(lobby.copy_button.text, LobbyScreen.COPY_TEXT)
	lobby._on_copy()
	assert_eq(lobby.copy_button.text, LobbyScreen.COPIED_TEXT)
	assert_eq(handed.size(), 0, "no menu to send with")
	lobby.set_addresses(PackedStringArray())
	assert_eq(lobby.addresses.text, LobbyScreen.NO_NETWORK)


# --- the addresses ----------------------------------------------------------------------------------

func test_the_mobile_network_is_nobodys_way_in() -> void:
	assert_eq(NetPeers.lan_addresses(PhoneNet.without_mobile(PHONE)), PackedStringArray(["192.168.1.40"]))
	for mine: String in ["rmnet0", "rmnet_data1", "ccmni1", "pdp_ip0", "ppp0", "v4-rmnet_data0", "RMNET2"]:
		assert_true(PhoneNet.is_mobile(mine), mine)
	for house: String in ["wlan0", "wlan1", "ap0", "swlan0", "eth0", "softap0", "en0", ""]:
		assert_false(PhoneNet.is_mobile(house), house)


func test_a_phone_that_shares_its_wifi_gives_that_address() -> void:
	var shared: Array[Dictionary] = PHONE.slice(0, 3)
	assert_eq(NetPeers.lan_addresses(PhoneNet.without_mobile(shared)), PackedStringArray())
	shared.append({"name": "swlan0", "friendly": "swlan0", "addresses": ["192.168.43.1"]})
	assert_eq(NetPeers.lan_addresses(PhoneNet.without_mobile(shared)), PackedStringArray(["192.168.43.1"]))


# --- the lobby --------------------------------------------------------------------------------------

func test_the_invitation_goes_to_the_phones_menu() -> void:
	TouchNames.on = true
	var lobby := _lobby()
	assert_eq(lobby.note.text, PhoneNet.LOBBY_NOTE)
	lobby.set_addresses(PackedStringArray(["192.168.1.40"]))
	assert_eq(lobby.copy_button.text, PhoneNet.SEND_TEXT)
	lobby._on_copy()
	lobby._on_copy()
	assert_eq(handed, PackedStringArray([NetPeers.invitation("192.168.1.40"), NetPeers.invitation("192.168.1.40")]))
	assert_eq(lobby.copy_button.text, PhoneNet.SEND_TEXT, "there may be another friend to send it to")
	assert_eq(NetPeers.read_address(handed[0])["address"], "192.168.1.40", "the friend pastes it whole")


func test_a_phone_with_no_menu_to_send_copies_it() -> void:
	TouchNames.on = true
	PhoneNet.hand_over = before
	var lobby := _lobby()
	lobby.set_addresses(PackedStringArray(["192.168.1.40"]))
	lobby._on_copy()
	assert_eq(lobby.copy_button.text, LobbyScreen.COPIED_TEXT)


func test_no_line_of_a_host_on_a_phone_names_a_computer() -> void:
	TouchNames.on = true
	var lobby := _lobby()
	lobby.set_addresses(PackedStringArray())
	assert_eq(lobby.addresses.text, PhoneNet.NO_WIFI)
	assert_false(lobby.copy_button.visible)
	assert_false(lobby.invite_button.visible)
	for line: String in [PhoneNet.NO_WIFI, PhoneNet.LOBBY_NOTE, PhoneNet.HELP, PhoneNet.SEND_TEXT, PhoneNet.THIS_PHONE]:
		assert_false(line.contains("Windows") or line.contains("computadora"), line)
		assert_true(GameState.content != null)
		Habla.set_locale("en")
		assert_ne(Habla.t(line), line, "in English too")
		Habla.set_locale("es")


# --- one player on a phone --------------------------------------------------------------------------

func test_alone_on_a_phone_the_lobby_follows_the_wifi() -> void:
	var frame := _frame()
	(frame.shell.screen as TitleScreen).host_requested.emit()
	await FingerChecks.loaded(frame)
	var lobby := frame.shell.screen as LobbyScreen
	assert_not_null(lobby)
	assert_eq(lobby.rows().size(), 1, "one player, who may start alone")
	assert_eq(lobby.note.text, PhoneNet.LOBBY_NOTE, "as the whole game opens it, too")
	var info: NetHostInfo = NetManager.host_info()
	var now: PackedStringArray = NetPeers.own_addresses()
	info.addresses = PackedStringArray(["192.168.99.1"])
	lobby.set_addresses(info.addresses, info.port)
	lobby.ask_invite()
	frame._watch_network()
	assert_eq(info.addresses, PackedStringArray(["192.168.99.1"]), "not under a window that is being written in")
	lobby._on_invite_closed()
	frame._watch_network()
	assert_eq(info.addresses, now)
	assert_eq(lobby._home_address, now[0] if not now.is_empty() else "")
	assert_true(lobby.start_button.visible)


func test_the_invitation_to_another_house_is_sent_too() -> void:
	var frame := _frame()
	var invite := (load("res://scenes/shell/invite_screen.tscn") as PackedScene).instantiate() as InviteScreen
	frame.shell.screen.add_child(invite)
	invite.bind(frame.shell.settings, 7777, "192.168.1.40")
	assert_eq([invite.help.text, invite.copy_button.text], [PhoneNet.HELP % [7777, "192.168.1.40", "192.168.1.1"], PhoneNet.SEND_TEXT])
	invite.bind(frame.shell.settings, 7777, "")
	assert_true(invite.help.text.contains(PhoneNet.THIS_PHONE), invite.help.text)
	invite.field.text = "203.0.113.5"
	assert_true(invite.give())
	assert_eq(handed, PackedStringArray([NetPeers.invitation("203.0.113.5")]))


func test_the_check_on_an_emulated_phone_finds_its_buttons() -> void:
	var frame := _frame()
	var title := frame.shell.screen as TitleScreen
	title.name_prompt.skip()
	title.offer_run(1, 1)
	for i: int in 3:
		await get_tree().process_frame
	assert_true((title.get_node(^"%Menu/Host") as Control).get_global_rect().has_point(CHECKS_HOST))
	title.host_requested.emit()
	await FingerChecks.loaded(frame)
	var lobby := frame.shell.screen as LobbyScreen
	# CI's emulated phone is on two networks at once, and one is what is on most phones.
	for count: int in [1, 2]:
		lobby.set_addresses(EMULATOR_ADDRESSES.slice(0, count))
		for i: int in 3:
			await get_tree().process_frame
		assert_true(lobby.copy_button.get_global_rect().has_point(CHECKS_SEND))

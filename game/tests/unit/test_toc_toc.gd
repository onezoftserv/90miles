extends GutTest
## toc-toc (net-platform "Both ends call", "What a message says about a house", "Opening the router's port"):
## the word a message carries, the two ends of the call over this computer's own network, which addresses count,
## and what Windows' rules mean. No packet leaves this computer.

const HERE: String = "127.0.0.1"
const OUTSIDE: String = "203.0.113.5"
const SIX: String = "2001:db8:12:3400:aede:48ff:fe00:1122"
const PROGRAM: String = "C:/Users/José/Downloads/90 Millas/90 Millas.exe"
## As Windows writes them down for whoever pressed "Cancelar", read back by `reg` in a console's alphabet.
const REFUSED: String = """
HKEY_LOCAL_MACHINE\\SYSTEM\\CurrentControlSet\\Services\\SharedAccess\\Parameters\\FirewallPolicy\\FirewallRules
    TCP Query User{0A1}C:\\users\\jos‚\\downloads\\90 millas\\90 millas.exe    REG_SZ    v2.33|Action=Block|Active=TRUE|Dir=In|Protocol=6|Profile=Public|App=C:\\users\\jos‚\\downloads\\90 millas\\90 millas.exe|Name=90 Millas|Desc=90 Millas|Defer=User|
    UDP Query User{0A2}C:\\users\\jos‚\\downloads\\90 millas\\90 millas.exe    REG_SZ    v2.33|Action=Block|Active=TRUE|Dir=In|Protocol=17|Profile=Public|App=C:\\users\\jos‚\\downloads\\90 millas\\90 millas.exe|Name=90 Millas|Desc=90 Millas|Defer=User|

End of search: 2 match(es) found.
"""


## A router that remembers by which of this computer's networks it was looked for.
class ShyRouter:
	extends RefCounted
	var discover_multicast_if: String = "?"
	var home: String = "192.168.1.70"
	var looked_on: PackedStringArray = []
	var address: String = OUTSIDE

	func discover(_timeout_ms: int) -> int:
		looked_on.append(discover_multicast_if)
		return UPNP.UPNP_RESULT_SUCCESS if discover_multicast_if == home else UPNP.UPNP_RESULT_NO_DEVICES

	func get_gateway() -> Object:
		return self

	func query_external_address() -> String:
		return address

	func add_port_mapping(_outside: int, _inside: int, _name: String, _proto: String, _seconds: int) -> int:
		return UPNP.UPNP_RESULT_NOT_AUTHORIZED


var _host: EnetBackend
var _friend: EnetBackend
var _host_line: MultiplayerPeer
var _friend_line: MultiplayerPeer


func after_each() -> void:
	for line: MultiplayerPeer in [_friend_line, _host_line]:
		if line != null:
			line.close()
	_friend_line = null
	_host_line = null
	for backend: EnetBackend in [_friend, _host]:
		if backend != null:
			backend.leave()
			backend.quit()
	_friend = null
	_host = null
	Habla.locale = "es"


func _open_host() -> int:
	_host = EnetBackend.new()
	var asked := NetRequest.new(NetRequest.Kind.HOST, 0)
	_host.host(asked, 0)
	_host_line = asked.peer
	return NetPeers.bound_port(_host_line)


# The friend's end, waiting at a door for the host on `port`. The answer they would send is in the door's note.
func _knock_at(port: int) -> NetRequest:
	_friend = EnetBackend.new()
	var door: FriendDoor = FriendDoor.open(HouseNote.of(HouseNote.Kind.INVITES, HERE, [], port))
	door.write(HERE, 0, [])
	var asked := NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_door(door, "casa"))
	assert_eq(_friend.check_target(asked.target), OK)
	_friend.join(asked)
	return asked


func _poll(delta: float = 0.05) -> void:
	for backend: EnetBackend in [_host, _friend]:
		if backend != null:
			backend.poll(delta)
	for line: MultiplayerPeer in [_host_line, _friend_line]:
		if line != null and line.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED:
			line.poll()


func _is_in() -> bool:
	_poll()
	return _friend_line != null and _friend_line.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED


# --- the word -----------------------------------------------------------------------------------------

func test_a_word_comes_back_whole_from_whatever_was_around_it() -> void:
	for six: PackedStringArray in [PackedStringArray(), PackedStringArray([SIX]), PackedStringArray([SIX, "2a02:26f7::1", "2600::", "2001:db8::a:0:0:1"])]:
		for kind: HouseNote.Kind in HouseNote.Kind.values():
			var note: HouseNote = HouseNote.of(kind, OUTSIDE, six, 21345)
			var word: String = note.word()
			assert_true(RegEx.create_from_string("^(VEN|TOC)-[0-9A-Z]+$").search(word) != null, word)
			for around: String in ["%s", "[23:41, 24/12] Yuni: %s.", "dale:%s\nenviado desde mi teléfono", "«%s»"]:
				var read: HouseNote = HouseNote.find(around % word)
				assert_not_null(read, around)
				assert_eq([read.kind, read.four, read.port, read.secret], [kind, OUTSIDE, 21345, note.secret])
				assert_eq(read.six.size(), six.size())
				for i: int in six.size():
					assert_eq(HouseNote.bytes_of(read.six[i]), HouseNote.bytes_of(six[i]))
			assert_not_null(HouseNote.find(word.to_lower()), "typed in small letters")
			var groups: PackedStringArray = []
			for at: int in range(0, word.length(), 4):
				groups.append(word.substr(at, 4))
			for cut: String in [" ", "\r\n", "\n  "]:
				var pieces: HouseNote = HouseNote.find("%s. Yuni" % cut.join(groups))
				assert_not_null(pieces, "in groups of four, or cut by a program")
				assert_eq([pieces.four, pieces.port, pieces.secret], [OUTSIDE, 21345, note.secret])


func test_a_word_cut_short_or_changed_is_none() -> void:
	var word: String = HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [SIX], 21345).word()
	for length: int in range(5, word.length()):
		var read: HouseNote = HouseNote.find(word.left(length))
		assert_null(read, "cut at %d" % length)
	var missed: int = 0
	for at: int in range(4, word.length() - 1):
		var changed: String = word.left(at) + ("0" if word[at] != "0" else "Z") + word.substr(at + 1)
		missed += int(HouseNote.find(changed) != null)
	assert_lt(missed, 3, "one letter changed is nearly always seen")
	assert_null(HouseNote.find("VEN-" + word.substr(4)), "a friend's word is no host's")
	assert_null(HouseNote.find("Ven a comer, toc-toc, TOC- y 203.0.113.5"))
	assert_null(HouseNote.find(""))


# Anybody can write a word by hand: it would choose where this computer sends.
func test_a_word_that_names_no_house_of_the_internet_is_none() -> void:
	for four: String in ["192.168.1.1", "10.0.0.1", "127.0.0.1", "100.64.0.1", "0.0.0.0", "224.0.0.1", "255.255.255.255"]:
		assert_null(HouseNote.find(HouseNote.of(HouseNote.Kind.KNOCKS, four, [], 21345).word()), four)
	for six: String in ["fe80::1", "fd00::1", "::1", "ff02::1", "2002:c0a8:101::1"]:
		assert_null(HouseNote.find(HouseNote.of(HouseNote.Kind.INVITES, OUTSIDE, [six], 7780).word()), six)
	assert_not_null(HouseNote.find(HouseNote.of(HouseNote.Kind.INVITES, OUTSIDE, [SIX], 7780).word()))


func test_the_last_word_of_a_chat_counts() -> void:
	var old: HouseNote = HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 21345)
	var latest: HouseNote = HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 21346)
	assert_eq(HouseNote.find("ayer: %s\nhoy: %s" % [old.word(), latest.word()]).port, 21346)


func test_an_invitation_carries_the_house_and_is_still_read_as_before() -> void:
	var word: String = HouseNote.of(HouseNote.Kind.INVITES, OUTSIDE, [SIX], 7780).word()
	for locale: String in ["es", "en"]:
		Habla.locale = locale
		var text: String = NetPeers.invitation("%s:7780" % OUTSIDE, word)
		var read: Dictionary = NetPeers.read_address(text)
		assert_eq([read["address"], read["port"], read["slip"]], [OUTSIDE, 7780, NetPeers.Slip.NONE], locale)
		assert_eq(HouseNote.bytes_of(HouseNote.find(text).six[0]), HouseNote.bytes_of(SIX))
		assert_eq(HouseNote.find(NetPeers.knock(HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 21345).word())).kind, HouseNote.Kind.KNOCKS)
	assert_eq(NetPeers.read_address(word)["address"], OUTSIDE, "the word alone is an address too")
	assert_eq(NetPeers.read_address(word)["port"], 7780)
	assert_ne(NetPeers.read_address(HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 21345).word())["slip"], NetPeers.Slip.NONE, "a friend's is not")


# --- both ends ----------------------------------------------------------------------------------------

func test_a_friend_at_the_door_comes_in_when_the_host_calls() -> void:
	var port: int = _open_host()
	var asked: NetRequest = _knock_at(port)
	for _i: int in 10:
		_poll()
		await wait_process_frames(1)
	assert_true(asked.is_pending(), "nobody called yet")
	var house: HostCalls.House = _host.host_calls().add(asked.target.door.note)
	assert_eq(house.state, HostCalls.State.CALLING)
	var from_port: int = asked.target.door.port
	assert_true(await wait_until(func() -> bool:
		_poll()
		return not asked.is_pending() or asked.peer != null, 5.0), "the call was heard")
	_friend_line = asked.peer
	assert_not_null(_friend_line)
	assert_true(await wait_until(_is_in, 5.0), "and the friend is in")
	assert_eq([asked.target.address, asked.target.port, asked.target.from_port], [HERE, port, from_port], "where the way back is")
	assert_true(await wait_until(func() -> bool:
		_poll()
		return house.state == HostCalls.State.INSIDE, 5.0), "the host knows it")
	# The line drops: the same target needs nobody to send anything.
	_friend_line.close()
	_friend.leave()
	var back := NetRequest.new(NetRequest.Kind.JOIN, 0, asked.target)
	_friend.join(back)
	_friend_line = back.peer
	assert_not_null(_friend_line)
	assert_true(await wait_until(_is_in, 5.0), "in again by the same way")
	_host.leave()
	assert_eq(_host.host_calls().houses.size(), 0, "with the session over nobody is called")


# The friend's Wi-Fi goes and comes back: nobody said goodbye, and the host still holds the old line at the very
# address and port the friend comes back from. Whatever it sent there would reach the new line.
func test_a_line_cut_without_a_goodbye_comes_back_by_the_same_port() -> void:
	var asked: NetRequest = _knock_at(_open_host())
	var house: HostCalls.House = _host.host_calls().add(asked.target.door.note)
	assert_true(await wait_until(func() -> bool:
		_poll()
		_friend_line = asked.peer
		return house.state == HostCalls.State.INSIDE, 5.0), "in")
	var hosting := _host_line as ENetMultiplayerPeer
	var old: ENetPacketPeer = hosting.host.get_peers()[0]
	var gone: Array[int] = []
	hosting.peer_disconnected.connect(func(peer_id: int) -> void: gone.append(peer_id))
	var old_id: int = int(old.get_meta(&"_net_id"))
	(_friend_line as ENetMultiplayerPeer).host.destroy()
	_friend_line = null
	asked.peer = null
	assert_engine_error_count(2, "Godot minds a line without its end, which is what is wanted here")
	_friend.leave()
	# ENet tells two connections of one program apart by the second they began in.
	await wait_seconds(1.1)
	for _i: int in 5:
		_poll()
		await wait_process_frames(1)
	assert_eq(gone, [], "the host has not noticed yet")
	var back := NetRequest.new(NetRequest.Kind.JOIN, 0, asked.target)
	_friend.join(back)
	_friend_line = back.peer
	assert_true(await wait_until(func() -> bool: return _is_in() and not gone.is_empty(), 5.0), "in, and the only line from there")
	assert_eq(gone.slice(0, 1), [old_id], "the old one is dropped like any that goes quiet")
	assert_false(old.is_active(), "and nothing more is sent by it")
	for _i: int in 30:
		_poll()
		await wait_process_frames(1)
	assert_true(_is_in(), "nobody hangs up on the new one")


# Two tests side by side used to want the same port, and one took it in the middle of the other's cut.
func test_each_friend_takes_a_port_of_their_own() -> void:
	var ports: Dictionary[int, bool] = {}
	for _i: int in 4:
		seed(1)
		var door: FriendDoor = FriendDoor.open(HouseNote.of(HouseNote.Kind.INVITES, HERE, [], 7999))
		ports[door.port] = true
		door.close()
	assert_gt(ports.size(), 1, "whatever the shared dice say")
	assert_lt(FriendDoor.FIRST_PORT + FriendDoor.PORTS, 32768, "and none that a system hands out to another program")


func test_only_the_friends_own_word_opens_the_door() -> void:
	var asked: NetRequest = _knock_at(7999)
	var door: FriendDoor = asked.target.door
	var stranger := PacketPeerUDP.new()
	stranger.set_dest_address(HERE, door.port)
	for bytes: PackedByteArray in [HostCalls.RING, HostCalls.ring([1, 2, 3, 4]), door.note.secret, PackedByteArray([0])]:
		stranger.put_packet(bytes)
	for _i: int in 10:
		_poll()
		await wait_process_frames(1)
	assert_true(asked.is_pending(), "nothing of that is the host")
	assert_eq(door.found_address, "")
	_friend.leave()
	assert_false(door.is_open(), "giving up shuts the door")
	assert_ne(_friend.check_target(asked.target), OK)


func test_how_often_a_house_is_called() -> void:
	var calls := HostCalls.new()
	var sent: Array[Array] = []
	calls.send = func(address: String, to_port: int, bytes: PackedByteArray) -> void: sent.append([address, to_port, bytes])
	calls.clock = func() -> float: return HostCalls.FORGOTTEN_S
	var lines: Dictionary[int, bool] = {21345: true, 40000: true}
	calls.is_line_held = func(_address: String, from_port: int) -> bool: return lines.has(from_port)
	calls.poll(1.0)
	assert_eq(sent.size(), 0, "nobody to call")
	var note: HouseNote = HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [SIX], 21345)
	var house: HostCalls.House = calls.add(note)
	calls.poll(0.01)
	assert_eq(sent, [[OUTSIDE, 21345, HostCalls.ring(note.secret)], [SIX, 21345, HostCalls.ring(note.secret)]] as Array[Array], "at every address")
	sent.clear()
	for _i: int in 40:
		calls.poll(0.1)
	assert_between(sent.size() / 2, 12, 17, "several times a second")
	calls.came_in("::ffff:198.51.100.4", 21345)
	assert_eq(house.state, HostCalls.State.CALLING, "somebody else")
	calls.came_in("2001:0db8:0012:3400:aede:48ff:fe00:1122", 21345)
	assert_eq(house.state, HostCalls.State.INSIDE)
	assert_eq(calls.add(note), house, "pasted again with the friend in, there is nobody to call")
	sent.clear()
	for _i: int in 200:
		calls.poll(0.1)
	assert_between(sent.size() / 2, 2, 3, "now and then, so the way back stays open")
	var other: HostCalls.House = calls.add(HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 21346))
	calls.poll(HostCalls.OFTEN_FOR_S)
	assert_eq(other.state, HostCalls.State.UNANSWERED)
	calls.came_in("::ffff:%s" % OUTSIDE, 40000)
	assert_eq(other.state, HostCalls.State.INSIDE, "late is not never, whatever port their router gave them")
	calls.add(note)
	assert_eq(calls.houses.size(), 2, "the same message twice is one house")
	lines.erase(21345)
	var again: HostCalls.House = calls.add(note)
	assert_ne(again, house)
	assert_eq([again.state, calls.houses.size()], [HostCalls.State.CALLING, 2], "whoever was in is gone: the same message calls them again")
	for i: int in HostCalls.MAX_HOUSES + 3:
		calls.add(HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 22000 + i))
	assert_eq(calls.houses.size(), HostCalls.MAX_HOUSES)


# The first message got nobody in, so the friend sent another: it is the second house they come in from.
func test_the_house_that_came_in_is_the_one_of_that_port() -> void:
	var calls := HostCalls.new()
	var held: Array[int] = []
	calls.is_line_held = func(_address: String, port: int) -> bool: return held.has(port)
	var houses: Array[HostCalls.House] = []
	for from_port: int in [21345, 21346, 21347]:
		houses.append(calls.add(HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], from_port)))
	var states: Callable = func() -> Array: return houses.map(func(house: HostCalls.House) -> HostCalls.State: return house.state)
	held.append(21346)
	calls.came_in(OUTSIDE, 21346)
	assert_eq(states.call(), [HostCalls.State.CALLING, HostCalls.State.INSIDE, HostCalls.State.CALLING])
	calls.came_in(OUTSIDE, 21346)
	assert_eq(states.call(), [HostCalls.State.CALLING, HostCalls.State.INSIDE, HostCalls.State.CALLING], "back after a cut they are nobody else")
	calls.came_in(OUTSIDE, 40000)
	assert_eq(states.call(), [HostCalls.State.CALLING, HostCalls.State.INSIDE, HostCalls.State.INSIDE], "by a port nobody told of, the last message")
	calls.came_in(OUTSIDE, 40000)
	assert_eq(states.call(), [HostCalls.State.CALLING, HostCalls.State.INSIDE, HostCalls.State.INSIDE], "and back by that port, the same one")


# A router that answers strangers remembers the friend who called first, and gives the host's own call another
# port: once every turn it is the host who has to call first, after a silence long enough to be forgotten.
func test_the_host_calls_first_once_every_turn() -> void:
	var now: Array[float] = [1766000000.0 - fposmod(1766000000.0, HostCalls.TURN_S) + 60.0]
	var clock: Callable = func() -> float: return now[0]
	var calls := HostCalls.new()
	var host_sent: Array[float] = []
	var friend_sent: Array[float] = []
	calls.clock = clock
	calls.send = func(_address: String, _port: int, _bytes: PackedByteArray) -> void: host_sent.append(now[0])
	var ear := PacketPeerUDP.new()
	assert_eq(ear.bind(0, "127.0.0.1"), OK)
	var door: FriendDoor = FriendDoor.open(HouseNote.of(HouseNote.Kind.INVITES, HERE, [], ear.get_local_port()))
	door.clock = clock
	calls.add(door.write(HERE, 0, []))
	var turn_starts: float = now[0] + 60.0
	while now[0] < turn_starts + 60.0:
		calls.poll(0.1)
		door.poll(0.1)
		while ear.get_available_packet_count() > 0:
			ear.get_packet()
			friend_sent.append(now[0])
		now[0] += 0.1
	door.close()
	ear.close()
	var quiet: Callable = func(at: float) -> bool: return at < turn_starts
	var host_again: float = host_sent.filter(func(at: float) -> bool: return at >= turn_starts)[0] - turn_starts
	var friend_again: float = friend_sent.filter(func(at: float) -> bool: return at >= turn_starts)[0] - turn_starts
	assert_between(host_again, 35.0, 40.0, "a router forgets in 30 s, and two clocks are never quite the same")
	assert_between(friend_again - host_again, 5.0, 12.0, "and the friend after")
	assert_gt(host_sent.filter(quiet).size(), 200, "both call until then")
	assert_gt(friend_sent.filter(quiet).size(), 200)
	now[0] = turn_starts + HostCalls.TURN_S + 5.0
	host_sent.clear()
	calls.add(HouseNote.of(HouseNote.Kind.KNOCKS, OUTSIDE, [], 21345))
	for _i: int in 60:
		calls.poll(0.1)
	assert_between(host_sent.size(), 8, 14, "a message just pasted is called at once all the same, for three seconds")
	# Nobody came in for minutes. Whoever still waits is let in by the same turns.
	calls.houses.pop_front()
	calls.poll(HostCalls.OFTEN_FOR_S)
	assert_eq(calls.houses[0].state, HostCalls.State.UNANSWERED)
	turn_starts += HostCalls.TURN_S * 2.0
	now[0] = turn_starts
	host_sent.clear()
	while now[0] < turn_starts + 60.0:
		calls.poll(0.1)
		now[0] += 0.1
	assert_between(host_sent[0] - turn_starts, 35.0, 40.0, "the first call of the turn is still the host's, before the friend's")
	assert_between(host_sent.size(), 2, 4, "though not so often any more")


# --- addresses ----------------------------------------------------------------------------------------

func test_what_silence_means_on_the_way_back() -> void:
	_friend = EnetBackend.new()
	var plain := NetJoinTarget.at_address(SIX, 7780)
	assert_eq(_friend.silence_reason(plain), NetFailure.Reason.TIMED_OUT)
	plain.from_port = 21345
	assert_eq(_friend.silence_reason(plain), NetFailure.Reason.NO_ANSWER_OUTSIDE, "who came in by a message can send another")


func test_which_addresses_count_outside() -> void:
	for address: String in [SIX, "2a02:26f7::1", "2600::", "2001:4860:4860::8888"]:
		assert_true(NetPeers.is_public_six(address), address)
	for address: String in ["fe80::1", "fd00::1", "::1", "2002:c000:204::1", "2001:0:4136:e378::1", OUTSIDE, "::ffff:1.2.3.4", "casa"]:
		assert_false(NetPeers.is_public_six(address), address)
	var adapters: Array[Dictionary] = [
		{"name": "1", "friendly": "Ethernet", "addresses": ["192.168.1.70", "fe80::1", SIX, "2600::5"]},
		{"name": "2", "friendly": "Tailscale", "addresses": ["100.100.1.2", "2600::9"]},
	]
	assert_eq(NetPeers.own_six(adapters), PackedStringArray([SIX, "2600::5"]), "a VPN's are not the house's")
	assert_eq(NetPeers.plain_address("::ffff:203.0.113.5"), OUTSIDE)
	assert_eq(NetPeers.plain_address(SIX), SIX)


func test_the_router_is_looked_for_in_the_house_first() -> void:
	var shy := ShyRouter.new()
	var router := RouterPort.new()
	router.make_client = func() -> Object: return shy
	router.networks = func() -> PackedStringArray: return PackedStringArray(["10.0.0.4", "192.168.1.70", "172.16.0.9"])
	router.open(7780)
	assert_true(await wait_until(func() -> bool:
		router.poll()
		return router.state != RouterPort.State.ASKING, 5.0))
	assert_eq(shy.looked_on, PackedStringArray(["10.0.0.4", shy.home]))
	assert_eq([router.state, router.told_address], [RouterPort.State.REFUSED, OUTSIDE], "it opens nothing, and still tells the address")
	shy.home = "elsewhere"
	shy.looked_on.clear()
	router.open(7780)
	assert_true(await wait_until(func() -> bool:
		router.poll()
		return router.state != RouterPort.State.ASKING, 5.0))
	assert_eq(router.state, RouterPort.State.NO_ROUTER)
	assert_eq(shy.looked_on.size(), RouterPort.NETWORKS_TRIED, "nobody waits for more than two")
	shy.home = ""
	router.networks = func() -> PackedStringArray: return PackedStringArray()
	router.open(7780)
	assert_true(await wait_until(func() -> bool:
		router.poll()
		return router.state != RouterPort.State.ASKING, 5.0))
	assert_eq(router.state, RouterPort.State.REFUSED, "with no network known the system chooses")
	router.finish()


# --- Windows ------------------------------------------------------------------------------------------

func test_what_windows_rules_mean() -> void:
	assert_eq(WindowsDoor.judge(REFUSED, PROGRAM), WindowsDoor.State.SHUT)
	assert_eq(WindowsDoor.judge(REFUSED.replace("Action=Block", "Action=Allow"), PROGRAM), WindowsDoor.State.FREE)
	assert_eq(WindowsDoor.judge(REFUSED, "C:/Games/90 Millas.exe"), WindowsDoor.State.UNKNOWN, "another copy's rules")
	assert_eq(WindowsDoor.judge(REFUSED.replace("Active=TRUE", "Active=FALSE"), PROGRAM), WindowsDoor.State.UNKNOWN)
	assert_eq(WindowsDoor.judge(REFUSED.replace("Dir=In", "Dir=Out"), PROGRAM), WindowsDoor.State.UNKNOWN)
	assert_eq(WindowsDoor.judge(REFUSED.replace("Protocol=17", "Protocol=6"), PROGRAM), WindowsDoor.State.UNKNOWN, "the game is UDP")
	assert_eq(WindowsDoor.judge("", PROGRAM), WindowsDoor.State.UNKNOWN)
	var app: String = "App=C:\\Users\\José\\Downloads\\90 Millas\\90 Millas.exe|"
	var at_home: String = "x REG_SZ v2.33|Action=Allow|Active=TRUE|Dir=In|Protocol=17|Profile=Private|%s\n" % app
	assert_eq(WindowsDoor.judge(at_home + REFUSED, PROGRAM), WindowsDoor.State.SOME, "in at home, shut on the café's network")
	var anywhere: String = "x REG_SZ v2.33|Action=Allow|Active=TRUE|Dir=In|%s\n" % app
	assert_eq(WindowsDoor.judge(anywhere + REFUSED, PROGRAM), WindowsDoor.State.SOME)
	assert_eq(WindowsDoor.judge(at_home.replace("Private", "Public") + REFUSED, PROGRAM), WindowsDoor.State.SHUT, "a no wins over a yes")


func test_windows_is_read_beside_the_game() -> void:
	var door := WindowsDoor.new()
	assert_eq([door.state, WindowsDoor._read_rules("x.exe") if not OS.has_feature("windows") else ""], [WindowsDoor.State.UNKNOWN, ""], "another system has nothing to read")
	door.program = PROGRAM
	var asked: Array[String] = []
	door.read = func(file: String) -> String:
		asked.append(file)
		return REFUSED
	watch_signals(door)
	door.look()
	assert_true(await wait_until(func() -> bool:
		door.poll()
		return door.state != WindowsDoor.State.UNKNOWN, 5.0))
	assert_eq([door.state, asked], [WindowsDoor.State.SHUT, ["90 Millas.exe"] as Array[String]])
	door.look()
	door.finish()
	assert_signal_emit_count(door, "changed", 1, "the same again says nothing new")

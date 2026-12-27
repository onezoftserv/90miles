class_name NetPeers
extends RefCounted
## The ENet peer factory behind EnetBackend and the tests (coop-networking "Host and join",
## net-platform "Platform backend", review item 40): joined by IP; the host forwards UDP
## DEFAULT_PORT by hand, or has RouterPort ask the router. A platform backend (Steam, EOS, a console) is a NetBackend of
## its own and leaves this file alone. Autoloads hold no constants (core-services), so the
## numbers live here.

const DEFAULT_PORT: int = 7777
const MAX_PLAYERS: int = 4
const MAX_PORT: int = 65535
## coop-full-run: how long a silent connection lasts before ENet drops it (ENet's own minimum is
## 5 s). A peer that freezes for a few seconds (a busy machine, an island generated in the frame)
## is not a peer that left; past 15 s with nothing heard it is. Set on both ends of a connection.
const TIMEOUT_LIMIT: int = 32
const TIMEOUT_MIN_MS: int = 15000
const TIMEOUT_MAX_MS: int = 30000
const MAX_NAME_CHARS: int = 253
const NAME_CHARS: String = "abcdefghijklmnopqrstuvwxyz0123456789.-_"
## Network adapters that are not the home network: virtual machines, containers and VPNs. Their
## addresses are offered last, because a friend in the same house cannot reach most of them.
const SIDE_ADAPTERS: PackedStringArray = ["virtual", "vmware", "vmnet", "vbox", "vethernet", "hyper-v", "wsl",
		"docker", "veth", "virbr", "br-", "tun", "tap", "utun", "wg", "vpn", "tailscale", "zerotier", "hamachi",
		"radmin", "wireguard", "bluetooth"]

## What is wrong with a typed address (read_address()).
enum Slip { NONE, BLANK, PORT, ADDRESS }


## A server peer on `port` (0 picks a free one), or null. It takes MAX_PLAYERS clients, one more than
## a full party: a player whose game crashed connects again before the host has noticed and takes
## its player back; the session turns any other one away (coop-party-run).
static func create_server(port: int) -> MultiplayerPeer:
	if port < 0 or port > MAX_PORT:
		return null
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(port, MAX_PLAYERS) != OK:
		return null
	return peer


## A client peer connecting to `address`:`port`, or null for an address or port nobody can have.
## A name is looked up inside the call; EnetBackend looks it up first, without stopping the game.
## toc-toc: `from_port` is the port it goes out by, for a router that already waits for an answer there (0:
## whichever the system gives).
static func create_client(address: String, port: int, from_port: int = 0) -> MultiplayerPeer:
	if not is_valid_address(address, port):
		return null
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(address.strip_edges(), port, 0, 0, 0, from_port) != OK:
		return null
	set_lenient_timeout(peer.get_peer(1))
	return peer


## coop-full-run: `connection` is dropped only after TIMEOUT_MIN_MS to TIMEOUT_MAX_MS of silence.
static func set_lenient_timeout(connection: ENetPacketPeer) -> void:
	if connection != null:
		connection.set_timeout(TIMEOUT_LIMIT, TIMEOUT_MIN_MS, TIMEOUT_MAX_MS)


## me-estan-llamando: what was just said leaves now: this program may not get to the next frame.
static func send_now(line: MultiplayerPeer) -> void:
	var enet := line as ENetMultiplayerPeer
	if enet != null and enet.host != null:
		enet.host.flush()


## Whether `address`:`port` can be joined at all (a well-formed IP or name, port 1 to 65535).
static func is_valid_address(address: String, port: int) -> bool:
	return is_well_formed(address.strip_edges()) and port >= 1 and port <= MAX_PORT


## Whether `address` could be somebody: a whole IP, or a name. Digits and dots alone must be a
## whole IPv4 ("192.168.1" is a slip, not a name).
static func is_well_formed(address: String) -> bool:
	if address.is_empty() or address.length() > MAX_NAME_CHARS or address == "0.0.0.0":
		return false
	if is_ip(address):
		return true
	var has_letter: bool = false
	for i: int in address.length():
		var letter: String = address[i]
		if not NAME_CHARS.contains(letter.to_lower()):
			return false
		has_letter = has_letter or not "0123456789.-".contains(letter)
	return has_letter and not address.contains("..") and not address.begins_with(".") and not address.begins_with("-")


static func is_ip(address: String) -> bool:
	return address.is_valid_ip_address()


## toc-toc: a socket for both kinds of address writes an IPv4 as "::ffff:1.2.3.4": only "1.2.3.4" of it.
static func plain_address(address: String) -> String:
	return address.get_slice(":", address.get_slice_count(":") - 1) if address.contains(".") else address


## toc-toc: whether `address` is an IPv4 that one house of the internet can have: not one for inside a house, nor
## one that means many computers at once.
static func is_public_four(address: String) -> bool:
	return not address.contains(":") and is_ip(address) and not is_home_address(address) and address.get_slice(".", 0).to_int() in range(1, 224)


## toc-toc: whether `address` is an IPv6 that works across the internet: not one for the house (fe80, fd), nor
## one that only wraps an IPv4 (2002, and 2001:0 of Teredo).
static func is_public_six(address: String) -> bool:
	if not is_ip(address) or not address.contains(":") or address.contains("."):
		return false
	var bytes: PackedByteArray = HouseNote.bytes_of(address)
	return bytes[0] >> 5 == 1 and not (bytes[0] == 0x20 and (bytes[1] == 0x02 or (bytes[1] == 0x01 and bytes[2] == 0 and bytes[3] == 0)))


## toc-toc: this computer's IPv6 addresses that work across the internet, those of side adapters out.
static func own_six(interfaces: Array[Dictionary]) -> PackedStringArray:
	var found: PackedStringArray = []
	for adapter: Dictionary in interfaces:
		if _is_side("%s %s" % [adapter.get("name", ""), adapter.get("friendly", "")]):
			continue
		for address: String in adapter.get("addresses", []):
			if is_public_six(address) and not found.has(address):
				found.append(address)
	return found.slice(0, HouseNote.MAX_SIX)


## la-invitacion: what a host sends a friend, address and all; the join screen takes it pasted whole.
const INVITATION: String = "Ven a mi partida de 90 Millas (versión %s). Abre el juego, dale a «Unirse» y pega este mensaje entero: %s"


## The invitation to join at `spoken` (spoken_address()), with this copy's version. toc-toc: `word` is the
## house's own (HouseNote), for a host whose computer has more addresses than that one.
static func invitation(spoken: String, word: String = "") -> String:
	return Habla.t(INVITATION) % [NetVersion.version(), spoken if word.is_empty() else spoken + " " + word]


## toc-toc: a friend's answer to the host.
const KNOCK: String = "Toc, toc. Sirve diez minutos: copia este mensaje entero y, en tu juego, entra en «Desde otra casa» (si ya están de viaje, «Invitar» en el menú) y dale a «Pegar toc, toc»: %s"


static func knock(word: String) -> String:
	return Habla.t(KNOCK) % word


## la-invitacion: the last whole IPv4 in `text`, with its port when it has one: the address in a pasted
## invitation, whatever else came with it. "" when there is none.
static func find_address(text: String) -> String:
	var found: String = ""
	var word: String = ""
	for letter: String in text + " ":
		if "0123456789.:".contains(letter):
			word += letter
			continue
		word = word.rstrip(".:").lstrip(".:")
		if word.get_slice(":", 0).count(".") == 3 and is_ip(word.get_slice(":", 0)) and word.count(":") <= 1:
			found = word
		word = ""
	return found


## la-invitacion: whether `address` is one that only works inside a house or a private network: the
## ranges routers hand out, this computer itself, and the one internet companies share among clients.
static func is_home_address(address: String) -> bool:
	if not is_ip(address) or address.contains(":"):
		return false
	var second: int = address.get_slice(".", 1).to_int()
	return address.begins_with("192.168.") or address.begins_with("10.") or address.begins_with("127.") \
			or address.begins_with("169.254.") or (address.begins_with("172.") and second >= 16 and second <= 31) \
			or (address.begins_with("100.") and second >= 64 and second <= 127)


## la-invitacion: whether `address` looks like one of the network this computer is on, given its `own`
## addresses. Two houses may use the same numbers, so true is no proof.
static func shares_network(address: String, own: PackedStringArray) -> bool:
	var parts: int = 3 if address.begins_with("192.168.") else 2
	for mine: String in own:
		if mine.split(".").slice(0, parts) == address.split(".").slice(0, parts):
			return true
	return false


## Reads what a player typed or pasted: {address, port, has_port, slip}. A text with more than an address
## in it (an invitation) is read for the address it holds. The port is DEFAULT_PORT unless
## given; an IPv6 takes one only in brackets ("[fe80::1]:7780"). `slip` is NONE when it can be tried.
static func read_address(text: String) -> Dictionary:
	var trimmed := text.strip_edges()
	# toc-toc: a house's word that came alone tells its address too, and must not pass for a computer's name.
	var word: HouseNote = HouseNote.find(trimmed) if find_address(trimmed).is_empty() else null
	if word != null:
		trimmed = spoken_address(word.four, word.port) if word.kind == HouseNote.Kind.INVITES else ""
	if trimmed.contains(" ") or trimmed.contains("\n"):
		var held: String = find_address(trimmed)
		trimmed = held if not held.is_empty() else trimmed
	trimmed = _as_meant(trimmed)
	var address := trimmed
	var port_text: String = ""
	var has_port: bool = false
	if trimmed.begins_with("[") and trimmed.contains("]"):
		address = trimmed.substr(1, trimmed.find("]") - 1)
		var rest := trimmed.substr(trimmed.find("]") + 1)
		has_port = not rest.is_empty()
		port_text = rest.substr(1) if rest.begins_with(":") else rest
	elif trimmed.count(":") == 1:
		address = trimmed.get_slice(":", 0).strip_edges()
		port_text = trimmed.get_slice(":", 1).strip_edges()
		has_port = true
	var port: int = DEFAULT_PORT
	if has_port:
		if not port_text.is_valid_int() or port_text.to_int() < 1 or port_text.to_int() > MAX_PORT:
			return {"address": address, "port": DEFAULT_PORT, "has_port": true, "slip": Slip.PORT}
		port = port_text.to_int()
	if address.is_empty():
		return {"address": "", "port": port, "has_port": has_port, "slip": Slip.BLANK}
	return {"address": address, "port": port, "has_port": has_port, "slip": Slip.NONE if is_well_formed(address) else Slip.ADDRESS}


# quien-toca: the number pad of a Spanish keyboard types a comma where an address has a dot, and Shift missed
# on the colon leaves a semicolon. Numbers alone are read as they were meant; anything else is left as typed.
static func _as_meant(typed: String) -> String:
	for letter: String in typed:
		if not "0123456789.,:;".contains(letter):
			return typed
	return typed.replace(",", ".").replace(";", ":")


## "address:port", or only the address on DEFAULT_PORT: what a host reads out to a friend, and what
## the join screen takes.
static func spoken_address(address: String, port: int) -> String:
	if port == DEFAULT_PORT or port <= 0:
		return address
	return ("[%s]:%d" if address.contains(":") else "%s:%d") % [address, port]


## The local port a server peer is bound to (0 if unknown).
static func bound_port(peer: MultiplayerPeer) -> int:
	var enet := peer as ENetMultiplayerPeer
	if enet == null or enet.host == null:
		return 0
	return enet.host.get_local_port()


## The LAN IPv4 addresses worth showing in the host's lobby (no loopback, no link-local), the one a
## friend on the same network most likely needs first. `interfaces` is IP.get_local_interfaces().
static func lan_addresses(interfaces: Array[Dictionary]) -> PackedStringArray:
	var ranked: Array[Array] = []
	for adapter: Dictionary in interfaces:
		var label: String = ("%s %s" % [adapter.get("name", ""), adapter.get("friendly", "")]).to_lower()
		for address: String in adapter.get("addresses", []):
			if not is_ip(address) or address.contains(":") or address.begins_with("127.") \
					or address.begins_with("169.254.") or address == "0.0.0.0":
				continue
			ranked.append([_distance(label, address), address])
	# Same rank: by text, so the order never depends on the machine's.
	ranked.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] if a[0] != b[0] else String(a[1]) < String(b[1]))
	var shown: PackedStringArray = []
	for row: Array in ranked:
		if not shown.has(row[1]):
			shown.append(row[1])
	return shown


## The networks this computer or phone is on, as the engine lists them.
static func adapters() -> Array[Dictionary]:
	return IP.get_local_interfaces()


## toc-toc: this computer's addresses in the house itself, for whoever looks for its router: no VPN's and no
## virtual machine's.
static func house_addresses() -> PackedStringArray:
	var house: Array[Dictionary] = adapters().filter(func(adapter: Dictionary) -> bool:
		return not _is_side("%s %s" % [adapter.get("name", ""), adapter.get("friendly", "")]))
	return lan_addresses(PhoneNet.without_mobile(house) if TouchNames.on else house)


## This computer's addresses on its networks. On a phone (hospeda-el-telefono), not the mobile network's.
static func own_addresses() -> PackedStringArray:
	var found: Array[Dictionary] = adapters()
	return lan_addresses(PhoneNet.without_mobile(found) if TouchNames.on else found)


# How unlikely `address` is to be the house's network: routers give 192.168.x, then 10.x, then
# 172.16-31.x (what containers use too); a side adapter's address comes after all of them.
static func _distance(label: String, address: String) -> int:
	var rank: int = 3
	if address.begins_with("192.168."):
		rank = 0
	elif address.begins_with("10."):
		rank = 1
	elif address.begins_with("172.") and address.get_slice(".", 1).to_int() in range(16, 32):
		rank = 2
	return rank + 10 if _is_side(label) else rank


static func _is_side(label: String) -> bool:
	for word: String in SIDE_ADAPTERS:
		if label.to_lower().contains(word):
			return true
	return false

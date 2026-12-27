class_name RouterPort
extends RefCounted
## abrir-por-internet (net-platform "Opening the router's port"): asks the house's router, over UPnP, to
## let the host's UDP port in from the internet, and to close it again. Nothing is asked until open() is
## called. The router can take seconds to answer, so each question runs on a thread and poll() takes the
## answer; close() and open() may come at any time and the last one wins. The port is opened for LEASE_S
## and renewed while the game hosts, so a game that dies leaves nothing open for long, except on a router
## that only opens ports for good.

signal changed

## NO_ROUTER: nobody answered, or the router has UPnP off. SHARED: the router's own address is not public,
## so nobody outside can reach it: it is behind another, which may be in this house or the company's.
enum State { CLOSED, ASKING, OPEN, NO_ROUTER, REFUSED, SHARED }

## Godot looks for four kinds of router, this long each, before it says that there is none.
const SEARCH_MS: int = 1500
const LEASE_S: int = 7200
const RENEW_AFTER_S: float = 3000.0
## How many outside ports are tried when the first ones are taken by another computer of the house.
const PORTS_TRIED: int = 5
## toc-toc: the networks of this computer the router is looked for on, the house's likeliest first.
const NETWORKS_TRIED: int = 2
const NAME_IN_ROUTER: String = "90 Millas"

var state: State = State.CLOSED
## What friends outside write, once OPEN. The address is "" when the router does not tell it.
var address: String = ""
var outside_port: int = 0
## toc-toc: the public address the router told, also when it opened nothing; "" when it told none.
var told_address: String = ""
## Makes what talks to the router. Tests replace it.
var make_client: Callable = func() -> Object: return UPNP.new()
## This computer's addresses in the house, the likeliest first. Tests replace it.
var networks: Callable = NetPeers.house_addresses

# The port the host wants open (0: none), and the one the router holds open for it.
var _wanted: int = 0
var _held: int = 0
var _held_since_s: float = 0.0
# The address told as it was opened, for whoever closes and opens again while the router renews it.
var _held_address: String = ""
var _lease_s: int = 0
# The port the question on the thread is about.
var _asked: int = 0
var _thread: Thread = null
var _client: Object = null


## Asks the router to let UDP `port` in.
func open(port: int) -> void:
	if port <= 0 or (port == _wanted and (state == State.OPEN or state == State.ASKING)):
		return
	_wanted = port
	_become(State.ASKING)
	_next()


## Asks the router to stop. Safe with nothing open.
func close() -> void:
	_wanted = 0
	_become(State.CLOSED)
	_next()


## Every frame: takes the router's answer, and asks again before the time given runs out.
func poll() -> void:
	if _thread != null and _thread.is_alive():
		return
	if _thread != null:
		_take(_thread.wait_to_finish())
		_thread = null
	_next()


## The game is closing: waits for the router and leaves nothing open.
func finish() -> void:
	close()
	while _thread != null:
		_take(_thread.wait_to_finish())
		_thread = null
		_next()


func _next() -> void:
	if _thread != null:
		return
	if _held > 0 and _held != _wanted:
		_ask(_remove.bind(_client, outside_port))
	elif _held > 0 and _lease_s > 0 and Time.get_unix_time_from_system() - _held_since_s >= RENEW_AFTER_S:
		_ask(_renew.bind(_client, outside_port, _held))
	elif _held == 0 and _wanted > 0:
		_client = make_client.call()
		_ask(_find.bind(_client, _wanted, networks.call() as PackedStringArray))


func _ask(question: Callable) -> void:
	_asked = _wanted
	_thread = Thread.new()
	_thread.start(question)


# {open: true, address, port, lease_s} or {open: false, state, address}; only {open} after a renewal or a closing.
func _take(answer: Dictionary) -> void:
	told_address = answer.get("address", told_address)
	if not answer["open"]:
		_held = 0
		outside_port = 0
	else:
		_held_since_s = Time.get_unix_time_from_system()
		if answer.has("port"):
			_held = _asked
			outside_port = answer["port"]
			_lease_s = answer["lease_s"]
			_held_address = answer["address"]
	# Somebody closed it, or asked for another, while the router was answering.
	if _wanted == 0 or _wanted != _asked:
		return
	if answer["open"]:
		address = _held_address
		_become(State.OPEN)
	elif answer.has("state"):
		_wanted = 0
		_become(answer["state"])


func _become(next: State) -> void:
	if next != State.OPEN:
		address = ""
	if next == state:
		return
	state = next
	changed.emit()


# On the thread, from here down.

static func _find(client: Object, port: int, on_networks: PackedStringArray) -> Dictionary:
	if not _discover(client, on_networks):
		return {"open": false, "state": State.NO_ROUTER}
	var gateway: Object = client.call(&"get_gateway")
	if gateway == null:
		return {"open": false, "state": State.SHARED if _has_no_public_address(client) else State.NO_ROUTER}
	var seen: String = client.call(&"query_external_address")
	if not seen.is_empty() and NetPeers.is_home_address(seen):
		return {"open": false, "state": State.SHARED}
	for outside: int in range(port, mini(port + PORTS_TRIED, NetPeers.MAX_PORT + 1)):
		for lease_s: int in [LEASE_S, 0]:
			var said: int = client.call(&"add_port_mapping", outside, port, NAME_IN_ROUTER, "UDP", lease_s)
			if said == UPNP.UPNP_RESULT_SUCCESS:
				return {"open": true, "address": seen, "port": outside, "lease_s": lease_s}
			if said == UPNP.UPNP_RESULT_CONFLICT_WITH_OTHER_MAPPING:
				break
			# Some routers only open a port for good, and not all of them say so.
			if lease_s == 0:
				return {"open": false, "state": State.REFUSED, "address": seen}
	return {"open": false, "state": State.REFUSED, "address": seen}


# toc-toc: left to itself the search goes out by one network only, the one the computer uses for the internet,
# and with a VPN on that is not the house's.
static func _discover(client: Object, on_networks: PackedStringArray) -> bool:
	for network: String in (on_networks.slice(0, NETWORKS_TRIED) if not on_networks.is_empty() else PackedStringArray([""])):
		client.set(&"discover_multicast_if", network)
		if client.call(&"discover", SEARCH_MS) == UPNP.UPNP_RESULT_SUCCESS:
			return true
	return false


# A router that answers but whose own address is a private one is no gateway to Godot, which marks it
# as disconnected.
static func _has_no_public_address(client: Object) -> bool:
	for i: int in client.call(&"get_device_count") as int:
		var device: Object = client.call(&"get_device", i)
		if device.get(&"igd_status") == UPNPDevice.IGD_STATUS_DISCONNECTED:
			return true
	return false


static func _renew(client: Object, outside: int, port: int) -> Dictionary:
	# A router that does not answer now is asked again at the next turn, before the time runs out.
	client.call(&"add_port_mapping", outside, port, NAME_IN_ROUTER, "UDP", LEASE_S)
	return {"open": true}


static func _remove(client: Object, outside: int) -> Dictionary:
	client.call(&"delete_port_mapping", outside, "UDP")
	return {"open": false}

class_name EnetBackend
extends NetBackend
## The default backend (net-platform "Platform backend"): ENet over UDP through NetPeers, joined
## by IP. It answers inside every call, so hosting and joining are ready before they return, except
## for a join by name: the name is looked up behind the game, and poll() answers once it is known.

## Launch argument for a join from outside the game: --connect=<address[:port]>.
const LAUNCH_FLAG: String = "--connect="
## ENet's packet throttle on each client connection (intent-delivery "Unreliable traffic is not
## thinned on a lossless link", owner decision Q2): ENet's default interval and acceleration and
## no deceleration, so the throttle never falls and never drops an intent or a host state.
const THROTTLE_INTERVAL_MS: int = 5000
const THROTTLE_ACCELERATION: int = 2
const THROTTLE_DECELERATION: int = 0

# The join waiting for its name to be looked up, and the lookup's ticket.
var _asking: NetRequest
var _lookup: int = IP.RESOLVER_INVALID_ID
var _router := RouterPort.new()


## OK for an address target the join screen would accept (not blank, port 1 to 65535).
func check_target(target: NetJoinTarget) -> Error:
	if target == null or not target.is_address():
		return ERR_INVALID_PARAMETER
	return OK if NetPeers.is_valid_address(target.address, target.port) else ERR_INVALID_PARAMETER


func host(request: NetRequest, port: int) -> void:
	var peer := NetPeers.create_server(port)
	if peer == null:
		request.fail(NetFailure.Reason.PORT_UNAVAILABLE, [port])
		return
	keep_throttle_open(peer)
	var info := NetHostInfo.new()
	info.port = NetPeers.bound_port(peer)
	info.addresses = NetPeers.lan_addresses(IP.get_local_interfaces())
	request.succeed(peer, info)


## Keeps ENet's packet throttle open, and the timeout lenient (NetPeers.set_lenient_timeout), on every
## client connection the server `peer` accepts from
## now on. It is set the moment each client connects, before the join's reliable traffic:
## deceleration 0 only stops falls, so set any later it would leave a fall from the join in place
## for up to an interval (intent-delivery design.md, "When to open it"). ENet passes the setting
## to the client, so the client's intents to the host stay open too. NetHarness uses it as well.
static func keep_throttle_open(peer: MultiplayerPeer) -> void:
	var enet := peer as ENetMultiplayerPeer
	if enet != null:
		# A weak reference, so the peer's own signal does not keep the peer alive.
		enet.peer_connected.connect(_open_throttle.bind(weakref(enet)))


static func _open_throttle(peer_id: int, server: WeakRef) -> void:
	var enet := server.get_ref() as ENetMultiplayerPeer
	if enet == null:
		return
	var connection: ENetPacketPeer = enet.get_peer(peer_id)
	if connection != null:
		connection.throttle_configure(THROTTLE_INTERVAL_MS, THROTTLE_ACCELERATION, THROTTLE_DECELERATION)
		# coop-full-run: the host's end of the connection is as patient as the client's.
		NetPeers.set_lenient_timeout(connection)


func join(request: NetRequest) -> void:
	if check_target(request.target) != OK:
		request.fail(NetFailure.Reason.INVALID_TARGET)
		return
	var address: String = request.target.address.strip_edges()
	if NetPeers.is_ip(address):
		_connect(request, address)
		return
	_forget_lookup()
	_asking = request
	_lookup = IP.resolve_hostname_queue_item(address)
	if _lookup == IP.RESOLVER_INVALID_ID:
		_asking = null
		request.fail(NetFailure.Reason.NAME_UNKNOWN)


## la-invitacion: a house's address tried from another network can never answer, and a public one needs the
## host's router.
func silence_reason(target: NetJoinTarget) -> NetFailure.Reason:
	if target == null or not NetPeers.is_ip(target.address) or target.address.contains(":"):
		return NetFailure.Reason.TIMED_OUT
	if not NetPeers.is_home_address(target.address):
		return NetFailure.Reason.NO_ANSWER_OUTSIDE
	if target.address.begins_with("127.") or NetPeers.shares_network(target.address, own_addresses()):
		return NetFailure.Reason.TIMED_OUT
	return NetFailure.Reason.HOME_ADDRESS


## This computer's addresses on its networks.
func own_addresses() -> PackedStringArray:
	return NetPeers.lan_addresses(IP.get_local_interfaces())


func router_port() -> RouterPort:
	return _router


func quit() -> void:
	_forget_lookup()
	_router.finish()


## Answers the join by name once its address is known.
func poll(_delta: float) -> void:
	_router.poll()
	if _asking == null:
		return
	var state: IP.ResolverStatus = IP.get_resolve_item_status(_lookup)
	if state == IP.RESOLVER_STATUS_WAITING:
		return
	var request := _asking
	var address: String = IP.get_resolve_item_address(_lookup) if state == IP.RESOLVER_STATUS_DONE else ""
	_forget_lookup()
	if address.is_empty():
		request.fail(NetFailure.Reason.NAME_UNKNOWN)
	else:
		_connect(request, address)


## Forgets a name still being looked up (the join was cancelled) and closes the port in the router.
func leave() -> void:
	_forget_lookup()
	_router.close()


func _forget_lookup() -> void:
	if _lookup != IP.RESOLVER_INVALID_ID:
		IP.erase_resolve_item(_lookup)
	_lookup = IP.RESOLVER_INVALID_ID
	_asking = null


func _connect(request: NetRequest, address: String) -> void:
	var peer := NetPeers.create_client(address, request.target.port)
	if peer == null:
		request.fail(NetFailure.Reason.UNREACHABLE)
		return
	request.succeed(peer)


## The first --connect= argument, read with the join screen's rules (port 7777 unless given, 1 to
## 65535, address not blank); null when there is none or it is not valid.
func launch_target(args: PackedStringArray) -> NetJoinTarget:
	for arg: String in args:
		if not arg.begins_with(LAUNCH_FLAG):
			continue
		var read: Dictionary = NetPeers.read_address(arg.substr(LAUNCH_FLAG.length()))
		if read["slip"] != NetPeers.Slip.NONE:
			return null
		return NetJoinTarget.at_address(read["address"], read["port"])
	return null

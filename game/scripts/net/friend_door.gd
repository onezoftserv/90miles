class_name FriendDoor
extends RefCounted
## toc-toc (net-platform "Both ends call"), the friend's end: one UDP port of this computer, from which the
## host's house is called while the host's own call is waited for. The first packet with this door's secret
## tells which address and port really reach the host; the game joins there from the same port.

## Ports nobody has a fixed use for. Another one each time, so two friends in one house do not ask their
## router for the same. They end before 32768, where Linux and Android begin to hand out ports (Windows, at
## 49152): in the middle of a cut the friend's port belongs to nobody, and they come back by it.
const FIRST_PORT: int = 20000
const PORTS: int = 12000
const TRIES: int = 12
## How long the friend waits for the host to paste the message.
const WAIT_S: float = 600.0

var port: int = 0
## What the host's invitation said.
var house: HouseNote
## This end's answer, once written.
var note: HouseNote
## Where the host was heard: "" until then.
var found_address: String = ""
var found_port: int = 0
## The clock of the turns (HostCalls.TURN_S). Tests replace it.
var clock: Callable = Time.get_unix_time_from_system

var _socket: PacketPeerUDP = null
var _next_s: float = 0.0
var _since_s: float = 0.0


## A door at `host_house` on a free port, or null when none can be had.
static func open(host_house: HouseNote) -> FriendDoor:
	var door := FriendDoor.new()
	door.house = host_house
	# Dice of its own: with the shared ones set to a number, as the tests do, every game would want the same port.
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	for _i: int in TRIES:
		var socket := PacketPeerUDP.new()
		var wanted: int = FIRST_PORT + dice.randi() % PORTS
		if socket.bind(wanted) == OK:
			door._socket = socket
			door.port = wanted
			return door
	return null


## Writes the answer: this house's public address ("" when not known), and the port as it is seen outside.
func write(public: String, outside_port: int, own_six: PackedStringArray) -> HouseNote:
	_since_s = 0.0
	note = HouseNote.of(HouseNote.Kind.KNOCKS, public, own_six, outside_port if outside_port > 0 else port)
	return note


## Calls and listens. True once the host was heard; the port is free again then, for the join.
func poll(delta: float) -> bool:
	if _socket == null or note == null:
		return not found_address.is_empty()
	while _socket.get_available_packet_count() > 0:
		var heard: PackedByteArray = _socket.get_packet()
		if heard != HostCalls.ring(note.secret):
			continue
		found_address = NetPeers.plain_address(_socket.get_packet_ip())
		found_port = _socket.get_packet_port()
		close()
		return true
	_since_s += delta
	_next_s -= delta
	if _next_s <= 0.0 and not HostCalls.is_quiet(clock.call(), HostCalls.FRIEND_AGAIN_S, _since_s):
		_next_s = HostCalls.OFTEN_S
		for address: String in house.addresses():
			if address.contains(":") and note.six.is_empty():
				continue
			if _socket.set_dest_address(address, house.port) == OK:
				_socket.put_packet(HostCalls.RING)
	return false


func is_open() -> bool:
	return _socket != null


func close() -> void:
	if _socket != null:
		_socket.close()
	_socket = null

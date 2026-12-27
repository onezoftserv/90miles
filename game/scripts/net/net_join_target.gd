class_name NetJoinTarget
extends RefCounted
## Where to join, opaque to the shell (net-platform "Platform backend"): an address and port for
## ENet, or a platform token (a Steam lobby id, an EOS product user id, a console session id).
## `label` is what the join screen shows while it connects.

var address: String = ""
var port: int = 0
var token: String = ""
var label: String = ""
## toc-toc: the port this computer goes out by, 0 for whichever the system gives.
var from_port: int = 0
## toc-toc: the port that waits for the host's call, for a join that begins with it; null for any other.
var door: FriendDoor = null
## toc-toc: this computer's own router opened `from_port` for this game: asked again for the way back in.
var by_router: bool = false


## An ENet target; its label is "address:port".
static func at_address(host_address: String, host_port: int) -> NetJoinTarget:
	var target := NetJoinTarget.new()
	target.address = host_address.strip_edges()
	target.port = host_port
	target.label = "%s:%d" % [target.address, host_port]
	return target


## A platform target: the backend reads `platform_token`; the player sees `shown_label`.
static func with_token(platform_token: String, shown_label: String) -> NetJoinTarget:
	var target := NetJoinTarget.new()
	target.token = platform_token
	target.label = shown_label
	return target


## toc-toc: a target nobody has the address of yet: `door` hears it from the host's call.
static func at_door(open_door: FriendDoor, shown_label: String) -> NetJoinTarget:
	var target := NetJoinTarget.new()
	target.door = open_door
	target.from_port = open_door.port
	target.label = shown_label
	return target


## True for an address target (no platform token).
func is_address() -> bool:
	return token.is_empty()

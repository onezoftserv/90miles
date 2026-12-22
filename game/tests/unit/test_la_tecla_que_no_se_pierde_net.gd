extends GutTest
## la-tecla-que-no-se-pierde, over ENet on localhost with a host and a client (NetHarness): the host
## stands still for two seconds, more than the time its limits let a client catch up on. The client's
## messages of those seconds reach it all at once (the test holds them and hands them over together),
## and what the client pressed in the part the host refuses still counts, once.

const FROZEN_FRAMES: int = 120
## Inside the part of the backlog the host refuses: past the 75 frames of slack, before the newest 8.
const LOST_FROM: int = 90
const LOST_TO: int = 96
const TIMEOUT_S: float = 5.0

var net: NetHarness
var client: CoopSession
var mine: PlayerBody
var copy: PlayerBody
var frozen: bool = false
var held_back: Array[Array] = []


func before_each() -> void:
	net = NetHarness.new(self)
	frozen = false
	held_back.clear()


func after_each() -> void:
	net.teardown()


func _pair() -> bool:
	net.add_host()
	client = await net.join()
	assert_not_null(client)
	if client == null:
		return false
	net.silence_input()
	mine = net.own_body(client)
	copy = net.sessions[0].body(net.peer_id(client))
	mine.net._send = func(intents: Array[PendingIntent]) -> void:
		if frozen:
			held_back.append(intents)
		else:
			client.send_intents(intents)
	return true


func _hold(down: bool) -> void:
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, down)


# The host's freeze: `held_at(frame)` says whether the client's button is down in each frame of it.
func _freeze(held_at: Callable) -> void:
	frozen = true
	for frame: int in FROZEN_FRAMES:
		_hold(held_at.call(frame))
		await wait_physics_frames(1)
	frozen = false
	for intents: Array[PendingIntent] in held_back:
		client.send_intents(intents)
	held_back.clear()


# A rope at the client's feet, lying there on the host.
func _rope() -> void:
	net.sessions[0].spawn_pickup(&"rope", 1, copy.position)


func _ropes() -> int:
	return copy.inventory.count_id(&"rope")


func test_a_tap_made_while_the_host_stood_still_takes_the_rope() -> void:
	if not await _pair():
		return
	_rope()
	await _freeze(func(frame: int) -> bool: return frame >= LOST_FROM and frame < LOST_TO)
	assert_true(await wait_until(func() -> bool: return _ropes() == 1, TIMEOUT_S), "the tap took it")


func test_a_release_and_a_new_press_are_a_new_press() -> void:
	if not await _pair():
		return
	_hold(true)
	await wait_physics_frames(20)
	assert_true(copy.intent.interact_held, "the host has the button down")
	_rope()
	await _freeze(func(frame: int) -> bool: return frame < LOST_FROM or frame >= LOST_TO)
	assert_true(await wait_until(func() -> bool: return _ropes() == 1, TIMEOUT_S), "the second press took it")


func test_a_button_held_all_through_is_no_new_press() -> void:
	if not await _pair():
		return
	_hold(true)
	await wait_physics_frames(20)
	_rope()
	await _freeze(func(_frame: int) -> bool: return true)
	await wait_physics_frames(60)
	assert_eq(_ropes(), 0, "holding takes nothing new")


func test_one_tap_takes_one_thing() -> void:
	if not await _pair():
		return
	_rope()
	_rope()
	await _freeze(func(frame: int) -> bool: return frame >= LOST_FROM and frame < LOST_TO)
	await wait_physics_frames(60)
	assert_eq(_ropes(), 1)


# One offline player: the host's own input is never refused, and a tap is one press as ever.
func test_solo_tap_takes_one_thing() -> void:
	net.add_host()
	net.silence_input()
	mine = net.own_body(net.sessions[0])
	copy = mine
	_rope()
	_rope()
	_hold(true)
	await wait_physics_frames(5)
	_hold(false)
	await wait_physics_frames(5)
	assert_eq(_ropes(), 1)

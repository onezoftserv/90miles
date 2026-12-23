extends GutTest
## donde-ibas over a real connection (coop-networking "Intent delivery"): the line between a client and
## the host is cut for a while, both ways, and the client's player walks on. When it is back nobody is
## thrown: the host walks the friend to where they were going.

const EAST := Vector2.RIGHT
const TILE: float = 16.0
const TIMEOUT_S: float = 5.0
const MAX_THROW_PX: float = 0.01

var net: NetHarness
var client: CoopSession
var mine: PlayerBody
var copy: PlayerBody
var thrown: float = 0.0


func before_each() -> void:
	net = NetHarness.new(self)
	thrown = 0.0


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
	return true


# Nothing passes, either way, for `frames`; the player does `each.call(frame)` in each of them.
func _cut(frames: int, each: Callable) -> void:
	var sync := mine.get_node(^"StateSync") as MultiplayerSynchronizer
	sync.synchronized.disconnect(mine.net.apply_host_state)
	mine.net._send = func(_intents: Array[PendingIntent]) -> void: pass
	for frame: int in frames:
		each.call(frame)
		await get_tree().physics_frame
	mine.net._send = client.send_intents
	sync.synchronized.connect(func() -> void:
		var before: Vector2 = mine.position
		mine.net.apply_host_state()
		thrown = maxf(thrown, mine.position.distance_to(before)))


func _walk(_frame: int) -> void:
	mine.intent = MoveIntent.create(EAST)


func test_a_second_without_a_line_throws_nobody() -> void:
	if not await _pair():
		return
	await _cut(60, _walk)
	var walked: Vector2 = mine.position
	assert_gt(walked.x - copy.position.x, 3.0 * TILE, "the client's player walked on")
	mine.intent = MoveIntent.new()
	assert_true(await wait_until(func() -> bool: return copy.position == mine.position, TIMEOUT_S), "the host walked them there")
	await wait_seconds(0.2)
	assert_lt(thrown, MAX_THROW_PX)


func test_two_seconds_of_turning_a_stick_throw_nobody_either() -> void:
	if not await _pair():
		return
	await _cut(115, func(frame: int) -> void: mine.intent = MoveIntent.create(Vector2.from_angle(float(frame) * 0.02)))
	mine.intent = MoveIntent.new()
	assert_true(await wait_until(func() -> bool: return copy.position == mine.position, TIMEOUT_S))
	await wait_seconds(0.2)
	assert_lt(thrown, MAX_THROW_PX)


func test_a_longer_cut_stands_the_player_and_throws_nobody() -> void:
	if not await _pair():
		return
	await _cut(180, _walk)
	assert_true(mine.net.waits_for_host())
	mine.intent = MoveIntent.new()
	assert_true(await wait_until(func() -> bool: return copy.position == mine.position, TIMEOUT_S))
	await wait_seconds(0.2)
	assert_lt(thrown, MAX_THROW_PX)
	assert_almost_eq(mine.position.x - copy.position.x, 0.0, 0.01)


# Only the way to the host is dead: its word goes on coming.
func test_a_second_nobody_hears_throws_nobody() -> void:
	if not await _pair():
		return
	var sync := mine.get_node(^"StateSync") as MultiplayerSynchronizer
	sync.synchronized.disconnect(mine.net.apply_host_state)
	sync.synchronized.connect(func() -> void:
		var before: Vector2 = mine.position
		mine.net.apply_host_state()
		thrown = maxf(thrown, mine.position.distance_to(before)))
	mine.net._send = func(_intents: Array[PendingIntent]) -> void: pass
	for frame: int in 60:
		mine.intent = MoveIntent.create(Vector2.from_angle(float(frame) * 0.02))
		await get_tree().physics_frame
	mine.net._send = client.send_intents
	for frame: int in 30:
		mine.intent = MoveIntent.create(Vector2.from_angle(1.2 + float(frame) * 0.02))
		await get_tree().physics_frame
	mine.intent = MoveIntent.new()
	assert_true(await wait_until(func() -> bool: return copy.position == mine.position, TIMEOUT_S), "the host walked them there")
	await wait_seconds(0.2)
	assert_lt(thrown, MAX_THROW_PX)


# The raft reaches the shore while the line is cut: what was walked on its deck is not walked on the beach.
func test_steps_on_the_raft_are_not_walked_on_the_next_island() -> void:
	if not await _pair():
		return
	mine.net._send = func(_intents: Array[PendingIntent]) -> void: pass
	for frame: int in 110:
		_walk(frame)
		await get_tree().physics_frame
	var beach := Vector2(320.0, 160.0)
	IslandArrival.land(copy, beach, copy.terrain)
	# The line is back, and the client has not heard yet that it landed: it walks until it has no room for
	# one more untold step.
	mine.net._send = client.send_intents
	for frame: int in 70:
		_walk(frame)
		await get_tree().physics_frame
	assert_eq(copy.position, beach, "still where they were set down")
	IslandArrival.land(mine, beach, mine.terrain)
	for frame: int in 30:
		_walk(frame)
		await get_tree().physics_frame
	mine.intent = MoveIntent.new()
	assert_true(await wait_until(func() -> bool: return copy.position == mine.position, TIMEOUT_S))
	assert_almost_eq((mine.position.x - beach.x) / TILE, 30.0 * 4.0 / 60.0, 0.2, "the beach's own steps, and no other")


# One offline player: no message, no backlog, one intent a frame as ever.
func test_alone_there_is_no_line_to_lose() -> void:
	net.add_host()
	net.silence_input()
	mine = net.own_body(net.sessions[0])
	var from: float = mine.position.x
	for frame: int in 30:
		_walk(frame)
		await get_tree().physics_frame
	mine.intent = MoveIntent.new()
	assert_almost_eq((mine.position.x - from) / TILE, 30.0 * 4.0 / 60.0, 0.15)
	assert_eq(mine.net.buffer.size(), 0)

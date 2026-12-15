extends GutTest
## el-rastro "El rastro" over the wire (tasks.md 4.1): the host follows the island's trail and tells
## each client through `receive_state` on a real connection, step by step, at its end and when a
## squall washes it away; a joiner gets the trail as far as it has been followed; a call that did
## not come from the host is dropped, and a count past the trail's marks is held to them.

const TIMEOUT_S: float = 5.0
const DAY := DataEnums.DayPhase.DAY

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


# The same straight trail on every peer, as the layout would give it: marks down column 3 at rows 4,
# 8 and 12, the end at row 16. A catch with no world brings nothing out.
static func _plan() -> TrailKeeper.Plan:
	var plan := TrailKeeper.Plan.new()
	plan.kind = TrailKeeper.End.CATCH
	plan.marks = [Vector2i(3, 4), Vector2i(3, 8), Vector2i(3, 12)] as Array[Vector2i]
	plan.end = Vector2i(3, 16)
	return plan


# The session's keeper, as the island's spawner furnishes it. No world: the test steps the host's.
static func _furnish(session: CoopSession) -> TrailKeeper:
	var keeper := TrailKeeper.new()
	keeper.name = TrailKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, null, _plan())
	return keeper


static func _keeper(session: CoopSession) -> TrailKeeper:
	return session.get_node(NodePath(TrailKeeper.NAME)) as TrailKeeper


# The host's player stands at `cell` and the host steps its keeper once.
func _walk_to(host: CoopSession, cell: Vector2i, weather: StringName = &"clear") -> void:
	var body := host.body(1)
	body.global_position = CreatureNav.center_of(cell)
	_keeper(host).step(0.1, [body] as Array[PlayerBody], DAY, weather)


# A client whose keeper is furnished before it connects, so the host's messages find it.
func _join() -> CoopSession:
	return await net.join(func(session: CoopSession) -> void: _furnish(session))


func test_a_client_follows_the_hosts_trail_mark_by_mark_to_its_end() -> void:
	var host := net.add_host(func(session: CoopSession) -> void: _furnish(session))
	var client := await _join()
	assert_not_null(client, "the client joins")
	if client == null:
		return
	var theirs := _keeper(client)
	var changes: Array[int] = [0]
	theirs.trail_changed.connect(func() -> void: changes[0] += 1)
	assert_eq(theirs.revealed, 1, "the first mark is there to be seen")
	_walk_to(host, Vector2i(3, 4))
	assert_eq(_keeper(host).revealed, 2)
	assert_true(await wait_until(func() -> bool: return theirs.revealed == 2, TIMEOUT_S), "the client finds the second mark")
	_walk_to(host, Vector2i(3, 8))
	assert_true(await wait_until(func() -> bool: return theirs.revealed == 3, TIMEOUT_S), "and the last")
	assert_false(theirs.finished)
	_walk_to(host, Vector2i(3, 16))
	assert_true(await wait_until(func() -> bool: return theirs.finished, TIMEOUT_S), "the end reached reaches the client")
	assert_eq(theirs.shown(DAY), 3)
	assert_eq(changes[0], 3, "one change on the client for each message")
	assert_eq(_keeper(host).sent_count, 3, "one message for each step, to the one client")


func test_a_squall_washes_the_clients_trail_away() -> void:
	var host := net.add_host(func(session: CoopSession) -> void: _furnish(session))
	var client := await _join()
	assert_not_null(client, "the client joins")
	if client == null:
		return
	var theirs := _keeper(client)
	_walk_to(host, Vector2i(3, 4))
	assert_true(await wait_until(func() -> bool: return theirs.revealed == 2, TIMEOUT_S))
	_walk_to(host, Vector2i(3, 8), _keeper(host).tuning.washed_weather_id)
	assert_true(await wait_until(func() -> bool: return theirs.washed, TIMEOUT_S), "the squall reaches the client")
	assert_eq(theirs.shown(DAY), 0, "no tracks show")
	assert_eq(theirs.revealed, 2, "and none was found in the rain")


func test_a_joiner_gets_the_trail_as_far_as_it_was_followed() -> void:
	var host := net.add_host(func(session: CoopSession) -> void: _furnish(session))
	_walk_to(host, Vector2i(3, 4))
	_walk_to(host, Vector2i(3, 8))
	var mine := _keeper(host)
	assert_eq(mine.revealed, 3)
	assert_eq(mine.sent_count, 0, "nobody to tell yet")
	var client := await _join()
	assert_not_null(client, "the client joins")
	if client == null:
		return
	var theirs := _keeper(client)
	assert_true(await wait_until(func() -> bool: return theirs.revealed == 3, TIMEOUT_S), "the joiner is told where the trail stands")
	assert_false(theirs.finished)
	assert_false(theirs.washed)
	assert_eq(mine.sent_count, 1, "once")


func test_a_joiner_to_an_untouched_trail_is_sent_nothing() -> void:
	var host := net.add_host(func(session: CoopSession) -> void: _furnish(session))
	var client := await _join()
	assert_not_null(client, "the client joins")
	if client == null:
		return
	assert_eq(_keeper(host).sent_count, 0, "every peer already has the first mark")
	assert_eq(_keeper(client).revealed, 1)


func test_a_call_not_from_the_host_is_dropped_and_a_wild_count_is_held_to_the_marks() -> void:
	var host := net.add_host(func(session: CoopSession) -> void: _furnish(session))
	var client := await _join()
	assert_not_null(client, "the client joins")
	if client == null:
		return
	var theirs := _keeper(client)
	var peer: int = net.peer_id(client)
	theirs.receive_state(3, true, true)
	assert_eq(theirs.revealed, 1, "a call that did not come from the host changes nothing")
	assert_false(theirs.finished)
	assert_false(theirs.washed)
	_keeper(host).receive_state.rpc_id(peer, 99, false, false)
	assert_true(await wait_until(func() -> bool: return theirs.revealed == 3, TIMEOUT_S), "a count past the marks stops at the last")
	_keeper(host).receive_state.rpc_id(peer, -4, false, false)
	assert_true(await wait_until(func() -> bool: return theirs.revealed == 1, TIMEOUT_S), "and one under the first stops at the first")

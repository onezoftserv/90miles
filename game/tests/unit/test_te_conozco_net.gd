extends GutTest
## te-conozco over ENet on localhost (NetHarness): a client's profile tells the host who that player has
## met; the host checks it, keeps the first claim of a run and greets each player by their own past.

const TIMEOUT_S: float = 5.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = [Vector2(32.0, 48.0), Vector2(48.0, 48.0)] as Array[Vector2]


func test_each_player_is_greeted_by_their_own_past() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var theirs := host.body(net.peer_id(client))
	client.ask_carried([], PackedInt32Array(), PackedStringArray(), PackedStringArray(), PackedStringArray(), {&"ramon": 2, &"nobody": 9})
	assert_true(await wait_until(func() -> bool: return not theirs.known_by.is_empty(), TIMEOUT_S), "the host heard")
	assert_eq(theirs.known_by, {&"ramon": 2} as Dictionary[StringName, int], "only people who remember")
	assert_true(host.body(CoopSession.HOST_ID).known_by.is_empty(), "the host's own past is another")
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", &"ramon") as NpcData, GameState.content, 7)
	assert_eq(talk.state_lines(NpcTalk.GREET, 1, host.body(CoopSession.HOST_ID))[0], &"ramon_greet_1")
	assert_eq(talk.state_lines(NpcTalk.GREET, 2, theirs)[0], &"ramon_greet_otra_vez_1")
	client.ask_carried([], PackedInt32Array(), PackedStringArray(), PackedStringArray(), PackedStringArray(), {&"ramon": 50})
	await wait_seconds(0.3)
	assert_eq(theirs.known_by[&"ramon"], 2, "told once a run")

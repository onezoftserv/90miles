extends GutTest
## nadie-empieza-de-cero over ENet on localhost (NetHarness): a client's profile tells the host what that player has
## heard; the host bounds it, keeps the first claim of a run and starts each player's talk by their own past.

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


func _claim(client: CoopSession, heard: PackedInt32Array) -> void:
	client.ask_carried([], PackedInt32Array(), PackedStringArray(), PackedStringArray(), PackedStringArray(), {}, heard)


func test_each_player_starts_by_what_they_heard() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var theirs := host.body(net.peer_id(client))
	var own := host.body(CoopSession.HOST_ID)
	var too_many := PackedInt32Array()
	too_many.resize(YaDicho.MAX_LINES + 1)
	_claim(client, too_many)
	await wait_seconds(0.3)
	assert_true(theirs.heard_before.is_empty(), "more than a profile keeps is dropped")
	_claim(client, PackedInt32Array([YaDicho.key_of(&"ramon_chat_1"), YaDicho.key_of(&"ramon_chat_2")]))
	assert_true(await wait_until(func() -> bool: return not theirs.heard_before.is_empty(), TIMEOUT_S), "the host heard")
	assert_true(own.heard_before.is_empty(), "the host's own past is another")
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", &"ramon") as NpcData, GameState.content, 7)
	assert_eq(talk.state_lines(NpcTalk.CHAT, own.get_instance_id())[0], &"ramon_chat_1")
	assert_eq(talk.state_lines(NpcTalk.CHAT, theirs.get_instance_id())[0], &"ramon_chat_3")
	_claim(client, PackedInt32Array([YaDicho.key_of(&"ramon_chat_3")]))
	await wait_seconds(0.3)
	assert_eq(theirs.heard_before.size(), 2, "told once a run")

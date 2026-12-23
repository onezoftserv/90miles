extends GutTest
## de-uno-en-uno (ui-shell "Friends complain one at a time") over ENet on localhost (NetHarness), and with
## exactly 1 player and nobody else.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TIMEOUT_S: float = 5.0
const NEAR: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0)]
const FAR: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(192.0, 48.0)]

var net: NetHarness
var huds: Array[RunHud] = []


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	for hud: RunHud in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()


func _named(player_name: String, spots: Array[Vector2]) -> Callable:
	return func(session: CoopSession) -> void:
		session.spawn_points = spots.duplicate()
		session.local_identity = PlayerIdentity.create()
		session.local_name = player_name


func _hud(session: CoopSession, solo: bool = false) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), solo)
	return hud


func _speaks(session: CoopSession, peer_id: int) -> bool:
	return session.body(peer_id).has_node(^"SpeechBubble")


# Both thirsty at once, the voices settled: the two sessions, or none.
func _thirsty_pair(spots: Array[Vector2]) -> Array[CoopSession]:
	var host := net.add_host(_named("Yuni", spots))
	var client := await net.join(_named("Papo", spots))
	assert_not_null(client)
	if client == null:
		return []
	assert_true(await net.settle())
	net.silence_input()
	for session: CoopSession in [host, client]:
		_hud(session)
	await wait_process_frames(2)
	for hud: RunHud in huds:
		hud.meter_voices.tick(hud.meter_voices.tuning.settle_s + 0.1)
	host.body(CoopSession.HOST_ID).meters.thirst = 45.0
	host.body(net.peer_id(client)).meters.thirst = 45.0
	return [host, client]


func test_side_by_side_each_screen_hears_its_own_player_first() -> void:
	var pair: Array[CoopSession] = await _thirsty_pair(NEAR)
	if pair.is_empty():
		return
	var papo: int = net.peer_id(pair[1])
	var friends: Array[int] = [papo, CoopSession.HOST_ID]
	for i: int in 2:
		var own: int = net.peer_id(pair[i])
		assert_true(await wait_until(func() -> bool: return _speaks(pair[i], own), TIMEOUT_S), "their own line at once")
		var bubble := pair[i].body(own).get_node_or_null(^"SpeechBubble") as SpeechBubble
		if bubble == null:
			continue
		await wait_process_frames(5)
		if is_instance_valid(bubble) and _speaks(pair[i], own):
			assert_false(_speaks(pair[i], friends[i]), "the friend waits")
			bubble.free()
		assert_true(await wait_until(func() -> bool: return _speaks(pair[i], friends[i]), TIMEOUT_S), "and then says it")


func test_far_apart_nobody_waits() -> void:
	var pair: Array[CoopSession] = await _thirsty_pair(FAR)
	if pair.is_empty():
		return
	var papo: int = net.peer_id(pair[1])
	for session: CoopSession in pair:
		assert_true(await wait_until(func() -> bool:
			return _speaks(session, CoopSession.HOST_ID) and _speaks(session, papo), TIMEOUT_S), "both at once")


func test_your_own_line_goes_over_a_friends() -> void:
	var pair: Array[CoopSession] = await _thirsty_pair(NEAR)
	if pair.is_empty():
		return
	var host: CoopSession = pair[0]
	var papo: int = net.peer_id(pair[1])
	host.show_bubble(host.body(papo), "Oye", null, 30.0)
	assert_true(await wait_until(func() -> bool: return _speaks(host, CoopSession.HOST_ID), TIMEOUT_S))
	assert_true(_speaks(host, papo))


func test_one_player_alone_waits_for_nobody() -> void:
	var host := net.add_host(_named("Yuni", NEAR))
	assert_true(await net.settle())
	net.silence_input()
	var hud := _hud(host, true)
	await wait_process_frames(2)
	hud.meter_voices.tick(hud.meter_voices.tuning.settle_s + 0.1)
	host.body(CoopSession.HOST_ID).meters.thirst = 45.0
	hud.meter_voices.tick(0.1)
	assert_true(_speaks(host, CoopSession.HOST_ID))

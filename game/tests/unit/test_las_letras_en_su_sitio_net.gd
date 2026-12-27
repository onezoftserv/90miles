extends GutTest
## las-letras-en-su-sitio over ENet on localhost: the "+1" of a thing thrown is written on both screens when it lands,
## not when it leaves, and a guest's idle thoughts wait while something hunts them, from the state the host already
## sends.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(96.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0
const PLUS: String = "+1 Coco"
const THOUGHT: String = "Esa gaviota tiene más hambre que yo."

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _pair() -> Array[CoopSession]:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var host := net.add_host(flat)
	var client := await net.join(flat)
	assert_not_null(client)
	if client == null:
		return []
	assert_true(await net.settle())
	net.silence_input()
	return [host, client]


func _floats_on(session: CoopSession) -> ChangeFloats:
	var floats := ChangeFloats.new()
	add_child_autofree(floats)
	floats.bind(session)
	return floats


func test_the_plus_of_a_throw_is_written_as_it_lands_on_both_screens() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var cid: int = net.peer_id(client)
	var screens: Array[ChangeFloats] = [_floats_on(host), _floats_on(client)]
	var catchers: Array[PlayerBody] = [host.body(CoopSession.HOST_ID), client.body(CoopSession.HOST_ID)]
	var least_s: float = TossTuning.standard().fly_s(host.body(cid).global_position.distance_to(catchers[0].global_position))
	assert_gt(least_s, 0.1, "it is in the air for a while")
	# For each screen: the drawn seconds since it was told of the throw, and since then until the "+1".
	var told: Array[float] = [-1.0, -1.0]
	var landed: Array[float] = [-1.0, -1.0]
	for screen: int in 2:
		var on: CoopSession = pair[screen]
		on.item_tossed.connect(func(_from: int, _to: int, _item: StringName, _caught: bool) -> void: told[screen] = 0.0)
	host.body(cid).inventory.add(&"coco", 1)
	client.toss_item(0, CoopSession.HOST_ID)
	var watch := func() -> bool:
		var delta: float = get_process_delta_time()
		for screen: int in 2:
			if told[screen] < 0.0 or landed[screen] >= 0.0:
				continue
			told[screen] += delta
			if screens[screen].texts_over(catchers[screen]).has(PLUS):
				landed[screen] = told[screen]
		return landed[0] >= 0.0 and landed[1] >= 0.0
	assert_true(await wait_until(watch, TIMEOUT_S), "written on both: %s" % [landed])
	for screen: int in 2:
		assert_gte(landed[screen], least_s - 0.1, "not while it is still in the air")
	assert_eq(catchers[0].inventory.count_id(&"coco"), 1)


func test_a_guests_thought_waits_while_something_hunts_them() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var own: PlayerBody = net.own_body(client)
	var dog: Creature = host.spawn_creature(GameState.content.get_entry(&"creatures", &"perro_jibaro") as CreatureData, host.body(net.peer_id(client)).position + Vector2(48.0, 0.0))
	dog.set_physics_process(false)
	dog.state_id = PackHunt.State.STALK
	assert_true(await wait_until(func() -> bool: return Hunt.after(own), TIMEOUT_S), "the guest's screen knows from the synced state")
	client.say_in_turn(own, THOUGHT)
	assert_null(own.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "not a word")
	dog.state_id = PackHunt.State.DEN
	var said := func() -> bool:
		var bubble := own.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		return bubble != null and bubble.text == THOUGHT
	assert_true(await wait_until(said, TIMEOUT_S), "said once it is over")
	assert_null(host.body(net.peer_id(client)).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "a thought is this screen's own, as before")

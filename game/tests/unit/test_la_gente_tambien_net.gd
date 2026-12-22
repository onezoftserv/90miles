extends GutTest
## la-gente-tambien for a host and a client over ENet on localhost (NetHarness): the client draws what the
## host's state says, with nothing new sent: a soldier who sees somebody starts and runs on both screens
## (art-pass "Soldiers show what they are doing"); a captive is led on their feet, hands before them ("Player
## poses"); a phrase of the quick chat moves the body of whoever said it ("The body says it too"); and players
## at the dominoes sit round the same table ("The dominoes have a table").

const TIMEOUT_S: float = 6.0
const TILE: float = 16.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


func _pair() -> Array[CoopSession]:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client] as Array[CoopSession]


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func test_a_client_sees_the_soldier_start_and_run() -> void:
	var pair := await _pair()
	var spawner := CreatureSpawner.new()
	assert_not_null(spawner)
	spawner.free()
	var data := GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData
	var theirs := Creature.make(data)
	theirs.name = "Creature77"
	var ours := Creature.make(data)
	ours.name = "Creature77"
	pair[0].entities.add_child(theirs)
	pair[1].entities.add_child(ours)
	for soldier: Creature in [theirs, ours]:
		soldier.set_physics_process(false)
	for soldier: Creature in [theirs, ours]:
		var look := soldier.get_node(^"SquadLook") as SquadLook
		look.set_process(false)
		watch_signals(look)
		soldier.state_id = SearchCapture.State.SEARCH
		look.step(0.1)
		soldier.state_id = SearchCapture.State.CHASE
		look.step(0.1)
		assert_signal_emit_count(look, "noticed", 1)
		var ran: bool = false
		for i: int in 12:
			soldier.position.x += 6.0
			look.step(1.0 / 15.0)
			ran = ran or look.pose == PlayerPose.Pose.RUN
		assert_true(ran, "from the synced state and place alone")


func test_a_captive_walks_with_their_hands_tied_on_both_screens() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	CaptureRules.capture(pair[0].body(id), pair[0].body(CoopSession.HOST_ID), patrol)
	for session: CoopSession in pair:
		var look := _look(session.body(id))
		var led := func() -> bool: return look.acts.captive.led and look.acts.hands_full and String(look.sprite.animation).begins_with("carry")
		assert_true(await wait_until(led, TIMEOUT_S), "on their feet, their hands before them")
		assert_false(PlayerPose.lies(look.pose), "not a body on the ground")
	CaptureRules.release(pair[0].body(id))
	for session: CoopSession in pair:
		var look := _look(session.body(id))
		assert_true(await wait_until(func() -> bool: return not look.acts.hands_full, TIMEOUT_S), "freed")


func test_a_phrase_moves_the_body_on_both_screens() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	var slot: int = -1
	for index: int in pair[1].phrases.size():
		if PlayerActs.phrase_id(pair[1], index) == &"quick_chat_ayuda":
			slot = index
	assert_gte(slot, 0)
	var waved: Array[bool] = [false, false]
	var watch := func() -> bool:
		for index: int in 2:
			waved[index] = waved[index] or String(_look(pair[index].body(id)).sprite.animation).begins_with("cheer")
		return waved[0] and waved[1]
	assert_true(await wait_until(func() -> bool: return _look(pair[0].body(id)).bounces() and _look(pair[1].body(id)).bounces(), TIMEOUT_S))
	pair[1].say(slot)
	assert_true(await wait_until(watch, TIMEOUT_S), "both arms up on both: %s" % [waved])


func test_both_screens_have_the_same_table() -> void:
	var pair := await _pair()
	var id: int = net.peer_id(pair[1])
	for session: CoopSession in pair:
		DominoTable.furnish(session)
		for peer: int in [CoopSession.HOST_ID, id]:
			session.body(peer).rest_state = PlayerBody.REST_TABLE
	var places: Array[Vector2] = []
	for session: CoopSession in pair:
		var table := session.get_node(NodePath(DominoTable.NODE_NAME)) as DominoTable
		assert_true(await wait_until(func() -> bool: return table.visible, TIMEOUT_S))
		assert_not_null(DominoTable.of(session.body(id)))
		places.append(session.to_local(table.global_position))
		assert_eq(table.sitters.count(null), 2, "two seats taken")
	assert_lte(places[0].distance_to(places[1]), 1.0, "in the same place")

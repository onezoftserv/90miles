extends GutTest
## ahi-te-va: throwing one unit to a friend a few tiles away with the give key. Yuni is the host's player,
## Papo a second one in the same session with no network; one case plays with exactly 1 player, offline.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const HERE: Vector2 = Vector2(100.0, 100.0)
const PAPO: int = 7
const TILE: float = 16.0

var tuning: TossTuning = TossTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Input.action_release(InventoryStrip.GIVE_ACTION)


func _session(with_papo: bool = true) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	if with_papo:
		session._add_player(PAPO)
		session.roster[PAPO] = "Papo"
		session.body(PAPO).global_position = HERE + Vector2(4.0 * TILE, 0.0)
	for peer_id: int in session.peer_ids():
		session.body(peer_id).player_input.enabled = false
	session.body(CoopSession.HOST_ID).global_position = HERE
	return session


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, session.peer_ids().size() == 1)
	return hud


func _look_to(player: PlayerBody, way: Vector2) -> void:
	(player.get_node(^"Look") as PlayerLook).facing.turn(way * TILE)


func _laid(session: CoopSession) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		if node is WorldItem and (node as WorldItem).set_down:
			found.append(node as WorldItem)
	return found


func test_who_it_goes_to() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"coco", 2)
	assert_eq(Toss.target(yuni, 0, session, Vector2.RIGHT, tuning), papo, "four tiles off, the way she looks")
	assert_null(Toss.target(yuni, 0, session, Vector2.LEFT, tuning), "not behind her")
	papo.global_position = HERE + Vector2(6.5 * TILE, 0.0)
	assert_null(Toss.target(yuni, 0, session, Vector2.RIGHT, tuning), "not farther than six tiles")
	assert_eq(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK, "a step past it since the client looked is let through")
	papo.global_position = HERE + Vector2(8.0 * TILE, 0.0)
	assert_eq(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OUT_OF_REACH)
	papo.global_position = HERE + Vector2(3.0 * TILE, 0.0)
	yuni.inventory.slots[0].worn = true
	assert_null(Toss.target(yuni, 0, session, Vector2.RIGHT, tuning), "what is worn stays on")
	assert_ne(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)


func test_free_hands_catch_it() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"knife", 1, 7)
	var hud := _hud(session)
	hud.floats.step(0.0)
	watch_signals(session)
	assert_eq(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	assert_eq(hud.floats.texts_over(papo).size(), 0, "not while it is in the air (las-letras-en-su-sitio)")
	hud.floats.step(tuning.fly_s(yuni.global_position.distance_to(papo.global_position)))
	assert_eq(hud.floats.texts_over(papo).size(), 1, "+1 over whoever caught it")
	assert_eq(hud.floats.texts_over(yuni).size(), 0, "and nothing over the call")
	assert_eq(papo.inventory.slots[0].item_id, &"knife")
	assert_eq(papo.inventory.slots[0].uses_left, 7, "with the uses it had left")
	assert_signal_emitted_with_parameters(session, "item_tossed", [CoopSession.HOST_ID, PAPO, &"knife", true])
	assert_true(_laid(session).is_empty(), "nothing on the ground")
	var bubble := yuni.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the thrower calls out")
	assert_true(tuning.calls_es.has(bubble.text))
	assert_null(papo.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)))


func test_it_lands_on_somebody_busy() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"knife", 1, 7)
	papo.rest_state = 1
	watch_signals(session)
	assert_eq(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	assert_eq(papo.inventory.count_id(&"knife"), 0)
	assert_true(yuni.inventory.slots[0].is_empty())
	var laid := _laid(session)
	assert_eq(laid.size(), 1, "it lies there")
	assert_lt(laid[0].global_position.distance_to(papo.global_position), 1.5 * TILE, "at Papo's feet")
	assert_eq(laid[0].uses_left, 7)
	assert_gt(laid[0].fly_left_s, 0.0, "and is seen flying there")
	assert_signal_emitted_with_parameters(session, "item_tossed", [CoopSession.HOST_ID, PAPO, &"knife", false])
	assert_null(papo.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "it has not landed yet")
	await wait_seconds(WorldItem.FLY_S + 0.1)
	var bubble := papo.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "Papo has something to say")
	assert_true(tuning.missed_es.has(bubble.text))


func test_only_one_of_a_stack_leaves() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	yuni.inventory.add(&"coco", 3)
	session.body(PAPO).rest_state = 1
	session.toss_for(CoopSession.HOST_ID, 0, PAPO)
	assert_eq(yuni.inventory.count_id(&"coco"), 2)
	assert_eq(_laid(session)[0].count, 1)
	assert_eq(session.toss_for(CoopSession.HOST_ID, 3, PAPO), HandOver.Reason.EMPTY)
	assert_eq(session.toss_for(CoopSession.HOST_ID, 0, 99), HandOver.Reason.NO_RECEIVER)


func test_the_key_and_the_line() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	yuni.inventory.add(&"coco", 2)
	var hud := _hud(session)
	_look_to(yuni, Vector2.LEFT)
	hud.strip.refresh()
	assert_eq(hud.strip.item_line.text, "Coco · [F] Beber · [G] Soltar", "looking away it is set down as always")
	_look_to(yuni, Vector2.RIGHT)
	hud.strip.refresh()
	assert_eq(hud.strip.item_line.text, "Coco · [F] Beber · [G] Lanzar: Papo")
	watch_signals(hud.strip)
	Input.action_press(InventoryStrip.GIVE_ACTION)
	await wait_seconds(1.2)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	assert_signal_emit_count(hud.strip, "toss_sent", 1, "one press, one throw")
	assert_signal_not_emitted(hud.strip, "set_down_sent")
	assert_eq(session.body(PAPO).inventory.count_id(&"coco"), 1)
	session.body(PAPO).global_position = HERE + Vector2(8.0, 0.0)
	hud.strip.refresh()
	assert_eq(hud.strip.item_line.text, "Coco · [F] Beber · [G] Dar: Papo", "beside her it is handed")


func test_solo_sets_it_down() -> void:
	var session := _session(false)
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var yuni := session.body(CoopSession.HOST_ID)
	yuni.inventory.add(&"coco", 2)
	var hud := _hud(session)
	for way: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
		_look_to(yuni, way)
		assert_null(hud.strip.toss_receiver())
	assert_eq(session.toss_for(CoopSession.HOST_ID, 0, CoopSession.HOST_ID), HandOver.Reason.NO_RECEIVER)
	watch_signals(hud.strip)
	Input.action_press(InventoryStrip.GIVE_ACTION)
	await wait_seconds(0.7)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	assert_signal_emitted(hud.strip, "set_down_sent")
	assert_signal_not_emitted(hud.strip, "toss_sent")


func test_the_lines_come_in_both_languages() -> void:
	assert_eq(tuning.calls_es.size(), tuning.calls_en.size())
	assert_eq(tuning.missed_es.size(), tuning.missed_en.size())
	assert_ne(TossTuning.pick(tuning.calls_es, tuning.calls_en, 3, "en"), TossTuning.pick(tuning.calls_es, tuning.calls_en, 3, "es"))


# sin-llamada: a cup for a friend with a full bag who cannot catch it stays with whoever offers it.
func test_a_cup_only_their_mouth_has_room_for_is_not_thrown_at_their_feet() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"rain_cup", 2)
	for index: int in papo.inventory.slots.size():
		papo.inventory.slots[index].item_id = &"knife"
		papo.inventory.slots[index].count = 1
	papo.meters.thirst = 20.0
	papo.rest_state = 1
	assert_ne(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	assert_eq(yuni.inventory.count_id(&"rain_cup"), 2)
	papo.rest_state = 0
	assert_eq(session.toss_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK, "awake, they drink it as it lands")
	assert_almost_eq(papo.meters.thirst, 45.0, 0.01)

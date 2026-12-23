extends GutTest
## coop-hands with exactly 1 player, offline (no hosting, no port, no second peer): the hand-over has
## nobody to give to, so the give button sets the stack down instead (suelta-algo); a solo
## last stand works as before with no downed drain and no reviver's morale; no nudge shows; and on
## the crossing one rider can stand watch at the bow or bail quickly, just not watch while paddling.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const M := DataEnums.Meter
const K := CrossingBeat.Kind


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	Input.action_release(InventoryStrip.GIVE_ACTION)
	FixtureRoutes.take_out()


func _session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	return session


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	return hud


func test_solo_has_nobody_to_hand_to() -> void:
	var session := _session()
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var body := session.body(CoopSession.HOST_ID)
	body.inventory.add(&"coco", 2)
	var hud := _hud(session)
	hud.strip.refresh()
	assert_null(HandOver.receiver(body, session), "no teammate")
	assert_eq(hud.strip.item_line.text, "Coco · [F] Beber · [G] Soltar", "the line names no give, only the drop")
	watch_signals(hud.strip)
	watch_signals(session)
	Input.action_press(InventoryStrip.GIVE_ACTION)
	await wait_seconds(0.7)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	assert_signal_not_emitted(hud.strip, "give_sent")
	assert_eq(hud.strip.notice.shown_text(), "", "no refusal line either")
	assert_eq(body.inventory.count_id(&"coco"), 0, "set down, not given")
	body.inventory.add(&"coco", 2)
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, CoopSession.HOST_ID), HandOver.Reason.NO_RECEIVER, "the host refuses a give to yourself")
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, 7), HandOver.Reason.NO_RECEIVER, "and to a peer that is not there")
	assert_eq(body.inventory.count_id(&"coco"), 2)
	assert_signal_not_emitted(session, "item_handed")


func test_solo_last_stand_is_as_before() -> void:
	var session := _session()
	var body := session.body(CoopSession.HOST_ID)
	body.inventory.add(&"rain_cup", 1)
	await wait_physics_frames(2)
	body.meters.morale = 50.0
	body.meters.add(M.HEALTH, -body.meters.health)
	assert_true(body.meters.last_stand, "a last stand, not downed")
	assert_false(body.meters.downed)
	assert_eq(body._downed_teammates(), 0, "nobody to count")
	assert_eq(body._meter_context().downed_morale_drain_per_s, 0.0, "no downed drain")
	var plan := UsePlan.choose(body, 0, session)
	assert_true(session.use_for(CoopSession.HOST_ID, 0, plan.use_index, 0), "the cup stands them up")
	assert_false(body.meters.last_stand)
	assert_almost_eq(body.meters.health, 30.0, 0.5, "at 30 health, no penalty")
	assert_almost_eq(body.meters.morale, 50.0, 0.5, "and no reviver's morale for saving yourself")


func test_solo_sees_no_nudge() -> void:
	var session := _session()
	var body := session.body(CoopSession.HOST_ID)
	body.inventory.add(&"rain_cup", 1)
	body.meters.thirst = 80.0
	var hud := _hud(session)
	hud.strip.refresh()
	var item := ItemUser.item_at(body, 0)
	assert_null(HandOver.needier(body, item.uses[0], session, PartyTuning.standard()))
	assert_false(hud.strip.notice.rest_text().contains("falta"), "the effect line, not a nudge")


func test_one_rider_stands_watch_and_sees_the_fin_two_seconds_sooner() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SHARK_PASS, 0, CrossingBeat.Side.EAST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 5.0)
	assert_eq(crossing.lookout, 0, "nobody on watch from the starting spot")
	body.global_position = crossing.bow_spot(1)
	CrossingRig.run(crossing, 1.9)
	assert_eq(crossing.lookout, 0, "not yet after 1.9 s")
	CrossingRig.run(crossing, 0.2)
	assert_eq(crossing.lookout, 1, "the lookout after 2 s at the bow")
	CrossingRig.run(crossing, 13.0 - crossing.elapsed_s - 0.1)
	assert_false(crossing.fins.has(0), "no fin 7.1 s before the strike")
	CrossingRig.run(crossing, 0.2)
	assert_true(crossing.fins.has(0), "the fin shows 7 s before the strike, 2 s sooner")
	assert_true(crossing.warned_early(0))
	assert_eq((crossing.get_node("Hud") as CrossingHud).current_line(), "¡Aleta por la derecha! ¡Ve pa'llá y mantén pa' espantarla!", "on the warning line")


func test_without_a_lookout_the_fin_shows_at_five_seconds() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SHARK_PASS, 0, CrossingBeat.Side.EAST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	CrossingRig.run(crossing, 14.8)
	assert_false(crossing.fins.has(0), "no fin 5.2 s before")
	CrossingRig.run(crossing, 0.3)
	assert_true(crossing.fins.has(0), "the fin at 5 s, as before")
	assert_false(crossing.warned_early(0))


func test_one_rider_cannot_watch_and_paddle() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	body.global_position = crossing.bow_spot(1)
	CrossingRig.run(crossing, 2.2)
	assert_eq(crossing.lookout, 1)
	var deck := crossing.deck_rect()
	body.global_position = Vector2(deck.end.x - Crossing.PADDLE_INSET_PX, deck.get_center().y)
	CrossingRig.hold(crossing, body, 1.0)
	assert_eq(crossing.lookout, 0, "the watch ends at the paddle")
	assert_gt(crossing.steer.position, 0.0, "the raft slides east")
	CrossingRig.release(crossing, body)


func test_one_rider_plugs_the_next_leak_in_half_the_time() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(5.0, K.DEBRIS, 1), CrossingBeat.create(6.0, K.DEBRIS, -1), CrossingBeat.create(7.0, K.DEBRIS, 1)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats)
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 8.0)
	assert_eq(crossing.leaks.list.size(), 3)
	assert_almost_eq(crossing.plug_hold_s_for(1), 2.0, 0.001, "a first plug takes the whole 2 s")
	body.global_position = crossing.leak_position(crossing.leaks.list[0])
	CrossingRig.hold(crossing, body, 2.1)
	CrossingRig.release(crossing, body)
	assert_eq(crossing.leaks.list.size(), 2, "the first is plugged")
	assert_true(crossing.is_bailing(1), "the rider is bailing")
	assert_almost_eq(crossing.plug_hold_s_for(1), 1.0, 0.001, "the next takes 1 s")
	body.global_position = crossing.leak_position(crossing.leaks.list[0])
	CrossingRig.hold(crossing, body, 0.8)
	assert_eq(crossing.leaks.list.size(), 2, "not after 0.8 s")
	CrossingRig.hold(crossing, body, 0.3)
	CrossingRig.release(crossing, body)
	assert_eq(crossing.leaks.list.size(), 1, "plugged after 1 s")
	CrossingRig.run(crossing, 10.5)
	assert_false(crossing.is_bailing(1), "the window ends 10 s after the last plug")
	body.global_position = crossing.leak_position(crossing.leaks.list[0])
	CrossingRig.hold(crossing, body, 1.5)
	assert_eq(crossing.leaks.list.size(), 1, "the third takes the whole 2 s again")
	CrossingRig.hold(crossing, body, 0.6)
	CrossingRig.release(crossing, body)
	assert_eq(crossing.leaks.list.size(), 0)


func test_solo_a_cup_is_nobody_else_s_to_drink() -> void:
	var session := _session()
	var body := session.body(CoopSession.HOST_ID)
	body.inventory.add(&"rain_cup", 1)
	body.meters.thirst = 20.0
	assert_false(HandOver.drinks_now(body, 0, null))
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, CoopSession.HOST_ID), HandOver.Reason.NO_RECEIVER)
	assert_eq(body.inventory.count_id(&"rain_cup"), 1)
	assert_almost_eq(body.meters.thirst, 20.0, 0.01)

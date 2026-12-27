extends GutTest
## coop-hands rules with a teammate, in one session with no network (the host's side of each rule):
## the hand-over's checks and its move, the reviver's morale, the downed drain, the nudge, and the
## raft stations with a crew. The 1-player cases are in test_coop_hands_solo.gd and the two-peer
## ones in test_coop_hands_net.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const M := DataEnums.Meter
const K := CrossingBeat.Kind
const HERE: Vector2 = Vector2(100.0, 100.0)
const HALF_TILE: Vector2 = Vector2(8.0, 0.0)
const PAPO: int = 7


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	FixtureRoutes.take_out()


# Yuni (the host's player) at HERE and Papo half a tile east.
func _session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	session._add_player(PAPO)
	session.roster[PAPO] = "Papo"
	for peer_id: int in session.peer_ids():
		session.body(peer_id).player_input.enabled = false
	session.body(CoopSession.HOST_ID).global_position = HERE
	session.body(PAPO).global_position = HERE + HALF_TILE
	return session


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, false)
	return hud


func _item(id: StringName, weight: float, stack: int, tags: Array[DataEnums.ItemTag] = []) -> ItemData:
	var item := ItemData.new()
	item.id = id
	item.name_es = String(id)
	item.weight = weight
	item.stack_size = stack
	item.tags = tags
	return item


func test_the_host_moves_one_unit_of_the_stack() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"coco", 3)
	watch_signals(session)
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	assert_eq(yuni.inventory.count_id(&"coco"), 2, "one unit left the stack")
	assert_eq(papo.inventory.count_id(&"coco"), 1, "and reached the teammate")
	assert_signal_emitted_with_parameters(session, "item_handed", [CoopSession.HOST_ID, PAPO, &"coco"])
	assert_eq(session.give_for(PAPO, 0, CoopSession.HOST_ID), HandOver.Reason.OK, "and back the other way")
	assert_eq(yuni.inventory.count_id(&"coco"), 3)
	assert_eq(papo.inventory.count_id(&"coco"), 0)


func test_a_half_used_tool_stays_half_used() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"knife", 1, 7)
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	assert_true(yuni.inventory.slots[0].is_empty())
	assert_eq(papo.inventory.slots[0].item_id, &"knife")
	assert_eq(papo.inventory.slots[0].uses_left, 7, "with the uses it had left")


func test_refused_when_the_receiver_is_over_weight_or_full() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"coco", 1)
	papo.inventory.add(&"driftwood", 15)
	assert_almost_eq(papo.inventory.weight(), 30.0, 0.001, "at the weight limit")
	watch_signals(session)
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.TOO_HEAVY)
	assert_eq(HandOver.refusal_line(HandOver.Reason.TOO_HEAVY, "Papo", HudText.load_default()), "Papo no puede con más peso.")
	papo.inventory.remove_id(&"driftwood", 15)
	var pebble := _item(&"pebble_fixture", 0.0, 1)
	papo.inventory.register(pebble)
	papo.inventory.add(&"pebble_fixture", papo.inventory.slots.size())
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.FULL)
	assert_eq(HandOver.refusal_line(HandOver.Reason.FULL, "Papo", HudText.load_default()), "Papo no tiene dónde meterlo.")
	assert_eq(yuni.inventory.count_id(&"coco"), 1, "nothing moved")
	assert_signal_not_emitted(session, "item_handed")
	assert_signal_emit_count(session, "give_refused", 0, "give_for only answers; request_give tells the asker")


func test_who_cannot_give_or_receive() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"coco", 1)
	assert_eq(HandOver.check(yuni, 3, papo, false), HandOver.Reason.EMPTY, "an empty slot")
	assert_eq(HandOver.check(yuni, 0, papo, true), HandOver.Reason.AT_SEA, "nothing changes hands at sea")
	papo.global_position = HERE + Vector2(40.0, 0.0)
	assert_null(HandOver.receiver(yuni, session), "nobody within 1 tile")
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OUT_OF_REACH)
	papo.global_position = HERE + HALF_TILE
	assert_eq(HandOver.receiver(yuni, session), papo)
	var medal := _item(&"medal_fixture", 0.1, 1, [DataEnums.ItemTag.KEEPSAKE] as Array[DataEnums.ItemTag])
	yuni.inventory.register(medal)
	yuni.inventory.add(&"medal_fixture", 1)
	assert_eq(session.give_for(CoopSession.HOST_ID, 1, PAPO), HandOver.Reason.KEEPSAKE, "a keepsake stays with its owner")
	papo.meters.solo = false
	papo.meters.add(M.HEALTH, -papo.meters.health)
	assert_true(papo.meters.downed)
	assert_null(HandOver.receiver(yuni, session), "a downed teammate takes nothing")
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.NO_RECEIVER)
	assert_eq(session.give_for(PAPO, 0, CoopSession.HOST_ID), HandOver.Reason.DOWN, "and gives nothing")
	assert_eq(yuni.inventory.count_id(&"coco"), 1)


func test_the_line_names_the_give_key_beside_a_teammate() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	yuni.inventory.add(&"coco", 1)
	var hud := _hud(session)
	hud.strip.refresh()
	assert_eq(hud.strip.item_line.text, "Coco · [F] Beber · [G] Dar: Papo")
	session.body(PAPO).global_position = HERE + Vector2(40.0, 0.0)
	hud.strip.refresh()
	assert_eq(hud.strip.item_line.text, "Coco · [F] Beber · [G] Soltar", "out of reach: the key sets it down")
	assert_eq(InventoryStrip.with_give("Un nombre larguísimo de objeto que no cabe en la línea · [F] Beber", "G", "Dar", "Papo"), "Un nombre larguísimo de objeto que no cabe en la línea · [F] Beber", "dropped when it does not fit")
	assert_eq(InventoryStrip.with_give("Agua de lluvia en un vaso · [F] Beber", "G", "Dar", "Papo"), "Agua de lluvia en un vaso · [F] Beber · [G] Dar: Papo", "whole when it does")
	assert_eq(InventoryStrip.with_give("Agua de lluvia en un vaso de cristal fino · [F] Beber", "G", "Dar", "Un nombre muy largo"), "Agua de lluvia en un vaso de cristal fino · [F] Beber · [G] Dar", "the name goes first")


func test_the_reviver_gains_morale() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"rain_cup", 1)
	yuni.meters.morale = 50.0
	papo.meters.morale = 40.0
	papo.meters.solo = false
	papo.meters.add(M.HEALTH, -papo.meters.health)
	var plan := UsePlan.choose(yuni, 0, session)
	assert_eq(plan.target, papo)
	assert_true(session.use_for(CoopSession.HOST_ID, 0, plan.use_index, PAPO))
	assert_false(papo.meters.downed, "the teammate stands")
	assert_almost_eq(papo.meters.health, 30.0, 0.5, "at 30 health, with no other penalty")
	assert_almost_eq(yuni.meters.morale, 65.0, 0.01, "the reviver gains 15 morale")
	assert_almost_eq(papo.meters.morale, 40.0, 0.01, "the revived player's morale is their own")


func test_a_drink_given_to_a_standing_teammate_pays_no_morale() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"rain_cup", 1)
	yuni.meters.morale = 50.0
	yuni.meters.thirst = 50.0
	papo.meters.thirst = 50.0
	assert_true(session.use_for(CoopSession.HOST_ID, 0, 0, 0))
	assert_almost_eq(yuni.meters.morale, 50.0, 0.01)


func test_each_downed_teammate_drains_the_standing() -> void:
	var session := _session()
	session._add_player(9)
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	var third := session.body(9)
	third.player_input.enabled = false
	# Far apart by day: no company and no night drain, so the downed cost is the whole rate.
	papo.global_position = HERE + Vector2(400.0, 0.0)
	third.global_position = HERE + Vector2(0.0, 400.0)
	var tuning: SurvivalTuning = yuni.meters.tuning
	assert_eq(SurvivalRules.morale_rate(yuni._meter_context(), tuning), 0.0, "nobody down: nothing")
	papo.meters.solo = false
	papo.meters.add(M.HEALTH, -papo.meters.health)
	assert_almost_eq(SurvivalRules.morale_rate(yuni._meter_context(), tuning) * 60.0, -4.0, 0.001, "-4 a minute for one downed teammate")
	assert_eq(papo._meter_context().downed_morale_drain_per_s, 0.0, "the downed player pays nothing")
	third.meters.solo = false
	third.meters.add(M.HEALTH, -third.meters.health)
	assert_almost_eq(SurvivalRules.morale_rate(yuni._meter_context(), tuning) * 60.0, -8.0, 0.001, "-8 for two")
	papo.meters.revive()
	assert_almost_eq(SurvivalRules.morale_rate(yuni._meter_context(), tuning) * 60.0, -4.0, 0.001, "a revive ends that one's drain")
	third.meters.downed_time_left_s = 0.0
	third.meters.tick(0.1, third._meter_context())
	assert_true(third.meters.dead)
	assert_eq(yuni._meter_context().downed_morale_drain_per_s, 0.0, "a dead teammate is not a downed one")
	# Beside a downed teammate the company's +2 a minute still counts: -2 in all.
	papo.meters.solo = false
	papo.meters.add(M.HEALTH, -papo.meters.health)
	papo.global_position = HERE + HALF_TILE
	assert_almost_eq(SurvivalRules.morale_rate(yuni._meter_context(), tuning) * 60.0, -2.0, 0.001)


func test_the_nudge_names_the_thirstier_teammate() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"rain_cup", 1)
	yuni.meters.thirst = 80.0
	papo.meters.thirst = 20.0
	papo.global_position = HERE + Vector2(60.0, 0.0)
	var hud := _hud(session)
	hud.strip.refresh()
	assert_eq(hud.strip.notice.rest_text(), "A Papo le hace más falta.")
	assert_eq(UsePlan.choose(yuni, 0, session).target, null, "the use still goes on yourself")
	assert_eq(hud.strip.use_reason(UsePlan.choose(yuni, 0, session), 0), ItemUser.Reason.OK, "and nothing is refused")
	var cup := ItemUser.item_at(yuni, 0).uses[0]
	var party := PartyTuning.standard()
	papo.meters.thirst = 25.0
	assert_null(HandOver.needier(yuni, cup, session, party), "not at 25")
	papo.meters.thirst = 20.0
	yuni.meters.thirst = 60.0
	assert_null(HandOver.needier(yuni, cup, session, party), "not when your own is 60 or less")
	yuni.meters.thirst = 80.0
	papo.global_position = HERE + Vector2(96.0, 0.0)
	assert_null(HandOver.needier(yuni, cup, session, party), "not beyond 5 tiles")
	papo.global_position = HERE + Vector2(60.0, 0.0)
	papo.meters.hunger = 10.0
	assert_eq(HandOver.needier(yuni, cup, session, party), papo, "thirst, not hunger, for a drink")
	papo.meters.thirst = 90.0
	assert_null(HandOver.needier(yuni, cup, session, party), "a hungry teammate is no reason to hold a drink")


func test_a_crew_splits_the_watch_and_the_paddle() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.ROCK, 0), CrossingBeat.create(40.0, K.DEBRIS, 1)]
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, beats)
	var watch := crossing.body_of(1)
	var rower := crossing.body_of(2)
	var hud := crossing.get_node("Hud") as CrossingHud
	var hazards := crossing.get_node("Hazards") as CrossingHazards
	watch.global_position = crossing.bow_spot(1)
	CrossingRig.run(crossing, 2.2)
	assert_eq(crossing.lookout, 1, "rider 1 is the lookout")
	hud._refresh()
	assert_eq(hud.current_line(), "Vigía en la proa: se ve más lejos.")
	CrossingRig.run(crossing, 12.8 - crossing.elapsed_s)
	assert_eq(crossing.early_beats().size(), 0, "nothing called 7.2 s before the rock")
	CrossingRig.run(crossing, 0.3)
	assert_eq(crossing.early_beats().size(), 1, "the rock is called 7 s before it lands, 2 s before it shows")
	assert_eq(hazards.early_marks().size(), 1, "with a mark at the north edge")
	assert_eq(hazards.shown_beats().size(), 0, "while it is still beyond the sea")
	assert_eq(hud.current_line(), CrossingText.standard().rock_go_east[0], "on the course, with the way round it")
	var deck := crossing.deck_rect()
	rower.global_position = Vector2(deck.end.x - Crossing.PADDLE_INSET_PX, deck.get_center().y)
	CrossingRig.hold(crossing, rower, 3.0)
	assert_eq(crossing.lookout, 1, "the watch holds while the teammate paddles")
	assert_gt(crossing.steer.position, 3.0, "and the raft is clear of the rock's lane")
	assert_eq(crossing.early_beats().size(), 0, "the mark goes once the rock is on the sea")
	CrossingRig.hold(crossing, rower, 21.0 - crossing.elapsed_s)
	CrossingRig.release(crossing, rower)
	assert_eq(crossing.integrity.value, 100.0, "the rock missed")
	# The lookout ties down: the watch ends, and the debris is called at its usual time only.
	watch.global_position = crossing.deck_center()
	crossing.tie(1)
	CrossingRig.run(crossing, 33.5 - crossing.elapsed_s)
	assert_eq(crossing.lookout, 0, "a tied rider keeps no watch")
	assert_false(crossing.warned_early(1), "no early call without a lookout")


func test_a_board_rider_watches_from_their_own_nose_for_everyone() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)]
	FixtureRoutes.put_in()
	var crossing := CrossingRig.make(self, &"test_board", 2, 0.0, 60.0, beats)
	assert_true(crossing.is_board_route())
	crossing.body_of(2).global_position = crossing.bow_spot(2)
	CrossingRig.run(crossing, 13.2)
	assert_eq(crossing.lookout, 2)
	assert_true(crossing.fins.has(0), "the party's fin shows 7 s ahead")
	assert_true(crossing.warned_early(0))


func test_the_squall_lines_come_two_seconds_sooner_with_a_lookout() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(40.0, K.SQUALL)]
	var plain := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, beats)
	CrossingRig.run(plain, 8.2)
	assert_eq((plain.get_node("Hud") as CrossingHud).current_line(), "", "nothing 31.8 s before without a lookout")
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, [CrossingBeat.create(40.0, K.SQUALL)] as Array[RefCounted])
	var hud := crossing.get_node("Hud") as CrossingHud
	crossing.body_of(1).global_position = crossing.bow_spot(1)
	CrossingRig.run(crossing, 8.2)
	assert_eq(crossing.lookout, 1)
	assert_eq(hud.current_line(), "Raya negra en el horizonte: turbonada, y viene pa'cá.", "the far line 32 s before the hit")
	CrossingRig.run(crossing, 28.2 - crossing.elapsed_s)
	assert_eq(hud.current_line(), "¡Amárrate, que ahí viene!", "the near line 12 s before")


func test_the_stations_numbers_are_data() -> void:
	var tuning := CrossingTuning.standard()
	assert_eq(tuning.vigia_stand_s, 2.0)
	assert_eq(tuning.vigia_lead_s, 2.0)
	assert_eq(tuning.achique_window_s, 10.0)
	assert_eq(tuning.achique_hold_factor, 0.5)
	var party := PartyTuning.standard()
	assert_eq(party.revive_morale, 15.0)
	assert_almost_eq(party.downed_teammate_morale_per_s * 60.0, 4.0, 0.0001)
	assert_eq(party.nudge_teammate_below, 25.0)
	assert_eq(party.nudge_own_above, 60.0)
	assert_eq(party.nudge_radius_tiles, 5.0)


func test_the_quick_plug_belongs_to_the_rider_who_bailed() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(5.0, K.DEBRIS, 1), CrossingBeat.create(6.0, K.DEBRIS, -1)]
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, beats)
	var bailer := crossing.body_of(1)
	var other := crossing.body_of(2)
	CrossingRig.run(crossing, 7.0)
	bailer.global_position = crossing.leak_position(crossing.leaks.list[0])
	CrossingRig.hold(crossing, bailer, 2.1)
	CrossingRig.release(crossing, bailer)
	assert_eq(crossing.leaks.list.size(), 1)
	assert_true(crossing.is_bailing(1))
	assert_false(crossing.is_bailing(2), "the teammate has no window")
	var point: RescuePoint = null
	for node: Node in crossing.get_children():
		var candidate := node as RescuePoint
		if candidate != null and candidate.kind == RescuePoint.Kind.PLUG and candidate.enabled and not candidate.is_queued_for_deletion():
			point = candidate
	assert_not_null(point)
	assert_almost_eq(point.hold_time_for(bailer), 1.0, 0.001, "the ring's time for the bailer")
	assert_almost_eq(point.hold_time_for(other), 2.0, 0.001, "and for the teammate")
	other.global_position = crossing.leak_position(crossing.leaks.list[0])
	CrossingRig.hold(crossing, other, 1.5)
	assert_eq(crossing.leaks.list.size(), 1, "the teammate takes the whole 2 s")
	CrossingRig.hold(crossing, other, 0.6)
	CrossingRig.release(crossing, other)
	assert_eq(crossing.leaks.list.size(), 0)


func test_nobody_starts_on_watch() -> void:
	var raft := CrossingRig.make(self, &"raft", 4, 100.0, 60.0)
	CrossingRig.run(raft, 5.0)
	assert_eq(raft.lookout, 0, "four riders at their starting spots on a raft")
	assert_eq(raft.bow_spots().size(), 1, "one bow on a shared deck")
	FixtureRoutes.put_in()
	var boards := CrossingRig.make(self, &"test_board", 4, 0.0, 60.0)
	CrossingRig.run(boards, 5.0)
	assert_eq(boards.lookout, 0, "and on their boards")
	assert_eq(boards.bow_spots().size(), 4, "a bow on each board")
	var swim := CrossingRig.make(self, &"binoculars_swim", 1, 0.0, 60.0)
	CrossingRig.run(swim, 3.0)
	assert_eq(swim.lookout, 0, "swimmers have no bow")
	assert_eq(swim.bow_spots().size(), 0)


func test_the_crew_state_travels_as_plain_values() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SHARK_PASS, 0, CrossingBeat.Side.EAST)]
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0, beats)
	crossing.body_of(2).global_position = crossing.bow_spot(2)
	CrossingRig.run(crossing, 13.5)
	crossing.bailers[1] = 30.0
	var play: Dictionary = crossing.play_state()
	var copy := CrossingRig.make(self, &"raft", 2, 100.0, 60.0, [CrossingBeat.create(20.0, K.SHARK_PASS, 0, CrossingBeat.Side.EAST)] as Array[RefCounted])
	copy.apply_play(play)
	assert_eq(copy.lookout, 2)
	assert_true(copy.warned_early(0))
	assert_eq(copy.bailers.get(1), 30.0)
	copy.apply_play({"crew": {"lookout": 99, "early": [7, -1, "x"], "bailers": {5: 1.0, 1: INF, "a": 2.0}}})
	assert_eq(copy.lookout, 2, "a lookout who is no rider is ignored")
	assert_eq(copy.early.size(), 1, "and beats outside the plan")
	assert_eq(copy.bailers.size(), 0, "and windows of no rider or no number")


# la-cama-de-verdad: water for a thirsty friend whose bag is full.
func test_a_full_and_thirsty_friend_drinks_from_the_hand() -> void:
	var session := _session()
	var yuni := session.body(CoopSession.HOST_ID)
	var papo := session.body(PAPO)
	yuni.inventory.add(&"rain_cup", 2)
	papo.inventory.register(_item(&"pebble_fixture", 0.0, 1))
	papo.inventory.add(&"pebble_fixture", papo.inventory.slots.size())
	papo.meters.thirst = 20.0
	watch_signals(session)
	assert_eq(HandOver.check(yuni, 0, papo, false), HandOver.Reason.OK, "the hand that offers sees it too")
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.OK)
	assert_almost_eq(papo.meters.thirst, 45.0, 0.01)
	assert_eq(yuni.inventory.count_id(&"rain_cup"), 1, "one cup, not the stack")
	assert_eq(papo.inventory.count_id(&"rain_cup"), 0)
	assert_signal_emitted_with_parameters(session, "item_sipped", [CoopSession.HOST_ID, PAPO, &"rain_cup"])
	assert_signal_not_emitted(session, "item_handed")
	papo.meters.thirst = SurvivalMeters.MAX_VALUE
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.FULL, "not thirsty: the bag is what counts")
	papo.meters.thirst = 99.0
	assert_eq(session.give_for(CoopSession.HOST_ID, 0, PAPO), HandOver.Reason.FULL, "a cup is not spent on one point")
	yuni.inventory.add(&"milordo", 1)
	papo.meters.thirst = SurvivalMeters.MAX_VALUE
	papo.meters.morale = 50.0
	assert_eq(session.give_for(CoopSession.HOST_ID, 1, PAPO), HandOver.Reason.FULL, "nor for the sugar in it")
	yuni.inventory.take_one(1)
	papo.meters.thirst = 75.0
	assert_eq(HandOver.check(yuni, 0, papo, false), HandOver.Reason.OK, "thirsty enough for all of it")
	papo.meters.thirst = 20.0
	yuni.inventory.add(&"coco", 1)
	assert_eq(session.give_for(CoopSession.HOST_ID, 1, PAPO), HandOver.Reason.FULL, "a coconut has to be opened first")
	yuni.inventory.take_one(1)
	yuni.inventory.add(&"agua_de_piscina", 1)
	assert_eq(session.give_for(CoopSession.HOST_ID, 1, PAPO), HandOver.Reason.FULL, "the pool's water makes one sick")
	yuni.inventory.take_one(1)
	yuni.inventory.add(&"suero_casero", 1)
	papo.meters.heat = 60.0
	assert_eq(session.give_for(CoopSession.HOST_ID, 1, PAPO), HandOver.Reason.OK, "a serum cools as well: all of it good")
	assert_almost_eq(papo.meters.thirst, 55.0, 0.01)

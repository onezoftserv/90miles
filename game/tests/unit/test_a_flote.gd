extends GutTest
## a-flote (crossing "A broken raft floats once more"): a raft that breaks at sea floats again when
## a rider in the water lashes 2 driftwood into the wreck with a 4 s hold at its deck. It comes back
## at 20, its deck under the riders again, and they climb aboard; a second break is final. Only a
## raft's shared deck: boats, boards and swimmers have none. Host simulation on hand-written plans;
## every crossing here has exactly 1 player, offline.

const K := CrossingBeat.Kind


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()
	NetManager.leave()


# A raft at 30 that a rock breaks at 1 s (rock 40), on a 90 s plan with `more` beats after.
func _broken(more: Array[RefCounted] = []) -> Crossing:
	var beats: Array[RefCounted] = [CrossingBeat.create(1.0, K.ROCK, 0)]
	beats.append_array(more)
	var crossing := CrossingRig.make(self, &"raft", 1, 30.0, 90.0, beats)
	CrossingRig.run(crossing, 1.5)
	assert_true(crossing.integrity.broken, "the rock broke the raft")
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "and threw the rider in")
	return crossing


func _deck_terrain(crossing: Crossing) -> int:
	return crossing.sea.terrain_at(Vector2i((crossing.deck_center() / Crossing.TILE_PX).floor()))


# The rider at the sunk deck holds interact for the re-float's hold and a step more, then lets go.
func _lash(crossing: Crossing) -> void:
	var body := crossing.body_of(1)
	body.global_position = crossing.deck_center()
	CrossingRig.hold(crossing, body, crossing.tuning.refloat_hold_s + 0.2)
	CrossingRig.release(crossing, body)


func test_the_tuning_ships_two_driftwood_four_seconds_and_twenty() -> void:
	var tuning := CrossingTuning.standard()
	assert_eq(tuning.refloat_item, &"driftwood")
	assert_eq(tuning.refloat_count, 2)
	assert_eq(tuning.refloat_hold_s, 4.0)
	assert_eq(tuning.refloat_integrity, 20.0)
	assert_not_null(GameState.content.get_entry(&"items", tuning.refloat_item), "the wood is an item")


func test_a_vessel_floats_again_once() -> void:
	var raft := VesselIntegrity.create(30.0, 100.0)
	assert_false(raft.refloat(20.0), "an intact raft has nothing to float")
	assert_true(raft.hit(30.0))
	assert_true(raft.refloat(20.0), "a broken one floats again")
	assert_true(raft.intact())
	assert_eq(raft.value, 20.0)
	assert_true(raft.refloated)
	assert_true(raft.hit(20.0), "and breaks again")
	assert_false(raft.refloat(20.0), "but only once")
	assert_true(raft.broken)
	var small := VesselIntegrity.create(10.0)
	small.hit(10.0)
	assert_true(small.refloat(20.0))
	assert_eq(small.value, 10.0, "never above its maximum")
	var swimmers := VesselIntegrity.create(0.0)
	assert_false(swimmers.refloat(20.0), "swimmers have no vessel to float")


func test_solo_two_driftwood_and_a_hold_float_the_broken_raft() -> void:
	var crossing := _broken()
	var body := crossing.body_of(1)
	assert_eq(_deck_terrain(crossing), DataEnums.Terrain.DEEP, "the deck sank")
	assert_true(crossing.clinging(1), "the rider holds on to a tube")
	body.inventory.add(&"driftwood", 3)
	assert_true(crossing.can_refloat_by(1), "a rider in the water with the wood can float it")
	_lash(crossing)
	assert_true(crossing.integrity.intact(), "the raft floats again")
	assert_eq(crossing.integrity.value, 20.0)
	assert_true(crossing.integrity.refloated)
	assert_eq(body.inventory.count_id(&"driftwood"), 1, "two pieces went into the wreck")
	assert_eq(_deck_terrain(crossing), DataEnums.Terrain.BEACH, "the deck is back under their feet")
	assert_false(crossing.clinging(1), "nobody clings to a tube of a raft afloat")
	assert_false(crossing.can_refloat(), "nothing more to float")
	# The climb aboard is the usual one.
	CrossingRig.put_beside_deck(crossing, body, 4.0)
	CrossingRig.hold(crossing, body, crossing.tuning.climb_hold_s + 0.2)
	CrossingRig.release(crossing, body)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "the rider climbs back aboard")


func test_solo_without_the_wood_nothing_is_offered() -> void:
	var crossing := _broken()
	var body := crossing.body_of(1)
	body.inventory.add(&"driftwood", 1)
	assert_true(crossing.can_refloat(), "the raft could float")
	assert_false(crossing.can_refloat_by(1), "but one piece is not enough")
	_lash(crossing)
	assert_true(crossing.integrity.broken, "the hold floats nothing")
	assert_eq(body.inventory.count_id(&"driftwood"), 1, "and takes nothing")
	assert_false(crossing.refloat_by(1), "the host refuses it too")


func test_a_crew_without_the_wood_reads_how_much_floats_it() -> void:
	# Of a mate's bag this screen knows nothing: it says what it takes, never what is missing.
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 120.0)
	assert_eq(crossing.peers().size(), 2)
	for peer: int in crossing.peers():
		for slot: InventorySlot in crossing.body_of(peer).inventory.slots:
			slot.clear()
	CrossingRig.run(crossing, 1.0)
	var hud := crossing.get_node("Hud") as CrossingHud
	hud._refresh()
	crossing.integrity.hit(crossing.integrity.value)
	hud._refresh()
	assert_string_contains(hud.current_line("es"), "Vuelve con 2 maderas y flota")


func test_solo_driftwood_fished_from_the_sea_counts() -> void:
	# A driftwood piece (flotsam index 1) drifting down the rider's lane at 3 s.
	var tuning := CrossingTuning.standard()
	var piece: int = tuning.flotsam_items.find(&"driftwood")
	assert_gt(piece, -1)
	var crossing := _broken([CrossingBeat.create(3.0, K.FLOTSAM, 0, piece)])
	var body := crossing.body_of(1)
	body.inventory.add(&"driftwood", 1)
	var taken := func() -> bool: return body.inventory.count_id(&"driftwood") >= 2
	for step: int in 80:
		if taken.call():
			break
		var beat := crossing.plan.beat_at(1)
		if crossing.beat_on_sea(beat):
			body.global_position = crossing.beat_center(beat)
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_eq(body.inventory.count_id(&"driftwood"), 2, "the swimmer took the passing piece")
	_lash(crossing)
	assert_true(crossing.integrity.intact(), "and floated the raft with it")


func test_solo_a_second_break_is_final() -> void:
	var crossing := _broken([CrossingBeat.create(8.0, K.ROCK, 0)])
	var body := crossing.body_of(1)
	body.inventory.add(&"driftwood", 4)
	_lash(crossing)
	assert_true(crossing.integrity.intact())
	CrossingRig.run(crossing, 8.5 - crossing.elapsed_s)
	assert_true(crossing.integrity.broken, "the second rock breaks it again")
	assert_false(crossing.can_refloat(), "a raft floats again once")
	assert_false(crossing.can_refloat_by(1))
	_lash(crossing)
	assert_true(crossing.integrity.broken, "two more pieces float nothing")
	assert_eq(body.inventory.count_id(&"driftwood"), 2)


func test_solo_only_a_raft_floats_again() -> void:
	var boat := CrossingRig.make(self, &"fishing_boat", 1, 0.0, 60.0)
	boat.integrity.hit(boat.integrity.value)
	boat.body_of(1).inventory.add(&"driftwood", 2)
	assert_true(boat.integrity.broken, "the boat broke")
	assert_false(boat.can_refloat(), "a boat is no raft to lash together")
	var swim := CrossingRig.make(self, &"dolphins", 1, 0.0, 60.0)
	swim.body_of(1).inventory.add(&"driftwood", 2)
	assert_false(swim.can_refloat(), "swimmers have no vessel")
	FixtureRoutes.put_in()
	var board := CrossingRig.make(self, &"test_board", 1, 0.0, 60.0)
	board.body_of(1).inventory.add(&"driftwood", 2)
	board.boards[1].hit(board.boards[1].value)
	assert_false(board.can_refloat(), "a broken board stays sunk")


func test_solo_the_line_says_how_and_then_that_it_floats() -> void:
	var crossing := _broken()
	var hud := crossing.get_node("Hud") as CrossingHud
	hud._refresh()
	# Changed 2026-12-23 (a-bordo-no): alone without the wood it told them of a way out they did not have.
	assert_eq(hud.current_line("es"), "¡Se desbarató la balsa! Te falta madera pa' reflotarla (2). ¡A nadar!")
	assert_eq(hud.current_line("en"), "The raft came apart! Too little driftwood to refloat her (2 short). Swim!")
	crossing.body_of(1).inventory.add(&"driftwood", 2)
	assert_eq(hud.current_line("es"), "¡Se desbarató la balsa! Vuelve con 2 maderas y flota, una vez na' más.")
	assert_eq(hud.current_line("en"), "The raft came apart! Swim to it with 2 pieces of driftwood: it'll float once more.")
	_lash(crossing)
	hud._refresh()
	assert_eq(hud.current_line("es"), "¡Flota otra vez! Súbete, que no aguanta mucho.")


func test_solo_the_prompt_reads_reflotar_la_balsa() -> void:
	var crossing := _broken()
	var body := crossing.body_of(1)
	body.inventory.add(&"driftwood", 2)
	var point: RescuePoint = null
	for child: Node in crossing.get_children():
		if child is RescuePoint and (child as RescuePoint).kind == RescuePoint.Kind.REFLOAT:
			point = child as RescuePoint
	assert_not_null(point, "the raft has its re-float point")
	if point == null:
		return
	CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_true(point.enabled, "on while the raft can float again")
	assert_true(point.usable_by(body))
	assert_eq(point.hold_time_for(body), 4.0)
	var words := HudText.load_default()
	assert_eq(InteractPrompt.head_text(point, body, "E", words, "es"), "[E] Reflotar la balsa")
	assert_eq(InteractPrompt.head_text(point, body, "E", words, "en"), "[E] Refloat the raft")


func test_a_snapshot_carries_the_float() -> void:
	var crossing := _broken([CrossingBeat.create(8.0, K.ROCK, 0)])
	crossing.body_of(1).inventory.add(&"driftwood", 2)
	_lash(crossing)
	var afloat := CrossingSnapshot.from_dict(CrossingSnapshot.of(crossing).to_dict())
	assert_not_null(afloat)
	assert_false(afloat.broken)
	assert_true(afloat.refloated, "a joiner learns the raft was floated")
	assert_eq(afloat.value, 20.0)
	var data := CrossingSnapshot.of(crossing).to_dict()
	data.erase("refloated")
	assert_null(CrossingSnapshot.from_dict(data), "one without it is refused")


# lo-prometido: the line says that two pieces float it, and two friends in the water have one each.
func test_two_friends_with_a_piece_each_float_it() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 30.0, 90.0, [CrossingBeat.create(1.0, K.ROCK, 0)] as Array[RefCounted])
	var friend: int = crossing.peers()[1]
	for peer: int in crossing.peers():
		for slot: InventorySlot in crossing.body_of(peer).inventory.slots:
			slot.clear()
	CrossingRig.run(crossing, 1.5)
	assert_true(crossing.integrity.broken)
	crossing.body_of(friend).inventory.add(&"driftwood", 1)
	assert_false(crossing.can_refloat_by(friend), "one piece between two is not enough")
	crossing.body_of(1).inventory.add(&"driftwood", 1)
	assert_true(crossing.can_refloat_by(friend))
	assert_true(crossing.can_refloat_by(1))
	CrossingRig.run(crossing, 0.1)
	assert_eq(crossing.play_state()["wood"], 2, "and the host tells every screen")
	_lash(crossing)
	assert_true(crossing.integrity.intact())
	for peer: int in crossing.peers():
		assert_eq(crossing.body_of(peer).inventory.count_id(&"driftwood"), 0, "a piece from each")


func test_empty_hands_float_nothing_whatever_a_friend_carries() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 30.0, 90.0, [CrossingBeat.create(1.0, K.ROCK, 0)] as Array[RefCounted])
	var friend: int = crossing.peers()[1]
	CrossingRig.run(crossing, 1.5)
	crossing.body_of(1).inventory.remove_id(&"driftwood", 99)
	crossing.body_of(friend).inventory.add(&"driftwood", 2)
	assert_false(crossing.can_refloat_by(1))
	assert_true(crossing.refloat_by(friend), "whoever has the wood does it")

extends GutTest
## remainder-drop (crafting-inventory "A remainder with no room"): on the real body of exactly 1
## player, offline, a remainder that does not fit the bag is laid on the ground at the player's feet.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")


func after_each() -> void:
	NetManager.leave()


func _solo_body() -> PlayerBody:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	return body


func _lying(session: CoopSession, id: StringName) -> int:
	var count: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == id and not item.is_queued_for_deletion():
			count += item.count
	return count


func test_solo_an_empty_can_with_no_room_lands_at_the_feet() -> void:
	var body: PlayerBody = await _solo_body()
	var session := CoopSession.of(body)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"canned_food", 2)
	for i: int in 11:
		body.inventory.add(&"knife", 1)
	body.inventory.spend_use(0)
	await wait_process_frames(2)
	assert_eq(body.inventory.count_id(&"caldero"), 0)
	assert_eq(_lying(session, &"caldero"), 1, "the empty can is on the ground")
	var nearest: float = INF
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"caldero":
			nearest = minf(nearest, item.position.distance_to(body.position))
	assert_lt(nearest, 1.0, "where the player stands")


func test_solo_a_remainder_that_fits_stays_in_the_bag() -> void:
	var body: PlayerBody = await _solo_body()
	var session := CoopSession.of(body)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"canned_food", 1)
	body.inventory.spend_use(0)
	await wait_process_frames(2)
	assert_eq(body.inventory.count_id(&"caldero"), 1)
	assert_eq(_lying(session, &"caldero"), 0)


# lo-tuyo: what an item's use gives is never lost to a full bag.
func test_solo_a_kit_taken_apart_with_a_full_bag_leaves_every_piece() -> void:
	var body: PlayerBody = await _solo_body()
	var session := CoopSession.of(body)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	assert_eq(body.inventory.add(&"rain_catcher_kit", 1), 1)
	for i: int in body.inventory.slots.size() - 1:
		body.inventory.add(&"knife", 1)
	var kit := GameState.content.get_entry(&"items", &"rain_catcher_kit") as ItemData
	var gives: Dictionary[StringName, int] = {}
	var apart: int = -1
	for index: int in kit.uses.size():
		for effect: EffectData in kit.uses[index].effects:
			if effect.kind == EffectData.Kind.GIVE_ITEM:
				apart = index
				gives[effect.ref_id] = gives.get(effect.ref_id, 0) + effect.count
	assert_gt(gives.size(), 1, "the tarp and the sticks")
	assert_true(ItemUser.use(body, 0, apart))
	await wait_process_frames(2)
	assert_eq(body.inventory.count_id(&"rain_catcher_kit"), 0)
	for id: StringName in gives:
		assert_eq(body.inventory.count_id(id) + _lying(session, id), gives[id], "%s: carried or at the feet" % id)

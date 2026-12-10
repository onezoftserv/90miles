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

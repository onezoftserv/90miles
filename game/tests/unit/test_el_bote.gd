extends GutTest
## el-bote (Don't Starve Together's loot that bounces where it lands), with exactly 1 player,
## offline: a thrown item hops once more as it lands, in whole pixels, then lies still; a remainder
## with no room in the bag drops from the player's hands to the feet; neither moves where the item
## lies or when it can be taken.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")


func after_each() -> void:
	NetManager.leave()


func test_a_thrown_item_bounces_once_where_it_lands() -> void:
	var item := (load("res://scenes/items/world_item.tscn") as PackedScene).instantiate() as WorldItem
	item.item_id = &"crab_raw"
	item.position = Vector2(100, 100)
	item.fly_from = Vector2(90, 100)
	add_child_autofree(item)
	item.step(WorldItem.FLY_S)
	assert_eq(item.look.position, Vector2.ZERO, "it touches down")
	assert_almost_eq(item.bounce_left_s, WorldItem.BOUNCE_S, 0.001, "and hops again")
	item.step(WorldItem.BOUNCE_S / 2.0)
	assert_eq(item.look.position, Vector2(0.0, -WorldItem.BOUNCE_PX), "a whole-pixel hop at its top")
	item.step(WorldItem.BOUNCE_S)
	assert_eq(item.look.position, Vector2.ZERO, "then lies still")
	assert_eq(item.bounce_left_s, 0.0)
	assert_eq(item.position, Vector2(100, 100), "it lies where it lies the whole time")


func test_an_item_laid_in_place_never_bounces() -> void:
	var item := (load("res://scenes/items/world_item.tscn") as PackedScene).instantiate() as WorldItem
	item.item_id = &"crab_raw"
	item.position = Vector2(100, 100)
	add_child_autofree(item)
	item.step(0.1)
	assert_eq(item.bounce_left_s, 0.0)
	assert_eq(item.look.position, Vector2.ZERO)


func test_solo_a_remainder_drops_from_the_hands() -> void:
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
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"canned_food", 2)
	for i: int in 11:
		body.inventory.add(&"knife", 1)
	body.inventory.spend_use(0)
	await wait_process_frames(1)
	var dropped: WorldItem = null
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"caldero":
			dropped = item
	assert_not_null(dropped, "the empty can is on the ground")
	if dropped == null:
		return
	assert_eq(dropped.fly_from, body.position + PlayerBody.HANDS_PX, "drawn from the hands")
	assert_lt(dropped.position.distance_to(body.position), 1.0, "and it lies at the feet")
	assert_true(dropped.interactable.enabled, "it can be taken at once")

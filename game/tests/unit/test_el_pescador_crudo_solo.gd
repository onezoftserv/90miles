extends GutTest
## el-pescador-crudo with exactly 1 player, offline, through the real use path: raw fish and raw crab
## can poison anyone who eats them, but never the Pescador (content-batch-9).

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")


func after_each() -> void:
	EffectApplier.roll = Callable()
	NetManager.leave()


func _solo(background: StringName) -> PlayerBody:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.background_id = background
	body.meters.hunger = 40.0
	# Every poison roll lands.
	EffectApplier.roll = func() -> float: return 0.0
	return body


func _eat(body: PlayerBody, id: StringName) -> void:
	body.inventory.add(id, 1)
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			assert_true(ItemUser.use(body, i, 0), "eats the %s" % id)
			return
	fail_test("no %s in the strip" % id)


func test_solo_raw_fish_and_crab_can_poison_anyone_else() -> void:
	var body: PlayerBody = await _solo(&"maestro")
	_eat(body, &"fish_raw")
	assert_true(body.meters.has_status(DataEnums.Status.POISON), "raw fish: poisoned")


func test_solo_the_pescador_eats_raw_fish_unharmed() -> void:
	var body: PlayerBody = await _solo(&"pescador")
	_eat(body, &"fish_raw")
	assert_false(body.meters.has_status(DataEnums.Status.POISON), "a fisherman's stomach")
	assert_gt(body.meters.hunger, 40.0, "and it still feeds")


func test_solo_the_pescador_eats_raw_crab_unharmed() -> void:
	var body: PlayerBody = await _solo(&"pescador")
	_eat(body, &"crab_raw")
	assert_false(body.meters.has_status(DataEnums.Status.POISON))

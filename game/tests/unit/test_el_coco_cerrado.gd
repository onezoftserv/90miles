extends GutTest
## The run bot (tests/helpers/run_bot.gd) with a friend on the ground and a coconut, offline. A closed coconut stands
## nobody up without a blade: the bot borrows one, or uses something else. It used to kneel there offering the closed
## coconut until the friend died.

const SEED: int = 39
const COCO: StringName = &"coco"
const KNIFE: StringName = &"knife"
const WATER: StringName = &"bolsa_de_agua"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func test_it_borrows_the_blade_for_the_friend_on_the_ground() -> void:
	var bot: RunBot = await _party(3)
	_give(bot, 0, [COCO])
	_give(bot, 1, [KNIFE])
	_give(bot, 2, [])
	var friend: PlayerBody = bot.agents[2].body
	friend.meters.add(DataEnums.Meter.HEALTH, -friend.meters.health)
	bot.call(&"_step")
	assert_true(friend.meters.downed, "down, not dead")
	_play_until(bot, func() -> bool: return not friend.meters.downed)
	assert_false(friend.meters.downed or friend.meters.dead, "stood up")
	assert_eq(bot.agents[0].body.inventory.count_id(COCO), 0, "with the coconut")
	await bot.call(&"_end")


func test_with_no_blade_in_the_party_it_uses_what_opens() -> void:
	var bot: RunBot = await _party(2)
	_give(bot, 0, [COCO, WATER])
	_give(bot, 1, [])
	var friend: PlayerBody = bot.agents[1].body
	friend.meters.add(DataEnums.Meter.HEALTH, -friend.meters.health)
	bot.call(&"_step")
	assert_true(friend.meters.downed, "down, not dead")
	_play_until(bot, func() -> bool: return not friend.meters.downed)
	assert_false(friend.meters.downed or friend.meters.dead, "stood up")
	assert_eq(bot.agents[0].body.inventory.count_id(COCO), 1, "the coconut stays closed")
	await bot.call(&"_end")


func test_alone_nobody_is_offered_a_coconut() -> void:
	var bot: RunBot = await _party(1)
	_give(bot, 0, [COCO])
	assert_false(bool(bot.call(&"_try_revive", bot.agents[0])), "nobody to stand up")
	assert_eq(bot.agents[0].task, &"", "and its own work goes on")
	await bot.call(&"_end")


func _party(count: int) -> RunBot:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.set(&"_host", host)
	bot.run_seed = SEED
	bot.policy = RunBot.Policy.ATTENTIVE
	bot.players = count
	bot.call(&"_apply_policy")
	await bot.call(&"_start")
	for node: Node in bot.session.pickups.get_children():
		node.free()
	return bot


func _give(bot: RunBot, index: int, ids: Array[StringName]) -> void:
	var body: PlayerBody = bot.agents[index].body
	for meter: DataEnums.Meter in [DataEnums.Meter.HUNGER, DataEnums.Meter.THIRST, DataEnums.Meter.ENERGY]:
		body.meters.set_value(meter, 100.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	for id: StringName in ids:
		assert_eq(body.inventory.add(id, 1), 1, "%s fits" % id)


func _play_until(bot: RunBot, done: Callable) -> void:
	for i: int in roundi(60.0 / RunBot.LAND_STEP_S):
		bot.call(&"_look")
		for agent: RunBot.Agent in bot.agents:
			bot.call(&"_drive", agent, bot.call(&"_raid_on"))
		bot.call(&"_step")
		if done.call():
			return

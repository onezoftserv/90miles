extends GutTest
## The run bot (tests/helpers/run_bot.gd) with a full bag, exactly 1 player, offline: a raft part it could not take for
## want of room is fetched again with room made for it. It used to leave the part for good and stand beside an unmade
## raft, or one too loose to set out, until its time ran out, which the balance tables read as a run lost.

const SEED: int = 39
const ROPE: StringName = &"rope"
const JUNK: StringName = &"cloth"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func test_it_makes_room_for_the_rope_it_left() -> void:
	var bot: RunBot = await _bot_with_a_full_bag()
	assert_gt(int(bot.call(&"_site").stage_missing_items().get(ROPE, 0)), 0, "the raft wants rope")
	_fetches_the_rope(bot)
	await bot.call(&"_end")


func test_it_makes_room_for_the_rope_a_loose_raft_needs() -> void:
	var bot: RunBot = await _bot_with_a_full_bag()
	(bot.call(&"_site") as BuildSite).finish_whole()
	var raft: Raft = bot.call(&"_raft")
	assert_not_null(raft)
	raft.integrity = 1.0
	assert_true(IslandRoutes.too_loose(raft.integrity), "the game refuses it")
	var body: PlayerBody = bot.agents[0].body
	body.inventory.slots[0].item_id = RunBot.DRIFTWOOD
	_fetches_the_rope(bot)
	await bot.call(&"_end")


func _bot_with_a_full_bag() -> RunBot:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.set(&"_host", host)
	bot.run_seed = SEED
	bot.policy = RunBot.Policy.ATTENTIVE
	bot.players = 1
	bot.call(&"_apply_policy")
	await bot.call(&"_start")
	for node: Node in bot.session.pickups.get_children():
		node.free()
	var body: PlayerBody = bot.agents[0].body
	for slot: InventorySlot in body.inventory.slots:
		slot.item_id = JUNK
		slot.count = 1
	for meter: DataEnums.Meter in [DataEnums.Meter.HUNGER, DataEnums.Meter.THIRST, DataEnums.Meter.ENERGY]:
		body.meters.set_value(meter, 100.0)
	return bot


func _fetches_the_rope(bot: RunBot) -> void:
	var body: PlayerBody = bot.agents[0].body
	assert_ne(body.inventory.room_for(ROPE), Inventory.Room.ROOM_OK, "no room for it")
	var rope: WorldItem = bot.session.spawn_pickup(ROPE, 1, bot.session.to_local(body.global_position))
	for i: int in roundi(60.0 / RunBot.LAND_STEP_S):
		bot.call(&"_look")
		bot.call(&"_drive", bot.agents[0], bot.call(&"_raid_on"))
		bot.call(&"_step")
		if body.inventory.count_id(ROPE) > 0:
			break
	assert_eq(body.inventory.count_id(ROPE), 1, "it came back for it")
	assert_true(not is_instance_valid(rope) or rope.is_queued_for_deletion())

extends GutTest
## la-pesca-del-bot: the run bot (tests/helpers/run_bot.gd) fishes and roasts, with exactly 1 player,
## offline (no hosting, no port, no second peer). The careful bot starts a real run on the sandbar
## (the run-bot seed of test_run_bot.gd), the island is stripped of every pick-up and coconut so
## nothing else feeds it, and it is driven step by step through its own `_drive` and `_step`:
## - hungry with a line in its bags, it walks to dry ground with deep water in the line's reach,
##   holds the work and brings up a fish (the hand's dice are pinned to a bite), and eats it;
## - hungry with a raw fish and a fire burning near, it puts the fish on the sticks, waits out the
##   cook time, takes it off roasted and eats it roasted;
## - with fishing off (`--fish=0`) the same bot eats the raw fish raw;
## - fed, short of spare food and with a line, it fishes for spares only while it stands by its raft
##   (RunBot.SPARES_NEAR_RAFT_TILES), never across the island, so the launch is a few steps away.

const SEED: int = 39
const FISH: StringName = &"fish_raw"
const COOKED: StringName = &"fish_cooked"
const LINE: StringName = &"fishing_line"
const FIRE: StringName = &"fire"
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	HandWork.roll = Callable()
	WeatherManager.stop()
	NetManager.leave()


# A careful solo bot on its first island with nothing on it to eat, its bags empty, hungry, not
# thirsty and rested.
func _hungry_bot(fishes: bool) -> RunBot:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.fish = 1 if fishes else 0
	bot.set(&"_host", host)
	bot.run_seed = SEED
	bot.policy = RunBot.Policy.ATTENTIVE
	bot.players = 1
	bot.call(&"_apply_policy")
	bot.knows_water = true
	bot.knows_fish = fishes
	await bot.call(&"_start")
	for node: Node in bot.session.pickups.get_children():
		node.free()
	for palm: Palm in bot.shell.island.palms:
		palm.coconuts = 0
	var body: PlayerBody = bot.agents[0].body
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.meters.set_value(DataEnums.Meter.HUNGER, 30.0)
	body.meters.set_value(DataEnums.Meter.THIRST, 100.0)
	body.meters.set_value(DataEnums.Meter.ENERGY, 100.0)
	return bot


# Drives the bot for at most `seconds` of game time, until `done` holds.
func _drive(bot: RunBot, seconds: float, done: Callable) -> void:
	for i: int in roundi(seconds / RunBot.LAND_STEP_S):
		bot.call(&"_look")
		for agent: RunBot.Agent in bot.agents:
			bot.call(&"_drive", agent, bot.call(&"_raid_on"))
		bot.call(&"_step")
		if done.call():
			return
		if i % 250 == 249:
			await bot.call(&"_pump", 1)


# A lit fire on free ground near the body, built by the host's own path.
func _fire_near(bot: RunBot) -> Fire:
	var body: PlayerBody = bot.agents[0].body
	var recipe := GameState.content.get_entry(&"recipes", FIRE) as RecipeData
	var at: Vector2 = bot.call(&"_ground_spot", body.global_position + Vector2(48.0, 0.0), recipe, false)
	assert_ne(at, Vector2.INF, "free ground for a fire")
	var fire := bot.session.spawn_structure(recipe, bot.session.to_local(at)) as Fire
	assert_not_null(fire, "the host built a fire")
	assert_true(fire.lit, "it burns")
	return fire


func _food(bot: RunBot, key: String) -> int:
	return int((bot.get(&"_food_counts") as Dictionary).get(key, 0))


func test_a_hungry_careful_bot_fishes_with_a_line_where_deep_water_is_in_reach() -> void:
	var bot: RunBot = await _hungry_bot(true)
	var body: PlayerBody = bot.agents[0].body
	body.inventory.add(LINE, 1)
	HandWork.roll = func() -> float: return 0.0
	await _drive(bot, 400.0, func() -> bool: return _food(bot, "fish_line") >= 1)
	assert_eq(_food(bot, "fish_line"), 1, "a fish came up on the line")
	assert_true(body.crafter.hand_work.near_deep_water(body), "it fished where deep water is in the line's reach")
	assert_eq(body.inventory.count_id(FISH), 1, "the fish is in the bag")
	assert_eq(bot.agents[0].task, &"", "a need ends at the first fish")
	await _drive(bot, 60.0, func() -> bool: return body.inventory.count_id(FISH) == 0)
	assert_eq(body.inventory.count_id(FISH), 0, "and it ate it")
	assert_gt(body.meters.hunger, 50.0, "the fish fed it")
	assert_eq(body.inventory.count_id(LINE), 1, "the line is kept")
	await bot.call(&"_end")


func test_a_hungry_careful_bot_roasts_its_raw_fish_on_a_burning_fire_and_eats_it_roasted() -> void:
	var bot: RunBot = await _hungry_bot(true)
	var body: PlayerBody = bot.agents[0].body
	var fire := _fire_near(bot)
	body.inventory.add(FISH, 1)
	await _drive(bot, 120.0, func() -> bool: return _food(bot, "ate_roasted") >= 1)
	assert_eq(_food(bot, "roasted"), 1, "the fish came off the sticks roasted")
	assert_eq(_food(bot, "ate_roasted"), 1, "and was eaten roasted")
	assert_eq(_food(bot, "ate_raw"), 0, "nothing was eaten raw")
	assert_eq(body.inventory.count_id(FISH), 0, "no raw fish left")
	assert_eq(body.inventory.count_id(COOKED), 0, "the roasted fish was eaten")
	assert_eq(fire.roast.count, 0, "the sticks are bare")
	assert_gt(body.meters.hunger, 60.0, "it fed it")
	assert_false(body.meters.has_status(DataEnums.Status.POISON), "roasted fish poisons no one")
	await bot.call(&"_end")


func test_with_fishing_off_the_bot_eats_its_raw_fish_raw() -> void:
	var bot: RunBot = await _hungry_bot(false)
	var body: PlayerBody = bot.agents[0].body
	var fire := _fire_near(bot)
	body.inventory.add(FISH, 1)
	await _drive(bot, 60.0, func() -> bool: return body.inventory.count_id(FISH) == 0)
	assert_eq(body.inventory.count_id(FISH), 0, "the fish was eaten")
	assert_eq(_food(bot, "roasted"), 0, "nothing was roasted")
	assert_eq(_food(bot, "ate_raw"), 1, "it was eaten raw")
	assert_eq(fire.roast.count, 0, "nothing went on the sticks")
	await bot.call(&"_end")


func test_fishing_for_spares_happens_only_by_the_raft() -> void:
	var bot: RunBot = await _hungry_bot(true)
	var agent: RunBot.Agent = bot.agents[0]
	var body: PlayerBody = agent.body
	body.meters.set_value(DataEnums.Meter.HUNGER, 100.0)
	body.inventory.add(LINE, 1)
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = "Raft"
	raft.position = bot.session.to_local(body.global_position + Vector2(RunBot.SPARES_NEAR_RAFT_TILES * RunBot.TILE * 4.0, 0.0))
	bot.session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	assert_true(bot.call(&"_spares_short", agent), "fed, but short of spare food")
	assert_false(bot.call(&"_by_raft", agent), "it stands far from its raft")
	assert_false(bot.call(&"_fish", agent, true), "so it does not go fishing for spares")
	assert_ne(agent.task, &"fish", "no fishing task")
	body.global_position = raft.global_position
	assert_true(bot.call(&"_by_raft", agent), "on the raft it stands by it")
	await bot.call(&"_end")

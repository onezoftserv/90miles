extends GutTest
## cada-oficio-cumple: the run bot (tests/helpers/run_bot.gd) plays the Músico as a Músico, with exactly 1
## player, offline (no hosting, no port, no second peer). Its tables step the run by hand with the tree
## paused, so his Sabor never filled there and every table measured him without a song:
## - his work on the raft fills the meter in the bot's own steps;
## - with a song that speeds the work open, he plays his maracas before he goes on building;
## - with a patrol boat in earshot he does not, and no other oficio ever does.

const SEED: int = 3
const GUAGUANCO: StringName = &"guaguanco"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _bot(oficio: StringName) -> RunBot:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.set(&"_host", host)
	bot.run_seed = SEED
	bot.policy = RunBot.Policy.ATTENTIVE
	bot.players = 1
	bot.oficio = oficio
	bot.call(&"_apply_policy")
	await bot.call(&"_start")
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


func test_his_work_fills_the_meter_and_he_plays_before_he_builds_on() -> void:
	var bot: RunBot = await _bot(&"musico")
	var sabor := Sabor.of(bot.agents[0].body)
	await _drive(bot, 90.0, func() -> bool: return sabor.value > 10.0)
	assert_gt(sabor.value, 10.0, "the work fills it")
	sabor.value = 60.0
	await _drive(bot, 60.0, func() -> bool: return sabor.song() != null)
	assert_eq(sabor.song_id, GUAGUANCO, "he plays the song that speeds the work")
	assert_lt(sabor.value, 30.0, "and it is spent")
	await bot.call(&"_end")


func test_not_with_the_patrol_in_earshot() -> void:
	var bot: RunBot = await _bot(&"musico")
	var agent: RunBot.Agent = bot.agents[0]
	Sabor.of(agent.body).value = 60.0
	var boats: Array[Creature] = LaunchSight.boats_of(bot.session)
	assert_false(boats.is_empty(), "the sandbar has its patrol boat")
	boats[0].global_position = agent.body.global_position + Vector2(13.0 * 16.0, 0.0)
	assert_false(bot.call(&"_play_song", agent), "it would hear them")
	boats[0].global_position = agent.body.global_position + Vector2(40.0 * 16.0, 0.0)
	assert_true(bot.call(&"_play_song", agent))
	await bot.call(&"_end")


func test_nobody_else_plays() -> void:
	var bot: RunBot = await _bot(&"pescador")
	var agent: RunBot.Agent = bot.agents[0]
	agent.body.inventory.add(&"maracas", 1)
	Sabor.of(agent.body).value = 100.0
	assert_false(bot.call(&"_play_song", agent))
	await bot.call(&"_end")

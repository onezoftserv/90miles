extends GutTest
## todos-a-la-cama: the careful run bot (tests/helpers/run_bot.gd) and the family's bed, offline. The raft takes everybody
## or nobody, so with friends a bot lies down for a day only when nobody would stand waiting for it. Each used to go for
## itself: the others got thirsty at the raft, then it was their turn, and the raft never left. Alone nobody waits. After a
## hit in the bed it leaves the bed alone for a while instead of lying down again while it still hurts.

const SEED: int = 39
const HOUSE: StringName = &"casa_de_la_familia"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func test_one_worn_friend_does_not_keep_the_others_waiting() -> void:
	var bot: RunBot = await _by_the_bed(4)
	_wear(bot, 0)
	assert_false(_goes(bot, 0), "three would wait a day at the raft")
	for i: int in [1, 2]:
		_wear(bot, i)
	assert_false(_goes(bot, 0), "one would still wait")
	await bot.call(&"_end")


func test_all_worn_go_together() -> void:
	var bot: RunBot = await _by_the_bed(4)
	for i: int in 4:
		_wear(bot, i)
	assert_true(_goes(bot, 0), "nobody waits: all are worn")
	bot.agents[0].body.meters.set_value(DataEnums.Meter.HUNGER, 100.0)
	bot.agents[0].body.rest_state = PlayerBody.REST_BED
	assert_true(_goes(bot, 1), "who lies in it already waits for nobody")
	bot.agents[0].body.rest_state = 0
	assert_false(_goes(bot, 2), "who is up again and rested would wait")
	bot.agents[0].body.captive = true
	assert_true(_goes(bot, 2), "a friend who cannot act does not wait at the raft")
	bot.agents[0].body.captive = false
	await bot.call(&"_end")


func test_alone_a_worn_bot_goes_and_a_rested_one_does_not() -> void:
	var bot: RunBot = await _by_the_bed(1)
	assert_false(_goes(bot, 0), "rested")
	_wear(bot, 0)
	assert_true(_goes(bot, 0), "worn, and nobody waits")
	await bot.call(&"_end")


func test_alone_a_hit_in_the_bed_keeps_it_out_for_a_while() -> void:
	var bot: RunBot = await _by_the_bed(1)
	_wear(bot, 0)
	bot.call(&"_on_rest_woke", bot.agents[0].peer, RestKeeper.Note.WOKE_THREAT)
	assert_true(_goes(bot, 0), "a raid is the keeper's to refuse")
	bot.call(&"_on_rest_woke", bot.agents[0].peer, RestKeeper.Note.WOKE_HIT)
	assert_false(_goes(bot, 0), "what hurt it goes on")
	bot.game_s += RunBot.BED_AGAIN_S
	assert_true(_goes(bot, 0), "and later it tries again")
	await bot.call(&"_end")


# A careful party rested and fed, on an island whose hurricane has passed, with the family's bed on it.
func _by_the_bed(count: int) -> RunBot:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.set(&"_host", host)
	bot.run_seed = SEED
	bot.policy = RunBot.Policy.ATTENTIVE
	bot.players = count
	bot.call(&"_apply_policy")
	await bot.call(&"_start")
	var storm := HurricaneKeeper.new()
	storm.name = HurricaneKeeper.NAME
	bot.session.add_child(storm)
	storm.gone = true
	var bed := Bed.new()
	bot.session.add_child(bed)
	bed.global_position = bot.agents[0].body.global_position
	bed.setup(bot.session, GameState.content.get_entry(&"pois", HOUSE) as PoiData)
	for agent: RunBot.Agent in bot.agents:
		for meter: DataEnums.Meter in [DataEnums.Meter.HUNGER, DataEnums.Meter.THIRST, DataEnums.Meter.ENERGY]:
			agent.body.meters.set_value(meter, 100.0)
	return bot


func _wear(bot: RunBot, index: int) -> void:
	bot.agents[index].body.meters.set_value(DataEnums.Meter.HUNGER, 40.0)


# Whether the bot sets out for the bed now; its task is dropped again.
func _goes(bot: RunBot, index: int) -> bool:
	var agent: RunBot.Agent = bot.agents[index]
	var goes: bool = bot.call(&"_bed_errand", agent)
	assert_eq(agent.task == &"bed", goes, "the task is the bed's")
	bot.call(&"_clear", agent)
	return goes

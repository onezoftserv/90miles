extends GutTest
## la-iguana-no-manda: the run bot (tests/helpers/run_bot.gd) beside its finished raft with an iguana at bay near it,
## with exactly 1 player, offline (no hosting, no port, no second peer). A cornered iguana comes after nobody and stays
## for as long as somebody is in sight, and the bot stepped back from it, came back and stepped back again for two days,
## until it died of thirst beside a raft that was ready to go:
## - out of its bite, the iguana holds nothing up: the raft puts to sea;
## - within its bite the bot steps away, as before, while the raft cannot go;
## - and goes all the same once it can: a bite costs less than staying for good.

const SEED: int = 3
const IGUANA: CreatureData = preload("res://resources/creatures/iguana.tres")
const TILE: float = 16.0
## Where the one of seed 8812 stood: past its bite, and under the 2.2 tiles at which a crab is stepped away from.
const NEAR_TILES: float = 2.1
const LAUNCH_S: float = 60.0


# An iguana with rock on every side: no step to take, so it turns at bay for whoever it sees.
class Cornered extends PassiveFlee:
	func can_stand(_creature: Creature, _world: CreatureWorld, _position: Vector2) -> bool:
		return false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A careful bot, full and rested, beside its finished raft, and an iguana at bay `tiles` from the raft.
func _beside_the_raft(tiles: float) -> RunBot:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.set(&"_host", host)
	bot.run_seed = SEED
	bot.policy = RunBot.Policy.ATTENTIVE
	bot.players = 1
	bot.call(&"_apply_policy")
	await bot.call(&"_start")
	(bot.call(&"_site") as BuildSite).finish_whole()
	var raft: Raft = bot.call(&"_raft")
	var body: PlayerBody = bot.agents[0].body
	body.global_position = raft.global_position
	for meter: DataEnums.Meter in [DataEnums.Meter.HUNGER, DataEnums.Meter.THIRST, DataEnums.Meter.ENERGY]:
		body.meters.set_value(meter, 100.0)
	# No boat out there: the raft may go at once.
	for boat: Creature in LaunchSight.boats_of(bot.session):
		boat.free()
	var spawner := bot.session.get_node(^"Creatures") as CreatureSpawner
	var iguana: Creature = spawner.spawn_at(IGUANA, bot.session.to_local(raft.global_position) + Vector2(-tiles * TILE, 0.0))
	iguana.brain = Cornered.new()
	iguana.brain.enter(PassiveFlee.State.BAY)
	bot.call(&"_begin", bot.agents[0], &"launch", raft, raft.global_position)
	return bot


# Drives the bot for at most `seconds` of game time; whether it put to sea.
func _leaves(bot: RunBot, seconds: float) -> bool:
	for i: int in roundi(seconds / RunBot.LAND_STEP_S):
		bot.call(&"_look")
		bot.call(&"_drive", bot.agents[0], false)
		bot.call(&"_step")
		if bot.session.has_left(1):
			return true
	return false


func test_out_of_its_bite_it_holds_nothing_up() -> void:
	var bot: RunBot = await _beside_the_raft(NEAR_TILES)
	assert_true(await _leaves(bot, LAUNCH_S), "the raft puts to sea with the iguana looking on")
	await bot.call(&"_end")


func test_within_its_bite_the_raft_goes_all_the_same() -> void:
	var bot: RunBot = await _beside_the_raft(0.8)
	assert_true(await _leaves(bot, LAUNCH_S), "a bite costs less than staying for good")
	await bot.call(&"_end")


func test_its_bite_is_stepped_away_from_while_there_is_no_leaving() -> void:
	var bot: RunBot = await _beside_the_raft(0.8)
	var agent: RunBot.Agent = bot.agents[0]
	agent.task = &"wait"
	assert_true(bot.call(&"_evade", agent), "in reach of its bite it steps back")
	agent.body.global_position += Vector2(TILE, 0.0)
	assert_false(bot.call(&"_evade", agent), "and no farther than that")
	await bot.call(&"_end")

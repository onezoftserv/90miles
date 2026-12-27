extends GutTest
## la-iguana-no-manda: the run bot (tests/helpers/run_bot.gd) beside its finished raft with an iguana at bay near it,
## with exactly 1 player, offline (no hosting, no port, no second peer). A cornered iguana comes after nobody and stays
## for as long as somebody is in sight, and the bot stepped back from it, came back and stepped back again for two days,
## until it died of thirst beside a raft that was ready to go:
## - out of its bite, the iguana holds nothing up: the raft puts to sea;
## - within its bite the bot steps away, as before, while the raft cannot go;
## - and goes all the same once it can: a bite costs less than staying for good.
## The same with a boa, that never leaves its hole and rises again at every step back: one on the way is gone round, and
## what lies beside one is left for good after a while (it stood eight minutes before one, in the lighthouse's garden).

const SEED: int = 3
const IGUANA: CreatureData = preload("res://resources/creatures/iguana.tres")
const BOA: CreatureData = preload("res://resources/creatures/boa.tres")
const ROPE: StringName = &"rope"
const TILE: float = 16.0
## Where the one of seed 8812 stood: past its bite, and under the 2.2 tiles at which a crab is stepped away from.
const NEAR_TILES: float = 2.1
const LAUNCH_S: float = 60.0
## Tiles from the bot to the rope it goes for.
const WALK: int = 8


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


# A careful bot with nothing to do but fetch a rope, `WALK` tiles east of it over open sand, and a boa up from its hole
# `boa_tiles` along that way.
func _with_a_boa_on_the_way(boa_tiles: float) -> RunBot:
	var bot: RunBot = await _beside_the_raft(NEAR_TILES)
	for creature: Node in bot.session.entities.get_children():
		if creature is Creature:
			creature.free()
	for node: Node in bot.session.pickups.get_children():
		node.free()
	var from: Vector2i = _open_sand(bot)
	assert_ne(from, Vector2i(-1, -1), "open sand to walk on")
	var body: PlayerBody = bot.agents[0].body
	body.global_position = bot.call(&"_center", from)
	var rope: WorldItem = bot.session.spawn_pickup(ROPE, 1, bot.session.to_local(body.global_position) + Vector2(WALK * TILE, 0.0))
	var spawner := bot.session.get_node(^"Creatures") as CreatureSpawner
	spawner.spawn_at(BOA, bot.session.to_local(body.global_position) + Vector2(boa_tiles * TILE, 0.0))
	bot.call(&"_clear", bot.agents[0])
	bot.call(&"_begin_pickup", bot.agents[0], rope)
	return bot


# The west end of a dry stretch with room to go round on both sides, or (-1, -1).
func _open_sand(bot: RunBot) -> Vector2i:
	var dry: AStarGrid2D = bot.get(&"_dry")
	for y: int in range(dry.region.position.y + 5, dry.region.end.y - 5):
		for x: int in range(dry.region.position.x + 1, dry.region.end.x - WALK - 1):
			var open: bool = true
			for dy: int in range(-4, 5):
				for dx: int in range(0, WALK + 1):
					open = open and not dry.is_point_solid(Vector2i(x + dx, y + dy))
			if open:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


# Drives the bot until its task is over, `seconds` at most; the seconds it took.
func _until_it_is_done(bot: RunBot, seconds: float) -> float:
	for i: int in roundi(seconds / RunBot.LAND_STEP_S):
		bot.call(&"_look")
		bot.call(&"_drive", bot.agents[0], false)
		bot.call(&"_step")
		if bot.agents[0].task != &"pickup":
			return i * RunBot.LAND_STEP_S
	return seconds


func test_a_boa_on_the_way_is_gone_round() -> void:
	var bot: RunBot = await _with_a_boa_on_the_way(WALK / 2.0)
	assert_lt(await _until_it_is_done(bot, 60.0), 20.0, "it goes round")
	assert_eq(bot.agents[0].body.inventory.count_id(ROPE), 1, "and has the rope")
	await bot.call(&"_end")


func test_what_lies_beside_a_boa_is_left_after_a_while() -> void:
	var bot: RunBot = await _with_a_boa_on_the_way(float(WALK))
	assert_lt(await _until_it_is_done(bot, 200.0), 60.0, "it does not stand there for good")
	await bot.call(&"_end")

extends GutTest
## donde-no-hay-monte: the run bot (tests/helpers/run_bot.gd) on an island with neither scrub nor mangrove, as the rocky
## key is, offline. It knew no other hiding, so with the patrol's light on it, it stood still on the beach, and it did not
## run from the squad that landed there: four of them were taken back to island 2 four times in one run. Now it does what
## the patrol's own hints say: under a roof, or out of the light and away from the soldiers. With cover it hides as before.

const SEED: int = 39
const TILE: float = 16.0
const BOAT: CreatureData = preload("res://resources/creatures/patrol_boat.tres")


# A squad rowing in to `landing`.
class RowingIn extends PatrolRoute:
	var landing: Vector2i = Vector2i.ZERO

	func landing_cell() -> Vector2i:
		return landing

	func squad_leaving() -> bool:
		return false

	func tick(_creature_node: Creature, _creatures: CreatureWorld, _delta: float) -> void:
		pass


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func test_alone_it_steps_out_of_the_light() -> void:
	var bot: RunBot = await _with_a_boat(1)
	var agent: RunBot.Agent = bot.agents[0]
	_boat(bot).light_on = true
	bot.call(&"_drive", agent, false)
	assert_eq(agent.task, &"cover", "in the light it hides")
	assert_true(bot.call(&"_boat_reaches", agent.body.global_position), "it stands in the light's reach")
	assert_false(bot.call(&"_boat_reaches", agent.goal), "and goes where the light does not reach")
	await bot.call(&"_end")


func test_alone_a_roof_nearer_than_that_will_do() -> void:
	var bot: RunBot = await _with_a_boat(1)
	var agent: RunBot.Agent = bot.agents[0]
	var built: IslandLayout = bot.get(&"_built")
	var near: Vector2i = _step_of(bot, agent)
	built.terrain.shaded[near] = true
	_boat(bot).light_on = true
	bot.call(&"_start_cover", agent)
	assert_eq(CreatureNav.cell_of(agent.goal), near, "in the shade of the roof beside it")
	await bot.call(&"_end")


func test_with_scrub_it_hides_in_it_as_before() -> void:
	var bot: RunBot = await _with_a_boat(1)
	var agent: RunBot.Agent = bot.agents[0]
	var built: IslandLayout = bot.get(&"_built")
	var near: Vector2i = _step_of(bot, agent)
	built.terrain.cells[near] = DataEnums.Terrain.SCRUB
	_boat(bot).light_on = true
	bot.call(&"_start_cover", agent)
	assert_eq(CreatureNav.cell_of(agent.goal), near, "in the scrub, light or no light")
	await bot.call(&"_end")


func test_every_one_of_four_goes_away_from_the_landing() -> void:
	var bot: RunBot = await _with_a_boat(4)
	var squad := RowingIn.new()
	squad.landing = CreatureNav.cell_of(bot.agents[0].body.global_position)
	var boat: Creature = _boat(bot)
	boat.brain = squad
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	for agent: RunBot.Agent in bot.agents:
		assert_true(bot.call(&"_lie_low", agent), "the squad is near: it hides")
		assert_eq(agent.task, &"lie_low")
		assert_true(agent.running, "at a run")
		assert_false(bot.call(&"_squad_at", agent.goal, squad, true), "out of the soldiers' sight")
	await bot.call(&"_end")


# A careful party, full and rested, all by the first one, on an island without scrub, mangrove or roofs, and one patrol
# boat beside them with its light off.
func _with_a_boat(count: int) -> RunBot:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.set(&"_host", host)
	bot.run_seed = SEED
	bot.policy = RunBot.Policy.ATTENTIVE
	bot.players = count
	bot.call(&"_apply_policy")
	await bot.call(&"_start")
	var built: IslandLayout = bot.get(&"_built")
	built.terrain.shaded.clear()
	built.terrain.indoors.clear()
	for cell: Vector2i in built.terrain.cells:
		if [DataEnums.Terrain.SCRUB, DataEnums.Terrain.MANGROVE].has(built.terrain.cells[cell]):
			built.terrain.cells[cell] = DataEnums.Terrain.DUNE
	for boat: Creature in LaunchSight.boats_of(bot.session):
		boat.free()
	var at: Vector2 = bot.agents[0].body.global_position
	for agent: RunBot.Agent in bot.agents:
		agent.body.global_position = at
		for meter: DataEnums.Meter in [DataEnums.Meter.HUNGER, DataEnums.Meter.THIRST, DataEnums.Meter.ENERGY]:
			agent.body.meters.set_value(meter, 100.0)
	var spawner := bot.session.get_node(^"Creatures") as CreatureSpawner
	spawner.spawn_at(BOAT, bot.session.to_local(at))
	return bot


func _boat(bot: RunBot) -> Creature:
	return LaunchSight.boats_of(bot.session)[0]


# A dry cell two steps from the bot, by walking.
func _step_of(bot: RunBot, agent: RunBot.Agent) -> Vector2i:
	var built: IslandLayout = bot.get(&"_built")
	var here: Vector2i = CreatureNav.cell_of(agent.body.global_position)
	var at: Vector2 = bot.call(&"_nearest_cell", agent.body, func(cell: Vector2i) -> bool:
		return absi(cell.x - here.x) + absi(cell.y - here.y) == 2 and not TerrainQuery.is_water(built.terrain.terrain_at(cell)))
	return CreatureNav.cell_of(at)

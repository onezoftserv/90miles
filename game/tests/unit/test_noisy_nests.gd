extends GutTest
## noisy-nests "Que no se alboroten" on the host, with exactly 1 offline player in every test: the
## crab nest, the gull colony and the fisherman's dog are stirred in steps by running and noise
## near them, and a swarm calls creatures or raises a noise. The test beach is 6 columns of sand.

var rig: CreatureRig
var spawned: Array[Node2D] = []


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	spawned = []
	rig.world.spawner = _spawn


func _spawn(data: CreatureData, at: Vector2) -> Creature:
	var made := Creature.make(data)
	made.position = at
	rig.root.add_child(made)
	rig.creatures.append(made)
	spawned.append(made)
	return made


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# Moves `body` back and forth one cell as `move` for `seconds`, so it is moving every tick.
func _pace(body: PlayerBody, move: MovementStep.Move, seconds: float) -> void:
	body.movement_state = move
	var home: Vector2 = body.global_position
	for i: int in roundi(seconds / CreatureRig.STEP_S):
		body.global_position = home + Vector2(0.0, 4.0 if i % 2 == 0 else 0.0)
		rig.run(CreatureRig.STEP_S)
	body.global_position = home


func test_the_stir_rules_are_data_on_the_creatures() -> void:
	for id: StringName in [&"crab_nest", &"gull_colony", &"fisherman_dog"]:
		var rules: StirData = _data(id).stir
		assert_not_null(rules, "%s has stir rules" % id)
		assert_gt(rules.radius_tiles, 0.0)
		assert_gt(rules.run_gain_s, rules.walk_gain_s, "%s: running stirs more than walking" % id)
		assert_lt(rules.rustle_at, rules.alert_at)
		assert_gt(rules.calm_per_s, 0.0, "%s calms down" % id)
	assert_eq(_data(&"crab_nest").stir.swarm_creature_id, &"raid_crab")
	assert_eq(_data(&"gull_colony").stir.swarm_creature_id, &"seagull")
	assert_gt(_data(&"gull_colony").stir.swarm_noise_tiles, 0.0, "the colony's scream is a noise")
	assert_gt(_data(&"fisherman_dog").stir.swarm_noise_tiles, 0.0, "the dog's bark is a noise")
	assert_null(CreatureData.new().stir, "a new creature is stirred by nothing until its file says so")
	assert_eq(Stir.gain_of(_data(&"crab_nest").stir, MovementStep.Move.CROUCH), 0.0)
	assert_eq(Stir.gain_of(_data(&"crab_nest").stir, MovementStep.Move.CRAWL), 0.0)


func test_solo_running_beside_the_nest_stirs_it_in_steps_until_two_crabs_come_out() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	var seen: Array[int] = []
	body.movement_state = MovementStep.Move.RUN
	var home: Vector2 = body.global_position
	for i: int in 60:
		body.global_position = home + Vector2(0.0, 4.0 if i % 2 == 0 else 0.0)
		rig.run(CreatureRig.STEP_S)
		if seen.is_empty() or seen[-1] != nest.stir_level:
			seen.append(nest.stir_level)
		if nest.stir_level == Stir.Level.SWARM:
			break
	assert_eq(seen, [Stir.Level.CALM, Stir.Level.RUSTLE, Stir.Level.ALERT, Stir.Level.SWARM] as Array[int], "each step is shown before the next")
	assert_eq(nest.stir.swarms, 1)
	assert_eq(spawned.size(), 2, "two crabs come out")
	for node: Node2D in spawned:
		var crab := node as Creature
		assert_eq(crab.data.id, &"raid_crab")
		assert_true((crab.brain as NightRaid).released, "they are out at once")
		assert_eq((crab.brain as NightRaid).quarry, body, "at whoever stirred the nest")
		assert_eq(crab.nest, nest.position, "and the nest is their home")


func test_solo_crouching_past_the_nest_never_stirs_it_and_walking_past_only_rustles() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	rig.run(0.1)
	_pace(body, MovementStep.Move.CROUCH, 20.0)
	assert_eq(nest.stir.meter, 0.0, "a crouch is not felt")
	assert_eq(nest.stir_level, Stir.Level.CALM)
	# A walk straight past, 3 tiles out to 3 tiles out at 4 tiles/s.
	body.movement_state = MovementStep.Move.WALK
	for i: int in 16:
		body.global_position = CreatureRig.center(Vector2i(3, 10)) + Vector2(16.0, -48.0 + i * 6.4)
		rig.run(CreatureRig.STEP_S)
	assert_lt(nest.stir_level, Stir.Level.ALERT, "walking past does not alert it")
	assert_eq(spawned.size(), 0)


func test_solo_a_stirred_nest_calms_down_when_left_alone() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	rig.run(0.1)
	_pace(body, MovementStep.Move.RUN, 0.6)
	assert_eq(nest.stir_level, Stir.Level.RUSTLE)
	rig.run(6.0)
	assert_eq(nest.stir_level, Stir.Level.CALM, "standing still lets it settle")
	assert_eq(nest.stir.meter, 0.0)


func test_solo_the_swarm_ends_and_its_crabs_go_home_and_leave() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	rig.run(0.1)
	_pace(body, MovementStep.Move.RUN, 3.0)
	assert_eq(nest.stir_level, Stir.Level.SWARM)
	assert_eq(spawned.size(), 2)
	# The player gets into the water, out of the crabs' reach, and waits the swarm out.
	body.global_position = CreatureRig.center(Vector2i(7, 20))
	body.movement_state = MovementStep.Move.FLOAT
	rig.run(nest.data.stir.swarm_s + 12.0)
	assert_eq(nest.stir_level, Stir.Level.CALM, "the swarm is over")
	await wait_physics_frames(2)
	for node: Node2D in spawned:
		assert_false(is_instance_valid(node) and not node.is_queued_for_deletion(), "a called crab that got home is gone")
	assert_eq(nest.stir.called.size(), 0)


func test_solo_a_kicked_nest_is_past_stirring() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	rig.run(0.1)
	assert_true(nest.shoo(body), "the kick")
	_pace(body, MovementStep.Move.RUN, 4.0)
	assert_eq(nest.stir_level, Stir.Level.CALM)
	assert_eq(spawned.size(), 0)


func test_solo_the_colony_screams_and_the_scream_is_a_noise_the_patrol_can_answer() -> void:
	var events := WorldEvents.new()
	add_child_autofree(events)
	rig.world.events = events
	var colony := rig.creature(&"gull_colony", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	rig.run(0.1)
	_pace(body, MovementStep.Move.RUN, 2.0)
	assert_eq(colony.stir_level, Stir.Level.SWARM)
	assert_eq(events.noise_count, 1, "one scream")
	assert_eq(events.last_noise.source, Stir.SOURCE)
	assert_eq(events.last_noise.radius_tiles, colony.data.stir.swarm_noise_tiles)
	var patrol: PatrolData = _data(&"patrol_boat").patrol
	assert_gte(events.last_noise.radius_tiles, patrol.noise_alert_min_radius_tiles, "loud enough for the boat to answer")
	assert_eq(spawned.size(), 2, "two gulls go up")
	assert_eq((spawned[0] as Creature).data.id, &"seagull")
	_pace(body, MovementStep.Move.RUN, 14.0)
	assert_lte(spawned.size(), 4, "a second swarm only tops the gulls up")


func test_solo_the_fishermans_dog_barks_at_a_runner_and_at_a_noise_but_not_at_its_own_kind() -> void:
	var events := WorldEvents.new()
	add_child_autofree(events)
	rig.world.events = events
	var dog := rig.creature(&"fisherman_dog", Vector2i(3, 10))
	rig.player(Vector2i(3, 25))
	rig.run(0.1)
	events.make_noise(dog.position, 10.0, &"bark")
	rig.run(0.1)
	assert_eq(dog.stir_level, Stir.Level.CALM, "another dog's bark does not set it off")
	events.make_noise(dog.position + Vector2(32.0, 0.0), 6.0, &"horn")
	rig.run(0.1)
	assert_eq(dog.stir_level, Stir.Level.SWARM, "a horn beside it does")
	assert_eq(events.last_noise.source, Stir.SOURCE, "its bark went out on the bus")
	assert_eq(spawned.size(), 0, "it calls nothing")


func test_the_mood_draws_each_step_on_any_peer() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var mood := nest.get_node(^"Mood") as CreatureMood
	assert_not_null(mood)
	for step: int in [0, 1, 2, 3]:
		nest.stir_level = step
		mood.step(0.1)
		assert_eq(mood.level, step, "the synced step is what is drawn")
	var colony := rig.creature(&"gull_colony", Vector2i(2, 4))
	var look := colony.get_node(^"Mood") as CreatureMood
	look.step(0.1)
	assert_eq(look.shape, &"", "art-bestiario: the colony has frames, so the mood draws no shape under its marks")

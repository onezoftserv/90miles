extends GutTest
## sueno-acumulado "Sueño acumulado" on the host, with exactly 1 offline player in every test:
## laced bait in hand puts the crab nest, the fisherman's dog and the reef shark to sleep, shorter
## each time on the same creature; noise wakes them; nothing here is a hit.

const BAIT: StringName = &"carnada_dormida"

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# Puts `count` of `id` in `body`'s inventory and in their hand.
func _hold(body: PlayerBody, id: StringName, count: int = 1) -> void:
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


func _bait_counter(id: StringName) -> CreatureCounterData:
	return Feeding.counter_for(_data(id), GameState.content.get_entry(&"items", BAIT) as ItemData)


func test_the_bait_and_the_sleep_are_data() -> void:
	var bait := GameState.content.get_entry(&"items", BAIT) as ItemData
	assert_not_null(bait, "the laced bait is an item")
	assert_false(bait.tags.has(DataEnums.ItemTag.FOOD), "it is not food for the player (or for a gull)")
	var mushroom := GameState.content.get_entry(&"items", &"hongo_playa") as ItemData
	assert_eq(mushroom.uses[0].effects[1].ref_id, BAIT, "the beach mushroom, rubbed into a fish, makes it anywhere")
	assert_false(GameState.content.has_entry(&"recipes", BAIT), "and no bench does it slower (cada-cosa-sirve)")
	for id: StringName in [&"crab_nest", &"reef_shark", &"fisherman_dog"]:
		var counter := _bait_counter(id)
		assert_not_null(counter, "%s takes the bait" % id)
		assert_eq(counter.response, CreatureCounterData.Response.SLEEP)
		assert_gt(counter.duration_s, 0.0)
		assert_lt(_data(id).sleep_repeat_factor, 1.0, "%s sleeps shorter each time" % id)
		assert_gt(_data(id).sleep_min_s, 0.0)
		assert_not_null(_data(id).stir, "%s can be woken by noise" % id)
	assert_eq(CreatureData.new().sleep_repeat_factor, 1.0)
	# la-pelea: a hit wakes any sleeper (Creature.struck), with or without a counter; the reef shark's
	# only WEAPON_HIT counter is el-hocico's nose hit, which sends it away rather than waking it.
	assert_null(CreatureBrain.counter_for(_data(&"crab_nest"), CreatureCounterData.Trigger.WEAPON_HIT), "no counter on the nest")
	var nose := CreatureBrain.counter_for(_data(&"reef_shark"), CreatureCounterData.Trigger.WEAPON_HIT)
	assert_not_null(nose)
	assert_eq(nose.response, CreatureCounterData.Response.FLEE, "the shark's hit counter is el-hocico's flee")


func test_each_sleep_of_one_creature_is_shorter_down_to_the_floor() -> void:
	var data := _data(&"crab_nest")
	var base: float = _bait_counter(&"crab_nest").duration_s
	assert_eq(Creature.sleep_length(data, base, 0), base)
	assert_almost_eq(Creature.sleep_length(data, base, 1), base * data.sleep_repeat_factor, 0.001)
	assert_almost_eq(Creature.sleep_length(data, base, 2), base * data.sleep_repeat_factor * data.sleep_repeat_factor, 0.001)
	assert_eq(Creature.sleep_length(data, base, 50), data.sleep_min_s, "never under the floor")


func test_solo_bait_in_hand_puts_the_nest_to_sleep_and_the_second_sleep_is_shorter() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	_hold(body, BAIT, 2)
	rig.run(0.1)
	var handle := nest.interactable as CreatureHandle
	assert_eq(handle.prompt_id_for(body), Feeding.PROMPT_SLEEP, "the prompt names the bait, not the kick")
	assert_eq(handle.hold_time_for(body), 0.0, "handing it over is a press")
	assert_true(nest.shoo(body))
	assert_true(nest.asleep)
	assert_eq(body.inventory.count_id(BAIT), 1, "one bait is used up")
	assert_eq((nest.brain as Nest).state, Nest.State.QUIET, "the bait is not a kick")
	var first: float = nest.sleep_left_s
	assert_eq(first, _bait_counter(&"crab_nest").duration_s)
	assert_false(nest.shoo(body) and body.inventory.count_id(BAIT) == 0, "a sleeping nest takes no second bait")
	assert_eq(body.inventory.count_id(BAIT), 1)
	rig.run(first + 0.2)
	assert_false(nest.asleep, "it wakes when its time is up")
	assert_true(nest.shoo(body))
	assert_almost_eq(nest.sleep_left_s, first * nest.data.sleep_repeat_factor, 0.001, "the second sleep is shorter")
	assert_eq(nest.sleeps, 2)


func test_solo_a_sleeping_nest_is_not_stirred_by_a_walk_but_running_wakes_it() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	rig.run(0.1)
	nest.sleep_for(200.0)
	var home: Vector2 = body.global_position
	body.movement_state = MovementStep.Move.WALK
	for i: int in 20:
		body.global_position = home + Vector2(0.0, 4.0 if i % 2 == 0 else 0.0)
		rig.run(CreatureRig.STEP_S)
	assert_true(nest.asleep, "a short walk beside it lets it sleep")
	body.movement_state = MovementStep.Move.RUN
	for i: int in 30:
		body.global_position = home + Vector2(0.0, 4.0 if i % 2 == 0 else 0.0)
		rig.run(CreatureRig.STEP_S)
		if not nest.asleep:
			break
	assert_false(nest.asleep, "running beside it wakes it")
	assert_eq(nest.stir.swarms, 0, "woken, it has not swarmed yet")
	assert_lt(nest.stir_level, Stir.Level.SWARM)


func test_solo_a_noise_wakes_a_sleeper() -> void:
	var events := WorldEvents.new()
	add_child_autofree(events)
	rig.world.events = events
	var dog := rig.creature(&"fisherman_dog", Vector2i(3, 10))
	rig.player(Vector2i(3, 25))
	rig.run(0.1)
	dog.sleep_for(100.0)
	rig.run(1.0)
	assert_true(dog.asleep)
	assert_eq(dog.stir_level, Stir.Level.CALM)
	events.make_noise(dog.position + Vector2(16.0, 0.0), 6.0, &"horn")
	rig.run(0.1)
	assert_false(dog.asleep, "the horn wakes it")
	assert_eq(events.noise_count, 1, "and waking is not yet barking")


func test_solo_the_fishermans_dog_sleeps_on_plain_food_for_less_than_on_bait() -> void:
	var dog := rig.creature(&"fisherman_dog", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	body.movement_state = MovementStep.Move.CROUCH
	_hold(body, &"coco")
	rig.run(0.1)
	assert_true(dog.shoo(body), "a bite of food")
	assert_true(dog.asleep)
	assert_lt(dog.sleep_left_s, _bait_counter(&"fisherman_dog").duration_s)
	assert_eq(body.inventory.count_id(&"coco"), 0)


func test_solo_the_shark_takes_the_bait_from_a_swimmers_hand_and_sleeps_instead_of_striking() -> void:
	var shark := rig.shark(Vector2i(14, 10), 2.0)
	var body := rig.player(Vector2i(12, 10))
	body.movement_state = MovementStep.Move.FLOAT
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_hold(body, BAIT)
	var health: float = body.meters.health
	rig.run(0.2)
	assert_true(shark.asleep, "it took the bait as it came within reach")
	assert_eq(body.inventory.count_id(BAIT), 0)
	var at: Vector2 = shark.position
	rig.run(8.0)
	assert_eq(shark.position, at, "asleep, it does not move")
	assert_eq(body.meters.health, health, "and does not strike a bleeding swimmer")
	assert_eq(shark.stir_level, Stir.Level.CALM, "floating does not wake it")
	body.movement_state = MovementStep.Move.SWIM
	var home: Vector2 = body.global_position
	for i: int in 60:
		body.global_position = home + Vector2(0.0, 4.0 if i % 2 == 0 else 0.0)
		rig.run(CreatureRig.STEP_S)
		if not shark.asleep:
			break
	assert_false(shark.asleep, "swimming strokes beside it wake it")


func test_solo_a_sleeping_nest_holds_its_raid_back() -> void:
	var director := RaidDirector.new()
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	director.nest = nest
	director.state = RaidDirector.Stage.WAITING
	director.left_s = 1.0
	nest.sleep_for(50.0)
	director.step(5.0)
	assert_eq(director.state, RaidDirector.Stage.WAITING, "the wait does not run while the nest sleeps")
	assert_eq(director.left_s, 1.0)


func test_the_sleep_is_drawn_from_the_synced_flag() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var mood := nest.get_node(^"Mood") as CreatureMood
	nest.asleep = true
	mood.step(0.1)
	assert_true(mood.sleeping)
	nest.asleep = false
	mood.step(0.1)
	assert_false(mood.sleeping)

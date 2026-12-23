extends GutTest
## perro-flaco "El perro flaco" on the host, with exactly 1 offline player in every test: the stray
## follows whoever feeds it, barks before a threat arrives, is a noise the patrol can answer when it
## barks, and goes back to being a stray when the food runs out.

var rig: CreatureRig
var events: WorldEvents


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	events = WorldEvents.new()
	add_child_autofree(events)
	rig.world.events = events


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


func _hold(body: PlayerBody, id: StringName, count: int = 1) -> void:
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


# A fed dog beside its owner.
func _fed(dog_cell: Vector2i, owner_cell: Vector2i) -> Array:
	var dog := rig.creature(&"stray_dog", dog_cell)
	var body := rig.player(owner_cell)
	_hold(body, &"coco")
	rig.run(0.1)
	assert_true(dog.shoo(body), "fed")
	return [dog, body]


func test_the_dog_is_data() -> void:
	var data := _data(&"stray_dog")
	assert_eq(data.behavior, CreatureData.Behavior.STRAY_FOLLOW)
	assert_eq(data.damage, 0.0, "it never hurts anybody")
	var food := GameState.content.get_entry(&"items", &"coco") as ItemData
	var counter := Feeding.counter_for(data, food)
	assert_not_null(counter, "any food feeds it")
	assert_gt(counter.duration_s, 0.0, "a meal lasts a while")
	assert_gt(data.retreat_time_s, 0.0, "and it is hungry for a while before it leaves")
	assert_gt(data.hearing_radius_tiles, 0.0, "it hears a threat before the wildlife goes")
	var patrol: PatrolData = _data(&"patrol_boat").patrol
	assert_gte(data.emitted_noise_radius_tiles, patrol.noise_alert_min_radius_tiles, "its bark is loud enough for the boat to answer")
	assert_null(Feeding.counter_for(data, GameState.content.get_entry(&"items", &"rope") as ItemData), "rope is not food")


func test_solo_an_unfed_stray_keeps_to_its_spot_and_does_not_bark() -> void:
	var dog := rig.creature(&"stray_dog", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 12))
	rig.creature(&"raid_crab", Vector2i(3, 14))
	rig.run(6.0)
	assert_eq(dog.state_name(), &"WANDER")
	assert_lte(dog.position.distance_to(CreatureRig.center(Vector2i(3, 10))), 5.0 * 16.0, "it stays round where it was found")
	assert_eq(events.noise_count, 0)
	assert_eq((dog.interactable as CreatureHandle).usable_by(body), false, "with nothing to give there is nothing to do with it")


func test_solo_fed_it_follows_its_owner_on_land_and_waits_at_the_water() -> void:
	var pair: Array = _fed(Vector2i(3, 10), Vector2i(3, 11))
	var dog: Creature = pair[0]
	var body: PlayerBody = pair[1]
	assert_eq(body.inventory.count_id(&"coco"), 0, "the food is eaten")
	assert_eq((dog.brain as StrayFollow).owner, body)
	body.global_position = CreatureRig.center(Vector2i(2, 24))
	rig.run(5.0)
	assert_eq(dog.state_name(), &"FOLLOW")
	assert_lte(dog.position.distance_to(body.global_position), (dog.data.attack_range_tiles + 0.5) * 16.0, "it caught up")
	body.global_position = CreatureRig.center(Vector2i(10, 24))
	body.movement_state = MovementStep.Move.SWIM
	rig.run(4.0)
	assert_false(TerrainQuery.is_water(rig.terrain.terrain_at(dog.cell())), "it does not swim after them")


func test_solo_it_barks_at_a_threat_before_the_wildlife_would_scatter_and_faces_it() -> void:
	var pair: Array = _fed(Vector2i(3, 5), Vector2i(3, 6))
	var dog: Creature = pair[0]
	var crab_data := _data(&"raid_crab")
	var early_tiles: float = crab_data.scare_radius_tiles + dog.data.hearing_radius_tiles
	# A raider gathering (not released) outside the wildlife's radius and inside the dog's.
	var gap: int = int(crab_data.scare_radius_tiles) + 2
	assert_lt(float(gap), early_tiles)
	rig.creature(&"raid_crab", Vector2i(3, 5 + gap))
	rig.run(0.2)
	var brain := dog.brain as StrayFollow
	assert_eq(brain.barks, 1, "it barks while the threat is still beyond the wildlife's radius")
	assert_eq(dog.voice_serial, 1, "every peer hears of it")
	assert_eq(dog.state_name(), &"BARK")
	assert_gt(dog.facing.y, 0.9, "it faces where the threat comes from")
	assert_eq(events.noise_count, 1, "the bark is a noise on the bus")
	assert_eq(events.last_noise.source, StrayFollow.SOURCE)
	assert_eq(events.last_noise.radius_tiles, dog.data.emitted_noise_radius_tiles)
	rig.run(dog.data.attack_cooldown_s - 1.0)
	assert_eq(brain.barks, 1, "the barks are spaced")
	rig.run(2.0)
	assert_eq(brain.barks, 2, "and go on while the threat stays near")


func test_solo_a_bark_reaches_a_patrol_boat_that_is_near_and_not_one_that_is_far() -> void:
	var data := _data(&"stray_dog")
	var patrol: PatrolData = _data(&"patrol_boat").patrol
	var rules := PatrolTriggers.new()
	rules.use_numbers_of(patrol)
	var dog_at := Vector2(3.0, 5.0)
	assert_true(rules.noise_heard(dog_at + Vector2(data.emitted_noise_radius_tiles - 1.0, 0.0), dog_at, data.emitted_noise_radius_tiles, true), "it gives its owner away to a boat inside the bark's radius")
	assert_false(rules.noise_heard(dog_at + Vector2(data.emitted_noise_radius_tiles + 1.0, 0.0), dog_at, data.emitted_noise_radius_tiles, true))
	var boat_early: float = _data(&"patrol_boat").scare_radius_tiles + data.hearing_radius_tiles
	assert_gt(boat_early, data.emitted_noise_radius_tiles, "the first bark at a boat comes from farther than the boat can hear it")


func test_solo_it_does_not_bark_at_a_shark_while_its_owner_is_ashore() -> void:
	var pair: Array = _fed(Vector2i(4, 10), Vector2i(4, 11))
	var dog: Creature = pair[0]
	rig.shark(Vector2i(12, 10))
	rig.run(3.0)
	assert_eq((dog.brain as StrayFollow).barks, 0)
	assert_eq(events.noise_count, 0)


func test_solo_it_does_not_bark_at_a_sleeping_threat() -> void:
	var pair: Array = _fed(Vector2i(3, 5), Vector2i(3, 6))
	var dog: Creature = pair[0]
	var crab := rig.creature(&"raid_crab", Vector2i(3, 10))
	crab.asleep = true
	crab.sleep_left_s = 100.0
	rig.run(1.0)
	assert_eq((dog.brain as StrayFollow).barks, 0)


func test_solo_unfed_it_goes_hungry_then_leaves_and_can_be_fed_again() -> void:
	var pair: Array = _fed(Vector2i(3, 10), Vector2i(3, 11))
	var dog: Creature = pair[0]
	var body: PlayerBody = pair[1]
	var brain := dog.brain as StrayFollow
	var meal: float = Feeding.counter_for(dog.data, GameState.content.get_entry(&"items", &"coco") as ItemData).duration_s
	rig.run(meal + 1.0)
	assert_eq(dog.state_name(), &"HUNGRY", "the meal is over")
	assert_true(brain.following(), "hungry, it still follows")
	var mood := dog.get_node(^"Mood") as CreatureMood
	dog.state_id = brain.state
	mood.step(0.1)
	assert_true(mood.hungry, "and it shows")
	_hold(body, &"coco")
	assert_true(dog.shoo(body), "fed in time")
	assert_eq(dog.state_name(), &"FOLLOW")
	rig.run(meal + dog.data.retreat_time_s + 1.0)
	assert_false(brain.following(), "nobody fed it: it left")
	body.global_position = CreatureRig.center(Vector2i(2, 25))
	rig.run(8.0)
	assert_eq(dog.state_name(), &"WANDER", "a stray again, back at its spot")
	assert_lte(dog.position.distance_to(CreatureRig.center(Vector2i(3, 10))), 5.0 * 16.0)
	_hold(body, &"coco")
	body.global_position = dog.position + Vector2(8.0, 0.0)
	assert_true(dog.shoo(body), "and it can be fed again")
	assert_true(brain.following())


func test_solo_the_prompt_offers_feeding_only_with_food_in_hand() -> void:
	var dog := rig.creature(&"stray_dog", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	var handle := dog.interactable as CreatureHandle
	rig.run(0.1)
	assert_false(handle.usable_by(body))
	_hold(body, &"rope")
	assert_false(handle.usable_by(body), "rope is not food")
	body.inventory.remove_id(&"rope", 1)
	_hold(body, &"coco")
	assert_true(handle.usable_by(body))
	assert_eq(handle.prompt_id_for(body), Feeding.PROMPT_FEED)
	assert_eq(HudText.load_default().prompt_verb(Feeding.PROMPT_FEED, "es"), "Darle comida a")
	assert_true(dog.interactable.enabled)


func test_the_bark_is_drawn_on_any_peer_from_the_synced_count() -> void:
	var dog := rig.creature(&"stray_dog", Vector2i(3, 10))
	var mood := dog.get_node(^"Mood") as CreatureMood
	mood.step(0.1)
	assert_eq(mood.shape, &"", "art-bestiario: the dog is drawn from its frames, the bark over them")
	assert_eq(mood.barks_shown, 0)
	dog.voice_serial = 1
	mood.step(0.1)
	assert_eq(mood.barks_shown, 1)
	assert_gt(mood.bark_left_s, 0.0)
	mood.step(CreatureMood.BARK_S)
	assert_eq(mood.bark_left_s, 0.0)
	# lo-chiquito: the word whole on its plate, about the dog's middle and over its head.
	var plate: Rect2 = CreatureMood.bark_plate(CreatureMood.BARK_TEXT)
	assert_gte(plate.size.x, HudStyle.text_px(CreatureMood.BARK_TEXT) + 4.0)
	assert_almost_eq(plate.get_center().x, 0.0, 1.0)
	assert_lte(plate.end.y, CreatureMood.HEAD_Y - 6.0)


func test_posts_are_rolled_per_island_from_the_run_seed_and_never_on_the_first_island() -> void:
	var table := CreaturePostTable.standard()
	assert_gt(table.rules.size(), 0)
	var layout := GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData
	var built := IslandLayout.build(layout)
	var seen: Dictionary[StringName, int] = {}
	for run_seed: int in 40:
		assert_eq(CreaturePosts.pick(built, table, 1, CreaturePosts.stream(run_seed, layout.id)).size(), 0, "nothing stands at a post on the first island")
		var first: Array[Dictionary] = CreaturePosts.pick(built, table, 3, CreaturePosts.stream(run_seed, layout.id))
		var again: Array[Dictionary] = CreaturePosts.pick(built, table, 3, CreaturePosts.stream(run_seed, layout.id))
		assert_eq(first, again, "one run rolls the same posts")
		for post: Dictionary in first:
			seen[post["id"]] = seen.get(post["id"], 0) + 1
			var cell: Vector2i = post["cell"]
			assert_false(TerrainQuery.is_water(built.terrain.terrain_at(cell)), "a post is on land")
	for id: StringName in [&"gull_colony", &"fisherman_dog", &"stray_dog"]:
		assert_between(seen.get(id, 0), 1, 39, "%s is on some islands and not on all" % id)

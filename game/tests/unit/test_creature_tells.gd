extends GutTest
## creature-tells "Se cansan y se van" and "Drawn windups" on the host, with exactly 1 offline
## player in every test: the test beach is 6 columns of sand, 2 of shallows, then deep water.

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.NIGHT


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


func _raider(cell: Vector2i) -> Creature:
	var crab := rig.creature(&"raid_crab", cell)
	(crab.brain as NightRaid).release()
	return crab


func _swimmer(cell: Vector2i, bleeding: bool) -> PlayerBody:
	var body := rig.player(cell)
	body.meters.set_status(DataEnums.Status.BLEEDING, bleeding)
	return body


func _in_water(crab: Creature) -> bool:
	return TerrainQuery.is_water(rig.terrain.terrain_at(crab.cell()))


func test_the_tells_are_data_on_every_creature_that_hits() -> void:
	for id: StringName in [&"land_crab", &"raid_crab", &"reef_shark"]:
		var data := _data(id)
		assert_gt(data.damage, 0.0, "%s hits" % id)
		assert_gt(data.windup_s, 0.0, "%s has a windup to draw" % id)
		assert_gt(data.leash_tiles, 0.0, "%s has a leash" % id)
		assert_gt(data.give_up_s, 0.0, "%s shows that it gives up" % id)
	for id: StringName in [&"land_crab", &"raid_crab"]:
		assert_gt(_data(id).pack_call_tiles, 0.0, "%s calls its pack" % id)
		assert_gt(_data(id).pack_call_max, 0)
	assert_eq(CreatureData.new().leash_tiles, 0.0, "a new creature has no leash until its file says so")
	assert_eq(CreatureData.new().pack_call_tiles, 0.0)


func test_solo_a_pinched_player_who_runs_is_chased_to_the_leash_and_given_up() -> void:
	var body := rig.player(Vector2i(4, 5))
	var crab := rig.creature(&"land_crab", Vector2i(4, 4))
	var origin: Vector2 = crab.position
	rig.run(1.1)
	assert_eq(body.meters.health, 95.0, "the pinch that starts the fight")
	body.global_position = CreatureRig.center(Vector2i(4, 28))
	var farthest: float = 0.0
	for step: int in 40:
		rig.run(CreatureRig.STEP_S)
		farthest = maxf(farthest, crab.position.distance_to(origin))
	var leash_px: float = crab.data.leash_tiles * 16.0
	assert_true(crab.brain.history.has(&"CHASE"), "it went after them")
	assert_true(crab.brain.history.has(&"GIVE_UP"), "it showed that it gave up")
	assert_true(crab.brain.history.has(&"HOME"), "then it walked home")
	assert_lte(farthest, leash_px + 16.0, "never much past the leash")
	assert_gt(farthest, leash_px - 16.0, "it ran its leash out")
	assert_eq(body.meters.health, 95.0, "nobody was caught")
	rig.run(8.0)
	assert_lt(crab.position.distance_to(origin), 6.0 * 16.0, "home, near where the chase began")
	assert_null(crab.brain.chase_target)


func test_solo_the_give_up_tell_lasts_its_seconds_standing_still() -> void:
	var body := rig.player(Vector2i(4, 5))
	var crab := rig.creature(&"land_crab", Vector2i(4, 4))
	rig.run(1.1)
	body.global_position = CreatureRig.center(Vector2i(4, 28))
	for step: int in 100:
		rig.run(CreatureRig.STEP_S)
		if crab.state_name() == &"GIVE_UP":
			break
	assert_eq(crab.state_name(), &"GIVE_UP")
	var stood: Vector2 = crab.position
	rig.run(crab.data.give_up_s - 0.2)
	assert_eq(crab.state_name(), &"GIVE_UP")
	assert_eq(crab.position, stood, "it stands still while it tells")
	rig.run(0.4)
	assert_eq(crab.state_name(), &"HOME")


func test_solo_stepping_into_the_water_ends_a_land_crabs_chase() -> void:
	var body := rig.player(Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	rig.run(1.1)
	assert_eq(body.meters.health, 95.0)
	body.global_position = CreatureRig.center(Vector2i(6, 15))
	for step: int in 60:
		rig.run(CreatureRig.STEP_S)
		assert_false(_in_water(crab), "a crab never enters the water")
	assert_true(crab.brain.history.has(&"GIVE_UP"))
	assert_false(crab.brain.history.has(&"CHASE"), "the water was reached before it took a step after them")
	assert_eq(body.meters.health, 95.0)


func test_solo_a_crab_whose_file_has_no_leash_never_chases() -> void:
	var data := _data(&"land_crab").duplicate() as CreatureData
	data.leash_tiles = 0.0
	var body := rig.player(Vector2i(4, 5))
	var crab := rig.creature(&"land_crab", Vector2i(4, 4), data)
	rig.run(1.1)
	body.global_position = CreatureRig.center(Vector2i(4, 28))
	rig.run(5.0)
	assert_false(crab.brain.history.has(&"CHASE"))
	assert_false(crab.brain.history.has(&"GIVE_UP"))


func test_solo_a_pinch_calls_the_pack_within_its_radius_and_no_more_than_its_number() -> void:
	# Crabs that stand still, so who is nearest is not left to their wandering.
	var still := _data(&"land_crab").duplicate() as CreatureData
	still.speed_tiles_s = 0.0
	var body := rig.player(Vector2i(3, 15))
	var first := rig.creature(&"land_crab", Vector2i(3, 14), still)
	var near: Array[Creature] = [rig.creature(&"land_crab", Vector2i(1, 12), still), rig.creature(&"land_crab", Vector2i(4, 11), still), rig.creature(&"land_crab", Vector2i(1, 11), still)]
	var far := rig.creature(&"land_crab", Vector2i(3, 2), still)
	rig.run(1.1)
	body.global_position = CreatureRig.center(Vector2i(3, 19))
	rig.run(0.3)
	assert_not_null(first.brain.chase_target, "the pinched one chases")
	var joined: int = 0
	for crab: Creature in near:
		joined += 1 if crab.brain.chase_target == body else 0
	assert_eq(first.data.pack_call_max, 2)
	assert_eq(joined, 2, "the two nearest of the three in reach")
	assert_null(near[2].brain.chase_target, "the third in reach, the farthest, was not called")
	assert_null(far.brain.chase_target, "out of the call's reach")


func test_solo_a_crabs_windup_fills_before_each_pinch_and_empties_after() -> void:
	var body := rig.player(Vector2i(4, 15))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	assert_eq(crab.data.attack_cooldown_s, 1.0)
	assert_eq(crab.data.windup_s, 0.6)
	rig.run(0.3)
	assert_eq(crab.windup, 0.0, "not yet in the last 0.6 s")
	rig.run(0.4)
	assert_almost_eq(crab.windup, 0.5, 0.01, "0.7 s in: halfway up")
	rig.run(0.2)
	assert_gt(crab.windup, 0.8)
	assert_eq(body.meters.health, 100.0, "the tell comes before the hit")
	rig.run(0.2)
	assert_eq(body.meters.health, 95.0)
	assert_lt(crab.windup, 0.2, "emptied by the bite")


func test_solo_a_raider_gives_up_at_the_water_goes_home_rests_and_comes_back() -> void:
	var body := rig.player(Vector2i(3, 12))
	body.inventory.add(&"coco", 2)
	var crab := _raider(Vector2i(3, 5))
	rig.run(0.5)
	assert_eq(crab.brain.chase_target, body, "in sight: the march is a chase")
	body.global_position = CreatureRig.center(Vector2i(6, 12))
	rig.run(0.2)
	assert_eq(crab.state_name(), &"GIVE_UP")
	rig.run(crab.data.give_up_s + 0.2)
	assert_eq(crab.state_name(), &"RETREAT")
	for step: int in 100:
		rig.run(CreatureRig.STEP_S)
		if crab.brain.give_up_phase == CreatureBrain.GiveUp.REST:
			break
	assert_lt(crab.position.distance_to(crab.nest), 16.0, "back at the nest")
	assert_false((crab.brain as NightRaid).gone, "the raid is not over for it")
	assert_eq(body.meters.health, 100.0)
	body.global_position = CreatureRig.center(Vector2i(3, 12))
	rig.run(crab.data.give_up_rest_s - 0.5)
	assert_eq(crab.state_name(), &"RETREAT", "it rests at home though its player is back on the sand")
	rig.run(1.0)
	assert_eq(crab.state_name(), &"MARCH", "rested, and out again")
	assert_false(_in_water(crab))


func test_solo_a_raider_drawn_past_its_leash_gives_up() -> void:
	var body := rig.player(Vector2i(3, 8))
	body.inventory.add(&"coco", 2)
	var crab := _raider(Vector2i(3, 1))
	var origin: Vector2 = crab.position
	var farthest: float = 0.0
	# The player keeps 3 tiles ahead of it down the beach: never bitten, never out of sight.
	for step: int in 120:
		rig.run(CreatureRig.STEP_S)
		body.global_position = Vector2(crab.position.x, minf(crab.position.y + 3.0 * 16.0, 29.5 * 16.0))
		farthest = maxf(farthest, crab.position.distance_to(origin))
	assert_true(crab.brain.history.has(&"GIVE_UP"))
	assert_lte(farthest, crab.data.leash_tiles * 16.0 + 16.0)
	assert_eq(body.meters.health, 100.0)


func test_solo_raiders_in_reach_of_the_call_turn_on_the_callers_player() -> void:
	var body := rig.player(Vector2i(3, 10))
	var first := _raider(Vector2i(3, 6))
	var mate := _raider(Vector2i(1, 4))
	rig.run(0.2)
	assert_eq(first.brain.chase_target, body)
	assert_eq((mate.brain as NightRaid).quarry, body, "called to the same player")


func test_solo_a_shark_gives_a_swimmer_up_at_the_shore_with_a_tell() -> void:
	var body := _swimmer(Vector2i(16, 15), false)
	var shark := rig.shark(Vector2i(20, 15))
	rig.run(3.0)
	assert_eq(shark.state_name(), &"CIRCLE")
	body.global_position = CreatureRig.center(Vector2i(4, 15))
	rig.run(0.2)
	assert_eq(shark.state_name(), &"GIVE_UP")
	rig.run(shark.data.give_up_s + 0.3)
	assert_eq(shark.state_name(), &"PATROL")
	assert_eq(body.meters.health, 100.0)


func test_solo_a_sharks_fin_rises_only_before_a_strike_that_will_land() -> void:
	var clean := _swimmer(Vector2i(16, 8), false)
	var calm := rig.shark(Vector2i(19, 8), 4.0)
	var highest: float = 0.0
	for step: int in 60:
		rig.run(CreatureRig.STEP_S)
		highest = maxf(highest, calm.windup)
	assert_eq(highest, 0.0, "no tell for a swimmer it will leave alone")
	assert_eq(clean.meters.health, 100.0)
	calm.queue_free()
	rig.creatures.erase(calm)
	clean.global_position = CreatureRig.center(Vector2i(2, 2))
	var hurt := _swimmer(Vector2i(16, 22), true)
	var shark := rig.shark(Vector2i(19, 22), 4.0)
	var seen: Array[float] = []
	var struck_at: int = -1
	for step: int in 60:
		rig.run(CreatureRig.STEP_S)
		seen.append(shark.windup)
		if struck_at < 0 and hurt.meters.health < 100.0:
			struck_at = step
	assert_gt(struck_at, 10, "it struck")
	assert_gt(seen[struck_at - 1], 0.7, "the fin was up just before the strike")
	assert_eq(seen[struck_at - 13], 0.0, "and not yet up more than its windup before")
	assert_eq(seen[struck_at], 0.0, "down again with the strike")


func test_windup_is_one_of_the_properties_a_creature_syncs() -> void:
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	crab.attach_sync()
	var sync := crab.get_node(NodePath(Creature.SYNC_NAME)) as MultiplayerSynchronizer
	assert_true(sync.replication_config.has_property(NodePath(".:windup")))
	assert_true(sync.replication_config.has_property(NodePath(".:state_id")), "the give-up tell is drawn from the state")

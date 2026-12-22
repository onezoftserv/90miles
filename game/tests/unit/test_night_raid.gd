extends GutTest
## island-threats "Raid crab" and "Raid counters", with exactly 1 player in every test: one raider on
## the test beach (6 columns of beach, 2 of shallows, then deep water).

const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const ID: StringName = &"raid_crab"

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.NIGHT


func _raider(cell: Vector2i, released: bool = true) -> Creature:
	var crab := rig.creature(ID, cell)
	if released:
		(crab.brain as NightRaid).release()
	return crab


func _raft(cell: Vector2i) -> Raft:
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.position = CreatureRig.center(cell)
	add_child_autofree(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	return raft


func _in_water(crab: Creature) -> bool:
	return TerrainQuery.is_water(rig.terrain.terrain_at(crab.cell()))


func test_the_raider_is_slower_than_a_walking_player_and_bites_for_3() -> void:
	var data := GameState.content.get_entry(&"creatures", ID) as CreatureData
	assert_eq(data.behavior, CreatureData.Behavior.NIGHT_RAID)
	assert_lt(data.speed_tiles_s, 4.0, "a player walks 4 tiles a second")
	assert_eq(data.damage, 3.0)
	assert_true(data.spawn_rules.is_empty(), "only the raid brings it out")


func test_a_gathered_raider_stands_at_the_nest_and_bites_nobody() -> void:
	var body := rig.player(Vector2i(3, 15))
	body.inventory.add(&"coco", 2)
	var crab := _raider(Vector2i(3, 14), false)
	var start := crab.position
	rig.run(30.0)
	assert_eq(crab.state_name(), &"GATHER")
	assert_eq(crab.position, start)
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)


func test_solo_a_released_raider_bites_once_takes_one_food_and_carries_it_home() -> void:
	var body := rig.player(Vector2i(3, 20))
	body.inventory.add(&"coco", 2)
	var crab := _raider(Vector2i(3, 5))
	rig.run(4.0)
	assert_eq(crab.state_name(), &"MARCH")
	assert_eq(body.meters.health, 100.0, "no bite before it arrives")
	rig.run(26.0)
	assert_eq(body.meters.health, 97.0, "one bite, after the windup")
	assert_eq(body.inventory.count_id(&"coco"), 1)
	assert_eq(crab.carried.get(&"coco", 0), 1)
	assert_true((crab.brain as NightRaid).gone, "home with it")
	assert_true(crab.brain.history.has(&"PINCH"))
	assert_eq(crab.state_name(), &"STEAL")


func test_solo_a_player_with_no_food_is_bitten_twice_and_then_left_alone() -> void:
	var body := rig.player(Vector2i(3, 12))
	var crab := _raider(Vector2i(3, 8))
	rig.run(60.0)
	assert_eq(body.meters.health, 94.0, "bites_per_raider is 2")
	assert_true((crab.brain as NightRaid).gone)
	assert_eq(crab.state_name(), &"RETREAT")


func test_solo_standing_in_the_shallows_keeps_the_player_unbitten_and_fed() -> void:
	var body := rig.player(Vector2i(6, 15))
	body.inventory.add(&"coco", 2)
	var crab := _raider(Vector2i(2, 15))
	for step: int in 600:
		rig.run(CreatureRig.STEP_S)
		assert_false(_in_water(crab), "a raider never enters the water")
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)
	assert_eq(crab.state_name(), &"HOLD")
	assert_lte(crab.position.distance_to(body.global_position), 2.5 * 16.0, "it waits on the shore")


func test_solo_a_lit_fire_keeps_the_player_unbitten() -> void:
	var lit := rig.fire(Vector2i(3, 20))
	var body := rig.player(Vector2i(3, 18))
	body.inventory.add(&"coco", 2)
	var crab := _raider(Vector2i(3, 5))
	for step: int in 600:
		rig.run(CreatureRig.STEP_S)
		assert_gte(crab.position.distance_to(lit.position), 5.0 * 16.0 - 0.5, "outside the light")
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)


func test_solo_a_raider_caught_in_new_light_leaves_it_without_biting() -> void:
	var body := rig.player(Vector2i(3, 15))
	var crab := _raider(Vector2i(3, 14))
	rig.fire(Vector2i(3, 16))
	rig.run(3.0)
	assert_eq(body.meters.health, 100.0)
	assert_gte(crab.position.distance_to(CreatureRig.center(Vector2i(3, 16))), 5.0 * 16.0 - 0.5)


func test_solo_standing_on_the_beached_raft_keeps_the_player_unbitten() -> void:
	var raft := _raft(Vector2i(4, 15))
	var body := rig.player(Vector2i(4, 15))
	body.inventory.add(&"coco", 2)
	var crab := _raider(Vector2i(1, 4))
	var reach: float = rig.world.threat.raft_safe_tiles * 16.0
	for step: int in 600:
		rig.run(CreatureRig.STEP_S)
		assert_gt(crab.position.distance_to(raft.position), reach, "never onto the raft")
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)


func test_solo_a_player_who_walks_away_is_never_bitten() -> void:
	var body := rig.player(Vector2i(3, 6))
	body.inventory.add(&"coco", 2)
	_raider(Vector2i(3, 3))
	# 4 tiles a second down the beach for 5 s.
	for step: int in 50:
		body.global_position += Vector2(0.0, 4.0 * 16.0 * CreatureRig.STEP_S)
		rig.run(CreatureRig.STEP_S)
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)


func test_solo_food_carried_draws_a_far_raider_and_food_eaten_does_not() -> void:
	var fed := rig.player(Vector2i(3, 27))
	var crab := _raider(Vector2i(3, 2))
	rig.run(40.0)
	assert_eq(fed.meters.health, 100.0, "nothing carried, 25 tiles away: it does not come")
	assert_gt(crab.position.distance_to(fed.global_position), 8.0 * 16.0)
	assert_eq(crab.state_name(), &"HOLD")
	fed.inventory.add(&"coco", 1)
	rig.run(40.0)
	assert_eq(fed.meters.health, 97.0, "with a coconut on them it does")
	assert_eq(fed.inventory.count_id(&"coco"), 0)


func test_solo_a_raider_takes_food_from_the_ground_but_not_from_a_fires_light() -> void:
	var safe := rig.pickup(&"coco", 2, Vector2i(2, 26))
	rig.fire(Vector2i(2, 25))
	var loose := rig.pickup(&"coco", 2, Vector2i(2, 10))
	var crab := _raider(Vector2i(2, 4))
	rig.run(30.0)
	assert_eq(loose.count, 1)
	assert_eq(safe.count, 2)
	assert_eq(crab.carried.get(&"coco", 0), 1)
	assert_true((crab.brain as NightRaid).gone)


func test_a_raider_called_home_goes_back_to_its_nest() -> void:
	var body := rig.player(Vector2i(3, 28))
	body.inventory.add(&"coco", 1)
	var crab := _raider(Vector2i(3, 2))
	rig.run(3.0)
	(crab.brain as NightRaid).call_home()
	rig.run(10.0)
	assert_eq(crab.state_name(), &"RETREAT")
	assert_true((crab.brain as NightRaid).gone)
	assert_eq(body.meters.health, 100.0)


## rodear-la-balsa: the straight way home crosses the raft; it used to stand there until the raft left.
func test_solo_a_raider_goes_round_a_beached_raft_out_and_home() -> void:
	_raft(Vector2i(3, 12))
	var body := rig.player(Vector2i(3, 22))
	body.inventory.add(&"coco", 1)
	var crab := _raider(Vector2i(3, 4))
	rig.run(40.0)
	assert_eq(body.meters.health, 97.0, "it came round and bit")
	assert_true((crab.brain as NightRaid).gone, "and went home round it")
	assert_lt(crab.position.distance_to(crab.nest), 16.0, "to the nest itself")


## rodear-la-balsa: a fire that shuts the whole beach leaves no way home.
func test_solo_a_raider_with_no_way_home_digs_in() -> void:
	var body := rig.player(Vector2i(3, 28))
	body.inventory.add(&"coco", 1)
	var crab := _raider(Vector2i(3, 2))
	rig.run(7.0)
	rig.fire(Vector2i(3, 8))
	(crab.brain as NightRaid).call_home()
	rig.run(3.0)
	assert_false((crab.brain as NightRaid).gone, "not at once")
	rig.run(25.0)
	assert_true((crab.brain as NightRaid).gone)
	assert_gt(crab.position.y, CreatureRig.center(Vector2i(3, 8)).y, "it never crossed the light")


func test_a_raider_without_the_hosts_world_does_nothing() -> void:
	var body := rig.player(Vector2i(3, 6))
	body.inventory.add(&"coco", 1)
	var crab := _raider(Vector2i(3, 5))
	crab.world = null
	var start := crab.position
	rig.run(30.0)
	assert_eq(crab.position, start)
	assert_eq(body.meters.health, 100.0)


# tuning-pass-1 (2026-12-10): a raider never goes for a player a squad holds or took.
func test_solo_a_captive_is_never_bitten_or_robbed_by_a_raider() -> void:
	var body := rig.player(Vector2i(3, 12))
	body.inventory.add(&"coco", 2)
	body.set_captive(true)
	var crab := _raider(Vector2i(3, 8))
	rig.run(60.0)
	assert_eq(body.meters.health, 100.0, "the squad's captive is nobody's quarry")
	assert_eq(body.inventory.count_id(&"coco"), 2)
	assert_false(crab.brain.history.has(&"PINCH"))
	assert_eq(rig.world.prey().size(), 0)
	assert_eq(rig.world.players().size(), 1, "the patrol and the gulls still count them")


func test_a_raider_dealt_to_a_captive_goes_for_the_free_teammate() -> void:
	var held := rig.player(Vector2i(3, 12))
	held.set_captive(true)
	var free := rig.player(Vector2i(2, 16))
	var crab := _raider(Vector2i(3, 8))
	(crab.brain as NightRaid).quarry = held
	rig.run(60.0)
	assert_eq(held.meters.health, 100.0)
	assert_eq(free.meters.health, 94.0, "bites_per_raider is 2")

extends GutTest
## el-viejo (creatures-ai "The old crocodile guards its nest"), with exactly 1 player, offline: El
## Viejo lies sunk by its nest and lunges at whoever comes within reach after a tell; stepping back
## dodges it; six hits while it is up drive it off; it leaves to hunt at dusk and comes back; five
## cooked crabs put it to sleep for the night; the spawner places it beside the skiff POI of the
## mangrove chain only. The same numbers hold for any party size.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	# A brackish channel round the nest.
	rig.terrain.fill_rect(Rect2i(0, 0, 40, 30), DataEnums.Terrain.BRACKISH)
	rig.terrain.fill_rect(Rect2i(0, 12, 40, 1), DataEnums.Terrain.BEACH)
	data = GameState.content.get_entry(&"creatures", &"el_viejo") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _viejo(cell: Vector2i = Vector2i(10, 10)) -> Creature:
	return rig.creature(&"el_viejo", cell)


func _state(creature: Creature) -> StringName:
	return creature.brain.state_name()


func _brain(creature: Creature) -> NestGuard:
	return creature.brain as NestGuard


# Puts `id` in hand, adding `count` first (a stack may split: each call finds one again).
func _hold(body: PlayerBody, id: StringName, count: int = 1) -> void:
	if count > 0:
		body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return


func test_the_numbers_are_data() -> void:
	assert_not_null(data)
	assert_eq(data.behavior, CreatureData.Behavior.NEST_GUARD)
	assert_eq(data.boss_kind, CreatureData.BossKind.CREATURE, "a boss with a bar")
	assert_eq(data.damage, 80.0, "BESTIARY: 80 damage")
	assert_gt(data.windup_s, 0.0, "a tell before the lunge")
	assert_eq(data.max_per_run, 1)
	var rule: CreatureSpawnRuleData = data.spawn_rules[0]
	assert_true(rule.chain_ids.has(&"mangrove_maze"), "on the mangrove chain")
	assert_true(rule.poi_ids.has(&"esquife_varado"), "beside the stranded skiff")
	var counter := Feeding.counter_for(data, GameState.content.get_entry(&"items", &"crab_cooked") as ItemData)
	assert_not_null(counter, "it takes cooked crabs")
	assert_eq(counter.count, 5)
	assert_eq(counter.response, CreatureCounterData.Response.CALM)
	assert_gte(counter.duration_s, DayClock.DAY_S - DayClock.NIGHT_START_S + DayClock.DAY_START_S, "a full night")
	assert_null(Feeding.counter_for(data, GameState.content.get_entry(&"items", &"crab_raw") as ItemData), "not raw ones")


func test_it_guards_and_lunges_at_whoever_comes_close() -> void:
	var croc := _viejo()
	var body := rig.player(Vector2i(14, 10))
	rig.run(1.0)
	assert_eq(_state(croc), &"GUARD", "four tiles off it stays sunk")
	body.global_position = CreatureRig.center(Vector2i(11, 10))
	rig.run(0.1)
	assert_eq(_state(croc), &"RISE")
	var health: float = body.meters.health
	rig.run(data.windup_s + 0.1)
	assert_eq(_brain(croc).lunges, 1)
	assert_almost_eq(body.meters.health, maxf(health - data.damage, 0.0), 0.001)
	assert_eq(_state(croc), &"SINK")
	rig.run(data.retreat_time_s + 0.2)
	assert_ne(_state(croc), &"SINK", "after its retreat it guards again")


func test_a_crouched_player_is_seen_too() -> void:
	var croc := _viejo()
	var body := rig.player(Vector2i(11, 10))
	body.movement_state = MovementStep.Move.CROUCH
	rig.run(0.1)
	assert_eq(_state(croc), &"RISE", "a nest is watched, not hunted")


func test_stepping_back_in_the_tell_dodges_it() -> void:
	var croc := _viejo()
	var body := rig.player(Vector2i(11, 10))
	var health: float = body.meters.health
	rig.run(data.windup_s * 0.5)
	assert_gt(croc.windup, 0.0, "the jaws are drawn coming up")
	body.global_position = CreatureRig.center(Vector2i(16, 10))
	rig.run(data.windup_s)
	assert_eq(_brain(croc).lunges, 0)
	assert_almost_eq(body.meters.health, health, 0.001)


func test_six_hits_while_it_is_up_drive_it_off() -> void:
	var croc := _viejo()
	var body := rig.player(Vector2i(16, 10))
	croc.struck(1.0, body)
	assert_eq(_state(croc), &"RISE", "sunk, a hit makes it rise at the striker")
	assert_eq(_brain(croc).hits, 0, "and does not count")
	for i: int in NestGuard.HITS_TO_DRIVE_OFF - 1:
		croc.struck(1.0, body)
	assert_eq(_state(croc), &"RISE", "five hits are not enough")
	croc.struck(1.0, body)
	assert_eq(_state(croc), &"DRIVEN_OFF")
	assert_eq(_brain(croc).drive_offs, 1)
	assert_false(_brain(croc).guarding(croc))
	assert_false(croc.slain, "driven off, not killed")
	rig.run(NestGuard.DRIVE_OFF_S + 30.0)
	assert_eq(_state(croc), &"GUARD", "it comes back to its nest")
	assert_eq(croc.position, croc.nest)


func test_at_dusk_it_leaves_to_hunt_and_comes_back() -> void:
	var croc := _viejo()
	var body := rig.player(Vector2i(20, 20))
	rig.world.phase = DataEnums.DayPhase.DUSK
	rig.run(0.1)
	assert_eq(_state(croc), &"HUNT")
	body.global_position = croc.nest + Vector2(CreatureNav.TILE, 0.0)
	rig.run(10.0)
	assert_eq(_brain(croc).lunges, 0, "the nest is free while it hunts")
	assert_gt(croc.position.distance_to(croc.nest), CreatureNav.TILE * 4.0, "it swam off")
	body.global_position = CreatureRig.center(Vector2i(30, 25))
	rig.run(NestGuard.HUNT_S + 20.0)
	assert_eq(_state(croc), &"GUARD", "back at the nest")
	rig.run(5.0)
	assert_eq(_state(croc), &"GUARD", "once a dusk only")
	rig.world.phase = DataEnums.DayPhase.NIGHT
	rig.run(0.1)
	rig.world.phase = DataEnums.DayPhase.DUSK
	rig.run(0.1)
	assert_eq(_state(croc), &"HUNT", "the next dusk again")


func test_five_cooked_crabs_put_it_to_sleep_for_the_night() -> void:
	var croc := _viejo()
	var body := rig.player(Vector2i(16, 10))
	_hold(body, &"crab_cooked", 5)
	body.global_position = croc.position + Vector2(CreatureNav.TILE * 1.5, 0.0)
	for i: int in 4:
		_hold(body, &"crab_cooked", 0)
		assert_true(Feeding.feed(croc, body), "crab %d" % (i + 1))
	assert_false(croc.asleep, "four are not enough")
	_hold(body, &"crab_cooked", 0)
	assert_true(Feeding.feed(croc, body))
	assert_true(croc.asleep, "five and it sleeps")
	assert_eq(body.inventory.count_id(&"crab_cooked"), 0, "every crab eaten")
	assert_gte(croc.sleep_left_s, 360.0)
	body.global_position = CreatureRig.center(Vector2i(11, 10))
	rig.run(5.0)
	assert_eq(_brain(croc).lunges, 0, "asleep, it guards nothing")


func test_the_spawner_places_it_beside_the_skiff() -> void:
	var spawner := CreatureSpawner.new()
	autofree(spawner)
	spawner.built = IslandLayout.new()
	spawner.built.terrain = rig.terrain
	spawner.pois = [{"id": &"esquife_varado", "anchor": Vector2i(10, 12)}, {"id": &"otro", "anchor": Vector2i(30, 5)}]
	spawner._pois_read = true
	var spots: Array[Vector2] = spawner.poi_spots(data.spawn_rules[0], 1)
	assert_eq(spots.size(), 1)
	assert_eq(CreatureNav.cell_of(spots[0]), Vector2i(10, 11), "the nearest brackish cell to the skiff")


func test_the_skiff_is_found_as_a_route_start() -> void:
	var spawner := CreatureSpawner.new()
	autofree(spawner)
	spawner.built = IslandLayout.new()
	spawner.built.terrain = rig.terrain
	spawner.layout = IslandLayoutData.new()
	spawner.layout.route_starts = {&"esquife": Vector2i(10, 12)}
	spawner.layout.route_start_pois = {&"esquife": &"esquife_varado"}
	var spots: Array[Vector2] = spawner.poi_spots(data.spawn_rules[0], 1)
	assert_eq(spots.size(), 1, "the mangrove's skiff is a route start, not a standing POI")
	assert_eq(CreatureNav.cell_of(spots[0]), Vector2i(10, 11))

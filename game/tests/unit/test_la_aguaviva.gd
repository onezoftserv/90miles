extends GutTest
## la-aguaviva (creatures-ai "Drift trap"), with exactly 1 player, offline: the man o' war drifts
## slowly through water only and never far from where it spawned, stings a player in the water who
## touches it (damage and the STUNG status, which drains thirst faster), rests a while, and is
## pushed away by a hit; a bare-handed hit stings the striker.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"aguaviva") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _state(creature: Creature) -> StringName:
	return creature.brain.state_name()


func _hold(body: PlayerBody, item_id: StringName) -> void:
	body.inventory.add(item_id, 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == item_id:
			body.held_slot = index


func test_the_numbers_are_data() -> void:
	assert_not_null(data)
	assert_eq(data.behavior, CreatureData.Behavior.DRIFT_TRAP)
	assert_gt(data.damage, 0.0)
	assert_gt(data.retreat_time_s, 0.0)
	assert_gt(data.leash_tiles, 0.0)
	assert_false(data.sight_line_es.is_empty())
	assert_true(data.spawn_rules[0].chain_families.has(DataEnums.ChainFamily.REEF), "on the reef islands")
	assert_true(data.spawn_rules[0].terrain.has(DataEnums.Terrain.SHALLOWS), "where players wade")


func test_it_drifts_in_water_only_and_stays_near_home() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(8, 10))
	var home: Vector2 = jelly.position
	var moved: bool = false
	for step: int in 120:
		rig.run(0.5)
		assert_true(rig.world.in_water(jelly.position), "never on the sand")
		if jelly.position.distance_to(home) > 4.0:
			moved = true
	assert_true(moved, "it drifts")
	assert_lt(jelly.position.distance_to(home), (data.leash_tiles + 1.5) * CreatureNav.TILE, "it stays near home")


func test_a_touch_in_the_water_stings_then_it_rests() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(12, 10))
	var body := rig.player(Vector2i(12, 10))
	var health: float = body.meters.health
	rig.run(0.1)
	assert_eq((jelly.brain as DriftTrap).stings, 1)
	assert_almost_eq(body.meters.health, health - data.damage, 0.001)
	assert_true(body.meters.has_status(DataEnums.Status.STUNG), "the sting burns")
	assert_eq(_state(jelly), &"REST")
	body.global_position = jelly.position
	rig.run(data.retreat_time_s - 1.0)
	assert_eq((jelly.brain as DriftTrap).stings, 1, "resting, it stings no more")


func test_a_player_on_the_sand_is_not_stung() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(6, 10))
	var body := rig.player(Vector2i(5, 10))
	jelly.position = Vector2(6 * CreatureNav.TILE + 1.0, jelly.position.y)
	body.global_position = jelly.position + Vector2(-3.0, 0.0)
	assert_false(rig.world.in_water(body.global_position), "standing on the beach")
	var brain := jelly.brain as DriftTrap
	assert_null(brain.touching(jelly, rig.world))


func test_the_sting_drains_thirst_faster_for_a_while() -> void:
	var body := rig.player(Vector2i(2, 10))
	var meters: SurvivalMeters = body.meters
	assert_eq(meters.status_duration_s(DataEnums.Status.STUNG), meters.tuning.stung_s)
	assert_gt(meters.tuning.stung_thirst_factor, 1.0)
	meters.set_status(DataEnums.Status.STUNG, true)
	assert_almost_eq(meters.status_time_left(DataEnums.Status.STUNG), meters.tuning.stung_s, 0.001)


func test_a_stick_pushes_it_away_and_a_bare_hand_is_stung() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(12, 10))
	var body := rig.player(Vector2i(11, 10))
	var brain := jelly.brain as DriftTrap
	brain.on_struck(jelly, rig.world, body)
	assert_eq(brain.stings, 1, "a bare hand is stung")
	assert_gt(brain.heading.x, 0.9, "pushed away from the striker")
	var other := rig.creature(&"aguaviva", Vector2i(20, 10))
	var holder := rig.player(Vector2i(19, 10))
	_hold(holder, &"spear")
	var other_brain := other.brain as DriftTrap
	other_brain.on_struck(other, rig.world, holder)
	assert_eq(other_brain.stings, 0, "a spear keeps the threads off you")
	var from: Vector2 = other.position
	rig.run(1.0)
	assert_gt(other.position.x - from.x, 8.0, "it is pushed off fast")


func test_a_spear_kills_it() -> void:
	var jelly := rig.creature(&"aguaviva", Vector2i(12, 10))
	var body := rig.player(Vector2i(10, 10))
	_hold(body, &"spear")
	var candidates: Array[Node] = [jelly]
	assert_eq(Pelea.new().swing(body, candidates, 0.0), Pelea.Outcome.KILLED)
	assert_false(body.meters.has_status(DataEnums.Status.STUNG))


## rumbo-fijo (creatures-ai "Behaviour never reads an object id"): its wander comes from its spawn
## name, never from its object id, so a seed plays the same run whatever else was made first.
func test_its_wander_does_not_depend_on_its_object_id() -> void:
	var paths: Array[PackedVector2Array] = []
	var ids: Array[int] = []
	for attempt: int in 2:
		var jelly := rig.creature(&"aguaviva", Vector2i(14, 12))
		jelly.name = &"Creature7"
		ids.append(jelly.get_instance_id())
		var path := PackedVector2Array()
		for step: int in 40:
			rig.run(0.5)
			path.append(jelly.position)
		paths.append(path)
		rig.creatures.erase(jelly)
		jelly.free()
	assert_ne(ids[0], ids[1], "two objects, two ids")
	assert_eq(paths[0], paths[1], "one wander")

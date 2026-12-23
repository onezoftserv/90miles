extends GutTest
## cangrejos-ligeros: the crabs, the raiders and the picúas ask less of the island every tick and
## choose the same: the food, the decoy and the light rules are compared with a look at every thing on
## the ground. One player or none in every test.

const SHINY_THING: StringName = &"mirror"
const TILE: float = CreatureNav.TILE

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.NIGHT


# The nearest food `thief` may go for, asking everything of every thing on the ground.
func _by_every_item(thief: Creature, raider: bool) -> WorldItem:
	var best: WorldItem = null
	var best_dist: float = INF
	var reach_px: float = rig.world.light_radius_px() + 1.5 * TILE
	for node: Node in rig.world.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.count <= 0 or item.is_queued_for_deletion() or not rig.world.is_food(item.item_id):
			continue
		# al-agua-no-se-meten: neither goes into the water for it.
		if rig.world.in_water(item.position):
			continue
		if raider and (rig.world.on_raft(item.position) or RaidLights.near(rig.world, item.position, 1.5 * TILE)):
			continue
		var lit := false
		for fire: Node2D in rig.world.lit_fires():
			lit = lit or fire.global_position.distance_to(item.position) < reach_px
		if not lit and thief.position.distance_to(item.position) < best_dist:
			best = item
			best_dist = thief.position.distance_to(item.position)
	return best


func test_crabs_and_raiders_choose_the_same_food() -> void:
	rig.player(Vector2i(4, 15))
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	var ids: Array[StringName] = [&"coco", &"driftwood", &"coco", SHINY_THING]
	for i: int in 48:
		rig.pickup(ids[i % ids.size()], 1 + i % 2, Vector2i(dice.randi_range(0, 9), dice.randi_range(0, 29)))
	rig.fire(Vector2i(4, 18))
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	var raider := rig.creature(&"raid_crab", Vector2i(4, 14))
	var chosen: Dictionary[int, bool] = {}
	for i: int in 60:
		var at := CreatureRig.center(Vector2i(dice.randi_range(0, 9), dice.randi_range(0, 29)))
		crab.position = at
		raider.position = at
		var wanted := _by_every_item(crab, false)
		assert_same((crab.brain as NightThief)._nearest_stash(crab, rig.world), wanted)
		assert_same((raider.brain as NightRaid)._nearest_stash(raider, rig.world), _by_every_item(raider, true))
		if wanted != null:
			chosen[wanted.get_instance_id()] = true
			# Another crab eats some of them up within the same tick.
			if i % 5 == 0:
				wanted.count = 0
	assert_gt(chosen.size(), 3, "several were the nearest")


func test_food_that_comes_or_goes_within_a_tick_is_seen() -> void:
	var first := rig.pickup(&"coco", 1, Vector2i(4, 15))
	assert_eq(rig.world.food_pickups(), [first] as Array[WorldItem])
	var second := rig.pickup(&"coco", 1, Vector2i(4, 16))
	assert_eq(rig.world.food_pickups(), [first, second] as Array[WorldItem], "one dropped")
	first.count = 0
	assert_eq(rig.world.food_pickups(), [second] as Array[WorldItem], "one eaten up")
	second.free()
	var third := rig.pickup(&"coco", 1, Vector2i(4, 17))
	assert_eq(rig.world.food_pickups(), [third] as Array[WorldItem], "one gone and another come")
	third.queue_free()
	assert_eq(rig.world.food_pickups(), [] as Array[WorldItem])


func test_a_solo_players_school_mills_round_the_nearest_shiny_thing_in_the_water() -> void:
	var wet: Array[Vector2i] = []
	for y: int in 30:
		for x: int in 40:
			if rig.world.in_water(CreatureRig.center(Vector2i(x, y))):
				wet.append(Vector2i(x, y))
	assert_gt(wet.size(), 20)
	var fish := rig.creature(&"picua", wet[10])
	var brain := fish.brain as PackSwarm
	assert_false(brain.decoy_at(fish, rig.world).is_finite())
	rig.pickup(&"coco", 1, wet[10])
	assert_false(brain.decoy_at(fish, rig.world).is_finite(), "food is no decoy")
	var best_px: float = INF
	for at: Vector2i in [wet[wet.size() - 1], wet[12], wet[11], wet[13]] as Array[Vector2i]:
		var thing := rig.pickup(SHINY_THING, 1, at)
		best_px = minf(best_px, thing.global_position.distance_to(fish.position))
	assert_almost_eq(brain.decoy_at(fish, rig.world).distance_to(fish.position), best_px, 0.01)

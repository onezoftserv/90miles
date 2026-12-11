extends GutTest
## las-picuas (creatures-ai "Pack swarm"), with exactly 1 player, offline: a barracuda school mills
## where it spawned, darts at a player in the water who carries something shiny, bites and backs
## off, ignores a player with nothing shiny or on the sand, mills round a shiny decoy in the water,
## turns on whoever strikes it, and scatters for good once three of its kind have died.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"picua") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _school(cell: Vector2i, size: int = 4) -> Array[Creature]:
	var fish: Array[Creature] = []
	for index: int in size:
		fish.append(rig.creature(&"picua", cell + Vector2i(index % 2, index / 2)))
	return fish


func _bites(fish: Array[Creature]) -> int:
	var total: int = 0
	for one: Creature in fish:
		if is_instance_valid(one):
			total += (one.brain as PackSwarm).bites
	return total


func test_the_numbers_are_data() -> void:
	assert_not_null(data)
	assert_eq(data.behavior, CreatureData.Behavior.PACK_SWARM)
	assert_gt(data.flee_after_group_deaths, 0)
	assert_gt(data.spawn_rules[0].group_radius_tiles, 0.0, "they spawn as a school")
	assert_gte(data.spawn_rules[0].count.x, 3)


func test_nothing_shiny_nothing_happens() -> void:
	var fish := _school(Vector2i(12, 10))
	var body := rig.player(Vector2i(14, 10))
	body.inventory.add(&"knife", 1)
	rig.run(3.0)
	assert_eq(_bites(fish), 0)
	for one: Creature in fish:
		assert_eq(one.state_name(), &"MILL")


func test_a_mirror_in_the_pocket_draws_the_school() -> void:
	var fish := _school(Vector2i(12, 10))
	var body := rig.player(Vector2i(15, 10))
	body.inventory.add(&"mirror", 1)
	var health: float = body.meters.health
	rig.run(2.0)
	assert_gt(_bites(fish), 1, "several bites")
	assert_lt(body.meters.health, health)
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "small bites, no bleeding")


func test_on_the_sand_you_are_safe() -> void:
	var fish := _school(Vector2i(7, 10))
	var body := rig.player(Vector2i(4, 10))
	body.inventory.add(&"mirror", 1)
	rig.run(3.0)
	assert_eq(_bites(fish), 0)


func test_a_shiny_thing_thrown_in_the_water_is_a_decoy() -> void:
	var fish := _school(Vector2i(12, 10))
	var body := rig.player(Vector2i(15, 10))
	body.inventory.add(&"mirror", 1)
	rig.pickup(&"cuc_coin", 1, Vector2i(10, 14))
	rig.run(3.0)
	assert_eq(_bites(fish), 0, "they mill round the coin")


func test_struck_it_turns_on_you_and_three_dead_scatter_the_school() -> void:
	var fish := _school(Vector2i(12, 10), 5)
	var body := rig.player(Vector2i(13, 10))
	fish[0].struck(1.0, body)
	assert_eq(fish[0].state_name(), &"DART", "struck, it darts at you")
	rig.run(0.1)
	for index: int in 3:
		fish[index].struck(100.0, body)
	rig.run(0.2)
	for index: int in range(3, 5):
		assert_eq(fish[index].state_name(), &"SCATTER", "the rest scatter")
	var before: int = _bites(fish)
	body.inventory.add(&"mirror", 1)
	rig.run(2.0)
	assert_eq(_bites(fish), before, "and bite no more")

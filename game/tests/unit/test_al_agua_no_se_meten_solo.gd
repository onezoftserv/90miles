extends GutTest
## al-agua-no-se-meten with exactly 1 player, offline (creatures-ai "Land crabs keep out of the water"). "Crabs! Into
## the water or by the fire", says the game on the second night, and a land crab's page that "they won't follow you
## into the water". They wandered about in the shallows by the dozen, and pinched whoever had taken the advice from
## 100 health to 71 (run seed 5402).

const SHORE: int = CreatureRig.BEACH_COLUMNS

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	rig = CreatureRig.make(self)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _wet(crab: Creature) -> bool:
	return TerrainQuery.is_water(rig.world.nav.kind_at(CreatureNav.cell_of(crab.position)))


func test_solo_a_night_of_crabs_and_none_in_the_water() -> void:
	var crabs: Array[Creature] = []
	for y: int in range(2, 28, 2):
		crabs.append(rig.creature(&"land_crab", Vector2i(SHORE - 1, y)))
	var in_water: int = 0
	for step: int in 1200:
		rig.run(CreatureRig.STEP_S)
		for crab: Creature in crabs:
			in_water += int(_wet(crab))
	assert_eq(in_water, 0, "two minutes at the water's edge, and nobody sets foot in it")


func test_solo_ankle_deep_nobody_pinches() -> void:
	var body := rig.player(Vector2i(SHORE, 15))
	var crabs: Array[Creature] = []
	for y: int in [14, 15, 16]:
		crabs.append(rig.creature(&"land_crab", Vector2i(SHORE - 1, y)))
	for step: int in 300:
		rig.run(CreatureRig.STEP_S)
		crabs[1].position = CreatureRig.center(Vector2i(SHORE - 1, 15))
	assert_eq(body.meters.health, 100.0, "into the water, said the game")
	body.global_position = CreatureRig.center(Vector2i(SHORE - 1, 15))
	rig.run(3.0)
	assert_lt(body.meters.health, 100.0, "back on the sand they do")


func test_solo_a_chase_ends_at_the_water() -> void:
	var body := rig.player(Vector2i(SHORE - 2, 15))
	var crab := rig.creature(&"land_crab", Vector2i(SHORE - 3, 15))
	rig.run(1.5)
	assert_lt(body.meters.health, 100.0, "it pinched, and goes after them")
	var left: float = body.meters.health
	body.global_position = CreatureRig.center(Vector2i(SHORE + 1, 15))
	rig.run(20.0)
	assert_eq(body.meters.health, left)
	assert_false(_wet(crab))


func test_solo_food_in_the_water_is_let_be() -> void:
	var item := rig.pickup(&"coco", 2, Vector2i(SHORE, 15))
	rig.creature(&"land_crab", Vector2i(SHORE - 1, 15))
	rig.run(70.0)
	assert_eq(item.count, 2)


# (One the tide itself catches is put on dry ground by the tide: TideKeeper.)
func test_solo_one_that_stands_in_the_water_walks_out() -> void:
	var crab := rig.creature(&"land_crab", Vector2i(SHORE - 1, 15))
	for y: int in CreatureRig.SIZE.y:
		for x: int in [SHORE - 1, SHORE - 2]:
			rig.world.nav.set_tide_cell(Vector2i(x, y), DataEnums.Terrain.SHALLOWS)
	assert_true(_wet(crab), "it stands in the water")
	rig.run(3.0)
	assert_false(_wet(crab), "and it is out in three seconds")
	assert_lt(CreatureNav.cell_of(crab.position).x, SHORE - 2)


func test_the_rats_of_the_ship_wade_as_before() -> void:
	var rat := GameState.content.get_entry(&"creatures", &"rata") as CreatureData
	assert_not_null(rat)
	assert_false(rat.shunned_terrain.has(DataEnums.Terrain.SHALLOWS))

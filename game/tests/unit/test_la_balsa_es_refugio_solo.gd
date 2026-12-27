extends GutTest
## la-balsa-es-refugio (creatures-ai "A beached raft is a refuge", "Land crabs keep to ground they can use"): a
## beached raft keeps raid crabs, land crabs and feral dogs off whoever stands on her, wherever on her that is, with
## exactly 1 player in every test. She is drawn six tiles by three, and only a circle round the cell she sails from
## used to count, for the raid's crabs and the dogs alone.

const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const CRAB: StringName = &"raid_crab"
const DOG: StringName = &"perro_jibaro"
const LAND_CRAB: StringName = &"land_crab"
const RAFT_AT: Vector2i = Vector2i(5, 15)

var rig: CreatureRig
var raft: Raft


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.NIGHT


func _finish_the_raft() -> void:
	raft = RAFT_SCENE.instantiate() as Raft
	raft.position = CreatureRig.center(RAFT_AT)
	add_child_autofree(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)


# The dry cells of the island under the raft, the farthest from the cell she sails from first.
func _under() -> Array[Vector2i]:
	var cells: Array[Vector2i] = RaftBed.under(rig.terrain, RAFT_AT).filter(func(cell: Vector2i) -> bool: return CreatureNav.is_open(rig.world.nav.dry(), cell))
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(RAFT_AT) > b.distance_squared_to(RAFT_AT))
	return cells


func test_solo_every_cell_of_her_keeps_a_raider_off() -> void:
	_finish_the_raft()
	assert_gt(_under().size(), 9, "most of her lies on the sand")
	assert_gt(CreatureRig.center(_under()[0]).distance_to(raft.position), 3.0 * 16.0, "her far end is well past the old circle")
	for cell: Vector2i in _under():
		assert_true(rig.world.on_raft(CreatureRig.center(cell)), "%s" % cell)
	assert_false(rig.world.on_raft(CreatureRig.center(RAFT_AT + Vector2i(0, 3))), "the sand beside her is only sand")


# Her far side is drawn behind her cells: whoever stands there has their feet on her planks.
func test_solo_the_back_of_her_deck_is_hers_too() -> void:
	_finish_the_raft()
	var back := Vector2i(2, RAFT_AT.y - RaftBed.ROWS)
	assert_false(_under().has(back), "it is behind her cells")
	assert_true(rig.world.on_raft(CreatureRig.center(back)))
	assert_false(rig.world.on_raft(CreatureRig.center(back + Vector2i.UP)), "a tile farther is sand")
	var body := rig.player(back)
	body.inventory.add(&"coco", 2)
	rig.creature(LAND_CRAB, back + Vector2i(0, -2))
	var raider := rig.creature(CRAB, back + Vector2i(-1, -2))
	(raider.brain as NightRaid).release()
	rig.run(60.0)
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)


func test_solo_at_her_far_end_no_crab_bites_or_robs() -> void:
	_finish_the_raft()
	var body := rig.player(_under()[0])
	body.inventory.add(&"coco", 2)
	var crab := rig.creature(CRAB, Vector2i(1, 4))
	(crab.brain as NightRaid).release()
	for step: int in roundi(60.0 / CreatureRig.STEP_S):
		rig.run(CreatureRig.STEP_S)
		if not is_instance_valid(crab) or crab.is_queued_for_deletion():
			break
		if rig.world.on_raft(crab.position):
			fail_test("a crab came aboard at %s" % crab.cell())
			break
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)


func test_solo_at_her_far_end_no_dog_bites() -> void:
	_finish_the_raft()
	var body := rig.player(_under()[0])
	body.inventory.add(&"fish_raw", 1)
	var dog := rig.creature(DOG, Vector2i(2, 9))
	for step: int in roundi(60.0 / CreatureRig.STEP_S):
		rig.run(CreatureRig.STEP_S)
		if rig.world.on_raft(dog.position):
			fail_test("a dog came aboard at %s" % dog.cell())
			break
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"fish_raw"), 1)


# One that stood there as she was finished is not stuck on her deck.
func test_solo_a_crab_under_a_raft_just_finished_walks_off_her() -> void:
	var body := rig.player(Vector2i(2, 27))
	body.inventory.add(&"coco", 2)
	var start: Vector2i = _under()[_under().size() / 2]
	var crab := rig.creature(CRAB, start)
	_finish_the_raft()
	(crab.brain as NightRaid).release()
	rig.run(8.0)
	assert_true(is_instance_valid(crab) and not crab.is_queued_for_deletion())
	assert_false(rig.world.on_raft(crab.position), "it is off her at %s" % crab.cell())


# It used to walk along the deck to whoever finished her and sit at their feet till the raid was over.
func test_solo_a_crab_walks_off_her_with_the_player_aboard_too() -> void:
	var body := rig.player(_under()[0])
	body.inventory.add(&"coco", 2)
	var crab := rig.creature(CRAB, _under()[_under().size() / 2])
	_finish_the_raft()
	(crab.brain as NightRaid).release()
	rig.run(8.0)
	for step: int in roundi(30.0 / CreatureRig.STEP_S):
		if rig.world.on_raft(crab.position):
			fail_test("on her at %s" % crab.cell())
			break
		rig.run(CreatureRig.STEP_S)
	assert_eq(body.meters.health, 100.0)
	assert_eq(body.inventory.count_id(&"coco"), 2)


# With nothing to go for, too.
func test_solo_a_land_crab_under_a_raft_just_finished_walks_off_her() -> void:
	rig.player(Vector2i(2, 28))
	var crab := rig.creature(LAND_CRAB, _under()[_under().size() / 2])
	rig.run(1.0)
	_finish_the_raft()
	rig.run(6.0)
	assert_false(rig.world.on_raft(crab.position), "it is off her at %s" % crab.cell())
	for step: int in 300:
		rig.run(CreatureRig.STEP_S)
		if rig.world.on_raft(crab.position):
			fail_test("back on her at %s" % crab.cell())
			return


# The sea round her, and the nearest sand of its own across it: the way off is along the sand that is left.
func test_solo_a_land_crab_gets_off_her_dry_shod() -> void:
	rig.player(Vector2i(2, 28))
	var nav := rig.world.nav
	for y: int in range(RAFT_AT.y - 4, RAFT_AT.y + 4):
		for x: int in range(0, 6):
			nav.set_tide_cell(Vector2i(x, y), DataEnums.Terrain.SHALLOWS)
	for x: int in range(1, 6):
		nav.set_tide_cell(Vector2i(x, RAFT_AT.y - 1), DataEnums.Terrain.BEACH)
	nav.set_tide_cell(Vector2i(6, RAFT_AT.y - 1), DataEnums.Terrain.BEACH)
	var crab := rig.creature(LAND_CRAB, Vector2i(1, RAFT_AT.y - 1))
	_finish_the_raft()
	for step: int in roundi(8.0 / CreatureRig.STEP_S):
		rig.run(CreatureRig.STEP_S)
		assert_true(CreatureNav.is_open(nav.land_without(crab.data.shunned_terrain), crab.cell()), "it steps into no water")
	assert_false(rig.world.on_raft(crab.position), "it is off her at %s" % crab.cell())


# The way off her was searched with her own ground closed, and the crab took that "no" for the food beside it.
func test_solo_once_off_her_it_goes_straight_for_the_food() -> void:
	rig.player(Vector2i(2, 28))
	var crab := rig.creature(LAND_CRAB, Vector2i(2, RAFT_AT.y - 2))
	_finish_the_raft()
	var food := rig.pickup(&"coco", 1, Vector2i(2, RAFT_AT.y - 8))
	rig.run(5.0)
	assert_false(rig.world.on_raft(crab.position))
	assert_true((crab.brain as NightThief)._let_be.is_empty(), "it lets nothing be that it can reach")
	assert_eq((crab.brain as NightThief).state_name(), &"STEAL", "and stands by it")
	assert_true(is_instance_valid(food))


func test_solo_food_left_on_her_deck_stays() -> void:
	_finish_the_raft()
	rig.player(Vector2i(2, 27))
	var item := rig.pickup(&"coco", 1, _under()[0])
	var crab := rig.creature(CRAB, Vector2i(1, 8))
	(crab.brain as NightRaid).release()
	rig.run(30.0)
	assert_true(is_instance_valid(item) and not item.is_queued_for_deletion())


func test_solo_no_dog_goes_for_the_meat_on_her_deck() -> void:
	_finish_the_raft()
	rig.player(Vector2i(2, 27))
	var item := rig.pickup(&"fish_raw", 1, _under()[0])
	var dog := rig.creature(DOG, Vector2i(2, 18))
	var brain := dog.brain as PackHunt
	for step: int in roundi(30.0 / CreatureRig.STEP_S):
		rig.run(CreatureRig.STEP_S)
		if brain.state_name() == &"FETCH" or rig.world.on_raft(dog.position):
			fail_test("a dog goes for what it can't reach, %s at %s" % [brain.state_name(), dog.cell()])
			break
	assert_true(is_instance_valid(item) and not item.is_queued_for_deletion())


# The game says "get on the raft" of the raid's crabs, and nobody can tell them from the ones of the beach.
func test_solo_no_land_crab_pinches_whoever_is_aboard() -> void:
	_finish_the_raft()
	var body := rig.player(_under()[0])
	var crabs: Array[Creature] = []
	for cell: Vector2i in [Vector2i(0, 17), Vector2i(1, 17), Vector2i(2, 17), Vector2i(1, 11), Vector2i(0, 11)]:
		crabs.append(rig.creature(LAND_CRAB, cell))
	for step: int in roundi(60.0 / CreatureRig.STEP_S):
		rig.run(CreatureRig.STEP_S)
		for crab: Creature in crabs:
			if rig.world.on_raft(crab.position):
				fail_test("a crab came aboard at %s" % crab.cell())
				return
	assert_eq(body.meters.health, 100.0)
	body.global_position = CreatureRig.center(Vector2i(2, 20))
	crabs[0].position = CreatureRig.center(Vector2i(2, 21))
	rig.run(3.0)
	assert_lt(body.meters.health, 100.0, "back on the sand they do")


func test_solo_a_land_crab_leaves_the_food_aboard_and_takes_the_rest() -> void:
	_finish_the_raft()
	rig.player(Vector2i(2, 28))
	var aboard := rig.pickup(&"coco", 1, _under()[0])
	var ashore := rig.pickup(&"coco", 1, Vector2i(1, 4))
	rig.creature(LAND_CRAB, Vector2i(1, 9))
	rig.run(90.0)
	assert_true(is_instance_valid(aboard) and not aboard.is_queued_for_deletion(), "what is on her stays")
	assert_true(not is_instance_valid(ashore) or ashore.is_queued_for_deletion(), "what lies on the sand goes")


# She lies across the straight way between it and the food.
func test_solo_a_land_crab_and_a_dog_go_round_her() -> void:
	_finish_the_raft()
	rig.player(Vector2i(2, 28))
	for y: int in range(11, 20):
		rig.world.nav.set_tide_cell(Vector2i(6, y), DataEnums.Terrain.BEACH)
		rig.world.nav.set_tide_cell(Vector2i(7, y), DataEnums.Terrain.BEACH)
	var food := rig.pickup(&"coco", 1, Vector2i(2, 19))
	rig.creature(LAND_CRAB, Vector2i(2, 9))
	rig.run(90.0)
	assert_true(not is_instance_valid(food) or food.is_queued_for_deletion(), "it found the way round")
	var body := rig.player(Vector2i(2, 20))
	rig.creature(DOG, Vector2i(2, 8))
	rig.run(30.0)
	assert_lt(body.meters.health, 100.0, "she is no wall to hide behind")


# A crab stood for ever before the nearest food, with the sea between them, and let be what lay on its own side.
func test_solo_food_across_the_water_holds_no_land_crab() -> void:
	rig.player(Vector2i(2, 28))
	for y: int in range(10, 20):
		for x: int in range(9, 12):
			rig.world.nav.set_tide_cell(Vector2i(x, y), DataEnums.Terrain.BEACH)
	var across := rig.pickup(&"coco", 1, Vector2i(9, 15))
	var near := rig.pickup(&"coco", 1, Vector2i(1, 4))
	rig.creature(LAND_CRAB, Vector2i(5, 15))
	rig.run(90.0)
	assert_true(not is_instance_valid(near) or near.is_queued_for_deletion(), "it goes for what it can reach")
	assert_true(is_instance_valid(across) and not across.is_queued_for_deletion())
	# The ford dries.
	for x: int in range(6, 9):
		rig.world.nav.set_tide_cell(Vector2i(x, 15), DataEnums.Terrain.BEACH)
	rig.run(120.0)
	assert_true(not is_instance_valid(across) or across.is_queued_for_deletion(), "and for the other once the way is dry")


# On a king tide's night nearly all of the crescent's beach is sea.
func test_solo_on_a_king_tides_night_they_come_out_on_dry_sand() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	session.run_record.set_flag(MareaViva.FLAG)
	var island := (load("res://scenes/levels/sandbar_island.tscn") as PackedScene).instantiate() as SandbarIsland
	add_child_autofree(island)
	session.terrain = island.terrain
	session.climate.time_of_day_s = 421.0
	island.furnish(session)
	var keeper := TideKeeper.of(session)
	keeper.step()
	assert_true(keeper.king, "the king tide is in")
	var spawner := session.get_node(^"Creatures") as CreatureSpawner
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	var out: int = 0
	for creature: Creature in spawner.creatures():
		if creature.data.id == LAND_CRAB:
			out += 1
			assert_false(TerrainQuery.is_water(keeper.live.terrain_at(creature.cell())), "one comes out in the sea at %s" % creature.cell())
	assert_gt(out, 3, "they do come out")
	WeatherManager.stop()
	NetManager.leave()

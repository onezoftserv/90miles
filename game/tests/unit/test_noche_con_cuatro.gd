extends GutTest
## noche-con-cuatro (creatures-ai "Many creatures ask cheaply and choose the same"): the crabs still leave
## the food they shun, whoever is at sea is still nobody's prey, and a tell is drawn again only while there
## is something to draw. That crabs and picúas choose the same is in test_cangrejos_ligeros.gd. One player
## or none in every test, offline.

var rig: CreatureRig


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.NIGHT


func after_each() -> void:
	NetManager.leave()


func test_a_crab_passes_by_nearer_food_that_it_spares() -> void:
	var crab := rig.creature(&"land_crab", Vector2i(4, 14))
	var near := rig.pickup(&"coco", 1, Vector2i(4, 15))
	var far := rig.pickup(&"coco", 1, Vector2i(4, 20))
	var brain := crab.brain as NightThief
	assert_same(brain._nearest_stash(crab, rig.world), near)
	crab.data = crab.data.duplicate() as CreatureData
	crab.data.prowl_tiles = 2.0
	crab.nest = far.position
	assert_same(brain._nearest_stash(crab, rig.world), far, "the near one is out of its rounds")
	crab.data.spared_item_ids = [&"coco"] as Array[StringName]
	assert_null(brain._nearest_stash(crab, rig.world), "it takes none of what it spares")


func test_the_only_player_is_prey_ashore_with_or_without_a_crossing_somewhere() -> void:
	var body := rig.player(Vector2i(4, 15))
	assert_eq(rig.world.players(), [body] as Array[PlayerBody])
	var crossing := Crossing.new()
	assert_true(Crossing.is_any())
	assert_eq(rig.world.players(), [body] as Array[PlayerBody], "that one is not theirs")
	crossing.free()
	assert_false(Crossing.is_any(), "freed, it no longer counts")
	assert_eq(rig.world.players(), [body] as Array[PlayerBody])


func test_a_tell_is_drawn_again_only_while_it_shows() -> void:
	var crab := rig.creature(&"raid_crab", Vector2i(3, 10))
	var tell := crab.get_node(^"Tell") as CreatureTell
	tell.set_process(false)
	await wait_process_frames(2)
	var draws: Array[int] = [0]
	tell.draw.connect(func() -> void: draws[0] += 1)
	for i: int in 3:
		tell.step(0.1)
		await wait_process_frames(1)
	assert_eq(draws[0], 0, "nothing to show, nothing drawn")
	crab.windup = 0.5
	tell.step(0.1)
	await wait_process_frames(2)
	assert_eq(draws[0], 1, "the windup is drawn")
	crab.windup = 0.0
	tell.step(0.1)
	await wait_process_frames(2)
	assert_eq(draws[0], 2, "and cleared once")
	tell.step(0.1)
	await wait_process_frames(2)
	assert_eq(draws[0], 2)
	crab.state_id = crab.brain.names().find(&"GIVE_UP")
	tell.step(0.1)
	assert_true(tell.giving_up, "a new state is read at once")
	crab.state_id = 0
	tell.step(0.1)
	assert_false(tell.giving_up)

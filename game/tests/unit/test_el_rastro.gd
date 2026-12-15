extends GutTest
## el-rastro "El rastro": by day a trail of 3 to 5 tracks, found one after another, ends in a catch
## (the hutía), an ambush (crabs out of the sand) or the island's buried cache. The plans are
## checked on the game's own islands; following is checked on the host with exactly 1 offline
## player on the test beach (6 columns of sand, 2 of shallows, then deep water).

const DAY: DataEnums.DayPhase = DataEnums.DayPhase.DAY
const NIGHT: DataEnums.DayPhase = DataEnums.DayPhase.NIGHT

var rig: CreatureRig
var spawned: Array[Node2D] = []


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DAY
	spawned = []
	rig.world.spawner = _spawn


func _spawn(data: CreatureData, at: Vector2) -> Creature:
	var made := Creature.make(data)
	made.position = at
	rig.root.add_child(made)
	rig.creatures.append(made)
	spawned.append(made)
	return made


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# A keeper on the test beach with a straight trail down column 3: marks at rows 4, 8 and 12, the end at row 16.
func _keeper(kind: TrailKeeper.End) -> TrailKeeper:
	var plan := TrailKeeper.Plan.new()
	plan.kind = kind
	plan.marks = [Vector2i(3, 4), Vector2i(3, 8), Vector2i(3, 12)] as Array[Vector2i]
	plan.end = Vector2i(3, 16)
	var keeper := TrailKeeper.new()
	add_child_autofree(keeper)
	keeper.set_physics_process(false)
	keeper.setup(null, rig.world, plan)
	return keeper


func _walk_to(keeper: TrailKeeper, body: PlayerBody, cell: Vector2i, phase: DataEnums.DayPhase = DAY, weather: StringName = &"clear") -> void:
	body.global_position = CreatureRig.center(cell)
	keeper.step(CreatureRig.STEP_S, [body] as Array[PlayerBody], phase, weather)


func test_the_numbers_are_data() -> void:
	var tuning := TrailTuning.standard()
	assert_eq(tuning.marks, Vector2i(3, 5), "3 to 5 tracks")
	assert_gt(tuning.island_chance, 0.0)
	assert_true(tuning.phases.has(DAY))
	assert_false(tuning.phases.has(NIGHT), "tracks are a daytime thing")
	assert_not_null(_data(tuning.catch_creature_id), "the catch is a creature file")
	assert_not_null(_data(tuning.ambush_creature_id))
	var hutia := _data(&"hutia")
	assert_eq(hutia.behavior, CreatureData.Behavior.PASSIVE_FLEE)
	assert_eq(hutia.damage, 0.0, "it never hurts anybody")
	assert_true(hutia.loot.has(&"hutia_raw"))
	var raw := GameState.content.get_entry(&"items", &"hutia_raw") as ItemData
	assert_true(raw.tags.has(DataEnums.ItemTag.FOOD))
	assert_eq(raw.cooks_into, &"hutia_cooked", "the catch cooks into the roast that was already in the game")


func test_every_island_plans_the_same_trail_for_the_same_seed_on_ground_that_can_be_walked() -> void:
	var tuning := TrailTuning.standard()
	var kinds: Dictionary[int, int] = {}
	var planned: int = 0
	var rolled: int = 0
	var layouts: Array[IslandLayoutData] = []
	for island_id: StringName in GameState.content.list_ids(&"islands"):
		var island := GameState.content.get_entry(&"islands", island_id) as IslandLayoutData
		layouts.append(island)
		# el-caserio: a hand-drawn island's variant stands in its place on some seeds (the village).
		for variant: ChainVariantData in island.variants:
			layouts.append(ChainVariants.layout_as(island, variant))
	for layout: IslandLayoutData in layouts:
		var id: String = "%s %s" % [layout.id, ChainVariants.variant_id(layout)]
		if layout.off_graph:
			continue
		var built := IslandLayout.build(layout)
		var nav := CreatureNav.build(built.terrain, built.size)
		var caches: Array[Vector2i] = BuriedCaches.pick_cells(built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(layout, 2))
		for index: int in range(1, 9):
			rolled += 1
			var trail_seed: int = TrailKeeper.layout_seed(layout, index)
			var plan := TrailKeeper.make_plan(built, nav, tuning, trail_seed, caches)
			var again := TrailKeeper.make_plan(built, nav, tuning, trail_seed, caches)
			assert_eq(plan == null, again == null, "%s #%d: every peer agrees whether there is a trail" % [id, index])
			if plan == null:
				continue
			planned += 1
			kinds[plan.kind] = kinds.get(plan.kind, 0) + 1
			assert_eq(plan.marks, again.marks, "%s #%d: and where it runs" % [id, index])
			assert_eq(plan.end, again.end)
			assert_between(plan.marks.size(), tuning.marks.x, tuning.marks.y, "%s #%d: 3 to 5 tracks" % [id, index])
			for cell: Vector2i in plan.marks:
				assert_true(CreatureNav.is_open(nav.dry(), cell), "%s #%d: a track lies on dry ground" % [id, index])
			assert_true(CreatureNav.is_open(nav.dry(), plan.end))
			assert_ne(plan.marks[0], plan.end)
			if plan.kind == TrailKeeper.End.CACHE:
				assert_eq(plan.end, caches[0], "%s #%d: a cache trail ends at the buried cache" % [id, index])
	assert_gt(planned, rolled / 4, "trails are common (%d of %d)" % [planned, rolled])
	assert_lt(planned, rolled, "and not on every island every time")
	assert_true(kinds.has(TrailKeeper.End.CATCH), "some end in a catch")
	assert_true(kinds.has(TrailKeeper.End.AMBUSH), "some in an ambush")


func test_solo_the_tracks_are_found_one_after_another_and_the_hutia_waits_at_the_end() -> void:
	var keeper := _keeper(TrailKeeper.End.CATCH)
	var body := rig.player(Vector2i(1, 1))
	assert_eq(keeper.shown(DAY), 1, "the first track is there to be seen")
	_walk_to(keeper, body, Vector2i(3, 12))
	assert_eq(keeper.revealed, 1, "standing where a later track will be finds nothing")
	_walk_to(keeper, body, Vector2i(3, 4))
	assert_eq(keeper.revealed, 2)
	assert_eq(spawned.size(), 0)
	_walk_to(keeper, body, Vector2i(3, 8))
	assert_eq(keeper.revealed, 3, "the last track")
	assert_eq(spawned.size(), 1, "the catch is at the end from now")
	var hutia := spawned[0] as Creature
	assert_eq(hutia.data.id, &"hutia")
	assert_eq(hutia.cell(), Vector2i(3, 16))
	assert_false(keeper.finished)
	_walk_to(keeper, body, Vector2i(3, 15))
	assert_true(keeper.finished)
	assert_eq(keeper.sent_count, 0, "solo: nothing is sent")
	assert_eq(spawned.size(), 1, "a catch trail brings nothing else")


func test_solo_at_night_the_tracks_do_not_show_and_cannot_be_followed_and_a_squall_washes_them() -> void:
	var keeper := _keeper(TrailKeeper.End.CATCH)
	var body := rig.player(Vector2i(1, 1))
	_walk_to(keeper, body, Vector2i(3, 4), NIGHT)
	assert_eq(keeper.revealed, 1, "nothing is found at night")
	assert_eq(keeper.shown(NIGHT), 0)
	_walk_to(keeper, body, Vector2i(3, 4), DAY)
	assert_eq(keeper.shown(DAY), 2)
	_walk_to(keeper, body, Vector2i(3, 8), DAY, &"squall")
	assert_true(keeper.washed)
	assert_eq(keeper.shown(DAY), 0, "the squall took the trail")
	_walk_to(keeper, body, Vector2i(3, 8))
	assert_eq(keeper.revealed, 2, "for good")
	assert_eq(spawned.size(), 0)


func test_solo_an_ambush_trail_ends_in_crabs_that_go_home_after_a_while() -> void:
	var keeper := _keeper(TrailKeeper.End.AMBUSH)
	var body := rig.player(Vector2i(1, 1))
	for cell: Vector2i in [Vector2i(3, 4), Vector2i(3, 8)]:
		_walk_to(keeper, body, cell)
	assert_eq(spawned.size(), 0, "nothing shows before the end")
	_walk_to(keeper, body, Vector2i(3, 15))
	assert_true(keeper.finished)
	assert_eq(spawned.size(), TrailTuning.standard().ambush_count)
	for node: Node2D in spawned:
		var crab := node as Creature
		assert_eq(crab.data.id, &"raid_crab")
		assert_eq((crab.brain as NightRaid).quarry, body, "they come for whoever followed the trail")
		assert_true((crab.brain as NightRaid).released)
	# Into the water, out of their reach, until they are called home and leave.
	body.global_position = CreatureRig.center(Vector2i(7, 25))
	for i: int in roundi((TrailTuning.standard().ambush_s + 15.0) / CreatureRig.STEP_S):
		rig.run(CreatureRig.STEP_S)
		keeper.step(CreatureRig.STEP_S, [body] as Array[PlayerBody], DAY, &"clear")
	assert_eq(keeper.ambushers.size(), 0, "the ambush is over and its crabs are off the island")


func test_solo_a_cache_trail_brings_nothing_out() -> void:
	var keeper := _keeper(TrailKeeper.End.CACHE)
	var body := rig.player(Vector2i(1, 1))
	for cell: Vector2i in [Vector2i(3, 4), Vector2i(3, 8), Vector2i(3, 15)]:
		_walk_to(keeper, body, cell)
	assert_true(keeper.finished)
	assert_eq(spawned.size(), 0)


func test_a_client_applies_the_hosts_state() -> void:
	var keeper := _keeper(TrailKeeper.End.CATCH)
	keeper.apply_state(3, false, false)
	assert_eq(keeper.shown(DAY), 3)
	keeper.apply_state(99, true, false)
	assert_eq(keeper.revealed, 3, "never more than the trail has")
	keeper.apply_state(3, true, true)
	assert_eq(keeper.shown(DAY), 0)
	assert_eq(spawned.size(), 0, "a client brings nothing out")


func test_solo_the_hutia_bolts_from_a_walker_and_not_from_a_croucher() -> void:
	var hutia := rig.creature(&"hutia", Vector2i(3, 15))
	var body := rig.player(Vector2i(3, 12))
	body.movement_state = MovementStep.Move.CROUCH
	rig.run(1.0)
	assert_eq(hutia.cell(), Vector2i(3, 15), "a crouching player is not noticed")
	assert_eq(hutia.state_name(), &"IDLE")
	body.movement_state = MovementStep.Move.WALK
	rig.run(1.0)
	assert_true(hutia.brain.history.has(&"FLEE"), "it bolted (and stopped once out of sight)")
	assert_gt(hutia.position.y, CreatureRig.center(Vector2i(3, 15)).y, "it runs away from them")
	assert_gt(hutia.data.speed_tiles_s, MovementModel.WALK_SPEED, "faster than a walk")
	assert_lt(hutia.data.speed_tiles_s, MovementModel.RUN_SPEED, "slower than a run")
	assert_false(TerrainQuery.is_water(rig.terrain.terrain_at(hutia.cell())), "never into the water")


func test_solo_a_hutia_run_to_its_leash_cowers_and_is_caught_by_hand() -> void:
	var hutia := rig.creature(&"hutia", Vector2i(3, 5))
	var body := rig.player(Vector2i(3, 3))
	body.movement_state = MovementStep.Move.RUN
	var cowered: bool = false
	for i: int in 80:
		# The runner keeps two tiles behind it.
		body.global_position = hutia.position - Vector2(0.0, 32.0)
		rig.run(CreatureRig.STEP_S)
		if hutia.state_name() == &"COWER":
			cowered = true
			break
	assert_true(cowered, "it tires at its leash")
	var at: Vector2 = hutia.position
	body.global_position = hutia.position - Vector2(0.0, 12.0)
	rig.run(1.0)
	assert_eq(hutia.position, at, "it stays put while it cowers")
	assert_eq(hutia.interactable.hold_time_for(body), hutia.data.interact_hold_s, "by hand the catch is a hold")
	assert_eq((hutia.interactable as CreatureHandle).prompt_id_for(body), &"catch_creature")
	assert_true(hutia.shoo(body), "the catch")
	assert_eq(body.inventory.count_id(&"hutia_raw"), 1)
	assert_true(hutia.is_queued_for_deletion(), "it is off the island")


func test_solo_a_cornered_hutia_cowers() -> void:
	# The south-east corner of the beach: sand ends at row 29 and the shallows start at column 6.
	var hutia := rig.creature(&"hutia", Vector2i(5, 29))
	var body := rig.player(Vector2i(3, 27))
	body.movement_state = MovementStep.Move.WALK
	rig.run(1.0)
	assert_eq(hutia.state_name(), &"COWER", "nowhere left to step")
	assert_eq(hutia.cell(), Vector2i(5, 29))


func test_solo_the_net_in_hand_takes_it_at_once() -> void:
	var hutia := rig.creature(&"hutia", Vector2i(3, 5))
	var body := rig.player(Vector2i(3, 4))
	body.movement_state = MovementStep.Move.CROUCH
	body.inventory.add(&"net", 1)
	body.held_slot = 0
	rig.run(0.1)
	var handle := hutia.interactable as CreatureHandle
	assert_eq(handle.hold_time_for(body), 0.0, "no hold with the net")
	assert_eq(handle.prompt_id_for(body), &"catch_creature_tool")
	var text := HudText.load_default()
	assert_eq(text.prompt_verb(&"catch_creature_tool", "es"), "Enredar")
	assert_eq(text.prompt_verb(&"catch_creature", "en"), "Catch")

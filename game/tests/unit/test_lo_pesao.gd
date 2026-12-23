extends GutTest
## lo-pesao (player-movement "Heavy loads", island-generation "Heavy finds", island-stop "Float
## drum"), with exactly 1 player, offline, unless a test says two: a heavy find (a drum, a truck
## battery, an outboard motor) lies on a reef, the same wherever it is worked out; a lone player
## rolls it at its slow share of their speed, cannot run and uses no item meanwhile; two carry it at
## walking speed; water and letting go drop it; a drum carried to the raft's job goes into it and
## raises the raft's maximum; one left lying by the job goes in with a press; a job ended by a launch lays it back; and a find left by the raft
## rides to the next island. The body and the keeper are stepped by hand.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const DRUM: StringName = &"wreck_drum"
const BATTERY: StringName = &"wreck_battery"
const MOTOR: StringName = &"wreck_motor"
const TANQUE: StringName = &"raft_tanque"
const FUERA_BORDA: StringName = &"raft_fuera_borda"
const STEP_S: float = 0.1
const EAST: Vector2 = Vector2.RIGHT

var session: CoopSession
var me: PlayerBody
var keeper: HeavyLoads
var table: HeavyTable


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	table = HeavyTable.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# A session with `players` bodies stepped by hand and an empty keeper.
func _start(players: int = 1) -> void:
	session = CrossingRig.make_session(self, players)
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		body.auto_advance = false
		body.set_physics_process(false)
		for slot: InventorySlot in body.inventory.slots:
			slot.clear()
	me = session.body(CoopSession.HOST_ID)
	keeper = HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, null, 0, false)


func _sure() -> HeavyTable:
	var sure := table.duplicate() as HeavyTable
	sure.island_chance = 1.0
	return sure


# Every body steps with its intent, then the keeper.
func _step(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		for peer: int in session.peer_ids():
			session.body(peer).advance(STEP_S)
		keeper.advance(STEP_S)


func _walk(body: PlayerBody, direction: Vector2, running: bool = false) -> void:
	body.intent = MoveIntent.create(direction, running, false, true)


func _raft() -> Raft:
	var raft := (load("res://scenes/structures/raft.tscn") as PackedScene).instantiate() as Raft
	raft.position = Vector2(400, 200)
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	return raft


# --- the data -----------------------------------------------------------------------------------

func test_the_three_finds_are_items_nobody_pockets() -> void:
	assert_eq(table.rows.size(), 3)
	for id: StringName in [DRUM, BATTERY, MOTOR]:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		assert_not_null(item, String(id))
		assert_false(item.can_pick_up, "%s is never picked up" % id)
		assert_eq(item.spawn_weight, 0.0, "%s is never a rolled pick-up" % id)
		assert_not_null(item.sprite, "%s has an icon" % id)
		assert_true(HeavyLoads.is_heavy(id))
		var row := table.row_for(id)
		assert_lt(row.solo_speed_factor, 0.5, "%s is slow alone" % id)
	assert_false(HeavyLoads.is_heavy(&"plastic_jug"))
	assert_eq(table.pair_speed_factor, 1.0, "two walk it at full speed")
	var tanque := GameState.content.get_entry(&"recipes", TANQUE) as RecipeData
	assert_eq(tanque.output_kind, RecipeData.OutputKind.VESSEL_UPGRADE)
	assert_eq(tanque.inputs.get(DRUM, 0), 1)
	assert_eq(tanque.integrity_delta, 30.0)
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("wreck_") or line.contains(String(TANQUE)), line)


# --- where they lie -----------------------------------------------------------------------------

func test_a_reef_holds_one_find_on_free_ground_the_same_every_time() -> void:
	var sure := _sure()
	var found: int = 0
	var kinds: Dictionary[StringName, bool] = {}
	for run_seed: int in range(1, 21):
		var island := ReefSamples.island(run_seed)
		assert_eq(island.layout.chain_family, DataEnums.ChainFamily.REEF)
		var find_seed: int = HeavyLoads.layout_seed(island.layout, ReefSamples.INDEX)
		var avoid: Array[Vector2i] = BuriedCaches.pick_cells(island.built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(island.layout, ReefSamples.INDEX))
		var picked := HeavyLoads.pick(island.built, sure, find_seed, avoid)
		assert_eq(picked, HeavyLoads.pick(island.built, sure, find_seed, avoid), "seed %d: the same twice" % run_seed)
		assert_lte(picked.size(), sure.max_per_island)
		var walk := island.built.walk_distances_from(island.built.landing_cells()[0])
		for entry: Dictionary in picked:
			var cell: Vector2i = entry["cell"]
			found += 1
			kinds[entry["item_id"]] = true
			assert_true(sure.terrains.has(island.built.terrain.terrain_at(cell)), "seed %d: on its ground" % run_seed)
			assert_gte(walk.get(cell, -1), sure.min_walk_tiles, "seed %d: reachable, away from the landing" % run_seed)
			for other: Vector2i in avoid:
				assert_gt(maxi(absi(cell.x - other.x), absi(cell.y - other.y)), sure.clear_tiles, "clear of the buried cache")
	assert_gte(found, 18, "nearly every reef has room for one")
	assert_gte(kinds.size(), 2, "more than one kind turns up")


func test_the_shipped_chance_leaves_some_reefs_without() -> void:
	var with: int = 0
	for run_seed: int in range(1, 41):
		var island := ReefSamples.island(run_seed)
		if not HeavyLoads.pick(island.built, table, HeavyLoads.layout_seed(island.layout, ReefSamples.INDEX)).is_empty():
			with += 1
	assert_gt(with, 15)
	assert_lt(with, 40, "a find, not a fixture")


func test_only_the_tables_families_get_finds() -> void:
	_start()
	keeper.queue_free()
	session.remove_child(keeper)
	var built := IslandLayout.build(SANDBAR)
	var made := HeavyLoads.furnish(session, built, SANDBAR, 1)
	assert_eq(made.loads.size(), 0, "the sandbar is no reef")
	assert_eq(HeavyLoads.of(session), made)


# --- carrying -----------------------------------------------------------------------------------

func test_solo_rolls_a_drum_slowly_and_cannot_run_or_use_items() -> void:
	_start()
	var drum := keeper.lay(DRUM, Vector2(200, 200))
	assert_not_null(drum)
	me.position = Vector2(206, 200)
	me.inventory.add(&"coco", 1)
	assert_true(drum.handle.usable_by(me))
	assert_eq(drum.handle.prompt_target(me, "es"), "Tanque de 55")
	_walk(me, EAST, true)
	_step(2.0)
	assert_true(me.heavy_hands)
	assert_eq(drum.carriers, [1] as Array[int])
	var solo: float = table.row_for(DRUM).solo_speed_factor
	assert_almost_eq(me.position.x, 206.0 + 2.0 * MovementModel.WALK_SPEED * 16.0 * solo, 0.5, "walking speed times the drum's share, run held or not")
	assert_almost_eq(me.position.distance_to(drum.position), table.follow_gap_tiles * 16.0, 0.5, "the drum trails half a tile behind")
	assert_ne(UsePlan.actor_reason(me, false, 0, 0), ItemUser.Reason.OK, "both hands are busy")
	assert_false(session.use_for(1, 0, 0, 0))
	# Letting go leaves it where it is and frees the hands.
	var left_at: Vector2 = drum.position
	me.intent = MoveIntent.create(EAST)
	_step(1.0)
	assert_false(me.heavy_hands)
	assert_eq(drum.carriers, [] as Array[int])
	assert_eq(drum.position, left_at)
	assert_almost_eq(me.heavy_factor, 1.0, 0.0001)
	assert_eq(UsePlan.actor_reason(me, false, 0, 0), ItemUser.Reason.OK)
	assert_eq(keeper.sent_count, 0, "solo: nothing is sent")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_two_carry_it_at_walking_speed_between_them() -> void:
	_start(2)
	var mate := session.body(2)
	var motor := keeper.lay(MOTOR, Vector2(200, 200))
	me.position = Vector2(194, 200)
	mate.position = Vector2(206, 200)
	_walk(me, Vector2.ZERO)
	_walk(mate, Vector2.ZERO)
	_step(0.1)
	_walk(me, EAST)
	_walk(mate, EAST)
	_step(2.0)
	assert_eq(motor.carriers.size(), 2)
	assert_almost_eq(me.heavy_factor, 1.0, 0.0001)
	assert_almost_eq(me.position.x, 194.0 + 2.0 * MovementModel.WALK_SPEED * 16.0, 0.5, "full walking speed")
	assert_almost_eq(motor.position.x, (me.position.x + mate.position.x) / 2.0, 0.5, "between its carriers")
	# One lets go: the other is alone with it, and slow.
	mate.intent = MoveIntent.create()
	_step(0.2)
	assert_eq(motor.carriers, [1] as Array[int])
	assert_almost_eq(me.heavy_factor, table.row_for(MOTOR).solo_speed_factor, 0.0001)
	assert_false(mate.heavy_hands)
	# A third find cannot be taken by someone whose hands are full.
	var battery := keeper.lay(BATTERY, me.position)
	assert_false(battery.handle.usable_by(me))
	assert_true(battery.handle.usable_by(mate))


func test_water_and_going_down_drop_it() -> void:
	_start()
	var sea := GridTerrain.new()
	sea.default_terrain = DataEnums.Terrain.BEACH
	sea.fill_rect(Rect2i(Vector2i(14, 0), Vector2i(20, 40)), DataEnums.Terrain.SHALLOWS)
	me.terrain = sea
	session.terrain = sea
	var drum := keeper.lay(DRUM, Vector2(200, 200))
	me.position = Vector2(206, 200)
	_walk(me, EAST)
	_step(3.0)
	assert_eq(drum.carriers, [] as Array[int], "in the shallows the drum is let go")
	assert_lt(drum.position.x, 14.0 * 16.0, "and it stays on land")
	assert_false(me.heavy_hands)
	# Downed: the hands open.
	me.position = drum.position + Vector2(-6.0, 0.0)
	me.intent = MoveIntent.create()
	_step(0.1)
	_walk(me, Vector2.ZERO)
	_step(0.2)
	assert_eq(drum.carriers, [1] as Array[int])
	me.set_downed(true)
	_step(0.1)
	assert_eq(drum.carriers, [] as Array[int])
	me.set_downed(false)


# --- worth it -----------------------------------------------------------------------------------

func test_solo_lashes_the_drum_under_the_raft() -> void:
	_start()
	var raft := _raft()
	var recipe := GameState.content.get_entry(&"recipes", TANQUE) as RecipeData
	me.global_position = raft.work_point.global_position
	me.inventory.add(&"rope", 1)
	assert_true(raft.open_job_for(me, recipe))
	raft.job.deposit(me)
	assert_eq(raft.job.missing_items(), {DRUM: 1} as Dictionary[StringName, int], "the rope is in; the drum has to be brought")
	var drum := keeper.lay(DRUM, keeper.to_local(raft.job.global_position) + Vector2(-80.0, 0.0))
	me.position = drum.position + Vector2(6.0, 0.0)
	me.intent = MoveIntent.create()
	_step(0.1)
	_walk(me, EAST)
	_step(6.0)
	assert_true(drum.consumed, "rolled to the job, the drum goes in")
	assert_false(drum.visible)
	assert_false(me.heavy_hands)
	assert_true(raft.job.inputs_complete())
	assert_eq(me.inventory.count_id(DRUM), 0, "never in a pocket")
	# The work: 15 s alone.
	me.intent = MoveIntent.create()
	_step(0.1)
	me.global_position = raft.work_point.global_position
	assert_true(me.crafter.start_work(raft.job))
	me.crafter.advance(recipe.time_s + 1.0)
	assert_true(raft.fittings.has(TANQUE))
	assert_eq(raft.max_integrity, 130.0, "100 and the drum's 30")
	assert_eq(VesselFittings.bonus(raft.fittings), 30.0, "and it rides with the raft at sea")


# el-motor-al-lado: the outboard was dragged up to the raft before anybody opened its job, so nobody
# carries it when the job appears; pressing at the job used to say the motor was missing for ever.
func test_solo_a_motor_left_by_the_raft_goes_in_with_the_press() -> void:
	_start()
	var raft := _raft()
	var recipe := GameState.content.get_entry(&"recipes", FUERA_BORDA) as RecipeData
	var at: Vector2 = raft.work_point.global_position
	me.global_position = at
	me.inventory.add(&"rope", 2)
	var by_it := keeper.lay(MOTOR, keeper.to_local(at) + Vector2(9.0, 0.0))
	var far := keeper.lay(MOTOR, keeper.to_local(at) + Vector2(PlayerBody.HOLD_REACH_PX + 8.0, 0.0))
	var other := keeper.lay(DRUM, keeper.to_local(at) + Vector2(-9.0, 0.0))
	_step(1.0)
	assert_false(by_it.consumed, "it waits for somebody: nobody is carrying it")
	# primero-el-remiendo: choosing the job in the raft's list is a press on it already.
	assert_true(raft.open_job_for(me, recipe))
	assert_true(by_it.consumed, "the choice puts in the ropes and the motor lying there")
	assert_true(raft.job.inputs_complete())
	assert_false(far.consumed, "one out of reach stays where it is")
	assert_false(other.consumed, "and so does a find the job has no use for")
	assert_eq(me.inventory.count_id(MOTOR), 0, "never in a pocket")
	raft.job.interactable.interacted.emit(me)
	me.crafter.advance(recipe.time_s + 1.0)
	assert_true(raft.fittings.has(FUERA_BORDA), "and the next press works it")


func test_a_launch_lays_back_the_motor_a_press_put_in() -> void:
	_start()
	var raft := _raft()
	me.global_position = raft.work_point.global_position
	assert_true(raft.open_job_for(me, GameState.content.get_entry(&"recipes", FUERA_BORDA) as RecipeData))
	keeper.lay(MOTOR, keeper.to_local(raft.work_point.global_position))
	assert_eq(raft.job.deposit(me), 1)
	assert_eq(raft.job.deposit(me), 0, "one motor is all it takes")
	raft.end_job()
	assert_eq(keeper.loads_near(raft.work_point.global_position, MOTOR, 16.0).size(), 1, "it lies by the raft again")


func test_a_press_leaves_the_find_in_somebody_elses_hands() -> void:
	_start(2)
	var raft := _raft()
	var at: Vector2 = raft.work_point.global_position
	var mate: PlayerBody = null
	for peer: int in session.peer_ids():
		if session.body(peer) != me:
			mate = session.body(peer)
	me.global_position = at
	mate.global_position = at + Vector2(10.0, 0.0)
	var motor := keeper.lay(MOTOR, keeper.to_local(at) + Vector2(8.0, 0.0))
	assert_true(keeper.take(motor, mate))
	assert_true(raft.open_job_for(me, GameState.content.get_entry(&"recipes", FUERA_BORDA) as RecipeData))
	assert_eq(raft.job.deposit(me), 0, "my press takes nothing out of their hands")
	assert_false(motor.consumed)
	assert_eq(raft.job.deposit(mate), 1, "theirs puts it in")
	assert_true(motor.consumed)
	assert_false(mate.heavy_hands)


func test_a_launch_lays_the_drum_back_by_the_raft() -> void:
	_start()
	var raft := _raft()
	var recipe := GameState.content.get_entry(&"recipes", TANQUE) as RecipeData
	me.global_position = raft.work_point.global_position
	assert_true(raft.open_job_for(me, recipe))
	assert_true(raft.job.take_unit(DRUM, me))
	assert_false(raft.job.take_unit(DRUM, me), "one drum is all it takes")
	raft.end_job()
	assert_eq(me.inventory.count_id(DRUM), 0)
	var back := keeper.loads_near(raft.work_point.global_position, DRUM, 16.0)
	assert_eq(back.size(), 1, "the drum lies by the raft again")
	assert_false(back[0].consumed)


func test_a_find_left_by_the_raft_rides_to_the_next_island() -> void:
	_start()
	var raft := _raft()
	var second := keeper.lay(MOTOR, raft.position + Vector2(0.0, 28.0))
	var near := keeper.lay(BATTERY, raft.position + Vector2(0.0, 20.0))
	var far := keeper.lay(DRUM, raft.position + Vector2(200.0, 0.0))
	keeper.load_cargo(raft)
	assert_true(near.consumed, "the one beside the raft is aboard")
	assert_false(second.consumed, "the raft takes one")
	assert_false(far.consumed)
	# The next island: it lies beside the raft site.
	session.remove_child(keeper)
	keeper.queue_free()
	var built := IslandLayout.build(SANDBAR)
	var next := HeavyLoads.furnish(session, built, SANDBAR, 4)
	assert_eq(next.loads.size(), 1)
	assert_eq(next.loads[0].item_id, BATTERY)
	var site: Vector2 = IslandLayout.cell_center(built.raft_site)
	assert_lte(next.loads[0].position.distance_to(site), 40.0, "by the raft site")
	assert_false(session.has_meta(HeavyLoads.CARGO_META), "unloaded once")
	keeper = next


func test_a_split_partys_second_raft_adds_its_find() -> void:
	_start()
	var raft := _raft()
	keeper.lay(BATTERY, raft.position + Vector2(20.0, 0.0))
	keeper.load_cargo(raft)
	keeper.lay(MOTOR, raft.position + Vector2(20.0, 0.0))
	keeper.load_cargo(raft)
	assert_eq((session.get_meta(HeavyLoads.CARGO_META) as Dictionary)["items"], [BATTERY, MOTOR] as Array[StringName], "the first one is still aboard")


func test_a_favour_finds_and_takes_what_was_brought() -> void:
	_start()
	var battery := keeper.lay(BATTERY, Vector2(300, 300))
	keeper.lay(MOTOR, Vector2(300, 310))
	assert_eq(keeper.loads_near(Vector2(304, 300), BATTERY, 32.0), [battery] as Array[HeavyLoad])
	assert_eq(keeper.loads_near(Vector2(600, 300), BATTERY, 32.0).size(), 0)
	assert_true(keeper.consume(battery))
	assert_false(keeper.consume(battery), "once")
	assert_eq(keeper.loads_near(Vector2(304, 300), BATTERY, 32.0).size(), 0)
	assert_false(battery.handle.usable_by(me))


# --- what a client accepts ----------------------------------------------------------------------

func test_a_clients_copy_takes_only_well_formed_finds() -> void:
	_start()
	var drum := keeper.lay(DRUM, Vector2(200, 200))
	keeper.apply_load(0, DRUM, Vector2(260, 200), PackedInt32Array([1]), false)
	assert_eq(drum.position, Vector2(260, 200), "a jump beyond the snap distance")
	assert_true(me.heavy_hands, "the client slows its own carrier")
	keeper.apply_load(0, MOTOR, Vector2(0, 0), PackedInt32Array(), false)
	assert_eq(drum.position, Vector2(260, 200), "another item under the same index is dropped")
	keeper.apply_load(5, DRUM, Vector2(0, 0), PackedInt32Array(), false)
	keeper.apply_load(1, &"plastic_jug", Vector2(0, 0), PackedInt32Array(), false)
	keeper.apply_load(1, DRUM, Vector2(INF, 0), PackedInt32Array(), false)
	keeper.apply_load(0, DRUM, Vector2(0, 0), PackedInt32Array([1, 2, 3]), false)
	assert_eq(keeper.loads.size(), 1)
	keeper.apply_load(1, BATTERY, Vector2(50, 50), PackedInt32Array(), false)
	assert_eq(keeper.loads.size(), 2, "the next index adds a find the host laid")
	keeper.apply_load(0, DRUM, Vector2(260, 200), PackedInt32Array(), true)
	assert_true(drum.consumed)
	assert_false(me.heavy_hands)


# la-que-falta: the find by the job goes in with the press, so the press is the job's and not the rope's.
func test_solo_a_job_with_its_motor_beside_it_keeps_the_press() -> void:
	_start()
	var raft := _raft()
	var at: Vector2 = raft.work_point.global_position
	me.global_position = at
	assert_true(raft.open_job_for(me, GameState.content.get_entry(&"recipes", FUERA_BORDA) as RecipeData))
	assert_true(raft.job.waits_for_more(me))
	keeper.lay(MOTOR, keeper.to_local(at) + Vector2(9.0, 0.0))
	assert_false(raft.job.waits_for_more(me), "the motor lying there goes in")
	assert_eq(raft.job.deposit(me), 1)
	assert_true(raft.job.waits_for_more(me), "now it is the ropes it lacks")

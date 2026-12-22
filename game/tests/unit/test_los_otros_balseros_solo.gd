extends GutTest
## los-otros-balseros with exactly 1 player, offline (no hosting, no port, no second peer), through the
## shell, on the coast cay with the camp pinned: who stands there and the pile, the call at first sight,
## the trade, the rope for a tube, the mates' trips (a palm's coconut, the island's driftwood, never a
## player's own, never under their nose), the robbery, and what they remember on the next island. The
## keeper is stepped by hand.

const GROUP: StringName = &"otros_balseros"
const PIECE: StringName = &"balseros_camp"
const ROBBED: StringName = &"balseros_robados"
const TUBE: StringName = &"inner_tube"
const COCO: StringName = &"coco"
const WOOD: StringName = &"driftwood"
const TILE: float = 16.0

var rig: PeopleRig
var shell: GameShell
var keeper: NpcKeeper
var group: BalserosKeeper
var data: BalserosData = BalserosData.of(GROUP)
var body: PlayerBody


func before_each() -> void:
	rig = PeopleRig.new(self, "test_los_otros_balseros_solo")
	rig.before()


func after_each() -> void:
	SetPieceSites.hold_off()
	rig.after()


# On the coast cay with the camp there, by day, the player out of everybody's sight.
func _land(stands: bool = true) -> void:
	SetPieceSites.pin(PIECE, stands)
	shell = rig.shell()
	body = shell.session.body(1)
	keeper = NpcKeeper.of(shell.session)
	group = keeper.balseros
	group.set_physics_process(false)
	await rig.go_to(shell, 2)
	body.set_physics_process(false)
	WeatherManager.sky.start_at(120.0)
	WeatherManager.stop()
	_away()


func _away() -> void:
	body.global_position = Vector2(-4000.0, -4000.0)


func _goods() -> Dictionary[StringName, int]:
	return group.pile_of(GROUP).goods


# Steps the group until its mate is home again, or `limit_s` passes.
func _one_trip(limit_s: float = 200.0) -> void:
	var camp := group.camp_of(GROUP)
	camp.wait_s = 0.0
	group.step(0.1)
	var spent: float = 0.0
	while camp.trip != null and spent < limit_s:
		group.step(0.5)
		spent += 0.5


# Every palm down to its last coconut and nothing of the island's on the ground, but what `keep` says.
func _strip_island() -> void:
	for palm: Palm in shell.island.palms:
		palm.coconuts = mini(palm.coconuts, 1)
	for lying: WorldItem in shell.island.laid_pickups():
		if data.gather_items.has(lying.item_id):
			lying.count = 0


func test_the_camp_stands_with_its_people_and_its_pile() -> void:
	await _land()
	var lead := keeper.body_of(GROUP)
	assert_not_null(lead, "the one who talks")
	var camp := group.camp_of(GROUP)
	assert_eq(camp.looks, data.mates(shell.travel.run_seed(), GROUP), "the run's own people")
	assert_between(camp.looks.size(), 1, 2)
	for at: int in camp.looks.size():
		var mate := group.mate_of(GROUP, at)
		assert_not_null(mate)
		assert_lte(mate.position.length(), data.camp_tiles * TILE + 0.1, "beside the camp")
		assert_true(shell.island.built.terrain.terrain_at(CreatureNav.cell_of(mate.global_position)) in NpcPlacement.DRY, "on dry ground")
	assert_eq(_goods(), {TUBE: 2, COCO: 2, WOOD: 2} as Dictionary[StringName, int], "what they have")
	assert_true(group.pile_of(GROUP).enabled)
	var pile_px: Vector2 = group.pile_of(GROUP).global_position
	for cell: Vector2i in [shell.island.built.workbench, shell.island.built.raft_site, RumboKeeper.cell_on(shell.travel)]:
		assert_gte(IslandLayout.cell_center(cell).distance_to(pile_px), BalserosKeeper.PILE_CLEAR_TILES * TILE, "out of the way of what else stands there")
	var ground: DataEnums.Terrain = shell.island.built.terrain.terrain_at(CreatureNav.cell_of(lead.global_position))
	assert_true(ground in [DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE], "on the sand")
	await rig.go_to(shell, 3)
	assert_eq(group.camp_of(GROUP) != null, keeper.body_of(GROUP) != null, "the next island has its own camp or none")


func test_no_camp_when_the_dice_say_no() -> void:
	await _land(false)
	assert_null(keeper.body_of(GROUP))
	assert_null(group.camp_of(GROUP))
	group.step(1.0)


func test_they_call_once_when_they_see_you() -> void:
	await _land()
	keeper.last_call = &""
	group.step(0.1)
	assert_eq(keeper.last_call, &"", "nobody in sight")
	body.global_position = keeper.body_of(GROUP).global_position + Vector2(TILE, 0.0)
	group.step(0.1)
	assert_eq(keeper.last_call, &"otros_balseros_call_hail_1")
	keeper.last_call = &""
	group.step(0.1)
	assert_eq(keeper.last_call, &"", "once an island")


func test_a_trade_comes_out_of_the_pile() -> void:
	await _land()
	PeopleRig.talk(shell, GROUP)
	PeopleRig.empty_hands(body)
	PeopleRig.hold(body, &"rope", 10)
	keeper.trade.advance(10.0)
	keeper.trade.ask(String(GROUP), 0, "rope")
	assert_eq(keeper.trade.last_answer, TradeRules.Answer.OK)
	assert_eq(body.inventory.count_id(TUBE), 1)
	assert_eq(_goods().get(TUBE, 0), 1, "the pile has one tube less")


func test_the_rope_for_a_tube() -> void:
	await _land()
	PeopleRig.empty_hands(body)
	PeopleRig.talk(shell, GROUP)
	body.inventory.add(&"rope", 2)
	body.meters.add(DataEnums.Meter.MORALE, -30.0)
	var before: float = body.meters.value(DataEnums.Meter.MORALE)
	var heard := PeopleRig.talk(shell, GROUP)
	assert_true(heard.has(&"otros_balseros_balseros_la_soga_done_1"), "%s" % [heard])
	assert_eq(body.inventory.count_id(&"rope"), 0)
	assert_eq(body.inventory.count_id(TUBE), 1)
	assert_almost_eq(body.meters.value(DataEnums.Meter.MORALE), before + 10.0, 0.01)
	assert_true(shell.session.run_record.has_flag(&"balseros_ayudados"))
	assert_eq(keeper.trade.wariness_of(GROUP), 0.0, "friends now")
	assert_eq(_goods().get(TUBE, 0), 2, "the reward is not off the pile")


func test_a_mate_brings_a_coconut_and_leaves_the_last() -> void:
	await _land()
	_strip_island()
	var palm: Palm = shell.island.palms[-1]
	palm.coconuts = 2
	await _one_trip()
	assert_eq(palm.coconuts, 1, "one coconut less")
	assert_eq(_goods().get(COCO, 0), 3, "and one more in the pile")
	await _one_trip()
	assert_eq(palm.coconuts, 1, "never the last one")
	assert_eq(_goods().get(COCO, 0), 3)


func test_a_mate_takes_the_islands_driftwood_and_not_yours() -> void:
	await _land()
	var wood: WorldItem = null
	for lying: WorldItem in shell.island.laid_pickups():
		if lying.item_id == WOOD:
			wood = lying
	assert_not_null(wood, "the coast cay lays driftwood")
	_strip_island()
	wood.count = 4
	var yours := shell.session.spawn_pickup(WOOD, 1, group.camp_of(GROUP).pile + Vector2(TILE, 0.0))
	assert_false(shell.island.laid_pickups().has(yours))
	# Moved within their reach, wherever the flotsam lies on this cay.
	var camp := group.camp_of(GROUP)
	for cell: Vector2i in shell.island.built.reachable_from(shell.island.built.landing_cells()[0]):
		var at: Vector2 = IslandLayout.cell_center(cell)
		if at.distance_to(camp.spots[0]) > 4.0 * TILE and at.distance_to(camp.spots[0]) < 7.0 * TILE:
			wood.global_position = shell.session.to_global(at)
			break
	await _one_trip()
	assert_eq(wood.count, 3)
	assert_eq(_goods().get(WOOD, 0), 3)
	assert_eq(yours.count, 1, "what you put down stays yours")
	await _one_trip()
	assert_eq(wood.count, 3, "three stay for the one of you")
	var data := group.balseros_of(GROUP)
	var keeps: int = data.ground_keeps_each
	data.ground_keeps_each = 0
	wood.count = 1
	await _one_trip()
	data.ground_keeps_each = keeps
	assert_true(wood.is_queued_for_deletion(), "a last piece goes with the pick-up")
	assert_eq(_goods().get(WOOD, 0), 4)
	await _one_trip()
	assert_eq(yours.count, 1)


func test_standing_by_it_keeps_it() -> void:
	await _land()
	_strip_island()
	var palm: Palm = shell.island.palms[-1]
	palm.coconuts = 2
	var camp := group.camp_of(GROUP)
	camp.wait_s = 0.0
	group.step(0.1)
	assert_not_null(camp.trip, "a mate sets out")
	body.global_position = palm.global_position + Vector2(TILE, 0.0)
	while camp.trip != null:
		group.step(0.5)
	assert_eq(palm.coconuts, 2, "you were standing there")
	assert_eq(_goods().get(COCO, 0), 2)
	camp.wait_s = 0.0
	group.step(0.1)
	assert_null(camp.trip, "and it does not set out while you do")


func test_they_stop_at_their_fill_and_rest_by_night() -> void:
	await _land()
	_strip_island()
	var palm: Palm = shell.island.palms[-1]
	palm.coconuts = 9
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	WeatherManager.stop()
	await _one_trip()
	assert_eq(palm.coconuts, 9, "nobody walks by night")
	WeatherManager.sky.start_at(120.0)
	WeatherManager.stop()
	for trip: int in 5:
		await _one_trip()
	assert_eq(palm.coconuts, 9 - data.gather_most, "three a stay")


func test_the_robbery() -> void:
	await _land()
	PeopleRig.empty_hands(body)
	var pile := group.pile_of(GROUP)
	body.global_position = pile.global_position
	var before: float = body.meters.value(DataEnums.Meter.MORALE)
	pile.use(body)
	assert_eq([body.inventory.count_id(TUBE), body.inventory.count_id(COCO), body.inventory.count_id(WOOD)], [2, 2, 2], "all of it")
	assert_almost_eq(body.meters.value(DataEnums.Meter.MORALE), before - 20.0, 0.01)
	assert_true(shell.session.run_record.has_flag(ROBBED))
	assert_false(pile.enabled or pile.visible, "nothing left")
	assert_eq(keeper.last_call, &"otros_balseros_call_robbed_1")
	assert_false(group.last_notice.is_empty())
	assert_false(group.rob(GROUP, body), "once")
	var heard := PeopleRig.talk(shell, GROUP)
	assert_true(String(heard[0]).contains("robbed_talk"), "%s" % [heard])
	assert_true(keeper.trade_closed(GROUP))
	body.inventory.add(&"rope", 2)
	assert_eq(keeper.prompt_for(GROUP, body, "es"), "Hablar con los balseros", "and take no rope from you")
	PeopleRig.talk(shell, GROUP)
	assert_eq(body.inventory.count_id(&"rope"), 2)


func test_what_was_bought_is_not_robbed_again_and_what_does_not_fit_lies_there() -> void:
	await _land()
	PeopleRig.talk(shell, GROUP)
	PeopleRig.empty_hands(body)
	PeopleRig.hold(body, &"rope", 10)
	keeper.trade.advance(10.0)
	keeper.trade.ask(String(GROUP), 0, "rope")
	PeopleRig.empty_hands(body)
	for slot: int in body.inventory.slots.size():
		body.inventory.add(&"machete", 1)
	var held: int = body.inventory.count_id(TUBE)
	group.rob(GROUP, body)
	var lying: int = 0
	for entity: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var item := entity.get_parent() as WorldItem
		if item != null and item.item_id == TUBE and item.global_position.distance_to(group.pile_of(GROUP).global_position) < TILE * 2.0:
			lying += item.count
	assert_eq(lying + body.inventory.count_id(TUBE) - held, 1, "one tube was left to rob")


func test_they_remember_on_the_next_island() -> void:
	await _land()
	group.rob(GROUP, body)
	await rig.go_to(shell, 3)
	_away()
	assert_not_null(keeper.body_of(GROUP), "the same people, one island on")
	assert_false(group.pile_of(GROUP).enabled, "they keep nothing in sight")
	keeper.last_call = &""
	body.global_position = keeper.body_of(GROUP).global_position + Vector2(TILE, 0.0)
	group.step(0.1)
	assert_eq(keeper.last_call, &"otros_balseros_call_thieves_1")
	await rig.go_to(shell, 4)
	assert_null(keeper.body_of(GROUP), "two islands a run at most")

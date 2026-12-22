extends GutTest
## lo-que-traia: what an item carries with it (uses, freshness, a sealed bundle, its worn place, a
## trap's night) stays with it, and a body that is down crafts nothing. Exactly 1 player, offline,
## but for the ánima's nudge, which needs a second one.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const HOME: Vector2 = Vector2(200.0, 200.0)
const LOW_S: float = 100.0
const REEFS: int = 12
const REEF_INDEX: int = 4
const BELT: StringName = &"military_belt"
const JABA: StringName = &"jaba_amarrada"

var session: CoopSession
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(HOST)
	_still(me)
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _still(body: PlayerBody) -> void:
	body.player_input.enabled = false
	body.auto_advance = false
	body.position = HOME


func _stack(id: StringName, count: int) -> InventorySlot:
	var stack := InventorySlot.new()
	stack.item_id = id
	stack.count = count
	return stack


func _wear_belt() -> void:
	me.inventory.add(BELT, 1)
	assert_true(me.inventory.wear(0))


func _laid(id: StringName) -> WorldItem:
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == id:
			return item
	return null


# --- 1: opening a bundle with the belt on --------------------------------------------------------

func test_solo_opens_a_bundle_with_the_belt_worn() -> void:
	for id: StringName in [JABA, &"nevera_cerrada"] as Array[StringName]:
		for filled: int in [0, 11, 12]:
			var bag := Inventory.new()
			add_child_autofree(bag)
			bag.add(BELT, 1)
			bag.wear(0)
			var inside: Array[InventorySlot] = [_stack(&"rope", 1), _stack(&"nails", 1), _stack(&"machete", 1)]
			assert_true(bag.add_bundle(id, inside))
			for i: int in filled:
				bag.slots[2 + i].item_id = &"snare"
				bag.slots[2 + i].count = 1
			var room: int = bag.bundle_room(1)
			assert_eq(bag.slots.size(), 14, "asking changes nothing")
			assert_eq(bag.slots[1].bundle.size(), 3, "asking changes nothing")
			assert_eq(room, bag.open_bundle(1), "%s with %d slots filled" % [id, filled])
			if filled == 0:
				assert_eq(room, 3)


# --- 2: the chamber's flood ----------------------------------------------------------------------

func _chamber_keeper() -> TideKeeper:
	var tide: TideTuning = TideTuning.standard()
	for run_seed: int in range(1, REEFS + 1):
		var built := IslandLayout.build(IslandGenerator.generate(run_seed, REEF_INDEX, ReefSamples.chain()).layout)
		if TideBand.chamber(built, tide, 7).is_empty():
			continue
		session.terrain = built.terrain
		me.terrain = built.terrain
		var keeper := TideKeeper.new()
		keeper.name = TideKeeper.NAME
		session.add_child(keeper)
		keeper.setup(session, built, 7)
		return keeper
	return null


# The player stands in the chamber holding slot 0 when the tide turns, and the water's roll is a hit.
func _flood(keeper: TideKeeper) -> void:
	session.climate.time_of_day_s = LOW_S
	keeper.step()
	me.position = IslandLayout.cell_center(keeper.chamber[0])
	me.held_slot = 0
	keeper.roll = func() -> float: return 0.0
	watch_signals(keeper)
	session.climate.time_of_day_s = keeper.tuning.turns_s[1] + 0.5
	keeper.step()
	assert_signal_emitted(keeper, "caught")


func test_solo_the_flood_leaves_a_sealed_bundle_in_the_hand() -> void:
	var keeper := _chamber_keeper()
	assert_not_null(keeper)
	me.inventory.add_bundle(JABA, [_stack(&"rope", 3)] as Array[InventorySlot])
	_flood(keeper)
	assert_eq(me.inventory.slots[0].item_id, JABA)
	assert_eq(me.inventory.slots[0].bundle.size(), 1, "with what is inside")
	assert_null(_laid(JABA), "no empty jaba floating")


func test_solo_the_flood_leaves_worn_gear_on_the_body() -> void:
	var keeper := _chamber_keeper()
	_wear_belt()
	_flood(keeper)
	assert_true(me.inventory.slots[0].worn)
	assert_null(_laid(BELT))


func test_solo_the_flood_keeps_a_tools_uses_and_foods_rot() -> void:
	var keeper := _chamber_keeper()
	me.inventory.add(&"machete", 1, 2)
	_flood(keeper)
	var lying := _laid(&"machete")
	assert_not_null(lying)
	assert_eq(lying.uses_left, 2)


func test_solo_the_flood_keeps_food_rotten() -> void:
	var keeper := _chamber_keeper()
	me.inventory.add(&"crab_raw", 1, -1, 0.0)
	_flood(keeper)
	var lying := _laid(&"crab_raw")
	assert_not_null(lying)
	assert_eq(lying.spoil_left_s, 0.0)


# --- 3: the ánima's nudge ------------------------------------------------------------------------

func _dead_teammate() -> void:
	session._add_player(TITA)
	_still(session.body(TITA))
	session.body(TITA).meters._die(DeathCause.OTHER)


func _nudge(item: WorldItem) -> WorldItem:
	var from: Vector2 = item.position
	assert_false(session.anima.answer(session, TITA, Anima.Act.NUDGE, from, 100.0).is_empty())
	var moved := _laid(item.item_id)
	assert_not_null(moved)
	assert_ne(moved.position, from, "it moved")
	return moved


func test_a_nudged_snare_goes_on_counting_its_night() -> void:
	_dead_teammate()
	var snare: WorldItem = session.spawn_pickup(&"snare", 1, HOME + Vector2(48.0, 0.0))
	var keeper := TrapKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.add_trap(snare, 1.5)
	var trap: TrapKeeper.SetTrap = keeper.trap_of(snare)
	trap.night_s = 40.0
	trap.seen.append(&"land_crab")
	var moved := _nudge(snare)
	assert_eq(keeper.traps().size(), 1)
	trap = keeper.trap_of(moved)
	assert_not_null(trap, "the moved snare is the trap")
	if trap == null:
		return
	assert_eq(trap.night_s, 40.0)
	assert_eq(trap.seen, [&"land_crab"] as Array[StringName])
	assert_eq(trap.luck, 1.5)


func test_a_nudge_does_not_freshen_rotten_food() -> void:
	_dead_teammate()
	var crab: WorldItem = session.spawn_pickup(&"crab_raw", 1, HOME + Vector2(48.0, 0.0))
	crab.spoil_left_s = 0.0
	assert_eq(_nudge(crab).spoil_left_s, 0.0)


# --- 4: what falls out when the belt leaves ------------------------------------------------------

# Belt in slot 0 and every other pocket filled; `last` sits in the last one. Then the belt goes.
func _give_away_the_belt(last: InventorySlot) -> void:
	_wear_belt()
	for i: int in range(1, me.inventory.slots.size() - 1):
		me.inventory.slots[i] = _stack(&"snare", 1)
	me.inventory.slots[me.inventory.slots.size() - 1] = last
	var other := Inventory.new()
	add_child_autofree(other)
	assert_true(me.inventory.hand_unit(0, other))
	assert_eq(me.inventory.slots.size(), 12)


func test_a_tool_that_falls_keeps_its_uses() -> void:
	var machete := _stack(&"machete", 1)
	machete.uses_left = 2
	_give_away_the_belt(machete)
	var lying := _laid(&"machete")
	assert_not_null(lying)
	assert_eq(lying.uses_left, 2)


func test_rotten_food_that_falls_stays_rotten() -> void:
	var crab := _stack(&"crab_raw", 1)
	crab.spoil_left_s = 0.0
	_give_away_the_belt(crab)
	var lying := _laid(&"crab_raw")
	assert_not_null(lying)
	assert_eq(lying.spoil_left_s, 0.0)


func test_a_bundle_stays_sealed_and_carried_and_a_loose_stack_falls() -> void:
	var jaba := _stack(JABA, 1)
	jaba.bundle = [_stack(&"rope", 2)] as Array[InventorySlot]
	_give_away_the_belt(jaba)
	var kept: Array[InventorySlot] = me.inventory.slots.filter(func(slot: InventorySlot) -> bool: return slot.item_id == JABA)
	assert_eq(kept.size(), 1, "the jaba is still carried")
	if not kept.is_empty():
		assert_eq(kept[0].bundle.size(), 1, "with what is inside")
	assert_null(_laid(JABA))
	assert_null(_laid(&"rope"), "nothing came out of it")
	assert_not_null(_laid(&"snare"), "a loose stack fell instead")


func test_with_every_pocket_a_bundle_one_is_laid_as_what_it_holds() -> void:
	_wear_belt()
	for i: int in range(1, me.inventory.slots.size()):
		var jaba := _stack(JABA, 1)
		jaba.bundle = [_stack(&"rope", 1)] as Array[InventorySlot]
		me.inventory.slots[i] = jaba
	var last: InventorySlot = me.inventory.slots[13]
	last.bundle[0] = _stack(&"machete", 1)
	last.bundle[0].uses_left = 2
	var other := Inventory.new()
	add_child_autofree(other)
	assert_true(me.inventory.hand_unit(0, other))
	assert_null(_laid(JABA), "no empty jaba that never opens")
	assert_not_null(_laid(&"cloth"), "what opening it leaves")
	var lying := _laid(&"machete")
	assert_not_null(lying)
	assert_eq(lying.uses_left, 2)


# --- 5: a bench craft under way ------------------------------------------------------------------

func _start_bench_craft() -> void:
	var bench := Workbench.new()
	bench.name = "Bench"
	session.add_child(bench)
	bench.global_position = me.global_position
	var recipe := RecipeData.new()
	recipe.id = &"fixture_midway"
	recipe.station = RecipeData.Station.WORKBENCH
	recipe.inputs = {&"driftwood": 1} as Dictionary[StringName, int]
	recipe.time_s = 1.0
	recipe.output_item_id = &"dry_grass"
	me.crafter.register(recipe)
	me.inventory.add(&"driftwood", 1)
	assert_true(session.craft_for(HOST, recipe.id, NodePath("Bench")))
	me.crafter.advance(0.5)


func _assert_nothing_made() -> void:
	me.crafter.advance(1.0)
	assert_false(me.crafter.is_crafting())
	assert_eq(me.inventory.count_id(&"driftwood"), 1, "nothing consumed")
	assert_eq(me.inventory.count_id(&"dry_grass"), 0)


func test_solo_a_last_stand_ends_a_bench_craft() -> void:
	_start_bench_craft()
	me.meters.health = 0.0
	me.meters.last_stand = true
	me.meters.downed = true
	_assert_nothing_made()


func test_a_downed_captive_or_dead_body_finishes_no_bench_craft() -> void:
	for state: StringName in [&"downed", &"captive", &"dead"] as Array[StringName]:
		for slot: InventorySlot in me.inventory.slots:
			slot.clear()
		me.meters.downed = false
		me.captive = false
		_start_bench_craft()
		match state:
			&"downed":
				me.meters.downed = true
			&"captive":
				me.captive = true
			&"dead":
				me.meters.dead = true
		_assert_nothing_made()
		session.get_node("Bench").free()

extends GutTest
## desbaratar (crafting-inventory "Taking a structure down", "Packed kit"), with exactly 1 player,
## offline (no hosting, no port, no second peer): a lone player holds interact on an empty rain
## catcher for the recipe's 3 s and has its packed kit; a catcher holding water gives the water
## first; a kit that does not fit lies on the catcher's cell; the kit goes up again in 1 s on open
## ground with no bench and catches rain; and taken apart it leaves the tarp and two of its four
## sticks. The body is stepped by hand, so the times are exact.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const CATCHER: StringName = &"rain_catcher"
const KIT: StringName = &"rain_catcher_kit"
const STEP_S: float = 0.1

var session: CoopSession
var me: PlayerBody
var recipe: RecipeData
var kit_recipe: RecipeData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	recipe = GameState.content.get_entry(&"recipes", CATCHER) as RecipeData
	kit_recipe = GameState.content.get_entry(&"recipes", KIT) as RecipeData
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _catcher_at(at: Vector2) -> RainCatcher:
	var made := session.spawn_structure(recipe, at) as RainCatcher
	made.set_physics_process(false)
	return made


func _catchers() -> Array[RainCatcher]:
	var found: Array[RainCatcher] = []
	for node: Node in session.entities.get_children():
		if node is RainCatcher and not node.is_queued_for_deletion():
			found.append(node as RainCatcher)
	return found


func _hold(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(STEP_S)
		me.crafter.ground_point._physics_process(STEP_S)


func _let_go() -> void:
	me.intent = MoveIntent.create()
	me.advance(STEP_S)
	me.crafter.ground_point._physics_process(STEP_S)


func _laid() -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion():
			found[item.item_id] = found.get(item.item_id, 0) + item.count
	return found


func test_the_rule_is_data() -> void:
	assert_eq(recipe.dismantle_s, 3.0)
	assert_eq(recipe.dismantle_returns, {KIT: 1} as Dictionary[StringName, int])
	assert_true(SitePlacer.grounds(kit_recipe), "the kit is set up on the ground, with no bench")
	assert_false(SitePlacer.places(kit_recipe), "and never listed at one")
	assert_eq(kit_recipe.time_s, 1.0)
	assert_eq(kit_recipe.inputs, {KIT: 1} as Dictionary[StringName, int])
	assert_eq(kit_recipe.produces_item_id, recipe.produces_item_id, "the same catcher")
	var fire := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	assert_eq(fire.dismantle_s, 0.0, "a structure with no rule is never taken down")
	var kit := GameState.content.get_entry(&"items", KIT) as ItemData
	assert_eq(kit.uses.size(), 1)
	assert_eq(kit.uses[0].action, ItemUseData.UseAction.TAKE_APART)
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("rain_catcher"), line)


func test_solo_takes_an_empty_catcher_down_for_its_kit() -> void:
	var catcher := _catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	_let_go()
	var point := catcher.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	assert_true(point.usable_by(me))
	assert_eq(point.hold_time_for(me), 3.0)
	assert_eq(point.prompt_target(me, "es"), "Recogedor de lluvia")
	_hold(2.9)
	assert_eq(_catchers().size(), 1, "still up at 2.9 s")
	assert_eq(me.inventory.count_id(KIT), 0)
	_hold(0.1)
	assert_eq(_catchers().size(), 0, "down at 3 s")
	assert_eq(me.inventory.count_id(KIT), 1, "the kit is theirs")
	assert_eq(me.inventory.count_id(&"tarp"), 0, "the tarp is in the kit, not loose")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")


func test_letting_go_early_changes_nothing() -> void:
	_catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	_let_go()
	_hold(2.0)
	_let_go()
	_hold(2.0)
	assert_eq(_catchers().size(), 1)
	assert_eq(me.inventory.count_id(KIT), 0)


func test_a_catcher_with_water_gives_the_water_first() -> void:
	var catcher := _catcher_at(Vector2(200, 200))
	catcher.cups = 1
	me.position = Vector2(192, 200)
	_let_go()
	var point := catcher.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	assert_false(point.usable_by(me), "not while it holds water")
	_hold(0.1)
	assert_eq(me.inventory.count_id(&"rain_cup"), 1, "the press took the water")
	assert_eq(_catchers().size(), 1)
	_let_go()
	_hold(3.0)
	assert_eq(_catchers().size(), 0)
	assert_eq(me.inventory.count_id(KIT), 1)


func test_a_kit_that_does_not_fit_lies_where_the_catcher_stood() -> void:
	_catcher_at(Vector2(200, 200))
	me.inventory.add(&"tire", 7)
	assert_eq(me.inventory.add(KIT, 1), 0, "28 of 30 carried: no room for a kit of 4")
	me.position = Vector2(192, 200)
	_let_go()
	_hold(3.0)
	assert_eq(_catchers().size(), 0)
	assert_eq(me.inventory.count_id(KIT), 0)
	assert_eq(_laid().get(KIT, 0), 1)


func test_a_downed_player_takes_nothing_down() -> void:
	var catcher := _catcher_at(Vector2(200, 200))
	me.position = Vector2(192, 200)
	me.downed = true
	assert_false((catcher.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle).take_down(me))
	assert_eq(_catchers().size(), 1)


func test_solo_sets_the_kit_up_in_a_second_and_it_catches_rain() -> void:
	me.inventory.add(KIT, 1)
	me.position = Vector2(400, 400)
	_let_go()
	assert_eq(me.crafter.ground_recipe(me.position), kit_recipe)
	assert_eq(me.crafter.ground_point.hold_time_for(me), 1.0)
	_hold(0.9)
	assert_eq(_catchers().size(), 0, "not yet at 0.9 s")
	_hold(0.1)
	assert_eq(_catchers().size(), 1, "up at 1 s")
	assert_eq(me.inventory.count_id(KIT), 0, "the kit went into it")
	var catcher := _catchers()[0]
	catcher.set_physics_process(false)
	catcher.climate = ClimateState.new()
	catcher.climate.weather_id = &"squall"
	for i: int in 301:
		catcher.advance(STEP_S)
	assert_eq(catcher.cups, 1, "30 s of squall fill it")
	# And it comes down again, as a kit.
	me.position = catcher.position + Vector2(-8.0, 0.0)
	_let_go()
	me.inventory.add(&"rain_cup", 0)
	catcher.cups = 0
	_hold(3.0)
	assert_eq(_catchers().size(), 0)
	assert_eq(me.inventory.count_id(KIT), 1)


func test_taking_the_kit_apart_leaves_the_tarp_and_two_sticks() -> void:
	me.inventory.add(KIT, 1)
	var slot: int = 0
	assert_eq(me.inventory.slots[slot].item_id, KIT)
	assert_true(ItemUser.use(me, slot, 0))
	assert_eq(me.inventory.count_id(KIT), 0)
	assert_eq(me.inventory.count_id(&"tarp"), 1, "the tarp for the sail or the toldo")
	assert_eq(me.inventory.count_id(&"driftwood"), 2, "two of the four sticks survive")


func test_el_polvo_what_does_not_fit_is_thrown_out_of_the_wreck_in_a_puff() -> void:
	var catcher := _catcher_at(Vector2(200, 200))
	var stood: Vector2 = catcher.position
	me.inventory.add(&"tire", 7)
	me.position = Vector2(192, 200)
	_let_go()
	_hold(3.0)
	var kit: WorldItem = null
	for node: Node in session.pickups.get_children():
		if node is WorldItem and (node as WorldItem).item_id == KIT:
			kit = node as WorldItem
	assert_not_null(kit)
	assert_almost_eq(kit.position.distance_to(stood), Creature.LOOT_THROW_PX, 0.5, "a short throw out, under a tile")
	var puffs: int = 0
	for node: Node in session.get_children():
		if node is DeathPuff:
			puffs += 1
	assert_eq(puffs, 1, "a puff of dust where it stood")

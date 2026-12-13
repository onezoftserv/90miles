extends GutTest
## los-erizos (creatures-ai "Static hazard"), with exactly 1 player, offline: a field of sea urchins
## sits still in the reef shallows and pricks whoever stands or wades on it (damage and bleeding), once
## per bristle; a swimmer passes over it; worn tire sandals stop the prick (its ITEM_WORN → NEGATE
## counter), sandals in the bag do not. The sandals are made at the bench of a tire and a rope, and
## Ramón sells the tire.

var rig: CreatureRig
var data: CreatureData


func before_each() -> void:
	NetManager.start_solo()
	rig = CreatureRig.make(self)
	data = GameState.content.get_entry(&"creatures", &"erizos") as CreatureData


func after_each() -> void:
	NetManager.leave()


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


func test_the_numbers_are_data() -> void:
	assert_not_null(data)
	if data == null:
		return
	assert_eq(data.behavior, CreatureData.Behavior.STATIC_HAZARD)
	assert_eq(data.speed_tiles_s, 0.0, "it never moves")
	assert_gt(data.damage, 0.0)
	assert_gt(data.retreat_time_s, 0.0)
	assert_false(data.sight_line_es.is_empty())
	assert_string_contains(data.hint_es, "chancletas")
	assert_true(data.spawn_rules[0].chain_families.has(DataEnums.ChainFamily.REEF), "on the reef islands")
	assert_true(data.spawn_rules[0].terrain.has(DataEnums.Terrain.SHALLOWS), "in the shallows, where players wade")
	var counter := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.ITEM_WORN)
	assert_not_null(counter, "the sandals' immunity lives on the urchins")
	if counter != null:
		assert_eq(counter.item_ids, [&"sandals"] as Array[StringName])
		assert_eq(counter.response, CreatureCounterData.Response.NEGATE)
	assert_eq(CreatureArt.frames_problems(data), PackedStringArray())
	assert_true(data.sprite_frames.has_animation(&"prick"), "a bristle pose")
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_a_step_pricks_once_per_bristle_and_it_never_moves() -> void:
	var field := rig.creature(&"erizos", Vector2i(12, 10))
	var home: Vector2 = field.position
	var body := rig.player(Vector2i(12, 10))
	_clear(body)
	var health: float = body.meters.health
	rig.run(0.1)
	var brain := field.brain as StaticHazard
	assert_eq(brain.pricks, 1)
	assert_almost_eq(body.meters.health, health - data.damage, 0.001)
	assert_true(body.meters.has_status(DataEnums.Status.BLEEDING), "the spines stay in")
	assert_eq(brain.state_name(), &"BRISTLE")
	rig.run(data.retreat_time_s - 0.5)
	assert_eq(brain.pricks, 1, "standing on it: once per bristle")
	rig.run(1.0)
	assert_eq(brain.pricks, 2, "and again after it")
	assert_eq(field.position, home, "it never moved")


func test_a_swimmer_passes_over_and_a_step_aside_is_safe() -> void:
	var field := rig.creature(&"erizos", Vector2i(12, 10))
	var body := rig.player(Vector2i(14, 10))
	rig.run(0.5)
	assert_eq((field.brain as StaticHazard).pricks, 0, "two tiles off")
	body.global_position = field.position
	body.movement_state = MovementStep.Move.SWIM
	rig.run(0.5)
	assert_eq((field.brain as StaticHazard).pricks, 0, "swimming over it")


func test_worn_sandals_stop_the_prick_and_carried_ones_do_not() -> void:
	var field := rig.creature(&"erizos", Vector2i(12, 10))
	var body := rig.player(Vector2i(12, 10))
	_clear(body)
	body.inventory.add(&"sandals", 1)
	assert_false(CreatureWorld.wears_negator(data, body), "in the bag")
	assert_true(Equipo.toggle(body.inventory, _slot_of(body, &"sandals")), "on the feet")
	assert_true(CreatureWorld.wears_negator(data, body))
	var health: float = body.meters.health
	rig.run(5.0)
	var brain := field.brain as StaticHazard
	assert_eq(brain.pricks, 0, "tire sandals: nothing gets through")
	assert_gt(brain.negated, 0)
	assert_almost_eq(body.meters.health, health, 0.001)
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING))


func test_the_sandals_are_made_of_a_tire_and_a_rope_and_ramon_sells_the_tire() -> void:
	var recipe := GameState.content.get_entry(&"recipes", &"chancletas") as RecipeData
	assert_not_null(recipe)
	if recipe != null:
		assert_eq(recipe.output_item_id, &"sandals")
		assert_eq(recipe.inputs, {&"rope": 1, &"tire": 1} as Dictionary[StringName, int])
		assert_eq(recipe.tools, [DataEnums.Capability.CRAFT_BLADE] as Array[DataEnums.Capability])
	var trader := load("res://resources/npc_trader_ramon.tres") as TraderData
	var tire: TradeOfferData = null
	for offer: TradeOfferData in trader.offers:
		if offer.item_id == &"tire":
			tire = offer
	assert_not_null(tire, "an old tire on Ramón's stall")

extends GutTest
## rope-refining (crafting-inventory "Refining recipes", "Refining costs energy", "Scavenging stays
## faster"), with exactly 1 player, offline: junk becomes raft parts at the bench for time and
## energy; a tired player twists slowly; and a rope found lying about is always quicker.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const TUNING: CraftingTuning = preload("res://resources/crafting_tuning.tres")
const STEP_S: float = 0.5

var body: PlayerBody
var bench: Workbench


func before_each() -> void:
	NetManager.start_solo()
	body = PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(body)
	body.player_input.enabled = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.meters.energy = 80.0
	bench = Workbench.new()
	add_child_autofree(bench)
	bench.position = body.position + Vector2(8.0, 0.0)


func after_each() -> void:
	NetManager.leave()


func _recipe(id: StringName) -> RecipeData:
	return GameState.content.get_entry(&"recipes", id) as RecipeData


# Works the craft in hand until it ends or `limit_s` passes; returns the seconds held.
func _work(limit_s: float) -> float:
	var held: float = 0.0
	while body.crafter.is_crafting() and held < limit_s:
		body.crafter.advance(STEP_S)
		held += STEP_S
	return held


func test_the_refining_recipes_ship_and_make_raft_parts() -> void:
	var made: Dictionary[StringName, StringName] = {&"rope_twist": &"rope", &"rope_braid": &"rope", &"wood_split": &"driftwood"}
	var raft := _recipe(&"raft")
	for id: StringName in made:
		var recipe := _recipe(id)
		assert_not_null(recipe, String(id))
		if recipe == null:
			continue
		assert_eq(recipe.output_item_id, made[id], String(id))
		assert_true(raft.inputs.has(recipe.output_item_id), "%s makes something the raft takes" % id)
		assert_true(CraftList.offers(recipe), "%s is on the bench's list" % id)
		assert_gt(recipe.work_energy_per_s, 0.0, "%s costs energy" % id)
		assert_gt(recipe.exhausted_work_factor, 0.0, "%s still gets done with no energy" % id)
		for input: StringName in recipe.inputs:
			assert_not_null(GameState.content.get_entry(&"items", input), "%s input %s" % [id, input])


func test_solo_two_bunches_of_grass_become_a_rope_in_20_s_for_10_energy() -> void:
	body.inventory.add(&"dry_grass", 2)
	assert_true(body.crafter.start(_recipe(&"rope_twist"), bench))
	body.crafter.advance(19.5)
	assert_eq(body.inventory.count_id(&"rope"), 0, "not before its time")
	assert_eq(body.inventory.count_id(&"dry_grass"), 2, "and nothing is spent until it is done")
	body.crafter.advance(0.5)
	assert_eq(body.inventory.count_id(&"rope"), 1)
	assert_eq(body.inventory.count_id(&"dry_grass"), 0)
	assert_almost_eq(body.meters.energy, 70.0, 0.01)


func test_solo_without_enough_grass_nothing_starts() -> void:
	body.inventory.add(&"dry_grass", 1)
	assert_false(body.crafter.start(_recipe(&"rope_twist"), bench))


func test_solo_with_no_energy_the_rope_takes_four_times_as_long_and_dries_no_energy() -> void:
	body.meters.energy = 0.0
	body.inventory.add(&"dry_grass", 2)
	assert_true(body.crafter.start(_recipe(&"rope_twist"), bench))
	var held: float = _work(200.0)
	assert_eq(body.inventory.count_id(&"rope"), 1, "it still gets made: no rope never ends a run")
	assert_almost_eq(held, 80.0, 0.5)
	assert_eq(body.meters.energy, 0.0)


func test_solo_two_rags_braid_into_a_rope() -> void:
	body.inventory.add(&"cloth", 2)
	assert_true(body.crafter.start(_recipe(&"rope_braid"), bench))
	assert_almost_eq(_work(100.0), 15.0, 0.5)
	assert_eq(body.inventory.count_id(&"rope"), 1)
	assert_eq(body.inventory.count_id(&"cloth"), 0)


func test_solo_splitting_hardwood_needs_a_blade_and_wears_it() -> void:
	body.inventory.add(&"hardwood", 1)
	assert_false(body.crafter.start(_recipe(&"wood_split"), bench), "no blade, no planks")
	body.inventory.add(&"knife", 1)
	var knife_slot: int = body.inventory.capability_slot(DataEnums.Capability.CRAFT_BLADE)
	var uses: int = body.inventory.slots[knife_slot].uses_left
	assert_true(body.crafter.start(_recipe(&"wood_split"), bench))
	assert_almost_eq(_work(100.0), 15.0, 0.5)
	assert_eq(body.inventory.count_id(&"driftwood"), 2)
	assert_eq(body.inventory.count_id(&"hardwood"), 0)
	assert_eq(body.inventory.slots[knife_slot].uses_left, uses - 1)
	assert_almost_eq(body.meters.energy, 65.0, 0.01)


func test_scavenging_a_rope_is_faster_than_twisting_one() -> void:
	var slowest_find_s: float = 0.0
	for key: String in TUNING.harvest_hold_s:
		if key.ends_with("/rope"):
			slowest_find_s = maxf(slowest_find_s, TUNING.harvest_hold_s[key])
	assert_gt(slowest_find_s, 0.0, "ropes are cut off traps and wrecks")
	for id: StringName in [&"rope_twist", &"rope_braid"]:
		var recipe := _recipe(id)
		assert_gte(recipe.time_s, 3.0 * slowest_find_s, "%s takes at least three times the slowest find" % id)
		var units: int = 0
		for input: StringName in recipe.inputs:
			units += recipe.inputs[input]
		assert_gte(units, 2, "%s eats more than one find" % id)


func test_a_recipe_with_no_work_cost_counts_seconds_as_before() -> void:
	var plain := RecipeData.new()
	plain.id = &"prueba"
	plain.inputs = {&"dry_grass": 1}
	plain.time_s = 4.0
	plain.output_item_id = &"rope"
	body.crafter.register(plain)
	body.meters.energy = 0.0
	body.inventory.add(&"dry_grass", 1)
	assert_true(body.crafter.start(plain, bench))
	assert_almost_eq(_work(50.0), 4.0, 0.5)
	assert_eq(body.inventory.count_id(&"rope"), 1)

extends GutTest
## la-pala (crafting-inventory "The shovel-oar's pit"), with exactly 1 player, offline: the pit is a
## ground recipe offered only with the shovel-oar in hand, on sand and soil, never rock or water; it
## spends one shovel use and the recipe's energy; its cell is shade to every rule while the terrain
## view's own shade stays untouched, and the shade goes with the pit; up to the tuning's stacks are
## buried whole and dug out as they went in, a keepsake never; what does not fit stays buried; a
## sealed bundle goes in and comes out whole; buried food keeps turning.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHOVEL: StringName = &"shovel_oar"
const PIT: StringName = &"hueco"
const COCO: StringName = &"coco"
const FISH: StringName = &"fish_raw"
const T := DataEnums.Terrain
## Every cell is beach but this rock.
const ROCK_CELL: Vector2i = Vector2i(5, 3)

var session: CoopSession
var body: PlayerBody
var grid: GridTerrain
var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	grid = GridTerrain.new()
	grid.default_terrain = T.BEACH
	grid.set_cell(ROCK_CELL, T.ROCK)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = grid
	add_child_autofree(session)
	session.start()
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _recipe() -> RecipeData:
	return GameState.content.get_entry(&"recipes", PIT) as RecipeData


func _hold(id: StringName, count: int = 1) -> int:
	if count > 0:
		body.inventory.add(id, count)
	body.held_slot = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
	return body.held_slot


func _stand(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))


func _pits() -> Array[Hueco]:
	var found: Array[Hueco] = []
	for node: Node in session.entities.get_children():
		if node is Hueco and not node.is_queued_for_deletion():
			found.append(node as Hueco)
	return found


# A pit dug where the body stands, with the shovel in hand.
func _dig(cell: Vector2i = Vector2i(10, 10)) -> Hueco:
	_hold(SHOVEL)
	_stand(cell)
	var made := body.crafter.make_on_ground(body.position) as Hueco
	assert_not_null(made, "a pit was dug")
	body.held_slot = -1
	return made


func _press(pit: Hueco) -> void:
	pit.interactable.interacted.emit(body)


# --- the recipe ----------------------------------------------------------------------------------

func test_the_pit_is_dug_with_the_shovel_in_hand_on_sand_only() -> void:
	var recipe := _recipe()
	assert_true(recipe.ground_craft, "no bench")
	assert_true(recipe.tools.has(DataEnums.Capability.BURY_STASH), "the shovel's hole for hiding things")
	assert_eq(recipe.ground_in_hand_ids, [SHOVEL] as Array[StringName])
	assert_eq(recipe.ground_prompt_id, &"dig_pit", "the prompt says Cavar")
	_stand(Vector2i(10, 10))
	assert_ne(body.crafter.ground_recipe(body.position), recipe, "nothing in hand: no pit")
	body.inventory.add(SHOVEL, 1)
	assert_ne(body.crafter.ground_recipe(body.position), recipe, "a shovel in the bag is not in hand")
	_hold(SHOVEL, 0)
	assert_eq(body.crafter.ground_recipe(body.position), recipe, "the shovel in hand on the beach")
	_stand(ROCK_CELL)
	assert_null(body.crafter.ground_recipe(body.position), "not in rock")
	grid.set_cell(Vector2i(12, 12), T.SHALLOWS)
	_stand(Vector2i(12, 12))
	assert_null(body.crafter.ground_recipe(body.position), "not in water")


func test_digging_spends_a_shovel_use_and_energy() -> void:
	_hold(SHOVEL)
	var slot: InventorySlot = body.inventory.slots[body.held_slot]
	var uses_before: int = slot.uses_left if slot.uses_left >= 0 else (GameState.content.get_entry(&"items", SHOVEL) as ItemData).durability
	var energy_before: float = body.meters.energy
	_stand(Vector2i(10, 10))
	assert_not_null(body.crafter.make_on_ground(body.position))
	assert_eq(slot.uses_left, uses_before - 1, "one use of the shovel")
	assert_almost_eq(body.meters.energy, energy_before - _recipe().ground_energy, 0.001, "and the work")
	assert_eq(_pits().size(), 1)


# --- shade ---------------------------------------------------------------------------------------

func test_its_cell_is_shade_until_it_goes() -> void:
	var cell := Vector2i(10, 10)
	assert_false(grid.is_shaded(cell))
	var pit := _dig(cell)
	assert_eq(pit.cell(), cell)
	assert_true(grid.is_shaded(cell), "the pit's cell is shade")
	assert_false(grid.shaded.has(cell), "the terrain view's shade is untouched: the pit draws itself")
	assert_false(grid.is_shaded(cell + Vector2i.RIGHT), "only its own cell")
	_stand(cell)
	assert_true(body._meter_context().shaded, "the player in it is in the shade")
	session.entities.remove_child(pit)
	pit.free()
	assert_false(grid.is_shaded(cell), "the shade goes with the pit")


func test_a_pit_is_shade_but_no_roof() -> void:
	var cell := Vector2i(10, 10)
	var roof := Vector2i(14, 10)
	grid.shaded[roof] = true
	_dig(cell)
	assert_true(grid.is_shaded(cell))
	assert_false(grid.is_roofed(cell), "open to the sky")
	assert_true(grid.is_roofed(roof), "a layout's shade is a roof")
	var soak := SoakTuning.standard()
	_stand(cell)
	var in_pit := body._meter_context()
	in_pit.raining = true
	assert_true(in_pit.shaded and in_pit.open_to_rain, "in the pit: shade, open to the rain")
	assert_almost_eq(soak.rate(in_pit), soak.rain_per_s, 0.0001, "the rain soaks a player in a pit")
	_stand(roof)
	var under_roof := body._meter_context()
	under_roof.raining = true
	assert_true(under_roof.shaded and not under_roof.open_to_rain)
	assert_lt(soak.rate(under_roof), 0.0, "a roof keeps it off")
	# A fire's smoke rises out of a pit at night as from open sand: only a roof hides it.
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var shore := GridTerrain.new()
	shore.default_terrain = T.DEEP
	for y: int in range(4, 12):
		for x: int in range(4, 20):
			shore.set_cell(Vector2i(x, y), T.BEACH)
	var fire_cell := Vector2i(5, 8)
	var triggers := PatrolTriggers.build(shore, Vector2i(24, 16), patrol)
	assert_true(triggers.smoke_qualifies(fire_cell, DataEnums.DayPhase.NIGHT), "a fire by the sea shows at night")
	shore.shade_by_structure(fire_cell, true)
	assert_true(triggers.smoke_qualifies(fire_cell, DataEnums.DayPhase.NIGHT), "and still does in a pit")
	shore.shaded[fire_cell] = true
	assert_false(triggers.smoke_qualifies(fire_cell, DataEnums.DayPhase.NIGHT), "a roof hides it")


# --- buried --------------------------------------------------------------------------------------

func test_a_stack_buried_comes_back_as_it_went_in() -> void:
	var pit := _dig()
	body.inventory.add(FISH, 2, -1, 300.0)
	_hold(FISH, 0)
	assert_eq(pit.point_prompt(body), Hueco.PROMPT_PUT)
	assert_eq(pit.prompt_target(body, "es"), (GameState.content.get_entry(&"items", FISH) as ItemData).name_es)
	_press(pit)
	assert_eq(body.inventory.count_id(FISH), 0, "the whole stack went in")
	assert_eq(pit.buried_ids(), [FISH] as Array[StringName])
	assert_eq(pit.point_prompt(body), Hueco.PROMPT_TAKE, "nothing in hand: dig it out")
	pit.advance(100.0)
	_press(pit)
	assert_eq(body.inventory.count_id(FISH), 2, "both fish back")
	var back: InventorySlot = body.inventory.slots[_hold(FISH, 0)]
	assert_almost_eq(back.spoil_left_s, 200.0, 0.01, "buried food kept turning")
	assert_eq(pit.buried, "", "nothing left in it")
	body.held_slot = -1
	assert_eq(pit.point_prompt(body), &"", "an empty pit with nothing in hand offers nothing")


func test_four_stacks_at_most_and_never_a_keepsake() -> void:
	var pit := _dig()
	for id: StringName in [&"coco", &"rope", &"driftwood", &"dry_grass"]:
		_hold(id)
		_press(pit)
	assert_eq(pit.buried_ids().size(), tuning.pit_stacks, "four stacks")
	_hold(&"cloth")
	assert_eq(pit.point_prompt(body), &"", "a fifth does not go in, and with it in hand nothing is dug out")
	assert_eq(pit.prompt_target(body, "es"), "Coco +3", "the prompt names the first and how many more")
	var other := _dig(Vector2i(14, 10))
	_hold(&"medalla_caridad")
	assert_eq(other.point_prompt(body), &"", "a keepsake stays with its owner")


func test_what_does_not_fit_stays_buried() -> void:
	var pit := _dig()
	_hold(COCO, 2)
	_press(pit)
	# Every slot full of rope: nothing fits.
	for slot: InventorySlot in body.inventory.slots:
		slot.item_id = &"rope"
		slot.count = 1
	body.held_slot = -1
	_press(pit)
	assert_eq(pit.buried_ids(), [COCO] as Array[StringName], "still buried")
	body.inventory.slots[0].clear()
	_press(pit)
	assert_eq(body.inventory.count_id(COCO), 2, "dug out once there is room")
	assert_eq(pit.buried, "")


func test_a_sealed_bundle_goes_in_and_comes_out_whole() -> void:
	var pit := _dig()
	var inside: Array[InventorySlot] = []
	var stack := InventorySlot.new()
	stack.item_id = FISH
	stack.count = 2
	inside.append(stack)
	assert_true(body.inventory.add_bundle(&"jaba_amarrada", inside))
	_hold(&"jaba_amarrada", 0)
	_press(pit)
	assert_eq(body.inventory.count_id(&"jaba_amarrada"), 0)
	body.held_slot = -1
	_press(pit)
	var back: InventorySlot = body.inventory.slots[_hold(&"jaba_amarrada", 0)]
	assert_eq(back.bundle.size(), 1, "with what was tied in it")
	assert_eq(back.bundle[0].item_id, FISH)
	assert_eq(back.bundle[0].count, 2)

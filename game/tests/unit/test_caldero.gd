extends GutTest
## caldero (crafting-inventory "The pot", survival-meters "A fire at midday"), with exactly 1 player,
## offline: the tin-can pot set on a lit fire takes two or three things to eat from the hand, and
## the dish is read from their cook tags by the table (salt keeps, fruit cools, a seasoning lifts
## Ánimo, a bad mix or a rotten piece feeds less). It works on a reef with no bench. And a lit fire
## is hot to stand by at midday.

const T := DataEnums.Terrain
const M := DataEnums.Meter
const POT: StringName = &"caldero"
const FISH: StringName = &"fish_raw"
const SALT: StringName = &"salt"
const GRAPES: StringName = &"sea_grapes"
const MANGO: StringName = &"mango"
const COCO: StringName = &"coco"
# The player's scene first: a test that loads the fire's script before the player's leaks scripts
# at exit (the two name each other), as test_fire.gd's order shows.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")

var settings_path: String = UserTmp.path("test_caldero_settings.cfg")
var table: CalderoTable = CalderoTable.standard()
var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _dish(ids: Array[StringName], spoiled: bool = false) -> StringName:
	return table.dish_for(ids, spoiled, _item)


func _units(ids: Array[StringName], spoiled: bool = false) -> int:
	return table.units_for(ids, spoiled, _item)


func _gain(id: StringName, meter: DataEnums.Meter) -> float:
	for effect: EffectData in _item(id).uses[0].effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == meter:
			return effect.amount
	return 0.0


# A session with one idle body and a lit fire of `scene` under it, stepped by hand.
func _at_a_fire() -> Fire:
	session = CrossingRig.make_session(self, 1)
	body = session.body(1)
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position
	fire.light()
	return fire


func _hold(id: StringName, count: int = 1) -> void:
	if count > 0:
		body.inventory.add(id, count)
	body.held_slot = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


func _press(pot: Caldero) -> void:
	pot.interactable.interacted.emit(body)


# The pot on the fire with `ids` in it, by the player's own presses.
func _fill(pot: Caldero, ids: Array[StringName]) -> void:
	if not pot.mounted:
		_hold(POT)
		_press(pot)
	for id: StringName in ids:
		_hold(id)
		_press(pot)
	body.held_slot = -1


# The same with what the player already carries, `ids` in turn; then an empty hand.
func _set_on(pot: Caldero, ids: Array[StringName]) -> void:
	for id: StringName in ids:
		_hold(id, 0)
		_press(pot)
	body.held_slot = -1


func _pickups(id: StringName) -> int:
	var total: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == id and not item.is_queued_for_deletion():
			total += item.count
	return total


# --- the table -----------------------------------------------------------------------------------

func test_the_table_reads_dishes_from_tags_not_from_recipes() -> void:
	assert_eq(_dish([FISH, SALT]), &"sancocho_salao")
	assert_eq(_dish([&"hutia_raw", &"crab_raw", SALT]), &"sancocho_salao", "any meat or catch with salt")
	assert_eq(_dish([FISH, &"lobster"]), &"sancocho")
	assert_eq(_dish([FISH, GRAPES]), &"sancocho_sazonao")
	assert_eq(_dish([FISH, &"rum"]), &"sancocho_sazonao")
	assert_eq(_dish([FISH, SALT, GRAPES]), &"sancocho_sazonao", "the seasoning row is tried first")
	assert_eq(_dish([MANGO, COCO]), &"compota")
	assert_eq(_dish([FISH, MANGO]), table.bad_dish_id, "fish and fruit do not go together")
	assert_eq(_dish([SALT, GRAPES]), table.bad_dish_id, "seasonings with nothing to season")
	assert_eq(_dish([MANGO, SALT]), table.bad_dish_id)
	assert_eq(_dish([FISH, SALT], true), table.bad_dish_id, "one rotten piece spoils the pot")
	assert_eq(_dish([FISH]), table.bad_dish_id, "one thing alone is not a dish")
	for row: CalderoDish in table.dishes:
		assert_not_null(_item(row.dish_id), String(row.dish_id))
	assert_not_null(_item(table.bad_dish_id))
	assert_not_null(_item(table.pot_item_id))
	for row: CalderoIngredient in table.ingredients:
		assert_not_null(_item(row.item_id), String(row.item_id))
		assert_false(row.tags.is_empty(), String(row.item_id))


func test_a_dish_is_one_serving_per_piece_of_substance_and_a_bad_mix_is_one() -> void:
	assert_eq(_units([FISH, SALT]), 1)
	assert_eq(_units([FISH, &"crab_raw", SALT]), 2, "the salt seasons, it is not a serving")
	assert_eq(_units([FISH, FISH, FISH]), 3)
	assert_eq(_units([MANGO, COCO]), 2)
	assert_eq(_units([FISH, MANGO, COCO]), 1, "a bad mix wastes what went in")
	assert_eq(_units([FISH, FISH, FISH], true), 1)


func test_what_goes_in_the_pot() -> void:
	assert_true(table.is_ingredient(_item(FISH)))
	assert_true(table.is_ingredient(_item(SALT)), "salt is no food, but it goes in")
	assert_false(table.is_ingredient(_item(&"driftwood")))
	assert_false(table.is_ingredient(_item(&"sancocho")), "a dish is not cooked again")
	assert_false(table.is_ingredient(_item(table.bad_dish_id)))
	assert_false(table.is_ingredient(null))
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := _item(id)
		if item.identify_group != ItemData.IdentifyGroup.NONE:
			assert_false(table.is_ingredient(item), "%s: the pot never tells a safe plant from a poison" % id)
	var stranger := ItemData.new()
	stranger.id = &"test_food"
	stranger.tags = [DataEnums.ItemTag.FOOD]
	assert_eq(table.tags_for(stranger), [table.default_food_tag] as Array[StringName], "any other food is plain food")


func test_the_dishes_do_what_their_tags_promise() -> void:
	var plain := _item(&"sancocho")
	var salted := _item(&"sancocho_salao")
	var seasoned := _item(&"sancocho_sazonao")
	var compote := _item(&"compota")
	var bad := _item(table.bad_dish_id)
	assert_gt(_gain(&"sancocho", M.HUNGER), _gain(FISH, M.HUNGER), "a serving beats the raw piece it came from")
	assert_gt(salted.spoil_s, plain.spoil_s * 2.0, "salt keeps it")
	assert_gt(_gain(&"sancocho_sazonao", M.MORALE), 0.0, "a seasoning lifts Ánimo")
	assert_eq(_gain(&"sancocho", M.MORALE), 0.0)
	assert_lt(_gain(&"compota", M.HEAT), _gain(MANGO, M.HEAT), "cooked fruit cools more than the fruit")
	assert_gt(_gain(table.bad_dish_id, M.HUNGER), 0.0, "a bad mix still feeds")
	assert_lt(_gain(table.bad_dish_id, M.HUNGER), _gain(&"sancocho", M.HUNGER) * 0.5, "but less")
	for dish: ItemData in [plain, salted, seasoned, compote, bad]:
		assert_true(dish.tags.has(DataEnums.ItemTag.FOOD), String(dish.id))
		assert_gt(dish.spoil_s, 0.0, String(dish.id))
		for effect: EffectData in dish.uses[0].effects:
			assert_eq(effect.chance, 1.0, "%s: boiled, so no dice" % dish.id)
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("caldero") or line.contains("sancocho") or line.contains("compota") or line.contains("mazacote"), line)


func test_an_eaten_can_leaves_the_pot() -> void:
	_at_a_fire()
	body.meters.hunger = 40.0
	body.inventory.add(&"canned_food", 2)
	body.inventory.add(&"knife", 1)
	assert_eq(_item(&"canned_food").remainder_item_id, POT)
	assert_true(session.use_for(1, 0, 0, 0))
	assert_eq(body.inventory.count_id(&"canned_food"), 1)
	assert_eq(body.inventory.count_id(POT), 1, "the empty can is the pot")


# --- the pot on the fire -------------------------------------------------------------------------

func test_one_player_cooks_fish_with_salt() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	assert_not_null(pot)
	assert_eq(pot.point_prompt(body), &"", "no pot in hand: the fire's own points answer")
	_hold(POT)
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_SET)
	assert_eq(pot.point_hold(body), 0.0)
	_press(pot)
	assert_true(pot.mounted)
	assert_eq(body.inventory.count_id(POT), 0)
	_hold(FISH, 2)
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_ADD)
	assert_eq(pot.prompt_target(body, "es"), _item(FISH).name_es)
	_press(pot)
	assert_eq(body.inventory.count_id(FISH), 1, "one unit a press")
	body.held_slot = -1
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_TAKE, "one thing in: nothing to cook yet")
	_hold(FISH, 0)
	_press(pot)
	_hold(SALT)
	_press(pot)
	assert_eq(pot.ids(), [FISH, FISH, SALT] as Array[StringName])
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_COOK, "full: the only thing left is to cook")
	body.held_slot = -1
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_COOK)
	assert_eq(pot.point_hold(body), table.cook_hold_s)
	assert_eq(pot.prompt_target(body, "es"), _item(&"sancocho_salao").name_es, "the prompt names what will come out")
	_press(pot)
	assert_eq(body.inventory.count_id(&"sancocho_salao"), 2)
	assert_eq(pot.ids().size(), 0)
	assert_true(pot.mounted, "the pot stays on the fire for the next one")
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_TAKE)
	_press(pot)
	assert_false(pot.mounted)
	assert_eq(body.inventory.count_id(POT), 1)
	# The dish is food like any other.
	body.meters.hunger = 10.0
	var index: int = -1
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == &"sancocho_salao":
			index = i
	assert_true(session.use_for(1, index, 0, 0))
	assert_almost_eq(body.meters.hunger, 10.0 + _gain(&"sancocho_salao", M.HUNGER), 0.001)


func test_a_tool_in_hand_leaves_the_fire_to_be_put_out() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	_fill(pot, [FISH, FISH])
	_hold(&"knife")
	assert_eq(pot.point_prompt(body), &"", "a knife in hand: the pot asks nothing, the fire can be put out")
	assert_false(pot.interactable.usable_by(body))
	body.held_slot = -1
	assert_true(pot.interactable.usable_by(body))
	assert_gt(pot.interactable.priority, fire.feed_point.priority)


func test_a_rotten_piece_makes_a_mazacote() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	_hold(POT)
	_press(pot)
	_hold(FISH)
	body.inventory.spoil(_item(FISH).spoil_s + 1.0)
	_press(pot)
	_hold(SALT)
	_press(pot)
	assert_true(pot.spoiled)
	body.held_slot = -1
	assert_eq(pot.prompt_target(body, "es"), _item(table.bad_dish_id).name_es)
	_press(pot)
	assert_eq(body.inventory.count_id(table.bad_dish_id), 1)
	assert_false(pot.spoiled, "the next pot starts clean")


func test_a_swig_of_rum_goes_in_and_comes_back_as_a_swig() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	var rum := _item(&"rum")
	_fill(pot, [&"rum"])
	assert_eq(body.inventory.slots[0].uses_left, rum.durability - 1, "one swig, not the bottle")
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_TAKE)
	_press(pot)
	assert_eq(pot.ids().size(), 0)
	assert_false(pot.mounted, "and the pot comes back with it")
	var uses: int = 0
	for slot: InventorySlot in body.inventory.slots:
		if slot.item_id == &"rum":
			uses += slot.uses_left
	assert_eq(uses, rum.durability, "no swig is made out of nothing")


# una-lata-un-caldero: a can (or a conch) went in, gave its empty can (its shell) and came back out whole,
# as many times as one liked.
func test_a_can_leaves_its_tin_when_it_is_cooked_and_not_before() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	body.inventory.add(&"pliers", 1)
	body.inventory.add(POT, 1)
	body.inventory.add(&"canned_food", 1)
	for time: int in 2:
		_set_on(pot, [POT, &"canned_food"])
		assert_eq(pot.ids(), [&"canned_food"] as Array[StringName])
		assert_eq(body.inventory.count_id(POT), 0, "no tin yet: the can may still come back")
		assert_eq(pot.point_prompt(body), Caldero.PROMPT_TAKE)
		_press(pot)
		assert_eq(body.inventory.count_id(&"canned_food"), 1, "the can comes back whole")
		assert_eq(body.inventory.count_id(POT), 1, "and the one pot there was")
		assert_false(pot.mounted)
	body.inventory.add(&"conch", 1)
	_set_on(pot, [POT, &"canned_food", &"conch"])
	assert_eq(body.inventory.count_id(&"conch_horn"), 0, "nor the shell")
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_COOK)
	_press(pot)
	assert_eq(pot.ids().size(), 0)
	assert_eq(body.inventory.count_id(&"canned_food"), 0)
	assert_eq(body.inventory.count_id(POT), 1, "cooked: now its tin")
	assert_eq(body.inventory.count_id(&"conch_horn"), 1, "and the shell")
	assert_true(pot.mounted, "beside the pot on the fire")


func test_a_tin_that_does_not_fit_lies_there_too() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	body.inventory.add(&"pliers", 1)
	_fill(pot, [&"canned_food", FISH])
	for id: StringName in [&"knife", &"machete", &"compass", &"mirror", &"binoculars", &"lighter", &"spear", &"net", &"snare", &"charts", &"flare", &"shovel_oar"]:
		body.inventory.add(id, 1)
	assert_false(body.inventory.slots.any(func(slot: InventorySlot) -> bool: return slot.is_empty()), "a full bag")
	body.held_slot = -1
	_press(pot)
	assert_eq(body.inventory.count_id(POT), 0)
	assert_eq(_pickups(POT), 1, "at the cook's feet")


func test_once_the_fire_is_out_the_pot_and_the_raw_food_come_back() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	_fill(pot, [FISH, SALT])
	fire.put_out()
	assert_false(fire.lit)
	_hold(&"knife")
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_TAKE, "embers cook nothing: whatever is in hand, it comes back")
	_press(pot)
	assert_false(pot.mounted)
	assert_eq(body.inventory.count_id(FISH), 1)
	assert_eq(body.inventory.count_id(SALT), 1)
	assert_eq(body.inventory.count_id(POT), 1)
	_hold(POT, 0)
	assert_eq(pot.point_prompt(body), &"", "a pot is not set on a dead fire")


func test_a_fogatica_that_dies_spills_the_pot_on_the_ground() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	fire.leaves_nothing = true
	_fill(pot, [FISH, SALT])
	fire.put_out()
	assert_true(fire.is_queued_for_deletion())
	assert_eq(_pickups(POT), 1, "the pot lies where the fire was")
	assert_eq(_pickups(FISH), 1)
	assert_eq(_pickups(SALT), 1)


func test_a_dish_that_does_not_fit_lies_by_the_fire() -> void:
	var fire := _at_a_fire()
	var pot: Caldero = fire.pot
	_fill(pot, [FISH, FISH, FISH])
	# Every slot taken by something else.
	for id: StringName in [&"knife", &"machete", &"pliers", &"compass", &"mirror", &"binoculars", &"lighter", &"spear", &"net", &"snare", &"charts", &"flare"]:
		body.inventory.add(id, 1)
	var free: int = 0
	for slot: InventorySlot in body.inventory.slots:
		if slot.is_empty():
			free += 1
	assert_eq(free, 0)
	_hold(&"knife", 0)
	body.held_slot = -1
	_press(pot)
	assert_eq(pot.ids().size(), 0)
	assert_eq(body.inventory.count_id(&"sancocho") + _pickups(&"sancocho"), 3, "nothing cooked is lost")
	assert_eq(_pickups(&"sancocho"), 3)


func test_one_player_cooks_on_a_reef_with_no_bench() -> void:
	var reef := FoodReef.new()
	await reef.land(self, settings_path)
	session = reef.session
	body = reef.body
	assert_eq(reef.built().workbench.x, -1, "the reef has no bench")
	var recipe := GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData
	var ground: Vector2i = reef.cell_of(recipe.placement_terrain)
	assert_gte(ground.x, 0)
	reef.stand_on(ground)
	body.inventory.add(&"driftwood", 2)
	body.inventory.add(&"dry_grass", 1)
	body.inventory.add(&"lighter", 1)
	body.held_slot = -1
	reef.let_go()
	assert_eq(body.crafter.ground_recipe(body.position), recipe)
	reef.hold(1.2)
	reef.let_go()
	var fires: Array[Node2D] = reef.structures(&"small_fire")
	assert_eq(fires.size(), 1)
	if fires.is_empty():
		return
	var fire := fires[0] as Fire
	assert_true(fire.lit)
	var pot: Caldero = fire.pot
	assert_not_null(pot)
	# The pot, then a crab, a fish and the island's salt, each from the hand with one press.
	for id: StringName in [POT, &"crab_raw", FISH, SALT]:
		reef.in_hand(id, 1)
		assert_eq(reef.pick(), pot.interactable, "%s: the pot answers the press" % id)
		reef.hold(0.2)
		reef.let_go()
	assert_true(pot.mounted)
	assert_eq(pot.ids(), [&"crab_raw", FISH, SALT] as Array[StringName])
	body.held_slot = -1
	reef.hold(table.cook_hold_s - 0.5)
	assert_eq(body.inventory.count_id(&"sancocho_salao"), 0, "not before the hold is done")
	reef.let_go()
	reef.hold(table.cook_hold_s + 0.1)
	reef.let_go()
	assert_eq(body.inventory.count_id(&"sancocho_salao"), 2, "two servings that keep, on a reef")
	assert_eq(body.inventory.count_id(FISH) + body.inventory.count_id(&"crab_raw") + body.inventory.count_id(SALT), 0)


# --- a fire at midday ----------------------------------------------------------------------------

func test_a_lit_fire_is_hot_to_stand_by_at_midday() -> void:
	var fire := _at_a_fire()
	fire.climate = ClimateState.new()
	fire.climate.phase = DataEnums.DayPhase.DAY
	fire.climate.midday = true
	assert_gt(table.noon_heat_per_s, 0.0)
	assert_eq(table.noon_heat_tiles, 2.0)
	body.meters.heat = 20.0
	body.global_position = fire.global_position + Vector2(table.noon_heat_tiles * PlayerBody.TILE_SIZE - 1.0, 0.0)
	fire.advance(10.0)
	assert_almost_eq(body.meters.heat, 20.0 + table.noon_heat_per_s * 10.0, 0.001, "within 2 tiles")
	body.global_position = fire.global_position + Vector2(table.noon_heat_tiles * PlayerBody.TILE_SIZE + 2.0, 0.0)
	fire.advance(10.0)
	assert_almost_eq(body.meters.heat, 20.0 + table.noon_heat_per_s * 10.0, 0.001, "a step further it does nothing")
	body.global_position = fire.global_position
	fire.climate.midday = false
	fire.advance(10.0)
	assert_almost_eq(body.meters.heat, 20.0 + table.noon_heat_per_s * 10.0, 0.001, "nor outside the midday hours")
	fire.climate.midday = true
	fire.put_out()
	fire.advance(10.0)
	assert_almost_eq(body.meters.heat, 20.0 + table.noon_heat_per_s * 10.0, 0.001, "nor once it is out")
	assert_eq(FireHeat.warm(fire, null, 1.0), 0, "a fire with no sky over it warms nobody")

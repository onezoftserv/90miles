extends GutTest
## Every way a lone player keeps a seagull off their food, run against the shipped `seagull` data
## and the real swoop-steal brain (creatures-ai "Seagull swoop and steal", crafting-inventory
## "Sealed bundle", creature-perch-ride "Carried-item immunity"). Exactly 1 player, offline.
## Each test starts with the same bait so it is clear the counter, not luck, saved the food: a
## loose fish in the pocket of a player 4 tiles from the nest, which the control test shows a gull
## takes within seconds.

const FISH: StringName = &"fish_raw"
const JABA: StringName = &"jaba_amarrada"
const PLUMA: StringName = &"pluma_galleguito"
const NEST: Vector2i = Vector2i(4, 5)
const NEAR: Vector2i = Vector2i(4, 9)

var rig: CreatureRig


func before_each() -> void:
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY


func _gull() -> Creature:
	return rig.creature(&"seagull", NEST)


func _fish_count(body: PlayerBody) -> int:
	return body.inventory.count_id(FISH)


# Ties every loose stack of `id` in `body`'s inventory into one jaba amarrada.
func _tie_up(body: PlayerBody, id: StringName) -> void:
	var stacks: Array[InventorySlot] = []
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			stacks.append(body.inventory.take_stack(index))
	assert_true(body.inventory.add_bundle(JABA, stacks), "the fish goes in the jaba")


func _fish_in_jaba(body: PlayerBody) -> int:
	var total: int = 0
	for slot: InventorySlot in body.inventory.slots:
		for inside: InventorySlot in slot.bundle:
			if inside.item_id == FISH:
				total += inside.count
	return total


func test_the_bait_is_real_a_gull_takes_loose_fish() -> void:
	assert_not_null(GameState.content.get_entry(&"items", FISH), "raw fish is in the catalog")
	var body := rig.player(NEAR)
	body.inventory.add(FISH, 3)
	var gull := _gull()
	rig.run(5.0)
	assert_eq(_fish_count(body), 2, "one loose fish stolen")
	assert_eq(gull.state_name(), &"FLEE")


func test_a_jaba_amarrada_keeps_the_fish_for_a_whole_minute() -> void:
	var body := rig.player(NEAR)
	body.inventory.add(FISH, 3)
	_tie_up(body, FISH)
	var gull := _gull()
	rig.run(60.0)
	assert_eq(_fish_in_jaba(body), 3, "every fish still tied up")
	assert_eq(gull.state_name(), &"PERCH", "the gull never even swooped")
	assert_false(gull.brain.history.has(&"SWOOP"))


func test_a_jaba_saves_what_is_inside_but_not_a_loose_fish_beside_it() -> void:
	var body := rig.player(NEAR)
	body.inventory.add(FISH, 2)
	_tie_up(body, FISH)
	body.inventory.add(&"coco", 1)
	_gull()
	rig.run(5.0)
	assert_eq(body.inventory.count_id(&"coco"), 0, "the loose coconut goes")
	assert_eq(_fish_in_jaba(body), 2, "the tied-up fish stays")


func test_the_shipped_pluma_de_galleguito_makes_the_gull_ignore_you() -> void:
	var body := rig.player(NEAR)
	body.inventory.add(FISH, 3)
	body.inventory.add(PLUMA, 1)
	var gull := _gull()
	rig.run(60.0)
	assert_eq(_fish_count(body), 3)
	assert_eq(gull.state_name(), &"PERCH")


func test_shooing_it_saves_the_fish_for_30_s() -> void:
	var body := rig.player(Vector2i(4, 6))
	body.inventory.add(FISH, 3)
	var gull := _gull()
	assert_true(gull.has_own_interaction(), "it can be sent off")
	assert_true(gull.shoo(body), "shoo within reach works")
	rig.run(25.0)
	assert_eq(_fish_count(body), 3, "nothing taken while it flees")
	assert_eq(gull.state_name(), &"FLEE")
	assert_false(gull.has_own_interaction(), "la-gaviota-ya-se-fue: gone already, it covers nothing with its prompt")
	while gull.state_name() == &"FLEE":
		rig.run(0.1)
	assert_true(gull.has_own_interaction(), "on its way back it can be sent off again")


func test_hitting_it_also_sends_it_off() -> void:
	var body := rig.player(Vector2i(4, 6))
	body.inventory.add(FISH, 3)
	var gull := _gull()
	gull.brain.on_struck(gull, rig.world, body)
	rig.run(25.0)
	assert_eq(_fish_count(body), 3)
	assert_eq(gull.state_name(), &"FLEE")


func test_food_kept_more_than_8_tiles_from_the_nest_is_safe() -> void:
	var body := rig.player(Vector2i(4, 15))
	body.inventory.add(FISH, 3)
	var ground := rig.pickup(FISH, 2, Vector2i(4, 16))
	var gull := _gull()
	rig.run(60.0)
	assert_eq(_fish_count(body), 3)
	assert_eq(ground.count, 2)
	assert_eq(gull.state_name(), &"PERCH")


func test_a_swimmer_is_never_robbed() -> void:
	var body := rig.player(Vector2i(6, 9))
	body.inventory.add(FISH, 3)
	body.movement_state = MovementStep.Move.SWIM
	_gull()
	rig.run(60.0)
	assert_eq(_fish_count(body), 3)


func test_at_night_gulls_stay_perched() -> void:
	rig.world.phase = DataEnums.DayPhase.NIGHT
	var body := rig.player(NEAR)
	body.inventory.add(FISH, 3)
	var gull := _gull()
	rig.run(60.0)
	assert_eq(_fish_count(body), 3)
	assert_eq(gull.state_name(), &"PERCH")

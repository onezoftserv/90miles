extends GutTest
## a-la-brasa (crafting-inventory "Roasting at a fire"), with exactly 1 player, offline: raw fish,
## crab, hutía and turtle eggs roast on the sticks over a lit fire, in their own cook time, into what
## they cook into, put on and taken off with a press; they roast only while the fire burns; a roasted
## piece comes off with half its spoilage undone and a rotten one comes off rotten; one kind at a time
## and three at most, more starting the roast over; the pot and the sticks never share a fire; a fire
## that leaves nothing drops what was on it.

const ItemEffect := EffectData.Kind
# The player's scene first: a test that loads the fire's script before the player's leaks scripts
# at exit (the two name each other), as test_fire.gd's order shows.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const SMALL_FIRE_SCENE: PackedScene = preload("res://scenes/structures/small_fire.tscn")
const FISH: StringName = &"fish_raw"
const COOKED: StringName = &"fish_cooked"
const CRAB: StringName = &"crab_raw"
const POT: StringName = &"caldero"

var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# A session with one idle body and a lit fire of `scene` under it, stepped by hand.
func _at_a_fire(scene: PackedScene = FIRE_SCENE) -> Fire:
	session = CrossingRig.make_session(self, 1)
	body = session.body(1)
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var fire := scene.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position
	fire.roast.set_physics_process(false)
	fire.light()
	return fire


func _hold(id: StringName, count: int = 1, fresh: float = -1.0) -> void:
	if count > 0:
		body.inventory.add(id, count, -1, fresh)
	body.held_slot = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index


func _press(point_owner: Node) -> void:
	(point_owner.get(&"interactable") as Interactable).interacted.emit(body)


func _pickups(id: StringName) -> int:
	var total: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == id and not item.is_queued_for_deletion():
			total += item.count
	return total


func _slot_fresh(id: StringName) -> float:
	for slot: InventorySlot in body.inventory.slots:
		if slot.item_id == id:
			return slot.spoil_left_s
	return -1.0


# --- the data ------------------------------------------------------------------------------------

func test_every_food_that_roasts_has_somewhere_to_go_and_keeps_longer_roasted() -> void:
	var roasts: int = 0
	for id: StringName in GameState.content.list_ids(&"items"):
		var raw := _item(id)
		if raw.cooks_into.is_empty():
			continue
		roasts += 1
		var done := _item(raw.cooks_into)
		assert_not_null(done, "%s roasts into an item that exists" % id)
		if done == null:
			continue
		assert_gt(raw.cook_time_s, 0.0, "%s takes a while at the fire" % id)
		assert_true(done.cooks_into.is_empty(), "%s is not roasted twice" % done.id)
		assert_true(done.spoil_s >= raw.spoil_s, "%s keeps at least as long as %s" % [done.id, id])
		for use: ItemUseData in done.uses:
			for effect: EffectData in use.effects:
				# Re-pinned 2026-12-13 (la-marea-roja): the red tide's poison, gated on its run flag,
				# survives the fire; only the raw poison must go.
				var tide: bool = effect.conditions.any(func(condition: ConditionData) -> bool: return condition.kind == ConditionData.Kind.FLAG_SET and condition.ref_id == MareaRoja.FLAG)
				assert_false(effect.kind == ItemEffect.APPLY_STATUS and effect.status == DataEnums.Status.POISON and not tide, "%s: roasting takes the raw poison away" % done.id)
	assert_gte(roasts, 4, "fish, crab, hutía and turtle eggs")


# --- on the sticks -------------------------------------------------------------------------------

func test_one_player_roasts_a_fish() -> void:
	var fire := _at_a_fire()
	var sticks: Asador = fire.roast
	assert_eq(sticks.point_prompt(body), &"", "nothing in hand, nothing on the sticks")
	_hold(FISH)
	assert_eq(sticks.point_prompt(body), Asador.PROMPT_PUT)
	assert_eq(sticks.prompt_target(body, "es"), _item(FISH).name_es)
	_press(sticks)
	assert_eq(sticks.count, 1)
	assert_eq(body.inventory.count_id(FISH), 0, "it went on the sticks")
	body.held_slot = -1
	assert_eq(sticks.point_prompt(body), Asador.PROMPT_TAKE)
	assert_eq(sticks.prompt_target(body, "es"), _item(FISH).name_es, "still raw")
	sticks.advance(_item(FISH).cook_time_s - 0.1)
	assert_false(sticks.cooked)
	sticks.advance(0.2)
	assert_true(sticks.cooked, "roasted in the fish's own cook time")
	assert_eq(sticks.prompt_target(body, "es"), _item(COOKED).name_es)
	_press(sticks)
	assert_eq(body.inventory.count_id(COOKED), 1, "a roasted fish in the bag")
	assert_eq(sticks.count, 0, "and the sticks are bare")
	assert_eq(sticks.point_prompt(body), &"")


func test_it_roasts_only_while_the_fire_burns() -> void:
	var fire := _at_a_fire()
	var sticks: Asador = fire.roast
	_hold(FISH)
	_press(sticks)
	fire.put_out()
	sticks.advance(60.0)
	assert_false(sticks.cooked, "embers roast nothing")
	_hold(FISH)
	assert_eq(sticks.point_prompt(body), Asador.PROMPT_TAKE, "nothing more goes on a cold fire")
	fire.light()
	sticks.advance(_item(FISH).cook_time_s)
	assert_true(sticks.cooked, "lit again, it goes on roasting")


func test_a_piece_taken_off_raw_comes_back_raw() -> void:
	var fire := _at_a_fire()
	var sticks: Asador = fire.roast
	_hold(FISH)
	_press(sticks)
	sticks.advance(5.0)
	body.held_slot = -1
	_press(sticks)
	assert_eq(body.inventory.count_id(FISH), 1)
	assert_eq(body.inventory.count_id(COOKED), 0)


func test_one_kind_three_at_most_and_more_starts_the_roast_over() -> void:
	var fire := _at_a_fire()
	var sticks: Asador = fire.roast
	_hold(FISH, 2)
	_press(sticks)
	assert_eq(sticks.count, 2, "the whole stack goes on with one press")
	sticks.advance(10.0)
	_hold(FISH)
	_press(sticks)
	assert_eq(sticks.count, 3)
	assert_almost_eq(sticks.cook_left_s, _item(FISH).cook_time_s, 0.001, "more on the sticks: the roast starts over")
	_hold(FISH)
	assert_eq(sticks.point_prompt(body), Asador.PROMPT_TAKE, "three is all the sticks hold")
	body.inventory.remove_id(FISH, 1)
	_hold(CRAB)
	assert_eq(sticks.point_prompt(body), Asador.PROMPT_TAKE, "a crab waits for the fish to come off")
	sticks.advance(_item(FISH).cook_time_s)
	# Every slot but one full: one stack of two roasted fish fits.
	for index: int in range(1, body.inventory.slots.size()):
		var filler := body.inventory.slots[index]
		filler.item_id = &"rope"
		filler.count = 1
		filler.uses_left = 0
	body.inventory.slots[0].clear()
	body.held_slot = -1
	_press(sticks)
	assert_eq(body.inventory.count_id(COOKED), 2, "two fit in the one free slot")
	assert_eq(sticks.count, 1, "what does not fit stays on the sticks")
	assert_true(sticks.cooked, "still roasted")


func test_a_roasted_piece_comes_off_with_half_its_spoilage_undone() -> void:
	var fire := _at_a_fire()
	var sticks: Asador = fire.roast
	var raw := _item(FISH)
	var done := _item(COOKED)
	_hold(FISH, 1, raw.spoil_s * 0.5)
	_press(sticks)
	sticks.advance(raw.cook_time_s)
	body.held_slot = -1
	_press(sticks)
	# It spoiled on the sticks until it was done: 450 - 20 s left of 900, then half the rest undone.
	var left_raw: float = raw.spoil_s * 0.5 - raw.cook_time_s
	assert_almost_eq(_slot_fresh(COOKED), done.spoil_s * (1.0 + left_raw / raw.spoil_s) / 2.0, 1.0, "half of what had gone comes back")


func test_a_rotten_fish_comes_off_rotten() -> void:
	var fire := _at_a_fire()
	var sticks: Asador = fire.roast
	_hold(FISH, 1, 0.0)
	_press(sticks)
	sticks.advance(_item(FISH).cook_time_s)
	body.held_slot = -1
	_press(sticks)
	var slot := body.inventory.slots[0]
	assert_eq(slot.item_id, COOKED)
	assert_eq(Spoilage.state(_item(COOKED), slot), Spoilage.State.PODRIDO, "lo podrido, asado, sigue podrido")


func test_a_raw_fish_left_on_a_cold_fire_spoils_there() -> void:
	var fire := _at_a_fire()
	var sticks: Asador = fire.roast
	_hold(FISH, 1, 10.0)
	_press(sticks)
	fire.put_out()
	sticks.advance(20.0)
	body.held_slot = -1
	_press(sticks)
	var slot := body.inventory.slots[0]
	assert_eq(slot.item_id, FISH)
	assert_eq(Spoilage.state(_item(FISH), slot), Spoilage.State.PODRIDO)


func test_the_pot_and_the_sticks_never_share_a_fire() -> void:
	var fire := _at_a_fire()
	var sticks: Asador = fire.roast
	var pot: Caldero = fire.pot
	_hold(POT)
	_press(pot)
	assert_true(pot.mounted)
	_hold(FISH)
	assert_eq(sticks.point_prompt(body), &"", "the pot is on the fire")
	assert_eq(pot.point_prompt(body), Caldero.PROMPT_ADD, "so the fish goes in the pot")
	var other := _at_a_fire()
	_hold(FISH)
	_press(other.roast)
	_hold(POT)
	assert_eq(other.pot.point_prompt(body), &"", "the sticks are busy: no pot on this fire")
	body.held_slot = -1
	_press(other.roast)
	assert_eq(other.roast.count, 0, "the fish is off")
	_hold(POT, 0)
	assert_eq(other.pot.point_prompt(body), Caldero.PROMPT_SET, "so the pot can be set")


func test_wood_or_a_tool_in_hand_reaches_the_fire_past_the_sticks() -> void:
	var fire := _at_a_fire()
	_hold(FISH)
	_press(fire.roast)
	assert_eq(fire.roast.count, 1)
	_hold(&"knife")
	assert_eq(fire.roast.point_prompt(body), &"", "a knife in hand: the sticks offer nothing")
	assert_eq(_pick_at(fire), fire.interactable, "so the press puts the fire out, as with the pot")
	fire.burn_left_s = fire.tuning.fire_low_s
	fire.low = true
	_hold(&"driftwood")
	assert_eq(_pick_at(fire), fire.feed_point, "wood in hand feeds a fire burning low while the fish roasts")
	body.held_slot = -1
	assert_eq(_pick_at(fire), fire.roast.interactable, "an empty hand takes the fish off")
	_hold(CRAB)
	assert_eq(_pick_at(fire), fire.roast.interactable, "so does other food that roasts")
	assert_eq(fire.roast.point_prompt(body), Asador.PROMPT_TAKE)


# What a press by the body would reach among the fire's points, as the host's press picks.
func _pick_at(fire: Fire) -> Interactable:
	var nearby: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if node is Interactable and fire.is_ancestor_of(node):
			nearby.append(node as Interactable)
	return InteractionPicker.pick(body.global_position, nearby, body)


func test_a_fogatica_drops_what_was_on_its_sticks() -> void:
	var fire := _at_a_fire(SMALL_FIRE_SCENE)
	fire.leaves_nothing = true
	var sticks: Asador = fire.roast
	_hold(CRAB)
	_press(sticks)
	sticks.advance(5.0)
	fire.put_out()
	assert_eq(_pickups(CRAB), 1, "the crab lies where the fire was, still raw")

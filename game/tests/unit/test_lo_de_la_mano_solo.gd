extends GutTest
## lo-de-la-mano with exactly 1 player, offline: what is used, eaten or paid leaves the stack in the
## hand; a craft with no room lies at the feet; the line is offered to someone standing on the bottom
## and still; an unknown plant keeps its secret at a trader; a player the host already knows can still
## trade with an empty list of their own; and what a fire or a trap gives back is as it went in.

const RAMON: StringName = &"ramon"
const FISH: StringName = &"fish_cooked"
const RAW: StringName = &"fish_raw"
const LINE: StringName = &"fishing_line"
const PLANT: StringName = &"manzanillo"
const T := DataEnums.Terrain

var rig: PeopleRig
var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	rig = PeopleRig.new(self, "test_lo_de_la_mano")
	rig.before()


func after_each() -> void:
	rig.after()


func _alone() -> void:
	session = CrossingRig.make_session(self, 1)
	body = session.body(1)
	body.set_physics_process(false)
	_empty(body)


func _empty(who: PlayerBody) -> void:
	for slot: InventorySlot in who.inventory.slots:
		slot.clear()


func _put(who: PlayerBody, index: int, id: StringName, count: int, fresh: float = -1.0) -> void:
	var slot := who.inventory.slots[index]
	slot.item_id = id
	slot.count = count
	slot.spoil_left_s = fresh


func _lying(id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == id and not item.is_queued_for_deletion():
			found.append(item)
	return found


func test_solo_the_stack_used_is_the_one_that_goes_down() -> void:
	_alone()
	_put(body, 0, FISH, 2, 400.0)
	_put(body, 1, FISH, 1, 0.0)
	assert_true(session.use_for(1, 1, 0, 0), "eats the rotten one")
	assert_eq(body.inventory.slots[0].count, 2, "the fresh ones stay")
	assert_true(body.inventory.slots[1].is_empty())


func test_solo_a_price_comes_from_the_hand_first() -> void:
	_alone()
	_put(body, 0, FISH, 2, 400.0)
	_put(body, 1, FISH, 1, 0.0)
	assert_false(body.inventory.take_from_hand(1, 4), "not that many")
	assert_eq(body.inventory.count_id(FISH), 3, "and nothing moved")
	assert_true(body.inventory.take_from_hand(1, 2))
	assert_true(body.inventory.slots[1].is_empty())
	assert_eq(body.inventory.slots[0].count, 1, "the rest from the other stack")


func test_solo_a_craft_with_no_room_lies_at_the_feet() -> void:
	_alone()
	var recipe := GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData
	var index: int = 0
	for id: StringName in recipe.inputs:
		_put(body, index, id, recipe.inputs[id] + 1)
		index += 1
	while index < body.inventory.slots.size():
		_put(body, index, &"knife", 1)
		index += 1
	body.inventory.tuning = body.inventory.tuning.duplicate() as CraftingTuning
	body.inventory.tuning.weight_limit = INF
	assert_true(body.crafter._finish(recipe), "the work is not wasted")
	assert_eq(body.inventory.count_id(recipe.output_item_id), 0)
	assert_eq(_lying(recipe.output_item_id).size(), 1, "it lies where they stand")
	for id: StringName in recipe.inputs:
		assert_eq(body.inventory.count_id(id), 1, "%s spent" % id)


func test_solo_the_line_waits_for_someone_standing_still_on_the_bottom() -> void:
	_alone()
	var work: HandWork = body.crafter.hand_work
	var sea := GridTerrain.new()
	for y: int in range(0, 9):
		for x: int in range(0, 9):
			sea.set_cell(Vector2i(x, y), T.SHALLOWS if x < 5 else T.DEEP)
	body.terrain = sea
	_put(body, 0, LINE, 1)
	body.inventory.slots[0].uses_left = 25
	body.held_slot = 0
	body.global_position = IslandLayout.cell_center(Vector2i(4, 4))
	assert_eq(work.verb_for(body), HandWork.Verb.LINE, "standing in the shallows")
	body.intent = MoveIntent.create(Vector2.RIGHT, false, false, false)
	assert_eq(work.verb_for(body), HandWork.Verb.NONE, "not on every step of a walk")
	body.intent = MoveIntent.create(Vector2.RIGHT, false, false, true)
	assert_eq(work.verb_for(body), HandWork.Verb.LINE, "a hold under way is not cut by the offer")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.global_position = IslandLayout.cell_center(Vector2i(6, 4))
	assert_eq(work.verb_for(body), HandWork.Verb.NONE, "not while swimming")


func test_solo_an_unknown_plant_keeps_its_secret_at_a_trader() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var me := shell.session.body(1)
	var plant := GameState.content.get_entry(&"items", PLANT) as ItemData
	assert_not_null(PlantLooks.look_for(plant, shell.session), "nobody knows it yet")
	PeopleRig.hold(me, PLANT, 3)
	keeper.trade.panel.show_for(keeper.talk_of(RAMON).npc, TraderData.of(RAMON), keeper.body_of(RAMON))
	for row: String in keeper.trade.panel.row_texts():
		assert_false(row.contains(plant.get_display_name("es")), row)
		assert_false(row.contains(plant.count_name("es")), row)


func test_solo_the_window_opens_for_someone_only_the_host_remembers() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var me := shell.session.body(1)
	me.global_position = keeper.body_of(RAMON).global_position + Vector2(8.0, 0.0)
	PeopleRig.talk(shell, RAMON)
	# As a new connection starts: the host's talk knows this body, this peer's list is empty.
	keeper._met_here.clear()
	keeper.body_of(RAMON).interactable.use(me)
	for press: int in 24:
		keeper.panel.press()
	assert_true(keeper.met(RAMON))
	assert_true(keeper.trade.panel.is_open(), "the talk ends in the trade window")


func test_solo_a_dying_fire_gives_back_what_went_in() -> void:
	_alone()
	var fire := (load("res://scenes/structures/fire.tscn") as PackedScene).instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.leaves_nothing = true
	fire.light()
	fire.pot.restore(true, [RAW, &"rum"] as Array[StringName], true, [0.0, -1.0] as Array[float])
	fire.pot.spill()
	assert_eq(_lying(RAW)[0].spoil_left_s, 0.0, "rotten fish is still rotten")
	assert_eq(_lying(&"rum")[0].uses_left, 1, "a swig, not a bottle")


func test_solo_the_how_to_page_leaves_the_bubble_free() -> void:
	var shell := rig.shell()
	var card := LibretaKeeper.of(shell.session).card
	card.clear()
	card.show_page("Cómo se juega", "WASD: caminar. E: usar. Una línea que ocupe su sitio en la hoja.", 5.0, true)
	await wait_process_frames(2)
	assert_gt(card.card_rect().position.y, 180.0, "under the balsero, not over their head")
	assert_lte(card.card_rect().end.y, 300.5)

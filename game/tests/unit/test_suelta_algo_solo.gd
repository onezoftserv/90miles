extends GutTest
## suelta-algo (crafting-inventory "Setting a stack down") with exactly 1 player, offline: the bag's own row
## told a lone player to drop something and no key did. Holding the give button with nobody in reach lays the
## whole stack in hand at their feet, as it was: uses, freshness and what a bundle holds.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const HOST: int = CoopSession.HOST_ID
const R := SetDown.Reason
const DRY: Vector2i = Vector2i(3, 3)
const DEEP: Vector2i = Vector2i(9, 3)

var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	session = SESSION_SCENE.instantiate() as CoopSession
	var ground := GridTerrain.new()
	ground.set_cell(DEEP, DataEnums.Terrain.DEEP)
	session.terrain = ground
	add_child_autofree(session)
	session.start()
	body = session.body(HOST)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.position = IslandLayout.cell_center(DRY)


func after_each() -> void:
	Input.action_release(InventoryStrip.GIVE_ACTION)
	NetManager.leave()


func _lying() -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		if not node.is_queued_for_deletion():
			found.append(node as WorldItem)
	return found


func test_solo_holding_the_button_lays_the_whole_stack() -> void:
	body.inventory.add(&"driftwood", 3)
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, true)
	hud.strip.refresh()
	assert_string_ends_with(hud.strip.item_line.text, "[G] Soltar")
	watch_signals(hud.strip)
	Input.action_press(InventoryStrip.GIVE_ACTION)
	await wait_seconds(0.2)
	assert_eq(body.inventory.count_id(&"driftwood"), 3, "a tap drops nothing")
	await wait_seconds(0.6)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	assert_signal_emit_count(hud.strip, "set_down_sent", 1, "one press, one stack")
	assert_eq(body.inventory.count_id(&"driftwood"), 0)
	assert_eq(_lying().size(), 1)
	assert_eq(_lying()[0].count, 3)
	_lying()[0].interactable.interacted.emit(body)
	assert_eq(body.inventory.count_id(&"driftwood"), 3, "and it is taken back like anything on the ground")


func test_it_makes_room_in_a_full_bag() -> void:
	while body.inventory.room_for(&"driftwood") == Inventory.Room.ROOM_OK:
		body.inventory.add(&"driftwood", 1)
	assert_ne(body.inventory.room_for(&"rope"), Inventory.Room.ROOM_OK)
	assert_not_null(session.set_down_for(HOST, 0))
	assert_eq(body.inventory.room_for(&"rope"), Inventory.Room.ROOM_OK)


func test_uses_and_freshness_stay_and_the_ground_is_no_icebox() -> void:
	var food: StringName = &""
	for id: StringName in GameState.content.list_ids(&"items"):
		if (GameState.content.get_entry(&"items", id) as ItemData).spoil_s > 0.0:
			food = id
			break
	body.inventory.add(food, 1, -1, 50.0)
	var laid := session.set_down_for(HOST, 0)
	laid.age(20.0)
	laid.interactable.interacted.emit(body)
	assert_almost_eq(body.inventory.slots[0].spoil_left_s, 30.0, 0.5, "it went on spoiling")
	body.inventory.slots[0].clear()
	body.inventory.add(&"knife", 1, 2)
	laid = session.set_down_for(HOST, 0)
	laid.interactable.interacted.emit(body)
	assert_eq(body.inventory.slots[0].uses_left, 2)


func test_a_sealed_bundle_goes_down_and_comes_back_whole() -> void:
	var rope := InventorySlot.new()
	rope.item_id = &"rope"
	rope.count = 2
	assert_true(body.inventory.add_bundle(JabaTuning.standard().bundle_item_id, [rope] as Array[InventorySlot]))
	var before: float = body.inventory.weight()
	var laid := session.set_down_for(HOST, 0)
	assert_eq(body.inventory.weight(), 0.0)
	assert_gt(laid.heft, 0.0)
	while body.inventory.room_for(&"driftwood") == Inventory.Room.ROOM_OK:
		body.inventory.add(&"driftwood", 1)
	assert_ne(BagRoom.why(laid.interactable, body), Inventory.Room.ROOM_OK, "the row counts what is inside")
	laid.interactable.interacted.emit(body)
	assert_false(laid.is_queued_for_deletion(), "no room: it stays, whole")
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	laid.interactable.interacted.emit(body)
	assert_eq(body.inventory.weight(), before)
	assert_eq(body.inventory.slots[0].bundle.size(), 1)


func test_two_stacks_lie_side_by_side() -> void:
	body.inventory.add(&"rope", 1)
	body.inventory.add(&"driftwood", 1)
	var first := session.set_down_for(HOST, 0)
	var second := session.set_down_for(HOST, 1)
	assert_gte(first.position.distance_to(second.position), SetDown.APART_PX)


func test_what_is_not_set_down() -> void:
	assert_eq(SetDown.check(body, 0, false), R.EMPTY)
	body.inventory.add(&"driftwood", 1)
	assert_eq(SetDown.check(body, 0, true), R.AT_SEA)
	body.position = IslandLayout.cell_center(DEEP)
	assert_eq(SetDown.check(body, 0, false), R.DEEP)
	assert_null(session.set_down_for(HOST, 0), "the host refuses it too")
	assert_eq(body.inventory.count_id(&"driftwood"), 1)
	body.position = IslandLayout.cell_center(DRY)
	body.inventory.slots[0].worn = true
	assert_eq(SetDown.check(body, 0, false), R.WORN)
	body.inventory.slots[0].worn = false
	var medal := ItemData.new()
	medal.id = &"medal_fixture"
	medal.tags = [DataEnums.ItemTag.KEEPSAKE] as Array[DataEnums.ItemTag]
	body.inventory.register(medal)
	body.inventory.add(&"medal_fixture", 1)
	assert_eq(SetDown.check(body, 1, false), R.KEEPSAKE)
	var words := HudText.load_default()
	for reason: SetDown.Reason in SetDown.REFUSAL_KEYS:
		assert_ne(SetDown.refusal_line(reason, words, "es"), "")
		assert_ne(SetDown.refusal_line(reason, words, "en"), "")


func test_picking_it_up_again_pays_nothing_twice() -> void:
	var good := EffectData.new()
	good.kind = EffectData.Kind.METER_ADD
	good.meter = DataEnums.Meter.MORALE
	good.amount = 5.0
	var item := GameState.content.get_entry(&"items", &"rope") as ItemData
	var kept: Array[EffectData] = item.pickup_effects
	item.pickup_effects = [good] as Array[EffectData]
	body.meters.morale = 50.0
	body.inventory.add(&"rope", 1)
	session.set_down_for(HOST, 0).interactable.interacted.emit(body)
	assert_eq(body.meters.morale, 50.0)
	item.pickup_effects = kept

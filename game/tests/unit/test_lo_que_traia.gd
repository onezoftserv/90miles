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

extends GutTest
## el-pop, with exactly 1 player, offline: a slot that gains (a new item, or more of the one it
## holds) hops its icon 3 px and lands in 0.2 s; a slot that loses, or the first showing after a
## bind, does not hop.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _hud() -> RunHud:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	return hud


func test_the_pure_hop() -> void:
	var slot := StripSlot.new()
	add_child_autofree(slot)
	assert_eq(slot.hop_px(), 0)
	slot.hop()
	var highest: int = 0
	for i: int in 12:
		slot._process(1.0 / 60.0)
		highest = maxi(highest, slot.hop_px())
		assert_eq(slot.icon.position.y, StripSlot.ICON_RECT.position.y - slot.hop_px(), "the icon rides the hop")
	assert_eq(highest, roundi(StripSlot.HOP_PX), "3 px at its top")
	assert_eq(slot.hop_px(), 0, "landed after 0.2 s")
	assert_eq(slot.icon.position, StripSlot.ICON_RECT.position)


func test_a_gain_hops_and_a_loss_does_not_solo() -> void:
	var hud := _hud()
	var strip := hud.strip
	var inventory := strip.body.inventory
	inventory.add(&"coco", 1)
	strip.refresh()
	var coco := strip.slot_view(0)
	coco._process(StripSlot.HOP_S / 2.0)
	assert_gt(coco.hop_px(), 0, "a new coconut hops")
	coco._process(StripSlot.HOP_S)
	inventory.add(&"coco", 1)
	strip.refresh()
	coco._process(StripSlot.HOP_S / 2.0)
	assert_gt(coco.hop_px(), 0, "a second one hops again")
	coco._process(StripSlot.HOP_S)
	inventory.remove_id(&"coco", 1)
	strip.refresh()
	coco._process(StripSlot.HOP_S / 2.0)
	assert_eq(coco.hop_px(), 0, "a loss does not hop")


func test_a_bind_shows_without_a_hop() -> void:
	var hud := _hud()
	var strip := hud.strip
	var body := strip.body
	body.inventory.add(&"coco", 2)
	strip.refresh()
	strip.slot_view(0)._process(StripSlot.HOP_S)
	strip.bind(body, hud.session)
	var coco := strip.slot_view(0)
	coco._process(StripSlot.HOP_S / 2.0)
	assert_eq(coco.hop_px(), 0, "shown again, not gained")


# la-mano: choosing a slot that holds something hops its icon once; choosing an empty slot does not,
# and the slot left behind stays down.
func test_la_mano_a_chosen_slot_hops_solo() -> void:
	var hud := _hud()
	var strip := hud.strip
	var inventory := strip.body.inventory
	for slot: InventorySlot in inventory.slots:
		slot.clear()
	inventory.add(&"coco", 1)
	inventory.add(&"knife", 1)
	strip.refresh()
	for i: int in 3:
		strip.slot_view(i)._process(StripSlot.HOP_S)
	strip.select(0)
	strip.refresh()
	strip.slot_view(0)._process(StripSlot.HOP_S)
	strip.select(1)
	strip.refresh()
	var knife := strip.slot_view(1)
	knife._process(StripSlot.HOP_S / 2.0)
	assert_gt(knife.hop_px(), 0, "the chosen knife hops")
	assert_eq(strip.slot_view(0).hop_px(), 0, "the coconut left behind stays down")
	knife._process(StripSlot.HOP_S)
	strip.select(5)
	strip.refresh()
	strip.slot_view(5)._process(StripSlot.HOP_S / 2.0)
	assert_eq(strip.slot_view(5).hop_px(), 0, "an empty slot has nothing to hop")

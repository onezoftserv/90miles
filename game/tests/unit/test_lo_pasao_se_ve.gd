extends GutTest
## lo-pasao-se-ve (inventory-hud "Freshness on the item line", "A cure shows while it is needed"): the
## strip shows at a glance, by shape and tint, which food has turned. 1 player, offline.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")

var body: PlayerBody = null
var strip: InventoryStrip = null


func before_each() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"crab_cooked", 2)
	body.inventory.changed.emit()
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	strip = hud.strip


func after_each() -> void:
	NetManager.leave()


# The crab's slot with `share` of its freshness left and a player this hungry.
func _crab(share: float, hunger: float) -> StripSlot:
	body.meters.hunger = hunger
	var slot: InventorySlot = body.inventory.slots[0]
	slot.spoil_left_s = body.inventory.item_for(slot.item_id).spoil_s * share
	body.inventory.changed.emit()
	return strip.slot_view(0)


func test_turned_food_shows_its_tint_and_its_smell() -> void:
	var view: StripSlot = _crab(1.0, 40.0)
	assert_eq(view.icon.modulate, Color.WHITE)
	assert_eq(view.smells(), 0)
	view = _crab(0.1, 40.0)
	assert_eq(view.icon.modulate, StripSlot.SPOIL_TINTS[Spoilage.State.PASADO], "the dimming pass leaves the tint")
	assert_eq(view.smells(), 1)
	view = _crab(0.0, 40.0)
	assert_eq(view.icon.modulate, StripSlot.SPOIL_TINTS[Spoilage.State.PODRIDO])
	assert_eq(view.smells(), 2)


func test_a_slot_that_would_be_refused_keeps_both() -> void:
	var view: StripSlot = _crab(0.1, 100.0)
	assert_true(view.dimmed, "nobody eats on a full belly")
	var tint: Color = StripSlot.SPOIL_TINTS[Spoilage.State.PASADO]
	assert_eq(view.icon.modulate, Color(tint.r, tint.g, tint.b, StripSlot.DIM.a))
	assert_eq(view.smells(), 1)


func test_the_smell_goes_with_the_food() -> void:
	assert_eq(_crab(0.0, 40.0).smells(), 2)
	body.inventory.slots[0].clear()
	body.inventory.changed.emit()
	assert_eq(strip.slot_view(0).smells(), 0)
	body.meters.thirst = 40.0
	body.inventory.add(&"coco", 1)
	assert_eq(strip.slot_view(0).icon.modulate, Color.WHITE)
	assert_eq(strip.slot_view(0).smells(), 0)

extends GutTest
## la-cura (inventory-hud "A cure shows while it is needed"): with exactly 1 player, offline, a strip
## slot whose item cures a status the player has now pulses until the status ends; nothing else
## does, and "Reducir destellos" holds the mark steady instead of pulsing it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")

var _reduce_before: bool = false


func before_each() -> void:
	NetManager.start_solo()
	_reduce_before = HurtCues.reduce_flashes


func after_each() -> void:
	HurtCues.reduce_flashes = _reduce_before
	NetManager.leave()


func _solo() -> Array:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	var body := session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.changed.emit()
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	return [body, hud.strip]


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


func test_solo_the_sabila_pulses_only_while_the_player_bleeds() -> void:
	var parts: Array = await _solo()
	var body: PlayerBody = parts[0]
	var strip: InventoryStrip = parts[1]
	body.inventory.add(&"aloe", 1)
	body.inventory.add(&"coco", 1)
	await wait_process_frames(2)
	var aloe: int = _slot_of(body, &"aloe")
	var coco: int = _slot_of(body, &"coco")
	assert_false(strip.slot_view(aloe).cure, "no wound, no pulse")
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	await wait_process_frames(2)
	assert_true(strip.slot_view(aloe).cure, "bleeding: the sábila's slot pulses")
	assert_false(strip.slot_view(coco).cure, "a coconut cures nothing")
	body.meters.set_status(DataEnums.Status.BLEEDING, false)
	await wait_process_frames(2)
	assert_false(strip.slot_view(aloe).cure, "the wound closed: the pulse stops")


func test_solo_the_sabila_pulses_for_a_sunburn_too() -> void:
	var parts: Array = await _solo()
	var body: PlayerBody = parts[0]
	var strip: InventoryStrip = parts[1]
	body.inventory.add(&"aloe", 1)
	body.meters.set_status(DataEnums.Status.SUNBURN, true)
	await wait_process_frames(2)
	assert_true(strip.slot_view(_slot_of(body, &"aloe")).cure, "sábila cures Quemao")


func test_the_pulse_breathes_and_holds_steady_with_reduced_flashes() -> void:
	var view := StripSlot.new()
	add_child_autofree(view)
	view.set_cure(true)
	HurtCues.reduce_flashes = false
	var low: float = view.cure_alpha_at(0.0)
	var high: float = view.cure_alpha_at(StripSlot.CURE_PERIOD_S / 2.0)
	assert_true(high > low, "the mark brightens and dims over a period")
	HurtCues.reduce_flashes = true
	assert_eq(view.cure_alpha_at(0.0), view.cure_alpha_at(StripSlot.CURE_PERIOD_S / 2.0), "steady with Reducir destellos")
	assert_true(view.cure_alpha_at(0.0) > 0.0, "still shown")

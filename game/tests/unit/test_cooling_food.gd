extends GutTest
## cooling-food (crafting-inventory "Cooling food", inventory-hud "The effect line names the
## cooling"), with exactly 1 player, offline: coconut water and fruit lower Calor by the amount their
## item file states, through the ordinary use path; a cooling is something to gain only while there
## is heat to lose; and the selected item's effect line says it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const R := ItemUser.Reason
const M := DataEnums.Meter
## Item id -> Calor change of its first use, as the item files state it.
const COOLING: Dictionary[StringName, float] = {
	&"coco": -20.0,
	&"mango": -10.0,
	&"guanabana": -12.0,
	&"sea_grapes": -4.0,
}

var session: CoopSession
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()


func after_each() -> void:
	NetManager.leave()


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _cooling_of(action: ItemUseData) -> float:
	var total: float = 0.0
	for effect: EffectData in action.effects:
		if UseOutcome.cools(effect):
			total += effect.amount
	return total


func _slot_of(item_id: StringName) -> int:
	for i: int in me.inventory.slots.size():
		if me.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _full() -> void:
	for meter: DataEnums.Meter in [M.THIRST, M.HUNGER, M.ENERGY, M.MORALE, M.HEALTH]:
		me.meters.set_value(meter, 100.0)


func test_the_item_files_state_the_cooling() -> void:
	for id: StringName in COOLING:
		assert_eq(_cooling_of(_item(id).uses[0]), COOLING[id], String(id))


func test_every_way_into_a_coconut_cools() -> void:
	var coco := _item(&"coco")
	assert_eq(_cooling_of(coco.uses[0]), -20.0, "opened with a blade")
	assert_eq(_cooling_of(coco.uses[1]), -20.0, "given to a teammate")
	assert_eq(coco.uses[1].effects[coco.uses[1].effects.size() - 1].target, EffectData.Target.USE_TARGET, "it cools whoever drinks")
	assert_eq(_cooling_of(coco.uses[2]), -10.0, "cracked on a rock: half the water")


func test_solo_a_coconut_lowers_calor_by_20() -> void:
	me.meters.set_value(M.THIRST, 50.0)
	me.meters.heat = 60.0
	me.inventory.add(&"knife", 1)
	me.inventory.add(&"coco", 1)
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"coco"), 0, 0))
	assert_almost_eq(me.meters.heat, 40.0, 0.01)
	assert_almost_eq(me.meters.thirst, 65.0, 0.01)


func test_solo_fruit_is_a_sunstroke_tool_with_a_full_belly() -> void:
	_full()
	me.meters.heat = 50.0
	me.inventory.add(&"mango", 1)
	assert_eq(ItemUser.check(me, _slot_of(&"mango"), 0), R.OK, "nothing to feed, heat to lose")
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"mango"), 0, 0))
	assert_almost_eq(me.meters.heat, 40.0, 0.01)


func test_solo_with_no_heat_and_everything_full_a_fruit_is_still_nothing_to_do() -> void:
	_full()
	me.meters.heat = 0.0
	me.inventory.add(&"mango", 1)
	assert_eq(ItemUser.check(me, _slot_of(&"mango"), 0), R.NOTHING_TO_DO)
	assert_false(session.use_for(CoopSession.HOST_ID, _slot_of(&"mango"), 0, 0), "the host refuses it")
	assert_eq(me.inventory.count_id(&"mango"), 1, "and the mango stays")


func test_calor_never_goes_below_0() -> void:
	me.meters.set_value(M.HUNGER, 50.0)
	me.meters.heat = 5.0
	me.inventory.add(&"mango", 1)
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(&"mango"), 0, 0))
	assert_eq(me.meters.heat, 0.0)


func test_only_a_loss_of_heat_at_once_counts_as_a_cooling() -> void:
	var effect := EffectData.new()
	effect.meter = M.HEAT
	effect.amount = -10.0
	assert_true(UseOutcome.cools(effect))
	assert_true(UseOutcome.tried(effect))
	effect.amount = 10.0
	assert_false(UseOutcome.cools(effect), "heating up is no cooling")
	effect.amount = -10.0
	effect.duration_s = 30.0
	assert_false(UseOutcome.tried(effect), "a change over time is not tried, as before")
	effect.duration_s = 0.0
	effect.meter = M.ENERGY
	assert_false(UseOutcome.tried(effect), "any other loss still counts as doing something")


func test_the_effect_line_names_the_cooling() -> void:
	var words := HudText.load_default()
	me.meters.set_value(M.THIRST, 50.0)
	me.meters.set_value(M.HUNGER, 50.0)
	me.meters.set_value(M.ENERGY, 50.0)
	me.meters.heat = 60.0
	var line_es: String = EffectLine.text(_item(&"coco").uses[0], me, null, words, "es")
	assert_eq(line_es, "Sed +15 · Hambre +5 · Energía +10 · Calor -20")
	assert_string_contains(EffectLine.text(_item(&"mango").uses[0], me, null, words, "en"), "Heat -10")
	assert_lte(HudStyle.text_px(line_es), EffectLine.MAX_PX, "the coconut's line fits the notice row")

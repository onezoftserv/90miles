class_name Spoilage
extends RefCounted
## salpreso (crafting-inventory "Spoilage"): what state a stack of food is in and what that does to
## eating it. Pure: the host and the HUD read the same answer from the same slot.

enum State {
	FRESH,
	PASADO,
	PODRIDO,
}

## The HudText line of each state's word; FRESH has none.
const WORD_KEYS: Dictionary[int, StringName] = {
	State.PASADO: &"spoil_pasado",
	State.PODRIDO: &"spoil_podrido",
}
const LABEL: String = "%s (%s)"

static var _tuning: FoodTuning = null


static func tuning() -> FoodTuning:
	if _tuning == null:
		_tuning = FoodTuning.standard()
	return _tuning


## The share of its freshness `slot` has left, 0 to 1; 1 for an item that never spoils.
static func fraction(item: ItemData, slot: InventorySlot) -> float:
	if item == null or slot == null or item.spoil_s <= 0.0:
		return 1.0
	return clampf(slot.spoil_left_s / item.spoil_s, 0.0, 1.0)


## FRESH, PASADO or PODRIDO; FRESH for an item that never spoils.
static func state(item: ItemData, slot: InventorySlot, numbers: FoodTuning = null) -> State:
	if item == null or slot == null or item.spoil_s <= 0.0:
		return State.FRESH
	if slot.spoil_left_s <= 0.0:
		return State.PODRIDO
	var rules: FoodTuning = numbers if numbers != null else tuning()
	return State.PASADO if fraction(item, slot) < rules.pasado_below else State.FRESH


## la-nevera: `delta` seconds of freshness pass for the stack `slot` of `item` (a stack of an item
## that never spoils, an empty one or one already podrido does not change). Returns whether its
## state changed (fresh, pasado, podrido). The clock of every stack: carried, in a cajón, in a pit,
## tied in a bundle at its kind's pace, lying on an open bundle.
static func advance(item: ItemData, slot: InventorySlot, delta: float) -> bool:
	if item == null or slot == null or slot.is_empty() or item.spoil_s <= 0.0 or slot.spoil_left_s <= 0.0 or delta <= 0.0:
		return false
	var before: State = state(item, slot)
	slot.spoil_left_s = maxf(slot.spoil_left_s - delta, 0.0)
	return state(item, slot) != before


## The state of the stack in `actor`'s slot `slot_index`.
static func state_at(actor: PlayerBody, slot_index: int) -> State:
	if actor == null or slot_index < 0 or slot_index >= actor.inventory.slots.size():
		return State.FRESH
	var slot := actor.inventory.slots[slot_index]
	return state(actor.inventory.item_for(slot.item_id), slot) if not slot.is_empty() else State.FRESH


## `action` as it goes for food in `food_state`: itself when fresh; else a copy whose meter gains at
## once are weaker (the state's factor) and, podrido, with the tuning's harm after them.
static func action_for(action: ItemUseData, food_state: State, numbers: FoodTuning = null) -> ItemUseData:
	if action == null or food_state == State.FRESH:
		return action
	var rules: FoodTuning = numbers if numbers != null else tuning()
	var factor: float = rules.pasado_gain_factor if food_state == State.PASADO else rules.podrido_gain_factor
	var turned := action.duplicate() as ItemUseData
	var effects: Array[EffectData] = []
	for effect: EffectData in action.effects:
		if effect != null and effect.kind == EffectData.Kind.METER_ADD and effect.amount > 0.0 and effect.duration_s <= 0.0 and effect.delay_s <= 0.0 and effect.limit == EffectData.Limit.NONE:
			var weaker := effect.duplicate() as EffectData
			weaker.amount = effect.amount * factor
			effects.append(weaker)
		else:
			effects.append(effect)
	if food_state == State.PODRIDO:
		effects.append_array(rules.podrido_effects)
	turned.effects = effects
	return turned


## "Pescado crudo (pasado)": the item's name with its state's word; the name alone when fresh.
static func label(item_name: String, food_state: State, words: HudText, locale: String = Habla.locale) -> String:
	if food_state == State.FRESH or words == null:
		return item_name
	var word: String = words.line(WORD_KEYS[food_state], locale)
	return item_name if word.is_empty() else LABEL % [item_name, word]

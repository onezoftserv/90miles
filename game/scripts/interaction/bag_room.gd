class_name BagRoom
extends RefCounted
## no-te-cabe (crafting-inventory "A full bag says so"): what the interact prompt says over a thing that
## would go in the bag when the bag has no room for it, and the drink taken on the spot from water that
## comes in cups when the cup does not fit. Pure and static: the host decides with it what a press does,
## and every peer's HUD reads the same from the inventory it already has. Nothing is sent.
## An interactable says what it would put in the bag through `Interactable.bag_item`.

## The words of each refusal, in hud_text.tres.
const NO_SLOT_KEY: StringName = &"bag_no_slot"
const TOO_HEAVY_KEY: StringName = &"bag_too_heavy"
const SIP_KEY: StringName = &"bag_sip"


## Why one more of what `on` gives would not go into `player`'s bag: ROOM_OK when it fits, or when `on`
## gives nothing to carry.
static func why(on: Interactable, player: PlayerBody) -> Inventory.Room:
	if on == null or player == null or player.inventory == null:
		return Inventory.Room.ROOM_OK
	var id: StringName = on.bag_item(player)
	if id.is_empty():
		return Inventory.Room.ROOM_OK
	var room: Inventory.Room = player.inventory.room_for(id, on.bag_heft())
	return room if room == Inventory.Room.TOO_HEAVY or room == Inventory.Room.NO_SLOT else Inventory.Room.ROOM_OK


## The words key of the prompt's row for `player` over `on`, or &"" when there is nothing to say.
static func row_key(on: Interactable, player: PlayerBody) -> StringName:
	var room: Inventory.Room = why(on, player)
	if room == Inventory.Room.ROOM_OK:
		return &""
	if on.pours() and sip_of(on.bag_item(player), player) != null:
		return SIP_KEY
	return TOO_HEAVY_KEY if room == Inventory.Room.TOO_HEAVY else NO_SLOT_KEY


## The use of `id` that `player` could take at once with their hands full: a drink on oneself with no
## condition that only gives (a cooling is a gift too). Null when there is none, or when it would change nothing (nobody is
## thirsty). Water that can make them sick (the pool's) is never drunk this way.
static func sip_of(id: StringName, player: PlayerBody) -> ItemUseData:
	var item: ItemData = player.inventory.item_for(id) if player != null and player.inventory != null else null
	if item == null:
		return null
	for action: ItemUseData in item.uses:
		if action.action != ItemUseData.UseAction.DRINK or action.can_target_others or not action.conditions.is_empty() or action.effects.is_empty():
			continue
		var only_gives: bool = true
		for effect: EffectData in action.effects:
			only_gives = only_gives and effect.kind == EffectData.Kind.METER_ADD and (effect.amount > 0.0 or UseOutcome.cools(effect)) and effect.conditions.is_empty()
		if only_gives and not UseOutcome.changes_nothing(action, player, null):
			return action
	return null


## Host: `player` drinks one `id` where it stands when the bag has no room for it. False, and nothing
## changes, when it fits or there is nothing to drink in it.
static func sip(id: StringName, player: PlayerBody) -> bool:
	if player == null or player.inventory == null or player.inventory.room_for(id) == Inventory.Room.ROOM_OK:
		return false
	var action: ItemUseData = sip_of(id, player)
	if action == null:
		return false
	for effect: EffectData in action.effects:
		EffectApplier.apply(effect, player, player)
	return true

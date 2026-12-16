class_name ToolVerbs
extends RefCounted
## The tool in hand decides the verb (tool-verbs, player-movement "The tool in hand"): pure rules
## the host's interaction and each peer's prompt both ask, so the prompt names what the host will
## do. The item in hand is the one in the player's `held_slot`; a player with none in hand, or
## whose item has no verb for the target, gets the target's own verb, hold and no wear.
## (Players are read by name, never typed as PlayerBody: Interactable loads this and loads early.)

const NO_SLOT: int = -1
const HELD_SLOT: StringName = &"held_slot"
const INVENTORY: StringName = &"inventory"
## la-trocha-y-el-alicate (escape-routes "Pliers make repairs quicker"): the kind no target stands for,
## asked by every repair hold (a route's repair, a well's or a generator's fix). Its row (the pliers'
## REPAIR) leaves a share of the hold and never wears the tool.
const REPAIR_KIND: StringName = &"repair"


## The inventory slot of the item `by` has in hand, or NO_SLOT (nothing, an empty slot, not a player).
static func held_slot(by: Node) -> int:
	var inventory := _inventory(by)
	if inventory == null:
		return NO_SLOT
	var slot: Variant = by.get(HELD_SLOT)
	if typeof(slot) != TYPE_INT or slot < 0 or slot >= inventory.slots.size() or inventory.slots[slot].is_empty():
		return NO_SLOT
	return slot


## The item `by` has in hand, or null.
static func held_item(by: Node) -> ItemData:
	var slot: int = held_slot(by)
	if slot == NO_SLOT:
		return null
	var inventory := _inventory(by)
	return inventory.item_for(inventory.slots[slot].item_id)


## The verb `by`'s tool gives on a target of `kind` whose own hold is `own_hold_s`, or null for the
## target's own verb.
static func verb_for(kind: StringName, own_hold_s: float, by: Node, table: ToolVerbTable = null) -> ToolVerb:
	if kind.is_empty() or by == null:
		return null
	var item := held_item(by)
	if item == null:
		return null
	var rows: ToolVerbTable = table if table != null else ToolVerbTable.standard()
	var verb := rows.verb_for(kind, item.capabilities)
	if verb != null and verb.hold_time_s < 0.0 and own_hold_s <= 0.0:
		return null
	return verb


## Seconds the hold takes with `verb` on a target whose own hold is `own_hold_s`.
static func hold_time(verb: ToolVerb, own_hold_s: float) -> float:
	if verb == null:
		return own_hold_s
	if verb.hold_time_s >= 0.0:
		return verb.hold_time_s
	return own_hold_s * maxf(verb.hold_factor, 0.0)


## la-trocha-y-el-alicate: the share of a repair hold `by` still holds with the tool in their hand (the
## pliers: half), or 1.0 with no tool for it. Every peer asks it, so the ring shows the host's hold.
static func repair_share(by: Node, table: ToolVerbTable = null) -> float:
	var verb := verb_for(REPAIR_KIND, 1.0, by, table)
	if verb == null or verb.hold_time_s >= 0.0:
		return 1.0
	return clampf(verb.hold_factor, 0.0, 1.0)


## Host: the tool in `by`'s hand loses `verb`'s wear.
static func wear(verb: ToolVerb, by: Node) -> void:
	var slot: int = held_slot(by)
	if verb == null or slot == NO_SLOT:
		return
	var inventory := _inventory(by)
	var item := inventory.item_for(inventory.slots[slot].item_id)
	if item == null or item.durability <= 0:
		return
	var item_id: StringName = inventory.slots[slot].item_id
	for i: int in verb.wear:
		if inventory.slots[slot].item_id != item_id:
			break
		inventory.spend_use(slot)


static func _inventory(by: Node) -> Inventory:
	if by == null or not is_instance_valid(by):
		return null
	return by.get(INVENTORY) as Inventory

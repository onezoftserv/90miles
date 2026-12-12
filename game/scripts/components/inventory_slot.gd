class_name InventorySlot
extends RefCounted
## One inventory slot: an item id, how many, and for tools the uses left.

var item_id: StringName = &""
var count: int = 0
## Uses left on a tool or serving; 0 for items without a counter.
var uses_left: int = 0
## salpreso: seconds of freshness the whole stack has left, for an item that spoils (ItemData.spoil_s
## above 0); at 0 such a stack is podrido. Unused (0) for an item that never spoils.
var spoil_left_s: float = 0.0
## jaba-amarra: the stacks tied up inside this slot when it holds a sealed bundle (empty for
## anything else). Nothing counts, takes or uses them until the bundle is opened.
var bundle: Array[InventorySlot] = []
## equipment: the item is worn (put on with its WEAR use). Only an item with an equip slot is ever
## worn, at most one per equip slot (Inventory.wear); a worn item's capabilities and modifiers work,
## a slotted one carried in the bag does nothing. Leaving the slot takes it off.
var worn: bool = false


func is_empty() -> bool:
	return item_id.is_empty()


func clear() -> void:
	item_id = &""
	count = 0
	uses_left = 0
	spoil_left_s = 0.0
	bundle = []
	worn = false


## jaba-amarra: a new slot holding the same stack (not what is tied up inside it). equipment: never
## worn, since a stack that moves is off the body.
func copy() -> InventorySlot:
	var same := InventorySlot.new()
	same.item_id = item_id
	same.count = count
	same.uses_left = uses_left
	same.spoil_left_s = spoil_left_s
	return same

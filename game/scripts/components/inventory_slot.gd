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


func is_empty() -> bool:
	return item_id.is_empty()


func clear() -> void:
	item_id = &""
	count = 0
	uses_left = 0
	spoil_left_s = 0.0

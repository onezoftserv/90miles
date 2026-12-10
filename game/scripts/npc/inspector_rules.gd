class_name InspectorRules
extends RefCounted
## el-inspector: the sums of an inspection, pure. The host decides with them; a test reads them.


## How many units of contraband `inventory` carries, over all of `ids`.
static func carried(inventory: Inventory, ids: Array[StringName]) -> int:
	var total: int = 0
	if inventory == null:
		return total
	for id: StringName in ids:
		total += inventory.count_id(id)
	return total


## The fine out of `inventory`: {id: StringName, units: int}. He takes the cheapest way to pay:
## of the things carried that are not contraband and whose stack covers `fine_value`, the one
## with the lowest unit value (ties: the first id by text), and of it the units that cover the
## fine. When no stack covers it, the stack worth most, whole. Things of the categories in
## `last` (tools, what is worn) are looked at only when nothing else carried is worth anything.
## {} when nothing carried is worth anything. So coconuts pay before the knife does.
static func fine_of(inventory: Inventory, values: TradeValues, fine_value: int, contraband: Array[StringName], last: Array[ItemData.Category] = []) -> Dictionary:
	if inventory == null or fine_value <= 0:
		return {}
	var fine: Dictionary = _fine_among(inventory, values, fine_value, contraband, last, false)
	return fine if not fine.is_empty() or last.is_empty() else _fine_among(inventory, values, fine_value, contraband, last, true)


# The fine among the things outside `last` (or, with `only_last`, inside it).
static func _fine_among(inventory: Inventory, values: TradeValues, fine_value: int, contraband: Array[StringName], last: Array[ItemData.Category], only_last: bool) -> Dictionary:
	var seen: Dictionary[StringName, bool] = {}
	var cover_id: StringName = &""
	var cover_value: int = 0
	var most_id: StringName = &""
	var most_total: int = 0
	for slot: InventorySlot in inventory.slots:
		if slot == null or slot.item_id.is_empty() or contraband.has(slot.item_id) or seen.has(slot.item_id):
			continue
		seen[slot.item_id] = true
		var item: ItemData = inventory.item_for(slot.item_id)
		var value: int = values.value_of(item)
		if value <= 0 or last.has(item.category) != only_last:
			continue
		var total: int = value * inventory.count_id(slot.item_id)
		if total >= fine_value and (cover_value == 0 or value < cover_value or (value == cover_value and String(slot.item_id) < String(cover_id))):
			cover_id = slot.item_id
			cover_value = value
		if total > most_total or (total == most_total and String(slot.item_id) < String(most_id)):
			most_id = slot.item_id
			most_total = total
	if cover_value > 0:
		return {"id": cover_id, "units": TradeRules.units_for(fine_value, cover_value)}
	if most_total > 0:
		return {"id": most_id, "units": inventory.count_id(most_id)}
	return {}

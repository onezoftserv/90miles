class_name Inventory
extends Node
## A player's carried items (crafting-inventory "Inventory"): slots holding one item id each,
## stacked up to the item's stack size, under a weight limit. Host state: clients only show
## what `from_net` hands them. Items with more than 1 durability do not stack.

signal changed

var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
var catalog: ContentCatalog = null
var slots: Array[InventorySlot] = []

# Items the catalog does not have (tests, later runtime items); consulted first.
var _extra: Dictionary[StringName, ItemData] = {}


func _init() -> void:
	for i: int in tuning.slot_count:
		slots.append(InventorySlot.new())


## Makes `item` known to this inventory without a file (tests).
func register(item: ItemData) -> void:
	_extra[item.id] = item


## The item data for `id`, or null.
func item_for(id: StringName) -> ItemData:
	if _extra.has(id):
		return _extra[id]
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	return source.get_entry(&"items", id) as ItemData


## Puts up to `count` of `id` in, one unit at a time. Returns how many fit (slots and weight).
## `uses` overrides the uses a new unit starts with (a half-used tool picked back up).
## salpreso: a unit of an item that spoils arrives with `spoil_left_s` seconds of freshness (below 0:
## fresh, the item's whole spoil_s); a stack keeps one freshness, the average of its units.
func add(id: StringName, count: int = 1, uses: int = -1, spoil_left_s: float = -1.0) -> int:
	var item := item_for(id)
	if item == null:
		return 0
	var added: int = 0
	for i: int in count:
		if weight() + item.weight > tuning.weight_limit + 0.0001:
			break
		var slot := _slot_for(id, item)
		if slot == null:
			break
		if slot.is_empty():
			slot.item_id = id
			slot.uses_left = uses if uses >= 0 else item.durability
		if item.spoil_s > 0.0:
			var arriving: float = clampf(spoil_left_s, 0.0, item.spoil_s) if spoil_left_s >= 0.0 else item.spoil_s
			slot.spoil_left_s = (slot.spoil_left_s * slot.count + arriving) / float(slot.count + 1)
		slot.count += 1
		added += 1
	if added > 0:
		changed.emit()
	return added


## Why one more unit of `id` would not go in (coop-hands "Hand-over"), as `add` decides it: the
## weight first, then a slot. ROOM_OK when it fits.
enum Room { ROOM_OK, TOO_HEAVY, NO_SLOT, UNKNOWN }


func room_for(id: StringName) -> Room:
	var item := item_for(id)
	if item == null:
		return Room.UNKNOWN
	if weight() + item.weight > tuning.weight_limit + 0.0001:
		return Room.TOO_HEAVY
	return Room.ROOM_OK if _slot_for(id, item) != null else Room.NO_SLOT


## Host: moves one unit from slot `index` into `to`, with the uses it has left (a half-used tool
## stays half used). All or nothing: false, and both unchanged, when the slot is empty or `to`
## has no room.
func hand_unit(index: int, to: Inventory) -> bool:
	if to == null or to == self or index < 0 or index >= slots.size() or slots[index].is_empty():
		return false
	var slot := slots[index]
	if to.add(slot.item_id, 1, slot.uses_left, slot.spoil_left_s if spoils(slot.item_id) else -1.0) < 1:
		return false
	slot.count -= 1
	if slot.count <= 0:
		slot.clear()
	changed.emit()
	return true


## salpreso: whether `id` is an item that spoils.
func spoils(id: StringName) -> bool:
	var item := item_for(id)
	return item != null and item.spoil_s > 0.0


## salpreso (crafting-inventory "Spoilage"), host: `delta` seconds pass for every stack that spoils.
## Tells listeners only when a stack changes state (fresh, pasado, podrido).
func spoil(delta: float) -> void:
	if delta <= 0.0:
		return
	var turned: bool = false
	for slot: InventorySlot in slots:
		if slot.is_empty() or slot.spoil_left_s <= 0.0:
			continue
		var item := item_for(slot.item_id)
		if item == null or item.spoil_s <= 0.0:
			continue
		var before: Spoilage.State = Spoilage.state(item, slot)
		slot.spoil_left_s = maxf(slot.spoil_left_s - delta, 0.0)
		turned = turned or Spoilage.state(item, slot) != before
	if turned:
		changed.emit()


## salpreso: removes up to `count` units from slot `index` alone (the stack in hand, hung on the
## rack or put in a trap as bait). Returns how many left.
func take_from_slot(index: int, count: int) -> int:
	if index < 0 or index >= slots.size() or slots[index].is_empty() or count <= 0:
		return 0
	var slot := slots[index]
	var taken: int = mini(slot.count, count)
	slot.count -= taken
	if slot.count <= 0:
		slot.clear()
	changed.emit()
	return taken


func count_id(id: StringName) -> int:
	var total: int = 0
	for slot: InventorySlot in slots:
		if slot.item_id == id:
			total += slot.count
	return total


func count_tag(tag: DataEnums.ItemTag) -> int:
	var total: int = 0
	for slot: InventorySlot in slots:
		if not slot.is_empty() and _has_tag(slot.item_id, tag):
			total += slot.count
	return total


## Removes `count` of `id` (all or nothing). Returns whether it did.
func remove_id(id: StringName, count: int = 1) -> bool:
	if count_id(id) < count:
		return false
	var left: int = count
	for slot: InventorySlot in slots:
		if slot.item_id != id or left <= 0:
			continue
		var taken: int = mini(slot.count, left)
		slot.count -= taken
		left -= taken
		if slot.count <= 0:
			slot.clear()
	changed.emit()
	return true


## Removes up to `count` items with `tag`; returns the ids taken, one entry per unit.
func take_tag(tag: DataEnums.ItemTag, count: int) -> Array[StringName]:
	var taken: Array[StringName] = []
	for slot: InventorySlot in slots:
		while taken.size() < count and not slot.is_empty() and _has_tag(slot.item_id, tag):
			taken.append(slot.item_id)
			slot.count -= 1
			if slot.count <= 0:
				slot.clear()
	if not taken.is_empty():
		changed.emit()
	return taken


## Removes every item with `capability` except those tagged `keep_tag` (guardacostas-capture: a
## restart takes the fire sources, LIGHT_FIRE, and keeps keepsakes). Returns the ids taken, one entry
## per unit.
func take_capability(capability: DataEnums.Capability, keep_tag: DataEnums.ItemTag) -> Array[StringName]:
	var taken: Array[StringName] = []
	for slot: InventorySlot in slots:
		if slot.is_empty() or _has_tag(slot.item_id, keep_tag):
			continue
		var item := item_for(slot.item_id)
		if item == null or not item.capabilities.has(capability):
			continue
		for i: int in slot.count:
			taken.append(slot.item_id)
		slot.clear()
	if not taken.is_empty():
		changed.emit()
	return taken


## First slot holding an item with `capability`, or -1.
func capability_slot(capability: DataEnums.Capability) -> int:
	for i: int in slots.size():
		var slot := slots[i]
		if slot.is_empty():
			continue
		var item := item_for(slot.item_id)
		if item != null and item.capabilities.has(capability):
			return i
	return -1


## Spends one use of the item in `index`. At 0 uses the unit goes and its remainder item arrives.
func spend_use(index: int) -> void:
	var slot := slots[index]
	if slot.is_empty():
		return
	var item := item_for(slot.item_id)
	slot.uses_left -= 1
	if slot.uses_left > 0 or item == null or item.durability <= 0:
		changed.emit()
		return
	slot.count -= 1
	if slot.count <= 0:
		slot.clear()
	elif item.durability > 0:
		slot.uses_left = item.durability
	if not item.remainder_item_id.is_empty():
		add(item.remainder_item_id, 1)
	changed.emit()


func weight() -> float:
	var total: float = 0.0
	for slot: InventorySlot in slots:
		if slot.is_empty():
			continue
		var item := item_for(slot.item_id)
		if item != null:
			total += item.weight * slot.count
	return total


## The replicated form: one [id, count, uses] per slot. salpreso: a stack that spoils carries a
## fourth number, its freshness left in whole percent of the item's spoil_s (rounded up, so it says
## 100 until a full percent is gone and 0 only when podrido).
func to_net() -> Array:
	var out: Array = []
	for slot: InventorySlot in slots:
		var entry: Array = [String(slot.item_id), slot.count, slot.uses_left]
		var item: ItemData = item_for(slot.item_id) if not slot.is_empty() else null
		if item != null and item.spoil_s > 0.0:
			entry.append(clampi(ceili(100.0 * slot.spoil_left_s / item.spoil_s - 0.0001), 0, 100))
		out.append(entry)
	return out


## Replaces the slots with a host state. Malformed entries leave their slot empty.
func from_net(state: Array) -> void:
	for i: int in slots.size():
		var slot := slots[i]
		slot.clear()
		if i >= state.size() or not state[i] is Array or (state[i] as Array).size() < 3 or (state[i] as Array).size() > 4:
			continue
		var entry: Array = state[i]
		if typeof(entry[0]) != TYPE_STRING or typeof(entry[1]) != TYPE_INT or typeof(entry[2]) != TYPE_INT:
			continue
		slot.item_id = StringName(entry[0])
		slot.count = maxi(entry[1], 0)
		slot.uses_left = maxi(entry[2], 0)
		if slot.count == 0:
			slot.clear()
			continue
		# salpreso: the freshness in percent, when the host sent one; a stack that spoils and came
		# with none is fresh.
		var item := item_for(slot.item_id)
		if item != null and item.spoil_s > 0.0:
			var percent: int = 100
			if entry.size() == 4 and typeof(entry[3]) == TYPE_INT:
				percent = clampi(entry[3], 0, 100)
			slot.spoil_left_s = item.spoil_s * percent / 100.0
	changed.emit()


# A slot that takes one more `id`: a partly filled stack first, else an empty one.
func _slot_for(id: StringName, item: ItemData) -> InventorySlot:
	if item.durability <= 1:
		for slot: InventorySlot in slots:
			if slot.item_id == id and slot.count < maxi(item.stack_size, 1):
				return slot
	for slot: InventorySlot in slots:
		if slot.is_empty():
			return slot
	return null


## The item a player is holding out in the open for a gull: the first FOOD slot, or &"" when the
## inventory has none. Packed items are never "held": callers also skip a swimmer.
func held_food() -> StringName:
	for slot: InventorySlot in slots:
		if not slot.is_empty() and _has_tag(slot.item_id, DataEnums.ItemTag.FOOD):
			return slot.item_id
	return &""


func _has_tag(id: StringName, tag: DataEnums.ItemTag) -> bool:
	var item := item_for(id)
	return item != null and item.tags.has(tag)

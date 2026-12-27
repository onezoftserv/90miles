class_name Inventory
extends Node
## A player's carried items (crafting-inventory "Inventory"): slots holding one item id each,
## stacked up to the item's stack size, under a weight limit. Host state: clients only show
## what `from_net` hands them. Items with more than 1 durability do not stack.

signal changed
## remainder-drop: `count` of `item_id` had no room when it arrived as a remainder or from an item's
## use (the weight or the slots). Whoever owns the inventory decides where it goes; the body lays it at its feet.
## `uses` and `spoil_left_s` are what the units carry, as `add` takes them (below 0: fresh).
signal overflowed(item_id: StringName, count: int, uses: int, spoil_left_s: float)

## jaba-amarra: a replicated bundle is read up to this many stacks, whatever a message says.
const BUNDLE_NET_MAX: int = 8
## el-cinto: the most slots worn gear adds (INVENTORY_SLOTS ADD modifiers), whatever the data says;
## a replicated state is read up to the base count plus this many.
const MAX_EXTRA_SLOTS: int = 4

var tuning: CraftingTuning = preload("res://resources/crafting_tuning.tres")
var catalog: ContentCatalog = null
var slots: Array[InventorySlot] = []
## jaba-amarra: how fast what is tied up in a sealed bundle turns, against food carried loose
## (1: the same; the session's bodies take JabaTuning's). la-nevera: the pace of a bundle whose item
## names no kind; one that names its kind (`ItemData.bundle_kind`, the cooler) turns at its kind's.
var bundle_spoil_factor: float = 1.0

# Items the catalog does not have (tests, later runtime items); consulted first.
var _extra: Dictionary[StringName, ItemData] = {}
# el-cinto: true while the slots are being resized, so the change it emits does not refit again.
var _refitting: bool = false
# el-cinto: the slots worn gear adds right now (0 for a container: a locker, a pit, a hold, whose
# count its owner sets and the refit never touches).
var _fitted_extra: int = 0


func _init() -> void:
	for i: int in tuning.slot_count:
		slots.append(InventorySlot.new())
	bundle_spoil_factor = JabaTuning.standard().spoil_factor
	# el-cinto: connected first, so every listener sees the slots already sized for what is worn.
	changed.connect(_refit)


## el-cinto: how many slots this inventory has with what it wears now: the base count plus every
## INVENTORY_SLOTS ADD modifier of an item in effect (one per item id; the military belt's +2, worn),
## at most MAX_EXTRA_SLOTS more.
func capacity() -> int:
	return base_slots() + clampi(_extra_slots(-1), 0, MAX_EXTRA_SLOTS)


## el-cinto: the slots without what worn gear adds (a player's tuning count; a container's own).
func base_slots() -> int:
	return slots.size() - _fitted_extra


# The slots items in effect add, as if the item in `skip` were not (-1: none skipped).
func _extra_slots(skip: int) -> int:
	var extra: int = 0
	var seen: Dictionary[StringName, bool] = {}
	for i: int in slots.size():
		if i == skip or not in_effect(i) or seen.has(slots[i].item_id):
			continue
		seen[slots[i].item_id] = true
		var item := item_for(slots[i].item_id)
		if item == null:
			continue
		for modifier: ModifierData in item.modifiers:
			if modifier != null and modifier.stat == ModifierData.Stat.INVENTORY_SLOTS and modifier.op == ModifierData.Op.ADD and modifier.context == ModifierData.Context.ALWAYS:
				extra += roundi(modifier.value)
	return extra


# el-cinto: grows or shrinks the slots by what worn gear adds now against what it added. A stack in a slot that goes moves to the first
# empty slot that stays (worn flag and all); one with nowhere to go overflows (a sealed bundle stays
# and a loose stack goes in its place), to be laid at the
# player's feet (taking the belt off is refused before that can happen: `wear`).
func _refit() -> void:
	if _refitting:
		return
	var extra: int = clampi(_extra_slots(-1), 0, MAX_EXTRA_SLOTS)
	if extra == _fitted_extra:
		return
	var want: int = base_slots() + extra
	_fitted_extra = extra
	_refitting = true
	if want > slots.size():
		while slots.size() < want:
			slots.append(InventorySlot.new())
	else:
		var gone: Array[InventorySlot] = []
		while slots.size() > want:
			gone.push_front(slots.pop_back())
		for stack: InventorySlot in gone:
			if stack.is_empty():
				continue
			var free: int = _first_empty()
			if free >= 0:
				slots[free] = stack
				continue
			# jaba-amarra: a bundle stays carried, whole, and a loose stack goes in its place.
			var loose: int = _last_loose() if not stack.bundle.is_empty() else -1
			if loose >= 0:
				_overflow(slots[loose])
				slots[loose] = stack
			else:
				_overflow(stack)
	changed.emit()
	_refitting = false


# The last stack that is neither worn nor a sealed bundle, or -1.
func _last_loose() -> int:
	for i: int in range(slots.size() - 1, -1, -1):
		if not slots[i].is_empty() and not slots[i].worn and slots[i].bundle.is_empty():
			return i
	return -1


# Lays `stack` out of the bag as it is. No pick-up carries a bundle: with no loose stack to go in its
# place, what is inside is laid with what opening it would leave.
func _overflow(stack: InventorySlot) -> void:
	if stack.bundle.is_empty():
		overflowed.emit(stack.item_id, stack.count, stack.uses_left, stack.spoil_left_s if spoils(stack.item_id) else -1.0)
		return
	for inner: InventorySlot in stack.bundle:
		_overflow(inner)
	var item := item_for(stack.item_id)
	var kind: JabaTuning = item.bundle_kind if item != null and item.bundle_kind != null else JabaTuning.standard()
	overflowed.emit(kind.leaves_item_id, 1, -1, -1.0)


func _first_empty() -> int:
	for i: int in slots.size():
		if slots[i].is_empty():
			return i
	return -1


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


## suelta-algo: `extra` is the weight of what is tied up inside it (a sealed bundle on the ground).
func room_for(id: StringName, extra: float = 0.0) -> Room:
	var item := item_for(id)
	if item == null:
		return Room.UNKNOWN
	if weight() + item.weight + extra > tuning.weight_limit + 0.0001:
		return Room.TOO_HEAVY
	return Room.ROOM_OK if _slot_for(id, item) != null else Room.NO_SLOT


## Host: moves one unit from slot `index` into `to`, with the uses it has left (a half-used tool
## stays half used). All or nothing: false, and both unchanged, when the slot is empty or `to`
## has no room.
func hand_unit(index: int, to: Inventory) -> bool:
	if to == null or to == self or index < 0 or index >= slots.size() or slots[index].is_empty():
		return false
	var slot := slots[index]
	# jaba-amarra: a sealed bundle changes hands whole, with what is inside.
	if not slot.bundle.is_empty():
		if not to.add_bundle(slot.item_id, slot.bundle):
			return false
		slot.clear()
		changed.emit()
		return true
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
		# jaba-amarra: what is tied up in a bundle keeps turning, at the bundle's own pace.
		if not slot.bundle.is_empty():
			var pace: float = bundle_pace(slot.item_id)
			for inner: InventorySlot in slot.bundle:
				turned = _spoil_stack(inner, delta * pace) or turned
		turned = _spoil_stack(slot, delta) or turned
	if turned:
		changed.emit()


## la-nevera (crafting-inventory "Freshness inside a bundle"): how fast food tied up in a bundle of
## item `id` turns against food carried loose: its kind's factor (the cooler's 0.5), or
## `bundle_spoil_factor` for an item that names no kind (the jaba).
func bundle_pace(id: StringName) -> float:
	var item := item_for(id) if not id.is_empty() else null
	if item != null and item.bundle_kind != null:
		return maxf(item.bundle_kind.spoil_factor, 0.0)
	return bundle_spoil_factor


# `delta` seconds pass for one stack. Returns whether it changed state.
func _spoil_stack(slot: InventorySlot, delta: float) -> bool:
	if slot.is_empty() or slot.spoil_left_s <= 0.0 or delta <= 0.0:
		return false
	return Spoilage.advance(item_for(slot.item_id), slot, delta)


## jaba-amarra (crafting-inventory "Sealed bundle"), host: puts a sealed bundle `id` holding
## `contents` in an empty slot. All or nothing: false, changing nothing, with no empty slot, with
## nothing to hold, or when the bundle and its contents would pass the weight limit.
func add_bundle(id: StringName, contents: Array[InventorySlot]) -> bool:
	var item := item_for(id)
	if item == null or contents.is_empty():
		return false
	var heft: float = item.weight + _stacks_weight(contents)
	if weight() + heft > tuning.weight_limit + 0.0001:
		return false
	for slot: InventorySlot in slots:
		if slot.is_empty():
			slot.item_id = id
			slot.count = 1
			slot.uses_left = item.durability
			slot.bundle = contents.duplicate()
			changed.emit()
			return true
	return false


## jaba-amarra, host: opens the bundle in slot `index`: every stack inside that fits goes into the
## inventory as it was (count, uses left, freshness); what does not fit stays tied up. When nothing
## is left inside, the bundle is gone and one `leaves_id` (its cloth) takes its place when given.
## Returns how many units came out.
func open_bundle(index: int, leaves_id: StringName = &"") -> int:
	if index < 0 or index >= slots.size() or slots[index].bundle.is_empty():
		return 0
	var slot := slots[index]
	var inside: Array[InventorySlot] = slot.bundle
	# Out of the bundle while they are put in, so their weight is not counted twice.
	slot.bundle = []
	var kept: Array[InventorySlot] = []
	var out: int = 0
	for inner: InventorySlot in inside:
		var moved: int = _add_stack(inner)
		out += moved
		inner.count -= moved
		if inner.count > 0:
			kept.append(inner)
	slot.bundle = kept
	if kept.is_empty():
		slot.clear()
		if not leaves_id.is_empty():
			add(leaves_id, 1)
	changed.emit()
	return out


## jaba-amarra: how many units of the bundle in slot `index` would come out now (`open_bundle`
## on a copy of the slots, changing nothing).
func bundle_room(index: int) -> int:
	if index < 0 or index >= slots.size() or slots[index].bundle.is_empty():
		return 0
	var scratch := Inventory.new()
	scratch.catalog = catalog
	scratch._extra = _extra
	scratch.tuning = tuning
	# el-cinto: as many slots as this one has now, the belt's pockets included. The copies are not
	# worn, so the scratch never refits.
	scratch.changed.disconnect(scratch._refit)
	scratch.slots.clear()
	for stack: InventorySlot in slots:
		var same: InventorySlot = stack.copy()
		for inner: InventorySlot in stack.bundle:
			same.bundle.append(inner.copy())
		scratch.slots.append(same)
	var out: int = scratch.open_bundle(index)
	scratch.free()
	return out


# Adds the units of `stack` one by one, as they are. Returns how many fit.
func _add_stack(stack: InventorySlot) -> int:
	var item := item_for(stack.item_id)
	if item == null:
		return 0
	return add(stack.item_id, stack.count, stack.uses_left, stack.spoil_left_s if item.spoil_s > 0.0 else -1.0)


func _stacks_weight(stacks: Array[InventorySlot]) -> float:
	var total: float = 0.0
	for stack: InventorySlot in stacks:
		var item := item_for(stack.item_id)
		if item != null:
			total += item.weight * stack.count
	return total


## jaba-amarra, host: takes the whole stack out of slot `index` (into an open bundle on the ground).
## Null, changing nothing, for an empty slot or one that holds a sealed bundle.
func take_stack(index: int) -> InventorySlot:
	if index < 0 or index >= slots.size() or slots[index].is_empty() or not slots[index].bundle.is_empty():
		return null
	var stack: InventorySlot = slots[index].copy()
	slots[index].clear()
	changed.emit()
	return stack


## suelta-algo, host: takes whatever slot `index` holds out whole, a sealed bundle with what is in it.
## Null, changing nothing, for an empty slot.
func take_whole(index: int) -> InventorySlot:
	if index < 0 or index >= slots.size() or slots[index].is_empty():
		return null
	var stack: InventorySlot = slots[index].copy()
	stack.bundle = slots[index].bundle
	slots[index].clear()
	changed.emit()
	return stack


## ahi-te-va, host: takes one unit out of slot `index`, as it is there (a sealed bundle goes whole), or null.
func take_one(index: int) -> InventorySlot:
	if index < 0 or index >= slots.size() or slots[index].is_empty():
		return null
	if slots[index].count <= 1 or not slots[index].bundle.is_empty():
		return take_whole(index)
	var one: InventorySlot = slots[index].copy()
	one.count = 1
	take_from_slot(index, 1)
	return one


## suelta-algo: the weight of `stacks` together (what a bundle holds).
func heft_of(stacks: Array[InventorySlot]) -> float:
	return _stacks_weight(stacks)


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


## lo-de-la-mano: removes `count` of what slot `index` holds, from that stack first and then from any
## other stack of the same item (a price paid from the hand). False, removing nothing, when fewer are
## carried.
func take_from_hand(index: int, count: int) -> bool:
	if index < 0 or index >= slots.size() or slots[index].is_empty() or count_id(slots[index].item_id) < count:
		return false
	var id: StringName = slots[index].item_id
	var left: int = count - take_from_slot(index, count)
	return left <= 0 or remove_id(id, left)


## How many units of `id` are carried; `sound_only` leaves out the food gone podrido (la-sal).
func count_id(id: StringName, sound_only: bool = false) -> int:
	var total: int = 0
	for slot: InventorySlot in slots:
		if slot.item_id == id and not (sound_only and _rotten(slot)):
			total += slot.count
	return total


## uno-se-apura: how many of each item it holds, by id.
func totals() -> Dictionary[StringName, int]:
	var held: Dictionary[StringName, int] = {}
	for slot: InventorySlot in slots:
		if not slot.is_empty():
			held[slot.item_id] = held.get(slot.item_id, 0) + slot.count
	return held


func count_tag(tag: DataEnums.ItemTag, sound_only: bool = false) -> int:
	var total: int = 0
	for slot: InventorySlot in slots:
		if not slot.is_empty() and _has_tag(slot.item_id, tag) and not (sound_only and _rotten(slot)):
			total += slot.count
	return total


## Removes `count` of `id` (all or nothing), never from a podrido stack with `sound_only`. Returns
## whether it did.
func remove_id(id: StringName, count: int = 1, sound_only: bool = false) -> bool:
	if count_id(id, sound_only) < count:
		return false
	var left: int = count
	for slot: InventorySlot in slots:
		if slot.item_id != id or left <= 0 or (sound_only and _rotten(slot)):
			continue
		var taken: int = mini(slot.count, left)
		slot.count -= taken
		left -= taken
		if slot.count <= 0:
			slot.clear()
	changed.emit()
	return true


## Removes up to `count` items with `tag`, never from a podrido stack with `sound_only`; returns the
## ids taken, one entry per unit.
func take_tag(tag: DataEnums.ItemTag, count: int, sound_only: bool = false) -> Array[StringName]:
	var taken: Array[StringName] = []
	for slot: InventorySlot in slots:
		if sound_only and _rotten(slot):
			continue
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
		# jaba-amarra: whoever takes these opens the bundle too; an emptied bundle goes with them.
		if not slot.bundle.is_empty():
			var kept: Array[InventorySlot] = []
			for inner: InventorySlot in slot.bundle:
				var inner_item := item_for(inner.item_id)
				if inner_item != null and inner_item.capabilities.has(capability) and not _has_tag(inner.item_id, keep_tag):
					for i: int in inner.count:
						taken.append(inner.item_id)
				else:
					kept.append(inner)
			if kept.size() != slot.bundle.size():
				slot.bundle = kept
				if kept.is_empty():
					slot.clear()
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


## First slot holding an item with `capability` that works now, or -1. equipment: an item with an
## equip slot works only while worn (gloves in the bag protect no hands).
func capability_slot(capability: DataEnums.Capability) -> int:
	for i: int in slots.size():
		var slot := slots[i]
		if slot.is_empty() or not in_effect(i):
			continue
		var item := item_for(slot.item_id)
		if item != null and item.capabilities.has(capability):
			return i
	return -1


## equipment: whether the item in slot `index` works now: an item with no equip slot while carried,
## one with an equip slot only while worn. False for an empty slot.
func in_effect(index: int) -> bool:
	if index < 0 or index >= slots.size() or slots[index].is_empty():
		return false
	var item := item_for(slots[index].item_id)
	if item == null:
		return false
	return item.equip_slot == ItemData.EquipSlot.NONE or slots[index].worn


## equipment: the slot whose item is worn on `equip_slot`, or -1.
func worn_slot(equip_slot: ItemData.EquipSlot) -> int:
	if equip_slot == ItemData.EquipSlot.NONE:
		return -1
	for i: int in slots.size():
		var slot := slots[i]
		if slot.is_empty() or not slot.worn:
			continue
		var item := item_for(slot.item_id)
		if item != null and item.equip_slot == equip_slot:
			return i
	return -1


## equipment, host: puts on the item in slot `index`, or takes it off when it is worn. Putting one on
## takes off whatever else is worn on its equip slot (fins and sandals share the feet). Returns
## whether anything changed: false for an empty slot or an item with no equip slot.
func wear(index: int) -> bool:
	if index < 0 or index >= slots.size() or slots[index].is_empty():
		return false
	var item := item_for(slots[index].item_id)
	if item == null or item.equip_slot == ItemData.EquipSlot.NONE:
		return false
	var slot := slots[index]
	if slot.worn:
		# el-cinto: gear that adds slots comes off only when what its pockets hold fits in the rest.
		if not _fits_without(index):
			return false
		slot.worn = false
	else:
		var other: int = worn_slot(item.equip_slot)
		if other >= 0:
			slots[other].worn = false
		slot.worn = true
	changed.emit()
	return true


## el-cinto: whether every stack still fits when the worn item in `index` stops adding slots: the
## stacks past the smaller count, against the empty slots before it (the item's own slot counts as
## kept, since it stays in the bag).
func _fits_without(index: int) -> bool:
	var keep: int = base_slots() + clampi(_extra_slots(index), 0, MAX_EXTRA_SLOTS)
	if keep >= slots.size():
		return true
	var outside: int = 0
	for i: int in range(keep, slots.size()):
		if not slots[i].is_empty():
			outside += 1
	var room: int = 0
	for i: int in keep:
		if slots[i].is_empty():
			room += 1
	return outside <= room


## Whether taking off the worn item in `index` is refused because its pockets hold too much.
func pockets_full(index: int) -> bool:
	return index >= 0 and index < slots.size() and slots[index].worn and not _fits_without(index)


## Whether the last use of `item` leaves its remainder in this bag: an item whose remainder is wanted
## once (`remainder_once`, the conch's horn) leaves none to a holder of one already.
func leaves_remainder(item: ItemData) -> bool:
	return item != null and not item.remainder_item_id.is_empty() and not (item.remainder_once and count_id(item.remainder_item_id) > 0)


## Spends one use of the item in `index`. At 0 uses the unit goes and its remainder item arrives, unless
## `leaves` is false: what took the unit keeps it, and gives the remainder in its time (the pot).
func spend_use(index: int, leaves: bool = true) -> void:
	var slot := slots[index]
	if slot.is_empty():
		return
	var item := item_for(slot.item_id)
	# sin-cuenta: an item with no use counter (flint and steel) never wears, so nothing is counted.
	if item != null and item.durability <= 0:
		return
	slot.uses_left -= 1
	if slot.uses_left > 0 or item == null:
		changed.emit()
		return
	slot.count -= 1
	if slot.count <= 0:
		slot.clear()
	elif item.durability > 0:
		slot.uses_left = item.durability
	if leaves:
		take_remainder(item)
	changed.emit()


## What an eaten or spent unit of `item` leaves comes to this bag, or lies by its owner when it does not fit.
func take_remainder(item: ItemData) -> void:
	if leaves_remainder(item) and add(item.remainder_item_id, 1) < 1:
		overflowed.emit(item.remainder_item_id, 1, -1, -1.0)


func weight() -> float:
	var total: float = 0.0
	for slot: InventorySlot in slots:
		if slot.is_empty():
			continue
		var item := item_for(slot.item_id)
		if item != null:
			total += item.weight * slot.count
		# jaba-amarra: a bundle weighs what is tied up in it too.
		if not slot.bundle.is_empty():
			total += _stacks_weight(slot.bundle)
	return total


## The replicated form: one [id, count, uses] per slot. salpreso: a stack that spoils carries a
## fourth number, its freshness left in whole percent of the item's spoil_s (rounded up, so it says
## 100 until a full percent is gone and 0 only when podrido). equipment: a worn item ends its entry
## with `true`.
func to_net() -> Array:
	var out: Array = []
	for slot: InventorySlot in slots:
		var entry: Array = _net_entry(slot)
		# jaba-amarra: a sealed bundle carries a fourth entry, the list of the stacks inside it in
		# this same form (never a bundle inside a bundle).
		if not slot.bundle.is_empty():
			var inside: Array = []
			for inner: InventorySlot in slot.bundle:
				inside.append(_net_entry(inner))
			entry.append(inside)
		out.append(entry)
	return out


func _net_entry(slot: InventorySlot) -> Array:
	var entry: Array = [String(slot.item_id), slot.count, slot.uses_left]
	var item: ItemData = item_for(slot.item_id) if not slot.is_empty() else null
	if item != null and item.spoil_s > 0.0:
		entry.append(clampi(ceili(100.0 * slot.spoil_left_s / item.spoil_s - 0.0001), 0, 100))
	if slot.worn and not slot.is_empty():
		entry.append(true)
	return entry


## Replaces the slots with a host state. Malformed entries leave their slot empty. el-cinto: the slot
## count follows the host's, from this inventory's base count to MAX_EXTRA_SLOTS more (a container
## keeps its own count).
func from_net(state: Array) -> void:
	var base: int = base_slots()
	var count: int = clampi(state.size(), base, base + MAX_EXTRA_SLOTS)
	while slots.size() < count:
		slots.append(InventorySlot.new())
	while slots.size() > count:
		slots.pop_back()
	_fitted_extra = count - base
	for i: int in slots.size():
		var slot := slots[i]
		slot.clear()
		if i >= state.size() or not _read_entry(state[i], slot):
			continue
		# jaba-amarra: the stacks tied up inside, at most BUNDLE_NET_MAX of them; a malformed one
		# is left out.
		var entry: Array = state[i]
		if entry.size() == 4 and entry[3] is Array:
			for raw: Variant in (entry[3] as Array).slice(0, BUNDLE_NET_MAX):
				var inner := InventorySlot.new()
				if _read_entry(raw, inner):
					slot.bundle.append(inner)
	changed.emit()


# Fills `slot` from one replicated entry. False, leaving it empty, when the entry is malformed.
func _read_entry(raw: Variant, slot: InventorySlot) -> bool:
	if not raw is Array or (raw as Array).size() < 3 or (raw as Array).size() > 5:
		return false
	var entry: Array = raw
	if typeof(entry[0]) != TYPE_STRING or typeof(entry[1]) != TYPE_INT or typeof(entry[2]) != TYPE_INT:
		return false
	# equipment: a fifth value is only ever the worn flag after a freshness.
	if entry.size() == 5 and (typeof(entry[3]) != TYPE_INT or typeof(entry[4]) != TYPE_BOOL):
		return false
	slot.item_id = StringName(entry[0])
	slot.count = maxi(entry[1], 0)
	slot.uses_left = maxi(entry[2], 0)
	if slot.count == 0:
		slot.clear()
		return false
	# salpreso: the freshness in percent, when the host sent one; a stack that spoils and came
	# with none is fresh.
	var item := item_for(slot.item_id)
	if item != null and item.spoil_s > 0.0:
		var percent: int = 100
		if entry.size() >= 4 and typeof(entry[3]) == TYPE_INT:
			percent = clampi(entry[3], 0, 100)
		slot.spoil_left_s = item.spoil_s * percent / 100.0
	# equipment: a trailing `true` says the item is worn; only an item with an equip slot can be.
	if typeof(entry[entry.size() - 1]) == TYPE_BOOL and entry.size() > 3:
		slot.worn = bool(entry[entry.size() - 1]) and item != null and item.equip_slot != ItemData.EquipSlot.NONE
	return true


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


# la-sal: whether `slot` holds food gone podrido.
func _rotten(slot: InventorySlot) -> bool:
	return not slot.is_empty() and Spoilage.state(item_for(slot.item_id), slot) == Spoilage.State.PODRIDO


func _has_tag(id: StringName, tag: DataEnums.ItemTag) -> bool:
	var item := item_for(id)
	return item != null and item.tags.has(tag)

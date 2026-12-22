class_name Equipo
extends RefCounted
## equipment (crafting-inventory "Worn items"): what a player wears and carries changes them. An item
## with an equip slot works only while worn (its WEAR use puts it on and takes it off, one item per
## equip slot: Inventory.wear); an item with no equip slot works while carried (the pliers' building,
## the lure's line, a keepsake). So the secret cay's red-band hat counts only on the head. Pure reads
## of the inventory, so the host's simulation, a client's prediction and the HUD agree. Bodies are
## read untyped (their `inventory`), like ToolVerbs, so this loads before PlayerBody.

const INVENTORY: StringName = &"inventory"


## Whether `action` is the use that puts an item on or takes it off.
static func wears(action: ItemUseData) -> bool:
	return action != null and action.action == ItemUseData.UseAction.WEAR


## Host: the WEAR use of the item in `index` puts it on, or takes it off when it is worn.
static func toggle(inventory: Inventory, index: int) -> bool:
	return inventory != null and inventory.wear(index)


## The items that work on `by` now, one per item id (two pliers build no faster than one).
static func in_effect(by: Node) -> Array[ItemData]:
	var found: Array[ItemData] = []
	var inventory := _inventory(by)
	if inventory == null:
		return found
	var seen: Dictionary[StringName, bool] = {}
	for i: int in inventory.slots.size():
		if not inventory.in_effect(i):
			continue
		var id: StringName = inventory.slots[i].item_id
		if seen.has(id):
			continue
		seen[id] = true
		var item := inventory.item_for(id)
		if item != null:
			found.append(item)
	return found


## The product of every MULTIPLY modifier of `stat` scoped to its holder that the items working on
## `by` hold for the situation `where` (a modifier for ALWAYS, or for `where`). 1 with none.
static func factor(by: Node, stat: ModifierData.Stat, where: ModifierData.Context) -> float:
	var product: float = 1.0
	for item: ItemData in in_effect(by):
		for modifier: ModifierData in item.modifiers:
			if _applies(modifier, stat, where) and modifier.op == ModifierData.Op.MULTIPLY:
				product *= modifier.value
	return product


## las-rarezas: the lowest MULTIPLY modifier of `stat` scoped to the vessel that the items working on
## `by` hold (the hand pump); 1 with none.
static func vessel_factor(by: Node, stat: ModifierData.Stat) -> float:
	var lowest: float = 1.0
	for item: ItemData in in_effect(by):
		for modifier: ModifierData in item.modifiers:
			if modifier != null and modifier.stat == stat and modifier.scope == ModifierData.Scope.VESSEL and modifier.op == ModifierData.Op.MULTIPLY:
				lowest = minf(lowest, modifier.value)
	return lowest


## The value a SET modifier of `stat` that works on `by` gives for `where` (the lowest, when two
## do), or `otherwise` with none: the wetsuit's swim thirst of 2 instead of 3.
static func set_value(by: Node, stat: ModifierData.Stat, where: ModifierData.Context, otherwise: float) -> float:
	var found: bool = false
	var lowest: float = 0.0
	for item: ItemData in in_effect(by):
		for modifier: ModifierData in item.modifiers:
			if _applies(modifier, stat, where) and modifier.op == ModifierData.Op.SET:
				lowest = modifier.value if not found else minf(lowest, modifier.value)
				found = true
	return lowest if found else otherwise


## Whether an item working on `by` gives `capability` (the life vest's float, worn).
static func has_capability(by: Node, capability: DataEnums.Capability) -> bool:
	var inventory := _inventory(by)
	return inventory != null and inventory.capability_slot(capability) >= 0


## Host: what the weather now falling, `weather_id`, knocks off: every worn item whose
## drops_in_weather_ids names it (the yarey hat in a squall) leaves the inventory, lost to the sea.
## Carried in the bag, it stays. Returns the ids lost, one per unit.
static func blow_off(inventory: Inventory, weather_id: StringName) -> Array[StringName]:
	var lost: Array[StringName] = []
	if inventory == null or weather_id.is_empty():
		return lost
	for i: int in inventory.slots.size():
		var slot := inventory.slots[i]
		if slot.is_empty() or not slot.worn:
			continue
		var item := inventory.item_for(slot.item_id)
		if item == null or not item.drops_in_weather_ids.has(weather_id):
			continue
		var id: StringName = slot.item_id
		for unit: int in inventory.take_from_slot(i, slot.count):
			lost.append(id)
	return lost


## The worn items on `inventory` that `weather_id` would knock off (the warning before a squall).
static func at_risk(inventory: Inventory, weather_id: StringName) -> Array[ItemData]:
	var found: Array[ItemData] = []
	if inventory == null or weather_id.is_empty():
		return found
	for slot: InventorySlot in inventory.slots:
		if slot.is_empty() or not slot.worn:
			continue
		var item := inventory.item_for(slot.item_id)
		if item != null and item.drops_in_weather_ids.has(weather_id):
			found.append(item)
	return found


## The situation `by`'s own movement is in at `in_water`: IN_WATER or ON_LAND.
static func ground(in_water: bool) -> ModifierData.Context:
	return ModifierData.Context.IN_WATER if in_water else ModifierData.Context.ON_LAND


## What `by`'s own speed is multiplied by: WALK_SPEED on land, SWIM_SPEED in water (fins: ×1.3 in the
## water and ×0.7 on land; the life vest ×0.8 in the water).
static func speed_factor(by: Node, in_water: bool) -> float:
	var stat: ModifierData.Stat = ModifierData.Stat.SWIM_SPEED if in_water else ModifierData.Stat.WALK_SPEED
	return factor(by, stat, ground(in_water))


static func _applies(modifier: ModifierData, stat: ModifierData.Stat, where: ModifierData.Context) -> bool:
	if modifier == null or modifier.stat != stat or modifier.scope != ModifierData.Scope.HOLDER:
		return false
	return modifier.context == ModifierData.Context.ALWAYS or modifier.context == where


static func _inventory(by: Node) -> Inventory:
	if by == null or not is_instance_valid(by):
		return null
	return by.get(INVENTORY) as Inventory

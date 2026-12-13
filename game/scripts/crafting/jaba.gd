class_name Jaba
extends RefCounted
## jaba-amarra (crafting-inventory "Sealed bundle"): the rules of the jaba amarrá, pure reads the
## host and every peer's prompt share. A bundle is one inventory slot that holds up to
## `JabaTuning.max_stacks` whole stacks tied up inside it (`InventorySlot.bundle`). Sealed means
## nothing reaches what is inside: it is no FOOD in anybody's hand (a gull, a crab and a night
## thief pass it by), recipes and uses do not count it, and only opening it brings it out. Whoever
## searches the player (a capture's confiscation) opens it. Freshness keeps running inside at
## `JabaTuning.spoil_factor` (1: the same as carried loose). It floats: the bundle's item is flagged
## `kept_overboard`, so a rider who falls in with it in hand never loses it to the sea
## (lo-que-se-lleva-el-mar takes only what the flag does not keep).


static func tuning() -> JabaTuning:
	return JabaTuning.standard()


## Whether the stack in `inventory`'s slot `index` may go in a bundle: a whole stack that is not a
## bundle itself and carries none of the refused tags (a keepsake, a secret item).
static func packable(inventory: Inventory, index: int, numbers: JabaTuning = null) -> bool:
	if inventory == null or index < 0 or index >= inventory.slots.size():
		return false
	var slot := inventory.slots[index]
	var rules: JabaTuning = numbers if numbers != null else tuning()
	if slot.is_empty() or not slot.bundle.is_empty() or slot.item_id == rules.bundle_item_id:
		return false
	var item := inventory.item_for(slot.item_id)
	if item == null:
		return false
	for tag: DataEnums.ItemTag in rules.refused_tags:
		if item.tags.has(tag):
			return false
	return true


## Whether slot `index` of `inventory` holds a sealed bundle.
static func is_bundle(inventory: Inventory, index: int) -> bool:
	return inventory != null and index >= 0 and index < inventory.slots.size() and not inventory.slots[index].bundle.is_empty()


## Whether `use` opens a bundle.
static func opens(use: ItemUseData) -> bool:
	return use != null and use.action == ItemUseData.UseAction.OPEN


## Host: opens the bundle in `inventory`'s slot `index`. Returns how many units came out.
static func open(inventory: Inventory, index: int, numbers: JabaTuning = null) -> int:
	var rules: JabaTuning = numbers if numbers != null else tuning()
	return inventory.open_bundle(index, rules.leaves_item_id) if is_bundle(inventory, index) else 0


## "2 Pescado crudo, 1 Coco": what is tied up in `slot`, for the item card; "" for no bundle.
static func contents_line(inventory: Inventory, slot: InventorySlot, locale: String = Habla.locale) -> String:
	if inventory == null or slot == null or slot.bundle.is_empty():
		return ""
	var parts := PackedStringArray()
	for inner: InventorySlot in slot.bundle:
		var item := inventory.item_for(inner.item_id)
		# fruta-roja: an unnamed plant inside shows its run's look.
		parts.append("%d %s" % [inner.count, PlantLooks.shown_name(item, inventory, locale) if item != null else String(inner.item_id)])
	return ", ".join(parts)

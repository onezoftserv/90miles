class_name PlantLooks
extends RefCounted
## fruta-roja (crafting-inventory "The run's looks", "An unknown plant hides what it is"): the run's
## draw of looks, and what a peer shows for an item. The draw is the host's (IdentifyKeeper sends it
## to every client): per identify group, in id order, a plant with a fixed look takes it and the
## others take the group's remaining looks, shuffled by dice seeded with the SHA-256 of the run seed
## and the group (never the engine's hash), so no two plants of a group share a look in a run.
## A reader asks `shown_name` and `shown_icon` for any item a player sees that can be a plant; an
## item is hidden only while its session's party does not know it, so a node under no session (a
## data tool, a bare test) always reads the real item.

const ITEMS: StringName = &"items"
## Hex digits of the SHA-256 that seed the dice (a positive 60-bit integer).
const SEED_DIGITS: int = 15
const GROUPS: Array[ItemData.IdentifyGroup] = [ItemData.IdentifyGroup.FRUTA, ItemData.IdentifyGroup.HONGO, ItemData.IdentifyGroup.HIERBA]

# The unknown plants of a catalog, by its instance id, in id order (list_ids reads the folder).
static var _plants: Dictionary[int, Array] = {}


## Whether `item` plays the identify game (an identify group, so the UNKNOWN tag).
static func is_plant(item: ItemData) -> bool:
	return item != null and item.identify_group != ItemData.IdentifyGroup.NONE


## Every unknown plant of `catalog` (the game's content when null), in id order.
static func plants(catalog: ContentCatalog = null) -> Array[ItemData]:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var found: Array[ItemData] = []
	if content == null:
		return found
	var key: int = content.get_instance_id()
	if not _plants.has(key):
		var listed: Array = []
		for id: StringName in content.list_ids(ITEMS):
			var item := content.get_entry(ITEMS, id) as ItemData
			if is_plant(item):
				listed.append(item)
		_plants[key] = listed
	for item: Variant in _plants[key]:
		found.append(item as ItemData)
	return found


## The run's looks for `run_seed`: plant id -> look id, for every unknown plant of `catalog`.
static func draw(run_seed: int, catalog: ContentCatalog = null, tuning: IdentifyTuning = null) -> Dictionary[StringName, StringName]:
	var numbers: IdentifyTuning = tuning if tuning != null else IdentifyTuning.standard()
	var drawn: Dictionary[StringName, StringName] = {}
	if numbers == null:
		return drawn
	var every: Array[ItemData] = plants(catalog)
	for group: ItemData.IdentifyGroup in GROUPS:
		var members: Array[ItemData] = every.filter(func(item: ItemData) -> bool: return item.identify_group == group)
		var fixed: Dictionary[StringName, bool] = {}
		for item: ItemData in members:
			if not item.fixed_unknown_look.is_empty():
				fixed[item.fixed_unknown_look] = true
		var pool: Array[StringName] = []
		for look: PlantLook in numbers.looks_of(group):
			if not fixed.has(look.id):
				pool.append(look.id)
		var dice := RandomNumberGenerator.new()
		dice.seed = group_seed(run_seed, group)
		for i: int in range(pool.size() - 1, 0, -1):
			var j: int = dice.randi_range(0, i)
			var swap: StringName = pool[i]
			pool[i] = pool[j]
			pool[j] = swap
		var next: int = 0
		for item: ItemData in members:
			if not item.fixed_unknown_look.is_empty():
				drawn[item.id] = item.fixed_unknown_look
			elif not pool.is_empty():
				drawn[item.id] = pool[next % pool.size()]
				next += 1
	return drawn


## The dice seed of `group`'s shuffle for `run_seed`.
static func group_seed(run_seed: int, group: ItemData.IdentifyGroup) -> int:
	var text: String = "%d|looks|%s" % [run_seed, String(ItemData.IdentifyGroup.keys()[group]).to_lower()]
	return text.sha256_text().substr(0, SEED_DIGITS).hex_to_int()


## Whether `item` shows its look to the peer of `at`: an unknown plant its party does not know.
## False under no session.
static func hides(item: ItemData, at: Node) -> bool:
	if not is_plant(item):
		return false
	var keeper := IdentifyKeeper.find(at)
	return keeper != null and not keeper.knows(item.id)


## The look `item` shows to the peer of `at`, or null when it shows itself.
static func look_for(item: ItemData, at: Node) -> PlantLook:
	if not is_plant(item):
		return null
	var keeper := IdentifyKeeper.find(at)
	if keeper == null or keeper.knows(item.id):
		return null
	return keeper.look_of(item.id)


## The name the peer of `at` reads for `item`: its look's while hidden, else its own ("" for null).
static func shown_name(item: ItemData, at: Node, locale: String = Habla.locale) -> String:
	if item == null:
		return ""
	var look: PlantLook = look_for(item, at)
	return look.get_display_name(locale) if look != null else item.get_display_name(locale)


## The icon the peer of `at` sees for `item`: its look's while hidden, else its own.
static func shown_icon(item: ItemData, at: Node) -> Texture2D:
	if item == null:
		return null
	var look: PlantLook = look_for(item, at)
	return look.sprite if look != null else item.sprite


## The name of the item `id` for the peer of `at` ("" for an id the content does not have).
static func name_of(id: StringName, at: Node, locale: String = Habla.locale) -> String:
	var item := GameState.content.get_entry(ITEMS, id) as ItemData if GameState.content != null else null
	return shown_name(item, at, locale)

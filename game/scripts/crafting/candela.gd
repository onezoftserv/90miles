class_name Candela
extends RefCounted
## la-candela-dice (crafting-inventory "The fire says what it can take"): the row a lit fire's prompt adds
## when something could cook there and the hand is in the way: the raw thing or the pot in the bag that
## has to be in hand, what is on the sticks and still raw, and what the pot still wants before it cooks.
## Read from what every peer sees (the sticks, the pot, the bag); changes nothing. The same with exactly
## 1 player, offline.

const POINT_DEPTH: int = 2


## The rows for `on` as `player` sees it now: none, or one.
static func lines(on: Interactable, player: PlayerBody, words: HudText, locale: String) -> PackedStringArray:
	var said := PackedStringArray()
	var fire: Node = _fire_of(on)
	if fire == null or player == null or player.inventory == null:
		return said
	var pot := fire.get_node_or_null(NodePath(Caldero.NODE_NAME)) as Caldero
	var line: String = ""
	if pot != null and pot.mounted:
		line = _pot_line(pot, player, words, locale)
	else:
		line = _sticks_line(fire.get_node_or_null(NodePath(Asador.NODE_NAME)) as Asador, pot, player, words, locale)
	if not line.is_empty():
		said.append(line)
	return said


# The lit fire (or raft's stove) `on` belongs to: its parent, or its parent's parent for the points of
# the sticks and the pot. Null for anything else.
static func _fire_of(on: Interactable) -> Node:
	var node: Node = on
	for step: int in POINT_DEPTH:
		node = node.get_parent() if node != null else null
		if node != null and (node.has_node(NodePath(Caldero.NODE_NAME)) or node.has_node(NodePath(Asador.NODE_NAME))):
			return node if node.get(&"lit") == true else null
	return null


static func _sticks_line(sticks: Asador, pot: Caldero, player: PlayerBody, words: HudText, locale: String) -> String:
	if sticks != null and sticks.count > 0:
		return "" if sticks.cooked else words.line(&"candela_raw", locale)
	var held: ItemData = ToolVerbs.held_item(player)
	if held != null and (_roasts(held, sticks) or _is_pot(held, pot)):
		return ""
	var found: ItemData = _first(player, func(item: ItemData) -> bool: return _roasts(item, sticks))
	if found == null:
		found = _first(player, func(item: ItemData) -> bool: return _is_pot(item, pot))
	return words.line(&"candela_hand", locale) % found.get_display_name(locale) if found != null else ""


static func _pot_line(pot: Caldero, player: PlayerBody, words: HudText, locale: String) -> String:
	var table: CalderoTable = pot.table
	if table == null:
		return ""
	var count: int = pot.ids().size()
	var held: ItemData = ToolVerbs.held_item(player)
	if count >= table.max_ingredients or (held != null and (table.is_ingredient(held) or (count == 0 and held.id == table.distil_item_id))):
		return ""
	if count >= table.min_ingredients:
		return words.line(&"pot_empty_hand", locale) if held != null else ""
	# Food first: rum or salt alone makes no dish. lo-que-dice-la-tarjeta: a can this player has nothing to
	# open does not go in.
	var found: ItemData = _first(player, func(item: ItemData) -> bool:
		return table.is_ingredient(item) and item.tags.has(DataEnums.ItemTag.FOOD) and ItemUser.missing_opener(item, player) == DataEnums.Capability.NONE)
	if found != null:
		return words.line(&"pot_hand", locale) % found.get_display_name(locale)
	return words.line(&"pot_needs", locale) % table.min_ingredients


static func _roasts(item: ItemData, sticks: Asador) -> bool:
	return sticks != null and not item.cooks_into.is_empty()


static func _is_pot(item: ItemData, pot: Caldero) -> bool:
	return pot != null and pot.table != null and item.id == pot.table.pot_item_id


# The first item in the bag that `fits`; never an unnamed plant, whose name would be given away.
static func _first(player: PlayerBody, fits: Callable) -> ItemData:
	for slot: InventorySlot in player.inventory.slots:
		if slot == null or slot.item_id.is_empty():
			continue
		var item: ItemData = player.inventory.item_for(slot.item_id)
		if item != null and fits.call(item) and not PlantLooks.hides(item, player):
			return item
	return null

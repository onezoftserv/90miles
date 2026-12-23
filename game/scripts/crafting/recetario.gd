class_name Recetario
extends RefCounted
## el-recetario (libreta "What can be made, in the libreta"): what this peer's player knows how to make
## and what each thing asks for, as lines for the libreta page, so it can be read away from the bench.
## Two lists: what is made on the ground where one stands, and what a bench makes. A recipe with a low
## list order (the small fire, the bench's fire, rain catcher and ropes) is always there; any other once
## the bag holds something it uses. What can be made now goes first, ticked. The bench reads its own
## descriptions out; the ground's recipes have only this page to say what they are for and what ruins
## them, so `about` gives each of its lines its recipe's description (lo-armado-cumple). Ashore only;
## reads what this peer holds, changes nothing and sends nothing. The same with exactly 1 player, offline.

## A recipe under this list order is a basic: listed with an empty bag.
const BASIC_BELOW: int = 100
const READY: String = "✓ %s"
const SHORT: String = "· %s"
const ROW: String = "%s: %s."
const MAKES: String = "%s (%s)"


## The lines for `player`: the ground's recipes, or with `at_bench` the bench's.
static func lines(player: PlayerBody, at_bench: bool, text: HudText, locale: String) -> PackedStringArray:
	var shown := PackedStringArray()
	for recipe: RecipeData in _listed(player, at_bench, locale):
		var tick: String = READY if player.crafter.can_craft(recipe) else SHORT
		shown.append(tick % (ROW % [_title(recipe, locale), ", ".join(_needs(recipe, player.inventory, text, locale))]))
	return shown


## What each of `lines`' recipes is for, in the same order: its description ("" for one with none).
static func about(player: PlayerBody, at_bench: bool, locale: String) -> PackedStringArray:
	var told := PackedStringArray()
	for recipe: RecipeData in _listed(player, at_bench, locale):
		told.append(recipe.get_description(locale))
	return told


# The recipes of one of the two lists, as the page orders them.
static func _listed(player: PlayerBody, at_bench: bool, locale: String) -> Array[RecipeData]:
	var listed: Array[RecipeData] = []
	if player == null or player.crafter == null or player.left_island:
		return listed
	for recipe: RecipeData in player.crafter.known_recipes():
		if _belongs(recipe, at_bench) and recipe.offered_in(player.climate) and (recipe.list_order < BASIC_BELOW or _touches(recipe, player.inventory)):
			listed.append(recipe)
	var ready: Dictionary[StringName, bool] = {}
	for recipe: RecipeData in listed:
		ready[recipe.id] = player.crafter.can_craft(recipe)
	listed.sort_custom(func(a: RecipeData, b: RecipeData) -> bool:
		if ready[a.id] != ready[b.id]:
			return ready[a.id]
		if a.list_order != b.list_order:
			return a.list_order < b.list_order
		return a.get_display_name(locale).naturalnocasecmp_to(b.get_display_name(locale)) < 0)
	return listed


static func _belongs(recipe: RecipeData, at_bench: bool) -> bool:
	return CraftList.offers(recipe) if at_bench else SitePlacer.grounds(recipe)


# Whether the bag holds anything `recipe` uses up or wants in hand; a tool alone says nothing. A
# recipe that takes nothing at all is always within reach.
static func _touches(recipe: RecipeData, inventory: Inventory) -> bool:
	for id: StringName in recipe.inputs:
		if inventory.count_id(id) > 0:
			return true
	for tag: DataEnums.ItemTag in recipe.input_tags:
		if inventory.count_tag(tag, true) > 0:
			return true
	if recipe.inputs.is_empty() and recipe.input_tags.is_empty():
		for id: StringName in recipe.ground_in_hand_ids:
			if inventory.count_id(id) > 0:
				return true
		return recipe.ground_in_hand_ids.is_empty()
	return false


# The recipe's name, with what comes out of it when it is named for the work.
static func _title(recipe: RecipeData, locale: String) -> String:
	var title: String = recipe.get_display_name(locale)
	if recipe.output_kind != RecipeData.OutputKind.ITEM or recipe.output_item_id.is_empty():
		return title
	var made: String = HudText.item_name(recipe.output_item_id, locale)
	return title if made == title else MAKES % [title, made]


# What it asks for: have/need of each input, its tools, and what has to be in the hand.
static func _needs(recipe: RecipeData, inventory: Inventory, text: HudText, locale: String) -> PackedStringArray:
	var needs := PackedStringArray()
	var carried: String = text.line(&"carried", locale)
	# The one input that has to be the thing in the hand says so on its own row.
	var held_input: StringName = recipe.ground_in_hand_ids[0] if recipe.ground_in_hand_ids.size() == 1 and recipe.inputs.has(recipe.ground_in_hand_ids[0]) else &""
	for id: StringName in recipe.inputs:
		var need: String = carried % [inventory.count_id(id), recipe.inputs[id], HudText.item_name(id, locale)]
		needs.append(need if id != held_input else text.line(&"make_held", locale) % need)
	for tag: DataEnums.ItemTag in recipe.input_tags:
		needs.append(carried % [inventory.count_tag(tag, true), recipe.input_tags[tag], text.tag_name(tag, locale)])
	if recipe.ground_bare_hands:
		needs.append(text.line(&"make_bare_hands", locale))
	elif not recipe.ground_in_hand_ids.is_empty() and held_input.is_empty():
		var names := PackedStringArray()
		for id: StringName in recipe.ground_in_hand_ids:
			names.append(HudText.item_name(id, locale))
		needs.append(text.line(&"make_in_hand", locale) % text.line(&"make_or", locale).join(names))
	elif recipe.ground_in_hand_ids.is_empty():
		for capability: DataEnums.Capability in recipe.tools:
			needs.append(text.line(&"needs_tool", locale).to_lower() % text.tool_phrase(capability, locale))
	return needs

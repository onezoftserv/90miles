class_name CalderoTable
extends Resource
## caldero (crafting-inventory "The pot"): every id and number of cooking in the pot, in
## game/resources/caldero.tres. What a mix becomes is read from the cook tags of what went in, row by
## row; no dish has a recipe of its own, so a new ingredient or a new dish is a row here. Also the
## heat a lit fire gives off at midday (survival-meters "A fire at midday").

const PATH: String = "res://resources/caldero.tres"

@export_group("The pot")
## The pot's item.
@export var pot_item_id: StringName = &"caldero"
## Ingredients a cook needs at least, and the most the pot takes.
@export var min_ingredients: int = 2
@export var max_ingredients: int = 3
## Seconds interact is held to cook.
@export var cook_hold_s: float = 4.0

@export_group("Distilling")
## agua-dulce (crafting-inventory "Distilling seawater"): with this item in hand at an empty pot on a
## fire that has more than `distil_burn_s` of burning left, a hold of `distil_hold_s` gives one
## `distil_cup_id` and takes `distil_burn_s` off the fire. The item stays in hand.
@export var distil_item_id: StringName = &"plastic_jug"
@export var distil_cup_id: StringName = &"still_cup"
@export var distil_hold_s: float = 10.0
@export var distil_burn_s: float = 60.0

@export_group("Ingredients")
## What each item is to the pot.
@export var ingredients: Array[CalderoIngredient] = []
## The cook tag of a FOOD item with no row of its own; empty: such an item never goes in.
@export var default_food_tag: StringName = &"comida"
## The tags that are food of substance (the rest only season): a dish's units count these.
@export var substance_tags: Array[StringName] = []

@export_group("Dishes")
## Tried in order; the first whose tags match the mix is the dish.
@export var dishes: Array[CalderoDish] = []
## What any other mix gives, and any mix with a podrido ingredient in it: one unit, and it feeds less.
@export var bad_dish_id: StringName = &"mazacote"

@export_group("A fire at midday")
## Calor per second a lit fire adds to each player this near, between 10:00 and 16:00.
@export var noon_heat_per_s: float = 0.0
@export var noon_heat_tiles: float = 2.0

static var _standard: CalderoTable = null


## The shipped table.
static func standard() -> CalderoTable:
	if _standard == null:
		_standard = load(PATH) as CalderoTable
	return _standard


## What `item` is to the pot: its row's tags, else the default tag for FOOD; empty when it never goes
## in: nothing, a dish of the pot itself, and a plant the run has not named yet (the identify game:
## the pot must not tell a safe fruit from the manzanillo).
func tags_for(item: ItemData) -> Array[StringName]:
	var none: Array[StringName] = []
	if item == null or item.identify_group != ItemData.IdentifyGroup.NONE or is_dish(item.id):
		return none
	for row: CalderoIngredient in ingredients:
		if row != null and row.item_id == item.id:
			return row.tags
	if not default_food_tag.is_empty() and item.tags.has(DataEnums.ItemTag.FOOD):
		none.append(default_food_tag)
	return none


func is_ingredient(item: ItemData) -> bool:
	return not tags_for(item).is_empty()


## una-lata-un-caldero: whether the pot holds back what a unit of `item` leaves (the empty can, the conch's
## shell) until it is cooked: a unit that goes in whole can be taken out whole.
func keeps_remainder(item: ItemData) -> bool:
	return item != null and item.durability == 1 and not item.remainder_item_id.is_empty()


## Host: what the units of `ids`, now cooked, leave goes to `bag` (or lies by its owner: Inventory.take_remainder).
func give_remainders(ids: Array[StringName], bag: Inventory, items: Callable) -> void:
	for id: StringName in ids:
		var item := items.call(id) as ItemData
		if keeps_remainder(item):
			bag.take_remainder(item)


## Whether `id` is something the pot gives.
func is_dish(id: StringName) -> bool:
	if id == bad_dish_id:
		return true
	for row: CalderoDish in dishes:
		if row != null and row.dish_id == id:
			return true
	return false


## Every cook tag in a mix of `ids`, each once.
func mix_tags(ids: Array[StringName], items: Callable) -> Array[StringName]:
	var tags: Array[StringName] = []
	for id: StringName in ids:
		for tag: StringName in tags_for(items.call(id) as ItemData):
			if not tags.has(tag):
				tags.append(tag)
	return tags


## The row a mix of `ids` matches, or null for the bad dish (no row, or `spoiled`: something podrido
## went in). `items` gives the ItemData of an id.
func row_for(ids: Array[StringName], spoiled: bool, items: Callable) -> CalderoDish:
	if spoiled or ids.size() < min_ingredients:
		return null
	var tags: Array[StringName] = mix_tags(ids, items)
	for row: CalderoDish in dishes:
		if row != null and row.matches(tags):
			return row
	return null


## The dish a mix of `ids` gives.
func dish_for(ids: Array[StringName], spoiled: bool, items: Callable) -> StringName:
	var row: CalderoDish = row_for(ids, spoiled, items)
	return row.dish_id if row != null else bad_dish_id


## How many units of it: one per ingredient of substance for a row that says so, else one.
func units_for(ids: Array[StringName], spoiled: bool, items: Callable) -> int:
	var row: CalderoDish = row_for(ids, spoiled, items)
	if row == null or not row.unit_per_substance:
		return 1
	var units: int = 0
	for id: StringName in ids:
		for tag: StringName in tags_for(items.call(id) as ItemData):
			if substance_tags.has(tag):
				units += 1
				break
	return maxi(units, 1)

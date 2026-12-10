class_name CalderoDish
extends Resource
## caldero: one row of the pot's dish table (game/resources/caldero.tres): which cook tags the mix
## must have for the pot to give this dish. Rows are tried in order; the first that matches wins.

# Holds this script until the engine's exit sweep reaches it (CalderoTable's typed array default).
const SELF: Script = CalderoDish

## The item the pot gives.
@export var dish_id: StringName = &""
## Every one of these tags must be in the mix.
@export var all_of: Array[StringName] = []
## With tags here, at least one of them must be in the mix.
@export var any_of: Array[StringName] = []
## None of these may be in the mix.
@export var none_of: Array[StringName] = []
## true: one unit per ingredient of substance in the mix (a fish each); false: one unit.
@export var unit_per_substance: bool = true


## Whether a mix with `tags` makes this dish.
func matches(tags: Array[StringName]) -> bool:
	for tag: StringName in all_of:
		if not tags.has(tag):
			return false
	for tag: StringName in none_of:
		if tags.has(tag):
			return false
	if any_of.is_empty():
		return true
	for tag: StringName in any_of:
		if tags.has(tag):
			return true
	return false

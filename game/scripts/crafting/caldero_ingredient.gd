class_name CalderoIngredient
extends Resource
## caldero: one thing that goes in the pot and what it is to the pot (its cook tags): a row of
## game/resources/caldero.tres, read by CalderoTable.

# Holds this script until the engine's exit sweep reaches it (CalderoTable's typed array default).
const SELF: Script = CalderoIngredient

## The item.
@export var item_id: StringName = &""
## What it is to the pot: "pescao", "carne", "fruta", "sal", "sazon"... (CalderoDish rows ask for these).
@export var tags: Array[StringName] = []

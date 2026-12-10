class_name AnimoAura
extends Resource
## animo-auras (survival-meters "Ánimo auras"): what being near something does to Ánimo. One row of
## res://resources/animo_auras.tres; a creature, a structure's recipe or a set piece names a row by
## `id` in its `animo_aura_id` field. The script has no numbers of its own.

## The id content names it by.
@export var id: StringName = &""
## Ánimo per second while a player stands within the radius: above 0 lifts, below 0 sinks.
@export var morale_per_s: float
## How far it reaches, in tiles.
@export var radius_tiles: float
## Near it a player is not alone at night: the night's drain stops (a teammate, a lit fire).
@export var keeps_company: bool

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
## por-que-se-mueve (ui-shell "Why a meter moves"): what the meters window calls it beside the Ánimo row
## while it lifts or sinks it: one or two short words, in Spanish and in English.
@export var why_es: String = ""
@export var why_en: String = ""


## Its word in `locale`: English when there is one, else Spanish.
func why(locale: String) -> String:
	return why_en if locale.begins_with("en") and not why_en.is_empty() else why_es

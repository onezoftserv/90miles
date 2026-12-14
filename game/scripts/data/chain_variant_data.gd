class_name ChainVariantData
extends DataPart
## el-faro-apagado (island-generation "Chain variants", "What a chain variant changes"): one variant
## of a chain, embedded in ChainData.variants. When a run generates the chain's island the variant is
## drawn by weight against the chain's own `variant_weight` (the standard), on dice of its own, so the
## ground is the same whichever comes (ChainVariants). A variant changes only what it lists here: the
## island's names, the NPCs who do not stand on it, the standing fittings that start broken and the
## line each player says on landing. Sources: ISLANDS "Chain variants", island-generation spec.

## Id within its chain, written in the island text's `variant` line (the dark lighthouse: apagado).
@export var id: StringName = &""
## Weight in the draw, against the chain's `variant_weight` and its other variants; 0 is never drawn.
@export var weight: float = 1.0

@export_group("Text")
## The island's name on this variant (the map page); empty keeps the chain's.
@export var name_es: String = ""
## English name; empty keeps the chain's.
@export var name_en: String = ""
## Lore on this variant; empty keeps the chain's.
@export_multiline var description_es: String = ""
## English lore; empty keeps the chain's.
@export_multiline var description_en: String = ""
## What each player says once on landing (ui-shell "Telling a chain variant"); empty says nothing.
@export var landing_line_es: String = ""
## English landing line.
@export var landing_line_en: String = ""

@export_group("Changes")
## NPC ids that do not stand on this variant's island, whatever their spawn rules say (Caridad).
@export var absent_npc_ids: Array[StringName] = []
## Standing POI ids whose fitting starts broken on this variant (the well: lighthouse_well).
@export var broken_poi_ids: Array[StringName] = []


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"absent_npc_ids": &"npcs",
		&"broken_poi_ids": &"pois",
	}


## The landing line in `locale` (the Spanish one where the English is empty), "" for none.
func landing_line(locale: String) -> String:
	if locale.begins_with("en") and not landing_line_en.is_empty():
		return landing_line_en
	return landing_line_es

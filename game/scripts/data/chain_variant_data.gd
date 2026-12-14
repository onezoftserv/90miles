class_name ChainVariantData
extends DataPart
## el-faro-apagado (island-generation "Chain variants", "What a chain variant changes"): one variant
## of a chain, embedded in ChainData.variants. When a run generates the chain's island the variant is
## drawn by weight against the chain's own `variant_weight` (the standard), on dice of its own, so the
## ground is the same whichever comes (ChainVariants). A variant changes only what it lists here: the
## island's names, the NPCs who do not stand on it, the standing fittings that start broken and the
## line each player says on landing. la-cantera: and its own signature POI, which the generator places
## in place of the chain's (ChainVariants.generating); a variant with none leaves the ground as it is.
## el-hotel: and POIs and route rows of its own, added to the chain's (never taking any away), with the
## number of routes its islands offer. el-caserio: a handmade island (IslandLayoutData.variants) lists
## variants too; one may be drawn whole, its own `layout` standing in the island's place.
## Sources: ISLANDS "Chain variants", island-generation spec.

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

@export_group("Generation")
## la-cantera (island-generation "A chain variant's own generation"): the POI that stands in place of
## the chain's signature POI on this variant's island, placed first and required as the chain's would
## be (the quarry: cantera in place of the bird colony). Empty keeps the chain's and changes nothing
## about the generation.
@export var signature_poi_id: StringName = &""
## la-cantera: walk bands in seconds from the landing for this variant's own POIs, over the chain's.
@export var poi_walk_s: Dictionary[StringName, Vector2] = {}
## el-hotel (island-generation "A chain variant's own POIs and routes"): POIs every island of this
## variant places besides the chain's, each required as a guaranteed one is (the resort's pool and its
## generator shed); the island's POI count rises by their number. Their walk bands go in `poi_walk_s`.
@export var poi_ids: Array[StringName] = []
## el-hotel: route rows added to the chain's table on this variant's islands (the resort's almendrón
## and board), rolled with the chain's own.
@export var routes: Array[ChainRouteEntryData] = []
## el-hotel: the routes this variant's islands offer (min, max), in place of the chain's; (0, 0) keeps
## the chain's.
@export var route_count: Vector2i = Vector2i.ZERO

@export_group("Drawn whole")
## el-caserio (island-generation "A handmade island's variants"): a handmade island's variant drawn by
## hand in full, the layout that stands in the island's place under the island's own id and is then
## dressed as the standard is (the coast cay's fishing village). Kept outside the catalog's islands
## folder, so it is never a journey stop of its own. A chain's variant leaves it empty.
@export var layout: IslandLayoutData = null


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"absent_npc_ids": &"npcs",
		&"broken_poi_ids": &"pois",
		&"signature_poi_id": &"pois",
		&"poi_walk_s": &"pois",
		&"poi_ids": &"pois",
	}


## la-cantera: whether this variant changes what the generator places (its own signature POI); el-hotel:
## or POIs, route rows or a route count of its own.
func changes_generation() -> bool:
	return not signature_poi_id.is_empty() or not poi_ids.is_empty() or not routes.is_empty() or route_count.y > 0


## The landing line in `locale` (the Spanish one where the English is empty), "" for none.
func landing_line(locale: String) -> String:
	if locale.begins_with("en") and not landing_line_en.is_empty():
		return landing_line_en
	return landing_line_es

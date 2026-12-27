class_name ChainVariantData
extends DataPart
## el-faro-apagado (island-generation "Chain variants", "What a chain variant changes"): one variant
## of a chain, embedded in ChainData.variants. When a run generates the chain's island the variant is
## drawn by weight against the chain's own `variant_weight` (the standard), on dice of its own, so the
## ground is the same whichever comes (ChainVariants). A variant changes only what it lists here: the
## island's names, the NPCs who do not stand on it, the standing fittings that start broken and the
## line each player says on landing. la-cantera: and its own signature POI, which the generator places
## in place of the chain's (ChainVariants.generating); a variant with none leaves the ground as it is.
## el-hotel: and POIs and route rows of its own, added to the chain's, with the number of routes its
## islands offer; el-bote-amarrado: and chain route rows its islands leave out (`absent_route_ids`). el-caserio: a handmade island (IslandLayoutData.variants) lists
## variants too; one may be drawn whole, its own `layout` standing in the island's place. la-boya: a
## chain's variant may set the generator's numbers by name (`generation_overrides`: the buoy's painter,
## size, land, landing and walk bands) and tell the last tide with lines of its own.
## Sources: ISLANDS "Chain variants", island-generation spec.

## Id within its chain, written in the island text's `variant` line (the dark lighthouse: apagado).
@export var id: StringName = &""
## Weight in the draw, against the chain's `variant_weight` and its other variants; 0 is never drawn.
@export var weight: float = 1.0
## una-vez-por-viaje: offered once a run at most: an island whose draw gives this variant stands as the
## standard when an earlier stop of the run already offered the chain as this variant (the blue hole).
@export var once_per_run: bool = false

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
## a-su-hora: whether that line tells of a far place by a way written in its words, as ChainData.landing_line_far.
@export var landing_line_far: bool = false
## la-boya (weather-daynight "The last tide on a variant"): what each player says at each step of the
## last tide on this variant's island, in order; empty keeps TideTuning's (the bar's).
@export var flood_lines_es: PackedStringArray = PackedStringArray()
@export var flood_lines_en: PackedStringArray = PackedStringArray()
## un-texto-a-la-vez: the last step's line to whoever the raft floats off with ("" for the tuning's).
@export var flood_off_es: String = ""
@export var flood_off_en: String = ""
## la-boya: the weather window's text once each step has come; empty keeps TideTuning's.
@export var flood_hints_es: PackedStringArray = PackedStringArray()
@export var flood_hints_en: PackedStringArray = PackedStringArray()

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
## el-bote-amarrado (island-generation "A chain variant's own POIs and routes"): route rows of the
## chain that this variant's islands leave out of their table, before its own rows join (the family's
## boat on the hotel: the family is not there, as `absent_npc_ids` says of Rosita).
@export var absent_route_ids: Array[StringName] = []
## la-boya (island-generation "A chain variant's generation overrides"): fields of the generator's copy
## of the chain, set by name after the variant's own signature, POIs and routes, so an override has
## the last word (the buoy: its layout rule, size, land, landing terrain and walk bands). The game
## reads run fields (routes, the kit, the time limit) from the catalog's chain, never from that copy,
## so the fields in KEPT_FIELDS may not be set here. ContentValidator reports a key that is no stored
## field of ChainData, or a value of another type (`override_problems`).
@export var generation_overrides: Dictionary[StringName, Variant] = {}

@export_group("Drawn whole")
## el-caserio (island-generation "A handmade island's variants"): a handmade island's variant drawn by
## hand in full, the layout that stands in the island's place under the island's own id and is then
## dressed as the standard is (the coast cay's fishing village). Kept outside the catalog's islands
## folder, so it is never a journey stop of its own. A chain's variant leaves it empty.
@export var layout: IslandLayoutData = null


## la-boya: the chain's fields a variant's overrides may not set: who the island is and what the
## run reads from the catalog's chain, not from the generator's copy.
const KEPT_FIELDS: Array[StringName] = [
	&"id", &"family", &"fixed_slot", &"distance_band", &"variants", &"variant_weight", &"routes",
]


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"absent_npc_ids": &"npcs",
		&"broken_poi_ids": &"pois",
		&"signature_poi_id": &"pois",
		&"poi_walk_s": &"pois",
		&"poi_ids": &"pois",
		&"absent_route_ids": &"routes",
	}


## la-cantera: whether this variant changes what the generator places (its own signature POI); el-hotel:
## or POIs, route rows or a route count of its own; la-boya: or any of the generator's numbers;
## el-bote-amarrado: or chain route rows it leaves out.
func changes_generation() -> bool:
	return not signature_poi_id.is_empty() or not poi_ids.is_empty() or not routes.is_empty() or route_count.y > 0 or not generation_overrides.is_empty() or not absent_route_ids.is_empty()


## la-boya: what is wrong with `generation_overrides` against `chain` (the chain that lists this
## variant): a key that is no stored field of ChainData or is one of KEPT_FIELDS, or a value whose type
## is not the chain's own field's. Empty when sound.
func override_problems(chain: ChainData) -> PackedStringArray:
	var found := PackedStringArray()
	if chain == null or generation_overrides.is_empty():
		return found
	var stored: Dictionary[StringName, bool] = {}
	for property: Dictionary in chain.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_STORAGE:
			stored[StringName(property["name"])] = true
	var keys: Array[String] = []
	for key: StringName in generation_overrides:
		keys.append(String(key))
	keys.sort()
	for name: String in keys:
		var key := StringName(name)
		if not stored.has(key):
			found.append("variant %s: override %s names no field of a chain" % [id, key])
		elif KEPT_FIELDS.has(key):
			found.append("variant %s: override %s is the chain's own and may not change" % [id, key])
		elif typeof(generation_overrides[key]) != typeof(chain.get(key)):
			found.append("variant %s: override %s is a %s, the chain's field a %s" % [id, key, type_string(typeof(generation_overrides[key])), type_string(typeof(chain.get(key)))])
	return found


## la-boya: the line (or with `hints`, the weather window's text) of last-tide step `step` (1-based) in
## `locale` on this variant's island; "" when this variant carries none, so the tuning's is said.
func flood_text(step: int, locale: String, hints: bool = false) -> String:
	var es: PackedStringArray = flood_hints_es if hints else flood_lines_es
	var en: PackedStringArray = flood_hints_en if hints else flood_lines_en
	return TideTuning.pick_flood_text(es, en, step, locale)


## The landing line in `locale` (the Spanish one where the English is empty), "" for none.
func landing_line(locale: String) -> String:
	return Habla.both(landing_line_es, landing_line_en, locale)

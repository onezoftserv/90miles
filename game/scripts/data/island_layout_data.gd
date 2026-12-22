class_name IslandLayoutData
extends ContentData
## A handmade island as text rows plus a legend (island-generation "Handmade sandbar"). Every
## glyph in the rows needs a terrain in `terrain_glyphs`; the other glyph fields say which ones
## are the palms, the workbench, the spawn points, the tide pools and the pick-ups. Moving a palm
## or adding a jug is an edit of the rows. Files live in game/resources/islands/.

## The objective row's budget (ui-shell "Objective row").
const LAUNCH_LINE_MAX: int = 27

@export_multiline var description_es: String = ""
@export_multiline var description_en: String = ""

@export_group("Map")
## One string per row, all the same length.
@export var rows: PackedStringArray = PackedStringArray()
@export var terrain_glyphs: Dictionary[String, DataEnums.Terrain] = {}
## Glyphs whose cells are shaded (the hut).
@export var shade_glyphs: String = ""
## lo-que-se-ve: rows of ground north of the shaded cells that the hut's roof leans over: shade from the
## sun and out of sight, as they are drawn, though the rain gets in. Data, not art: 1 for the lean-to.
@export_range(0, 2) var roof_back_rows: int = 0

@export_group("Palms")
@export var palm_glyph: String = ""
## Coconuts on the island, shared over the palms in reading order (the first ones get more).
@export var coconut_total: int = 0
## Indices into the palms (reading order) where gulls nest (creatures-ai).
@export var nest_palms: Array[int] = []
## Seconds the interact button is held to climb.
@export var climb_hold_s: float = 2.0
## What one climb costs the climber (energy).
@export var climb_effects: Array[EffectData] = []

@export_group("Markers")
@export var workbench_glyph: String = ""
@export var solo_spawn_glyph: String = ""
## One glyph per co-op spawn point, in join order (the host first).
@export var coop_spawn_glyphs: String = ""
@export var tide_pool_glyph: String = ""
## The beach cell where the raft is built.
@export var raft_site_glyph: String = ""

@export_group("Routes")
## The routes the island offers (RouteData ids in game/resources/routes/).
@export var route_ids: Array[StringName] = []
## la-esperanza: routes a drawn island offers only on some runs, one row each (read for `route_id`,
## `chance` and `starter_npc_id`): each row's carrier `chance` is rolled once for the run's own
## island, after `route_ids` (IslandRoutes.offered_ids). The island as drawn offers none of them.
@export var route_rows: Array[ChainRouteEntryData] = []
## la-red-fantasma: route id -> the anchor cell of the starter POI the generator forced in for it
## (its chain row's `starter_poi_id`); the route's carrier waits beside it. A route whose starter
## fitted nowhere has none. Written to the island text as `start` lines.
@export var route_starts: Dictionary[StringName, Vector2i] = {}
## la-red-fantasma: route id -> that starter POI's id (a PoiData id), drawn at its cell as decor.
@export var route_start_pois: Dictionary[StringName, StringName] = {}
## el-faro (island-generation "Standing POIs"): POI id -> the anchor cell of a placed POI whose data
## says it stands (the keeper's house, the lighthouse, the well), drawn at its cell as decor under its
## id and fitted there (PoiFittings). Written to the island text as `poi` lines.
@export var poi_cells: Dictionary[StringName, Vector2i] = {}
## la-balsa-en-la-sala (island-generation "Set pieces on a drawn island"): set piece id (a SetPieceData
## id) -> the cell its site stands on, on a hand-drawn layout. Each is placed when its roll holds
## (SetPieceSites.rolled), on every peer from the same data.
@export var set_piece_cells: Dictionary[StringName, Vector2i] = {}
## The island riders reach when a crossing from this one ends (an id in game/resources/islands/);
## empty when none is built yet, and the run ends with the summary instead.
@export var next_island: StringName = &""

@export_group("Chain")
## The family the island belongs to: the creature spawn rules read it.
@export var chain_family: DataEnums.ChainFamily = DataEnums.ChainFamily.SANDBAR

@export_group("Drinking and signs")
## The shore cell of drinkable water (the coast cay's lagoon); empty when the island has none.
@export var drink_glyph: String = ""
## Seconds the interact button is held to drink.
@export var drink_hold_s: float = 2.0
## What one drink does to the drinker. An effect with delay_s applies that long after the drink.
@export var drink_effects: Array[EffectData] = []
## Signs: one glyph each, shown as speech bubbles.
@export var signs: Array[IslandSignData] = []

@export_group("HUD")
## The objective row's words once the raft is built (content-data "Launch lines"), at most
## LAUNCH_LINE_MAX characters; empty uses the HUD's default line. Never names a secret island.
@export var launch_line_es: String = ""
## English launch line; empty uses the Spanish one.
@export var launch_line_en: String = ""

@export_group("Pick-ups")
@export var pickups: Array[IslandGlyphData] = []

@export_group("Secret")
## Never generated, listed as a numbered island, counted or scaled; only the feature that owns it
## opens it, and it gets no creature spawner (secret-cay, island-generation "Off-graph handmade
## layouts").
@export var off_graph: bool = false
## Never shown, listed or hinted by any discovery, map, marker or AI system (secret-cay "Secrecy").
@export var secret: bool = false
## The cell of the island's chest; empty when it has none.
@export var chest_glyph: String = ""
## The item the chest lays beside itself when it opens (an id in game/resources/items/).
@export var chest_item_id: StringName = &""
## Scenery cells: glyph to a decor id (embers, cigar_smoke, drag_mark, cut_line, post...).
@export var decor_glyphs: Dictionary[String, StringName] = {}
## Each decor id's placeholder colour, drawn on its cells until its art comes.
@export var decor_colors: Dictionary[StringName, Color] = {}
@export_group("Parajes")
## los-parajes: the rules that dress this island's empty ground from the run seed (ParajeDresser);
## null means the island is the same every run (the secret cay).
@export var parajes: ParajeRulesData = null
## los-parajes: glyphs whose cells hold a creature the host stands there (a hutía in the thicket):
## glyph to creature id (an id in game/resources/creatures/).
@export var creature_glyphs: Dictionary[String, StringName] = {}
@export_group("Variants")
## el-caserio (island-generation "A handmade island's variants"): the standard's weight in the draw
## against this island's `variants`, as a chain's (`ChainData.variant_weight`).
@export var variant_weight: float = 1.0
## el-caserio: the variants drawn per visit against the standard, as a chain's are (ChainVariants); one
## with a `layout` is drawn whole, that layout standing in this island's place under this island's id
## (the coast cay's fishing village).
@export var variants: Array[ChainVariantData] = []
## los-gemelos: the island whose variants these are: the draw's dice and a test's pin are keyed by it.
## Empty: this island's own id. The sandbar names itself, so a copy of it made under another id (39
## test suites build one to offer a route on island 3) draws, and is pinned, as the sandbar is.
@export var variant_owner: StringName = &""


## The launch line in `locale` (English, else Spanish); "" when the island has none.
func launch_line(locale: String = Habla.locale) -> String:
	if locale.begins_with("en") and not launch_line_en.is_empty():
		return launch_line_en
	return launch_line_es


func get_reference_fields() -> Dictionary[StringName, StringName]:
	var fields: Dictionary[StringName, StringName] = {}
	if not chest_item_id.is_empty():
		fields[&"chest_item_id"] = &"items"
	return fields


## los-gemelos: the id the draw of this island's variants is keyed by (`variant_owner`, else its id).
func variants_owner() -> StringName:
	return variant_owner if not variant_owner.is_empty() else id


## el-caserio: this island's variant with `variant_id`, or null (the standard, or none listed).
func variant(variant_id: StringName) -> ChainVariantData:
	if variant_id.is_empty():
		return null
	for listed: ChainVariantData in variants:
		if listed != null and listed.id == variant_id:
			return listed
	return null

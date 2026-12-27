class_name ChainData
extends ContentData
## One playable island layout: family, band, run slot, landmass and layout rule, POI and route
## tables, boss, hazards, ambient items, texts and the crossing out. el-faro-apagado: its `variants`
## (ChainVariantData) are drawn per visit against the standard's `variant_weight`; a variant changes
## only what it lists, and the island keeps this chain's id (ChainVariants).
## Files live in game/resources/chains/. Sources: ISLANDS, island-generation and crossing specs.
## Creature lists, weather weights and NPC exclusions live on the spawn rules and WeatherData.

## Fixed position of the chain in a run.
enum RunSlot {
	BRANCH,
	FIRST,
	SECOND,
	LAST,
}

## Generator painter (code) that builds the layout.
enum LayoutRule {
	CRESCENT,
	TWIN_BARS,
	BUNKER_POINT,
	VILLAGE,
	MANGROVE_MAZE,
	RIVER_MOUTH,
	REEF_RING,
	BLUE_HOLE,
	BIRD_CLIFFS,
	QUARRY,
	LIGHTHOUSE_ISLAND,
	DUNE_KEY,
	RESORT,
	FREIGHTER,
	YACHT_FLAT,
	TIDAL_SANDBAR,
	BUOY,
}

## Where the chain's boss is fought.
enum BossStage {
	NONE,
	ISLAND,
	CROSSING_OUT,
}

## Scripted events on the crossing out of this chain.
enum CrossingEvent {
	SHARK_PASS,
	SQUALL_LINE,
	SEARCHLIGHT,
	CUTTER_CHASE,
	TIGER_SHARK,
	LIGHTHOUSE_BEAM,
	MIAMI_FISHERMAN,
	LAST_PATROL,
}

@export_group("Text")
## Lore for the arrival card.
@export_multiline var description_es: String = ""
## English lore for the arrival card.
@export_multiline var description_en: String = ""
## la-ruta-marcada: the short name the libreta's route lists at a fork ("Faro"); empty: the name.
@export var short_name_es: String = ""
@export var short_name_en: String = ""
## un-barco-a-la-vista: what each player says once on landing on this chain's standard island (ui-shell
## "Telling a chain variant"); empty says nothing. A variant says its own line or none, never this one.
@export var landing_line_es: String = ""
@export var landing_line_en: String = ""
## a-su-hora: whether that line tells of a far place by a way written in its words ("pa'l este"), so that it waits for
## clear air as one with `{rumbo}` does (VariantWatch).
@export var landing_line_far: bool = false

@export_group("Run")
## Chain family; used by the run graph, filters and carry-over.
@export var family: DataEnums.ChainFamily = DataEnums.ChainFamily.SANDBAR
## el-faro-apagado: the standard's weight in the draw against this chain's `variants` (each variant
## its own weight); with no variants the island is always the standard.
@export var variant_weight: float = 1.0
## Distance band of the chain.
@export var distance_band: DataEnums.DistanceBand = DataEnums.DistanceBand.MID
## FIRST (sandbar), SECOND (coast), LAST (final) or BRANCH.
@export var fixed_slot: RunSlot = RunSlot.BRANCH

@export_group("Layout")
## Generator painter (code).
@export var layout_rule: LayoutRule = LayoutRule.CRESCENT
## Tileset used to paint the island (asset).
@export var tileset: TileSet = null
## Min/max land share of the grid (0..1).
@export var land_fraction: Vector2 = Vector2(0.2, 0.4)
## Separate land bodies (twin bars 2, buoy 0).
@export var landmass_count: int = 1
## Max distance in tiles from any land tile to water; 0 means no limit (sandbar 6).
@export var max_inland_distance_tiles: int = 0
## Min/max width of the shallows band, in tiles.
@export var shallows_width_tiles: Vector2i = Vector2i(1, 2)
## Min/max width of the beach band, in tiles.
@export var beach_width_tiles: Vector2i = Vector2i(2, 4)
## Interior terrain -> share of the land (0..1).
@export var biome_weights: Dictionary[DataEnums.Terrain, float] = {}
## Terrain features the layout must carve.
@export var terrain_features: Array[DataEnums.TerrainFeature] = []
## Land exists only at low tide. las-noventa-millas: with `time_limit_s`, the island floods instead
## of turning the day's tide (TideKeeper: the last tide takes the sand by rings).
@export var submerged_at_high_tide: bool = false
## Forced departure after this many seconds; 0 means none (final 360 = one tide). las-noventa-millas:
## the last tide's last step, when the raft leaves with everyone still on the island.
@export var time_limit_s: float = 0.0
## las-noventa-millas: what the raft's build site holds when the party lands with no raft and no
## salvage (a swim, a carrier, a release): the site takes each item up to what the party's raft needs.
## Empty for every chain but the final bar.
@export var raftless_kit: Dictionary[StringName, int] = {}
## la-soga-que-quedaba: what comes ashore beside a raft that lands standing but too loose to launch
## (under CrossingTuning.launch_refuse_below): what one mend asks and this island does not have. Empty
## for every chain but the final bar.
@export var loose_raft_kit: Dictionary[StringName, int] = {}
## Min/max arrival spacing between players, in tiles (replaces the 'Scattered landing' POI).
@export var spawn_scatter_tiles: Vector2i = Vector2i(0, 5)
## Players may start on different landmasses.
@export var spawn_split_across_landmasses: bool = false

@export_group("Generation")
## Columns and rows of the generated grid.
@export var grid_size: Vector2i = Vector2i(96, 64)
## Tiles along every edge that stay water.
@export var edge_margin_tiles: int = 8
## Min/max land cells; (0, 0) means land_fraction alone bounds the land.
@export var land_cells: Vector2i = Vector2i.ZERO
## The shore band's terrain away from the lee.
@export var shore_terrain: DataEnums.Terrain = DataEnums.Terrain.BEACH
## The shore band's terrain on the lee coast.
@export var lee_terrain: DataEnums.Terrain = DataEnums.Terrain.BEACH
## Outward direction of the lee coast (west is (-1, 0)).
@export var lee_facing: Vector2i = Vector2i(-1, 0)
## la-piedra (art-pass "A chain's beach look"): the terrain the island's beach is drawn as (the rocky
## key's stony beach: SHINGLE). Only the terrain view reads it; the simulation, the island text and
## its hash see a beach.
@export var beach_look: DataEnums.Terrain = DataEnums.Terrain.BEACH
## Painter parameters: spine length in tiles (min, max).
@export var shape_length_tiles: Vector2i = Vector2i(40, 60)
## Painter parameters: total bend of the spine in degrees (min, max).
@export var shape_bend_degrees: Vector2i = Vector2i(0, 60)
## Painter parameters: half-width of the land round the spine in tiles (min, max).
@export var shape_half_width_tiles: Vector2i = Vector2i(6, 10)
## Painter parameters: the spine's turns are spread evenly along it (each moved a little by the
## seed), so it bends as one arc; false draws each turn anywhere along it (reef-growth).
@export var shape_even_turns: bool = false
## Painter parameters: the shortest spine in tiles an attempt may keep once it is cut to fit the
## grid; a shorter one is rerolled. 0 means any length (reef-growth).
@export var shape_min_spine_tiles: int = 0
## Painter parameters (reef-shapes): how the spine turns. ARC spreads its turns along the whole
## spine, one way; HOOK keeps the spine straight and makes its turns in the last part; ESE turns one
## way over its first half and the other way over its second.
enum ShapeTurns { ARC, HOOK, ESE }
@export var shape_turns: ShapeTurns = ShapeTurns.ARC
## Painter parameters (reef-shapes): the spine is mirrored east to west.
@export var shape_mirror: bool = false
## Painter parameters (reef-shapes): the spine is turned a quarter (its x and y swapped), so an arc
## opens east or west. Only for a grid near enough square to hold it.
@export var shape_transpose: bool = false
## reef-shapes: the name of the shape family this chain copy was dealt (empty on a template).
@export var shape_family_id: StringName = &""
## la-boya (island-generation "The landing terrain"): the ground the party lands on and the raft site
## stands on, beside shallows on the lee coast; beach on every island but the buoy (its steel deck).
@export var landing_terrain: DataEnums.Terrain = DataEnums.Terrain.BEACH
## Beach cells where arrivals land.
@export var landing_cell_count: int = 4
## Largest distance in tiles between any two landing cells.
@export var landing_spread_tiles: int = 5
## Seconds a lone arrival walks to the raft site (min, max).
@export var raft_site_walk_s: Vector2 = Vector2(0.5, 3.0)
## la-boya: the raft site stands on a cell beside the shallows (the raft tied alongside the buoy), so
## the raft's work point, on its landward side, never falls on the deck's middle where the mast stands.
## Off on every other island, whose raft sites are drawn as before.
@export var raft_site_beside_water: bool = false
## el-casco-por-dentro (island-generation "The freighter's hull"): the deck plan of the ship aground on
## the chain's east coast, which the FREIGHTER painter lays there; its anchor is the signature POI's.
@export var hull: HullPlanData = null
## Seconds a lone arrival walks to the farthest land (min, max).
@export var far_end_walk_s: Vector2 = Vector2(0.0, 60.0)
## POI id -> seconds a lone arrival walks to its anchor (min, max).
@export var poi_walk_s: Dictionary[StringName, Vector2] = {}
## The least seconds a lone walker needs between the two POI centres lying farthest apart; an
## island whose zones bunch closer is rerolled. 0 means no check (reef-growth).
@export var poi_spread_walk_s: float = 0.0
## Attempts before the fallback island.
@export var max_attempts: int = 50
## The last attempts that skip rolled POIs.
@export var relaxed_attempts: int = 5
## Run seed of the fallback island (index 0).
@export var fallback_seed: int = 0

@export_group("POIs")
## Min/max POIs placed, including forced route starters and NPC camps.
@export var poi_count: Vector2i = Vector2i(3, 6)
## POI id -> inclusion chance (0..1). Excludes NPC camps and route starters, which are forced in.
@export var poi_chances: Dictionary[StringName, float] = {}
## How many of the rolled POIs an island draws (min, max), picked by weight (`poi_chances`);
## (-1, -1) rolls each POI on its own chance instead (reef-growth).
@export var rolled_poi_count: Vector2i = Vector2i(-1, -1)
## POI ids always placed.
@export var guaranteed_poi_ids: Array[StringName] = []
## POI id of the chain's signature; also guaranteed.
@export var signature_poi_id: StringName = &""

@export_group("Routes")
## Min/max escape routes exposed.
@export var route_count: Vector2i = Vector2i(2, 3)
## Allowed routes with per-chain overrides.
@export var routes: Array[ChainRouteEntryData] = []

@export_group("Threats")
## Chance (0..1) of one set piece on the island (TBD).
@export var set_piece_chance: float = 0.5
## Min/max creature types rolled from the creatures whose spawn rules match this chain.
@export var creature_types_per_island: Vector2i = Vector2i(3, 5)
## Creature id of the chain's single boss.
@export var boss_id: StringName = &""
## ISLAND or CROSSING_OUT; NONE when the chain has no boss.
@export var boss_stage: BossStage = BossStage.NONE
## Island-wide environmental hazards.
@export var hazards: Array[DataEnums.EnvHazard] = []

@export_group("Resources")
## Items placed outside POIs (night crabs are a creature rule).
@export var ambient_resources: Array[SpawnEntryData] = []
## Min/max bottle notes on the beaches.
@export var bottle_note_count: Vector2i = Vector2i(1, 3)
## Important texts picked from the POI loot.
@export var important_text_count: int = 1

@export_group("Parajes")
## parajes-del-arrecife: the rules that dress the empty ground of the islands this chain generates
## from the run seed (ParajeDresser), once each is generated; null leaves them as generated.
@export var parajes: ParajeRulesData = null

@export_group("Crossing out")
## Scripted events on the crossing out, in spec order.
@export var crossing_events: Array[CrossingEvent] = []
## Gulf Stream push east on the crossing out, in tiles/s.
@export var current_push_tiles_per_s: float = 0.0

@export_group("Arrival")
## Run flags set on arrival (flag names, not content ids).
@export var flags_on_enter: Array[StringName] = []

@export_group("Variants")
## el-faro-apagado (island-generation "Chain variants"): the variants drawn per visit against the
## standard (`variant_weight`); the lighthouse key's dark lighthouse.
@export var variants: Array[ChainVariantData] = []


## la-ruta-marcada: the short name in `locale` (the Spanish short name when the English one is
## empty), else the display name.
func short_name(locale: String = Habla.locale) -> String:
	var short: String = Habla.both(short_name_es, short_name_en, locale)
	return short if not short.is_empty() else get_display_name(locale)


## un-barco-a-la-vista: the standard island's landing line in `locale` (the Spanish one where the
## English is empty), "" for none.
func landing_line(locale: String) -> String:
	return Habla.both(landing_line_es, landing_line_en, locale)


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"poi_chances": &"pois",
		&"guaranteed_poi_ids": &"pois",
		&"signature_poi_id": &"pois",
		&"boss_id": &"creatures",
		&"poi_walk_s": &"pois",
	}


## el-faro-apagado: the variant of this chain with `variant_id`, or null (the standard, or none listed).
func variant(variant_id: StringName) -> ChainVariantData:
	if variant_id.is_empty():
		return null
	for listed: ChainVariantData in variants:
		if listed != null and listed.id == variant_id:
			return listed
	return null

class_name PoiData
extends ContentData
## One point-of-interest type placed by the island generator: placement rule, loot and vault,
## water service, features, vantage and gates. Files live in game/resources/pois/; the id is
## the 'kind' for the no-duplicates rule. Sources: ISLANDS POI tables, island-generation spec.
## Creature and NPC spawns live on CreatureSpawnRuleData.poi_ids and NpcSpawnRuleData.poi_id.

## Map icon family.
enum Category {
	RESOURCE,
	WATER,
	SHELTER,
	NPC_CAMP,
	WRECK,
	LANDMARK,
}

## How a water source refills.
enum WaterRefill {
	NONE,
	CONTINUOUS,
	DAILY,
	RAIN,
}

## Services a POI offers.
enum Feature {
	WORKBENCH,
	SHADE,
	STRUCTURE,
	HIDING_SPOT,
	PATROL_SAFE,
	DRY_CAMPSITE,
	BED,
	STORM_SHELTER,
	SEALED_STORAGE,
	RAFT_BUILD_SITE,
	MOORING,
	FISHING_SPOT,
}

## What can be spotted from the POI.
enum Vantage {
	NONE,
	NEXT_ISLAND,
	ALL_CHAIN_ISLANDS,
}

## bajo-techo: the cells a house shows a person inside, from the anchor in the middle of its three by three
## roofed cells: the ground behind them that IslandLayout.cells_inside says.
const INSIDE_A_HOUSE: Array[Rect2i] = [Rect2i(-2, -4, 5, 3), Rect2i(-1, -5, 3, 1)]

@export_group("Text")
## Tooltip text.
@export_multiline var description_es: String = ""
## English tooltip text.
@export_multiline var description_en: String = ""

@export_group("Placement")
## Map icon family.
@export var category: Category = Category.RESOURCE
## Where the generator may place it.
@export var placement: DataEnums.Placement = DataEnums.Placement.ANY_LAND
## Must touch navigable water (boats, wrecks).
@export var needs_shoreline_access: bool = false
## Island features that must exist for it to be placed.
@export var required_terrain: Array[DataEnums.TerrainFeature] = []
## Minimum distance to other POIs, in tiles.
@export var min_distance_tiles: int = 12
## Repeated objects inside (6 palms, 6 lobster traps, 3 rock bowls).
@export var object_count: int = 1
## Terrain the anchor cell may be; empty means any cell its placement allows.
@export var anchor_terrain: Array[DataEnums.Terrain] = []
## Least Chebyshev distance in tiles from the anchor to water.
@export var anchor_min_water_tiles: int = 0
## Cells within this Chebyshev distance of the anchor are shaded; -1 means none.
@export var shade_tiles: int = -1
## el-faro (island-generation "Standing POIs"): its structure stands at its anchor. A generated
## island keeps the anchor in its text (a `poi` line), stands it as scenery under this POI's id (its
## look, if the decor art has one) and fits there the well or lookout its data names (PoiFittings).
@export var stands: bool = false
## el-faro: how many rows of tiles the standing structure's art rises behind (north of) its base,
## the base being its shade block when it has one (the porch before a house), else its anchor. The
## placer keeps those cells, as wide as the base and at least 3 wide, clear of pick-ups so that
## nothing lies hidden behind the art.
@export var rows_behind: int = 0
## a-la-vista (art-pass "Nobody is lost behind a building"): the ground its picture hides when it is bigger than a
## house: cells past each side of its roof (x) and rows up from the roof's back row (y), where nobody stands
## and no box or sign is put (NpcPlacement.hidden_cells). Zero: what a house hides. It moves nothing the
## placer lays.
@export var hides: Vector2i = Vector2i.ZERO
## bajo-techo (survival-meters "The inside of a building is data"): the cells, from its anchor, where its picture shows a
## person inside it: shade, dry and shelter to a player, as its roofed cells are. A house's unless it says
## (INSIDE_A_HOUSE, and only for a POI that roofs its cells); none for a roof with nobody behind it (a car,
## a ship's camp). The placer never reads it, and test_bajo_techo.gd holds it to the drawing.
@export var inside: Array[Rect2i] = INSIDE_A_HOUSE
## techo-que-tape (survival-meters "Shade with no roof"): what shades its cells is no roof (a car's bare chassis):
## it keeps the sun and a patrol's eyes off and no weather, so nobody is dry or safe from the hurricane or a
## bolt there, and the storm's goal never leads to it. The placer never reads it.
@export var open_to_sky: bool = false
## los-rayos (weather-daynight "A strike seeks the tallest point near a player out in the storm"):
## the standing structure is the tallest thing round it, so a lightning strike aimed at a player
## near its anchor goes to it instead (the casuarina grove), and the strikes nobody stands under fall
## on it. Read only for a standing POI.
@export var draws_lightning: bool = false
## las-noventa-millas (island-generation "Offshore POIs"): with the OFFSHORE placement, the
## Chebyshev distance in tiles from the anchor (a shallows cell) to the nearest land.
@export var offshore_tiles: int = 6
## el-escondite (island-generation "A POI placed last"), a generated island's own POI only: placed
## after every other POI and the starters, with the POI dice where the others left them, so it moves
## no POI, starter, pick-up or route the island had without it. It is still one of the island's POIs
## (counted, at least its own minimum distance from every POI and starter, in its walk band,
## written); one the chain requires that fits nowhere fails the attempt. Ignored for a starter.
@export var placed_last: bool = false

## la-balsa-encalla (island-generation "The rafts run aground are drawn"): what the POI is about is drawn
## at its anchor, flat under its finds (its decor look), and the island's text keeps the anchor, but
## nothing stands there: no cell is taken and no find, starter or route moves. A standing POI is drawn
## already.
@export var drawn: bool = false
## la-balsa-encalla: the decor id drawn in place of the POI's own on about half its islands (PoiLooks), or
## empty for none: the empty raft with the rescue's paint on it.
@export var other_look: StringName = &""

@export_group("Sign")
## las-noventa-millas (island-generation "A POI's sign"): a sign stands on the anchor with these
## lines (no sign when the Spanish line is empty): E opens the note on the reader's HUD, like every
## flavour sign, and reading changes nothing.
@export_multiline var sign_es: String = ""
@export_multiline var sign_en: String = ""
## letra-fresca: what else it says to whoever reads it in another run, as IslandSignData.more_texts.
@export var more_signs: PackedStringArray = PackedStringArray()
## How the sign is drawn: a key of StructureArtData.sign_looks, or empty for the sign board.
@export var sign_look: StringName = &""
## el-fallo (island-generation "A POI's sign rewards its reading"): what the host lands on a player who
## reads the sign (IslandSign.read), each effect under its own limit (the piling's board: +5 Ánimo once a
## run to each reader, and the run flag `pilote_leido`); empty, reading changes nothing.
@export var sign_read_effects: Array[EffectData] = []
## pies-secos (npcs-dialogue "Talk about a sign that was read"): who talks about the sign with a player
## who read it, in order (the piling: Tomás, then Ramón): the first on the island says the lines of its
## dialogue state `call_sign_<poi id>`, once a run. Needs read effects, or the host never hears of a read.
@export var sign_talk_npcs: Array[StringName] = []

@export_group("Palms")
## Min/max palms in the POI.
@export var palm_count: Vector2i = Vector2i.ZERO
## Min/max coconuts over all its palms.
@export var palm_coconuts: Vector2i = Vector2i.ZERO
## Terrain a palm stands on.
@export var palm_terrain: DataEnums.Terrain = DataEnums.Terrain.BEACH
## Palms lie within this many tiles of the anchor.
@export var palm_within_tiles: int = 0
## Least distance in tiles between two palms.
@export var palm_apart_tiles: int = 0

@export_group("Look")
## Prefab with the component objects (asset).
@export var scene: PackedScene = null
## Map-knowledge icon (asset).
@export var map_icon: Texture2D = null
## la-cantera: the frames a fitting that stands on this POI draws (the quarry's pit: `up`, `down` and
## `dry`); empty, the fitting's own (the lighthouse well's). Drawing only, never the simulation.
@export var fitting_frames: SpriteFrames = null
## los-trastos-del-monte: that fitting lies in the ground (the hotel's pool, the quarry's pit): it is drawn
## under everyone, whichever side of it they stand on. Drawing only.
@export var fitting_flat: bool = false

@export_group("Access")
## Tide needed to use it.
@export var tide_access: DataEnums.Tide = DataEnums.Tide.ANY
## The POI stays hidden until these pass (Navigation ≥1 to notice).
@export var notice_conditions: Array[ConditionData] = []
## Needed for the main service (lamp needs kerosene, pump broken).
@export var use_conditions: Array[ConditionData] = []

@export_group("Loot")
## Items, tags and texts placed or harvestable here; the only home of text placement.
@export var loot: Array[SpawnEntryData] = []
## Vault entries: taking vault_pick_count of them locks the rest.
@export var vault_loot: Array[SpawnEntryData] = []
## How many vault entries may be taken.
@export var vault_pick_count: int = 0
## Dives needed to raise the prize; 0 means no diving. el-hoyo-azul (island-generation "Diving for the
## outboard"): counted by HoleDive for a standing POI over deep water, the party's dives together.
@export var dive_count: int = 0
## el-hoyo-azul: the seconds one dive must spend within `dive_reach_tiles` of the hole's middle to count.
@export var dive_s: float = 3.0
## el-hoyo-azul: how near (tiles, from the middle of the deep water the POI stands by) a dive counts.
@export var dive_reach_tiles: float = 1.5
## el-hoyo-azul: the heavy find (HeavyLoads) the last dive raises onto the rim; never a pick-up.
@export var dive_prize_id: StringName = &""
## la-sala-de-maquinas: the spot of the POI's ship the dives are made at (HullPlanData.spots: the engine
## room); empty, or with no ship, the middle of the water the POI stands by.
@export var dive_spot: StringName = &""
## la-sala-de-maquinas: the creature every counted dive calls (the freighter's tiger shark), and how far
## round the dives' middle, in tiles, it hunts from then on; empty calls nobody.
@export var dive_calls_id: StringName = &""
@export var dive_calls_range_tiles: float = 10.0
## la-sala-de-maquinas: the sound (SoundBank) every peer hears from the dives' middle as one counts; empty
## is silent.
@export var dive_sound: StringName = &""
## Costs that belong to the place (palm climbing energy); item harm stays on ItemData.
@export var harvest_effects: Array[EffectData] = []

@export_group("Water")
## Item id drawn per cup; empty means no water.
@export var water_item_id: StringName = &""
## Cups held; 0 with a water item means unlimited. la-cantera: on a standing POI, the cups its fitting
## holds before it is dry for good (the quarry's pit, 20); elsewhere a stack laid at the anchor.
@export var water_capacity_cups: int = 0
## How the water refills.
@export var water_refill: WaterRefill = WaterRefill.NONE
## Cups added per refill.
@export var water_refill_cups: int = 0
## Seconds to draw one cup.
@export var seconds_per_cup: float = 0.0
## The water must be boiled before drinking.
@export var water_needs_boiling: bool = false
## el-faro-apagado (island-generation "Fixing the broken well"): what a broken fitting of this POI takes
## to fix (one of it, spent by the fix: the well's rope); empty means it cannot be fixed.
@export var fix_item_id: StringName = &""
## Seconds of holding interact to fix it, before a companion who mends faster shortens it.
@export var fix_hold_s: float = 0.0
## el-apagon (island-generation "The resort's generator"): the generator that stands on this POI (the
## resort's generator shed), started with a fuel item and lighting a place while it runs; null, none.
@export var generator: GeneratorData = null
## cada-cayo-suena: what it sounds like by itself (the buoy's bell), or null. A standing POI's.
@export var voice: PlaceVoice = null
## la-cama (island-generation "A bed in a house"): the bed that stands on this POI (the family's house),
## where a player sleeps a whole day and gets up restored; null, none.
@export var bed: BedData = null
## los-que-se-quedan (island-generation "The chair on the family's porch"): the chair that stands beside
## this POI (the family's house), where the party may choose to stay and end the run; null, none.
@export var stay: StayData = null
## la-onda-corta (island-generation "El Loco's radio"): the radio that stands on this POI (the radio
## cave's), powered by a battery the island lays near it and tuned with a hold; null, none.
@export var radio: RadioData = null
## la-trocha-y-el-alicate (island-generation "Nails pried from the freighter"): what a tool pries out of
## this POI (the freighter hull's nailed deck plates: the pliers' nails); null, nothing.
@export var pry: PryData = null
## los-yates (island-generation "The six yachts"): the vault under water this standing POI is (a sunk
## yacht of the yacht graveyard), forced open by a dive; the island's keeper lets the party open so many
## (SunkenVaults); null, none.
@export var sunken_vault: SunkenVaultData = null

@export_group("Services")
## Services offered; STORM_SHELTER is the only home of hurricane shelter.
@export var features: Array[Feature] = []
## What can be spotted from it.
@export var vantage: Vantage = Vantage.NONE
## Scales noise made inside (cave echoes ×2).
@export var noise_multiplier: float = 1.0
## Effects of the main interaction (a bed costs a day and restores everything).
@export var interact_effects: Array[EffectData] = []
## Local environmental hazards (reef_flats RIP_CURRENT).
@export var hazards: Array[DataEnums.EnvHazard] = []


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"water_item_id": &"items",
		&"fix_item_id": &"items",
		&"sign_talk_npcs": &"npcs",
		&"dive_prize_id": &"items",
		&"dive_calls_id": &"creatures",
	}


## la-cantera (island-generation "The quarry's flooded pit"): whether this POI's water is drawn at a
## fitting that stands on it (a Well) rather than laid as a pick-up: a time per cup (the lighthouse
## well, endless), or a capacity on a standing POI (the quarry's pit, 20 cups). A capacity on a POI that
## does not stand (the limestone cave's 2 cups) is a stack laid at its anchor. el-hotel (island-
## generation "The resort's pool"): any standing POI with water is drawn at its fitting; with neither a
## time nor a capacity it is endless and gives the next cup at once (the resort's pool).
func is_drawn_water() -> bool:
	if water_item_id.is_empty():
		return false
	return seconds_per_cup > 0.0 or stands


## What the place is, in `locale`: Spanish where there is no English.
func get_description(locale: String = Habla.locale) -> String:
	return Habla.both(description_es, description_en, locale)

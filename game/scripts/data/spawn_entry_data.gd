class_name SpawnEntryData
extends DataPart
## One weighted placement of an item, item tag, creature or NPC, with respawn and party and
## Experiencia scaling. Embedded in pois (loot, vaults), chains (ambient resources), set_pieces
## and weather loot; CREATURE and NPC only in SetPieceData.spawns, and (las-nasas) ITEM and CREATURE in
## NpcSpawnRuleData.lays, where a CREATURE row's `within_tiles` counts from the items laid before it.
## Sources: ISLANDS, GAME_DESIGN 10.

enum Kind {
	ITEM,
	ITEM_TAG,
	CREATURE,
	NPC,
}

## ITEM, ITEM_TAG (a random item with item_tag), CREATURE or NPC (the last two in set pieces only).
@export var kind: Kind = Kind.ITEM
## Item, creature or NPC id, by kind.
@export var ref_id: StringName = &""
## Tag for ITEM_TAG; the item is picked by ItemData.spawn_weight.
@export var item_tag: DataEnums.ItemTag = DataEnums.ItemTag.FOOD
## Min/max count (x = min, y = max).
@export var count: Vector2i = Vector2i(1, 1)
## Chance the entry spawns, 0..1.
@export_range(0.0, 1.0) var chance: float = 1.0
## Infinite harvest; the rate is a rule plus the Pescador modifier.
@export var unlimited: bool = false

@export_group("Placement")
## Units in each pick-up the island generator lays; `count` stays the total units.
@export var per_cell: int = 1
## Terrain of a pick-up's cell; empty means any walkable land.
@export var on_terrain: Array[DataEnums.Terrain] = []
## The cell needs a 4-neighbour of one of these; empty means no such need.
@export var beside_terrain: Array[DataEnums.Terrain] = []
## la-otra-mitad, a generated island only: the cells lie on the beach that the hurricane's wind blows onto, where the
## painter gives one (the storm key); on any other island such a row fits nowhere.
@export var windward: bool = false
## Tiles from the POI's anchor (0 is the anchor itself); ignored for ambient entries.
@export var within_tiles: int = 0
## el-casco-por-dentro, a generated island's POI loot only: the room of the chain's hull (HullPlanData)
## the row's cells lie in, whatever their ground; `within_tiles` and the terrain are then not read. A
## room the island does not have fits nowhere.
@export var room: StringName = &""
## Least distance in tiles from the entry's other cells.
@export var apart_tiles: int = 0
## islas-grandes, ambient entries on a generated island only: the least walk from the first landing
## cell, as a share of the walk to the island's farthest land (0 means anywhere), so a long island's far
## arms hold something to walk to. Such an entry lays as many as fit (at least one) rather than failing
## the island.
@export_range(0.0, 1.0) var far_share: float = 0.0
## The pick-ups' set; empty means the POI id (required for ambient entries).
@export var group: StringName = &""
## las-plumas, a generated island's POI loot only: laid after every other pick-up and starter of the
## island (the chain's ambient rows included), with the pick-ups' dice, round the POI's anchor and on
## cells no other pick-up holds; as many units as fit, none at worst, and never a failed attempt. So a
## row marked this way moves no POI, starter, pick-up or route an island already had. Ignored
## elsewhere (a paraje's loot, a hand-drawn island's pick-ups).
@export var laid_last: bool = false
## la-nevera, with `laid_last` only: the row rolls from dice of its own (the island's pick-up seed,
## its POI and its place among that POI's rows) and goes down after every row laid last on the shared
## dice, so adding it moves nothing at all, not even another row laid last (the hideout's stash).
@export var own_dice: bool = false
## con-que-cumplir, an ITEM row of NpcSpawnRuleData.lays only: `count` is what the favour takes, and only
## what is short of it is laid: nothing when somebody can pay the favour already, else `count` less what the
## party holds and what lies on the island (FavourLays.short_of).
@export var only_short: bool = false

@export_group("Conditions")
## Whether or when it spawns (TIDE_IS low, CHAIN_IS storm_resort).
@export var conditions: Array[ConditionData] = []
## Needed to collect it (fish: HAS_CAPABILITY SPEAR_FISH).
@export var harvest_conditions: Array[ConditionData] = []

@export_group("Respawn")
## When it refills.
@export var respawn: DataEnums.RespawnTrigger = DataEnums.RespawnTrigger.NEVER
## Extra units on respawn (driftwood +4 after a squall).
@export var respawn_bonus: int = 0
## Multiplier on respawn; the only home of the wreck field's x3 (WeatherData has no copy).
@export var respawn_multiplier: float = 1.0

@export_group("Scaling")
## Count factor per extra player: 0.8 for resources, 1.0 for unique items.
@export var party_scaling_per_extra_player: float = 1.0
## Extra units per Experiencia level (driftwood and coco: 1).
@export var experiencia_bonus_per_level: int = 0


## ref_id points at items, creatures or npcs depending on kind; ITEM_TAG has no id.
func get_reference_fields() -> Dictionary[StringName, StringName]:
	var folder: StringName = &""
	match kind:
		Kind.ITEM:
			folder = &"items"
		Kind.CREATURE:
			folder = &"creatures"
		Kind.NPC:
			folder = &"npcs"
	if folder.is_empty():
		return {}
	return {&"ref_id": folder}

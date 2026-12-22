class_name NpcSpawnRuleData
extends DataPart
## Where, when and how likely an NPC appears, embedded in NpcData.spawn_rules. Separate from
## SpawnEntryData because it carries timing, the island range and bonus chances; it uses the
## same location filter as CreatureSpawnRuleData. See npcs-dialogue spawn rules, ISLANDS POI tables.

## When the rule rolls.
enum Timing {
	ON_GENERATE,
	PHASE_START,
	SUMMONED,
	WITH_PATROL,
}

## ON_GENERATE: island build; PHASE_START: each phase; SUMMONED: effect/route only; WITH_PATROL: aboard its patrol.
@export var timing: Timing = Timing.ON_GENERATE
## Chain families allowed; OR with chain_ids; both empty means any chain.
@export var chain_families: Array[DataEnums.ChainFamily] = []
## Chain variant ids allowed (caridad: lighthouse_caridad only).
@export var chain_ids: Array[StringName] = []
## la-caleta: handmade island ids allowed (Ramón's cove: the coast cay); with chain_ids, either one
## listing the island lets the rule hold. Both empty: any island.
@export var layout_ids: Array[StringName] = []
## papo: the rule holds only on an island that offers this route, and the NPC stands beside its
## carrier (the wreck's launch) instead of a POI; empty for any island.
@export var route_id: StringName = &""
## el-chino: the NPC stands on the nearest cell of one of these terrains (El Chino in the scrub);
## empty for any dry cell.
@export var stand_terrains: Array[DataEnums.Terrain] = []
## tania: the NPC stands beside the island's hut (the coast cay's observation post), on the free
## dry cell nearest its first cell; an island with no hut falls back to the landing.
@export var stand_by_hut: bool = false
## marisol: the NPC stands under one of the island's palms (the last in reading order), on the free
## dry cell nearest it; an island with no palm falls back to the landing.
@export var stand_by_palm: bool = false
## la-balsa-del-motor: which palm, in reading order: -1 the last, 0 the first.
@export var palm: int = -1
## cada-uno-en-su-lao: this NPC keeps at least this many tiles from everybody else who stands on the
## island: they are stood last, on the free cell nearest their place that is this far from the rest (the
## nearest one of all where the island has none). 0: beside whoever is there. The balseros' two camps, and
## the inspector by Ramón's traps.
@export_range(0, 40) var apart_tiles: int = 0
## Camp POI forced into the island when the rule succeeds; empty means any shoreline spot.
@export var poi_id: StringName = &""
## Spawn probability 0..1 (el_chino 0.45, dayana 0.45, yusnavy 0.3, tania 0.3, marisol 0.25, papo 0.5, senora 0.5, ramon 0.4, vieja 0.7).
@export_range(0.0, 1.0) var chance: float = 1.0
## First island it may spawn on, 1-based; it never spawns earlier.
@export var min_island: int = 1
## Last island it may spawn on; 0 means no limit.
@export var max_island: int = 0
## la-foto: the rule holds only on the journey's last island (Journey.is_last), inside its own
## range (Ramón waits there for his son's photo).
@export var last_island: bool = false
## yunior: a companion's rule that rolls its own chance from the run seed (the lot's draws) and
## stands it on one island of its range, or none, outside the companion lot and its count of three.
@export var own_roll: bool = false
## la-gente-del-cayo: this rule's `chance` is rolled from the run seed and the island's number
## (NpcPlacement.rolls_in), for an NPC who is no companion; off, a rule that matches always places.
@export var rolled: bool = false
## All must hold at roll time.
@export var conditions: Array[ConditionData] = []
## When these hold, bonus_chance is added.
@export var bonus_conditions: Array[ConditionData] = []
## Chance added when bonus_conditions hold. TBD.
@export var bonus_chance: float = 0.0
## Instances spawned together, as (min, max).
@export var group_size: Vector2i = Vector2i(1, 1)
## NPC and dialogue state on spawn (vieja_turtle: tangled).
@export var initial_state: StringName = &""

@export_group("Lays")
## las-nasas: the favour of this NPC (a quest id of its NpcData.quests) that `lays` serve, or
## (lo-que-si-hay) `join`, the talk it joins the party with. Empty: the rule lays nothing.
@export var lays_for: StringName = &""
## las-nasas: what the host lays around the NPC once `lays_for` is asked on an island where this rule
## stands him (and again when that island loads anew while it is open): ITEM rows as pick-ups within
## their `within_tiles` of his cell, CREATURE rows as creatures `within_tiles` from each item laid
## before them (FavourLays). Ramón's four traps on the first reef, two with a moray beside them.
@export var lays: Array[SpawnEntryData] = []


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"chain_ids": &"chains", &"layout_ids": &"islands", &"poi_id": &"pois", &"route_id": &"routes"}

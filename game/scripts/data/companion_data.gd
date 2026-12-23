class_name CompanionData
extends DataPart
## Party-member block embedded in NpcData.companion: simplified meters, movement limits, seats,
## vessel whitelist, passive modifiers, background stand-in, abilities and statuses.
## Companion-only crafts are RecipeData.npc_id. See npcs-dialogue Companions, CHARACTERS.

## Who the companion follows.
enum FollowMode {
	NEAREST_PLAYER,
	FIRST_FEEDER,
}

## Abilities that components interpret.
enum Ability {
	ROPE_THROW,
	REVEAL_ROUTES_ON_ARRIVAL,
	PREDICT_PATROL_LOOP,
	## alfredo: a player near it reads what an unknown plant is (the item card shows its notes).
	IDENTIFY_PLANTS,
}

@export_group("Meters")
## Who it follows (yunior: FIRST_FEEDER, the player who fed it first, while alive and ashore).
@export var follow_mode: FollowMode = FollowMode.NEAREST_PLAYER
## Simplified thirst and health meters; false for vieja_turtle.
@export var has_meters: bool = true
## Health cap.
@export var max_health: float = 100.0
## Thirst drain factor (Marisol x1.5, Tomas x1.3).
@export var thirst_drain_mult: float = 1.0
## Share of a normal ration: its hunger drains at the players' base rate times this (la-jama:
## Marisol 1.25, she eats for two; Tomás 0.75; Yunior 0.5).
@export var consumption_mult: float = 1.0
## papo: health lost each second while thirst is at 0.
@export var parched_health_per_s: float = 0.5
## papo: health won back each second while thirst is above 0, up to the cap.
@export var health_regen_per_s: float = 0.05
## la-jama: the hunger it has when it joins, 0 to 100 (one found starving starts low).
@export_range(0.0, 100.0) var start_hunger: float = 100.0
## la-jama: health lost each second while hunger is at 0; it heals nothing then.
@export var starved_health_per_s: float = 0.1
## la-jama: at or over this hunger it turns food down (it is full).
@export_range(0.0, 100.0) var fed_full_at: float = 90.0

## dayana: the Ánimo aura (animo_auras.tres) it carries while alive and no need of its own speaks
## (company: a balsera at your side); a flask's auras come first where set. Empty carries none.
@export var aura_id: StringName = &""

## el-chino: a lit fire within this many tiles of it at night frightens it (0: no fear), and while
## frightened it carries this aura in place of its own.
@export var fire_fear_tiles: float = 0.0
@export var fire_fear_aura_id: StringName = &""

## tania: when a squad lands on its island it runs into the water (it will not be captured) until
## a player talks it back, and loses this much health each second it is in the water (the sharks).
@export var flees_squads: bool = false
@export var water_health_per_s: float = 0.0

## marisol: what every living player's morale changes by when the party leaves it behind (0: none).
@export var left_behind_morale: float = 0.0
## tomas: the status (one of `statuses`, with stays_behind) it takes on reaching the journey's last
## island, asking to stay there; empty for none.
@export var stay_status_id: StringName = &""
## tomas: morale added to every living player when a talk insists it comes (negative).
@export var insist_morale: float = 0.0
## yunior: creatures (ids) that frighten it: one of them alive within `panic_tiles` of it ashore
## costs every living player `panic_morale` (negative) and it shouts, once per creature a landing.
@export var panic_creature_ids: Array[StringName] = []
@export var panic_tiles: float = 6.0
@export var panic_morale: float = 0.0
## los-encargos: the state of its dialogue it calls out once a run on the journey's last island (as
## it lands or joins there, or as the favour setting `last_island_call_flag` is done there); empty:
## none. Yunior's missed call home (`phone_call`).
@export var last_island_call: StringName = &""
## los-encargos: the run flag the last-island call waits for (Yunior: his charger handed over,
## `yunior_el_telefono_done`); empty: none asked.
@export var last_island_call_flag: StringName = &""

@export_group("Flask")
## papo: what the flask holds when full; 0 means no flask. agua-pa-todos: Dayana and El Chino carry
## one too, so a party can water them.
@export var flask_max: float = 0.0
## What one swig takes from the flask and gives to thirst.
@export var flask_sip: float = 20.0
## A swig is taken once thirst is at or under this.
@export var flask_sip_below: float = 60.0
## Item id -> flask units one of it pours in (a cup of rain, a coconut, the rum).
@export var flask_fills: Dictionary[StringName, float] = {}
## The Ánimo aura (animo_auras.tres) it carries while the flask holds something, and while it is
## empty. An empty id leaves its own aura (aura_id) on.
@export var flask_full_aura_id: StringName = &""
@export var flask_empty_aura_id: StringName = &""

@export_group("Movement")
## Base walk speed factor (Tomas 0.5).
@export var walk_speed_mult: float = 1.0
## false for alfredo.
@export var can_run: bool = true
## false also rules out the SWIMMERS, DOLPHIN_POD and BOARD vessels.
@export var can_swim: bool = true
## Longest swim in tiles; -1 means unlimited. alfredo: a swimmers' route longer than this is refused.
@export var max_swim_tiles: int = -1
## false for marisol.
@export var can_climb: bool = true

@export_group("Daily dose")
## alfredo: an item it must take one of each dawn (his heart pills); empty for none. It carries
## `daily_item_start` when met and holds at most `daily_item_max`; a dawn with none costs
## `daily_miss_health` health.
@export var daily_item_id: StringName = &""
@export var daily_item_start: int = 0
@export var daily_item_max: int = 0
@export var daily_miss_health: float = 0.0

@export_group("Crossing")
## Route capacity used (yunior 0).
@export var seats: int = 1
## Vessels it may cross on; empty means any its movement allows.
@export var allowed_vessels: Array[DataEnums.Vessel] = []

@export_group("Skills")
## Passive skill effects while in the party and alive.
@export var modifiers: Array[ModifierData] = []
## Counts as these background ids for BACKGROUND_PRESENT (party scope) and grants their perks.
@export var acts_as_background_ids: Array[StringName] = []
## Abilities that components interpret.
@export var abilities: Array[Ability] = []
## Range in tiles for ROPE_THROW.
@export var ability_range_tiles: float = 0.0
## papo: its BUILD_SPEED and REPAIR_SPEED modifiers work on a worker within this many tiles.
@export var skill_range_tiles: float = 4.0
## yusnavy: stones thrown at a creature that is on to someone: within this many tiles of it (0:
## it throws none), one every `stone_period_s`, each doing `stone_damage` times the block's
## THROWN_DAMAGE factor.
@export var stone_range_tiles: float = 0.0
@export var stone_damage: float = 1.0
@export var stone_period_s: float = 2.5
## yusnavy: seconds between two ROPE_THROW hauls (its range is `ability_range_tiles`).
@export var rope_cooldown_s: float = 10.0

@export_group("What it gives")
## vale-la-pena: what it finds for the party: `brings_after_s` seconds after it stands on an island
## asking for nothing or a refill (CompanionNeed NONE, FLASK) it tosses one of these to the nearest player, and another each
## `brings_every_s` of a long stay, `brings_most` an island at the most. In turns, beginning at the
## island's number. Empty: it finds nothing.
@export var brings: Array[StringName] = []
@export var brings_after_s: float = 45.0
@export var brings_every_s: float = 180.0
@export_range(1, 8) var brings_most: int = 6
## How many of it (Marisol two: one from her and one from the stowaway).
@export_range(1, 5) var brings_count: int = 1
## vale-la-pena: health it gives back each second to a player awake within its skill range (the best one
## near counts); a resting player is tended by HEAL_PER_NIGHT instead.
@export var tends_health_per_s: float = 0.0
## vale-la-pena: aboard a shared deck, it plugs a leak this many seconds after it opens (0: it plugs none).
@export var plugs_leak_s: float = 0.0
## vale-la-pena: what a landing's wear on the raft is multiplied by with it aboard (1: as ever).
@export var landing_wear_factor: float = 1.0

@export_group("Statuses")
## Local status ids (from statuses) active when met.
@export var initial_status_ids: Array[StringName] = []
## Definitions of the statuses it can have.
@export var statuses: Array[CompanionStatusData] = []
## yusnavy: a crossing it swims for more than this many tiles (0: none) gives it this status (his
## arm).
@export var swim_injury_tiles: float = 0.0
@export var swim_injury_status_id: StringName = &""


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"acts_as_background_ids": &"backgrounds", &"flask_fills": &"items", &"daily_item_id": &"items", &"brings": &"items"}

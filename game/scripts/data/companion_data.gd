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
}

@export_group("Meters")
## Who it follows (Yunior: whoever feeds him first).
@export var follow_mode: FollowMode = FollowMode.NEAREST_PLAYER
## Simplified thirst and health meters; false for vieja_turtle.
@export var has_meters: bool = true
## Health cap.
@export var max_health: float = 100.0
## Thirst drain factor (Marisol x1.5, Tomas x1.3).
@export var thirst_drain_mult: float = 1.0
## Share of a normal ration (Yunior 0.5).
@export var consumption_mult: float = 1.0
## papo: health lost each second while thirst is at 0.
@export var parched_health_per_s: float = 0.5
## papo: health won back each second while thirst is above 0, up to the cap.
@export var health_regen_per_s: float = 0.05

## dayana: the Ánimo aura (animo_auras.tres) it carries while alive and no need of its own speaks
## (company: a balsera at your side); a flask's auras come first where set. Empty carries none.
@export var aura_id: StringName = &""

## el-chino: a lit fire within this many tiles of it at night frightens it (0: no fear), and while
## frightened it carries this aura in place of its own.
@export var fire_fear_tiles: float = 0.0
@export var fire_fear_aura_id: StringName = &""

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
## Longest swim in tiles; -1 means unlimited.
@export var max_swim_tiles: int = -1
## false for marisol.
@export var can_climb: bool = true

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

@export_group("Statuses")
## Local status ids (from statuses) active when met.
@export var initial_status_ids: Array[StringName] = []
## Definitions of the statuses it can have.
@export var statuses: Array[CompanionStatusData] = []


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"acts_as_background_ids": &"backgrounds", &"flask_fills": &"items"}

class_name CocoDropTuning
extends Resource
## The numbers of the coconuts the wind shakes down (cocos-al-viento), only in
## res://resources/coco_drops.tres (the script has no defaults, like DayCycleTuning). All are
## provisional until a playtest.

const PATH: String = "res://resources/coco_drops.tres"

## The weather whose gusts shake the palms: from its warning until it ends.
@export var weather_id: StringName
## What falls, and how many each drop lays.
@export var item_id: StringName
@export var item_count: int
## Seconds from the first gust to the first drop, picked between these two.
@export var first_min_s: float
@export var first_max_s: float
## Seconds between one drop and the next, picked between these two.
@export var gap_min_s: float
@export var gap_max_s: float
## The most coconuts one squall (its warning included) shakes down on an island.
@export var max_per_squall: int
## Only a palm within this many tiles of a living player drops: the wind is for someone to see.
@export var near_tiles: float
## Seconds the shadow shows under the palm before the coconut lands.
@export var warn_s: float
## Health a player standing where it lands loses, and how near (in tiles) counts as under it.
@export var knock_health: float
@export var knock_radius_tiles: float
## A knock never takes health below this: a coconut never downs anyone.
@export var knock_floor: float
## The first island (1 is where the run starts) on which a landing coconut knocks. Before it,
## standing under the shadow is free.
@export var knock_from_island: int

@export_group("Look and sound")
## The shadow's colour and its widest radius in px; it grows to that in `shadow_steps` steps.
@export var shadow_color: Color
@export var shadow_radius_px: float
@export var shadow_steps: int
## The coconut is drawn falling for the last `fall_s` of the warning, from the crown it hung in, or from
## `fall_px` up when its palm draws none.
@export var fall_s: float
@export var fall_px: float
## The cue as it lands, how far below its own level, and how near (in tiles) the viewer's player
## must be to hear it.
@export var land_sound_id: StringName
@export var land_sound_db: float
@export var hear_tiles: float

static var _standard: CocoDropTuning = null


## The shipped numbers, loaded on first ask (never a preload).
static func standard() -> CocoDropTuning:
	if _standard == null:
		_standard = load(PATH) as CocoDropTuning
	return _standard


## Whether a coconut landing on island number `journey_index` knocks who stands under it.
func knocks_on(journey_index: int) -> bool:
	return knock_health > 0.0 and journey_index >= knock_from_island


## The health a knock takes from a player at `health`: the knock, never past the floor.
func knock_for(health: float) -> float:
	return clampf(health - knock_floor, 0.0, knock_health)


## The shadow's radius in px with `left_s` of the warning to go: `shadow_steps` whole steps up to
## the widest, the first one showing at once.
func shadow_radius(left_s: float) -> float:
	var steps: int = maxi(shadow_steps, 1)
	var done: float = 1.0 - clampf(left_s / warn_s, 0.0, 1.0) if warn_s > 0.0 else 1.0
	var step: int = mini(floori(done * steps) + 1, steps)
	return shadow_radius_px * float(step) / float(steps)

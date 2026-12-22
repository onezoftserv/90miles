class_name SeaSoundTuning
extends Resource
## la-balsa-suena: the ids and numbers of what a crossing is heard doing (SeaSounds), saved as
## res://resources/sea_sounds.tres. What a vessel sounds like by itself is on its own RouteData ("Sounds"
## group). Sound only: the simulation never reads it.

const STANDARD_PATH: String = "res://resources/sea_sounds.tres"

@export_group("Leaving")
## A crossing first seen this young was just launched, and is heard leaving; an older one was joined.
@export var fresh_s: float = 1.5

@export_group("The hull")
## A hit by what struck it: anything else, floating sticks, a rock, and the big ones (a squall, a waterspout).
## A route's own `hit_sound_id` takes the place of the first three (the car's tin, the turtle's shell).
@export var hit_id: StringName = &"raft_hit"
@export var hit_sticks_id: StringName = &"hit_palos"
@export var hit_rock_id: StringName = &"hit_rock"
@export var hit_big_id: StringName = &"hit_big"
## What struck is the beat of the plan nearest in time, within this many seconds.
@export var struck_within_s: float = 0.6
## A fall in integrity beyond what its open leaks explain, and over this, is a hit.
@export var hit_over: float = 0.6
## It comes apart, it floats again, and a plank lashed on mends it.
@export var break_id: StringName = &"raft_break"
@export var refloat_id: StringName = &"raft_refloat"
@export var mend_id: StringName = &"lash_plank"

@export_group("Leaks")
## A hole opens, runs until it is plugged (a loop, louder with each one open), and is plugged.
@export var leak_open_id: StringName = &"leak_spurt"
@export var leak_run_id: StringName = &"leak_run"
@export var leak_plug_id: StringName = &"plug_pop"
## The loop's level with one leak, and what each more adds.
@export_range(0.0, 1.0, 0.01) var leak_level: float = 0.55
@export_range(0.0, 1.0, 0.01) var leak_more: float = 0.2

@export_group("Riders")
## Somebody goes into the water, climbs back, is tied down and let loose.
@export var fall_id: StringName = &"fall_in"
@export var climb_id: StringName = &"climb_aboard"
@export var tie_id: StringName = &"rope_tie"
@export var untie_id: StringName = &"rope_slack"
## A teammate's fall, climb, ropes and strokes, against this player's own.
@export var mate_db: float = -4.0
## How far to its side a stroke is heard.
@export_range(0.0, 1.0, 0.01) var paddle_pan: float = 0.35


static func standard() -> SeaSoundTuning:
	return load(STANDARD_PATH) as SeaSoundTuning


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if fresh_s <= 0.0 or struck_within_s <= 0.0 or hit_over <= 0.0:
		found.append("its times and its least hit must be above 0")
	return found

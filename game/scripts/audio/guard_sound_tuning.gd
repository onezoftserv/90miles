class_name GuardSoundTuning
extends Resource
## la-guardia-y-los-bichos: the ids and numbers of hiding from the guards and being caught (GuardSounds), saved as
## res://resources/guard_sounds.tres. Sound only: the simulation never reads it.

const STANDARD_PATH: String = "res://resources/guard_sounds.tres"

@export_group("Being seen")
## The eye over this peer's own player filling: a loop, from `eye_floor` as it opens to 1 as it is full.
@export var eye_id: StringName = &"eye_fill"
@export_range(0.0, 1.0) var eye_floor: float = 0.35

@export_group("Hiding")
## Stepping into cover while a guard is about, no oftener than every `hidden_gap_s`.
@export var hidden_id: StringName = &"hidden"
@export var hidden_gap_s: float = 6.0
## A chase that ended with nobody caught, this long after the last guard gave it up.
@export var lost_id: StringName = &"lost_them"
@export var lost_after_s: float = 1.5

@export_group("Caught")
## A soldier takes hold of somebody, and somebody is out of their hands again: anybody's, from where they are.
@export var grab_id: StringName = &"guard_grab"
@export var free_id: StringName = &"guard_free"

## Seconds after a player is first seen before a change in them is news: whoever joins a run, or goes on with one,
## learns how everybody is a moment after seeing them.
@export var settle_s: float = 2.0


static func standard() -> GuardSoundTuning:
	return load(STANDARD_PATH) as GuardSoundTuning


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if hidden_gap_s < 0.0 or lost_after_s <= 0.0 or settle_s < 0.0:
		found.append("its times must be above 0")
	return found

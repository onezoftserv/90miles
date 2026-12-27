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
## A chase that ended with nobody caught, this long after the last guard gave it up; con-otra-melodia: the cutter's at sea,
## as it loses them (RunSounds).
@export var lost_id: StringName = &"lost_them"
@export var lost_after_s: float = 1.5

@export_group("Caught")
## A soldier takes hold of somebody, and somebody is out of their hands again: anybody's, from where they are.
@export var grab_id: StringName = &"guard_grab"
@export var free_id: StringName = &"guard_free"
## a-la-pelota: the launch that brings somebody back has no gas to go on: a friend's is news to everybody, this much
## softer than one's own. The whole party's comes `launch_after_s` after they land, behind what was taken from them.
@export var launch_id: StringName = &"out_of_gas"
@export_range(-24.0, 0.0) var launch_db: float = -4.0
@export var launch_after_s: float = 1.3
## The bag of food from the station's cook, set in the listener's own hands once the launch is quiet.
@export var jabita_id: StringName = &"put_down"
@export var jabita_after_s: float = 2.2

@export_group("The patrol's news")
## recien-llegao: the lines (LureWatch, Humareda) that say nobody watches the sea, that somebody does again, and that
## they do because somebody was seen.
@export var open_lines: Array[StringName] = [&"lure_noise", &"humareda_busy"]
@export var shut_line: StringName = &"humareda_watching"
@export var spotted_line: StringName = &"lure_spotted"
## The sea open for a launch, `sea_after_s` after the alarm that sent the guard elsewhere; shut again, in place of the
## boat's all-clear, or `sea_after_s` after the shout at whoever was seen. What was not heard to open does not shut.
@export var sea_open_id: StringName = &"sea_open"
@export var sea_shut_id: StringName = &"sea_shut"
@export var sea_after_s: float = 1.2
## The boat goes on its way with a friend aboard: in place of its all-clear, once for each friend.
@export var rowed_off_id: StringName = &"rowed_off"
## Two words this close, in seconds, are about the same moment, and only one is heard: a line and the boat it is about
## reach a guest by two ways, so a line waits this long for its boat.
@export var one_moment_s: float = 0.5

## Seconds after a player is first seen before a change in them is news: whoever joins a run, or goes on with one,
## learns how everybody is a moment after seeing them.
@export var settle_s: float = 2.0

static var _standard: GuardSoundTuning = null


static func standard() -> GuardSoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as GuardSoundTuning
	return _standard


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if minf(minf(hidden_gap_s, settle_s), minf(sea_after_s, launch_after_s)) < 0.0 or lost_after_s <= 0.0 or one_moment_s <= 0.0 or jabita_after_s <= 0.0:
		found.append("its times must be above 0")
	if open_lines.is_empty() or shut_line.is_empty() or spotted_line.is_empty():
		found.append("a line about the sea is missing")
	for id: StringName in [eye_id, hidden_id, lost_id, grab_id, free_id, sea_open_id, sea_shut_id, rowed_off_id, launch_id, jabita_id]:
		if id.is_empty():
			found.append("a sound's id is missing")
	return found

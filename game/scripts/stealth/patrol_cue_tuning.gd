class_name PatrolCueTuning
extends Resource
## patrol-sounds: the numbers of the two patrol cues a player hears and sees, saved as
## res://resources/patrol_cue_tuning.tres. Drawing and sound only: nothing here is read by the
## simulation. How far a movement carries is NOT here: it is the patrol's own number
## (PatrolTriggers.movement_reach_tiles, from PatrolData).

const STANDARD_PATH: String = "res://resources/patrol_cue_tuning.tres"

@export_group("Landing warning")
## The steps of the squad's approach, as fractions of the dinghy's row to the beach (the host's
## Creature.dinghy_t, 0 at the boat and 1 on the sand), rising. One entry per step.
@export var step_fractions: PackedFloat32Array = PackedFloat32Array([0.0, 0.35, 0.65, 0.88])
## The sound bank id each step plays (a missing entry repeats the last one).
@export var step_cue_ids: Array[StringName] = []
## Each step's level, in dB on top of its cue's bank level, rising.
@export var step_db: PackedFloat32Array = PackedFloat32Array()
## Each step's pitch (1 is the file's own).
@export var step_pitch: PackedFloat32Array = PackedFloat32Array()
## A landing this many tiles to the viewer's left or right is panned as far as it goes.
@export var pan_full_tiles: float = 10.0
## How far a step is panned at most (0 centre, 1 one ear only).
@export_range(0.0, 1.0, 0.01) var pan_max: float = 0.85

@export_group("Pisadas")
## The sound bank ids of a step on land and of a stroke in the water.
@export var land_cue_id: StringName = &""
@export var water_cue_id: StringName = &""
## Tiles walked, run or crawled per step, and swum per stroke.
@export var stride_tiles: float = 0.9
@export var stroke_tiles: float = 1.2
## Seconds between ripples while the player keeps still and still gives themselves away (floating).
@export var still_ripple_s: float = 1.6
## The cue's level, in dB on top of its bank level, for a movement no patrol picks up and for one
## that carries as far as a noise the patrol answers (PatrolData.noise_alert_min_radius_tiles).
@export var quiet_db: float = -18.0
@export var loud_db: float = 0.0
## The ripple: seconds it takes to grow from the feet to the reach, its line and its colour (it
## fades to nothing as it grows).
@export var ring_s: float = 0.7
@export var ring_width_px: float = 1.0
@export var ring_color: Color = Color(1.0, 1.0, 1.0, 0.7)


func step_count() -> int:
	return step_fractions.size()


## Step `index`'s cue id, level and pitch (the last entry of a short list repeats).
func step_cue(index: int) -> StringName:
	if step_cue_ids.is_empty():
		return &""
	return step_cue_ids[clampi(index, 0, step_cue_ids.size() - 1)]


func step_level_db(index: int) -> float:
	if step_db.is_empty():
		return 0.0
	return step_db[clampi(index, 0, step_db.size() - 1)]


func step_pitch_scale(index: int) -> float:
	if step_pitch.is_empty():
		return 1.0
	return step_pitch[clampi(index, 0, step_pitch.size() - 1)]


## What is wrong with the numbers, one line each (none when they are sound).
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if step_fractions.size() < 3 or step_fractions.size() > 4:
		found.append("the landing warning has %d steps, not 3 or 4" % step_fractions.size())
	for i: int in step_fractions.size():
		if step_fractions[i] < 0.0 or step_fractions[i] >= 1.0:
			found.append("step %d's fraction is outside 0 to 1" % i)
		if i > 0 and step_fractions[i] <= step_fractions[i - 1]:
			found.append("step %d does not come after step %d" % [i, i - 1])
		if i > 0 and step_level_db(i) <= step_level_db(i - 1):
			found.append("step %d is not louder than step %d" % [i, i - 1])
	if stride_tiles <= 0.0 or stroke_tiles <= 0.0 or still_ripple_s <= 0.0 or ring_s <= 0.0:
		found.append("a stride, a stroke, the still ripple and the ring's time must be above 0")
	if quiet_db >= loud_db:
		found.append("quiet_db is not under loud_db")
	return found

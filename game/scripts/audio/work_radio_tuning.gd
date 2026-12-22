class_name WorkRadioTuning
extends Resource
## radio-de-faena: the numbers of the work radio (WorkRadio), saved as
## res://resources/work_radio_tuning.tres. Sound only: nothing here is read by the simulation, and
## no creature or patrol hears the radio.

const STANDARD_PATH: String = "res://resources/work_radio_tuning.tres"

## la-vitrola: what is on the air, loops of the sound bank: each time the radio is heard anew the next one is on,
## and one that has played once through gives way to the next. An id the bank does not list stays silent.
@export var programmes: Array[StringName] = [&"radio_faena"]
## The loop's level (0 to 1, on top of its bank level) beside the camp.
@export_range(0.0, 1.0, 0.01) var level: float = 1.0
## The day phases (DataEnums.DayPhase) in which the radio may play. Night is never one: silence at
## night means "be quiet".
@export var phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.DAWN, DataEnums.DayPhase.DAY]
## Work counts as camp work within this many tiles of a camp thing (a fire, a bench, a build site,
## a raft).
@export var camp_tiles: float = 7.0
## Seconds the radio keeps playing after the last tick of camp work.
@export var linger_s: float = 20.0
## The listener hears it in full within `near_tiles` of the camp thing the work was at, and not at
## all past `far_tiles`.
@export var near_tiles: float = 4.0
@export var far_tiles: float = 16.0
## True: the radio is also off while the music's patrol layer is heard (a boat near or in sight).
@export var patrol_quiets: bool = true


func plays_in(phase: DataEnums.DayPhase) -> bool:
	return phases.has(phase)


## The level for a listener `tiles` from the camp.
func level_at(tiles: float) -> float:
	return level * clampf(inverse_lerp(far_tiles, near_tiles, tiles), 0.0, 1.0)


## What is wrong with the numbers, one line each; empty when they are sound.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if programmes.is_empty() or programmes.has(&""):
		found.append("programmes is empty or names nothing")
	if phases.is_empty():
		found.append("the radio never plays")
	if phases.has(DataEnums.DayPhase.NIGHT):
		found.append("the radio never plays at night")
	if camp_tiles <= 0.0 or linger_s <= 0.0:
		found.append("camp_tiles and linger_s must be above 0")
	if far_tiles <= near_tiles or near_tiles < 0.0:
		found.append("far_tiles must be beyond near_tiles")
	return found

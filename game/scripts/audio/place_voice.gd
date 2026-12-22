class_name PlaceVoice
extends Resource
## cada-cayo-suena (audio "Places are heard"): the sound a place makes by itself, as data on what stands
## there (PoiData, SetPieceData, DominoTuning). A loop is heard all the while, louder the nearer; a
## one-shot is heard again and again with a random gap between. Sound only: no creature, person or
## patrol hears it.

## The sound bank's id: a loop, or a one-shot with a gap.
@export var sound_id: StringName = &""
## Seconds between two one-shots, drawn anew each time by each peer's own dice. Not read for a loop.
@export var gap_min_s: float = 4.0
@export var gap_max_s: float = 9.0
## The phases of the day it is heard in; empty means all of them.
@export var phases: Array[DataEnums.DayPhase] = []
## In dB on top of the sound's bank level and the distance.
@export_range(-24.0, 6.0, 0.5) var level_db: float = 0.0
## la-candela-y-el-ciclon: what is added to that while no wind blows (0: the wind is nothing to it). For what the
## wind plays: the casuarinas.
@export_range(-24.0, 0.0, 0.5) var calm_db: float = 0.0
## la-candela-y-el-ciclon: how far off it is heard at all, in tiles, full up to half of that (0: as far as any cue
## of the world). For what is heard only inside or right by it: the cave's drips.
@export var hear_tiles: float = 0.0
## A set piece's: it goes on once the piece is closed (a party that nobody ends).
@export var when_closed: bool = false


## Whether it is heard in `phase`.
func speaks_in(phase: DataEnums.DayPhase) -> bool:
	return phases.is_empty() or phases.has(phase)


## How much of it is left `tiles` away, 1 to 0.
func reach(tiles: float) -> float:
	if hear_tiles <= 0.0:
		return 1.0
	return clampf(2.0 * (1.0 - tiles / hear_tiles), 0.0, 1.0)


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if sound_id.is_empty():
		found.append("it names no sound")
	if gap_min_s <= 0.0 or gap_max_s < gap_min_s:
		found.append("its gap must be above 0 and rise")
	if hear_tiles < 0.0 or calm_db > 0.0:
		found.append("its reach must not be below 0, nor its calm level above it")
	return found

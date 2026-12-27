class_name HabladeraTuning
extends Resource
## la-habladera: what the players talk with and how much of a line is heard over a head
## (res://resources/habladera_tuning.tres). Each person's own instrument is on their data (NpcData,
## CreatureData: talk_sound_id and talk_pitch).

const STANDARD_PATH: String = "res://resources/habladera_tuning.tres"

static var _standard: HabladeraTuning = null

## The players' instruments and how high each plays theirs, by their place in the party.
@export var player_sound_ids: Array[StringName] = []
@export var player_pitches: PackedFloat32Array = PackedFloat32Array()
## mijo-y-mija: how much higher a woman plays the instrument of a man's seat. A man plays a woman's as much lower.
@export var other_body_pitch: float = 1.26
## One of a group of people who talk (the other balseros) plays the group's instrument this much higher or
## lower, by their place in it, so two who argue are two.
@export var mate_pitches: PackedFloat32Array = PackedFloat32Array([1.0])
## los-pasos-ajenos: how much higher a player talks while they walk as a crab.
@export var crab_pitch: float = 1.5
## The most notes of a line heard over a head: the start of it, and how it ends. The panel says it all.
@export var call_notes: int = 8
## The most people heard talking over their heads at once; a new one takes the oldest's place.
@export var most_at_once: int = 3
## How much under a person's own level a line over a player's head is: it is said more often.
@export var bubble_db: float = -2.0


## una-sola-lectura: read from disk once and kept, for it is asked for many times a second.
static func standard() -> HabladeraTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as HabladeraTuning
	return _standard


func player_sound(slot: int) -> StringName:
	return player_sound_ids[posmod(slot, player_sound_ids.size())] if not player_sound_ids.is_empty() else &""


func player_pitch(slot: int) -> float:
	return player_pitches[posmod(slot, player_pitches.size())] if not player_pitches.is_empty() else 1.0


## mijo-y-mija: how much higher or lower than their seat's own person whoever sits in `slot` sounds.
func body_pitch(slot: int, her: bool) -> float:
	if her == Pinta.is_woman("", slot):
		return 1.0
	return other_body_pitch if her else 1.0 / other_body_pitch


func mate_pitch(index: int) -> float:
	return mate_pitches[posmod(index, mate_pitches.size())] if not mate_pitches.is_empty() else 1.0

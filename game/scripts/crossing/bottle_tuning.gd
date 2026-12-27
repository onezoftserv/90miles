class_name BottleTuning
extends Resource
## botella-al-mar (crossing "Bottle with a note"; island-generation "The bottle's wreck"):
## game/resources/bottle_tuning.tres. Every number and every word of the feature lives there.

const PATH: String = "res://resources/bottle_tuning.tres"
## The bottle's id in the crossing tuning's flotsam table. It is no item: fished out, it is read.
const PIECE_ID: StringName = &"botella"
## The ids of the ways the libreta tells the find.
const FOUND_ID: String = "bottle_found_%d"

## Chance that a vessel's crossing meets a bottle, plus the step for each Journey.stage of the
## island left; a run finds at most `per_run`.
@export_range(0.0, 1.0) var chance: float = 0.15
@export var stage_chance: float = 0.03
@export var per_run: int = 1
## The item whose icon the floating bottle is drawn with (drawing only).
@export var icon_item: StringName = &"broken_bottle"
## The wreck on the next island: a heavy find (empty for none) and the things laid beside it, with
## how many of each.
@export var wreck_heavy_id: StringName = &"wreck_drum"
@export var wreck_loot: Array[StringName] = []
@export var wreck_counts: PackedInt32Array = PackedInt32Array()
## Seconds after landing before the libreta's line about the wreck shows (the island's own line
## reads first).
@export var arrival_note_s: float = 8.0
## How long the crossing's line shows.
@export var line_s: float = 3.0
## Spanish then English. The bottle's name in the grab prompt; the crossing's line when a rider
## fishes it out; the notes one of which is inside (picked by the run's seed), Spanish and English
## in step; the libreta's line for the find, in several ways (Spanish, English, and again); the libreta's
## line on the next island, with %s for the way from the landing (`ways`: north, south, east, west), and that line for
## whoever did not read the letter (la-tropa-entera).
@export var piece_name: PackedStringArray = PackedStringArray()
@export var fished: PackedStringArray = PackedStringArray()
@export var notes_es: PackedStringArray = PackedStringArray()
@export var notes_en: PackedStringArray = PackedStringArray()
@export var libreta_found: PackedStringArray = PackedStringArray()
@export var libreta_wreck: PackedStringArray = PackedStringArray()
@export var libreta_wreck_friend: PackedStringArray = PackedStringArray()
@export var ways_es: PackedStringArray = PackedStringArray()
@export var ways_en: PackedStringArray = PackedStringArray()

static var _standard: BottleTuning = null


## The game's tuning, loaded once.
static func standard() -> BottleTuning:
	if _standard == null:
		_standard = load(PATH) as BottleTuning
		if _standard == null:
			_standard = BottleTuning.new()
	return _standard


## cuentas-claras: the ways the libreta tells the find, as lines it can remember.
func found_ways() -> Array[DialogueLineData]:
	var ways: Array[DialogueLineData] = []
	for at: int in range(0, libreta_found.size() - 1, 2):
		var line := DialogueLineData.new()
		line.id = StringName(FOUND_ID % (at / 2 + 1))
		line.text_es = libreta_found[at]
		line.text_en = libreta_found[at + 1]
		ways.append(line)
	return ways


## The note inside the bottle for `seed_value`, in `locale`, as it is written (the paper says it).
func note(seed_value: int, locale: String) -> String:
	if notes_es.is_empty():
		return ""
	var index: int = posmod(seed_value, notes_es.size())
	return Habla.raw(notes_es[index], notes_en[index] if index < notes_en.size() else "", locale)

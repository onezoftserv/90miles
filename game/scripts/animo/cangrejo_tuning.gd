class_name CangrejoTuning
extends Resource
## de-cangrejo: the limits and words of the crab a dead co-op player may walk as, as data
## (res://resources/cangrejo_tuning.tres). The script has no numbers of its own.

const PATH: String = "res://resources/cangrejo_tuning.tres"

@export_group("Walk")
## Tiles a second, empty and carrying something.
@export var speed_tiles: float
@export var loaded_speed_tiles: float
## It does not walk farther than this (tiles) from the nearest living teammate ashore.
@export var walk_tiles: float
## A teammate who leaves it farther behind than this (tiles) finds it beside them.
@export var left_behind_tiles: float

@export_group("Joke")
## Seconds before the same crab may joke again.
@export var joke_every_s: float
## The living this near (tiles) laugh, for this much Ánimo, once in this many seconds however many crabs joke.
@export var laugh_tiles: float
@export var laugh_animo: float
@export var laugh_every_s: float
## What it says: the same number of lines in each language.
@export var jokes_es: PackedStringArray = PackedStringArray()
@export var jokes_en: PackedStringArray = PackedStringArray()

@export_group("View")
@export var frames: SpriteFrames
## Sound bank ids: it appears, and it snaps its claws.
@export var come_cue: StringName = &""
@export var snap_cue: StringName = &""

static var _standard: CangrejoTuning


static func standard() -> CangrejoTuning:
	if _standard == null:
		_standard = load(PATH) as CangrejoTuning
	return _standard


## The joke `index` in `locale`; empty for one that is not there.
func joke(index: int, locale: String = Habla.locale) -> String:
	var lines: PackedStringArray = jokes_en if locale.begins_with("en") else jokes_es
	return lines[index] if index >= 0 and index < lines.size() else ""

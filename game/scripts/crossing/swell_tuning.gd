class_name SwellTuning
extends Resource
## golpe-de-mar (crossing "Golpe de mar"): game/resources/swell_tuning.tres. Every number of the
## feature lives there.

const PATH: String = "res://resources/swell_tuning.tres"

## Chance of each of a crossing's possible swells, plus the step for each Journey.stage of the
## island left; at most `max_per_crossing` on one crossing.
@export_range(0.0, 1.0) var chance: float = 0.5
@export var stage_chance: float = 0.1
@export var max_per_crossing: int = 1
## The swell shows and is called this many seconds before it lands (a lookout adds the vigía's lead).
@export var lead_s: float = 6.0
## A rider must have held on for at least this long when it lands.
@export var brace_min_s: float = 0.3
## Tiles the swell shoves the vessel off its line, away from the side it came from.
@export var shove_tiles: float = 2.5
## Integrity a shared vessel loses when nobody aboard held on or was tied down, and what a board
## loses under a rider who did not hold on.
@export var hit: float = 12.0
@export var board_hit: float = 8.0
## The hold-on point's priority among the jobs in reach while a swell is coming.
@export var brace_priority: int = 4
## How long the lines show.
@export var line_s: float = 3.0
## Spanish then English: the call for a swell from the west and from the east, and what a rider
## reads once it landed: held on, or swept off.
@export var from_west: PackedStringArray = PackedStringArray()
@export var from_east: PackedStringArray = PackedStringArray()
## aguanta-ahi: what a rider who is holding on reads until it lands (letting go early is what sweeps
## people off), and what one who is tied down reads instead of the call to hold on.
@export var holding: PackedStringArray = PackedStringArray()
@export var tied: PackedStringArray = PackedStringArray()
@export var held: PackedStringArray = PackedStringArray()
@export var swept: PackedStringArray = PackedStringArray()

static var _standard: SwellTuning = null


## The game's tuning, loaded once.
static func standard() -> SwellTuning:
	if _standard == null:
		_standard = load(PATH) as SwellTuning
		if _standard == null:
			_standard = SwellTuning.new()
	return _standard

class_name FardoTuning
extends Resource
## el-fardo (crossing "The bale adrift", "Taking the bale"): game/resources/fardo_tuning.tres. Which
## set piece rolls the bale, which flotsam piece it floats as, the run flags it sets, and its words.
## How often it comes is the set piece's (`chance`, `min_island`), on the set piece's own dice.

const PATH: String = "res://resources/fardo_tuning.tres"

## The set piece whose dice say whether a crossing meets the bale (set_pieces/<id>.tres).
@export var piece_id: StringName = &""
## The bale's id in the crossing tuning's flotsam table (weight 0 there) and as an item.
@export var item_id: StringName = &""
## The run flag the host sets when a crossing's sent plan carries the bale: the run met it, and no
## later crossing does.
@export var adrift_flag: StringName = &""
## The run flag the host sets when a rider takes it: its owners come looking (their smugglers file's
## `comes_for_flag`).
@export var taken_flag: StringName = &""
## How long each line shows, in seconds.
@export var line_s: float = 3.5
## Spanish then English: every rider's line as it comes on the sea; every rider's line once taken.
@export var sight_line: PackedStringArray = PackedStringArray()
@export var taken_line: PackedStringArray = PackedStringArray()

static var _standard: FardoTuning = null


## The game's tuning, loaded once.
static func standard() -> FardoTuning:
	if _standard == null:
		_standard = load(PATH) as FardoTuning
		if _standard == null:
			_standard = FardoTuning.new()
	return _standard

class_name EstrechoTuning
extends Resource
## el-estrecho (crossing "The Strait"): game/resources/estrecho_tuning.tres. Every number and line of
## the final crossing's set piece lives there.

const PATH: String = "res://resources/estrecho_tuning.tres"

## Seconds of the last stretch put in before the reef line; it holds the cutter's last pass.
@export var extra_s: float = 30.0
## The Gulf Stream's push, tiles a second east, for a vessel with less current of its own.
@export var current_tiles_per_s: float = 1.0
## At least this many shark passes in the plan.
@export var min_shark_passes: int = 2
## A squall is added when the sky brought none, its hit near this share of the rolled plan.
@export var add_squall: bool = true
@export_range(0.0, 1.0) var squall_share: float = 0.55
## How long the opening line shows.
@export var line_s: float = 6.0
## Spanish then English: what the HUD says as the final crossing starts.
@export var opening: PackedStringArray = PackedStringArray()

static var _standard: EstrechoTuning = null


## The game's tuning, loaded once.
static func standard() -> EstrechoTuning:
	if _standard == null:
		_standard = load(PATH) as EstrechoTuning
		if _standard == null:
			_standard = EstrechoTuning.new()
	return _standard

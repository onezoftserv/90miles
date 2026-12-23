class_name WildlifeTuning
extends Resource
## creature-tells "La desbandada": the ambient wildlife and how it is laid out,
## res://resources/wildlife_tuning.tres. Drawing only; retuning it edits only that file.

const STANDARD_PATH: String = "res://resources/wildlife_tuning.tres"

static var _standard: WildlifeTuning = null

## The kinds of wildlife.
@export var kinds: Array[WildlifeKind] = []
## No two animals stand closer than this many tiles.
@export var min_gap_tiles: float = 3.0
## None stands this near (tiles) the island's landing spawn.
@export var clear_tiles: float = 3.0
## Each animal waits up to this long (seconds, its own fixed share) before it bolts, so a group
## goes off as a ripple and not as one.
@export var react_spread_s: float = 0.35
## la-tierra-viva: each leaves at the end of its hours, and comes at their start, up to this many seconds
## later, its own fixed share.
@export var hours_spread_s: float = 8.0
## CreatureData id whose `scare_radius_tiles` a crossing's warned fin scares with.
@export var fin_creature_id: StringName = &"reef_shark"


static func standard() -> WildlifeTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as WildlifeTuning
	return _standard

class_name TrailTuning
extends Resource
## Every number of el-rastro "El rastro": game/resources/trail_tuning.tres.

const PATH: String = "res://resources/trail_tuning.tres"

## Chance that an island has a trail.
@export_range(0.0, 1.0) var island_chance: float = 0.75
## The fewest (x) and most (y) track marks of a trail.
@export var marks: Vector2i = Vector2i(3, 5)
## Walked tiles between one mark and the next.
@export var step_tiles: int = 4
## Least walked distance in tiles from the landing to the first mark.
@export var min_walk_tiles: int = 6
## A player this near (tiles) the newest mark finds the next one; this near the end, what it ends in.
@export var reveal_tiles: float = 2.0
## The day phases in which the tracks show and can be followed.
@export var phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.DAWN, DataEnums.DayPhase.DAY]
## The weather that washes the trail away for good.
@export var washed_weather_id: StringName = &"squall"

@export_group("What it ends in")
## Weights of the three ends: a catch, an ambush, the island's buried cache (only where it has one).
@export var catch_weight: float = 3.0
@export var ambush_weight: float = 2.0
@export var cache_weight: float = 2.0
## The animal a catch trail ends at: it is put there when the last mark is found.
@export var catch_creature_id: StringName = &"hutia"
## What comes out of the sand at an ambush's end, how many, and for how long before they go home.
@export var ambush_creature_id: StringName = &"raid_crab"
@export var ambush_count: int = 2
@export var ambush_s: float = 15.0

static var _standard: TrailTuning = null


## The game's numbers, loaded once.
static func standard() -> TrailTuning:
	if _standard == null:
		_standard = load(PATH) as TrailTuning
		if _standard == null:
			_standard = TrailTuning.new()
	return _standard

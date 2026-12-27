class_name ManualTuning
extends Resource
## The numbers of the soaked manual (el-manual), only in res://resources/manual_tuning.tres (the
## script has no defaults). Provisional until a playtest. Loaded when asked for, never preloaded.

const STANDARD_PATH: String = "res://resources/manual_tuning.tres"

@export_group("Where")
## The islands of the journey (1-based, both ends included) one of which holds the manual; the run
## seed picks it.
@export var island_min: int
@export var island_max: int
## Pages laid on the island, and the fewest an island must have room for to hold the manual at all.
@export var pages: int
@export var pages_min: int
## Where the manual's stand may lie: steps of walking from the first landing cell.
@export var stand_min_walk: int
@export var stand_max_walk: int
## The least walking from the landing to a page, and the least tiles between two pages (and between
## a page and the stand).
@export var page_min_walk: int
@export var page_apart_tiles: int

@export_group("Hands")
## Seconds of holding to pick up a page, and to put the manual together.
@export var page_hold_s: float
@export var stand_hold_s: float

@export_group("Reward")
## What putting it together does, applied to the player who does it (TEACH_RECIPE to the party).
@export var reward: Array[EffectData]

static var _standard: ManualTuning = null


## The game's numbers.
static func standard() -> ManualTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as ManualTuning
	return _standard

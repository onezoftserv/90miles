class_name ChapuzonTuning
extends Resource
## el-chapuzon (content-data "The anchored boat's data"): the numbers of the patrol that stops, only in
## res://resources/chapuzon_tuning.tres (the script has no defaults, like ChalupaTuning). Its set piece
## (set_pieces/patrol_stops.tres) holds where it stands, how often and what the boat carries; this holds
## which piece it is, the run flags it sets, the latest hour the boat anchors, the crew's circles and
## sight, and the theft's reach and hold. Its lines are HUD text. All numbers are provisional until a
## playtest.

const PATH: String = "res://resources/chapuzon_tuning.tres"

## The set piece that anchors the boat.
@export var piece_id: StringName
## The run flag set when a boat anchors: a run that has it never anchors one again.
@export var flag: StringName
## The run flag set when the anchored boat is robbed.
@export var robbed_flag: StringName
## The boat anchors only by day, before this second of the day clock (seconds since dawn).
@export var latest_anchor_s: float
## The crew's circles round the anchor, in tiles, swimmer by swimmer (the list repeats for more).
@export var crew_radii_tiles: Array[float]
## A circle that does not lie on water tries the smaller radii of the list, then this one.
@export var fallback_radius_tiles: float
## How fast a swimmer goes round their circle, in tiles per second.
@export var crew_speed_tiles_s: float
## A swimmer sees a player within this many tiles who is not hidden.
@export var crew_sight_tiles: float
## How far behind the boat's centre its stern lies (the grab point), in tiles.
@export var stern_tiles: float
## How near the stern a player must be to rob the boat, in tiles.
@export var grab_tiles: float
## How long the theft is held, in seconds.
@export var hold_s: float

static var _standard: ChapuzonTuning = null


## The game's tuning, loaded once.
static func standard() -> ChapuzonTuning:
	if _standard == null:
		_standard = load(PATH) as ChapuzonTuning
		if _standard == null:
			_standard = ChapuzonTuning.new()
	return _standard

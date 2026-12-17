class_name ChalupaTuning
extends Resource
## la-chalupa (content-data "The patrol dinghy's data"): the numbers of the guard's dinghy left alone,
## only in res://resources/chalupa_tuning.tres (the script has no defaults, like HumaredaTuning). Its set
## piece (set_pieces/patrol_dinghy.tres) holds where it stands and how often; its route
## (routes/chalupa.tres) holds the crossing, the guard radius and the theft's effects; this holds which
## piece and route they are, the run flag the theft sets and how far every soldier must be from the
## dinghy for it to be left alone. Its lines are HUD text. All numbers are provisional until a playtest.

const PATH: String = "res://resources/chalupa_tuning.tres"

## The set piece that leaves the dinghy alone.
@export var piece_id: StringName
## The route the dinghy left alone is offered as.
@export var route_id: StringName
## The run flag the theft sets (the route's start effect): a run that has it never meets the piece again,
## and Rodríguez remembers it at any later capture.
@export var flag: StringName
## Every living soldier of the squad must stand more than this many tiles from the dinghy's landing cell
## for it to be left alone.
@export var alone_tiles: float

static var _standard: ChalupaTuning = null


## The game's tuning, loaded once.
static func standard() -> ChalupaTuning:
	if _standard == null:
		_standard = load(PATH) as ChalupaTuning
		if _standard == null:
			_standard = ChalupaTuning.new()
	return _standard

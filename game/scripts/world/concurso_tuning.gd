class_name ConcursoTuning
extends Resource
## el-concurso (content-data "The radio contest's data"): the radio contest's numbers, only in
## res://resources/concurso_tuning.tres (the script has no defaults, like DroneTuning). Its set piece
## (set_pieces/radio_contest.tres) holds where and how often it airs, when it may start (its clock
## trigger), how long it is on the air, and the prize (its one choice); this holds the call's hold, the
## music and the drawing. Its prompt and lines are HUD text. All numbers are provisional until a playtest.

const PATH: String = "res://resources/concurso_tuning.tres"

## The set piece it airs.
@export var piece_id: StringName
## The choice of that piece a call takes (its needs and its effects are the call's).
@export var choice_id: StringName

@export_group("The call")
## Seconds the call is held at the radio.
@export var call_hold_s: float

@export_group("Sound")
## The sound bank loop the radio plays while the show is on the air.
@export var loop_id: StringName
## Tiles from this peer's player within which the music is at full, and beyond which it is silent.
@export var hear_near_tiles: float
@export var hear_far_tiles: float

@export_group("Drawing")
## Seconds between two notes rising from the radio, how many pixels one rises and how long it shows.
@export var note_every_s: float
@export var note_rise_px: float
@export var note_life_s: float

static var _standard: ConcursoTuning = null


## The game's tuning, loaded once.
static func standard() -> ConcursoTuning:
	if _standard == null:
		_standard = load(PATH) as ConcursoTuning
		if _standard == null:
			_standard = ConcursoTuning.new()
	return _standard

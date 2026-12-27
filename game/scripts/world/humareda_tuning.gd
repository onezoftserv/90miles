class_name HumaredaTuning
extends Resource
## la-humareda (content-data "The signal fire's data"): the numbers of someone else's signal fire, only
## in res://resources/humareda_tuning.tres (the script has no defaults, like DroneTuning). Its set piece
## (set_pieces/others_fire.tres) holds where it stands and how often; this holds when in the stay it is
## lit, how long it burns, how near the open sea it stands, when it brings the patrol sooner and how far
## from it a launch goes unseen while the guard is busy with it. Its lines are HUD text. All numbers are
## provisional until a playtest.

const PATH: String = "res://resources/humareda_tuning.tres"

## The set piece it lights.
@export var piece_id: StringName
## The run flag set when it is lit: a run that has it never stands the piece again.
@export var flag: StringName

@export_group("When")
## Seconds after the island is furnished within which it is lit (x to y), on its own dice, counted only
## while a player is on the island.
@export var light_after_s: Vector2
## Seconds after the lighting at which the patrol is brought sooner, when it still burns and no boat has
## docked for it.
@export var draw_after_s: float

@export_group("The fire")
## Seconds it burns once lit.
@export var burn_s: float
## Tiles from the open sea (PatrolTriggers.distance_at) within which its cell lies: the smoke rule's
## night distance, so it draws a boat in sight at any hour.
@export var sea_tiles: float

@export_group("The window")
## While a squad is out for it, a launch more than this many tiles from it is seen by no boat.
@export var unseen_beyond_tiles: float
## Seconds after the last squad is back aboard, with none ashore again, at which the guard watches the sea.
@export var back_after_s: float

static var _standard: HumaredaTuning = null


## The game's tuning, loaded once.
static func standard() -> HumaredaTuning:
	if _standard == null:
		_standard = load(PATH) as HumaredaTuning
		if _standard == null:
			_standard = HumaredaTuning.new()
	return _standard

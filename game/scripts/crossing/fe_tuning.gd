class_name FeTuning
extends Resource
## fe-en-la-orilla (crossing "False lights"): the numbers and words of the false Florida lights on
## the last crossing, as data (res://resources/fe_tuning.tres). The script has no numbers of its own.

const PATH: String = "res://resources/fe_tuning.tres"

@export_group("When")
## The lights show between these shares of the last crossing's length (0 to 1).
@export var from_share: float
@export var until_share: float

@export_group("Who sees the false ones")
## A living player with Ánimo at or above this sees them (hope), as does one who is seeing things.
@export var hope_at: float

@export_group("Cost")
## The false lights stand this many tiles off the line the vessel sails, east or west.
@export var false_lane_tiles: float
## A vessel this many tiles off the line, on their side, is following them...
@export var off_course_tiles: float
## ...and its crossing runs at this share of its pace meanwhile (under 1: the way gets longer).
@export var off_course_pace: float
## Seconds off course before every rider gets the line that the lights are not getting closer.
@export var notice_after_s: float

@export_group("View")
## How many lights each shore shows and the pixels between them.
@export var lights: int
@export var light_gap_px: float
## The false lights change this many times a second; the true ones never do.
@export var flicker_hz: float
## The share of the false lights lit at any moment (0 to 1).
@export var flicker_lit_share: float
## The line for a vessel off course, Spanish first.
@export var notice_es: String = ""
@export var notice_en: String = ""

static var _standard: FeTuning


static func standard() -> FeTuning:
	if _standard == null:
		_standard = load(PATH) as FeTuning
	return _standard


func notice(locale: String = Habla.locale) -> String:
	return notice_en if locale.begins_with("en") and not notice_en.is_empty() else notice_es

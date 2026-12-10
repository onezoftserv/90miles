class_name StormRampTuning
extends Resource
## The numbers of the squall's build-up on screen (storm-overlay-ramp), only in
## res://resources/storm_ramp.tres (the script has no defaults, like DayCycleTuning). Drawing only:
## nothing here reaches the simulation. All are provisional until a playtest.

const PATH: String = "res://resources/storm_ramp.tres"

## The weather whose build-up is shown.
@export var weather_id: StringName
## How strong the overlay is (0 to 1) for the whole forecast.
@export var forecast_strength: float
## Through the warning the strength climbs from the first to the second in this many whole steps.
@export var warning_from: float
@export var warning_to: float
@export var warning_steps: int
## After the squall ends the strength falls from this to 0 in this many whole steps over `passing_s`.
@export var passing_from: float
@export var passing_steps: int
@export var passing_s: float

@export_group("Look")
## The grey veil over the view: its colour, and its alpha at strength 1. Not drawn while the squall
## itself falls (the weather's own tint is on then).
@export var veil_color: Color
@export var veil_alpha: float
## The light rain before and after the blow: shown from this strength up, at this alpha per strength.
@export var rain_from: float
@export var rain_alpha: float
@export var rain_fall_px_s: float
## Wind streaks: how many at strength 1, their length and speed, colour, and how long one lasts.
@export var streaks_max: int
@export var streak_px: float
@export var streak_px_s: float
@export var streak_s: float
@export var streak_color: Color

@export_group("Shelter")
## Under a roof, a tarp or a canopy everything the overlay and the rain draw is this share of
## itself, reached over `shelter_ease_s`.
@export var shelter_factor: float
@export var shelter_ease_s: float

static var _standard: StormRampTuning = null


## The shipped numbers, loaded on first ask (never a preload).
static func standard() -> StormRampTuning:
	if _standard == null:
		_standard = load(PATH) as StormRampTuning
	return _standard

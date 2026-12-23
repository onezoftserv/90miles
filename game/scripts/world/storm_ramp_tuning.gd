class_name StormRampTuning
extends Resource
## The numbers of a storm's build-up on screen (storm-overlay-ramp), one file a storm: the squall's in
## res://resources/storm_ramp.tres, the hurricane's in res://resources/hurricane_ramp.tres (the script has
## no defaults, like DayCycleTuning). Drawing only: nothing here reaches the simulation. All are
## provisional until a playtest.

const PATH: String = "res://resources/storm_ramp.tres"
const HURRICANE_PATH: String = "res://resources/hurricane_ramp.tres"

## The weather whose build-up is shown.
@export var weather_id: StringName
## How strong the overlay is (0 to 1) for the whole forecast.
@export var forecast_strength: float
## Through the warning the strength climbs from the first to the second in this many whole steps.
@export var warning_from: float
@export var warning_to: float
@export var warning_steps: int
## el-tiempo-se-ve-venir: the storm itself comes on in the last `arrive_s` seconds of the warning, in
## `arrive_steps` whole steps; what comes before is the dread. 0: the whole warning is one build-up.
@export var arrive_s: float
@export var arrive_from: float
@export var arrive_to: float
@export var arrive_steps: int
## After the storm ends the strength falls from this to 0 in this many whole steps over `passing_s`.
@export var passing_from: float
@export var passing_steps: int
@export var passing_s: float

@export_group("Look")
## The veil over the view: its colour, and its alpha at strength 1. Not drawn once the storm itself falls
## and the weather's own tint is on.
@export var veil_color: Color
@export var veil_alpha: float
## The same from the arrival on, and while the storm passes.
@export var arrive_veil_color: Color
@export var arrive_veil_alpha: float
## Each step of the veil crosses the view as the edge of a cloud's shadow, this fast.
@export var front_px_s: float
## The light rain before and after the blow: shown from this strength up, at this alpha per strength.
@export var rain_from: float
@export var rain_alpha: float
## Wind streaks: from this strength up, how many at strength 1, the longest one's length and speed, how many
## pixels it goes left for each it drops, its colour, and how long one lasts.
@export var streaks_from: float
@export var streaks_max: int
@export var streak_px: float
@export var streak_px_s: float
@export var streak_slant: float
@export var streak_s: float
@export var streak_color: Color
## What the wind carries off the land: how many at once at strength 1, how many kinds of it (a leaf, then
## the dry sheath of a palm, then a whole frond), and how fast they fly.
@export var litter_max: int
@export var litter_kinds: int
@export var litter_px_s: float

@export_group("Wind")
## The side the storm blows to, +1 east or -1 west (the way its rain falls).
@export var wind_side: float
## The storm's wind grows over the last `wind_lead_s` seconds of the warning from the first share of it to
## the second; the blow has all of it.
@export var wind_lead_s: float
@export var wind_from: float
@export var wind_to: float
## A gust crosses the island every `gust_period_s` (a whole number of them a day) at `gust_px_s`.
@export var gust_period_s: float
@export var gust_px_s: float
## A palm's lean and its sway in the storm, and the share a full gust adds to the lean.
@export var palm_lean_rad: float
@export var palm_sway_rad: float
@export var palm_sway_period_s: float
@export var gust_lean: float
## The heavier rain inside a gust: a pale sheet of this colour (its alpha with it).
@export var gust_sheet: Color

@export_group("Far lightning")
## The view's flicker as the thunder rolls: its colour, with the brightest pulse's alpha.
@export var flicker_color: Color

@export_group("Shelter")
## Under a roof, a tarp or a canopy everything the overlay and the rain draw is this share of
## itself, reached over `shelter_ease_s`.
@export var shelter_factor: float
@export var shelter_ease_s: float

static var _standard: StormRampTuning = null
static var _by_weather: Dictionary[StringName, StormRampTuning] = {}


## The squall's shipped numbers, loaded on first ask (never a preload).
static func standard() -> StormRampTuning:
	if _standard == null:
		_standard = load(PATH) as StormRampTuning
	return _standard


## The ramp of the storm `weather_id`, or null for a weather that has none.
static func for_weather(weather_id: StringName) -> StormRampTuning:
	if _by_weather.is_empty():
		for tuning: StormRampTuning in [standard(), load(HURRICANE_PATH) as StormRampTuning]:
			if tuning != null:
				_by_weather[tuning.weather_id] = tuning
	return _by_weather.get(weather_id)

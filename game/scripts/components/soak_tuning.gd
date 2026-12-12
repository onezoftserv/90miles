class_name SoakTuning
extends Resource
## The numbers of being soaked (empapao, survival-meters "Mojao"), only in
## res://resources/soak_tuning.tres (the script has no defaults, like DayCycleTuning). All are
## provisional until a playtest. Wetness runs from 0 (dry) to `wet_max`.

const PATH: String = "res://resources/soak_tuning.tres"

## The most wetness a body holds.
@export var wet_max: float
## Wetness gained per second in the water (swimming, diving, wading).
@export var swim_per_s: float
## Wetness gained per second under rain with no roof, tarp or canopy overhead.
@export var rain_per_s: float
## Wetness lost per second out of the water and the rain, before the factors below.
@export var dry_per_s: float
## Multiplies the drying in direct sun during the midday hours.
@export var dry_noon_sun_factor: float
## Multiplies the drying in direct sun outside the midday hours.
@export var dry_sun_factor: float
## Multiplies the drying at night.
@export var dry_night_factor: float
## Wetness lost per second on top, beside a lit fire, and how near (in tiles) the fire must be.
@export var dry_fire_per_s: float
@export var fire_dry_tiles: float
## Multiplies how fast Calor rises while soaked (below 1: slower).
@export var heat_rise_factor: float
## Multiplies the time a soaked player takes to light one of `slow_recipe_ids` (above 1: slower),
## by friction or with a lighter.
@export var wet_hands_factor: float
## The recipes wet hands slow: the ones that light a fire.
@export var slow_recipe_ids: Array[StringName]

@export_group("Look")
## The drips drawn beside a soaked figure: how many, how far they fall (px) and how long one takes.
@export var drip_count: int
@export var drip_fall_px: float
@export var drip_s: float
@export var drip_color: Color

static var _standard: SoakTuning = null


## The shipped numbers, loaded on first ask (never a preload: see AnimoTuning).
static func standard() -> SoakTuning:
	if _standard == null:
		_standard = load(PATH) as SoakTuning
	return _standard


## Wetness per second for `context`: positive while getting wet, negative while drying.
func rate(context: MeterContext) -> float:
	if context.swimming or (context.in_water and not context.at_sea):
		return swim_per_s
	if context.raining and (not context.shaded or context.open_to_rain):
		return rain_per_s
	var factor: float = 1.0
	if context.phase == DataEnums.DayPhase.NIGHT:
		factor = dry_night_factor
	elif context.in_direct_sun():
		factor = dry_noon_sun_factor if context.midday else dry_sun_factor
	var drying: float = dry_per_s * factor
	if context.drying_fire:
		drying += dry_fire_per_s
	return -drying


## The time `seconds` of lighting `recipe_id` takes with hands that are `soaked`.
func lighting_time(recipe_id: StringName, seconds: float, soaked: bool) -> float:
	if soaked and wet_hands_factor > 0.0 and slow_recipe_ids.has(recipe_id):
		return seconds * wet_hands_factor
	return seconds

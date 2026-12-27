class_name HurricaneTuning
extends Resource
## el-ciclon: the hurricane's numbers that its weather data (weather/huracan.tres) does not hold, only
## in res://resources/hurricane_tuning.tres (the script has no defaults, like NorteTuning). The
## weather holds the warning, the length, the wind, the harm and the rise of the sea; this holds the
## sea's fall, what the storm does to a raft and what the local player says. All numbers are
## provisional until a playtest.

const PATH: String = "res://resources/hurricane_tuning.tres"

## The weather this tuning is for.
@export var weather_id: StringName
## Seconds into the storm at which each ring of the surge goes back down, the highest ring first:
## after the last the sea is where it was. The rise is the weather's (`water_rise_tiles` rings over
## `water_rise_s`, evenly).
@export var surge_fall_s: PackedFloat32Array

@export_group("The raft")
## What a tied raft loses when the storm comes in, and the integrity it never goes below for it.
@export var tied_damage: float
@export var tied_floor: float
## What an untied raft leaves where it stood when the storm smashes it (item id -> count).
@export var smash_leftovers: Dictionary[StringName, int]

@export_group("Telling")
## Seconds the spoken line stays over the player.
@export var line_s: float
## What the local player says when the hurricane is warned (on landing), when it comes in and when it
## passes; es and en.
@export var warned_es: String
@export var warned_en: String
## a-su-hora: how they say it with the raft tied already.
@export var warned_tied_es: String
@export var warned_tied_en: String
## cada-loco-con-su-tema: and with no raft on the beach to tie.
@export var warned_no_raft_es: String
@export var warned_no_raft_en: String
@export var started_es: String
@export var started_en: String
## dicho-como-es: what they say as it comes in when they are already under a roof or in a dry pit.
@export var covered_es: String
@export var covered_en: String
@export var passed_es: String
@export var passed_en: String
## The notice row's short line for each, for a peer with no standing player of its own.
@export var warned_hint_es: String
@export var warned_hint_en: String
@export var started_hint_es: String
@export var started_hint_en: String
@export var passed_hint_es: String
@export var passed_hint_en: String
## The weather window's word while it is warned, before the countdown (m:ss).
@export var window_es: String
@export var window_en: String
## The storm bar's name.
@export var bar_es: String
@export var bar_en: String
## The storm bar's line while the sea rises, and once it is going down.
@export var bar_rising_es: String
@export var bar_rising_en: String
@export var bar_falling_es: String
@export var bar_falling_en: String
## la-cara-del-jefe: the storm bar's picture, two cells in a row: the sea going down, and coming up.
@export var bar_face: Texture2D = null

## lo-que-hace-el-jefe: the objective row asks for the raft's tie until this many seconds are left before
## the storm comes in, and for a roof from this many on.
@export var goal_tie_until_s: float = 30.0
@export var goal_roof_from_s: float = 60.0

static var _standard: HurricaneTuning = null


## The game's tuning, loaded once.
static func standard() -> HurricaneTuning:
	if _standard == null:
		_standard = load(PATH) as HurricaneTuning
		if _standard == null:
			_standard = HurricaneTuning.new()
	return _standard


## The surge's level (how many rings of land are under water) `elapsed_s` seconds into the storm of
## `weather`: each ring rises at its even share of the weather's rise time and falls back at its
## `surge_fall_s`. 0 before the storm, outside it and for a weather that raises no sea.
func surge_level(weather: WeatherData, elapsed_s: float) -> int:
	if weather == null or weather.water_rise_tiles <= 0 or elapsed_s < 0.0:
		return 0
	var rings: int = weather.water_rise_tiles
	var level: int = 0
	for ring: int in range(1, rings + 1):
		if elapsed_s >= rises_at_s(weather, ring):
			level = ring
	for k: int in surge_fall_s.size():
		if elapsed_s >= surge_fall_s[k]:
			level = mini(level, rings - 1 - k)
	return maxi(level, 0)


## Seconds into the storm of `weather` (one that raises the sea) at which `ring` goes under.
func rises_at_s(weather: WeatherData, ring: int) -> float:
	return weather.water_rise_s * float(ring) / float(weather.water_rise_tiles)


## Whether the surge is still rising or standing at its height `elapsed_s` seconds into the storm of
## `weather`: until its first fall (`surge_fall_s`), else until its rise time. The storm bar's line.
func sea_rising(weather: WeatherData, elapsed_s: float) -> bool:
	var falls_at: float = surge_fall_s[0] if not surge_fall_s.is_empty() else (weather.water_rise_s if weather != null else 0.0)
	return elapsed_s < falls_at


## The line said for `moment` (&"warned", &"warned_tied", &"warned_no_raft", &"started", &"covered" or &"passed") in `locale`.
func line(moment: StringName, locale: String) -> String:
	match moment:
		&"warned":
			return Habla.both(warned_es, warned_en, locale)
		&"warned_tied":
			return Habla.both(warned_tied_es, warned_tied_en, locale)
		&"warned_no_raft":
			return Habla.both(warned_no_raft_es, warned_no_raft_en, locale)
		&"started":
			return Habla.both(started_es, started_en, locale)
		&"covered":
			return Habla.both(covered_es, covered_en, locale)
		&"passed":
			return Habla.both(passed_es, passed_en, locale)
	return ""


## The notice row's short line for `moment` in `locale`.
func hint(moment: StringName, locale: String) -> String:
	match moment:
		&"warned":
			return Habla.both(warned_hint_es, warned_hint_en, locale)
		&"started":
			return Habla.both(started_hint_es, started_hint_en, locale)
		&"passed":
			return Habla.both(passed_hint_es, passed_hint_en, locale)
	return ""


## The weather window's text while the storm is warned and `left_s` seconds away: "Ciclón 2:00".
func window(left_s: float, locale: String) -> String:
	var seconds: int = maxi(0, ceili(left_s - 0.0001))
	return "%s %d:%02d" % [Habla.both(window_es, window_en, locale), seconds / 60, seconds % 60]


## The storm bar's name in `locale`.
func bar_name(locale: String) -> String:
	return Habla.both(bar_es, bar_en, locale)


## The storm bar's line in `locale`: the sea rising, or going down.
func bar_line(rising: bool, locale: String) -> String:
	if rising:
		return Habla.both(bar_rising_es, bar_rising_en, locale)
	return Habla.both(bar_falling_es, bar_falling_en, locale)


class_name SquallPressureTuning
extends Resource
## The numbers and lines of the squall pressure (squall-pressure), only in
## res://resources/squall_pressure.tres (the script has no defaults, like DayCycleTuning). All are
## provisional until a playtest.

## The weather the pressure breaks into.
@export var weather_id: StringName
## Seconds at the start of a run in which the pressure does not rise.
@export var grace_s: float
## Seconds after a squall starts being counted as over (it ends, the sky is calm) in which the
## pressure does not rise.
@export var rest_s: float
## The pressure a squall breaks at is picked between these two from the run seed, per squall.
@export var goal_min: float
@export var goal_max: float
## Pressure gained per second, by islands reached (the first entry on island 1); a journey past
## the list keeps its last entry.
@export var rise_per_s: Array[float]
## The forecast shows when the squall's warning is at most this many seconds away.
@export var forecast_lead_s: float

@export_group("Forecast")
## The cue played once as the forecast starts, and how far below its own level.
@export var forecast_sound_id: StringName
@export var forecast_sound_db: float
## Seconds the spoken line stays over the player.
@export var line_s: float
## The weather window's short hint while a squall is forecast and not yet falling.
@export var hint_es: String
@export var hint_en: String
## What the local player says when they feel it coming, one picked per forecast; es and en pair
## by index.
@export var lines_es: PackedStringArray
@export var lines_en: PackedStringArray


## The rise per second with `islands_reached` islands reached (1 on the first).
func rise_for(islands_reached: int) -> float:
	if rise_per_s.is_empty():
		return 0.0
	return maxf(rise_per_s[clampi(islands_reached - 1, 0, rise_per_s.size() - 1)], 0.0)


func line_count() -> int:
	return lines_es.size()


## Line `index` (wrapped) in `locale`; English falls back to Spanish.
func line(index: int, locale: String = Habla.locale) -> String:
	if lines_es.is_empty():
		return ""
	var at: int = posmod(index, lines_es.size())
	if locale == "en" and at < lines_en.size() and not lines_en[at].is_empty():
		return lines_en[at]
	return lines_es[at]


func hint(locale: String = Habla.locale) -> String:
	return hint_en if locale == "en" and not hint_en.is_empty() else hint_es

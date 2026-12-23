class_name SleepLines
extends RefCounted
## el-sueno-que-paga (survival-meters "What a night's sleep pays is said"): the words about a rest: the
## energy it gives (el-sueno-cunde: every second of it) and the hours of a night slept, the game's (30 s
## each). Text only: RestKeeper decides who sleeps and what it gives.

const FIRE_RECIPE: StringName = &"small_fire"


## Seconds of night left at `time_of_day_s`, 0 outside the night.
static func night_left_s(time_of_day_s: float) -> float:
	return DayClock.DAY_S - time_of_day_s if time_of_day_s >= DayClock.NIGHT_START_S else 0.0


## Whole hours slept, rounded down.
static func hours_slept(slept_s: float) -> int:
	return floori(slept_s / DayClock.HOUR_S + 0.001)


## The energy `meters` would still gain in `left_s` seconds of lying down at `energy_per_s`: never past what
## the body can hold now (the starving cap).
static func gain(meters: SurvivalMeters, left_s: float, energy_per_s: float) -> float:
	return clampf(energy_per_s * left_s, 0.0, maxf(meters.energy_cap() - meters.energy, 0.0))


## After "[R] Acostarte a dormir": the energy it gives, in whole points; "" with nothing to gain.
static func offer(energy: float, text: HudText, locale: String) -> String:
	var points: int = floori(energy + 0.001)
	return " " + text.line(&"rest_sleep_pays", locale) % points if points > 0 else ""


## Over closed eyes, once the energy has nothing left to gain: rested, or held down by an empty stomach.
## "" while it still rises (the bar shows it).
static func full(meters: SurvivalMeters, text: HudText, locale: String) -> String:
	if meters.energy < meters.energy_cap():
		return ""
	return text.line(&"rest_sleep_hungry" if meters.energy_cap() < SurvivalMeters.MAX_ENERGY else &"rest_sleep_done", locale)


## What the small fire takes ("2 madera, 1 yesca"), from its recipe.
static func fire_inputs(text: HudText, locale: String) -> String:
	var recipe := GameState.content.get_entry(&"recipes", FIRE_RECIPE) as RecipeData
	if recipe == null:
		return ""
	var parts: PackedStringArray = []
	for id: StringName in recipe.inputs:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item != null:
			parts.append("%d %s" % [recipe.inputs[id], item.count_name(locale)])
	for tag: DataEnums.ItemTag in recipe.input_tags:
		parts.append("%d %s" % [recipe.input_tags[tag], text.tag_name(tag, locale).to_lower()])
	return ", ".join(parts)

class_name SleepLines
extends RefCounted
## el-sueno-que-paga (survival-meters "What a night's sleep pays is said"): the words about a night's
## sleep, from the seconds of this night already slept and the seconds of night left. Hours are the
## game's (30 s each). Text only: RestKeeper decides who sleeps and what dawn pays.

const FIRE_RECIPE: StringName = &"small_fire"


## Seconds of sleep still missing for dawn to pay the full night's energy.
static func missing_s(slept_s: float, tuning: RestTuning) -> float:
	return maxf(tuning.full_night_s - slept_s, 0.0)


## Seconds of night left at `time_of_day_s`, 0 outside the night.
static func night_left_s(time_of_day_s: float) -> float:
	return DayClock.DAY_S - time_of_day_s if time_of_day_s >= DayClock.NIGHT_START_S else 0.0


## Whole hours still to sleep, rounded up: never "0" while some is missing.
static func hours_missing(slept_s: float, tuning: RestTuning) -> int:
	return ceili(missing_s(slept_s, tuning) / DayClock.HOUR_S - 0.001)


## Whole hours slept, rounded down: never the full count while some is missing.
static func hours_slept(slept_s: float) -> int:
	return floori(slept_s / DayClock.HOUR_S + 0.001)


static func hours_needed(tuning: RestTuning) -> int:
	return ceili(tuning.full_night_s / DayClock.HOUR_S)


## After "[R] Acostarte a dormir": the sleep dawn asks for, or that the night left is too short for it;
## "" once enough is slept.
static func offer(slept_s: float, left_s: float, tuning: RestTuning, text: HudText, locale: String) -> String:
	var missing: float = missing_s(slept_s, tuning)
	if missing <= 0.0:
		return ""
	if left_s < missing:
		return " " + text.line(&"rest_sleep_short", locale)
	return " " + text.line(&"rest_sleep_pays", locale) % hours_missing(slept_s, tuning)


## Over closed eyes: how much of the paid night is slept.
static func progress(slept_s: float, left_s: float, tuning: RestTuning, text: HudText, locale: String) -> String:
	var missing: float = missing_s(slept_s, tuning)
	if missing <= 0.0:
		return text.line(&"rest_sleep_done", locale)
	if left_s < missing:
		return text.line(&"rest_sleep_late", locale)
	return text.line(&"rest_sleep_count", locale) % [hours_slept(slept_s), hours_needed(tuning)]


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

class_name SleepLines
extends RefCounted
## el-sueno-que-paga (survival-meters "What a night's sleep pays is said"): the words about a rest: the
## energy it gives (el-sueno-cunde: every second of it) and the hours of a night slept, the game's (30 s
## each). Text only: RestKeeper decides who sleeps and what it gives.

const FIRE_RECIPE: StringName = &"small_fire"
## Salud this near to all of it is whole, and hunger this near to where healing stops has stopped it.
const HURT_SLACK: float = 0.5


## Seconds of night left at `time_of_day_s`, 0 outside the night.
static func night_left_s(time_of_day_s: float) -> float:
	return DayClock.DAY_S - time_of_day_s if time_of_day_s >= DayClock.NIGHT_START_S else 0.0


## Whole hours slept, rounded down.
static func hours_slept(slept_s: float) -> int:
	return floori(slept_s / DayClock.HOUR_S + 0.001)


## After "[R] Acostarte a dormir", what it does, in whole points and as every price is written: the energy and
## the Salud it gives and, al-despertar, the Ánimo that a night alone in the dark takes
## ("(Energía +70, Salud +30, Ánimo -12 a oscuras)"). Either can be below 0 for a stomach that empties meanwhile,
## and the Salud then says so ("(Energía +10, Salud -20 de hambre)"), unless a wound takes part of it too
## (`by_hunger` false). "" with nothing to say.
static func offer(energy: float, text: HudText, locale: String, health: float = 0.0, lost_in_the_dark: float = 0.0, by_hunger: bool = true) -> String:
	var parts: PackedStringArray = []
	for gives: Array in [[DataEnums.Meter.ENERGY, energy], [DataEnums.Meter.HEALTH, health]]:
		var meter := gives[0] as DataEnums.Meter
		var points: int = floori(float(gives[1]) + 0.001)
		if points < 0 and meter == DataEnums.Meter.HEALTH and by_hunger:
			parts.append("%s %s" % [text.meter_word(meter, locale), text.line(&"woke_hungry", locale) % points])
		elif points != 0:
			parts.append(EffectLine.change(meter, points, text, locale))
	var lost: int = roundi(lost_in_the_dark + 0.001)
	if lost > 0:
		parts.append("%s %s" % [text.meter_word(DataEnums.Meter.MORALE, locale), text.line(&"woke_dark", locale) % -lost])
	return " (%s)" % ", ".join(parts) if not parts.is_empty() else ""


## lo-que-cuesta: after "not now", for a player a meal would do good: what gives energy until they may lie
## down: a stop on their feet while the body still catches its breath, and food. "" for a rested one.
static func meanwhile(meters: SurvivalMeters, text: HudText, locale: String) -> String:
	if meters.energy < meters.tuning.breather_energy_cap:
		return " " + text.line(&"rest_meanwhile_still", locale)
	# A meal fills the stomach first, so the starving cap does not hold it back.
	if meters.energy <= SurvivalMeters.MAX_ENERGY - meters.tuning.meal_energy:
		return " " + text.line(&"rest_meanwhile_eat", locale)
	return ""


## Over closed eyes, what takes from the one lying there while they could do something about it: hunger, which
## eats the Salud, or the insects, which drink what the rest gives (`bitten`). "" with neither.
static func trouble(meters: SurvivalMeters, bitten: bool, text: HudText, locale: String) -> String:
	if meters.hunger <= 0.0:
		return text.line(&"rest_sleep_starving", locale)
	return text.line(&"rest_sleep_bugs", locale) if bitten else ""


## Over closed eyes with no trouble, what the two bars there do not say: that hunger keeps the Salud from
## rising; and once the energy has nothing left to gain, that they are rested, and whether the Salud goes on
## rising. "" while there is nothing to add. `hunger_min`: what lying down heals down to; `health_mark`: which way
## the Salud goes now, so the words never say what its arrow does not.
static func full(meters: SurvivalMeters, text: HudText, locale: String, hunger_min: float, health_mark: MeterTrend.Mark) -> String:
	var rises: bool = health_mark == MeterTrend.Mark.UP
	var hurt: bool = meters.health < meters.health_max - HURT_SLACK
	if hurt and not rises and meters.hunger <= hunger_min + HURT_SLACK:
		return text.line(&"rest_sleep_no_mend", locale)
	if meters.energy < meters.energy_cap():
		return ""
	return text.line(&"rest_sleep_mending" if hurt and rises else &"rest_sleep_done", locale)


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

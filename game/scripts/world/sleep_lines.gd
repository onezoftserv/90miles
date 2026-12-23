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


## The energy `meters` would still gain in `left_s` seconds of lying down at `energy_per_s`: never past what
## the body can hold now (the starving cap).
static func gain(meters: SurvivalMeters, left_s: float, energy_per_s: float) -> float:
	return clampf(energy_per_s * left_s, 0.0, maxf(meters.energy_cap() - meters.energy, 0.0))


## The Salud that `left_s` seconds of lying down would give `meters` at `health_per_s`, as far as the stomach
## lasts (al-despertar; SurvivalMeters.heal_from_food, which stops at `hunger_min`): the day's own hunger empties
## it meanwhile too. Less what a wound on them still takes.
static func mending(meters: SurvivalMeters, left_s: float, health_per_s: float, hunger_min: float) -> float:
	if meters.health <= 0.0:
		return 0.0
	var empties_per_s: float = meters.tuning.hunger_per_s * meters.world_drain_factor + health_per_s * meters.tuning.heal_hunger_per_point
	var fed_s: float = maxf(meters.hunger - hunger_min, 0.0) / maxf(empties_per_s, 0.0001)
	return clampf(health_per_s * minf(left_s, fed_s) - meters.health_owed, 0.0, maxf(meters.health_max - meters.health, 0.0))


## al-despertar: how many seconds the Sed of `meters` lasts lying down as they are now in `context`, with
## `rest_takes_per_s` on top of what the hour itself takes: with none left nobody goes on sleeping.
static func sed_lasts_s(meters: SurvivalMeters, context: MeterContext, rest_takes_per_s: float) -> float:
	var takes_per_s: float = SurvivalRules.thirst_drain(context, meters.tuning) * meters.world_drain_factor * meters.thirst_boost_factor * meters.drain_boost(DataEnums.Meter.THIRST)
	if meters.has_status(DataEnums.Status.STUNG):
		takes_per_s *= meters.tuning.stung_thirst_factor
	return maxf(meters.thirst, 0.0) / maxf(takes_per_s + rest_takes_per_s, 0.0001)


## After "[R] Acostarte a dormir", what it does, in whole points and as every price is written: the energy and
## the Salud it gives and, al-despertar, the Ánimo that a night alone in the dark takes
## ("(Energía +70, Salud +30, Ánimo -12 a oscuras)"); "" with nothing to say.
static func offer(energy: float, text: HudText, locale: String, health: float = 0.0, lost_in_the_dark: float = 0.0) -> String:
	var parts: PackedStringArray = []
	for gives: Array in [[DataEnums.Meter.ENERGY, energy], [DataEnums.Meter.HEALTH, health]]:
		var points: int = floori(float(gives[1]) + 0.001)
		if points > 0:
			parts.append(EffectLine.change(gives[0] as DataEnums.Meter, points, text, locale))
	var lost: int = roundi(lost_in_the_dark)
	if lost > 0:
		parts.append("%s %s" % [text.meter_word(DataEnums.Meter.MORALE, locale), text.line(&"woke_dark", locale) % -lost])
	return " (%s)" % ", ".join(parts) if not parts.is_empty() else ""


## lo-que-cuesta: after "not now", for a player a meal would do good: what gives energy until they may lie
## down: a stop on their feet while the body still catches its breath, and food. "" for a rested one.
static func meanwhile(meters: SurvivalMeters, text: HudText, locale: String) -> String:
	if meters.energy < meters.tuning.breather_energy_cap:
		return " " + text.line(&"rest_meanwhile_still", locale)
	if meters.energy <= meters.energy_cap() - meters.tuning.meal_energy:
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

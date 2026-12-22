class_name DeathCause
extends RefCounted
## survival-meters "Cause ids": the ids a death can name, their Spanish labels and the cleaning of
## a cause that came over the network. Fixed ids cover what is not a creature; a creature's own
## CreatureData.id is its cause, so a new creature needs no script change. Never instantiated.

## Health lost while thirst is empty.
const THIRST: StringName = &"thirst"
## Health lost while hunger is empty (la-travesia "Hunger costs").
const HUNGER: StringName = &"hunger"
## A swimmer with no energy left in a crossing.
const DROWNING: StringName = &"drowning"
## A player removed after their disconnect countdown (coop-networking).
const REMOVED: StringName = &"removed"
## A death with no recorded cause, and a health loss from an effect that names none.
const OTHER: StringName = &"other"
## de-que-fue: a swimmer cut on a rock in a crossing ("¡Piedra al frente!").
const ROCK: StringName = &"rock"
## de-que-fue: a swimmer struck by floating wood in a crossing ("¡Palos al frente!").
const DEBRIS: StringName = &"debris"
## de-que-fue: the harm of food eaten podrido (FoodTuning.podrido_effects).
const ROTTEN: StringName = &"rotten"
## de-que-fue: a poison that takes health over time, eaten or drunk (the manzanillo).
const POISON: StringName = &"poison"
## la-piedra: a step off a cliff into the sea (survival-meters "The fall").
const FALL: StringName = &"fall"
## el-ciclon: health the hurricane took from a player out in it (survival-meters "The hurricane's harm").
const HURRICANE: StringName = &"hurricane"
## los-rayos: a lightning bolt that fell on a player out in the storm key's storm (survival-meters
## "The lightning's harm").
const LIGHTNING: StringName = &"lightning"
## letra-chica: a swimmer in the lane a waterspout came down in a crossing.
const WATERSPOUT: StringName = &"waterspout"
const FIXED: Array[StringName] = [THIRST, HUNGER, DROWNING, REMOVED, OTHER, ROCK, DEBRIS, ROTTEN, POISON, FALL, HURRICANE, LIGHTNING, WATERSPOUT]
const LABELS: Dictionary[StringName, String] = {
	THIRST: "sed",
	HUNGER: "hambre",
	DROWNING: "ahogamiento",
	REMOVED: "desconexión",
	OTHER: "causa desconocida",
	ROCK: "las piedras",
	DEBRIS: "palos en el agua",
	ROTTEN: "comida podrida",
	POISON: "veneno",
	FALL: "la caída",
	HURRICANE: "el ciclón",
	LIGHTNING: "el rayo",
	WATERSPOUT: "la tromba",
}


## The recorded cause of a dead player's meters: empty while alive, `other` if none was recorded.
static func of(meters: SurvivalMeters) -> StringName:
	if not meters.dead:
		return &""
	return meters.death_cause if not meters.death_cause.is_empty() else OTHER


## The label of `cause` in this install's language (el-ingles): a creature's name, a fixed id's label, anything else `other`'s.
static func label(cause: StringName, catalog: ContentCatalog) -> String:
	if LABELS.has(cause):
		return Habla.t(LABELS[cause])
	if catalog == null:
		return Habla.t(LABELS[OTHER])
	var creature := catalog.get_entry(&"creatures", cause) as CreatureData
	return Habla.field(creature, "name") if creature != null else Habla.t(LABELS[OTHER])


## `value` as a cause id if it is a fixed id or a creature in `catalog`, else `fallback`.
static func checked(value: Variant, catalog: ContentCatalog, fallback: StringName = OTHER) -> StringName:
	if not (value is StringName or value is String):
		return fallback
	var cause := StringName(value)
	if FIXED.has(cause):
		return cause
	if catalog != null and catalog.has_entry(&"creatures", cause):
		return cause
	return fallback

class_name PuntosTuning
extends Resource
## los-puntos: the Experiencia points and the boosts they buy (endings-progression "Experiencia
## points"), saved as game/resources/puntos_tuning.tres. A boost is an id in `boosts`; every other
## field is keyed by it, so a new boost is a data entry. What a rank does is one of: seconds on the
## downed timer and solo last stand, a thirst drain factor, or an item to start with.

## Points a run earns per island reached (the sandbar counts), and the most a profile banks.
@export var points_per_island: int = 1
@export var max_banked: int = 12
## The boosts, in the order the Recuerdos page lists them.
@export var boosts: Array[StringName] = []
## Points one rank costs.
@export var cost: Dictionary[StringName, int] = {}
## How many ranks a boost has.
@export var max_rank: Dictionary[StringName, int] = {}
## Per rank: seconds added to the downed timer and a solo last stand.
@export var downed_s: Dictionary[StringName, float] = {}
## Per rank: thirst drain is multiplied by this.
@export var thirst_factor: Dictionary[StringName, float] = {}
## Per rank: one of this item in the bag at the run's start.
@export var start_item: Dictionary[StringName, StringName] = {}
## Name and what one rank does, Spanish then English.
@export var names: Dictionary[StringName, PackedStringArray] = {}
@export var effects: Dictionary[StringName, PackedStringArray] = {}


## The name of `boost` in `locale` ("" when unknown).
func name_of(boost: StringName, locale: String = Habla.locale) -> String:
	return _pick(names.get(boost, PackedStringArray()), locale)


## What one rank of `boost` does, in `locale`.
func effect_of(boost: StringName, locale: String = Habla.locale) -> String:
	return _pick(effects.get(boost, PackedStringArray()), locale)


static func _pick(pair: PackedStringArray, locale: String) -> String:
	if pair.is_empty():
		return ""
	return pair[1] if locale.begins_with("en") and pair.size() > 1 else pair[0]


## What is wrong with this table ("" lists nothing).
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	for boost: StringName in boosts:
		if cost.get(boost, 0) <= 0 or max_rank.get(boost, 0) <= 0:
			found.append("%s has no cost or rank" % boost)
		if name_of(boost).is_empty() or effect_of(boost).is_empty() or name_of(boost, "en").is_empty():
			found.append("%s has no words" % boost)
		var does: int = int(downed_s.has(boost)) + int(thirst_factor.has(boost)) + int(start_item.has(boost))
		if does != 1:
			found.append("%s does %d things, not one" % [boost, does])
	return found

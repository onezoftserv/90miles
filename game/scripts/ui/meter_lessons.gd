class_name MeterLessons
extends RefCounted
## por-que-se-mueve (ui-shell "The rules of the meters are said"): what a player learns about their own body
## the first time it happens to them: that a fed and watered body mends by itself, which of the two it lacks
## when it does not, that catching their breath stops at a quarter, that they are out of strength, and that
## the dark is worse alone. MeterVoices asks it for its own player only, and says the line; each is due once a
## run, the two that say what is missing once an island, and being out of strength each time it happens.
## Brogue and DCSS log a line the first time a status bites; Don't Starve Together leaves all of it to the
## wiki, which is what this is here to avoid. It reads, never writes, and draws no random numbers.

const SPENT: StringName = &"energy_0"
const BREATH: StringName = &"breath_cap"
const MENDING: StringName = &"mending"
const HUNGRY: StringName = &"mend_hungry"
const THIRSTY: StringName = &"mend_thirsty"
const ALONE: StringName = &"alone_dark"
const KEYS: Array[StringName] = [SPENT, BREATH, MENDING, HUNGRY, THIRSTY, ALONE]
## Said once an island; the others but SPENT once a run.
const EACH_ISLAND: Array[StringName] = [HUNGRY, THIRSTY]
## Health this low, or lower, is worth a word about how it comes back.
const HURT_AT: float = 75.0
## A thing has to go on this long before it is spoken of.
const HOLDS_S: Dictionary[StringName, float] = {
	BREATH: 0.0,
	MENDING: 4.0,
	HUNGRY: 6.0,
	THIRSTY: 6.0,
	ALONE: 8.0,
}
## Energy at which a body that ran out has some again.
const SOME_ENERGY: float = 8.0
## Slack at the breather's cap.
const AT_CAP: float = 0.5

# How long each has held, by key; whether this rest gave breath back; whether empty legs were spoken of.
var _held_s: Dictionary[StringName, float] = {}
var _breathed: bool = false
var _spent_said: bool = false


## `delta` seconds of what `look` finds on the body; `was_said` answers whether a key was said already (on
## this island, or in this run). Returns the key due now, or "".
func due(look: MeterWhy, delta: float, was_said: Callable) -> StringName:
	var meters: SurvivalMeters = look.meters
	if meters == null or look.context == null or meters.dead:
		return &""
	var found: StringName = &""
	for key: StringName in HOLDS_S:
		if not _holds(key, look):
			_held_s.erase(key)
			continue
		_held_s[key] = float(_held_s.get(key, 0.0)) + delta
		if found == &"" and _held_s[key] >= HOLDS_S[key] and not was_said.call(key):
			found = key
	if meters.energy > SOME_ENERGY:
		_spent_said = false
	var spent: bool = meters.energy <= SurvivalMeters.EMPTY_EPSILON and not look.context.at_sea and not look.context.in_water
	return SPENT if spent and not _spent_said else found


## `key` has just been said.
func said(key: StringName) -> void:
	if key == SPENT:
		_spent_said = true
	elif key == BREATH:
		_breathed = false


func _holds(key: StringName, look: MeterWhy) -> bool:
	var meters: SurvivalMeters = look.meters
	match key:
		BREATH:
			var cap: float = minf(meters.tuning.breather_energy_cap, meters.energy_cap())
			if not look.context.still or look.context.at_sea or look.context.winded or meters.energy > cap + AT_CAP:
				# Past the cap it was a meal, not the breath.
				_breathed = false
			elif meters.energy < cap - AT_CAP * 2.0:
				_breathed = true
			return _breathed and meters.energy >= cap - AT_CAP and meters.hunger > 0.0
		MENDING:
			return meters.health > 0.0 and meters.health <= HURT_AT and look.mends()
		HUNGRY:
			return meters.health <= HURT_AT and look.mend_wants() == MeterWhy.EAT
		THIRSTY:
			return meters.health <= HURT_AT and look.mend_wants() == MeterWhy.DRINK
		ALONE:
			return look.alone_in_the_dark() and not look.context.at_sea
	return false

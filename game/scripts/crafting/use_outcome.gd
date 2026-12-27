class_name UseOutcome
extends RefCounted
## What a use would do to whoever it goes on (damage-feedback design D11, D12), worked out on scratch
## copies of their meters, never the real ones, through the same rules the host applies
## (EffectApplier.add_meter_to, SurvivalMeters.set_status): a hunger gain is a meal with its energy,
## and energy keeps the starving cap. Only meter gains at once, coolings at once (a loss of Calor:
## cooling-food) and cures are tried; any other kind
## of effect (a revive, items, routes, flags, a delay, a change over time, a loss, or a kind the host
## does not apply yet) counts as doing something.

## A meter that would move by less than this counts as unchanged: the HUD shows whole points, and
## a living player's meters drain all the time, so "full" is 99.9 as often as 100.
const MIN_CHANGE: float = 1.0
const METERS: Array[DataEnums.Meter] = [
	DataEnums.Meter.THIRST, DataEnums.Meter.HUNGER, DataEnums.Meter.HEAT,
	DataEnums.Meter.ENERGY, DataEnums.Meter.MORALE, DataEnums.Meter.HEALTH,
]


## Whether no effect of `action` would change anything for whoever it goes on (crafting-inventory
## "A use that changes nothing is refused"). A use with no effects is never judged wasted.
static func changes_nothing(action: ItemUseData, actor: PlayerBody, target: PlayerBody) -> bool:
	if action == null or action.effects.is_empty() or actor == null:
		return false
	# lo-que-dice-la-tarjeta: an effect whose limit is used up (the milordo's cheer, once a day) does nothing.
	var due: Array[EffectData] = action.effects.filter(func(effect: EffectData) -> bool: return EffectApplier.still_to_be_had(effect, actor, target))
	for effect: EffectData in due:
		if not tried(effect):
			return false
	var runs := _Runs.new()
	for effect: EffectData in due:
		for subject: PlayerBody in EffectApplier.lands_on(effect, actor, target):
			_apply(effect, runs.scratch_for(subject))
	var nothing: bool = runs.all_unchanged()
	runs.free_all()
	return nothing


## How much of each meter gain at once in `action` would land, in order: for effect i, the gain of
## its own meter and, for a meal, the energy it brings. Effects that are not gains at once get
## Vector2.ZERO. Worked out effect by effect on scratch copies, so two gains share the headroom.
## cada-loco-con-su-tema: of a gain for the players nearby (a maraca's cheer), what lands on whoever gains the most: with a
## low friend beside a player in high spirits it is not said to have no room.
static func useful_gains(action: ItemUseData, actor: PlayerBody, target: PlayerBody) -> Array[Vector2]:
	var gains: Array[Vector2] = []
	if action == null or actor == null:
		return gains
	var runs := _Runs.new()
	for effect: EffectData in action.effects:
		# A revive stands the body up first, as the host does, so the drink after it lands on 30 health.
		if effect.kind == EffectData.Kind.REVIVE and effect.delay_s <= 0.0:
			var revived: SurvivalMeters = runs.scratch_for(EffectApplier.subject_of(effect, actor, target))
			if revived != null:
				revived.revive()
			gains.append(Vector2.ZERO)
			continue
		if not tried(effect) or not EffectApplier.still_to_be_had(effect, actor, target):
			gains.append(Vector2.ZERO)
			continue
		var each: Array[Vector2] = []
		for subject: PlayerBody in EffectApplier.lands_on(effect, actor, target):
			each.append(_gain(effect, runs.scratch_for(subject)))
		gains.append(each.reduce(func(most: Vector2, one: Vector2) -> Vector2: return most.max(one)) if not each.is_empty() else Vector2.ZERO)
	runs.free_all()
	return gains


## Whether a dry run tries `effect`: a meter gain at once, a cooling at once or a cure, with no delay.
static func tried(effect: EffectData) -> bool:
	if effect == null or effect.delay_s > 0.0:
		return false
	if effect.kind == EffectData.Kind.CURE_STATUS:
		return true
	if effect.kind != EffectData.Kind.METER_ADD or effect.duration_s > 0.0:
		return false
	return effect.amount > 0.0 or cools(effect)


## Whether `effect` lowers Calor at once (cooling-food, crafting-inventory "Cooling food"): heat is
## the one meter whose loss is the good the item does, so a cooling is tried like a gain and does
## nothing for a player whose Calor is already at 0.
static func cools(effect: EffectData) -> bool:
	return effect != null and effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HEAT \
		and effect.amount < 0.0 and effect.duration_s <= 0.0 and effect.delay_s <= 0.0


# Puts `effect` on `scratch`: what its meter gained and, for a meal, the energy it brought. A cure gains nothing.
static func _gain(effect: EffectData, scratch: SurvivalMeters) -> Vector2:
	if scratch == null:
		return Vector2.ZERO
	var meter_before: float = scratch.value(effect.meter) if effect.kind == EffectData.Kind.METER_ADD else 0.0
	var energy_before: float = scratch.energy
	_apply(effect, scratch)
	if effect.kind != EffectData.Kind.METER_ADD:
		return Vector2.ZERO
	return Vector2(scratch.value(effect.meter) - meter_before, scratch.energy - energy_before if effect.meter == DataEnums.Meter.HUNGER else 0.0)


static func _apply(effect: EffectData, scratch: SurvivalMeters) -> void:
	if scratch == null:
		return
	if effect.kind == EffectData.Kind.CURE_STATUS:
		scratch.set_status(effect.status, false)
	else:
		EffectApplier.add_meter_to(effect, scratch)


# The scratch meters of each subject in one dry run, and the real ones they copy.
class _Runs:
	extends RefCounted

	var _real: Array[SurvivalMeters] = []
	var _scratch: Array[SurvivalMeters] = []

	func scratch_for(subject: PlayerBody) -> SurvivalMeters:
		if subject == null:
			return null
		var index: int = _real.find(subject.meters)
		if index >= 0:
			return _scratch[index]
		var copy := SurvivalMeters.new()
		var real: SurvivalMeters = subject.meters
		copy.tuning = real.tuning
		copy.solo = real.solo
		# The states first, so a body at 0 health is not taken down again on the copy.
		copy.downed = real.downed
		copy.last_stand = real.last_stand
		# lo-que-cuesta: what a promise took off the top and the luto's ceiling hold on the copy too, so a remedy
		# never promises, nor is spent on, what cannot land.
		copy.health_max = real.health_max
		copy.morale_ceiling = real.morale_ceiling
		copy.thirst = real.thirst
		copy.hunger = real.hunger
		copy.heat = real.heat
		copy.morale = real.morale
		copy.health = real.health
		copy.energy = real.energy
		copy.status_flags = real.status_flags
		_real.append(real)
		_scratch.append(copy)
		return copy

	func all_unchanged() -> bool:
		for i: int in _real.size():
			if _real[i].status_flags != _scratch[i].status_flags:
				return false
			for meter: DataEnums.Meter in UseOutcome.METERS:
				if absf(_real[i].value(meter) - _scratch[i].value(meter)) >= UseOutcome.MIN_CHANGE:
					return false
		return true

	func free_all() -> void:
		for copy: SurvivalMeters in _scratch:
			copy.free()
		_scratch.clear()
		_real.clear()

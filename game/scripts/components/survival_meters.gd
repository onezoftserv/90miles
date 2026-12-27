class_name SurvivalMeters
extends Node
## Per-player survival meters (survival-meters spec). Thirst, hunger, energy, morale and health
## start full and drain; heat starts at 0 and rises toward sunstroke at 100. Every value and state
## is a plain property so coop-networking can replicate it: setters only clamp and signal. The
## host changes them through the methods below, which also derive the states.

signal meter_changed(meter: DataEnums.Meter, value: float)
## Kept from player-movement; also emitted as meter_changed(ENERGY, value).
signal energy_changed(value: float)
signal sunstroke_changed(active: bool)
signal hallucinating_changed(active: bool)
## Every peer: the Ánimo tier changed (animo-tiers; an index into `animo.tiers`, 0 at rest).
signal animo_tier_changed(tier: int)
signal downed_changed(is_downed: bool)
signal last_stand_changed(active: bool)
## A free revive (the Medalla) stood the player up at 0 health: on the host, and on the player's own
## peer when the host tells it (la-caridad-te-levanto).
signal free_revive_used
## la-promesa: the player made the promise (max Salud paid), and the promise stood them up.
signal promise_made
signal promise_kept
## Every peer: the most Salud can be changed (la-promesa).
signal health_max_changed(value: float)
signal died
## A delayed effect (EffectData.delay_s) is due: the body applies it to its player.
signal effect_due(effect: EffectData)
## Every peer: a status started or ended (status_flags changed, by set_status or the sync).
signal statuses_changed(flags: int)

## One-off morale changes other systems report; the amounts are in the tuning.
enum MoraleEvent { ALLY_DIED, SQUALL, FIRE_LIT, SONG, TEXT_READ }
## la-promesa (survival-meters "La promesa"): none made, made and still owed (one self-revive
## waits), or kept (it stood the player up; the run has no other).
enum Promise { NONE, OWED, KEPT }
## The day of a limited effect that never comes back this run (`gains_taken`).
const FOR_THE_RUN: int = -1

const MAX_VALUE: float = 100.0
const MAX_ENERGY: float = MAX_VALUE
## A wound with no time of its own runs until it is cured: longer than any night.
const UNTIL_CURED_S: float = 100000.0
## A value at or below this is empty: repeated float subtraction leaves crumbs like 2e-15.
const EMPTY_EPSILON: float = 0.000001
const ALL_METERS: Array[DataEnums.Meter] = [
	DataEnums.Meter.THIRST, DataEnums.Meter.HUNGER, DataEnums.Meter.HEAT,
	DataEnums.Meter.ENERGY, DataEnums.Meter.MORALE, DataEnums.Meter.HEALTH,
]

## Rates and thresholds. The numbers live in the .tres, never in code.
@export var tuning: SurvivalTuning = preload("res://resources/survival_tuning.tres")
## animo-tiers: the Ánimo tiers and the forced visions. The numbers live in the .tres.
## Loaded in `_init` when a scene sets none: a preload here keeps scripts alive at the editor's exit.
@export var animo: AnimoTuning = null
## empapao: the numbers of being soaked. Loaded in `_init` when a scene sets none, like `animo`.
@export var soak: SoakTuning = null
## No other living player in the run (a one-player run or the last one alive): health 0 starts a
## last stand instead of downing. PlayerBody derives it on the host every tick.
@export var solo: bool = false
## Seconds added to the downed timer and to a solo last stand: Experiencia levels and the point
## boost. endings-progression sets it; the meters never compute it.
@export var downed_bonus_s: float = 0.0
## la-experiencia: thirst and hunger drain is multiplied by this (the run's Experiencia level; 1.0
## with none). endings-progression sets it; the meters never compute it.
@export var world_drain_factor: float = 1.0
## los-recuerdos: Ánimo that falls is multiplied by this (the family photo: 0.7). Recuerdos.equip
## sets it; the meters never compute it.
@export var morale_drain_factor: float = 1.0
## los-puntos: thirst drain is multiplied by this too (a boost; 1.0 with none). Puntos.apply sets it.
@export var thirst_boost_factor: float = 1.0
## Host: the player rides a crossing (MeterContext.at_sea, taken from each tick): a last stand there has
## no base, only the downed-timer bonuses (island-pressure D7).
var at_sea: bool = false
## Host: asks the owner whether the player rides a crossing right now (PlayerBody sets it), so a harm
## between ticks reads where the player is; without one, the last tick's `at_sea` says.
var at_sea_source: Callable = Callable()
## Unused free revives this run (the Medalla de la Caridad's holder gets 1). The keepsake system
## sets it; each one stands the player at revive_health once instead of going down or dying.
@export var free_revives: int = 0
## la-medalla-avisa: a free revive stood this player up this run. The host sets it; the player's own peer
## hears it with the save (`hear_free_revive`), for the notice and the keepsake's card.
var free_revive_spent: bool = false

## Seconds left before dying while downed or in a last stand.
var downed_time_left_s: float = 0.0

var thirst: float = MAX_VALUE:
	set(value):
		var clamped := _clamped(value)
		if clamped == thirst:
			return
		thirst = clamped
		meter_changed.emit(DataEnums.Meter.THIRST, thirst)

var hunger: float = MAX_VALUE:
	set(value):
		var clamped := _clamped(value)
		if clamped == hunger:
			return
		hunger = clamped
		meter_changed.emit(DataEnums.Meter.HUNGER, hunger)

## 0 is cool; sunstroke at tuning.sunstroke_at.
var heat: float = 0.0:
	set(value):
		var clamped := _clamped(value)
		if clamped == heat:
			return
		heat = clamped
		meter_changed.emit(DataEnums.Meter.HEAT, heat)

## el-sueno-cunde: all the energy lying down has given over the run: what a kept run may keep of it (RunSave).
var rested: float = 0.0
var energy: float = MAX_ENERGY:
	set(value):
		var clamped := _clamped(value)
		if clamped == energy:
			return
		energy = clamped
		meter_changed.emit(DataEnums.Meter.ENERGY, energy)
		energy_changed.emit(energy)

var morale: float = MAX_VALUE:
	set(value):
		# luto: Ánimo never rises past its ceiling (MAX_VALUE unless the player carries a death).
		var clamped := minf(_clamped(value), morale_ceiling)
		if clamped == morale:
			return
		morale = clamped
		meter_changed.emit(DataEnums.Meter.MORALE, morale)
		_retier()

## luto (survival-meters "Luto"): the most Ánimo can be. MAX_VALUE at rest; lower while the player
## carries a teammate's death, until the rite. The host sets it (AnimoPlaces) and tells every peer,
## so each HUD shows it; lowering it takes Ánimo down to it at once.
var morale_ceiling: float = MAX_VALUE:
	set(value):
		morale_ceiling = _clamped(value)
		if morale > morale_ceiling:
			morale = morale_ceiling

## Host, luto: the island number of each death this player carries (Luto reads and writes it).
var luto_marks: PackedInt32Array = PackedInt32Array()

## la-promesa (survival-meters "Maximum Salud"): the most Salud can be. It starts at the tuning's
## `max_health` and only a promise lowers it, for the rest of the run. The host sets it; it is
## synced, so every peer's Salud row shows the part given up. Lowering it takes Salud down to it.
var health_max: float = MAX_VALUE:
	set(value):
		var clamped := _clamped(value)
		if clamped == health_max:
			return
		health_max = clamped
		if health > health_max:
			health = health_max
		health_max_changed.emit(health_max)

## la-promesa: a Promise. The host sets it (make_promise, and the moment it is kept); synced, so
## every peer's HUD shows the mark.
var promise: int = Promise.NONE:
	set(value):
		if value == promise:
			return
		promise = value
		if promise == Promise.OWED:
			promise_made.emit()
		elif promise == Promise.KEPT:
			promise_kept.emit()

## Host, la-promesa: the Salud the promise stands the player up with (the promise's own data).
var promise_health: float = 0.0

var health: float = MAX_VALUE:
	set(value):
		# la-promesa: Salud never rises past its maximum.
		var clamped := minf(_clamped(value), health_max)
		if clamped == health:
			return
		health = clamped
		meter_changed.emit(DataEnums.Meter.HEALTH, health)

## Screen blur and slower movement, from heat reaching sunstroke_at until it drops below
## sunstroke_ends_below.
var sunstroke: bool = false:
	set(value):
		if value == sunstroke:
			return
		sunstroke = value
		sunstroke_changed.emit(sunstroke)

## The Ánimo tier (animo-tiers, survival-meters "Ánimo tiers"): an index into `animo.tiers`, 0 at
## rest. It follows morale with each tier's enter and leave thresholds, on every peer, from the morale
## that peer has (the host's own, a client's synced one), so nothing new is sent. The host derives
## `hallucinating` and the lowest tier's cost from its own.
var animo_tier: int = 0:
	set(value):
		if value == animo_tier:
			return
		animo_tier = value
		animo_tier_changed.emit(animo_tier)

## Host: seconds of forced visions left (the beach mushroom, too much rum, sunstroke). While it runs
## the HALLUCINATING status is on, which is what reaches the other peers.
var vision_left_s: float = 0.0

## Seeing things: the Ánimo tier says so (morale fell below hallucinate_below and is not yet back at
## the tier's leave_at) or visions are forced (the HALLUCINATING status). Synced; each client draws
## los aparecidos for its own player and a small mark over a teammate (AparecidosView).
var hallucinating: bool = false:
	set(value):
		if value == hallucinating:
			return
		hallucinating = value
		hallucinating_changed.emit(hallucinating)

## Health reached 0 in co-op: immobile and draggable until revived or the timer ends.
var downed: bool = false:
	set(value):
		if value == downed:
			return
		downed = value
		downed_changed.emit(downed)

## A solo player at 0 health with time left to save themselves: lying still, not downed.
var last_stand: bool = false:
	set(value):
		if value == last_stand:
			return
		last_stand = value
		last_stand_changed.emit(last_stand)

## Why the player died (survival-meters "Cause of death"): a DeathCause id, set by the host just
## before `dead` and empty while alive. It replicates before `dead`, so a client's `died` already
## sees it.
var death_cause: StringName = &""

## el-que-vuelve: this player has died and come back this run, so the next death is the last. Synced.
var came_back: bool = false

## Dead: for the rest of the run, or until the party's next landing if they have not come back yet
## (el-que-vuelve). Emits died.
var dead: bool = false:
	set(value):
		if value == dead:
			return
		dead = value
		if dead:
			died.emit()

## Doses toward forced visions and the seconds before they are forgotten (take_vision_dose). Host only.
var _vision_doses: int = 0
var _dose_left_s: float = 0.0

## Statuses on this player, one bit (1 << status) per DataEnums.Status (status-sync). The host
## sets them through set_status; the player's synchronizer sends the int to every peer like the
## meters, so a client reads the host's and never sets one.
var status_flags: int = 0:
	set(value):
		if status_flags == value:
			return
		status_flags = value
		statuses_changed.emit(value)

## The cause of the latest loss of health, and the cause that put a downed or last-stand player
## down (what they die of if the time runs out).
var _last_harm: StringName = &""
var _down_cause: StringName = &""
## Changes spread over time (seawater, poison), advanced by tick.
var _timed: Array[MeterOverTime] = []
## efecto-entero "Drain multipliers": per meter, the multiplier on its drain (x) and the seconds it
## has left (y). Host only; advanced by tick. Thirst and hunger read it.
var _drain_boosts: Dictionary[DataEnums.Meter, Vector2] = {}
## lo-que-dice-la-tarjeta: the drain multipliers a poison brought (the manchineel's thirst), kept apart,
## in the same shape, so a cure ends them and leaves the rest. Host only.
var _poison_boosts: Dictionary[DataEnums.Meter, Vector2] = {}
## Effects waiting out their delay, and the seconds each has left (parallel arrays), advanced by tick.
var _delayed_effects: Array[EffectData] = []
var _delayed_left_s: Array[float] = []
## Seconds left of each timed status that is on (bleeding-and-sabila D1), keyed by DataEnums.Status.
## Host only: a status set by the sync has none here; the bleeding's time reaches every peer as
## `bleeding_left_s` (hud-clarity).
var _status_left_s: Dictionary[int, float] = {}
## cae-mal: the health each draining status (poison, a burn on the skin) takes a second while it is
## on, keyed by DataEnums.Status. Host only; set by `start_draining_status`, dropped when it ends.
var _status_drain_per_s: Dictionary[int, float] = {}
## quemao D5: seconds each drain of `_status_drain_per_s` still runs, keyed like it. A drain lasts
## only the seconds its own source gave it, even while its status goes on longer (a guao touch on a
## sun burn drains its 10 health over its own 20 s). Host only.
var _status_drain_left_s: Dictionary[int, float] = {}
## Seconds of bleeding left, 0 while not bleeding (hud-clarity, survival-meters "Bleeding time on every
## peer"). The host writes it with the status's time; it is synced, so every peer's "Sangrando" bar
## drains with the host's.
var bleeding_left_s: float = 0.0
## quemao (survival-meters "A burn's time on every peer"): seconds of the burn (SUNBURN) left, 0 while
## not burnt. The host writes it with the status's time; it is synced, so every peer's "Quemao" bar
## empties with the host's.
var burn_left_s: float = 0.0
## cuenta-regresiva (survival-meters "Sting and poison time on every peer"): seconds of the man o' war's sting
## (STUNG) left, 0 while not stung. The host writes it with the status's time; it is synced, so every
## peer's "Picao" bar empties with the host's over `tuning.stung_s`.
var stung_left_s: float = 0.0
## cuenta-regresiva: seconds of poison (POISON) left, 0 while not poisoned or poisoned until cured. Synced.
var poison_left_s: float = 0.0
## aviso-a-tiempo (survival-meters "The health still to be lost"): the whole points of health that
## what is on this body now will still take (bleeding, bad food, a burn, a loss spread over time) if
## nothing changes. The host writes it each tick; it is synced, so every peer's Salud bar shows it.
var health_owed: float = 0.0
## cuenta-regresiva: the poison's time when it last started (a new dose sets it to the time left after the
## dose), the "Envenenao" bar's full length; 0 while not poisoned. Poison has no tuned time, so the
## bar needs it. Synced.
var poison_span_s: float = 0.0
## lo-que-dice-la-tarjeta (crafting-inventory "An effect's limit"): the limited effects this player has
## already had, in pairs: the effect's number (EffectApplier.number_of) and the day it landed, or
## FOR_THE_RUN for one that comes once a run. The host writes it as it grants a claim; synced, so a
## client's line and card promise only what the host will still give.
var gains_taken: PackedInt32Array = PackedInt32Array()
## empapao (survival-meters "Mojao"): how wet the player is, 0 (dry) to `soak.wet_max`. The host
## raises it in the water and under open rain and lowers it as the player dries; while it is above
## 0 the SOAKED status is on. Synced, so every peer's "Mojao" bar drains with the host's.
var wetness: float = 0.0


## Host: visions for `seconds` at any Ánimo (animo-tiers "Forced visions"); with no time given,
## `animo.forced_vision_s`. A longer time already running is kept. Nothing happens once dead.
func _init() -> void:
	if animo == null:
		animo = load(AnimoTuning.PATH) as AnimoTuning
	# empapao: the numbers of being soaked.
	if soak == null:
		soak = SoakTuning.standard()
	# la-promesa: the run's maximum Salud is data; a tuning built by hand (0) keeps the full bar.
	if tuning != null and tuning.max_health > 0.0:
		health_max = tuning.max_health
		health = health_max


## Host, la-promesa: the player gives up `cost` of their maximum Salud for one time of getting up
## alone with `rise_health`, later in the run. False, changing nothing, for a player who is dead or
## down, who already made a promise this run, or whose maximum would fall under `floor_max`.
func make_promise(cost: float, rise_health: float, floor_max: float = 0.0) -> bool:
	if not can_promise(cost, floor_max) or rise_health <= 0.0:
		return false
	promise_health = rise_health
	health_max -= cost
	promise = Promise.OWED
	return true


## Whether the promise can be made now (every peer reads it for the prompt; the host decides).
func can_promise(cost: float, floor_max: float = 0.0) -> bool:
	if dead or downed or last_stand or promise != Promise.NONE or cost <= 0.0:
		return false
	return health_max - cost >= maxf(floor_max, EMPTY_EPSILON)


func force_vision(seconds: float = -1.0) -> void:
	if dead:
		return
	var lasts: float = seconds if seconds > 0.0 else animo.forced_vision_s
	if lasts <= 0.0:
		return
	vision_left_s = maxf(vision_left_s, lasts)
	set_status(DataEnums.Status.HALLUCINATING, true)
	hallucinating = true


## Host: one dose of something that brings visions once `doses_needed` of them are taken within
## `animo.dose_window_s` of each other (the mushroom needs 1, rum 2 swigs). Returns whether the
## visions started.
func take_vision_dose(doses_needed: int, seconds: float = -1.0) -> bool:
	if dead:
		return false
	_vision_doses += 1
	_dose_left_s = animo.dose_window_s
	if _vision_doses < maxi(doses_needed, 1):
		return false
	_vision_doses = 0
	_dose_left_s = 0.0
	force_vision(seconds)
	return true


## The data of the tier the player is in, or null when the tuning has none.
func animo_tier_data() -> AnimoTier:
	return animo.tier(animo_tier) if animo != null else null


## One host step: timed changes, then drains and restores from `context`, then the states.
func tick(delta: float, context: MeterContext) -> void:
	if dead or delta < 0.0:
		return
	at_sea = context.at_sea
	if downed or last_stand:
		downed_time_left_s = maxf(downed_time_left_s - delta, 0.0)
		if downed_time_left_s <= EMPTY_EPSILON:
			# la-promesa: nobody came in time; a promise still owed stands the player up, once.
			if not _keep_promise():
				_die(_down_cause)
				return
	_advance_timed(delta)
	_advance_delayed(delta)
	# la-cama D3: a player cared for in a bed keeps their thirst and hunger.
	if not context.cared_for:
		var stung: float = tuning.stung_thirst_factor if has_status(DataEnums.Status.STUNG) else 1.0
		thirst -= SurvivalRules.thirst_drain(context, tuning) * stung * world_drain_factor * thirst_boost_factor * drain_boost(DataEnums.Meter.THIRST) * delta
		hunger -= SurvivalRules.hunger_drain(context, tuning) * world_drain_factor * drain_boost(DataEnums.Meter.HUNGER) * delta
	_advance_drain_boosts(delta)
	_soak(delta, context)
	heat = _burnt_heat(_soaked_heat(SurvivalRules.next_heat(heat, context, tuning, delta)))
	var morale_per_s: float = SurvivalRules.morale_rate(context, tuning)
	if morale_per_s < 0.0:
		morale_per_s *= morale_drain_factor
	morale += morale_per_s * delta
	_breathe(delta, context)
	_sink(delta)
	_snap_empty()
	# la-travesia "Hunger costs": an empty stomach wears health slowly. Thirst, ten times faster, is
	# checked after it, so a player who is both is recorded as dying of thirst.
	if hunger <= 0.0 and tuning.starving_health_per_s > 0.0 and not context.cared_for:
		_last_harm = DeathCause.HUNGER
		health -= tuning.starving_health_per_s * delta
	if thirst <= 0.0 and not context.cared_for:
		_last_harm = DeathCause.THIRST
		health -= tuning.dry_health_per_s * delta
	# el-ciclon D7: out in the hurricane, health goes (the body's context gives no rate to one that is
	# sheltered, down, a captive or at sea). After thirst, so the storm is what a player out in it
	# with an empty flask is recorded as dying of.
	if context.storm_harm_per_s > 0.0 and not downed and not last_stand:
		_last_harm = DeathCause.HURRICANE
		health -= context.storm_harm_per_s * delta
	_bleed(delta)
	_drain_statuses(delta)
	_mend(delta, context)
	_advance_vision(delta)
	_update_states()
	_advance_statuses(delta)
	# quemao: after the count-down, so a player held in the sun keeps the whole day of burn.
	_burn_in_sun(context)


## Takes `amount` of health now and remembers `cause` (a DeathCause id) for the death it may lead
## to. Nothing happens once dead.
func harm(amount: float, cause: StringName) -> void:
	if dead or amount <= 0.0:
		return
	_last_harm = cause
	health -= amount
	_update_states()


## Adds `amount` (negative to take) to `meter` now. Energy respects the starving cap. A loss of
## health records `cause` (a DeathCause id; empty records `other`).
func add(meter: DataEnums.Meter, amount: float, cause: StringName = &"") -> void:
	if dead:
		return
	_add_raw(meter, amount, cause)
	_update_states()


## el-aire-de-todos: takes `amount` off `meter` now as wear that goes on by itself (an oficio's
## manía), not as something the player did: energy worn away neither ends a breather nor starts its
## wait again ("Catching your breath"), as energy spent does. cada-oficio-cumple: Ánimo worn away goes
## as slowly as the rest of it does for whoever carries the family's photo.
func wear(meter: DataEnums.Meter, amount: float) -> void:
	if dead or amount <= 0.0:
		return
	if meter == DataEnums.Meter.ENERGY:
		energy -= amount
	else:
		_add_raw(meter, -amount * (morale_drain_factor if meter == DataEnums.Meter.MORALE else 1.0))
	_update_states()


## efecto-entero "Drain multipliers": `meter` drains `multiplier` times as fast for `duration_s`
## seconds of ticks. A second one on the same meter keeps the stronger multiplier and the longer
## time (two manchineels are not ×4). Thirst and hunger read it; other meters keep their drains.
## lo-que-dice-la-tarjeta: one whose `cause` is poison is the poison's, so the player reads as poisoned
## while it runs and a cure ends it.
func boost_drain(meter: DataEnums.Meter, multiplier: float, duration_s: float, cause: StringName = &"") -> void:
	if dead or multiplier <= 0.0 or duration_s <= 0.0:
		return
	var boosts: Dictionary[DataEnums.Meter, Vector2] = _poison_boosts if cause == DeathCause.POISON else _drain_boosts
	var held: Vector2 = boosts.get(meter, Vector2(1.0, 0.0))
	boosts[meter] = Vector2(maxf(held.x, multiplier), maxf(held.y, duration_s))
	_poison_for(cause, duration_s)


## The multiplier on `meter`'s drain now (1 with none running): the stronger one when a poison's and
## another run together.
func drain_boost(meter: DataEnums.Meter) -> float:
	var strongest: float = 0.0
	for boosts: Dictionary[DataEnums.Meter, Vector2] in [_drain_boosts, _poison_boosts]:
		var held: Vector2 = boosts.get(meter, Vector2.ZERO)
		if held.y > 0.0:
			strongest = maxf(strongest, held.x)
	return strongest if strongest > 0.0 else 1.0


## al-despertar: every boost on `meter`'s drain that runs now: how many times as fast, and for how many seconds. Host.
func boosts_now(meter: DataEnums.Meter) -> Array[Vector2]:
	var held: Array[Vector2] = []
	for boosts: Dictionary[DataEnums.Meter, Vector2] in [_drain_boosts, _poison_boosts]:
		if boosts.has(meter):
			held.append(boosts[meter])
	return held


## al-despertar: copies of the changes that go on by themselves (sea water, a meal that feeds slowly). Host.
func courses_now() -> Array[MeterOverTime]:
	var running: Array[MeterOverTime] = []
	for change: MeterOverTime in _timed:
		if change.time_left_s > 0.0:
			running.append(MeterOverTime.new(change.meter, change.left(), change.time_left_s, change.cause))
	return running


## al-despertar: what comes at once in a while (the thirst a swig of rum leaves a minute later), each as the seconds
## left, the meter and the points. Host.
func due_now() -> Array[Vector3]:
	var coming: Array[Vector3] = []
	for index: int in _delayed_effects.size():
		var effect: EffectData = _delayed_effects[index]
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter != DataEnums.Meter.NONE:
			coming.append(Vector3(maxf(_delayed_left_s[index], 2.0 * EMPTY_EPSILON), float(effect.meter), effect.amount))
	return coming


## al-despertar: what takes Salud down to its floor and no further, each at its own pace: the bleeding and the
## draining statuses. Host.
func wounds_now() -> Array[MeterOverTime]:
	var running: Array[MeterOverTime] = []
	if has_status(DataEnums.Status.BLEEDING):
		_add_wound(running, tuning.bleeding_health_per_s, _status_left_s.get(DataEnums.Status.BLEEDING, UNTIL_CURED_S))
	for status: int in _status_drain_per_s:
		if has_status(status as DataEnums.Status):
			_add_wound(running, _status_drain_per_s[status], _status_drain_left_s.get(status, UNTIL_CURED_S))
	return running


func _add_wound(to: Array[MeterOverTime], per_s: float, left_s: float) -> void:
	if per_s > 0.0 and left_s > 0.0:
		to.append(MeterOverTime.new(DataEnums.Meter.HEALTH, -per_s * left_s, left_s))


func _advance_drain_boosts(delta: float) -> void:
	for boosts: Dictionary[DataEnums.Meter, Vector2] in [_drain_boosts, _poison_boosts]:
		for meter: DataEnums.Meter in boosts.keys():
			var held: Vector2 = boosts[meter]
			held.y -= delta
			if held.y <= 0.0:
				boosts.erase(meter)
			else:
				boosts[meter] = held


## Spreads `total` over `duration_s` seconds of ticks; instant when the duration is 0. A loss of
## health records `cause` each step, as `add` does; one to poison is a poison that a cure ends.
func add_over_time(meter: DataEnums.Meter, total: float, duration_s: float, cause: StringName = &"") -> void:
	if duration_s <= 0.0:
		add(meter, total, cause)
		return
	_timed.append(MeterOverTime.new(meter, total, duration_s, cause))
	_poison_for(cause, duration_s)


# lo-que-dice-la-tarjeta: what a poison does over time (the manchineel's loss and thirst, a lionfish's
# spines) is the POISON status while it runs: "Envenenao" on every screen, and the noni ends it.
func _poison_for(cause: StringName, seconds: float) -> void:
	if cause == DeathCause.POISON:
		start_draining_status(DataEnums.Status.POISON, seconds)


# Cured, or over: nothing the poison was doing goes on.
func _end_poison() -> void:
	_poison_boosts.clear()
	_timed.assign(_timed.filter(func(change: MeterOverTime) -> bool: return change.cause != DeathCause.POISON))


## Host: the limited effect `number` landed on `day` (FOR_THE_RUN: the run's only time). What was had on
## another day may be had again, so it is forgotten and the list stays short.
func note_gain(number: int, day: int) -> void:
	var kept := PackedInt32Array()
	for at: int in range(0, gains_taken.size() - 1, 2):
		if gains_taken[at] != number and (gains_taken[at + 1] == FOR_THE_RUN or gains_taken[at + 1] == day):
			kept.append_array([gains_taken[at], gains_taken[at + 1]])
	kept.append_array([number, day])
	gains_taken = kept


## Every peer: whether the limited effect `number` was had already, on `day` or for the whole run.
func had_gain(number: int, day: int) -> bool:
	for at: int in range(0, gains_taken.size() - 1, 2):
		if gains_taken[at] == number and (gains_taken[at + 1] == FOR_THE_RUN or gains_taken[at + 1] == day):
			return true
	return false


## Holds `effect` for `delay_s` seconds of ticks, then emits `effect_due` once. Time does not run
## while the meters do not tick (a rider waiting out of play).
func delay_effect(effect: EffectData, delay_s: float) -> void:
	_delayed_effects.append(effect)
	_delayed_left_s.append(delay_s)


## Eats food worth `hunger_amount`. Anything that restores hunger is a meal and gives energy.
func eat(hunger_amount: float) -> void:
	if dead or hunger_amount <= 0.0:
		return
	hunger += hunger_amount
	gain_energy(tuning.meal_energy)
	_update_states()


## el-respiro: seconds this player has stood still on dry land without spending energy (host).
var _still_s: float = 0.0


## el-respiro "Catching your breath": after `breather_delay_s` standing still (or floating), energy
## comes back at `breather_energy_per_s` up to `breather_energy_cap`, never past the starving cap.
## A step, a stroke, a craft or any energy spent starts the wait again; what an oficio's manía wears
## away (`wear`) does not. Not at sea on a crossing, and not for a player who is down.
func _breathe(delta: float, context: MeterContext) -> void:
	if tuning.breather_delay_s <= 0.0 or tuning.breather_energy_per_s <= 0.0:
		return
	# float-breather: hands off in the water is a float whatever the body's state is called (with any
	# energy a body in the water is in its swim state); a stroke is a move direction, so not `still`.
	if not context.still or context.at_sea or context.crafting or downed or last_stand:
		_still_s = 0.0
		return
	_still_s += delta
	var cap: float = minf(tuning.breather_energy_cap, energy_cap())
	if _still_s >= tuning.breather_delay_s and energy < cap:
		# la-orilla: a winded swimmer floating gets their breath back at their own rate.
		var rate: float = tuning.winded_energy_per_s if context.winded and tuning.winded_energy_per_s > 0.0 else tuning.breather_energy_per_s
		energy = minf(energy + rate * delta, cap)


## True while a breather is giving energy back (the HUD's hint and the tests read it).
func breathing() -> bool:
	return tuning.breather_delay_s > 0.0 and _still_s >= tuning.breather_delay_s and energy < minf(tuning.breather_energy_cap, energy_cap())


## Host, la-cama (survival-meters "A day in the family's bed"): a whole day slept in a bed restores
## everything on the body: health to its maximum; thirst, hunger and energy full; morale to its ceiling;
## heat 0, no sunstroke and no visions; dry; every status ended with its time and drain; every course
## over time, delayed effect and drain boost dropped. The maximum, the ceiling and the luto, a promise
## and the cause of a death are not touched. Nothing happens once dead or while down.
func restore_all() -> void:
	if dead or downed or last_stand:
		return
	_wash_off()
	thirst = MAX_VALUE
	hunger = MAX_VALUE
	rested += MAX_ENERGY - energy
	energy = MAX_ENERGY
	heat = 0.0
	sunstroke = false
	morale = morale_ceiling
	health = health_max
	_update_states()


# Nothing done to this body before now goes on.
func _wash_off() -> void:
	_timed.clear()
	_delayed_effects.clear()
	_delayed_left_s.clear()
	_drain_boosts.clear()
	_poison_boosts.clear()
	_status_left_s.clear()
	_status_drain_per_s.clear()
	_status_drain_left_s.clear()
	status_flags = 0
	_write_bleeding_left()
	wetness = 0.0
	vision_left_s = 0.0
	_vision_doses = 0
	_dose_left_s = 0.0


## Host, el-que-vuelve (survival-meters "Back once"): a dead player lives again, once a run, with
## `with_health` and the other meters at `with_meters`, and nothing left of what killed them. Returns
## false, changing nothing, for the living and for whoever has already come back.
func come_back(with_health: float, with_meters: float) -> bool:
	if not dead or came_back:
		return false
	_wash_off()
	luto_marks = PackedInt32Array()
	morale_ceiling = MAX_VALUE
	heat = 0.0
	sunstroke = false
	thirst = with_meters
	hunger = with_meters
	energy = with_meters
	morale = with_meters
	health = minf(with_health, health_max)
	health_owed = 0.0
	stand_again()
	_update_states()
	return true


## Every peer, el-que-vuelve: the marks of the death go. A client's copy does this as the party lands,
## ahead of the sync, so nothing on that landing takes the player for dead.
func stand_again() -> void:
	came_back = true
	downed_time_left_s = 0.0
	_last_harm = &""
	_down_cause = &""
	death_cause = &""
	downed = false
	last_stand = false
	dead = false


## rest-and-sleep "La siesta": one host step of lying at rest. `energy_per_s` comes back (never past
## the starving cap) and `thirst_per_s` goes, on top of the ordinary drain `tick` already took.
func rest(delta: float, energy_per_s: float, thirst_per_s: float) -> void:
	if dead or delta <= 0.0:
		return
	var before: float = energy
	gain_energy(energy_per_s * delta)
	rested += energy - before
	if thirst_per_s > 0.0:
		thirst -= thirst_per_s * delta
	_snap_empty()
	_update_states()


## bien-comio-y-dormio (survival-meters "Food turns into health"): `amount` health comes back for the
## hunger it costs (`heal_hunger_per_point`), on top of the ordinary drain. Nothing at full health, down or
## dead or about to be (health just at 0), or with hunger at or under `hunger_min`, so healing never empties
## a stomach.
func heal_from_food(amount: float, hunger_min: float = 0.0) -> void:
	if dead or downed or last_stand or health <= 0.0 or amount <= 0.0 or hunger <= hunger_min:
		return
	var healed: float = minf(amount, health_max - health)
	if healed <= 0.0:
		return
	hunger = maxf(hunger - healed * tuning.heal_hunger_per_point, hunger_min)
	health += healed
	_update_states()


# bien-comio-y-dormio "Well fed, a body mends": slowly, whatever the player is doing ashore, while they
# keep fed and watered and nothing on them still takes health.
func _mend(delta: float, context: MeterContext) -> void:
	if tuning.mend_health_per_s <= 0.0 or context.at_sea or context.in_water or context.cared_for or context.storm_harm_per_s > 0.0:
		return
	if hunger < tuning.mend_hunger_at or thirst < tuning.mend_thirst_at or _still_hurting():
		return
	heal_from_food(tuning.mend_health_per_s * delta)


## por-que-se-mueve: which of the two the body lacks to mend by itself: thirst or hunger, the lower of the two
## when both are under their marks, or NONE. Every peer: it reads synced values and the tuning.
func mend_lacks() -> DataEnums.Meter:
	var dry: float = tuning.mend_thirst_at - thirst
	var empty: float = tuning.mend_hunger_at - hunger
	if dry <= 0.0 and empty <= 0.0:
		return DataEnums.Meter.NONE
	return DataEnums.Meter.THIRST if dry >= empty else DataEnums.Meter.HUNGER


## por-que-se-mueve: whether something on this body still takes health. Every peer: only the host knows what
## each wound takes, and what they take together is synced (`health_owed`).
func wounded() -> bool:
	return _still_hurting() or has_status(DataEnums.Status.POISON) or health_owed > 0.0


# Whether something on this body still takes health: a wound, a poison, a burn's drain, a loss spread
# over time. True at the bleeding's floor too, where they take nothing for now.
func _still_hurting() -> bool:
	if has_status(DataEnums.Status.BLEEDING):
		return true
	for status: int in _status_drain_per_s:
		if has_status(status as DataEnums.Status) and _status_drain_left_s.get(status, INF) > 0.0:
			return true
	for change: MeterOverTime in _timed:
		if change.meter == DataEnums.Meter.HEALTH and change.rate_per_s < 0.0:
			return true
	return false


func morale_event(event: MoraleEvent) -> void:
	add(DataEnums.Meter.MORALE, _morale_amount(event))


## Stands a downed player up at revive_health (the cup's own effects are the caller's). Returns
## false, changing nothing, unless the player is downed and alive.
func revive() -> bool:
	if not (downed or last_stand) or dead:
		return false
	health = tuning.revive_health
	downed_time_left_s = 0.0
	_last_harm = &""
	_down_cause = &""
	downed = false
	last_stand = false
	_update_states()
	return true


## Multiplier on the player's own movement speed.
func speed_factor() -> float:
	return tuning.sunstroke_speed_factor if sunstroke else 1.0


## Highest energy right now: lower while hunger is empty.
func energy_cap() -> float:
	return tuning.starving_energy_cap if hunger <= 0.0 else MAX_ENERGY


## lo-que-cuesta: how much more of `meter` this body can hold now: under the starving cap, the luto's ceiling and
## what a promise took off the top.
func room_for(meter: DataEnums.Meter) -> float:
	var top: float = MAX_VALUE
	match meter:
		DataEnums.Meter.ENERGY:
			top = energy_cap()
		DataEnums.Meter.MORALE:
			top = minf(MAX_VALUE, morale_ceiling)
		DataEnums.Meter.HEALTH:
			top = health_max
	return maxf(top - value(meter), 0.0)


func has_status(status: DataEnums.Status) -> bool:
	return _is_real_status(status) and (status_flags & (1 << status)) != 0


## Host: starts or ends `status`. NONE and values outside DataEnums.Status change nothing. Starting a
## timed status (bleeding) starts its count again, even when it is already on: a new wound restarts
## the time and never adds a second drain. Ending one drops its time.
func set_status(status: DataEnums.Status, active: bool) -> void:
	if not _is_real_status(status):
		return
	var bit: int = 1 << status
	status_flags = (status_flags | bit) if active else (status_flags & ~bit)
	var duration_s: float = status_duration_s(status)
	if active and duration_s > 0.0:
		# quemao D5: started again while on, it keeps the longer of its time left and the new time.
		_status_left_s[status] = maxf(float(_status_left_s.get(status, 0.0)), duration_s)
	else:
		_status_left_s.erase(status)
	if not active:
		_status_drain_per_s.erase(status)
		_status_drain_left_s.erase(status)
		if status == DataEnums.Status.POISON:
			_end_poison()
	_write_bleeding_left()


## Host (cae-mal): starts `status` for `seconds` (its tuned time when 0), taking `health_total` health
## over that time on top of any drain of its own (none when 0), never below `bleeding_floor`: bad food's
## poison, the guao's burn, an oyster's cut. Starting it again while it is on starts its time again
## with the new drain; a cure ends both.
func start_draining_status(status: DataEnums.Status, seconds: float, health_total: float = 0.0) -> void:
	if not _is_real_status(status) or dead:
		return
	var was_on: bool = has_status(status)
	# quemao D5: what was left before this start; a status on with no time lasts until cured.
	var was_left: float = float(_status_left_s.get(status, 0.0)) if was_on else 0.0
	var until_cured: bool = was_on and not _status_left_s.has(status)
	status_flags = status_flags | (1 << status)
	var lasts: float = seconds if seconds > 0.0 else status_duration_s(status)
	if until_cured or lasts <= 0.0:
		_status_left_s.erase(status)
	else:
		# The longer of its time left and the new time (a guao touch never shortens a sun burn).
		_status_left_s[status] = maxf(was_left, lasts)
	if lasts > 0.0 and absf(health_total) > 0.0:
		# The new drain replaces the old and runs for its own seconds only.
		_status_drain_per_s[status] = absf(health_total) / lasts
		_status_drain_left_s[status] = lasts
	elif not was_on:
		_status_drain_per_s.erase(status)
		_status_drain_left_s.erase(status)
	# cuenta-regresiva: a dose fills the "Envenenao" bar to the time it leaves.
	if status == DataEnums.Status.POISON:
		poison_span_s = float(_status_left_s.get(status, 0.0))
	_write_bleeding_left()


## cae-mal: the health `status` takes a second now from `start_draining_status`, 0 for none.
func status_drain_per_s(status: DataEnums.Status) -> float:
	return _status_drain_per_s.get(status, 0.0) if has_status(status) else 0.0


## Seconds `status` lasts once started, from the tuning; 0 means until cured.
func status_duration_s(status: DataEnums.Status) -> float:
	if status == DataEnums.Status.BLEEDING:
		return tuning.bleeding_s
	if status == DataEnums.Status.STUNG:
		return tuning.stung_s
	if status == DataEnums.Status.SUNBURN:
		return tuning.sunburn_s
	return 0.0


## Host: seconds left before `status` ends on its own; 0 when it is off or lasts until cured.
func status_time_left(status: DataEnums.Status) -> float:
	return _status_left_s.get(status, 0.0)


static func _is_real_status(status: int) -> bool:
	return status > DataEnums.Status.NONE and status < DataEnums.Status.size()


## The value of `meter`, 0 for NONE.
func value(meter: DataEnums.Meter) -> float:
	match meter:
		DataEnums.Meter.THIRST:
			return thirst
		DataEnums.Meter.HUNGER:
			return hunger
		DataEnums.Meter.HEAT:
			return heat
		DataEnums.Meter.ENERGY:
			return energy
		DataEnums.Meter.MORALE:
			return morale
		DataEnums.Meter.HEALTH:
			return health
	return 0.0


## Sets `meter` directly (clamped), as replication does. Derives no state.
func set_value(meter: DataEnums.Meter, new_value: float) -> void:
	match meter:
		DataEnums.Meter.THIRST:
			thirst = new_value
		DataEnums.Meter.HUNGER:
			hunger = new_value
		DataEnums.Meter.HEAT:
			heat = new_value
		DataEnums.Meter.ENERGY:
			energy = new_value
		DataEnums.Meter.MORALE:
			morale = new_value
		DataEnums.Meter.HEALTH:
			health = new_value
		_:
			push_error("SurvivalMeters.set_value: no meter %d" % meter)


## Spends up to `amount` (never below 0) and returns the amount actually spent.
func spend_energy(amount: float) -> float:
	if amount <= 0.0:
		return 0.0
	var before: float = energy
	energy = before - amount
	# el-respiro: any effort ends a breather and its wait.
	if before - energy > 0.0:
		_still_s = 0.0
	return before - energy


## Restores up to `amount`, never past energy_cap() (and never lowers a value already above it).
func gain_energy(amount: float) -> void:
	if amount > 0.0:
		energy = maxf(energy, minf(energy + amount, energy_cap()))


func _add_raw(meter: DataEnums.Meter, amount: float, cause: StringName = &"") -> void:
	if meter == DataEnums.Meter.ENERGY:
		if amount >= 0.0:
			gain_energy(amount)
		else:
			spend_energy(-amount)
		return
	if meter == DataEnums.Meter.HEALTH and amount < 0.0:
		_last_harm = cause if not cause.is_empty() else DeathCause.OTHER
	set_value(meter, value(meter) + amount)


func _advance_delayed(delta: float) -> void:
	var due: Array[EffectData] = []
	var index: int = 0
	while index < _delayed_left_s.size():
		_delayed_left_s[index] -= delta
		if _delayed_left_s[index] <= EMPTY_EPSILON:
			due.append(_delayed_effects[index])
			_delayed_effects.remove_at(index)
			_delayed_left_s.remove_at(index)
		else:
			index += 1
	for effect: EffectData in due:
		effect_due.emit(effect)


# Bleeding's steady drain (D3): never below the floor, so it never downs or kills, and it names no
# cause. It sets health directly, as the thirst drain does, so it reads as a drain and not a hit.
func _bleed(delta: float) -> void:
	if not has_status(DataEnums.Status.BLEEDING) or health <= tuning.bleeding_floor:
		return
	health = maxf(health - tuning.bleeding_health_per_s * delta, tuning.bleeding_floor)


# cae-mal: each draining status's steady drain, as bleeding's: never below the floor, so it never downs
# or kills, and it names no cause.
func _drain_statuses(delta: float) -> void:
	for status: int in _status_drain_per_s.keys():
		if not has_status(status as DataEnums.Status):
			continue
		# quemao D5: a drain runs only for its own seconds; the last step takes only what is left.
		var left_s: float = float(_status_drain_left_s.get(status, INF))
		var step_s: float = minf(delta, left_s)
		if health > tuning.bleeding_floor:
			health = maxf(health - _status_drain_per_s[status] * step_s, tuning.bleeding_floor)
		left_s -= delta
		if left_s <= EMPTY_EPSILON:
			_status_drain_per_s.erase(status)
			_status_drain_left_s.erase(status)
		elif _status_drain_left_s.has(status):
			_status_drain_left_s[status] = left_s


# Counts the timed statuses down, after this tick's drain, and ends each one whose time is up.
func _advance_statuses(delta: float) -> void:
	for status: int in _status_left_s.keys():
		var left_s: float = _status_left_s[status] - delta
		if left_s <= EMPTY_EPSILON:
			set_status(status as DataEnums.Status, false)
		else:
			_status_left_s[status] = left_s
	_write_bleeding_left()


# Writes the synced times left of the timed statuses the HUD draws bars for (hud-clarity, quemao,
# cuenta-regresiva).
func _write_bleeding_left() -> void:
	bleeding_left_s = _status_left_s.get(DataEnums.Status.BLEEDING, 0.0)
	burn_left_s = _status_left_s.get(DataEnums.Status.SUNBURN, 0.0)
	stung_left_s = _status_left_s.get(DataEnums.Status.STUNG, 0.0)
	poison_left_s = _status_left_s.get(DataEnums.Status.POISON, 0.0)
	if not has_status(DataEnums.Status.POISON):
		poison_span_s = 0.0
	health_owed = _owed()


# What the drains on the body still take: bleeding and the draining statuses stop at the floor, as
# `_bleed` and `_drain_statuses` do (one with no time runs down to it); a loss spread over time does not.
func _owed() -> float:
	if dead or downed:
		return 0.0
	var drained: float = 0.0
	if has_status(DataEnums.Status.BLEEDING):
		drained += tuning.bleeding_health_per_s * _status_left_s.get(DataEnums.Status.BLEEDING, INF)
	for status: int in _status_drain_per_s:
		if has_status(status as DataEnums.Status):
			drained += _status_drain_per_s[status] * _status_drain_left_s.get(status, INF)
	drained = minf(drained, maxf(health - tuning.bleeding_floor, 0.0))
	for change: MeterOverTime in _timed:
		if change.meter == DataEnums.Meter.HEALTH and change.rate_per_s < 0.0:
			drained -= change.left()
	return roundf(minf(drained, health))


## Host, empapao: sets how wet the player is (held to 0..`soak.wet_max`) and the SOAKED status with
## it. A swim, a squall and a test all come through here.
func set_wetness(amount: float) -> void:
	var most: float = soak.wet_max if soak != null else 0.0
	wetness = clampf(amount, 0.0, maxf(most, 0.0))
	if wetness <= EMPTY_EPSILON:
		wetness = 0.0
	var soaked: bool = wetness > 0.0
	if soaked != has_status(DataEnums.Status.SOAKED):
		set_status(DataEnums.Status.SOAKED, soaked)


## How wet the player is, 0 to 1 (the HUD's "Mojao" bar; every peer).
func wetness_ratio() -> float:
	return clampf(wetness / soak.wet_max, 0.0, 1.0) if soak != null and soak.wet_max > 0.0 else 0.0


# empapao: one step of getting wet or drying, from where the player is.
func _soak(delta: float, context: MeterContext) -> void:
	if soak == null:
		return
	var rate: float = soak.rate(context)
	if rate > 0.0 or wetness > 0.0:
		set_wetness(wetness + rate * delta)


# empapao: wet clothes keep the sun off, so a rise in Calor is `soak.heat_rise_factor` of itself
# while soaked. A fall is untouched.
func _soaked_heat(next: float) -> float:
	if soak == null or next <= heat or not has_status(DataEnums.Status.SOAKED):
		return next
	return heat + (next - heat) * clampf(soak.heat_rise_factor, 0.0, 1.0)


# quemao (survival-meters "Burnt heat"): burnt skin takes the sun worse, so a rise in Calor is
# `sunburn_heat_rise_factor` of itself while burnt (after the soak's factor: both apply). A fall is
# untouched, and nothing here takes health.
func _burnt_heat(next: float) -> float:
	if next <= heat or not has_status(DataEnums.Status.SUNBURN):
		return next
	return heat + (next - heat) * maxf(tuning.sunburn_heat_rise_factor, 0.0)


# quemao (survival-meters "Sunburn from the sun"): Calor at the sunstroke mark in direct sun burns the
# player for `sunburn_s`, and holds the burn's time at full while they stay there. Shade, water and
# the night never burn (and never reach the mark).
func _burn_in_sun(context: MeterContext) -> void:
	if dead or heat < tuning.sunstroke_at or not context.in_direct_sun() or tuning.sunburn_s <= 0.0:
		return
	set_status(DataEnums.Status.SUNBURN, true)


# The tier morale puts the player in now (every peer; see `animo_tier`).
func _retier() -> void:
	if animo != null:
		animo_tier = animo.next_tier(animo_tier, morale)


# animo-tiers "The lowest tier wears you out": the tier's energy drain, never below its floor, so it
# never empties energy by itself.
func _sink(delta: float) -> void:
	var tier: AnimoTier = animo_tier_data()
	if tier == null or tier.energy_per_s <= 0.0 or energy <= tier.energy_floor:
		return
	energy = maxf(energy - tier.energy_per_s * delta, tier.energy_floor)


# Counts the forced visions and the dose memory down. A cure (the status taken off) ends them at once.
func _advance_vision(delta: float) -> void:
	if _dose_left_s > 0.0:
		_dose_left_s -= delta
		if _dose_left_s <= EMPTY_EPSILON:
			_dose_left_s = 0.0
			_vision_doses = 0
	if vision_left_s <= 0.0:
		return
	if not has_status(DataEnums.Status.HALLUCINATING):
		vision_left_s = 0.0
		return
	vision_left_s -= delta
	if vision_left_s <= EMPTY_EPSILON:
		vision_left_s = 0.0
		set_status(DataEnums.Status.HALLUCINATING, false)


func _advance_timed(delta: float) -> void:
	var running: Array[MeterOverTime] = []
	for change: MeterOverTime in _timed:
		_add_raw(change.meter, change.take(delta), change.cause)
		if not change.finished():
			running.append(change)
	_timed = running


func _snap_empty() -> void:
	for meter: DataEnums.Meter in ALL_METERS:
		var current: float = value(meter)
		if current > 0.0 and current <= EMPTY_EPSILON:
			set_value(meter, 0.0)


## Derives the states from the values. Host only: replicated values never call it.
func _update_states() -> void:
	if energy > energy_cap():
		energy = energy_cap()
	if heat >= tuning.sunstroke_at:
		# animo-tiers "Forced visions": the moment sunstroke starts, visions start with it.
		if not sunstroke:
			force_vision()
		sunstroke = true
	elif heat < tuning.sunstroke_ends_below:
		sunstroke = false
	var tier: AnimoTier = animo_tier_data()
	hallucinating = (tier != null and tier.phantoms) or has_status(DataEnums.Status.HALLUCINATING)
	if health <= 0.0 and not downed and not last_stand and not dead:
		_on_health_empty()


## la-medalla-avisa: a free revive was spent on this player: here on the host, and on their own peer when the
## host tells it.
func hear_free_revive() -> void:
	free_revive_spent = true
	free_revive_used.emit()


## Health just reached 0: a free revive, else co-op downed, else a solo last stand or death.
func _on_health_empty() -> void:
	if free_revives > 0:
		free_revives -= 1
		health = tuning.revive_health
		hear_free_revive()
		return
	# la-promesa: with nobody left to help (a run of one, or the last one alive) the promise is kept
	# at once; with a teammate alive the player goes down as always and it waits for the timer.
	if solo and _keep_promise():
		return
	_down_cause = _last_harm if not _last_harm.is_empty() else DeathCause.OTHER
	if not solo:
		downed_time_left_s = tuning.downed_s + downed_bonus_s
		downed = true
		return
	var sea: bool = bool(at_sea_source.call()) if at_sea_source.is_valid() else at_sea
	var window_s: float = (0.0 if sea else tuning.solo_last_stand_s) + downed_bonus_s
	if window_s <= EMPTY_EPSILON:
		_die(_down_cause)
		return
	downed_time_left_s = window_s
	last_stand = true


# la-promesa: a promise still owed stands the player up with its Salud and is spent. Returns
# whether it did.
func _keep_promise() -> bool:
	if promise != Promise.OWED or dead:
		return false
	health = minf(maxf(promise_health, 1.0), health_max)
	downed_time_left_s = 0.0
	_last_harm = &""
	_down_cause = &""
	downed = false
	last_stand = false
	promise = Promise.KEPT
	return true


## The host's death: the cause first, so it replicates before `dead` (and `died` can read it).
func _die(cause: StringName) -> void:
	death_cause = cause if not cause.is_empty() else DeathCause.OTHER
	dead = true


func _morale_amount(event: MoraleEvent) -> float:
	match event:
		MoraleEvent.ALLY_DIED:
			return tuning.morale_ally_died
		MoraleEvent.SQUALL:
			return tuning.morale_squall
		MoraleEvent.FIRE_LIT:
			return tuning.morale_fire_lit
		MoraleEvent.SONG:
			return tuning.morale_song
		MoraleEvent.TEXT_READ:
			return tuning.morale_text_read
	return 0.0


static func _clamped(raw: float) -> float:
	return clampf(raw, 0.0, MAX_VALUE)

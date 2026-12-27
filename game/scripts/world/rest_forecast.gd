class_name RestForecast
extends RefCounted
## al-despertar (survival-meters "What a night's sleep pays is said"): what a body will have when it gets up, worked out by
## the rules the rest itself runs on (SurvivalMeters.tick, Oficio.tick, RestKeeper._step_peer). It goes from one
## change of pace to the next (the stomach that empties, the fire that dies, the wound that closes, the Ánimo that
## sinks), so a whole night is a handful of steps and an offer can ask every frame. Pure reading: it changes nothing
## and draws no random numbers. What a drain costs or a rest gives is never written here: it is read where it lives.

const EPSILON: float = 0.000001
## More changes of pace than any night has: a guard, not a rule.
const MOST_LEGS: int = 64
## A rate that takes all there is at once: a wound of which only the least it takes is known.
const AT_ONCE_PER_S: float = 1000.0
## What comes as the rest ends is counted this much before it.
const DUE_SLACK_S: float = 0.001
## What is synced of a wound is in whole points: this much of it may be missing.
const ROUNDING: float = 0.5


## What a rest comes to.
class Outcome extends RefCounted:
	## Changes, in points: what they get up with less what they lie down with.
	var energy: float = 0.0
	var health: float = 0.0
	## Of the Salud, what an empty stomach ate and what the wounds took beyond what mended.
	var starved: float = 0.0
	var wounded: float = 0.0
	## The Ánimo that the hours with no light take, above 0.
	var dark: float = 0.0
	## Seconds until they get up: fewer than asked for when the Sed or the Salud runs out before.
	var lasts_s: float = 0.0

	## The Salud as the offer says it. A wound alone goes on as it would on their feet, and its bar shows it; one that
	## hunger adds to is in the sum.
	func said_health() -> float:
		return health if starved > EPSILON else maxf(health, 0.0)

	func by_hunger() -> bool:
		return starved > EPSILON and wounded <= EPSILON

	## The worse of this and `other`, meter by meter: what is said where a peer cannot know which of the two comes.
	func or_worse(other: Outcome) -> Outcome:
		var worse := Outcome.new()
		var hurts: Outcome = other if other.said_health() < said_health() else self
		worse.energy = minf(energy, other.energy)
		worse.health = hurts.health
		worse.starved = hurts.starved
		worse.wounded = hurts.wounded
		worse.dark = maxf(dark, other.dark)
		worse.lasts_s = minf(lasts_s, other.lasts_s)
		return worse


var meters: SurvivalMeters
var tuning: SurvivalTuning
## What the rest gives each second, and what a siesta takes in Sed on top of the hour's own.
var energy_per_s: float = 0.0
var heal_per_s: float = 0.0
var heal_hunger_min: float = 0.0
var thirst_per_s: float = 0.0
## Whether they would lie alone in the dark there now, and with no fire lit.
var dark_now: bool = false
var dark_without_fire: bool = false
## From this second of the rest on no fire burns by them, and what Ánimo does each second before and after.
var dark_from_s: float = INF
var lit_morale_per_s: float = 0.0
var dark_morale_per_s: float = 0.0
## A client: something on them takes more Salud than they have, and only the host knows how fast.
var goes_down: bool = false

# What goes on by itself: the ordinary drains, what the background wears away, and what lasts only for a while.
var _drains_thirst: float = 0.0
var _drains_hunger: float = 0.0
var _wears: Dictionary[DataEnums.Meter, float] = {}
var _wounds: Array[MeterOverTime] = []
var _timed: Array[MeterOverTime] = []
var _boosts: Dictionary[DataEnums.Meter, Array] = {}
# What comes at once in a while (the thirst that rum leaves a minute later): the second, the meter and the points.
var _due: Array[Vector3] = []
# A client: how slow the Sed may really go, where what is counted above is how fast it may.
var _doubt: bool = false
var _slowest: float = 1.0
var _stung_s: float = 0.0
var _mends: bool = false
var _sinks: AnimoTier = null

# Where the count stands.
var _at_s: float = 0.0
var _energy: float = 0.0
var _health: float = 0.0
var _hunger: float = 0.0
var _thirst: float = 0.0
var _morale: float = 0.0
var _sunk: bool = false


## What is on `body` now, lying where it stands. `knows_all`: the host, the one peer that knows how fast each wound
## and each glass of sea water goes. Any other peer counts them by what is synced, and where that leaves a doubt by
## the worst it can be. `morale_factor`: what their keepsakes make of an Ánimo that falls.
static func of(body: PlayerBody, knows_all: bool, morale_factor: float = 1.0) -> RestForecast:
	var plan := RestForecast.new()
	var context: MeterContext = body.meter_context()
	# The work in hand ends long before the rest does: what is left of it is counted apart.
	context.crafting = false
	plan.meters = body.meters
	plan.tuning = body.meters.tuning
	plan._drains_thirst = SurvivalRules.thirst_drain(context, plan.tuning) * plan.meters.world_drain_factor * plan.meters.thirst_boost_factor
	plan._drains_hunger = SurvivalRules.hunger_drain(context, plan.tuning) * plan.meters.world_drain_factor
	plan._stung_s = plan.meters.stung_left_s if plan.meters.has_status(DataEnums.Status.STUNG) else 0.0
	plan._mends = not context.in_water and not context.at_sea and context.storm_harm_per_s <= 0.0
	plan._wears = body.crafter.oficio.wear_per_s() if body.crafter != null and body.crafter.oficio != null else {} as Dictionary[DataEnums.Meter, float]
	if knows_all:
		plan._wounds = plan.meters.wounds_now()
		plan._timed = plan.meters.courses_now()
		plan._due = plan.meters.due_now()
		for meter: DataEnums.Meter in [DataEnums.Meter.THIRST, DataEnums.Meter.HUNGER]:
			plan._boosts[meter] = plan.meters.boosts_now(meter)
	else:
		plan._guess()
	plan._add_the_job(body)
	plan._timed.append_array(Sabor.courses_on(body))
	for tier: AnimoTier in plan.meters.animo.tiers if plan.meters.animo != null else []:
		if tier.energy_per_s > 0.0:
			plan._sinks = tier
			break
	plan._light(body, context, morale_factor)
	return plan


## What `seconds` of that rest leave them with. In doubt about the Sed, the worst of its two ends: one that runs out
## sooner gives less, and one that lasts may see the stomach empty.
func after(seconds: float) -> Outcome:
	var out: Outcome = _count(seconds)
	if not _doubt:
		return out
	var boosts: Dictionary[DataEnums.Meter, Array] = _boosts
	var drains: float = _drains_thirst
	_boosts = {}
	_drains_thirst *= _slowest
	out = out.or_worse(_count(seconds))
	_boosts = boosts
	_drains_thirst = drains
	return out


func _count(seconds: float) -> Outcome:
	var out := Outcome.new()
	_at_s = 0.0
	_energy = meters.energy
	_health = meters.health
	_hunger = meters.hunger
	_thirst = meters.thirst
	_morale = meters.morale
	var tier: AnimoTier = meters.animo_tier_data()
	_sunk = tier != null and tier.energy_per_s > 0.0
	for leg: int in MOST_LEGS:
		if _at_s >= seconds - EPSILON or _thirst <= EPSILON or _health <= EPSILON:
			break
		_go_on(seconds, out)
	out.energy = _energy - meters.energy
	out.health = _health - meters.health
	out.lasts_s = _at_s
	return out


## `points` of `meter` that come, or go, all at once in `in_s` seconds.
## A hair sooner: what comes with the very end of the rest is still in it, and a Vector3 keeps fewer figures than the clock.
func add_due(in_s: float, meter: DataEnums.Meter, points: float) -> void:
	_due.append(Vector3(maxf(in_s - DUE_SLACK_S, 2.0 * EPSILON), float(meter), points))


# What is left of the work that goes on beside them, at a bench or on a build that asks for no holding (a Fogata): the
# hunger of working, and what the recipe asks. On a client the host's row on the player says what it is, and how far
# along unless it is a build, which says that itself. Friends at the same build may stop: it is counted as theirs alone.
func _add_the_job(body: PlayerBody) -> void:
	var recipe: RecipeData = body.crafter.recipe_at_bench() if body.crafter != null else null
	var left_s: float = body.crafter.bench_time_s() - body.crafter.bench_worked_s() if recipe != null else 0.0
	var row: WorkShown = body.work_shown
	if recipe == null and body.crafter != null and row.active() and row.prompt_id == BodyTask.BENCH:
		recipe = body.crafter.recipe_for(row.recipe_id, false)
		left_s = row.duration_s * (1.0 - row.fraction()) if recipe != null else 0.0
	if recipe == null and body.crafter != null and (body.crafter.is_at_site() or (row.active() and row.prompt_id == BodyTask.SITE)):
		var site := BuildSite.standing_at(body.get_tree(), body.crafter.work_at() if body.crafter.is_at_site() else row.at)
		if site != null and not site.recipe.is_staged():
			recipe = site.recipe
			left_s = body.crafter.recipe_time(recipe) * site.work_room()
	if left_s <= EPSILON:
		return
	for cost: Array in [[DataEnums.Meter.HUNGER, _drains_hunger * (tuning.hunger_work_factor - 1.0)], [DataEnums.Meter.ENERGY, recipe.work_energy_per_s], [DataEnums.Meter.THIRST, recipe.work_thirst_per_s]]:
		if float(cost[1]) > 0.0:
			_timed.append(MeterOverTime.new(cost[0], -float(cost[1]) * left_s, left_s))


# A client: bleeding goes at its own pace; of anything else only what it still takes in all is synced, so it is
# taken at once, and not even that is known once it reaches the floor. A poison may double the Sed or not touch it,
# and what the player's own boosts take off it is the host's. Sea water and rum it cannot know of.
func _guess() -> void:
	var owed: float = meters.health_owed
	if owed > 0.0 and meters.has_status(DataEnums.Status.BLEEDING):
		var bleeds_s: float = meters.bleeding_left_s if meters.bleeding_left_s > 0.0 else SurvivalMeters.UNTIL_CURED_S
		_wounds.append(MeterOverTime.new(DataEnums.Meter.HEALTH, -tuning.bleeding_health_per_s * bleeds_s, bleeds_s))
		owed -= tuning.bleeding_health_per_s * bleeds_s
	var other_s: float = maxf(meters.poison_left_s, meters.burn_left_s)
	if other_s <= 0.0 and owed > ROUNDING:
		# Food gone bad is the one thing that takes Salud with no status to say for how long.
		for effect: EffectData in Spoilage.tuning().podrido_effects:
			other_s = maxf(other_s, effect.duration_s)
	if meters.health_owed > 0.0 and other_s > 0.0:
		if meters.health - meters.health_owed <= tuning.bleeding_floor + ROUNDING:
			_wounds.append(MeterOverTime.new(DataEnums.Meter.HEALTH, -AT_ONCE_PER_S * other_s, other_s))
		elif owed > ROUNDING:
			_wounds.append(MeterOverTime.new(DataEnums.Meter.HEALTH, -owed, owed / AT_ONCE_PER_S))
			_wounds.append(MeterOverTime.new(DataEnums.Meter.HEALTH, -ROUNDING, other_s))
	goes_down = meters.health_owed > 0.0 and meters.health - meters.health_owed < ROUNDING
	if meters.has_status(DataEnums.Status.POISON) and meters.poison_left_s > 0.0:
		_boosts[DataEnums.Meter.THIRST] = [Vector2(MeterWhy.POISON_MOST, meters.poison_left_s)]
	_slowest = Puntos.least_thirst_factor()
	_doubt = _slowest < 1.0 or not _boosts.is_empty()


# What Ánimo does each second there, as it is now and once no fire burns.
func _light(body: PlayerBody, context: MeterContext, morale_factor: float) -> void:
	var worn: float = _wears.get(DataEnums.Meter.MORALE, 0.0)
	dark_now = context.alone_in_the_dark()
	lit_morale_per_s = _eased(SurvivalRules.morale_rate(context, tuning), morale_factor) - worn * morale_factor
	var others: AnimoAuras.Sum = AnimoAuras.around(body, null, false)
	context.near_fire = false
	context.aura_morale_per_s = others.morale_per_s
	context.aura_keeps_company = others.keeps_company
	dark_without_fire = context.alone_in_the_dark()
	dark_morale_per_s = _eased(SurvivalRules.morale_rate(context, tuning), morale_factor) - worn * morale_factor


static func _eased(rate: float, factor: float) -> float:
	return rate * factor if rate < 0.0 else rate


# One leg: everything moves at one pace until the first thing that changes it.
func _go_on(end_s: float, out: Outcome) -> void:
	var tick_s: float = end_s - _at_s
	var dark: bool = _at_s >= dark_from_s - EPSILON
	if not dark:
		tick_s = minf(tick_s, dark_from_s - _at_s)
	var hunger: float = -_drains_hunger * _boost(DataEnums.Meter.HUNGER) - _wears.get(DataEnums.Meter.HUNGER, 0.0)
	var thirst: float = -_drains_thirst * _boost(DataEnums.Meter.THIRST) - _wears.get(DataEnums.Meter.THIRST, 0.0) - thirst_per_s
	if _at_s < _stung_s - EPSILON:
		thirst -= _drains_thirst * _boost(DataEnums.Meter.THIRST) * (tuning.stung_thirst_factor - 1.0)
		tick_s = minf(tick_s, _stung_s - _at_s)
	for meter: DataEnums.Meter in _boosts:
		for held: Vector2 in _boosts[meter]:
			tick_s = _until(held.y, tick_s)
	var energy: float = energy_per_s - _wears.get(DataEnums.Meter.ENERGY, 0.0)
	var morale: float = dark_morale_per_s if dark else lit_morale_per_s
	var given: float = 0.0
	for course: MeterOverTime in _timed:
		if _at_s >= course.time_left_s - EPSILON:
			continue
		tick_s = _until(course.time_left_s, tick_s)
		match course.meter:
			DataEnums.Meter.HUNGER:
				hunger += course.rate_per_s
			DataEnums.Meter.THIRST:
				thirst += course.rate_per_s
			DataEnums.Meter.ENERGY:
				energy += course.rate_per_s
			DataEnums.Meter.MORALE:
				morale += course.rate_per_s
			DataEnums.Meter.HEALTH:
				given += course.rate_per_s
	for coming: Vector3 in _due:
		tick_s = _until(coming.x, tick_s)
	var takes: float = 0.0
	for wound: MeterOverTime in _wounds:
		if _at_s < wound.time_left_s - EPSILON:
			tick_s = _until(wound.time_left_s, tick_s)
			takes -= wound.rate_per_s

	# The Salud: what the stomach pays for, less what the wounds take, which stop at their floor.
	var fed: bool = _hunger > EPSILON
	var heals: float = heal_per_s if _hunger > heal_hunger_min + EPSILON else 0.0
	if _mends and takes <= 0.0 and given >= 0.0 and _hunger > tuning.mend_hunger_at + EPSILON and _thirst > tuning.mend_thirst_at + EPSILON:
		heals += tuning.mend_health_per_s
	if _health < tuning.bleeding_floor - EPSILON:
		takes = 0.0
	elif _health <= tuning.bleeding_floor + EPSILON:
		takes = minf(takes, maxf(heals + given, 0.0))
	if _health >= meters.health_max - EPSILON:
		# A whole body heals only what it loses meanwhile.
		heals = clampf(takes - given, 0.0, heals)
	hunger -= heals * tuning.heal_hunger_per_point
	var starves: float = tuning.starving_health_per_s if not fed else 0.0
	var health: float = heals + given - takes - starves

	# The energy: an empty stomach holds it at half, and a sunk Ánimo saps it down to a floor.
	if _sinks != null:
		_sunk = _morale < _sinks.leave_at - EPSILON if _sunk else morale < 0.0 and _morale <= _sinks.enter_below + EPSILON
	var holds: float = SurvivalMeters.MAX_ENERGY if fed else tuning.starving_energy_cap
	_energy = minf(_energy, holds)
	if _sunk and _sinks != null and _energy >= _sinks.energy_floor - EPSILON:
		var sapped: float = energy - _sinks.energy_per_s
		energy = sapped if _energy > _sinks.energy_floor + EPSILON or sapped > 0.0 else minf(energy, 0.0)

	hunger = _held(_hunger, hunger, 0.0, SurvivalMeters.MAX_VALUE)
	thirst = _held(_thirst, thirst, 0.0, SurvivalMeters.MAX_VALUE)
	energy = _held(_energy, energy, 0.0, holds)
	health = _held(_health, health, 0.0, meters.health_max)
	morale = _held(_morale, morale, 0.0, meters.morale_ceiling)
	for mark: float in [0.0, heal_hunger_min, tuning.mend_hunger_at, SurvivalMeters.MAX_VALUE]:
		tick_s = minf(tick_s, _reach(_hunger, hunger, mark))
	for mark: float in [0.0, tuning.mend_thirst_at, SurvivalMeters.MAX_VALUE]:
		tick_s = minf(tick_s, _reach(_thirst, thirst, mark))
	for mark: float in [0.0, tuning.bleeding_floor, meters.health_max]:
		tick_s = minf(tick_s, _reach(_health, health, mark))
	tick_s = minf(tick_s, _reach(_energy, energy, holds))
	if _sinks != null:
		tick_s = minf(tick_s, minf(_reach(_energy, energy, _sinks.energy_floor), _reach(_morale, morale, _sinks.leave_at if _sunk else _sinks.enter_below)))
	for mark: float in [0.0, meters.morale_ceiling]:
		tick_s = minf(tick_s, _reach(_morale, morale, mark))
	tick_s = maxf(tick_s, EPSILON)

	var from_s: float = _at_s
	_at_s += tick_s
	_hunger += hunger * tick_s
	_thirst += thirst * tick_s
	_energy += energy * tick_s
	_health += health * tick_s
	_morale += morale * tick_s
	out.starved += starves * tick_s
	out.wounded += (takes - heals - given) * tick_s
	if dark and dark_without_fire:
		out.dark -= morale * tick_s
	for coming: Vector3 in _due:
		if coming.x > from_s + EPSILON and coming.x <= _at_s + EPSILON:
			_take_at_once(int(coming.y) as DataEnums.Meter, coming.z)
	if _hunger <= EPSILON:
		_energy = minf(_energy, tuning.starving_energy_cap)


func _take_at_once(meter: DataEnums.Meter, points: float) -> void:
	match meter:
		DataEnums.Meter.HUNGER:
			_hunger = clampf(_hunger + points, 0.0, SurvivalMeters.MAX_VALUE)
		DataEnums.Meter.THIRST:
			_thirst = clampf(_thirst + points, 0.0, SurvivalMeters.MAX_VALUE)
		DataEnums.Meter.ENERGY:
			_energy = clampf(_energy + points, 0.0, SurvivalMeters.MAX_ENERGY)
		DataEnums.Meter.HEALTH:
			_health = clampf(_health + points, 0.0, meters.health_max)
		DataEnums.Meter.MORALE:
			_morale = clampf(_morale + points, 0.0, meters.morale_ceiling)


# How much faster `meter` drains now: the strongest of what still runs, as SurvivalMeters.drain_boost.
func _boost(meter: DataEnums.Meter) -> float:
	var strongest: float = 0.0
	for held: Vector2 in _boosts.get(meter, []):
		if _at_s < held.y - EPSILON:
			strongest = maxf(strongest, held.x)
	return strongest if strongest > 0.0 else 1.0


# The lesser of `tick_s` and what is left until `ends_s`, for something that has not ended yet.
func _until(ends_s: float, tick_s: float) -> float:
	return minf(tick_s, ends_s - _at_s) if _at_s < ends_s - EPSILON else tick_s


# `rate`, or 0 where it would push `value` past its end.
static func _held(value: float, rate: float, least: float, most: float) -> float:
	if (value <= least + EPSILON and rate < 0.0) or (value >= most - EPSILON and rate > 0.0):
		return 0.0
	return rate


# Seconds until `value` gets to `mark` at `rate`; INF when it is there or goes the other way.
static func _reach(value: float, rate: float, mark: float) -> float:
	var way: float = mark - value
	if absf(way) <= EPSILON or absf(rate) <= EPSILON or signf(way) != signf(rate):
		return INF
	return way / rate

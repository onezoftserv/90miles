class_name MeterWhy
extends RefCounted
## por-que-se-mueve (ui-shell "Why a meter moves"): the one small word that says why a meter moves faster
## than it does at rest, or why it does not come back. One look at a body (`of`) reads what the rules that
## move the meters read (the ground, the sky, the work in hand, the company, the insects) on the peer that
## draws it, so nothing is sent for it; `reason` then picks the word that goes with the arrow the row shows
## (MeterTrend.Mark), the biggest cause first. No arrow and no trouble, no word: Sed going down at its own
## pace needs no reason. The words are data (HudText's `why_*` lines; an aura's own, AnimoAura.why_es).
## Borrowed idea: Don't Starve Together's arrow says how fast a meter moves and never why (wiki "Sanity");
## Brogue and DCSS name a state in one word beside the bars. Feedback only: it reads, never writes, and
## draws no random numbers.

const SUN: StringName = &"why_sun"
const SEA: StringName = &"why_sea"
const WORK: StringName = &"why_work"
const STING: StringName = &"why_sting"
const HOT_DAY: StringName = &"why_hot_day"
const SIESTA: StringName = &"why_siesta"
const HEAL: StringName = &"why_heal"
const DROWN: StringName = &"why_drown"
const STORM: StringName = &"why_storm"
const DRY: StringName = &"why_dry"
const STARVED: StringName = &"why_starved"
const RUN: StringName = &"why_run"
const SWIM: StringName = &"why_swim"
const BREATH: StringName = &"why_breath"
const SAD: StringName = &"why_sad"
const BUGS: StringName = &"why_bugs"
const ALONE: StringName = &"why_alone"
const FALLEN: StringName = &"why_fallen"
const FIRE: StringName = &"why_fire"
## Not what moves a meter but what would: these name what to do.
const EAT: StringName = &"why_eat"
const DRINK: StringName = &"why_drink"
const EAT_OR_SLEEP: StringName = &"why_eat_or_sleep"
const EMPTY: StringName = &"why_empty"
const ASHORE: StringName = &"why_ashore"
const WORDS: Array[StringName] = [SUN, SEA, WORK, STING, HOT_DAY, SIESTA, HEAL, DROWN, STORM, DRY, STARVED, RUN, SWIM, BREATH, SAD, BUGS, ALONE, FALLEN, FIRE, EAT, DRINK, EAT_OR_SLEEP, EMPTY, ASHORE]
const ADVICE: Array[StringName] = [EAT, DRINK, EAT_OR_SLEEP, EMPTY, ASHORE]
## In front of an aura's id: its word is the aura's own.
const AURA: String = "aura:"
## Health this far under its most, or more, before the row says what keeps it there.
const HURT_POINTS: float = 10.0
## A job's thirst is the reason when Sed falls this many times as fast as the place alone would have it.
const WORK_SHOWS: float = 1.4
## And its energy when Energía falls this much faster, points a second, than what else wears it: half of what
## the lightest paid job takes. Most crafts cost none, and are not why.
const WORK_ENERGY_SHOWS: float = 0.15
## Slack for float sums at a cap.
const AT_CAP: float = 0.5

## What the look found. Null `context` when the meters belong to no body (a test's bare node).
var meters: SurvivalMeters = null
var context: MeterContext = null
var auras: AnimoAuras.Sum = null
var move: MovementStep.Move = MovementStep.Move.WALK
var working: bool = false
## What the insects on the body take, points a second (above 0) by DataEnums.Meter: the mosquitoes' energy and
## Ánimo, the sand flies' Ánimo alone.
var bites: Dictionary[int, float] = {}
var by_the_fire: bool = false
## Whether the body stays up with no strength left (a life vest): it never drowns.
var floats: bool = false
## Whether the body lies in a siesta, which takes its own Sed.
var in_a_siesta: bool = false
## Whether the hour lets the body lie down at all: at night, at siesta time, or while a built raft waits.
var may_sleep: bool = true


## One look at `body`, whose meters are `of_meters`.
static func of(of_meters: SurvivalMeters, body: PlayerBody) -> MeterWhy:
	var look := MeterWhy.new()
	look.meters = of_meters
	if body == null or not body.is_inside_tree() or body.terrain == null or body.climate == null:
		return look
	look.context = body.meter_context()
	look.auras = AnimoAuras.around(body)
	look.move = body.movement_state
	var task := BodyTask.of(body)
	look.working = task != null and (task.prompt_id == &"" or task.prompt_id == BodyTask.BENCH or task.prompt_id == BodyTask.SITE)
	look.bites = bites_on(body)
	look.by_the_fire = _by_a_hot_fire(body)
	look.in_a_siesta = body.rest_state == PlayerBody.REST_SIESTA
	look.floats = Equipo.has_capability(body, DataEnums.Capability.FLOAT_AT_ZERO_ENERGY)
	# Asked only of a tired body: nobody else is told to sleep.
	look.may_sleep = of_meters.energy > MeterBar.WARN_LOW or _may_lie_down(body)
	return look


## The word's key for `meter`, whose row shows `mark`, or "" with nothing to say. `rate`: what it moves by,
## points a second (below 0 a fall). `still_s`: how long the body has stood with its hands off, seconds.
func reason(meter: DataEnums.Meter, mark: MeterTrend.Mark, rate: float = 0.0, still_s: float = 0.0) -> StringName:
	if meters == null or meters.dead or meters.downed or meters.last_stand:
		return &""
	var falls: bool = mark == MeterTrend.Mark.DOWN or mark == MeterTrend.Mark.DOWN_FAST
	match meter:
		DataEnums.Meter.HEALTH:
			return _health(mark, falls)
		DataEnums.Meter.THIRST:
			return _thirst(-rate) if mark == MeterTrend.Mark.DOWN_FAST else &""
		DataEnums.Meter.HUNGER:
			return _hunger() if mark == MeterTrend.Mark.DOWN_FAST else &""
		DataEnums.Meter.ENERGY:
			return _energy(mark, -rate if falls else 0.0, still_s)
		DataEnums.Meter.MORALE:
			return _morale(mark, falls)
		DataEnums.Meter.HEAT:
			return _heat() if mark == MeterTrend.Mark.UP else &""
	return &""


## The word for `key` in `locale`, or "".
static func word(key: StringName, locale: String = Habla.locale) -> String:
	if key == &"":
		return ""
	var named: String = String(key)
	if named.begins_with(AURA):
		var aura := AnimoAuraTable.standard().aura(StringName(named.trim_prefix(AURA)))
		return aura.why(locale) if aura != null else ""
	return HudText.load_default().line(key, locale)


## What keeps a hurt body from mending by itself: DRINK or EAT for the meter under its mark (the lower of
## the two), ASHORE for a fed and watered one that stands in the island's water, or "" when none does (it mends,
## it is nearly whole, or what hurts it still does and its own row says so). A bed that cares for the body asks
## for nothing.
func mend_wants() -> StringName:
	if context == null or context.at_sea or context.cared_for or context.storm_harm_per_s > 0.0:
		return &""
	if meters.health > meters.health_max - HURT_POINTS or meters.wounded():
		return &""
	if context.in_water:
		return ASHORE if meters.mend_lacks() == DataEnums.Meter.NONE else &""
	match meters.mend_lacks():
		DataEnums.Meter.THIRST:
			return DRINK
		DataEnums.Meter.HUNGER:
			return EAT
	return &""


## Whether the body is mending by itself now (SurvivalMeters' own rule: fed, watered, ashore and dry, with
## nothing still hurting it; not in a bed, whose whole day does it).
func mends() -> bool:
	if context == null or context.at_sea or context.in_water or context.cared_for or context.storm_harm_per_s > 0.0:
		return false
	return meters.tuning.mend_health_per_s > 0.0 and meters.health < meters.health_max and not meters.wounded() and meters.mend_lacks() == DataEnums.Meter.NONE


## Whether Ánimo falls because it is night and nothing here keeps the player company.
func alone_in_the_dark() -> bool:
	return context != null and context.phase == DataEnums.DayPhase.NIGHT and not context.teammate_nearby and not context.near_fire and not context.aura_keeps_company


func _health(mark: MeterTrend.Mark, falls: bool) -> StringName:
	if falls:
		if context != null and context.at_sea and context.in_water and not floats and meters.energy <= SurvivalMeters.EMPTY_EPSILON:
			return DROWN
		if context != null and context.storm_harm_per_s > 0.0:
			return STORM
		if meters.thirst <= 0.0:
			return DRY
		return STARVED if meters.hunger <= 0.0 else &""
	if mark == MeterTrend.Mark.UP:
		return HEAL
	return mend_wants()


# `falls_by`: points a second. A job that costs thirst takes more than the place and the hour do.
func _thirst(falls_by: float) -> StringName:
	if context == null:
		return &""
	if context.swimming:
		return SEA
	if in_a_siesta:
		return SIESTA
	var stung: bool = meters.has_status(DataEnums.Status.STUNG)
	var ordinary: float = SurvivalRules.thirst_drain(context, meters.tuning) * (meters.tuning.stung_thirst_factor if stung else 1.0) * meters.drain_boost(DataEnums.Meter.THIRST)
	if working and falls_by > ordinary * WORK_SHOWS:
		return WORK
	if stung:
		return STING
	if context.in_direct_sun():
		return SUN
	return HOT_DAY if context.thirst_factor > 1.0 else &""


func _hunger() -> StringName:
	if context != null and context.swimming:
		return SEA
	if working:
		return WORK
	return HEAL if mends() else &""


# `falls_by`: points a second, 0 while it does not fall. A job is why only when it takes something itself: more
# than the insects and a low Ánimo take meanwhile.
func _energy(mark: MeterTrend.Mark, falls_by: float, still_s: float) -> StringName:
	if mark == MeterTrend.Mark.DOWN or mark == MeterTrend.Mark.DOWN_FAST:
		if move == MovementStep.Move.SWIM or move == MovementStep.Move.DIVE:
			return SWIM
		if move == MovementStep.Move.RUN:
			return RUN
		var tier: AnimoTier = meters.animo_tier_data()
		var sad: float = tier.energy_per_s if tier != null and meters.energy > tier.energy_floor else 0.0
		var bugs: float = bites.get(DataEnums.Meter.ENERGY, 0.0)
		if working and falls_by > bugs + sad + WORK_ENERGY_SHOWS:
			return WORK
		if bugs > 0.0:
			return BUGS
		return SAD if sad > 0.0 else &""
	if context == null or context.at_sea or meters.energy >= SurvivalMeters.MAX_ENERGY - AT_CAP:
		return &""
	var stopped: bool = context.still and still_s >= meters.tuning.breather_delay_s
	var breath_cap: float = minf(meters.tuning.breather_energy_cap, meters.energy_cap())
	if mark == MeterTrend.Mark.UP:
		return BREATH if stopped and meters.energy <= breath_cap + AT_CAP else &""
	if meters.hunger <= 0.0 and meters.energy >= meters.energy_cap() - AT_CAP:
		return EMPTY
	if not stopped or meters.energy > MeterBar.WARN_LOW or meters.energy < breath_cap - AT_CAP:
		return &""
	return EAT_OR_SLEEP if may_sleep else EAT


func _morale(mark: MeterTrend.Mark, falls: bool) -> StringName:
	if falls:
		if context != null and context.downed_morale_drain_per_s > 0.0:
			return FALLEN
		if bites.get(DataEnums.Meter.MORALE, 0.0) > 0.0:
			return BUGS
		var sinks: StringName = _strongest_aura(-1.0)
		if sinks != &"":
			return sinks
		return ALONE if alone_in_the_dark() else &""
	return _strongest_aura(1.0) if mark == MeterTrend.Mark.UP else &""


func _heat() -> StringName:
	if context == null:
		return &""
	if context.midday and context.in_direct_sun():
		return SUN
	return FIRE if by_the_fire else &""


# The aura in range that moves Ánimo the most the way of `sign` (1 up, -1 down), as a word's key.
func _strongest_aura(sign_of: float) -> StringName:
	if auras == null:
		return &""
	var best: AnimoAura = null
	for aura_id: StringName in auras.ids:
		var aura := AnimoAuraTable.standard().aura(aura_id)
		if aura != null and aura.morale_per_s * sign_of > 0.0 and (best == null or absf(aura.morale_per_s) > absf(best.morale_per_s)):
			best = aura
	return StringName(AURA + best.id) if best != null else &""


## What the clouds of insects on `body` take by the second, by meter: each with the body inside it, out of the
## water, and with no lit fire's smoke between them (GasCloud.bitten's own test, on every peer).
static func bites_on(body: PlayerBody) -> Dictionary[int, float]:
	var takes: Dictionary[int, float] = {}
	if TerrainQuery.is_water(body.terrain.terrain_at(body.cell())):
		return takes
	for node: Node in body.get_tree().get_nodes_in_group(Creature.GROUP):
		var creature := node as Creature
		if creature == null or creature.data == null or creature.data.aura_effects.is_empty():
			continue
		if creature.global_position.distance_to(body.global_position) > creature.data.area_radius_tiles * PlayerBody.TILE_SIZE:
			continue
		if GasCloud.smoked_off(creature.data) and _in_a_fires_light(body):
			continue
		for effect: EffectData in creature.data.aura_effects:
			if effect != null and effect.kind == EffectData.Kind.METER_ADD and effect.amount < 0.0:
				takes[effect.meter] = float(takes.get(effect.meter, 0.0)) - effect.amount
	return takes


# Whether a lit fire's light covers `body`, where its smoke keeps the insects off (CreatureWorld.fire_covering).
static func _in_a_fires_light(body: PlayerBody) -> bool:
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and fire.global_position.distance_to(body.global_position) < body.meters.tuning.company_radius_tiles * PlayerBody.TILE_SIZE:
			return true
	return false


# Whether the hour lets `body` lie down (RestKeeper.kind_for), wherever it stands.
static func _may_lie_down(body: PlayerBody) -> bool:
	if body.climate.phase == DataEnums.DayPhase.NIGHT:
		return true
	if body.climate.phase == DataEnums.DayPhase.DAY and RestTuning.standard().is_siesta_time(body.climate.time_of_day_s):
		return true
	return Objective.raft_waits(CoopSession.of(body))


# Whether a lit fire is near enough to be hot by at midday (FireHeat's own test).
static func _by_a_hot_fire(body: PlayerBody) -> bool:
	var numbers := CalderoTable.standard()
	if numbers == null or numbers.noon_heat_per_s <= 0.0:
		return false
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and fire.global_position.distance_to(body.global_position) <= numbers.noon_heat_tiles * PlayerBody.TILE_SIZE:
			return true
	return false

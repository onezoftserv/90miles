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
## el-resol: the same sun, through the clouds of the norte.
const GLARE: StringName = &"why_glare"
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
const MUSIC: StringName = &"why_music"
const SALT: StringName = &"why_salt"
const POISON: StringName = &"why_poison"
## Not what moves a meter but what would: these name what to do.
const EAT: StringName = &"why_eat"
const DRINK: StringName = &"why_drink"
const EAT_OR_SLEEP: StringName = &"why_eat_or_sleep"
const EMPTY: StringName = &"why_empty"
const ASHORE: StringName = &"why_ashore"
const WORDS: Array[StringName] = [SUN, GLARE, SEA, WORK, STING, HOT_DAY, SIESTA, HEAL, DROWN, STORM, DRY, STARVED, RUN, SWIM, BREATH, SAD, BUGS, ALONE, FALLEN, FIRE, MUSIC, SALT, POISON, EAT, DRINK, EAT_OR_SLEEP, EMPTY, ASHORE]
const ADVICE: Array[StringName] = [EAT, DRINK, EAT_OR_SLEEP, EMPTY, ASHORE]
## In front of an aura's id: its word is the aura's own.
const AURA: String = "aura:"
## Health this far under its most, or more, before the row says what keeps it there.
const HURT_POINTS: float = 10.0
## Something more than the place, the hour and a sting is why when Sed falls this many times as fast as they
## alone would have it: a job that costs thirst, a poison, or sea water drunk.
const WORK_SHOWS: float = 1.4
## The most that a poison takes off Sed, as a share of the rest: what falls faster yet is the sea water's.
const POISON_MOST: float = 2.1
## What the place, or the job, takes is said before a poison when it is more than this many times what the poison takes: where they are
## even, as in plain sun, the poison is the news.
const PLACE_OVER_POISON: float = 1.2
## Thirst, hunger and the hurricane are why Salud falls while it falls no more than this many times as fast as they do.
const HEALTH_SHARE: float = 2.0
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
## The Sed that job takes, points a second (the raft's site), and whether it costs energy.
var job_thirst_per_s: float = 0.0
var tiring_work: bool = false
## Whether the poison on the body can be what dries it: the host knows which do, any other peer takes it that it is.
var poison_dries: bool = true
## What the insects on the body take, points a second (above 0) by DataEnums.Meter: the mosquitoes' energy and
## Ánimo, the sand flies' Ánimo alone.
var bites: Dictionary[int, float] = {}
var by_the_fire: bool = false
## Whether the body stays up with no strength left (a life vest): it never drowns.
var floats: bool = false
## Whether the body lies in a siesta, which takes its own Sed.
var in_a_siesta: bool = false
## Whether it lies down to rest, and whether that heals it now out of the stomach (RestKeeper._heal).
var lies_down: bool = false
var heals_lying: bool = false
## Whether this peer knows how fast its time goes: while everybody rests the host alone runs the world faster, and
## what the body is losing by the second looks like many times what it is on any other screen.
var pace_known: bool = true
## The song that body hears that lifts Ánimo the most, or null.
var song: SaborSong = null
## Whether the hour lets the body lie down at all: at night, at siesta time, while the hurricane blows, or while a
## built raft waits.
var may_sleep: bool = true
## el-resol: whether the norte's clouds hide the sun, which burns through them all the same.
var clouded: bool = false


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
	var job: RecipeData = _job_of(body, task) if look.working else null
	look.job_thirst_per_s = job.work_thirst_per_s if job != null else 0.0
	look.tiring_work = job != null and job.work_energy_per_s > 0.0
	var hosts: bool = _hosts(body)
	look.poison_dries = not hosts or of_meters.drain_boost(DataEnums.Meter.THIRST) > 1.0
	look.bites = bites_on(body)
	look.by_the_fire = _by_a_hot_fire(body)
	look.in_a_siesta = body.rest_state == PlayerBody.REST_SIESTA
	look.lies_down = body.rest_state != 0 and body.rest_state != PlayerBody.REST_TABLE
	look.pace_known = body.rest_state == 0 or hosts
	look.heals_lying = (look.in_a_siesta or body.rest_state == PlayerBody.REST_SLEEP) and of_meters.health < of_meters.health_max and of_meters.hunger > RestTuning.standard().heal_hunger_min
	look.song = Sabor.heard_by(body)
	look.floats = Equipo.has_capability(body, DataEnums.Capability.FLOAT_AT_ZERO_ENERGY)
	# Asked only of a tired body: nobody else is told to sleep.
	look.may_sleep = of_meters.energy > MeterBar.WARN_LOW or _may_lie_down(body)
	var session := CoopSession.of(body)
	look.clouded = session != null and session.sky != null and NorteTuning.standard().clouds(session.sky.norte)
	return look


## The word's key for `meter`, whose row shows `mark`, or "" with nothing to say. `rate`: what it moves by,
## points a second (below 0 a fall). `still_s`: how long the body has stood with its hands off, seconds.
func reason(meter: DataEnums.Meter, mark: MeterTrend.Mark, rate: float = 0.0, still_s: float = 0.0) -> StringName:
	if meters == null or meters.dead or meters.downed or meters.last_stand:
		return &""
	var falls: bool = mark == MeterTrend.Mark.DOWN or mark == MeterTrend.Mark.DOWN_FAST
	match meter:
		DataEnums.Meter.HEALTH:
			return _health(mark, -rate if falls else 0.0)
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
	return context != null and context.alone_in_the_dark()


# `falls_by`: points a second. Thirst, hunger and the hurricane each take a known share: where Salud goes much faster
# than that, something bigger does it (a wound or a poison, whose own row says so, or jellyfish) and theirs is not the word.
func _health(mark: MeterTrend.Mark, falls_by: float) -> StringName:
	if mark == MeterTrend.Mark.DOWN or mark == MeterTrend.Mark.DOWN_FAST:
		if context != null and context.at_sea and context.in_water and not floats and meters.energy <= SurvivalMeters.EMPTY_EPSILON:
			return DROWN
		if meters.thirst <= 0.0:
			return _if_most(DRY, meters.tuning.dry_health_per_s, falls_by)
		if context != null and context.storm_harm_per_s > 0.0:
			return _if_most(STORM, context.storm_harm_per_s, falls_by)
		return _if_most(STARVED, meters.tuning.starving_health_per_s, falls_by) if meters.hunger <= 0.0 else &""
	if mark == MeterTrend.Mark.UP:
		return HEAL
	return mend_wants()


# `key` where what it `takes` is at least half of all that goes.
func _if_most(key: StringName, takes: float, falls_by: float) -> StringName:
	return &"" if pace_known and falls_by > takes * HEALTH_SHARE else key


# `falls_by`: points a second. What the place, the hour and a sting take is known on every peer; what a poison
# or a glass of sea water take on top is the host's, so it is told by how much faster Sed falls. (The HUD waits
# for the rate to settle before it says either: a rate remembers where the body has just been.)
func _thirst(falls_by: float) -> StringName:
	if context == null:
		return &""
	var stung: bool = meters.has_status(DataEnums.Status.STUNG)
	var ordinary: float = SurvivalRules.thirst_drain(context, meters.tuning) * (meters.tuning.stung_thirst_factor if stung else 1.0) * meters.world_drain_factor * meters.thirst_boost_factor
	if in_a_siesta:
		ordinary += RestTuning.standard().siesta_thirst_per_s
	if pace_known and falls_by > ordinary * WORK_SHOWS:
		# What the job takes is known too, and it hides neither the salt nor a poison that takes about as much or more.
		if job_thirst_per_s > 0.0 and falls_by <= (ordinary + job_thirst_per_s) * WORK_SHOWS:
			return WORK
		falls_by -= job_thirst_per_s
		if not poison_dries or not meters.has_status(DataEnums.Status.POISON) or falls_by > ordinary * POISON_MOST:
			return SALT
		if job_thirst_per_s > (falls_by - ordinary) * PLACE_OVER_POISON:
			return WORK
		# Swimming, or the sun of a scorching day, may still take clearly more than the poison does.
		var at_rest := MeterContext.new()
		at_rest.phase = context.phase
		at_rest.lone = context.lone
		at_rest.shaded = true
		var place: float = SurvivalRules.thirst_drain(context, meters.tuning) / maxf(SurvivalRules.thirst_drain(at_rest, meters.tuning), 0.001)
		if (falls_by - ordinary) * PLACE_OVER_POISON >= ordinary * (1.0 - 1.0 / maxf(place, 1.0)):
			return POISON
	if context.swimming:
		return SEA
	if in_a_siesta:
		return SIESTA
	if context.in_direct_sun():
		return GLARE if clouded else SUN
	var hot: float = context.thirst_factor if context.phase != DataEnums.DayPhase.NIGHT else 1.0
	if hot > 1.0 and not (stung and hot <= meters.tuning.stung_thirst_factor):
		return HOT_DAY
	return STING if stung else &""


func _hunger() -> StringName:
	if context != null and context.swimming:
		return SEA
	if working:
		return WORK
	return HEAL if heals_lying or mends() else &""


# `falls_by`: points a second, 0 while it does not fall. A job is why only when it takes something itself, and no
# less than the insects or a low Ánimo take meanwhile.
func _energy(mark: MeterTrend.Mark, falls_by: float, still_s: float) -> StringName:
	if mark == MeterTrend.Mark.DOWN or mark == MeterTrend.Mark.DOWN_FAST:
		# In an island's water only moving costs; on a crossing, being in it does.
		if (move == MovementStep.Move.SWIM or move == MovementStep.Move.DIVE) and (context == null or context.at_sea or not context.still):
			return SWIM
		if move == MovementStep.Move.RUN:
			return RUN
		var tier: AnimoTier = meters.animo_tier_data()
		var sad: float = tier.energy_per_s if tier != null and meters.energy > tier.energy_floor else 0.0
		var bugs: float = bites.get(DataEnums.Meter.ENERGY, 0.0)
		var rest: float = falls_by - bugs - sad
		if tiring_work and rest > WORK_ENERGY_SHOWS and rest >= bugs * MeterTrend.SLACK:
			return WORK
		# Blows, a spear or a spade spend it a point at a time: nobody need be told, but it is not the insects.
		if pace_known and rest > maxf(bugs, sad):
			return &""
		if bugs > 0.0:
			return BUGS
		return SAD if sad > 0.0 else &""
	var tune: StringName = MUSIC if mark == MeterTrend.Mark.UP and song != null and song.energy_per_s > 0.0 and not lies_down else &""
	if context == null or context.at_sea or meters.energy >= SurvivalMeters.MAX_ENERGY - AT_CAP:
		return tune
	var stopped: bool = context.still and still_s >= meters.tuning.breather_delay_s
	var breath_cap: float = minf(meters.tuning.breather_energy_cap, meters.energy_cap())
	if mark == MeterTrend.Mark.UP:
		return BREATH if stopped and meters.energy <= breath_cap + AT_CAP else tune
	if meters.hunger <= 0.0 and meters.energy >= meters.energy_cap() - AT_CAP:
		return EMPTY
	if not stopped or meters.energy > MeterBar.WARN_LOW or meters.energy < breath_cap - AT_CAP:
		return &""
	return EAT_OR_SLEEP if may_sleep else EAT


func _morale(mark: MeterTrend.Mark, falls: bool) -> StringName:
	if falls:
		return _what_sinks_most()
	if mark != MeterTrend.Mark.UP:
		return &""
	var lifts: AnimoAura = _strongest_aura(1.0)
	if song != null and song.morale_per_s > (lifts.morale_per_s if lifts != null else 0.0):
		return MUSIC
	return _aura_key(lifts)


# Of all that takes Ánimo now, what takes the most of it.
func _what_sinks_most() -> StringName:
	var aura: AnimoAura = _strongest_aura(-1.0)
	var takes: Dictionary[StringName, float] = {
		FALLEN: context.downed_morale_drain_per_s if context != null else 0.0,
		BUGS: bites.get(DataEnums.Meter.MORALE, 0.0),
		ALONE: meters.tuning.morale_alone_night_per_s if alone_in_the_dark() else 0.0,
	}
	if aura != null:
		takes[_aura_key(aura)] = -aura.morale_per_s
	var worst: StringName = &""
	for key: StringName in takes:
		if takes[key] > float(takes.get(worst, 0.0)):
			worst = key
	return worst


func _heat() -> StringName:
	if context == null:
		return &""
	if context.midday and context.in_direct_sun():
		return GLARE if clouded else SUN
	return FIRE if by_the_fire else &""


# The aura in range that moves Ánimo the most the way of `sign_of` (1 up, -1 down), or null.
func _strongest_aura(sign_of: float) -> AnimoAura:
	if auras == null:
		return null
	var best: AnimoAura = null
	for aura_id: StringName in auras.ids:
		var aura := AnimoAuraTable.standard().aura(aura_id)
		if aura != null and aura.morale_per_s * sign_of > 0.0 and (best == null or absf(aura.morale_per_s) > absf(best.morale_per_s)):
			best = aura
	return best


# The word's key of `aura`, "" for none.
static func _aura_key(aura: AnimoAura) -> StringName:
	return StringName(AURA + aura.id) if aura != null else &""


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


# Whether `body` is looked at on the host, who knows all of it. A guest whose host has just gone knows no more than
# before: the line is asked nothing once it is closed.
static func _hosts(body: PlayerBody) -> bool:
	var line: MultiplayerPeer = body.multiplayer.multiplayer_peer
	return line != null and line.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and body.multiplayer.is_server()


# Whether a lit fire's light covers `body`, where its smoke keeps the insects off (CreatureWorld.fire_covering).
static func _in_a_fires_light(body: PlayerBody) -> bool:
	for node: Node in body.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and fire.global_position.distance_to(body.global_position) < body.meters.tuning.company_radius_tiles * PlayerBody.TILE_SIZE:
			return true
	return false


# What the hands of `body` make in `task`: the recipe at the bench, or that of the build that stands where they work.
# Null for anything else.
static func _job_of(body: PlayerBody, task: BodyTask) -> RecipeData:
	if task.prompt_id == BodyTask.BENCH:
		return body.crafter.recipe_for(task.recipe_id, false) if body.crafter != null else null
	var site := BuildSite.standing_at(body.get_tree(), task.stands_at)
	return site.recipe if site != null and task.is_on(site) else null


# Whether the hour and the sky let `body` lie down (RestKeeper.kind_for and what it refuses), wherever it stands.
static func _may_lie_down(body: PlayerBody) -> bool:
	if body.climate.phase == DataEnums.DayPhase.NIGHT:
		return true
	if body.climate.phase == DataEnums.DayPhase.DAY and RestTuning.standard().is_siesta_time(body.climate.time_of_day_s):
		return true
	var session := CoopSession.of(body)
	var storm := HurricaneKeeper.of(session)
	if storm != null and storm.is_blowing():
		return true
	return Objective.leaving_waits(session) and not (storm != null and storm.sea_closed())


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

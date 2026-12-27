class_name DangerMusic
extends Node
## danger-music: one per peer, under the run's HUD beside RunSounds. Each frame it reads state this
## peer already holds (the host's synced creature states, positions and crossing) and works out, here
## on this peer, whether a real threat is engaged and how near the patrol is; then it asks
## AudioManager for the level of the danger stem and of the patrol layer. It writes nothing to the
## session, its bodies, creatures or crossings, adds no synced property or RPC and draws none of the
## game's random numbers (which tune a run begins with is this peer's own dice, TuneTurns), so the
## music never changes the simulation and works the same solo and offline.
## - A threat (DangerMusicTuning): a creature in a `near_states` state within reach of the viewer,
##   a creature in an `island_states` state anywhere on the viewer's island, or, on a crossing, a
##   warned shark fin not yet shooed. The viewer is this peer's own player, or the teammate
##   they watch (EarSpot); one who is dead with nobody to watch, or gone, hears no danger.
## - DangerState holds the danger through gaps (the hold times), so the stem never flickers.
## - The patrol's march follows the nearest patrol boat in steps (`patrol_level`). que-la-musica-respire: with none in
##   reach it stays at its lowest if one is back within seconds, so a boat that comes and goes at the edge is one march.
## - que-la-musica-respire: a danger that has been far from the viewer for long is played softer (`danger_level`), and
##   in full again the moment something of it comes near.
## - la-banda: each stem is a whole piece of music now, in its own key and time, so one plays at a time: the
##   danger's over the patrol's (`patrol_level_in_danger` is 0). Over every other music of the run it is
##   their turn in the sound bank that decides (la-vitrola; the calm of the night is Vitrola's).
## - el-ambiente: the boss stem while a boss's bar shows for this peer (it replaces the danger and
##   patrol stems).
## - otra-conga: the danger and the patrol have more than one tune each, which take turns (TuneTurns). And while all
##   there is to fear is people who look for somebody, they are heard on tiptoe (`hunt_id`) in place of the danger's tune.
## - con-otra-melodia: what was after somebody on an island stays there: as they push off the danger is over at once, and
##   as they land the sea's is. Out there it ends as the fin goes (`sea_calm_after_s`), but not with the next one right
##   behind it (`sea_next_fin_s`), nor between two bites at whoever swims (`water_states`). The patrol is the coast
##   guard's cutter, which has the march from its call until it has passed or lost them.
## - And whoever walks as a crab is ashore, whomever they watched: the threats and the boats are those near the crab.
## A stem the sound bank does not have stays silent (AudioManager.set_music_level).

## How a threat stands to this peer's player: none, one somewhere on the island, one within reach.
enum Threat { NONE, FAR, NEAR }

const TILE_PX: float = 16.0
## The danger eases in steps of this much of its level.
const EASE_STEP: float = 0.05

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: DangerMusicTuning = null
## Where the levels go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
var state: DangerState = DangerState.new()
## otra-conga: whose turn it is among the danger's tunes, and among the patrol's marches.
var danger_turns := TuneTurns.new()
var patrol_turns := TuneTurns.new()

var _bound: bool = false
var _patrol_step: int = 0
# que-la-musica-respire: seconds since a boat was last in reach, and of danger with nothing near.
var _gone_s: float = 0.0
var _far_s: float = 0.0
var _near: Dictionary[StringName, bool] = {}
var _water: Dictionary[StringName, bool] = {}
var _island: Dictionary[StringName, bool] = {}
# otra-conga: whether the hunt has the danger's place, and the seconds since anything was last after somebody.
var _hunt: bool = false
var _after_s: float = INF
# con-otra-melodia: whether this player rode a crossing on the last step.
var _at_sea: bool = false


func _init() -> void:
	name = "DangerMusic"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	if _bound and tuning != null:
		_send(0.0, 0.0, 0.0)


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = load(DangerMusicTuning.STANDARD_PATH) as DangerMusicTuning
	_index_states()
	begin_with(-1)
	_start_calm()
	_at_sea = _riding() != null
	_bound = true
	step(0.0)


## otra-conga: which of its tunes the danger and the patrol begin with, for a check that wants to know; -1 for the dice.
func begin_with(first: int) -> void:
	danger_turns.begin(tuning.danger_tunes(), first)
	patrol_turns.begin(tuning.patrol_tunes(), first)


## One frame of reading.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session) or tuning == null:
		return
	var at_sea: bool = _riding() != null
	if at_sea != _at_sea:
		_at_sea = at_sea
		_start_calm()
	var threat: Threat = threat_kind()
	state.step(threat != Threat.NONE, delta, tuning, at_sea)
	_step_hunt(threat, delta)
	_far_s = 0.0 if threat == Threat.NEAR or not state.danger or _hunt else _far_s + delta
	_step_patrol(delta)
	var boss: bool = boss_near()
	var danger: float = 0.0 if boss else danger_level()
	var patrol: float = 0.0 if boss else patrol_level()
	danger_turns.step(_out(), danger > 0.0, delta)
	patrol_turns.step(_out(), patrol > 0.0, delta)
	_send(danger, patrol, tuning.boss_level if boss else 0.0, 0.0 if boss else hunt_level())


# As in the first moment of a run, but for whose turn it is among the tunes.
func _start_calm() -> void:
	state.reset()
	_patrol_step = 0
	_gone_s = 0.0
	_far_s = 0.0
	_hunt = false
	_after_s = INF


# otra-conga: to the danger's tune at once, and back on tiptoe only when nothing has been after anybody for a while. With
# nothing left to fear the one that plays goes on until the danger is over.
func _step_hunt(threat: Threat, delta: float) -> void:
	_after_s += delta
	if threat == Threat.NONE:
		return
	if pursued():
		_after_s = 0.0
		_hunt = false
	elif _after_s >= tuning.hunt_after_s:
		_hunt = not tuning.hunt_id.is_empty()


func _step_patrol(delta: float) -> void:
	var next: int = next_patrol_step(_patrol_step, patrol_raw(), tuning)
	_gone_s = 0.0 if next > 0 else _gone_s + delta
	_patrol_step = 1 if next == 0 and _patrol_step > 0 and _comes_back() else next


# que-la-musica-respire: whether a boat is heard again before the march has gone without one for `patrol_hold_s`. A march
# that no boat takes up again ends with its boat.
func _comes_back() -> bool:
	var body: PlayerBody = _viewer()
	return body != null and _riding() == null \
			and march_due(PatrolForecast.boats_of(session), _here(body), EarClock.world_s(tuning.patrol_hold_s - _gone_s), tuning)


## que-la-musica-respire: whether whoever stands at `at_px` begins to hear the march of one of `boats` in less than
## `within_s` seconds of the world: its lap brings it near, or it is over the horizon for long enough. Vitrola asks too.
static func march_due(boats: Array[Node], at_px: Vector2, within_s: float, numbers: DangerMusicTuning) -> bool:
	for node: Node in boats:
		var boat := node as Creature
		if boat == null or boat.data == null or boat.data.patrol == null:
			continue
		var horizon_s: float = PatrolForecast.seconds_to_horizon(boat, numbers.patrol_first_s(boat.data.patrol.horizon_warning_s))
		if horizon_s >= 0.0 and horizon_s < within_s:
			return true
		if PatrolForecast.seconds_to_reach(boat, at_px, numbers.patrol_first_tiles(), within_s) >= 0.0:
			return true
	return false


## The level asked of the danger stem now (0 to 1). que-la-musica-respire: with nothing near for `ease_after_s`, down to
## `ease_level` over `ease_over_s`.
func danger_level() -> float:
	if not state.danger or _hunt:
		return 0.0
	if _far_s <= tuning.ease_after_s:
		return tuning.danger_level
	var eased: float = minf((_far_s - tuning.ease_after_s) / maxf(tuning.ease_over_s, 0.001), 1.0)
	return snappedf(lerpf(tuning.danger_level, tuning.danger_level * tuning.ease_level, eased), EASE_STEP)


## otra-conga: the level asked of the hunt now (0 to 1). It is soft enough as it is and does not ease.
func hunt_level() -> float:
	return tuning.hunt_level if state.danger and _hunt else 0.0


## el-ambiente: whether a boss's bar shows for this peer's player now.
func boss_near() -> bool:
	if tuning.boss_id.is_empty() or _viewer() == null:
		return false
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion():
			continue
		var bar := creature.get_node_or_null(NodePath(String(BossBar.NODE_NAME))) as BossBar
		if bar != null and bar.shown:
			return true
	return false


## True while the danger stem plays.
func in_danger() -> bool:
	return state.danger


## Whether a real threat is engaged on this peer's player now.
func threat_now() -> bool:
	return threat_kind() != Threat.NONE


## The nearest kind of threat engaged on this peer's player now. otra-conga: one that is far is near to whoever stands in
## a boat's light; the light alone is none.
func threat_kind() -> Threat:
	if tuning == null or not is_instance_valid(session):
		return Threat.NONE
	var body: PlayerBody = _viewer()
	if body == null:
		return Threat.NONE
	var crossing: Crossing = _riding()
	if _fin_near(crossing):
		return Threat.NEAR
	var here: Vector2 = _here(body)
	var found: Threat = Threat.NONE
	var lit: bool = false
	var reach_px: float = (tuning.disengage_tiles if state.danger else tuning.engage_tiles) * TILE_PX
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.data == null:
			continue
		var key: StringName = key_of(creature)
		var away_px: float = creature.global_position.distance_to(here)
		if _hunts(key, crossing) and away_px <= reach_px:
			return Threat.NEAR
		if crossing == null and _island.has(key):
			if away_px <= tuning.ease_beyond_tiles * TILE_PX:
				return Threat.NEAR
			found = Threat.FAR
		lit = lit or crossing == null and in_light(creature, body)
	return Threat.NEAR if lit and found == Threat.FAR else found


## otra-conga: whether something is after somebody now: a beast, a chase, a capture. Whoever looks (`search_states`) is
## after nobody yet. And no guard keeps anybody in sight from as far as `ease_beyond_tiles`, so one who has somebody
## (`sight_states`) farther off than that is after a friend, and for this player there is only the search. But it is no
## search to whoever the guards hold, nor to anybody while a friend can still be freed, nor to whoever a boat's light is on.
func pursued() -> bool:
	var body: PlayerBody = _viewer()
	if body == null:
		return false
	if body.captive or _somebody_to_free():
		return true
	var crossing: Crossing = _riding()
	if _fin_near(crossing):
		return true
	var here: Vector2 = _here(body)
	var reach_px: float = (tuning.disengage_tiles if state.danger else tuning.engage_tiles) * TILE_PX
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.data == null:
			continue
		if crossing == null and in_light(creature, body):
			return true
		var key: StringName = key_of(creature)
		if tuning.search_states.has(key):
			continue
		var away_px: float = creature.global_position.distance_to(here)
		if _hunts(key, crossing) and away_px <= reach_px:
			return true
		if crossing == null and _island.has(key) and (away_px <= tuning.ease_beyond_tiles * TILE_PX or not tuning.sight_states.has(key)):
			return true
	return false


## otra-conga: whether `boat` has its light on `body` in plain view, by what every peer holds. Whom a docked boat's light
## follows is known to the host alone, and its state says only that it is docked.
static func in_light(boat: Creature, body: PlayerBody) -> bool:
	if not boat.light_on or not boat.is_patrol() or body.stealth_state != MovementStep.Stealth.VISIBLE:
		return false
	return Searchlight.at_level(boat.data.patrol, boat.vigilance).is_lit(body.position / TILE_PX, boat.position / TILE_PX, boat.beam)


# otra-conga: whether the guards have a player whom a friend may still free, on the way to the dinghy or sitting in it: as
# the goal reads it that sends the others there (Objective.free_friend).
func _somebody_to_free() -> bool:
	for peer: int in session.peer_ids():
		var other: PlayerBody = session.body(peer)
		if other.can_be_freed() and not other.meters.dead and not session.is_dropped(peer):
			return true
	return false


## The key `creature`'s synced state is listed under ("NIGHT_RAID.MARCH"), read as every peer can.
static func key_of(creature: Creature) -> StringName:
	var state_name: StringName = &"NONE"
	if creature.brain != null:
		var names: Array[StringName] = creature.brain.names()
		if creature.state_id >= 0 and creature.state_id < names.size():
			state_name = names[creature.state_id]
	return DangerMusicTuning.state_key(creature.data.behavior, state_name)


## True while `crossing` has a warned shark fin that was not shooed and whose strike is not more
## than `shark_linger_s` behind. la-orilla-del-cangrejo: one that was killed is gone too, and so is the tiger that turned
## as the small shark that stood for her died; every peer reads both from what it draws.
static func shark_near(crossing: Crossing, numbers: DangerMusicTuning) -> bool:
	if crossing.plan == null:
		return false
	var sharks: CrossingSharks = CrossingSharks.of(crossing)
	for index: int in crossing.fins:
		if crossing.shooed.has(index):
			continue
		var seen: CrossingSharks.Shown = sharks.shown(index) if sharks != null else null
		if seen != null and (seen.felled or seen.driven):
			continue
		var beat: CrossingBeat = crossing.plan.beat_at(index)
		if beat != null and crossing.elapsed_s <= beat.time_s + numbers.shark_linger_s:
			return true
	return false


## con-otra-melodia: whether the next shark pass of `crossing` is warned within `sea_next_fin_s`, by the plan every peer has.
static func fin_due(crossing: Crossing, numbers: DangerMusicTuning) -> bool:
	if crossing.plan == null:
		return false
	for index: int in crossing.plan.events.size():
		var beat := crossing.plan.events[index] as CrossingBeat
		if beat.kind != CrossingBeat.Kind.SHARK_PASS or crossing.fins.has(index) or crossing.shooed.has(index) or crossing.elapsed_s >= beat.time_s:
			continue
		if beat.time_s - crossing.tuning.shark_lead_s - crossing.elapsed_s <= numbers.sea_next_fin_s:
			return true
	return false


# con-otra-melodia: whether a fin is after whoever rides `crossing`. One that is about to be warned starts no danger, and
# keeps one that plays: the tune would go again as soon as it was back.
func _fin_near(crossing: Crossing) -> bool:
	return crossing != null and (shark_near(crossing, tuning) or state.danger and fin_due(crossing, tuning))


# Whether a creature in the state `key` is after somebody. con-otra-melodia: at sea so is one that has bitten and only waits
# to bite again, while anybody is in the water.
func _hunts(key: StringName, crossing: Crossing) -> bool:
	return _near.has(key) or _water.has(key) and crossing != null and _somebody_in_water(crossing)


static func _somebody_in_water(crossing: Crossing) -> bool:
	for peer: int in crossing.peers():
		if crossing.rider_state(peer) == Crossing.Rider.IN_WATER:
			return true
	return false


## The patrol layer's raw level (0 to 1) from the nearest patrol boat: growing over the horizon
## warning, by distance while a boat is in sight, full while its squad's dinghy is out. con-otra-melodia: on a crossing,
## from its cutter.
func patrol_raw() -> float:
	var body: PlayerBody = _viewer()
	if body == null:
		return 0.0
	var crossing: Crossing = _riding()
	if crossing != null:
		return cutter_level(crossing, tuning)
	var here: Vector2 = _here(body)
	var loudest: float = 0.0
	for node: Node in session.entities.get_children():
		var boat := node as Creature
		if boat == null or boat.is_queued_for_deletion() or not boat.is_patrol():
			continue
		var tiles: float = boat.global_position.distance_to(here) / TILE_PX
		loudest = maxf(loudest, boat_level(boat.state_id, boat.squad_state, boat.route_t, boat.data.patrol.horizon_warning_s, tiles, tuning))
	return loudest


## con-otra-melodia: the raw level of the cutter of `crossing`, as this peer has its pass: growing through its call, full
## while it looks for them and while it chases, nothing the moment it has passed or lost them.
static func cutter_level(crossing: Crossing, numbers: DangerMusicTuning) -> float:
	var beat: CrossingBeat = crossing.cutter.beat(crossing)
	match crossing.cutter.phase(crossing):
		CrossingCutter.Phase.CALLED:
			var left: float = (beat.time_s - crossing.elapsed_s) / maxf(crossing.cutter.tuning.lead_s, 0.001)
			return numbers.patrol_cutter_level * clampf(1.0 - left, 0.0, 1.0)
		CrossingCutter.Phase.SWEEP, CrossingCutter.Phase.CHASE, CrossingCutter.Phase.CAUGHT:
			return numbers.patrol_cutter_level
	return 0.0


## One boat's raw level.
static func boat_level(boat_state: int, squad_state: int, clock_s: float, warning_s: float, distance_tiles: float, numbers: DangerMusicTuning) -> float:
	if squad_state != PatrolRoute.Squad.NONE:
		return numbers.patrol_squad_level
	match boat_state:
		PatrolRoute.State.HORIZON:
			return numbers.patrol_horizon_level * clampf(clock_s / warning_s, 0.0, 1.0) if warning_s > 0.0 else 0.0
		PatrolRoute.State.LAP, PatrolRoute.State.ANCHORED, PatrolRoute.State.ALERT_LOCK, PatrolRoute.State.ALERT_SEARCH, PatrolRoute.State.CHASE, PatrolRoute.State.DOCKED:
			return clampf(inverse_lerp(numbers.patrol_far_tiles, numbers.patrol_near_tiles, distance_tiles), 0.0, 1.0)
	return 0.0


## The step (0 to `patrol_steps`) the layer sits on after reading `raw`, from step `current`: it
## moves only when `raw` is more than the slack past the edge of the current step.
static func next_patrol_step(current: int, raw: float, numbers: DangerMusicTuning) -> int:
	var steps: int = maxi(numbers.patrol_steps, 1)
	var exact: float = clampf(raw, 0.0, 1.0) * steps
	if exact <= 0.0:
		return 0
	if exact > current + 0.5 + numbers.patrol_step_slack or exact < current - 0.5 - numbers.patrol_step_slack:
		return clampi(roundi(exact), 0, steps)
	return current


## The level asked of the patrol layer now (0 to 1).
func patrol_level() -> float:
	var level: float = float(_patrol_step) / float(maxi(tuning.patrol_steps, 1))
	return level * tuning.patrol_level_in_danger if state.danger else level


func _out() -> Node:
	return audio if audio != null else AudioManager


func _send(danger: float, patrol: float, boss: float, hunt: float = 0.0) -> void:
	var out: Node = _out()
	if not is_instance_valid(out) or not out.has_method(&"set_music_level"):
		return
	for id: StringName in danger_turns.tunes:
		out.call(&"set_music_level", id, danger if id == danger_turns.now() else 0.0)
	for id: StringName in patrol_turns.tunes:
		out.call(&"set_music_level", id, patrol if id == patrol_turns.now() else 0.0)
	out.call(&"set_music_level", tuning.hunt_id, hunt)
	out.call(&"set_music_level", tuning.boss_id, boss)


func _index_states() -> void:
	_near.clear()
	_water.clear()
	_island.clear()
	for key: StringName in tuning.near_states:
		_near[key] = true
	for key: StringName in tuning.water_states:
		_water[key] = true
	for key: StringName in tuning.island_states:
		_island[key] = true


# This peer's player while they can be in danger: alive and with a body.
func _viewer() -> PlayerBody:
	var body: PlayerBody = EarSpot.body(session, local_peer)
	if not is_instance_valid(body) or body.meters == null or body.meters.dead:
		return null
	return body


# Where `body`'s danger is measured from: a crab's own place while this peer's player walks as one.
func _here(body: PlayerBody) -> Vector2:
	var ear: Variant = EarSpot.at(session, local_peer)
	return ear as Vector2 if ear != null else body.global_position


# The live crossing this peer's player rides, or null (on an island, where a crab is too, whomever its player watched).
func _riding() -> Crossing:
	if EarSpot.as_crab(session, local_peer):
		return null
	var ear_peer: int = EarSpot.peer(session, local_peer)
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.finished and not crossing.is_queued_for_deletion() \
				and crossing.peers().has(ear_peer) and crossing.rider_state(ear_peer) != Crossing.Rider.DEAD:
			return crossing
	return null

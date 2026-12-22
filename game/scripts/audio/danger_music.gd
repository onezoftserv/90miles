class_name DangerMusic
extends Node
## danger-music: one per peer, under the run's HUD beside RunSounds. Each frame it reads state this
## peer already holds (the host's synced creature states, positions and crossing) and works out, here
## on this peer, whether a real threat is engaged and how near the patrol is; then it asks
## AudioManager for the level of the danger stem and of the patrol layer. It writes nothing to the
## session, its bodies, creatures or crossings, adds no synced property or RPC and draws no random
## number, so the music never changes the simulation and works the same solo and offline.
## - A threat (DangerMusicTuning): a creature in a `near_states` state within reach of the viewer,
##   a creature in an `island_states` state anywhere on the viewer's island, or, on a crossing, a
##   warned shark fin not yet shooed. The viewer is this peer's own player; one who is dead or gone
##   hears no danger.
## - DangerState holds the danger through gaps (the hold times), so the stem never flickers.
## - The patrol's march follows the nearest patrol boat in steps (`patrol_level`).
## - la-banda: each stem is a whole piece of music now, in its own key and time, so one plays at a time: the
##   danger's over the patrol's (`patrol_level_in_danger` is 0), and either over the calm of the night.
## - el-ambiente: the boss stem while a boss's bar shows for this peer (it replaces the danger and
##   patrol stems), and the calm bed only at night on an island when the tuning says so.
## A stem the sound bank does not have stays silent (AudioManager.set_music_level).

const TILE_PX: float = 16.0

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: DangerMusicTuning = null
## Where the levels go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
var state: DangerState = DangerState.new()
## el-ambiente: this peer's sky phase, read each frame; tests replace it.
var phase_source: Callable = func() -> DataEnums.DayPhase: return WeatherManager.phase()

var _bound: bool = false
var _patrol_step: int = 0
var _near: Dictionary[StringName, bool] = {}
var _island: Dictionary[StringName, bool] = {}


func _init() -> void:
	name = "DangerMusic"


func _process(delta: float) -> void:
	step(delta)


func _exit_tree() -> void:
	if _bound and tuning != null:
		_send(0.0, 0.0, 0.0, 0.0)


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = load(DangerMusicTuning.STANDARD_PATH) as DangerMusicTuning
	_index_states()
	state.reset()
	_patrol_step = 0
	_bound = true
	step(0.0)


## One frame of reading.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session) or tuning == null:
		return
	state.step(threat_now(), delta, tuning)
	_patrol_step = next_patrol_step(_patrol_step, patrol_raw(), tuning)
	var calm: float = tuning.calm_level_in_danger if state.danger else tuning.calm_level
	if tuning.calm_night_only and not calm_time() or patrol_level() > 0.0:
		calm = 0.0
	if boss_near():
		_send(0.0, 0.0, 0.0, tuning.boss_level)
	elif state.danger:
		_send(tuning.danger_level, patrol_level(), calm)
	else:
		_send(0.0, patrol_level(), calm)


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


## el-ambiente: whether the night-only calm bed may play: night, on an island.
func calm_time() -> bool:
	return phase_source.call() == DataEnums.DayPhase.NIGHT and _riding() == null


## True while the danger stem plays.
func in_danger() -> bool:
	return state.danger


## Whether a real threat is engaged on this peer's player now.
func threat_now() -> bool:
	if tuning == null or not is_instance_valid(session):
		return false
	var body: PlayerBody = _viewer()
	if body == null:
		return false
	var crossing: Crossing = _riding()
	if crossing != null and shark_near(crossing, tuning):
		return true
	var reach_px: float = (tuning.disengage_tiles if state.danger else tuning.engage_tiles) * TILE_PX
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.data == null:
			continue
		var key: StringName = key_of(creature)
		if crossing == null and _island.has(key):
			return true
		if _near.has(key) and creature.global_position.distance_to(body.global_position) <= reach_px:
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
## than `shark_linger_s` behind.
static func shark_near(crossing: Crossing, numbers: DangerMusicTuning) -> bool:
	if crossing.plan == null:
		return false
	for index: int in crossing.fins:
		if crossing.shooed.has(index):
			continue
		var beat: CrossingBeat = crossing.plan.beat_at(index)
		if beat != null and crossing.elapsed_s <= beat.time_s + numbers.shark_linger_s:
			return true
	return false


## The patrol layer's raw level (0 to 1) from the nearest patrol boat: growing over the horizon
## warning, by distance while a boat is in sight, full while its squad's dinghy is out.
func patrol_raw() -> float:
	var body: PlayerBody = _viewer()
	if body == null or _riding() != null:
		return 0.0
	var loudest: float = 0.0
	for node: Node in session.entities.get_children():
		var boat := node as Creature
		if boat == null or boat.is_queued_for_deletion() or not boat.is_patrol():
			continue
		var tiles: float = boat.global_position.distance_to(body.global_position) / TILE_PX
		loudest = maxf(loudest, boat_level(boat.state_id, boat.squad_state, boat.route_t, boat.data.patrol.horizon_warning_s, tiles, tuning))
	return loudest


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


func _send(danger: float, patrol: float, calm: float, boss: float = 0.0) -> void:
	var out: Node = audio if audio != null else AudioManager
	if not is_instance_valid(out) or not out.has_method(&"set_music_level"):
		return
	out.call(&"set_music_level", tuning.danger_id, danger)
	out.call(&"set_music_level", tuning.patrol_id, patrol)
	out.call(&"set_music_level", tuning.calm_id, calm)
	out.call(&"set_music_level", tuning.boss_id, boss)


func _index_states() -> void:
	_near.clear()
	_island.clear()
	for key: StringName in tuning.near_states:
		_near[key] = true
	for key: StringName in tuning.island_states:
		_island[key] = true


# This peer's player while they can be in danger: alive and with a body.
func _viewer() -> PlayerBody:
	var body: PlayerBody = session.body(local_peer)
	if not is_instance_valid(body) or body.meters == null or body.meters.dead:
		return null
	return body


# The live crossing this peer's player rides, or null (on an island).
func _riding() -> Crossing:
	for node: Node in session.get_children():
		var crossing := node as Crossing
		if crossing != null and not crossing.finished and not crossing.is_queued_for_deletion() \
				and crossing.peers().has(local_peer) and crossing.rider_state(local_peer) != Crossing.Rider.DEAD:
			return crossing
	return null

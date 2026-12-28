class_name PatrolRoute
extends CreatureBrain
## guardacostas-stealth decisions 2 and 9: the patrol boat's machine. The boat owns a clock that runs
## through its loop (HORIZON, then the LAP in sight, then AWAY) and pauses while it alerts. In its LAP
## it stands on PatrolLoop's pose for the lap time and its beam is the Searchlight's sweep. A spot
## (the PatrolWatch's meter, or the water rule), a smoke trigger or a noise stops it: ALERT_LOCK on a
## player the light follows while they are visible and within the searchlight's range, otherwise
## ALERT_SEARCH round the last known position (or the smoke or noise) for `alert_s`, then back to the
## LAP where it stopped. A squall (patrols_in_port) ends any alert and sends it AWAY at once; fog
## blinds the light and the water rule but not smoke or noise. Host only: writes route_t, beam,
## alert_serial and light_on on the Creature for the network group, and emits Creature.patrol_alerted.
## States are append-only: `state` is synced.
##
## guardacostas-capture design.md §1 and §3: a spot of a swimmer in deep water (the water rule, or the
## meter on a swimmer) starts a CHASE instead of a lock. The boat leaves its loop and closes through
## deep water (BoatChase); a haul makes the swimmer a captive aboard, and a dive, the shallows, a
## 10-tile gap or a landing break it into the plain search round where they were. While it searches
## after a chase the boat makes its way back to its loop, and it resumes its lap where it stopped.
##
## guardacostas-capture design.md §1, §4 and §6: an alert whose cause is on land (a player spotted on
## land, smoke or noise), raised while no squad is ashore on the island, DOCKs the boat instead. It
## stops where it is, its dinghy rows to the landing at `landing_speed_tiles_s`, and its squad of
## `squad_size` soldiers steps ashore and searches by the boat's SquadPlan. While docked, the light
## follows a player it sees and otherwise sweeps round the squad's last known position, and a spot
## updates that position instead of starting a chase. The squad leaves when the plan says so: the
## soldiers walk back, the dinghy rows out with its captives, and the boat resumes its lap.
##
## la-lancha-de-las-seis (PatrolData.passes_by): a boat that passes by loops with the day. Its clock is
## the time since its pass hour on the sky's clock, so it is on the horizon at that hour, laps once and
## is away until the next day; entered or back from port inside its lap, it misses that pass. It never
## alerts: whatever would raise an alert is a report instead (`_report`), and away it sees no launch.
##
## la-chalupa: players may steal a searching squad's beached dinghy (`lose_dinghy`). The squad heads back,
## goes aboard with no row, and the boat lands no squad again on that island (no dock, no sweep).
##
## el-chapuzon (guardacostas-stealth "A boat at anchor"): the patrol that stops. The island's keeper
## (Chapuzon) may anchor a boat on its LAP (`anchor`): ANCHORED is in sight and no alert; the boat holds
## its place, its clock stands, it sweeps nothing and keeps no water watch (its crew swims, and the keeper
## sees for it). Smoke, noise, a flare, a seen launch or the crew's alarm (`crew_alarm`) weigh the anchor
## first (`weigh_anchor`, back to the LAP where it stopped) and are then answered as on the lap; a squall
## sends it to port as from any state.
##
## te-llevan-preso (guardacostas-stealth "The launch waits for the scene"): while the captain's scene plays, the boat
## that has anybody it caught lies where it is: no lap, no squall, no hand-over. Its squad's own business goes on.
## hasta-la-lancha: so does the one that a friend taken before still sits on.

enum State {
	AWAY,
	HORIZON,
	LAP,
	ALERT_LOCK,
	ALERT_SEARCH,
	CHASE,
	DOCKED,
	ANCHORED,
}

## The squad's dinghy (Creature.squad_state, synced). Append-only.
enum Squad {
	NONE,
	ROWING_IN,
	ASHORE,
	ROWING_OUT,
}

## Which of the squad's call lists a call comes from (Creature.squad_call, synced). Append-only.
enum Call {
	LAND,
	SPOT,
	LEAVE,
}

## Host: a player was captured by this boat or its squad (the session's capture rules listen).
signal captured(body: PlayerBody)
## Host: the squad rowed out (or the boat left sight) with `captives`, whose secret items go on
## `landing_px`; the session's capture keeper takes them, unless the whole party is caught.
signal rowed_out(captives: Array[PlayerBody], landing_px: Vector2)
## Host, la-lancha-de-las-seis: a boat that passes by reported a sighting (`cause` as an alert's, at
## `at_px`): at most once a pass. Its report flag is already set.
signal reported(cause: StringName, at_px: Vector2)

const EPSILON: float = 0.000001
const TILE: float = 16.0
## How often a boat in sight looks at the fires.
const SMOKE_CHECK_S: float = 1.0
## How far ahead of the boat the facing looks, in seconds of its lap.
const FACING_LOOKAHEAD_S: float = 0.1
## sin-brincos: a heading this near the one it has (half a degree) is no turn.
const LEAST_TURN: float = 0.01
## Tiles per second a boat off its loop (after a chase) makes its way back while it searches.
const RETURN_SPEED_TILES_S: float = 3.0

## The boat's seconds into its loop. Pauses during an alert.
var clock_s: float = 0.0
## The player the light follows in ALERT_LOCK, else null.
var locked: PlayerBody = null
## The swimmer the boat chases in CHASE, else null.
var chased: PlayerBody = null
## The swimmers hauled aboard (captives aboard), in the order they were hauled.
var aboard: Array[PlayerBody] = []
# sin-gasolina: seconds since the last of them was hauled aboard.
var _aboard_s: float = 0.0
# atencion-atencion: somebody hauled aboard was taken since the boat last called an alert off.
var _took: bool = false
## The squad's plan while it is ashore, else null.
var plan: SquadPlan = null
## The squad's soldiers ashore, in squad order.
var soldiers: Array[Creature] = []
## The captives sitting in the dinghy on the landing beach.
var seated: Array[PlayerBody] = []
var member_index: int = 0
var member_count: int = 1
## los-cuatro: whether this boat sweeps at the vigilance's sweep level. The island's own boats do; the
## extra boats a bigger party brings (Patrol count: one more per 2 players) never do. Host only.
var sweeps: bool = true

var _creature: Creature = null
var _world: CreatureWorld = null
var _patrol: PatrolData = null
var _loop: PatrolLoop = null
var _triggers: PatrolTriggers = null
var _light: Searchlight = null
var _search_light: Searchlight = null
var _built: bool = false
var _period_s: float = 0.0
var _phase: PatrolLoop.Phase = PatrolLoop.Phase.AWAY
var _in_port: bool = false
## After a squall: seconds this boat stays out of sight before its clock restarts at 0 (its horizon).
var _restart_wait_s: float = 0.0
var _search_s: float = 0.0
var _smoke_s: float = 0.0
# las-rarezas: the puffs (WorldEvents.puff_count) this boat has already looked at.
var _puffs_seen: int = 0
var _aim_px: Vector2 = Vector2.ZERO
var _chase: BoatChase = null
var _leaving: bool = false
var _row_s: float = 0.0
var _row_total_s: float = 0.0
var _pending_last_known: Vector2i = SquadPlan.NO_CELL
# bengala: the flares this boat already went to look at, by instance id.
var _decoys_seen: Dictionary[int, bool] = {}
# la-vigilancia: the island's vigilance reached the sweep level and this boat has not swept yet.
var _sweep_due: bool = false
var _swept: bool = false
# Why the boat docked (its alert's cause): a sweep's squad combs the hiding places.
var _dock_cause: StringName = &""
## por-que-vinieron: what began the alert the boat is on, or was on last (a PatrolData.ALERT_CAUSES id;
## empty before the first). A later spot in the same alert does not change it: it is what brought them.
var brought_by: StringName = &""
# la-humareda: where the alert it docked for was raised (a smoke alert's fire), in pixels.
var _dock_px: Vector2 = Vector2.INF
# la-lancha-de-las-seis: a boat that passes by missed this pass (entered or back from port inside its
# lap), and whether it already reported in this pass.
var _pass_missed: bool = false
var _reported: bool = false
# otro-nombrete: the instance ids of the players counted as seen in this alert.
var _seen: PackedInt64Array = []
# te-llevan-preso: the scene that plays is about somebody this boat has.
var _in_the_scene: bool = false
# hasta-la-lancha: whoever it took away and still has on its deck: until it is out of sight, or they are set ashore.
var _on_deck: Array[PlayerBody] = []


func names() -> Array[StringName]:
	return [&"AWAY", &"HORIZON", &"LAP", &"ALERT_LOCK", &"ALERT_SEARCH", &"CHASE", &"DOCKED", &"ANCHORED"]


## True for a state in which the boat is alerting (its clock paused). Every peer reads the synced
## `state_id` through this, so a client's look and view agree with the host's brain.
static func is_alert_state(value: int) -> bool:
	return value == State.ALERT_LOCK or value == State.ALERT_SEARCH or value == State.CHASE or value == State.DOCKED


## True for a state in which the boat is in sight: its lap, at anchor (el-chapuzon) or an alert.
static func is_in_sight_state(value: int) -> bool:
	return value == State.LAP or value == State.ANCHORED or is_alert_state(value)


## Boat `index` of `count` on its island's loop: its clock starts that far behind boat 0's, so the
## horizon warnings are spread evenly (PatrolLoop.boat_clock at world time 0).
func set_member(creature: Creature, index: int, count: int) -> void:
	member_index = index
	member_count = maxi(count, 1)
	if creature.data != null and creature.data.patrol != null:
		var period: float = PatrolLoop.period_s(creature.data.patrol, PatrolLoop.experiencia_level())
		clock_s = PatrolLoop.boat_clock(0.0, member_index, member_count, period)


## Puts the loop clock at `seconds` (a test).
func set_clock(seconds: float) -> void:
	clock_s = seconds


## la-moto: whether a patrol of `data` is on duty in `phase`: always when its data names no active
## phases, otherwise in those phases only (the jet-ski by day). Off duty it stays in port, as in a
## squall: out of sight, and no launch is seen.
static func on_duty(data: CreatureData, phase: DataEnums.DayPhase) -> bool:
	return data == null or data.active_phases.is_empty() or data.active_phases.has(phase)


## True while the boat is in sight: its lap or an alert.
func in_sight() -> bool:
	return is_in_sight_state(state)


func enter(new_state: int) -> void:
	super(new_state)
	if not alerting():
		_seen.clear()


## True while the boat is alerting.
func alerting() -> bool:
	return is_alert_state(state)


## Seconds of the search left; 0 outside ALERT_SEARCH.
func search_left_s() -> float:
	if state != State.ALERT_SEARCH or _patrol == null:
		return 0.0
	return maxf(_patrol.alert_s - _search_s, 0.0)


## Where the boat stands on its loop at its clock now, in pixels (where it resumes its lap).
func lap_pose_px() -> Vector2:
	if _loop == null or _patrol == null:
		return Vector2.ZERO
	return _loop.pose_px(PatrolLoop.lap_time(clock_s, _patrol.horizon_warning_s))


## Whether the boat's light covers `point_px` now (the light on, the range and the cone).
func lights(point_px: Vector2) -> bool:
	if _creature == null or not _creature.light_on or _light == null:
		return false
	return _light.is_lit(point_px / TILE, _creature.position / TILE, _creature.beam)


## The spot meter or the water rule spotted `body`: a new alert locked on them. While the boat is locked
## on someone, a spot of ANOTHER player is still reported (one `patrol_alerted` at their position and the
## next loudhailer line) but the lock, the clock and the timers stay as they are; the locked player is
## not reported again (the same player must not be reported every tick). Ignored out of sight.
func spot(body: PlayerBody, cause: StringName) -> void:
	if _creature == null or not in_sight() or aboard.has(body) or body.captive:
		return
	# bengala: while a flare this boat went for burns, it looks there and spots nobody.
	if decoyed():
		return
	note_seen(body)
	if state == State.DOCKED:
		_docked_spot(body, cause)
		return
	if state == State.ALERT_LOCK or state == State.CHASE:
		if body != locked and body != chased:
			_call_out(cause)
			_creature.patrol_alerted.emit(cause, body.global_position)
		return
	_respond(cause, body)


## otro-nombrete, host: the boat or a soldier of its squad laid eyes on `body`, which their nickname may count:
## once an alert (once a pass, for a boat that only passes by), however many look and however long.
func note_seen(body: PlayerBody) -> void:
	if _patrol.passes_by and _reported:
		return
	if not _seen.has(body.get_instance_id()):
		_seen.append(body.get_instance_id())
		Fechorias.tally(body, Fechorias.Deed.SEEN)


## island-pressure D5 (guardacostas-stealth "A seen launch is a spot"): LaunchSight saw `body` launch.
## A boat out of sight (away or on the horizon) first comes onto its lap at the loop point nearest the
## starter, so its dinghy rows from the loop and not from off the map; then the launch is a spot on
## land, cause `launch`, as any other: it docks and lands the squad when it can, otherwise it locks on.
## A boat already alerting (docked, locked, searching) takes it as its own spot rule says.
func launch_seen(body: PlayerBody) -> void:
	if _creature == null or _loop == null or _patrol == null or body == null or not is_instance_valid(body):
		return
	# la-moto: off duty, the patrol is in port and sees nothing.
	if _world != null and not on_duty(_creature.data, _world.phase):
		return
	# la-lancha-de-las-seis: a boat that passes by is not about when away; it never comes to look.
	if _patrol.passes_by and not in_sight():
		return
	if not in_sight():
		_restart_wait_s = 0.0
		_in_port = false
		clock_s = _patrol.horizon_warning_s + _nearest_lap_time(body.global_position)
		_follow_loop()
		_creature.state_id = state
	spot(body, &"launch")


# Seconds into the lap at which the loop passes nearest `point_px`.
func _nearest_lap_time(point_px: Vector2) -> float:
	var point: Vector2 = point_px / TILE
	var best: int = 0
	for i: int in _loop.samples.size():
		if _loop.samples[i].distance_squared_to(point) < _loop.samples[best].distance_squared_to(point):
			best = i
	var along: float = 0.0
	for i: int in best:
		along += _loop.samples[i].distance_to(_loop.samples[i + 1])
	var speed: float = _loop.speed_tiles_s()
	var along_s: float = along / speed if speed > 0.0 else 0.0
	return clampf(along_s, 0.0, maxf(_loop.lap_s - EPSILON * 10.0, 0.0))


## The lock breaks: the boat searches round the last known position.
func forget_lock() -> void:
	if state != State.ALERT_LOCK:
		return
	locked = null
	_search_s = 0.0
	enter(State.ALERT_SEARCH)
	_creature.state_id = state


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_creature = creature
	_world = world
	if not _build(creature, world):
		return
	_watch_vigilance()
	_forget_the_gone()
	var weather: WeatherData = world.weather()
	if _waits_for_the_scene():
		if squad_ashore():
			_tick_docked(delta, weather, false)
		_publish(weather)
		return
	_hand_over_hauled(delta)
	# la-moto: a patrol off duty in this phase (its data's active phases) stays in port as in a squall.
	var in_port: bool = weather.patrols_in_port or not on_duty(creature.data, world.phase)
	if in_port and squad_ashore():
		# A squall recalls the squad: the boat waits for it before it leaves sight.
		_tick_docked(delta, weather, true)
		_publish(weather)
		return
	if in_port:
		if not _in_port:
			_in_port = true
			locked = null
			_drop_chase()
			_leave_with_aboard()
			_restart_wait_s = 0.0
		enter(State.AWAY)
		_park()
		_publish(weather)
		return
	if _in_port:
		_in_port = false
		if _patrol.passes_by:
			# la-lancha-de-las-seis: back inside its lap, a boat that passes by misses this pass.
			_pass_missed = _in_lap(_pass_clock())
		else:
			# Boat k stays out of sight for k * period / count, then starts at clock 0 with its own
			# horizon warning: the boats stay evenly spaced and none comes into sight unannounced.
			_restart_wait_s = _period_s * float(member_index) / float(member_count)
			clock_s = 0.0
			_phase = PatrolLoop.Phase.AWAY
	if _restart_wait_s > 0.0:
		_restart_wait_s -= delta
		if _restart_wait_s > 0.0:
			enter(State.AWAY)
			_park()
			_publish(weather)
			return
		_restart_wait_s = 0.0
	if alerting():
		_tick_alert(delta, weather)
	elif state == State.ANCHORED:
		# el-chapuzon: at anchor the boat holds its place and facing, and its clock stands.
		pass
	else:
		if _patrol.passes_by:
			_tick_pass()
		else:
			clock_s = fposmod(clock_s + delta, _period_s)
		_follow_loop()
		_try_sweep()
	if in_sight():
		_watch_water(weather)
		_watch_smoke(delta)
		_watch_decoy(weather)
	_publish(weather)


# te-llevan-preso: whether the captain's scene plays before the island and is about somebody this boat has: it hauled
# them aboard, or its squad leads them, sits with them in the dinghy or has rowed them out to it since it began.
# hasta-la-lancha: or before it, and they are still on its deck.
func _waits_for_the_scene() -> bool:
	var session := CoopSession.of(_creature)
	if session == null or session.capture == null or not session.capture.plays_ashore():
		_in_the_scene = false
		return false
	_in_the_scene = _in_the_scene or not aboard.is_empty() or not seated.is_empty() or not _on_deck.is_empty() or soldiers.any(func(soldier: Creature) -> bool:
		return is_instance_valid(soldier) and (soldier.brain as SearchCapture).escorting != null)
	return _in_the_scene


# hasta-la-lancha: `gone` have just been handed to the capture keeper: whoever it took, and not into the scene, sits on
# this boat's deck from here on.
func _keep_on_deck(gone: Array[PlayerBody]) -> void:
	for body: PlayerBody in gone:
		if is_instance_valid(body) and body.taken and not _on_deck.has(body):
			_on_deck.append(body)


# hasta-la-lancha: out of sight it has put them down somewhere: nobody sits on its deck when it comes round again.
func _forget_the_gone() -> void:
	if not in_sight():
		_on_deck.clear()
	for i: int in range(_on_deck.size() - 1, -1, -1):
		if not is_instance_valid(_on_deck[i]) or not _on_deck[i].taken:
			_on_deck.remove_at(i)


# --- the vigilance (la-vigilancia) ----------------------------------------------------------------

## The island's vigilance level this boat runs at (Creature.vigilance, synced); 0 before its first tick.
func vigilance() -> int:
	return _creature.vigilance if _creature != null else 0


# The level follows the party's stay on the island (PatrolData.vigil_level of the world's stay_s and
# island_age_s). A new level sets the light's reach and the loop's period at once; a boat whose clock
# is past the shorter period (out of sight, away) starts its horizon warning now, so it never comes
# into sight unannounced.
func _watch_vigilance() -> void:
	var level: int = _patrol.vigil_level(_world.stay_s, _world.island_age_s)
	if level == _creature.vigilance and _light.range_tiles == _patrol.vigil_range_tiles(level):
		return
	_creature.vigilance = level
	_light.range_tiles = _patrol.vigil_range_tiles(level)
	_search_light.range_tiles = _light.range_tiles
	_period_s = _patrol.vigil_period_s(level, PatrolLoop.period_s(_patrol, PatrolLoop.experiencia_level()))
	if clock_s >= _period_s:
		clock_s = 0.0
	if sweeps and _patrol.vigil_sweep_level > 0 and level >= _patrol.vigil_sweep_level and not _swept:
		_sweep_due = true


## la-vigilancia: true while this boat owes the island its sweep.
func sweep_due() -> bool:
	return _sweep_due


# The sweep: on its lap, the first time it can (a squad, somewhere to land it, none ashore on the
# island), the boat docks and lands its squad with no alert and no last known position. Once per boat
# of the island's own (`sweeps`).
func _try_sweep() -> void:
	if not _sweep_due or state != State.LAP:
		return
	if not _patrol.has_squad() or not _world.can_spawn() or _docked_boat() != null or _creature.dinghy_stolen:
		return
	_sweep_due = false
	_swept = true
	_dock(&"sweep", _creature.position, null)


# --- the loop ------------------------------------------------------------------------------------

func _follow_loop() -> void:
	var phase: PatrolLoop.Phase = PatrolLoop.phase_at(clock_s, _period_s, _patrol.horizon_warning_s, _patrol.route_lap_s)
	match phase:
		PatrolLoop.Phase.HORIZON:
			enter(State.HORIZON)
			_park()
		PatrolLoop.Phase.AWAY:
			_leave_with_aboard()
			enter(State.AWAY)
			_park()
		PatrolLoop.Phase.LAP:
			if _phase != PatrolLoop.Phase.LAP:
				_triggers.begin_lap()
				_smoke_s = SMOKE_CHECK_S
			enter(State.LAP)
			var lap_t: float = PatrolLoop.lap_time(clock_s, _patrol.horizon_warning_s)
			var ahead: Vector2 = (_loop.pose_at(lap_t + FACING_LOOKAHEAD_S) - _loop.pose_at(lap_t)).normalized()
			_creature.position = _loop.pose_px(lap_t)
			# sin-brincos: along one side of the loop it differs in its last digits from step to step. That
			# is no turn, and a client would be sent each of them.
			if ahead != Vector2.ZERO and _creature.facing.distance_to(ahead) > LEAST_TURN:
				_creature.facing = ahead
	_phase = phase


# Out of sight: waits at the lap's start.
func _park() -> void:
	_creature.position = _loop.pose_px(0.0)


# --- passing by (la-lancha-de-las-seis) -------------------------------------------------------------

# The clock of a boat that passes by: seconds since its pass hour on the sky's clock. A missed pass
# keeps it away, its clock at the lap's end, until the lap's time is over; once it is away, the next
# pass may report again.
func _tick_pass() -> void:
	clock_s = _pass_clock()
	if PatrolLoop.phase_at(clock_s, _period_s, _patrol.horizon_warning_s, _patrol.route_lap_s) == PatrolLoop.Phase.AWAY:
		_pass_missed = false
		_reported = false
	elif _pass_missed:
		clock_s = _patrol.horizon_warning_s + _patrol.route_lap_s


func _pass_clock() -> float:
	return fposmod(_world.time_of_day_s() - _patrol.pass_at_s, DayClock.DAY_S)


func _in_lap(at_clock_s: float) -> bool:
	return PatrolLoop.phase_at(at_clock_s, _period_s, _patrol.horizon_warning_s, _patrol.route_lap_s) == PatrolLoop.Phase.LAP


## Host (guardacostas-stealth "A boat that passes by never stops"): what would raise an alert on any
## other boat. It stays on its lap and, at most once a pass, moves its alert serial (its loudhailer calls
## a give-up line, its radio report), sets its data's report flag on the run's record and emits
## `reported`.
func _report(cause: StringName, at_px: Vector2) -> void:
	if _reported or _creature == null:
		return
	_reported = true
	_creature.alert_serial += 1
	if not _patrol.report_flag.is_empty() and _world != null and _world.record != null:
		_world.record.set_flag(_patrol.report_flag)
	reported.emit(cause, at_px)


# --- the alert ----------------------------------------------------------------------------------

func _tick_alert(delta: float, weather: WeatherData) -> void:
	if state == State.ALERT_LOCK:
		if _lock_holds(weather):
			_aim_px = locked.global_position
		else:
			forget_lock()
		return
	if state == State.CHASE:
		_tick_chase(delta)
		return
	if state == State.DOCKED:
		_tick_docked(delta, weather, false)
		return
	_search_s += delta
	_return_to_loop(delta)
	if _search_s >= _patrol.alert_s - EPSILON:
		_call_off(not aboard.is_empty())
		locked = null
		enter(State.LAP)


# Visible (not hidden or submerged), alive, on the island, within the light's range, sight working.
func _lock_holds(weather: WeatherData) -> bool:
	if not is_instance_valid(locked) or not CoopSession.is_alive(locked) or locked.left_island or CreatureWorld.is_dropped(locked):
		return false
	if weather.disabled_senses.has(DataEnums.Sense.SIGHT) or locked.stealth_state != MovementStep.Stealth.VISIBLE:
		return false
	return _creature.position.distance_to(locked.global_position) <= _light.range_tiles * TILE + EPSILON


# por-que-vinieron: the next loudhailer line, and what it is about, on every peer.
func _call_out(cause: StringName) -> void:
	_took = false
	_creature.alert_cause = maxi(PatrolData.ALERT_CAUSES.find(cause), 0)
	_creature.alert_serial += 1


# The alert is over: the next loudhailer line on every peer, and atencion-atencion: whether it goes on its
# way with somebody it caught (`taken`), whose friends do not read that nobody was found.
func _call_off(taken: bool) -> void:
	if taken or _took:
		_creature.alert_cause = PatrolData.TAKEN
	_took = false
	_creature.alert_serial += 1


# A spot of `body` (sight or water): a swimmer in deep water is chased by a boat that can chase;
# anyone else is locked.
func _respond(cause: StringName, body: PlayerBody) -> void:
	# el-chapuzon: a boat at anchor weighs it first, then answers as on its lap.
	weigh_anchor()
	if _patrol.passes_by:
		_report(cause, body.global_position)
		return
	if _can_chase() and _in_deep_water(body):
		_start_chase(cause, body)
	else:
		_raise(cause, body.global_position, body)


# A new alert: stops the boat (its clock is not advanced while it alerts), calls the next line and
# reports it. `target` is the locked player, null for smoke or noise. An alert on land lands the squad
# when this boat has one and none is ashore on the island; with another boat's squad ashore, a sighting
# moves that squad's last known position.
func _raise(cause: StringName, at_px: Vector2, target: PlayerBody) -> void:
	weigh_anchor()
	if _patrol.passes_by:
		_report(cause, at_px)
		return
	if _lands_squad(cause, at_px):
		_dock(cause, at_px, target)
		return
	var docked := _docked_boat()
	if docked != null and docked != _creature and target != null:
		(docked.brain as PatrolRoute).sighted(at_px)
	_call_out(cause)
	brought_by = cause
	locked = target
	_search_s = 0.0
	_aim_px = at_px
	enter(State.ALERT_LOCK if target != null else State.ALERT_SEARCH)
	# The synced state follows at once (not at the end of the next tick), so a look that sees the new
	# alert_serial in the same frame also sees the alert state it picks its loudhailer line by.
	_creature.state_id = state
	_creature.patrol_alerted.emit(cause, at_px)


func _watch_water(weather: WeatherData) -> void:
	# el-chapuzon: at anchor the crew in the water watches it, not the boat.
	if state == State.ANCHORED:
		return
	# bengala, lo-que-dice-la-regla: nor does it see who swims while it looks at a flare. A chase goes on.
	if decoyed():
		return
	for body: PlayerBody in _world.players():
		if state == State.ALERT_LOCK or state == State.CHASE:
			return
		if body.left_island or CreatureWorld.is_dropped(body) or aboard.has(body) or body.captive:
			continue
		if _triggers.water_spots(body.movement_state, body.global_position / TILE, _creature.position / TILE, weather.disabled_senses, true):
			note_seen(body)
			# la-lancha-espera: with its squad ashore the boat only turns its light. A new alert would take it
			# off DOCKED, and nobody would ever tell the squad to leave.
			if state == State.DOCKED:
				if locked == null:
					_docked_spot(body, &"water")
			else:
				_respond(&"water", body)
			return


func _watch_smoke(delta: float) -> void:
	if state == State.ALERT_LOCK or state == State.CHASE or state == State.DOCKED:
		return
	_smoke_s += delta
	if _smoke_s < SMOKE_CHECK_S - EPSILON:
		return
	_smoke_s = 0.0
	var fires: Array[Node2D] = _world.events.smoke_sources() if _world.events != null else _world.lit_fires()
	var found: Array[Node2D] = _triggers.smoke_alerts(fires, _world.phase, true)
	if not found.is_empty():
		_raise(&"smoke", found[0].global_position, null)
		return
	# las-rarezas: a cigar's smoke, seen by the same rule as a fire's (how near the shore, how dark).
	if _world.events == null or _world.events.puff_count == _puffs_seen:
		return
	_puffs_seen = _world.events.puff_count
	var puff: Vector2 = _world.events.last_puff_position
	if _triggers.smoke_qualifies(Vector2i(floori(puff.x / TILE), floori(puff.y / TILE)), _world.phase):
		_raise(&"smoke", puff, null)


# bengala: a burning flare in sight draws this boat, once per flare (DecoyRules, by the patrol's
# `decoy_sight_tiles`). On its lap or searching, it is an alert on the flare (cause `flare`): the
# squad lands and goes there first when it can. Locked on a player, the lock breaks for the flare.
# Docked, its squad's last known position moves to the flare and the light turns to it. A chase at
# sea is not broken. While that flare burns `spot` is ignored (`decoyed`).
func _watch_decoy(weather: WeatherData) -> void:
	if _creature == null or state == State.CHASE or _patrol == null or _patrol.decoy_sight_tiles <= 0.0:
		return
	var decoy: LightSpot = DecoyRules.pick(LightSpot.all(_creature), _patrol, _creature.position, weather.disabled_senses, _decoys_seen)
	if decoy == null:
		return
	_decoys_seen[decoy.get_instance_id()] = true
	var at_px: Vector2 = decoy.global_position
	if state == State.DOCKED:
		locked = null
		_search_s = 0.0
		_aim_px = at_px
		_set_last_known(CreatureNav.cell_of(at_px))
		_call_out(&"flare")
		_creature.patrol_alerted.emit(&"flare", at_px)
		return
	locked = null
	_raise(&"flare", at_px, null)


## bengala: true while a flare this boat went for still burns.
func decoyed() -> bool:
	if _decoys_seen.is_empty() or _creature == null:
		return false
	if DecoyRules.holds(LightSpot.all(_creature), _decoys_seen):
		return true
	_decoys_seen.clear()
	return false


func _on_noise(position_px: Vector2, radius_tiles: float, _source: StringName) -> void:
	if _creature == null or state == State.ALERT_LOCK or state == State.CHASE or state == State.DOCKED or not in_sight():
		return
	if _triggers.noise_heard(_creature.position / TILE, position_px / TILE, radius_tiles, true):
		_raise(&"noise", position_px, null)


# --- at anchor (el-chapuzon) -----------------------------------------------------------------------

## Host (el-chapuzon, guardacostas-stealth "A boat at anchor"): the boat drops anchor where it stands on
## its lap. It holds its place and facing, its clock stands (it resumes its lap where it stopped), it
## sweeps nothing and keeps no water watch. Only from its LAP, never a boat that passes by. Returns
## whether it anchored.
func anchor() -> bool:
	if _creature == null or _patrol == null or _patrol.passes_by or state != State.LAP:
		return false
	enter(State.ANCHORED)
	_creature.state_id = state
	return true


## Host: the boat weighs anchor: back on its lap where it stopped, its crew aboard at once. Nothing when
## it is not at anchor.
func weigh_anchor() -> void:
	if state != State.ANCHORED:
		return
	enter(State.LAP)
	if _creature != null:
		_creature.state_id = state


## True while the boat is at anchor.
func anchored() -> bool:
	return state == State.ANCHORED


## Host: a swimmer of the crew saw `body`: the anchor is over, and the boat answers as to any spot
## (cause `crew`): a swimmer in deep water is chased, a player ashore brings the squad when it can.
func crew_alarm(body: PlayerBody) -> void:
	if state != State.ANCHORED or body == null or not is_instance_valid(body):
		return
	weigh_anchor()
	spot(body, &"crew")


# --- the chase at sea (guardacostas-capture) ------------------------------------------------------

# A boat chases when its data gives it a chase speed and a haul time.
func _can_chase() -> bool:
	return _patrol != null and BoatChase.can_chase(_patrol, _creature.data.speed_tiles_s)


# The player swims in deep water: the boat can reach them.
func _in_deep_water(body: PlayerBody) -> bool:
	return CreatureWorld.is_swimming(body) and _is_deep(CreatureNav.cell_of(body.global_position))


func _start_chase(cause: StringName, body: PlayerBody) -> void:
	_call_out(cause)
	brought_by = cause
	locked = null
	chased = body
	_chase = BoatChase.from_patrol(_patrol, _creature.data.speed_tiles_s)
	_search_s = 0.0
	_aim_px = body.global_position
	enter(State.CHASE)
	_creature.state_id = state
	_creature.patrol_alerted.emit(cause, body.global_position)


func _tick_chase(delta: float) -> void:
	if not is_instance_valid(chased) or not CoopSession.is_alive(chased) or chased.left_island or chased.captive or CreatureWorld.is_dropped(chased):
		_search_from(_aim_px)
		return
	var cell: Vector2i = CreatureNav.cell_of(chased.global_position)
	var submerged: bool = chased.stealth_state == MovementStep.Stealth.SUBMERGED
	var before: Vector2 = _creature.position
	var step := _chase.step(before / TILE, chased.global_position / TILE, _world.terrain.terrain_at(cell), submerged, delta, _is_deep, _world.line_wait_s(chased))
	_creature.position = step.position * TILE
	if _creature.position != before:
		_creature.facing = (_creature.position - before).normalized()
	_aim_px = chased.global_position
	match step.outcome:
		BoatChase.Outcome.HAULED:
			_haul(chased)
		BoatChase.Outcome.LANDED:
			_came_ashore(chased)
		BoatChase.Outcome.DIVED, BoatChase.Outcome.SHALLOWS, BoatChase.Outcome.LOST:
			_search_from(chased.global_position)


# The swimmer is hauled aboard: a captive aboard who cannot be freed, and the boat searches round where
# it took them.
func _haul(body: PlayerBody) -> void:
	if not aboard.has(body):
		aboard.append(body)
	_aboard_s = 0.0
	CaptureRules.capture(body, _creature, _patrol, true)
	_search_from(body.global_position)
	captured.emit(body)


# The swimmer came ashore before the haul: the place they came ashore is a land alert (the squad lands
# there when it can), else the plain search round it.
func _came_ashore(body: PlayerBody) -> void:
	_drop_chase()
	if _lands_squad(&"sight", body.global_position):
		_dock(&"sight", body.global_position, body)
	else:
		_search_from(body.global_position)


# Host (sin-gasolina): nobody can free a swimmer hauled aboard, so they do not sit there until the boat's
# lap is over, thirsty and with nothing to do: they are taken a moment later.
func _hand_over_hauled(delta: float) -> void:
	if aboard.is_empty() or _patrol.haul_hold_s <= 0.0:
		return
	_aboard_s += delta
	if _aboard_s >= _patrol.haul_hold_s:
		_leave_with_aboard()


# Host: the boat leaves sight with its captives aboard, or has held them long enough: the session's keeper takes them (their secret
# items go on the land nearest the boat).
func _leave_with_aboard() -> void:
	_hold_aboard()
	if aboard.is_empty():
		return
	var ashore: Vector2i = SquadPlan.landing_cell(_creature.position / TILE, _world.terrain.cells)
	var leaving: Array[PlayerBody] = aboard.duplicate()
	aboard.clear()
	_took = true
	rowed_out.emit(leaving, IslandLayout.cell_center(ashore))
	_keep_on_deck(leaving)


# Host: carries the captives aboard with the boat.
func _hold_aboard() -> void:
	for i: int in range(aboard.size() - 1, -1, -1):
		var body: PlayerBody = aboard[i]
		if not is_instance_valid(body) or not body.captive:
			aboard.remove_at(i)
			continue
		body.global_position = _creature.position
		body.velocity = Vector2.ZERO


# --- the shore squad (guardacostas-capture) ------------------------------------------------------

## True while this boat's squad is out: rowing in, ashore or rowing out.
func squad_ashore() -> bool:
	return _creature != null and state == State.DOCKED and _creature.squad_state != Squad.NONE


## True once the squad has been told to leave (its soldiers walk back to the dinghy).
func squad_leaving() -> bool:
	return _leaving


## la-humareda (guardacostas-stealth "The guard busy at someone else's fire"): the cause of the alert
## this boat last docked for (`smoke`, `launch`, `sweep`...), empty before its first dock.
func dock_cause() -> StringName:
	return _dock_cause


## la-humareda: where the alert this boat last docked for was raised, in pixels (a smoke alert's fire);
## Vector2.INF before its first dock.
func dock_point_px() -> Vector2:
	return _dock_px


## The landing cell of the squad's dinghy.
func landing_cell() -> Vector2i:
	return _creature.landing if _creature != null else SquadPlan.NO_CELL


## Host: `soldier` spotted a player: the squad's spot call.
func soldier_spotted(_soldier: Creature) -> void:
	_creature.called_to = SquadPlan.NO_CELL
	_call(Call.SPOT)


## Host: `soldier` lost the player it chased at `cell`: that is the last known position now, and the
## soldier searches it itself.
func soldier_lost(soldier: Creature, cell: Vector2i) -> void:
	if plan == null:
		return
	var brain := soldier.brain as SearchCapture
	plan.set_last_known(cell, {brain.index: soldier.position / TILE})


## Host: another boat saw a player at `at_px` while this squad is ashore: the last known position moves
## there, and the nearest free soldier goes.
func sighted(at_px: Vector2) -> void:
	_creature.called_to = SquadPlan.NO_CELL
	_set_last_known(CreatureNav.cell_of(at_px))


## Host: `soldier` captured `body`. Returns the captive it now leads to the dinghy.
func capture(body: PlayerBody, soldier: Creature) -> PlayerBody:
	CaptureRules.capture(body, soldier, _patrol)
	if plan != null:
		plan.note_capture()
	captured.emit(body)
	return body if body.captive else null


## Host: the captive `body` reached the dinghy: they sit in it on the landing cell.
func seat(body: PlayerBody) -> void:
	if not is_instance_valid(body) or not body.captive:
		return
	body.seat_captive(IslandLayout.cell_center(landing_cell()))
	if not seated.has(body):
		seated.append(body)


# The alert's cause is on land and this boat lands squads: smoke always, a sight, water or noise cause
# when its cell is not water, and not in the island's first landing_squad_grace_s. A boat lands no
# squad while one is ashore on the island, or where no creature can be spawned; la-chalupa: nor once
# players stole its dinghy this stay.
func _lands_squad(cause: StringName, at_px: Vector2) -> bool:
	if _patrol == null or not _patrol.has_squad() or not _world.can_spawn() or _docked_boat() != null or _creature.dinghy_stolen:
		return false
	if cause == &"smoke":
		return true
	# islas-grandes: a party that has just landed gets time to reach cover.
	if _world.island_age_s < _patrol.landing_squad_grace_s:
		return false
	return not TerrainQuery.is_water(_world.terrain.terrain_at(CreatureNav.cell_of(at_px)))


# The boat on this island whose squad is out, or null.
func _docked_boat() -> Creature:
	if _world.watch == null:
		return _creature if squad_ashore() else null
	for boat: Creature in _world.watch.boats:
		if is_instance_valid(boat) and boat.brain is PatrolRoute and (boat.brain as PatrolRoute).squad_ashore():
			return boat
	return null


func _dock(cause: StringName, at_px: Vector2, target: PlayerBody) -> void:
	_call_out(cause)
	brought_by = cause
	_drop_chase()
	locked = target
	_aim_px = at_px
	_search_s = 0.0
	_leaving = false
	plan = null
	soldiers.clear()
	seated.clear()
	_dock_cause = cause
	_dock_px = at_px
	_pending_last_known = SquadPlan.NO_CELL if cause == &"smoke" or cause == &"sweep" else CreatureNav.cell_of(at_px)
	var boat: Vector2 = _creature.position / TILE
	_creature.landing = SquadPlan.landing_cell(boat, _world.terrain.cells)
	_row_total_s = SquadPlan.row_time_s(boat, _creature.landing, _patrol.landing_speed_tiles_s)
	_row_s = 0.0
	_creature.dinghy_t = 0.0
	_creature.squad_state = Squad.ROWING_IN
	# candela-lejos: smoke or a noise with nobody in sight has the guard looking there, not at the sea.
	_creature.called_to = CreatureNav.cell_of(at_px) if target == null and _patrol.lures_with(cause) else SquadPlan.NO_CELL
	enter(State.DOCKED)
	_creature.state_id = state
	_creature.patrol_alerted.emit(cause, at_px)


# While docked: the light follows a player it sees, else it sweeps round the last known position; the
# dinghy rows in, the squad searches, and the squad leaves when the plan (or a squall) says so.
func _tick_docked(delta: float, weather: WeatherData, squall: bool) -> void:
	if locked != null:
		if _lock_holds(weather):
			_aim_px = locked.global_position
		else:
			var lost: Vector2 = _aim_px
			locked = null
			_search_s = 0.0
			_set_last_known(CreatureNav.cell_of(lost))
	else:
		_search_s += delta
	match _creature.squad_state:
		Squad.ROWING_IN:
			_row_s += delta
			_creature.dinghy_t = clampf(_row_s / _row_total_s, 0.0, 1.0) if _row_total_s > 0.0 else 1.0
			if _creature.dinghy_t >= 1.0 - EPSILON:
				_beach()
		Squad.ASHORE:
			plan.advance(delta)
			_drop_freed()
			if not _leaving and plan.should_leave(free_on_island(), squall):
				_leaving = true
				_call(Call.LEAVE)
			if _leaving and _squad_back():
				_row_out()
				# la-chalupa: with its dinghy stolen the squad goes aboard with no row.
				if _creature.dinghy_stolen:
					_squad_gone()
		Squad.ROWING_OUT:
			_row_s -= delta
			_creature.dinghy_t = clampf(_row_s / _row_total_s, 0.0, 1.0) if _row_total_s > 0.0 else 0.0
			if _creature.dinghy_t <= EPSILON:
				_squad_gone()


# The dinghy beached: the plan is built and the soldiers step ashore on the landing's free cells.
func _beach() -> void:
	_creature.dinghy_t = 1.0
	_creature.squad_state = Squad.ASHORE
	var fires: Array[Vector2i] = []
	var lit: Array[Node2D] = _world.events.smoke_sources() if _world.events != null else _world.lit_fires()
	for fire: Node2D in lit:
		fires.append(CreatureNav.cell_of(fire.global_position))
	var walk: Array[Vector2i] = _walk_cells()
	plan = SquadPlan.build(_patrol, _creature.landing, fires, _pending_last_known, walk, _squad_seed())
	# la-vigilancia: the longer the party has stayed, the longer the squad searches; a sweep combs the
	# hiding places nearest its landing.
	plan.search_duration_s = _patrol.vigil_search_s(vigilance())
	if _dock_cause == &"sweep" and _patrol.vigil_sweep_points > 0:
		var cover: Array[Vector2i] = []
		for cell: Vector2i in walk:
			if HiddenRules.is_hidden_on_land(_world.terrain.terrain_at(cell), true, false):
				cover.append(cell)
		plan.add_cover(SquadPlan.comb_cells(cover, _creature.landing, _patrol.point_search_tiles * 2.0, _patrol.vigil_sweep_points))
	_pending_last_known = SquadPlan.NO_CELL
	var data := _squad_data()
	var spots: Array[Vector2] = _landing_spots(_patrol.squad_size)
	for i: int in spots.size():
		var soldier: Creature = _world.spawn_creature(data, spots[i])
		if soldier == null:
			continue
		soldier.world = _world
		var brain := soldier.brain as SearchCapture
		if brain != null:
			brain.patrol = _patrol
			brain.squad = self
			brain.index = i
		soldier.facing = (spots[i] - _creature.position).normalized()
		soldiers.append(soldier)
		if _world.watch != null:
			_world.watch.soldiers.append(soldier)
	_call(Call.LAND)


# Every soldier stands at the dinghy (or is gone).
func _squad_back() -> bool:
	for soldier: Creature in soldiers:
		if is_instance_valid(soldier) and not soldier.is_queued_for_deletion() and not (soldier.brain as SearchCapture).is_back(soldier):
			return false
	return true


## Host (el-acta): the boat goes to port now, leaving the island: its soldiers go with it (no row
## back, no captives taken: a capture scene has already freed everyone), and nothing is left locked or
## planned. The spawner then takes the boat off the island.
func to_port() -> void:
	for soldier: Creature in soldiers:
		if is_instance_valid(soldier):
			if _world != null and _world.watch != null:
				_world.watch.soldiers.erase(soldier)
			soldier.queue_free()
	soldiers.clear()
	seated.clear()
	_on_deck.clear()
	plan = null
	locked = null
	_drop_chase()
	if _creature != null:
		_creature.squad_state = Squad.NONE
		_creature.called_to = SquadPlan.NO_CELL
		_creature.dinghy_t = 0.0


## Host (la-chalupa, guardacostas-stealth "A boat whose dinghy was stolen"): players stole this boat's
## dinghy. No peer draws it again (`Creature.dinghy_stolen`, synced), its squad heads back to the landing
## now if it was still searching (the leaving call), goes aboard there with no row, and the boat lands no
## squad again this stay. Nothing when its squad is not ashore or it was already stolen.
func lose_dinghy() -> void:
	if _creature == null or _creature.dinghy_stolen:
		return
	_creature.dinghy_stolen = true
	if state != State.DOCKED or _creature.squad_state != Squad.ASHORE:
		return
	if not _leaving:
		_leaving = true
		_call(Call.LEAVE)


# The squad rows out: its soldiers go aboard, and its captives with them.
func _row_out() -> void:
	for soldier: Creature in soldiers:
		if is_instance_valid(soldier):
			if _world.watch != null:
				_world.watch.soldiers.erase(soldier)
			soldier.queue_free()
	soldiers.clear()
	_drop_freed()
	var leaving: Array[PlayerBody] = seated.duplicate()
	rowed_out.emit(leaving, IslandLayout.cell_center(_creature.landing))
	_keep_on_deck(leaving)
	_creature.squad_state = Squad.ROWING_OUT
	_row_s = _row_total_s


# The dinghy is back aboard: the boat resumes its lap where it stopped.
func _squad_gone() -> void:
	_creature.squad_state = Squad.NONE
	_creature.called_to = SquadPlan.NO_CELL
	_creature.dinghy_t = 0.0
	plan = null
	_call_off(not aboard.is_empty() or not seated.is_empty())
	seated.clear()
	locked = null
	_leaving = false
	enter(State.LAP)
	_creature.state_id = state


# A spot while docked: the light follows them (and a new position is reported) instead of a chase.
func _docked_spot(body: PlayerBody, cause: StringName) -> void:
	if body == locked:
		return
	_creature.called_to = SquadPlan.NO_CELL
	_call_out(cause)
	_creature.patrol_alerted.emit(cause, body.global_position)
	if locked == null:
		locked = body
		_aim_px = body.global_position


func _set_last_known(cell: Vector2i) -> void:
	if plan == null:
		_pending_last_known = cell
		return
	var free: Dictionary = {}
	for soldier: Creature in soldiers:
		if is_instance_valid(soldier) and (soldier.brain as SearchCapture).is_free():
			free[(soldier.brain as SearchCapture).index] = soldier.position / TILE
	plan.set_last_known(cell, free)
	_aim_px = IslandLayout.cell_center(cell)


func _drop_freed() -> void:
	for i: int in range(seated.size() - 1, -1, -1):
		if not is_instance_valid(seated[i]) or not seated[i].captive:
			seated.remove_at(i)


## Host: the free players on this island now (alive, connected, standing, not captive, here).
func free_on_island() -> int:
	var count: int = 0
	for body: PlayerBody in _world.players():
		if SearchCapture.can_target(body):
			count += 1
	return count


func _call(kind: Call) -> void:
	_creature.squad_call = kind
	_creature.squad_serial += 1


func _squad_data() -> CreatureData:
	return _world.creature_data(_patrol.squad_creature_id)


# The land cells reachable on foot from the landing: the random walk's cells.
func _walk_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var start: Vector2i = _creature.landing
	var grid: AStarGrid2D = _world.nav.land
	if not CreatureNav.is_open(grid, start):
		return cells
	var seen: Dictionary[Vector2i, bool] = {start: true}
	var queue: Array[Vector2i] = [start]
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		if not TerrainQuery.is_water(_world.terrain.terrain_at(cell)):
			cells.append(cell)
		for step: Vector2i in CreatureNav.STEPS_4:
			var next: Vector2i = cell + step
			if not seen.has(next) and CreatureNav.is_open(grid, next):
				seen[next] = true
				queue.append(next)
	return cells


# The squad's random walk is seeded from the run seed, the island and this alert, on the host.
func _squad_seed() -> int:
	return hash([_world.run_seed(), _world.island_id, _creature.alert_serial])


# The landing cell and its free land neighbours, nearest first, for `count` soldiers.
func _landing_spots(count: int) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	var landing: Vector2i = _creature.landing
	for offset: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN,
			Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		if spots.size() >= count:
			break
		var cell: Vector2i = landing + offset
		if not TerrainQuery.is_water(_world.terrain.terrain_at(cell)) and CreatureNav.is_open(_world.nav.land, cell):
			spots.append(IslandLayout.cell_center(cell))
	while spots.size() < count and not spots.is_empty():
		spots.append(spots[0])
	return spots


# The chase ends: the plain search round `at_px`, the boat making its way back to its loop.
func _search_from(at_px: Vector2) -> void:
	_drop_chase()
	_search_s = 0.0
	_aim_px = at_px
	enter(State.ALERT_SEARCH)
	_creature.state_id = state


func _drop_chase() -> void:
	chased = null
	_chase = null


func _is_deep(cell: Vector2i) -> bool:
	return _world.terrain.terrain_at(cell) == DataEnums.Terrain.DEEP


# While it searches, a boat off its loop (after a chase) heads back to where it stopped, through deep
# water, so it resumes its lap from there.
func _return_to_loop(delta: float) -> void:
	var home: Vector2 = lap_pose_px() / TILE
	var here: Vector2 = _creature.position / TILE
	if here.distance_to(home) <= EPSILON:
		return
	var next: Vector2 = BoatChase.move_toward(here, home, RETURN_SPEED_TILES_S * delta, _is_deep)
	if next != here:
		_creature.facing = (next - here).normalized()
	_creature.position = next * TILE


# --- the Creature's fields -------------------------------------------------------------------------

func _publish(weather: WeatherData) -> void:
	# After this tick's move: the captives aboard ride where the boat now is.
	_hold_aboard()
	_creature.route_t = clock_s
	var sighted: bool = in_sight()
	_creature.light_on = sighted and _light.is_on(_world.phase, weather.disabled_senses)
	_creature.beam = _beam_now() if sighted else 0.0


func _beam_now() -> float:
	var boat: Vector2 = _creature.position / TILE
	match state:
		State.ALERT_LOCK, State.CHASE:
			return rad_to_deg((_aim_px / TILE - boat).angle())
		State.ALERT_SEARCH:
			return rad_to_deg((_aim_px / TILE - boat).angle()) + _search_light.offset_deg(_search_s)
		State.DOCKED:
			if locked != null:
				return rad_to_deg((_aim_px / TILE - boat).angle())
			return rad_to_deg((_aim_px / TILE - boat).angle()) + _search_light.offset_deg(_search_s)
	return _light.beam_deg(boat, _loop.centroid, PatrolLoop.lap_time(clock_s, _patrol.horizon_warning_s))


# --- the build ----------------------------------------------------------------------------------

# The loop, the light and the trigger rules of the boat's island, once. False when the boat has no
# patrol data or its island has no loop (it then does nothing).
func _build(creature: Creature, world: CreatureWorld) -> bool:
	if _built:
		return _loop != null
	_built = true
	_patrol = creature.data.patrol
	if _patrol == null or _patrol.route_period_s <= 0.0:
		push_warning("PatrolRoute: %s has no patrol loop data" % creature.data.id)
		return false
	var loop: PatrolLoop = world.patrol_loop(_patrol)
	if not loop.valid:
		return false
	_loop = loop
	_period_s = PatrolLoop.period_s(_patrol, PatrolLoop.experiencia_level())
	_triggers = world.patrol_triggers(_patrol)
	_light = Searchlight.from_patrol(_patrol)
	_search_light = Searchlight.from_patrol(_patrol)
	_search_light.arc_deg = _patrol.alert_sweep_deg * 2.0
	clock_s = fposmod(clock_s, _period_s)
	if _patrol.passes_by:
		# la-lancha-de-las-seis: on the day's clock; entered inside its lap, this pass is missed.
		clock_s = _pass_clock()
		_pass_missed = _in_lap(clock_s)
	if world.events != null:
		world.events.noise_made.connect(_on_noise)
	creature.tree_exiting.connect(_release, CONNECT_ONE_SHOT)
	return true


# The boat leaves the tree: stop listening and drop the references that would keep a cycle alive.
func _release() -> void:
	if _world != null and is_instance_valid(_world.events) and _world.events.noise_made.is_connected(_on_noise):
		_world.events.noise_made.disconnect(_on_noise)
	for soldier: Creature in soldiers:
		if is_instance_valid(soldier):
			soldier.queue_free()
	soldiers.clear()
	seated.clear()
	_on_deck.clear()
	plan = null
	_creature = null
	_world = null
	locked = null
	chased = null
	aboard.clear()

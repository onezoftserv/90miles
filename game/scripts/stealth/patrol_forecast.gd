class_name PatrolForecast
extends RefCounted
## tania (guardacostas-stealth "Patrol cues", npcs-dialogue "Companions"): when the next patrol boat
## comes round, read from the boats' synced state as every peer has it (the clock `route_t`, the
## state, the vigilance), so the host's lines and every peer's badge agree. A boat in its warning,
## its lap, an alert, a chase or docked is here now (0 s); one away comes back when its period wraps
## (the period as PatrolView runs it: the patrol's period at the run's Experiencia level, shortened
## by the boat's vigilance). The boats are read by their fields, so nothing here loads a creature.
## Drawing and talk only: it changes nothing.

## What `next_pass_s` answers when no boat patrols this island.
const NONE: float = -1.0
## The PatrolRoute states in which the boat is away (AWAY): any other is here now.
const AWAY_STATE: int = 0
## que-la-musica-respire: and those of its warning (HORIZON) and of its lap (LAP). In any other its clock stands.
const HORIZON_STATE: int = 1
const LAP_STATE: int = 2
## Seconds between two looks along a lap (seconds_to_reach): a boat makes some three tiles a second.
const LOOK_EVERY_S: float = 2.0


## Seconds until the boat `boat` (a Creature with a patrol) is next in sight: 0 while it is here,
## NONE for a node that is no patrol boat with a loop.
static func seconds_to_pass(boat: Node) -> float:
	var period: float = _round_s(boat)
	if period <= 0.0:
		return NONE
	if int(boat.get(&"state_id")) != AWAY_STATE:
		return 0.0
	var patrol: PatrolData = (boat.get(&"data") as CreatureData).patrol
	var clock: float = fposmod(float(boat.get(&"route_t")), period)
	if PatrolLoop.phase_at(clock, period, patrol.horizon_warning_s, patrol.route_lap_s) != PatrolLoop.Phase.AWAY:
		return 0.0
	return period - clock


## que-la-musica-respire: seconds until the boat `boat` has been over the horizon for `into_s`: 0 once that much of its
## warning has gone by, and counted on while it is still on its lap. NONE for a node that is no patrol boat with a
## loop, for one whose clock stands (on an alert, in a chase, with its squad ashore or at anchor) and for one kept in port.
static func seconds_to_horizon(boat: Node, into_s: float = 0.0) -> float:
	var period: float = _round_s(boat)
	if period <= 0.0 or is_kept_in(boat):
		return NONE
	var clock: float = fposmod(float(boat.get(&"route_t")), period)
	match int(boat.get(&"state_id")):
		HORIZON_STATE:
			return maxf(into_s - clock, 0.0)
		AWAY_STATE, LAP_STATE:
			return period - clock + into_s
	return NONE


## que-la-musica-respire: whether `boat` is away although its clock says that it should be here: a squall keeps it in
## port, or has gone and it waits there for its turn to come out (PatrolRoute). Only the host knows how long.
static func is_kept_in(boat: Node) -> bool:
	return seconds_to_pass(boat) == 0.0 and int(boat.get(&"state_id")) == AWAY_STATE


## que-la-musica-respire: seconds until the lap of `boat` brings it within `reach_tiles` of `at_px`, looked for
## `within_s` ahead on the loop every peer has of it: 0 for one that is there now, NONE for one that does not come so
## near in that time or that is not on its lap.
static func seconds_to_reach(boat: Node, at_px: Vector2, reach_tiles: float, within_s: float) -> float:
	if _round_s(boat) <= 0.0 or int(boat.get(&"state_id")) != LAP_STATE:
		return NONE
	var loop := (boat.call(&"view") as Object).get(&"loop") as PatrolLoop
	if loop == null or not loop.valid:
		return NONE
	var lap_t: float = PatrolLoop.lap_time(float(boat.get(&"route_t")), (boat.get(&"data") as CreatureData).patrol.horizon_warning_s)
	var ahead_s: float = 0.0
	while ahead_s <= minf(within_s, loop.lap_s - lap_t):
		if loop.pose_px(lap_t + ahead_s).distance_to(at_px) <= reach_tiles * PatrolLoop.TILE:
			return ahead_s
		ahead_s += LOOK_EVERY_S
	return NONE


# How long a round of `boat` takes now, in seconds; NONE for a node that is no patrol boat with a loop.
static func _round_s(boat: Node) -> float:
	if not is_instance_valid(boat) or boat.is_queued_for_deletion():
		return NONE
	var data := boat.get(&"data") as CreatureData
	if data == null or data.patrol == null or data.patrol.route_period_s <= 0.0:
		return NONE
	# la-moto: Tania's log times the launch ("Lancha en 1:20"); a patrol that keeps hours (the jet-ski,
	# by day only) is no launch and is left out.
	if not data.active_phases.is_empty():
		return NONE
	var patrol: PatrolData = data.patrol
	var vigilance: int = int(boat.get(&"vigilance"))
	return patrol.vigil_period_s(vigilance, PatrolLoop.period_s(patrol, PatrolLoop.experiencia_level()))


## The soonest pass of the boats among `nodes` (NONE when none patrols).
static func next_pass_s(nodes: Array[Node]) -> float:
	var best: float = NONE
	for node: Node in nodes:
		var seconds: float = seconds_to_pass(node)
		if seconds >= 0.0 and (best < 0.0 or seconds < best):
			best = seconds
	return best


## The patrol boats' creatures of `at`'s world (the creatures group, same peer). While the weather keeps
## them in port the ones away are left out, for none comes however its clock stands; one docked with its squad
## ashore is still here.
static func boats_of(at: Node) -> Array[Node]:
	var found: Array[Node] = []
	if at == null or not at.is_inside_tree():
		return found
	var none_come: bool = in_port(at)
	for node: Node in at.get_tree().get_nodes_in_group(&"creatures"):
		if none_come and int(node.get(&"state_id")) == AWAY_STATE:
			continue
		if node.multiplayer == at.multiplayer and seconds_to_pass(node) >= 0.0:
			found.append(node)
	return found


## Whether the sky over `at`'s run keeps the patrol boats in port now (a squall, the hurricane). Every peer.
static func in_port(at: Node) -> bool:
	var session := CoopSession.of(at)
	var sky: WorldSky = session.sky if session != null and session.sky != null else WeatherManager.sky
	return sky != null and sky.weather != null and sky.weather.current != null and sky.weather.current.patrols_in_port


## "1:20" for 80 seconds (rounded up, so 0:00 only once it is here).
static func clock_text(seconds: float) -> String:
	var whole: int = ceili(maxf(seconds, 0.0))
	return "%d:%02d" % [whole / 60, whole % 60]

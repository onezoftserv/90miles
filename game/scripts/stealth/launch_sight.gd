class_name LaunchSight
extends RefCounted
## island-pressure D4 (guardacostas-stealth "Launch in view"): whether a patrol boat sees a launch at a
## point. In a phase when a boat's searchlight is off (dawn, day, dusk) the boat sees every launch,
## whatever its loop state: by day the guard watches the whole sea. la-lancha-de-las-seis: a boat that
## passes by sees none while it is away. In a searchlight phase (night) only
## a boat whose lit cone covers the point sees it. A squall (patrols in port), a weather that blinds
## sight or an island with no boat hides it. la-humareda: while a squad is out for someone else's
## signal fire, a launch far from that fire is seen by no boat (its keeper's state, synced).
## candela-lejos: the same while a squad is out for the players' own smoke or noise, until it spots
## someone. Pure over
## the boats' synced fields (state, light, beam, position) and that state, so the host's launch check
## and every peer's prompt warning give the same answer.

const TILE: float = 16.0
## The island's creature spawner in its session (SandbarIsland.CREATURES_NAME).
const CREATURES_NAME: StringName = &"Creatures"
## la-humareda: someone else's signal fire's keeper in its session (Humareda.NAME).
const HUMAREDA_NAME: StringName = &"Humareda"
const NO_CELL: Vector2i = Vector2i(-1, -1)


## Whether no patrol boat sees the sea in `weather`: in port (a squall) or blinded (fog).
static func blind_in(weather: WeatherData) -> bool:
	return weather != null and (weather.patrols_in_port or weather.disabled_senses.has(DataEnums.Sense.SIGHT))


## The first boat (by member index) of `boats` that sees a launch at `point_px` in `phase` and
## `weather`, or null when none does.
static func seen_by(boats: Array[Creature], phase: DataEnums.DayPhase, weather: WeatherData, point_px: Vector2) -> Creature:
	if blind_in(weather):
		return null
	var first: Creature = null
	for boat: Creature in boats:
		if not _sees(boat, phase, point_px):
			continue
		if first == null or _member_index(boat) < _member_index(first):
			first = boat
	return first


## The patrol boats of `session`'s island, on any peer.
static func boats_of(session: CoopSession) -> Array[Creature]:
	var boats: Array[Creature] = []
	if session == null or not is_instance_valid(session.entities):
		return boats
	for node: Node in session.entities.get_children():
		var boat := node as Creature
		if boat != null and not boat.is_queued_for_deletion() and boat.is_patrol() and not boat.is_passing():
			boats.append(boat)
	return boats


## The boat of `session`'s island that sees a launch at `point_px` now, or null: the phase from the
## session's climate, the weather from the island's creature world on the host (a test may pin it
## there) and from the sky otherwise. la-humareda: none while the guard is busy at someone else's fire
## far from the point (`busy_elsewhere`).
static func seen_in(session: CoopSession, point_px: Vector2) -> Creature:
	if session == null or session.climate == null:
		return null
	if busy_elsewhere(session, point_px) or lure_far_from(session, point_px) != null:
		return null
	return seen_by(boats_of(session), session.climate.phase, weather_of(session), point_px)


## la-humareda (guardacostas-stealth "The guard busy at someone else's fire"): whether the island's
## guard watches someone else's signal fire, not the sea, far from `point_px`: a squad is out for it
## and the point lies beyond its window. Read by name and by duck typing, as the creature world is:
## naming the keeper's class here would close a load cycle.
static func busy_elsewhere(session: CoopSession, point_px: Vector2) -> bool:
	var keeper: Node = session.get_node_or_null(NodePath(HUMAREDA_NAME))
	if keeper == null or keeper.is_queued_for_deletion() or not keeper.has_method(&"hides_launch"):
		return false
	return keeper.call(&"hides_launch", point_px) == true


## candela-lejos (guardacostas-stealth "The guard drawn by your own fire"): the boat whose squad is ashore
## for the players' own smoke or noise and has spotted nobody, or null. Every peer.
static func lured_boat(session: CoopSession) -> Creature:
	for boat: Creature in boats_of(session):
		if boat.called_to != NO_CELL and boat.data.patrol.lure_beyond_tiles > 0.0:
			return boat
	return null


## candela-lejos: that boat when what it came for lies far enough from `point_px` that nobody sees a
## launch there, else null.
static func lure_far_from(session: CoopSession, point_px: Vector2) -> Creature:
	var boat: Creature = lured_boat(session)
	if boat == null:
		return null
	var at_px: Vector2 = (Vector2(boat.called_to) + Vector2(0.5, 0.5)) * TILE
	return boat if at_px.distance_to(point_px) > boat.data.patrol.lure_beyond_tiles * TILE else null


## Whether a launch at `point_px` must wait for the dark: a boat of `session`'s island sees it now
## and that boat's searchlight is off in this phase (by day the guard watches the whole sea). The
## objective row, the launch prompt and the vigilance's stay clock (primera-hora) read this one rule.
static func waits_for_dark(session: CoopSession, point_px: Vector2) -> bool:
	var boat: Creature = seen_in(session, point_px)
	return boat != null and not boat.data.patrol.searchlight_phases.has(session.climate.phase)


## The weather the island's boats run on: the host's creature world, else the shared sky.
static func weather_of(session: CoopSession) -> WeatherData:
	# Read by name and by duck typing: naming the island's class here would close a load cycle (the
	# island preloads the raft scene, whose routes read this sight).
	var spawner: Node = session.get_node_or_null(NodePath(CREATURES_NAME))
	var world: Object = spawner.get(&"world") if spawner != null else null
	if world != null and world.has_method(&"weather"):
		return world.call(&"weather") as WeatherData
	return WeatherManager.sky.weather.current


## lo-que-acaba-de-pasar: whether the weather over `session`'s island keeps the guard in port (a squall): no boat sees a
## launch, comes by, or goes back to watching the sea.
static func in_port(session: CoopSession) -> bool:
	var weather: WeatherData = weather_of(session) if is_instance_valid(session) else null
	return weather != null and weather.patrols_in_port


## Whether the boat is not here at all for that: one with its people ashore waits for them at the beach, rain or no rain.
static func tied_up(session: CoopSession) -> bool:
	return in_port(session) and not squad_out(session)


## lo-que-se-dice-y-lo-que-hay: whether the boat that goes round this island is tied up in port: PatrolForecast leaves the
## ones away out then, and whoever follows its rounds would have nothing to say of it. Not of one that goes out by day only.
static func round_in_port(session: CoopSession) -> bool:
	return tied_up(session) and boats_of(session).any(func(boat: Creature) -> bool: return PatrolForecast.seconds_to_pass(boat) >= 0.0)


## Whether a boat of `session`'s island has its people ashore, or rowing in or out.
static func squad_out(session: CoopSession) -> bool:
	return is_instance_valid(session) and boats_of(session).any(func(boat: Creature) -> bool: return boat.squad_state != PatrolRoute.Squad.NONE)


static func _sees(boat: Creature, phase: DataEnums.DayPhase, point_px: Vector2) -> bool:
	if boat == null or not is_instance_valid(boat) or boat.is_queued_for_deletion() or not boat.is_patrol():
		return false
	var patrol: PatrolData = boat.data.patrol
	# la-moto: a patrol off duty in this phase (the jet-ski at night) is in port and sees nothing.
	if not PatrolRoute.on_duty(boat.data, phase):
		return false
	# la-lancha-de-las-seis: a boat that passes by sees nothing while it is away, at any hour.
	if patrol.passes_by and not PatrolRoute.is_in_sight_state(boat.state_id):
		return false
	if not patrol.searchlight_phases.has(phase):
		return true
	if not boat.light_on or not PatrolRoute.is_in_sight_state(boat.state_id):
		return false
	# la-vigilancia: the reach at the boat's synced vigilance level.
	return Searchlight.at_level(patrol, boat.vigilance).is_lit(point_px / TILE, boat.position / TILE, boat.beam)


static func _member_index(boat: Creature) -> int:
	var route := boat.brain as PatrolRoute
	return route.member_index if route != null else 0

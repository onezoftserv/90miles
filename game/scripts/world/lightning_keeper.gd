class_name LightningKeeper
extends Node
## los-rayos (weather-daynight "Lightning comes with the storm key's storms" and the requirements after
## it): the lightning of the island the party stands on. The island furnishes it when a lightning
## weather (kind HAZARD, hazard STRIKE_TALLEST, trigger DURING_STATE) lists the island chain's family:
## a session child at the same path on every peer, gone with the island's other furniture.
## - Active while the sky blows a storm the weather lists (`requires_weather_ids`), or has one warned
##   with `LightningTuning.lead_s` or less to go.
## - Host: while active, a gap of the weather's interval (times 1 ± the tuning's spread) counts down on
##   the keeper's own dice; at its end a strike is marked: at the tallest point near one exposed,
##   standing player (a standing POI that draws lightning within the rod reach, else the player), or,
##   with nobody out, on such a POI or open land far from everyone. The weather's tell
##   (`warning_lead_s`) later the bolt falls there and strikes every exposed, standing player within
##   the splash (SurvivalMeters.harm, the cause `lightning`). A marked strike always falls.
## - Every peer: `marked` and `fell` (the host's own, a client's from the host's messages) for the
##   drawing (LightningView), the thunder and the line (LightningWatch). Nothing is kept for a joiner:
##   a strike is over within the tell.
## The same with exactly one player offline: the peer is the host and nothing is sent.

## A strike is marked at `point` (session space); it falls the weather's tell later.
signal marked(point: Vector2, strike: int)
## The bolt of strike `strike` fell at `point`.
signal fell(point: Vector2, strike: int)

const NAME: StringName = &"Lightning"
const TILE: float = 16.0
const HOST_ID: int = 1
## Mixed into the run seed so the strikes follow no other system's rolls: one for the gaps, one for
## where each strike goes, so the seconds of the strikes never depend on who was out.
const GAP_SALT: int = 7151
const PICK_SALT: int = 7159
## Tries at a land cell for a strike nobody stands under, on an island with no POI that draws it.
const SHOW_TRIES: int = 20

## The run-bot table's switch (`--lightning=0`): with it false the host marks nothing. The table sets
## it and puts it back; nothing in the game touches it.
static var enabled: bool = true

## The lightning weather this island has.
var weather: WeatherData = null
var tuning: LightningTuning = null
## Which island of the journey this is: seeds the dice and every bolt's jags.
var journey_index: int = 0
## Where a strike aimed near them goes instead (session space): the standing POIs that draw lightning.
var rods: Array[Vector2] = []
## The island's grid size, for a strike nobody stands under on an island with no rod.
var grid_size: Vector2i = Vector2i.ZERO
## Host's dice; seeded at the first gap from the run seed unless `seeded` is already true (a test sets
## both dice and the flag).
var gap_dice := RandomNumberGenerator.new()
var pick_dice := RandomNumberGenerator.new()
var seeded: bool = false
## Strikes marked on this island, on this peer (the last one's number).
var strikes: int = 0
## Host: players struck on this island.
var hits: int = 0
## Host: seconds to the next mark while active, below 0 while not.
var gap_left_s: float = -1.0
## Host: the strikes marked and not fallen yet: {point, strike, left_s}.
var falling: Array[Dictionary] = []
## This peer's drawing and thunder of the strikes.
var view: LightningView = null

var _session: CoopSession = null
var _sky: WorldSky = null


## Every peer: the keeper of the lightning on `chain`'s island in `session`, or null when no lightning
## weather lists the chain's family. `layout` gives the standing POIs, `size` the grid.
static func furnish(session: CoopSession, layout: IslandLayoutData, size: Vector2i, index: int, chain: ChainData, sky: WorldSky = null) -> LightningKeeper:
	var data: WeatherData = weather_for(chain)
	if data == null or session == null:
		return null
	var keeper := LightningKeeper.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, data, rods_of(layout), size, index, sky)
	return keeper


## The lightning weather that comes to `chain`'s islands, or null: the first in id order that strikes
## the tallest point during a state and lists the chain's family.
static func weather_for(chain: ChainData) -> WeatherData:
	if chain == null:
		return null
	for id: StringName in GameState.content.list_ids(&"weather"):
		var data := GameState.content.get_entry(&"weather", id) as WeatherData
		if is_lightning(data) and data.chain_families.has(chain.family):
			return data
	return null


## Whether `data` is a lightning weather.
static func is_lightning(data: WeatherData) -> bool:
	return data != null and data.kind == WeatherData.Kind.HAZARD and data.hazard == WeatherData.Hazard.STRIKE_TALLEST and data.trigger == WeatherData.Trigger.DURING_STATE


## The points (session space) of `layout`'s standing POIs that draw lightning, in id order.
static func rods_of(layout: IslandLayoutData) -> Array[Vector2]:
	var points: Array[Vector2] = []
	if layout == null:
		return points
	var ids: Array[StringName] = []
	for id: StringName in layout.poi_cells:
		ids.append(id)
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for id: StringName in ids:
		var poi := GameState.content.get_entry(&"pois", id) as PoiData
		if poi != null and poi.stands and poi.draws_lightning:
			points.append(IslandLayout.cell_center(layout.poi_cells[id]))
	return points


## The lightning of `session`'s island, or null.
static func of(session: CoopSession) -> LightningKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as LightningKeeper


## Whether `body` is low: crouched, or diving.
static func is_low(body: PlayerBody) -> bool:
	return (body.intent != null and body.intent.crouch) or body.movement_state == MovementStep.Move.DIVE


## Whether `body` is out in the storm with no shelter (el-ciclon's rule: on the island, on its feet,
## under no roof and in no dry pit).
static func is_exposed(body: PlayerBody) -> bool:
	return StormExposure.exposed(body.terrain, body.cell(), body.storm_out_in_it())


## Whether a strike can pick or strike `body`: exposed and not low.
static func can_strike(body: PlayerBody) -> bool:
	return body != null and is_exposed(body) and not is_low(body)


## Every peer: follows `data` on the session's sky (or `sky`).
func setup(session: CoopSession, data: WeatherData, rod_points: Array[Vector2], size: Vector2i, index: int, sky: WorldSky = null) -> void:
	_session = session
	weather = data
	tuning = LightningTuning.standard()
	rods = rod_points
	grid_size = size
	journey_index = index
	_sky = sky
	if _sky == null:
		_sky = session.sky if session != null and session.sky != null else WeatherManager.sky
	view = LightningView.new()
	add_child(view)
	view.bind(self)


func _process(delta: float) -> void:
	step(delta)


func is_host() -> bool:
	return _session != null and is_instance_valid(_session) and _session.is_inside_tree() and _session.multiplayer.is_server()


## Whether the lightning strikes now: a storm it comes with blows, or is warned with the lead or less
## to go.
func is_active() -> bool:
	if _sky == null or weather == null:
		return false
	var cycle: WeatherCycle = _sky.weather
	if cycle.current != null and weather.requires_weather_ids.has(cycle.current.id):
		return true
	return cycle.pending != null and weather.requires_weather_ids.has(cycle.pending.id) and cycle.pending_in_s <= tuning.lead_s


## Host: `delta` seconds of the lightning: the marked strikes fall when their tell is over, and while
## it is active the next gap counts down to a new mark. Clients only listen.
func step(delta: float) -> void:
	if not is_host():
		return
	var index: int = 0
	while index < falling.size():
		var strike: Dictionary = falling[index]
		strike["left_s"] = float(strike["left_s"]) - delta
		if float(strike["left_s"]) <= 0.0:
			falling.remove_at(index)
			_fall(strike["point"], int(strike["strike"]))
		else:
			index += 1
	if not enabled or not is_active():
		gap_left_s = -1.0
		return
	if gap_left_s < 0.0:
		gap_left_s = next_gap()
	gap_left_s -= delta
	while gap_left_s <= 0.0:
		mark_now()
		gap_left_s += next_gap()


## Host: the next gap between strikes, in seconds: the weather's interval times 1 ± the spread, drawn
## to the millisecond.
func next_gap() -> float:
	_seed_dice()
	var interval_ms: int = roundi(weather.hazard_interval_s * 1000.0)
	var spread_ms: int = roundi(weather.hazard_interval_s * tuning.interval_spread * 1000.0)
	return float(gap_dice.randi_range(interval_ms - spread_ms, interval_ms + spread_ms)) / 1000.0


## Host: marks a strike now where `aim` puts it (nothing when it finds no spot).
func mark_now() -> void:
	var point: Vector2 = aim()
	if point == Vector2.INF:
		return
	strikes += 1
	falling.append({"point": point, "strike": strikes, "left_s": weather.warning_lead_s})
	for peer: int in _peers_in_run():
		receive_mark.rpc_id(peer, point, strikes)
	marked.emit(point, strikes)


## Host: where a strike marked now goes (session space), or Vector2.INF for none: the tallest point
## near one exposed, standing player picked with the dice; with nobody out, a rod picked with the
## dice, else open land far from everyone.
func aim() -> Vector2:
	_seed_dice()
	var standing: Array[PlayerBody] = []
	for body: PlayerBody in _bodies():
		if can_strike(body):
			standing.append(body)
	if standing.is_empty():
		return _show_point()
	var target: PlayerBody = standing[pick_dice.randi_range(0, standing.size() - 1)]
	return tallest_near(target.position)


## The point a strike aimed at `at` goes to: the nearest rod within the rod reach, else `at`.
func tallest_near(at: Vector2) -> Vector2:
	var best: Vector2 = at
	var best_d: float = tuning.rod_reach_tiles * TILE
	for rod: Vector2 in rods:
		var d: float = rod.distance_to(at)
		if d <= best_d:
			best = rod
			best_d = d
	return best


# Host: a strike nobody stands under: a rod picked with the dice, else a land cell at least the show's
# clear reach from every player, else none.
func _show_point() -> Vector2:
	if not rods.is_empty():
		return rods[pick_dice.randi_range(0, rods.size() - 1)]
	if grid_size.x <= 0 or grid_size.y <= 0 or _session == null or _session.terrain == null:
		return Vector2.INF
	var clear: float = tuning.show_clear_tiles * TILE
	for attempt: int in SHOW_TRIES:
		var cell := Vector2i(pick_dice.randi_range(0, grid_size.x - 1), pick_dice.randi_range(0, grid_size.y - 1))
		if TerrainQuery.is_water(_session.terrain.terrain_at(cell)):
			continue
		var point: Vector2 = IslandLayout.cell_center(cell)
		var far: bool = true
		for body: PlayerBody in _bodies():
			if body.position.distance_to(point) < clear:
				far = false
				break
		if far:
			return point
	return Vector2.INF


# Host: the bolt of `strike` falls at `point`: every exposed, standing player within the splash loses
# the weather's damage; every client hears it.
func _fall(point: Vector2, strike: int) -> void:
	var reach: float = tuning.splash_tiles * TILE
	for body: PlayerBody in _bodies():
		if can_strike(body) and body.position.distance_to(point) <= reach:
			body.meters.harm(float(weather.hazard_damage), DeathCause.LIGHTNING)
			hits += 1
	for peer: int in _peers_in_run():
		receive_fall.rpc_id(peer, point, strike)
	fell.emit(point, strike)


## Clients: the host marked strike `strike` at `point`.
@rpc("authority", "call_remote", "reliable")
func receive_mark(point: Vector2, strike: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	strikes = maxi(strikes, strike)
	marked.emit(point, strike)


## Clients: the bolt of strike `strike` fell at `point`.
@rpc("authority", "call_remote", "reliable")
func receive_fall(point: Vector2, strike: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	fell.emit(point, strike)


# Host: the dice, seeded per island from the run seed at their first use unless a test seeded them.
func _seed_dice() -> void:
	if seeded:
		return
	seeded = true
	var run_seed: Variant = _session.world_state.get("run_seed", 0) if _session != null else 0
	var base: int = run_seed if run_seed is int else 0
	gap_dice.seed = hash([base, journey_index, GAP_SALT])
	pick_dice.seed = hash([base, journey_index, PICK_SALT])


# The players of the session, in peer order.
func _bodies() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if _session == null or not is_instance_valid(_session):
		return found
	var peers: Array[int] = _session.peer_ids()
	peers.sort()
	for peer: int in peers:
		var body: PlayerBody = _session.body(peer)
		if body != null:
			found.append(body)
	return found


# Host: the clients with a player in this run.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	if _session == null or not is_inside_tree():
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers

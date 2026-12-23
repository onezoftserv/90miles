class_name TrailKeeper
extends Node2D
## The island's trail of tracks on every peer (el-rastro "El rastro"). The island's creature
## spawner adds it to the session, so it goes with the island's other furniture when the party
## travels. Where the trail runs and what it ends in is worked out here, after the island is built,
## from the layout alone (its rows and its place in the journey), so every peer has the same marks
## with nothing sent and the generator untouched. Following it is the host's: by day, a living
## player who comes near the newest mark finds the next one, 3 to 5 in all, and near the end, what
## the trail ends in: a catch (a hutía, put at the end when the last mark is found, that runs if it
## sees them coming), an ambush (crabs out of the sand, which go home after a while) or the island's
## buried cache. The host tells every client how far the trail has been followed; a joiner gets it
## once its island has loaded. At night the tracks do not show and cannot be followed; a squall
## washes them away for good. la-mar-se-lo-lleva: a mark the sea stands over (the king tide) does not show
## and cannot be followed until it is dry again. Solo has no client, so nothing is sent.

## The trail was followed one step further, ended or was washed away, on this peer.
signal trail_changed

enum End {
	CATCH,
	AMBUSH,
	CACHE,
}

const NAME: StringName = &"Trails"
const MARK_NAME: String = "Mark%d"
## The host's peer id (CoopSession.HOST_ID; not read from there, which would load the session's
## scenes while this script compiles and close a loading ring through the island's scenes).
const HOST_ID: int = 1
const CACHES_NAME: StringName = &"BuriedCaches"
## Mixed into the layout's hash so the trail does not follow another system's rolls.
const SEED_SALT: int = 0x7ac5
## How many starts and ends a plan tries before the island has no trail.
const TRIES: int = 12

## One island's trail: what it ends in, the cells of its marks in order and the cell it ends at.
class Plan extends RefCounted:
	var kind: End = End.CATCH
	var marks: Array[Vector2i] = []
	var end: Vector2i = Vector2i(-1, -1)

var tuning: TrailTuning = TrailTuning.standard()
## The island's trail, or null when it has none.
var plan: Plan = null
## How many marks have been found (1 from the start: the first is there to be seen).
var revealed: int = 0
## The end was reached, and the trail was washed away.
var finished: bool = false
var washed: bool = false
## Host: the messages it sent (the solo test reads it), and what the end brought out.
var sent_count: int = 0
var catch_creature: Node2D = null
var ambushers: Array[Node2D] = []
var mark_nodes: Array[TrailMark] = []

var _session: CoopSession = null
var _world: CreatureWorld = null
var _ambush_left_s: float = 0.0
var _home_left_s: float = 0.0


## Every peer: the trail of the island `built` from `layout`, the journey's island number
## `journey_index`, in `session`. `world` is the host's creature world (the ends come out through it).
static func furnish(session: CoopSession, built: IslandLayout, nav: CreatureNav, layout: IslandLayoutData, journey_index: int, world: CreatureWorld) -> TrailKeeper:
	var keeper := TrailKeeper.new()
	keeper.name = NAME
	session.add_child(keeper)
	var caches: Array[Vector2i] = []
	# The island's buried caches, read by name (naming the class here loads in a ring).
	var buried: Node = session.get_node_or_null(NodePath(CACHES_NAME))
	if buried != null:
		caches.assign(buried.get(&"cells"))
	keeper.setup(session, world, make_plan(built, nav, keeper.tuning, layout_seed(layout, journey_index), caches))
	return keeper


## The seed of an island's trail: its rows and its place in the journey, which every peer has.
static func layout_seed(layout: IslandLayoutData, journey_index: int) -> int:
	if layout == null:
		return SEED_SALT
	return hash("\n".join(layout.rows)) ^ (journey_index * 7919) ^ SEED_SALT


## The trail of `built` for `trail_seed`, or null: none when the island's roll fails or no run of
## walkable ground fits. A cache trail ends at the first of `cache_cells`; the others end on a land
## cell. The marks lie evenly along the walked way from the start to the end.
static func make_plan(built: IslandLayout, nav: CreatureNav, numbers: TrailTuning, trail_seed: int, cache_cells: Array[Vector2i] = []) -> Plan:
	if built == null or nav == null or numbers == null:
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = trail_seed
	if rng.randf() >= numbers.island_chance:
		return null
	var count: int = rng.randi_range(numbers.marks.x, numbers.marks.y)
	var kind: End = _roll_kind(numbers, rng, not cache_cells.is_empty())
	var landing: Array[Vector2i] = built.landing_cells()
	var origin: Vector2i = built.solo_spawn if built.solo_spawn.x >= 0 else (landing[0] if not landing.is_empty() else Vector2i(-1, -1))
	if origin.x < 0:
		return null
	var from_landing: Dictionary[Vector2i, int] = built.walk_distances_from(origin)
	var taken: Dictionary[Vector2i, bool] = RaidDirector._taken(built)
	var dry: AStarGrid2D = nav.dry()
	var length: int = count * maxi(numbers.step_tiles, 1)
	for attempt: int in TRIES:
		var end := Vector2i(-1, -1)
		var start := Vector2i(-1, -1)
		if kind == End.CACHE:
			end = cache_cells[0]
			start = _pick(built.walk_distances_from(end), length, taken, from_landing, 0, rng)
		else:
			start = _pick(from_landing, -1, taken, from_landing, numbers.min_walk_tiles, rng)
			if start.x >= 0:
				end = _pick(built.walk_distances_from(start), length, taken, from_landing, 0, rng)
		if start.x < 0 or end.x < 0 or not CreatureNav.is_open(dry, start) or not CreatureNav.is_open(dry, end):
			continue
		var way: Array[Vector2i] = dry.get_id_path(start, end)
		if way.size() < count + 1:
			continue
		var made := Plan.new()
		made.kind = kind
		made.end = end
		for index: int in count:
			made.marks.append(way[roundi(float(index) * float(way.size() - 1) / float(count))])
		return made
	return null


## Every peer: builds the marks of `trail`. Call once, with this node in `session`.
func setup(session: CoopSession, world: CreatureWorld, trail: Plan) -> void:
	_session = session
	_world = world
	plan = trail
	if plan == null:
		return
	revealed = 1
	for index: int in plan.marks.size():
		var mark := TrailMark.new()
		mark.name = MARK_NAME % index
		mark.kind = plan.kind
		mark.position = CreatureNav.center_of(plan.marks[index])
		var next: Vector2i = plan.marks[index + 1] if index + 1 < plan.marks.size() else plan.end
		mark.toward = Vector2(next - plan.marks[index])
		add_child(mark)
		mark_nodes.append(mark)
	if session != null:
		session.join_state_sent.connect(_send_all)


## How many marks show in `phase`: the found ones by day, none at night or once washed away.
func shown(phase: DataEnums.DayPhase) -> int:
	if plan == null or washed or not tuning.phases.has(phase):
		return 0
	return revealed


## la-mar-se-lo-lleva: whether the sea stands over `cell` of the ground the session walks on now.
func under_water(cell: Vector2i) -> bool:
	return _session != null and is_instance_valid(_session) and _session.terrain != null \
			and TerrainQuery.is_water(_session.terrain.terrain_at(cell))


func _process(_delta: float) -> void:
	if plan == null:
		return
	var count: int = shown(WeatherManager.phase())
	for index: int in mark_nodes.size():
		mark_nodes[index].visible = index < count and not under_water(plan.marks[index])


func _physics_process(delta: float) -> void:
	if plan == null or _world == null or not _is_host():
		return
	step(delta, _world.players(), WeatherManager.phase(), WeatherManager.weather_id())


## Host: one tick. `bodies` are the living players, `phase` the day's, `weather_id` the sky's.
func step(delta: float, bodies: Array[PlayerBody], phase: DataEnums.DayPhase, weather_id: StringName) -> void:
	if plan == null:
		return
	_keep_ambush(delta)
	if washed:
		return
	if weather_id == tuning.washed_weather_id:
		washed = true
		_tell()
		return
	if finished or not tuning.phases.has(phase):
		return
	# Nobody reads a track through the water, and nothing waits at an end the sea covers.
	if under_water(plan.marks[revealed - 1]) or (revealed >= plan.marks.size() - 1 and under_water(plan.end)):
		return
	var reach: float = tuning.reveal_tiles * CreatureNav.TILE
	var newest: Vector2 = CreatureNav.center_of(plan.marks[revealed - 1])
	var at_end: Vector2 = CreatureNav.center_of(plan.end)
	for body: PlayerBody in bodies:
		if revealed < plan.marks.size():
			if body.global_position.distance_to(newest) <= reach:
				revealed += 1
				if revealed == plan.marks.size():
					_last_found()
				_tell()
				return
		elif body.global_position.distance_to(at_end) <= reach:
			finished = true
			_end_reached(body)
			_tell()
			return


## Client: how far the host's trail has been followed.
func apply_state(found: int, ended: bool, gone: bool) -> void:
	if plan == null:
		return
	revealed = clampi(found, 1, plan.marks.size())
	finished = ended
	washed = gone
	trail_changed.emit()


@rpc("authority", "call_remote", "reliable")
func receive_state(found: int, ended: bool, gone: bool) -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		apply_state(found, ended, gone)


# Host: the last mark was found; a catch is waiting at the end from now.
func _last_found() -> void:
	if plan.kind != End.CATCH or _world == null or not _world.can_spawn():
		return
	var data: CreatureData = _world.creature_data(tuning.catch_creature_id)
	var made: Creature = _world.spawn_creature(data, CreatureNav.center_of(plan.end))
	if made != null:
		made.world = _world
		made.nest = made.position
		catch_creature = made


# Host: `by` reached the end; an ambush comes out of the sand at them.
func _end_reached(by: PlayerBody) -> void:
	if plan.kind != End.AMBUSH or _world == null:
		return
	for made: Creature in Stir.call_out(CreatureNav.center_of(plan.end), tuning.ambush_creature_id, tuning.ambush_count, by, _world):
		ambushers.append(made)
	_ambush_left_s = tuning.ambush_s
	_home_left_s = Stir.HOME_MAX_S


# Host: the ambushers go home when their time is up and are taken off the island once there.
func _keep_ambush(delta: float) -> void:
	if ambushers.is_empty():
		return
	var force: bool = false
	if _ambush_left_s > 0.0:
		_ambush_left_s -= delta
		if _ambush_left_s <= 0.0:
			Stir.send_home(ambushers)
	else:
		_home_left_s -= delta
		force = _home_left_s <= 0.0
	ambushers = Stir.collect(ambushers, force)


# Host: every client with a player in the run learns where the trail stands.
func _tell() -> void:
	trail_changed.emit()
	if _session == null or not is_inside_tree():
		return
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			receive_state.rpc_id(peer, revealed, finished, washed)
			sent_count += 1


# Host: a joiner or a rejoined player gets the trail's state, after the world state that loads its island.
func _send_all(peer: int) -> void:
	if plan == null or not is_inside_tree() or not multiplayer.is_server() or not multiplayer.get_peers().has(peer):
		return
	if revealed > 1 or finished or washed:
		receive_state.rpc_id(peer, revealed, finished, washed)
		sent_count += 1


static func _roll_kind(numbers: TrailTuning, rng: RandomNumberGenerator, has_cache: bool) -> End:
	var weights: Array[float] = [maxf(numbers.catch_weight, 0.0), maxf(numbers.ambush_weight, 0.0), maxf(numbers.cache_weight, 0.0) if has_cache else 0.0]
	var total: float = weights[0] + weights[1] + weights[2]
	var roll: float = rng.randf() * total
	if total <= 0.0 or roll < weights[0]:
		return End.CATCH
	if roll < weights[0] + weights[1]:
		return End.AMBUSH
	return End.CACHE


# A free cell at walked distance `want` (or more, up to 2 over) in `walked`; with `want` below 0,
# any free cell at least `min_landing` walked from the landing. (-1, -1) when there is none.
static func _pick(walked: Dictionary[Vector2i, int], want: int, taken: Dictionary[Vector2i, bool], from_landing: Dictionary[Vector2i, int], min_landing: int, rng: RandomNumberGenerator) -> Vector2i:
	var free: Array[Vector2i] = []
	for cell: Vector2i in walked:
		if taken.has(cell) or from_landing.get(cell, -1) < min_landing:
			continue
		if want >= 0 and (walked[cell] < want or walked[cell] > want + 2):
			continue
		free.append(cell)
	if free.is_empty():
		return Vector2i(-1, -1)
	free.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return free[rng.randi_range(0, free.size() - 1)]


# Whether this peer is the host with a live connection. The keeper steps every frame and can
# outlive the connection (the host was lost): asking a closed peer is an engine error.
func _is_host() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return false
	return multiplayer.is_server()

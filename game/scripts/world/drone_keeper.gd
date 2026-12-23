class_name DroneKeeper
extends Node
## el-dron (island-generation "The drone over the far islands"; coop-networking "The drone on every
## peer"): the drone over the island the party stands on. The island furnishes it when the drone's set
## piece fits the island's chain (SetPieceSites.fits: the far and final bands) and the piece's roll holds
## for the island (SetPieceSites.rolled): a session child at the same path on every peer, gone with the
## island's other furniture.
## - Host: the drone comes at a moment on its own dice, within `after_landing_s` of the furnish. With
##   dice of its own it picks the player it comes for among those out on the island (else the island's
##   middle), a heading and a turn, and starts the pass (DroneFlight); every client in the run hears it.
## - Every peer: flies the pass from the host's word and counts its seconds itself, keeps one wave point
##   per player on that player's body while it flies (DroneWave), reads that it came when the pass starts
##   (a joiner during a pass reads nothing) and, when it has flown off with no wave seen, that it went
##   north; a player at sea or gone by a route reads neither. Its view draws it and plays its buzz.
## - Host: the moment waits while nobody is on the island, so a party that put to sea first never
##   sees it, and while the weather would not let it fly or see (`sees_through_the_sky`).
## - Host: a wave held to its end by a player out in the open within sight of the point under the drone
##   is seen: the run flag (`DroneTuning.flag`, one of the Strait's fisherman flags), the pass answered
##   (nothing more is offered), every client told; every peer's drone blinks green and dips.
## It calls nobody, lays nothing and moves nothing of the island's. Solo: the peer is the host and
## nothing is sent.

## The pass started on this peer (`live`: as it began, not caught up on a join).
signal pass_started(live: bool)
## A wave was seen.
signal seen()
## The pass is over on this peer.
signal pass_over()

const NAME: StringName = &"Dron"
const TILE: float = 16.0
const HOST_ID: int = CoopSession.HOST_ID
const SET_PIECES: StringName = &"set_pieces"
## Mixed into the set piece's dice, one for when it comes and one for whom, its heading and its turn.
const WHEN_SALT: String = "when"
const PICK_SALT: String = "pick"
## HUD lines (HudText.lines).
const CAME_LINE: StringName = &"drone_came"
const GONE_LINE: StringName = &"drone_gone"
## A sanity bound on a pass from a message: the point within this many pixels of the island's origin.
const MAX_POINT_PX: float = 65536.0

var tuning: DroneTuning = null
var piece: SetPieceData = null
var words: HudText = HudText.load_default()
## Which island of the journey this is (1-based): seeds the dice.
var journey_index: int = 0
## The island's grid size, for the middle when nobody is out.
var grid_size: Vector2i = Vector2i.ZERO
## Host: seconds until the pass starts; below 0 once it has started.
var come_in_s: float = 0.0
## The pass on this peer, or null before it.
var flight: DroneFlight = null
## Seconds into the pass on this peer.
var flown_s: float = 0.0
## A wave was seen on this pass.
var answered: bool = false
## The pass is over on this peer.
var over: bool = false
## Passes started and waves seen on this peer, and the HUD lines it said (tests, the run bot).
var passes: int = 0
var waves_seen: int = 0
var said: Array[StringName] = []
## Host: pass messages sent to clients (live, and to joiners).
var sent_count: int = 0
var view: DroneView = null

var _session: CoopSession = null
var _waves: Dictionary[int, DroneWave] = {}


## Every peer: the drone of the island `journey_index` (1-based) of `session`'s run, on an island of
## `chain` whose grid is `size`, or null when its set piece does not fit the chain or its roll does not
## hold there (never at run seed 0).
static func furnish(session: CoopSession, size: Vector2i, index: int, chain: ChainData) -> DroneKeeper:
	if session == null:
		return null
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = seed_value if seed_value is int else 0
	var of_piece: SetPieceData = piece_of(DroneTuning.standard())
	if not stands(of_piece, chain, run_seed, index):
		return null
	var keeper := DroneKeeper.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, size, index, run_seed)
	return keeper


## The set piece `of_tuning` flies for, or null.
static func piece_of(of_tuning: DroneTuning, catalog: ContentCatalog = null) -> SetPieceData:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if of_tuning == null or content == null or not content.has_entry(SET_PIECES, of_tuning.piece_id):
		return null
	return content.get_entry(SET_PIECES, of_tuning.piece_id) as SetPieceData


## Whether the drone comes to the island `index` of the run `run_seed`, of `chain`.
static func stands(of_piece: SetPieceData, chain: ChainData, run_seed: int, index: int) -> bool:
	return SetPieceSites.fits(of_piece, chain) and SetPieceSites.rolled(of_piece, run_seed, index)


## Seconds after the furnish at which the drone comes to the island `index` of the run `run_seed`.
static func come_after_s(of_tuning: DroneTuning, run_seed: int, index: int) -> float:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, index, String(of_tuning.piece_id), WHEN_SALT])
	return lerpf(of_tuning.after_landing_s.x, of_tuning.after_landing_s.y, dice.randf())


## The drone of `session`'s island, or null.
static func of(session: CoopSession) -> DroneKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as DroneKeeper


## Whether `body` is still on the island in any state (down, a captive or taken count): not gone by a
## route, not dead and not put to sea.
static func on_the_island(body: PlayerBody) -> bool:
	return body != null and body.meters != null and not (body.left_island or body.meters.dead or body._departed())


## Whether `body` stands out in the open, where the drone can see a wave: out on the island (on its
## feet, nobody's captive, not taken, not at sea), on a cell no roof or dry pit shelters, not swimming
## or diving.
static func in_the_open(body: PlayerBody) -> bool:
	if body == null or body.meters == null:
		return false
	if body.movement_state == MovementStep.Move.SWIM or body.movement_state == MovementStep.Move.DIVE:
		return false
	return StormExposure.exposed(body.terrain, body.cell(), body.storm_out_in_it())


## Every peer: follows the drone of island `index` in `session` (null in unit tests: then it is the
## host and sends nothing); the host's moment comes from `run_seed`.
func setup(session: CoopSession, size: Vector2i, index: int, run_seed: int = 0) -> void:
	_session = session
	tuning = DroneTuning.standard() if tuning == null else tuning
	piece = piece_of(tuning)
	grid_size = size
	journey_index = index
	come_in_s = come_after_s(tuning, run_seed, index)
	if view == null:
		view = DroneView.new()
		add_child(view)
		view.bind(self)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


func _physics_process(delta: float) -> void:
	step(delta)


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## `delta` seconds: the host counts down to the pass and starts it; every peer flies it, keeps the wave
## points on their players and ends it.
func step(delta: float) -> void:
	if over:
		return
	if flight == null:
		if is_host():
			come_in_s -= delta
			# Its moment waits while nobody is on the island (the party put to sea before it came), and for
			# the weather.
			if come_in_s <= 0.0 and _anyone_on_the_island() and sees_through_the_sky():
				start_pass()
		return
	flown_s += delta
	_keep_waves()
	if flight.over(flown_s):
		_end()


## cada-cosa-con-su-tiempo: whether the weather over the island lets it fly and see, as the plane asks.
func sees_through_the_sky() -> bool:
	var sky: WorldSky = _session.sky if _session != null and _session.sky != null else WeatherManager.sky
	return sky == null or sky.clear_from_above()


## Host: the pass starts now, over the player its dice pick among those out on the island (the island's
## middle with nobody out), with their heading and turn; every client in the run hears it.
func start_pass() -> void:
	if flight != null or over:
		return
	var dice := RandomNumberGenerator.new()
	var seed_value: Variant = _session.world_state.get("run_seed", 0) if _session != null else 0
	dice.seed = hash([seed_value if seed_value is int else 0, journey_index, String(tuning.piece_id), PICK_SALT])
	var out: Array[PlayerBody] = []
	for body: PlayerBody in _bodies():
		if body.storm_out_in_it():
			out.append(body)
	var at: Vector2 = IslandLayout.cell_center(grid_size / 2)
	if not out.is_empty():
		at = out[dice.randi_range(0, out.size() - 1)].position
	var angle: float = dice.randf() * TAU
	var way: int = 1 if dice.randf() < 0.5 else -1
	come_in_s = -1.0
	_fly(at, angle, way, 0.0, false)
	for peer: int in _peers_in_run():
		receive_pass.rpc_id(peer, at, angle, way)
		sent_count += 1
	_began(true)


## The point on the ground under the drone now (session space), or Vector2.INF with no pass flying.
func ground() -> Vector2:
	if flight == null or over:
		return Vector2.INF
	return flight.ground_at(flown_s)


## Whether the drone is in the air over the island now.
func flying() -> bool:
	return flight != null and not over


## Whether `body` may wave now: the drone flies with no wave seen yet, and `body` stands out in the open
## within sight of the point under it.
func can_wave(body: PlayerBody) -> bool:
	if not flying() or answered or body == null:
		return false
	return in_the_open(body) and body.position.distance_to(ground()) <= tuning.sight_tiles * TILE


## Host: `body`'s wave was held to its end. Seen when it may still wave: the run flag, the pass answered,
## every client told.
func waved(body: PlayerBody) -> void:
	if not is_host() or not can_wave(body):
		return
	answered = true
	waves_seen += 1
	if _session != null and _session.run_record != null and not tuning.flag.is_empty():
		_session.run_record.set_flag(tuning.flag)
	for peer: int in _peers_in_run():
		receive_seen.rpc_id(peer)
	seen.emit()


## Clients: the host started the pass over `at`, flying in at `angle`, turning `way`.
@rpc("authority", "call_remote", "reliable")
func receive_pass(at: Vector2, angle: float, way: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or flight != null or over or not _valid(at, angle, way):
		return
	_fly(at, angle, way, 0.0, false)
	_began(true)


## Clients, a joiner or a player back in the run: the pass the host is flying, `flown` seconds along,
## `was_seen` if a wave was seen. No line.
@rpc("authority", "call_remote", "reliable")
func receive_pass_state(at: Vector2, angle: float, way: int, flown: float, was_seen: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or flight != null or over or not _valid(at, angle, way):
		return
	if not is_finite(flown) or flown < 0.0:
		return
	_fly(at, angle, way, flown, was_seen)
	_began(false)


## Clients: the host saw a wave.
@rpc("authority", "call_remote", "reliable")
func receive_seen() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or flight == null or answered:
		return
	answered = true
	waves_seen += 1
	seen.emit()


func _fly(at: Vector2, angle: float, way: int, flown: float, was_seen: bool) -> void:
	flight = DroneFlight.make(at, angle, way, tuning)
	flown_s = minf(flown, flight.duration_s())
	answered = was_seen
	passes += 1
	_keep_waves()


func _began(live: bool) -> void:
	if live:
		_say(CAME_LINE)
	pass_started.emit(live)
	if flight.over(flown_s):
		_end()


func _end() -> void:
	if over:
		return
	over = true
	_drop_waves()
	if not answered:
		_say(GONE_LINE)
	pass_over.emit()


# This peer's player reads `key` while on the island: at sea, or gone by a route, it reads nothing.
func _say(key: StringName) -> void:
	if not _own_on_the_island():
		return
	said.append(key)
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, words.line(key, "es"), words.line(key, "en"))


# Every peer, while the drone flies: one wave point per player, on that player's body; a player gone
# takes theirs.
func _keep_waves() -> void:
	if not flying():
		_drop_waves()
		return
	var here: Dictionary[int, PlayerBody] = {}
	for body: PlayerBody in _bodies():
		var peer: int = _session.peer_of(body) if _session != null else 0
		here[peer] = body
	for peer: int in _waves.keys():
		if not here.has(peer) or not is_instance_valid(_waves[peer]) or _waves[peer].body != here[peer]:
			if is_instance_valid(_waves[peer]):
				_waves[peer].queue_free()
			_waves.erase(peer)
	for peer: int in here:
		var wave: DroneWave = _waves.get(peer)
		if wave == null:
			wave = DroneWave.new()
			wave.name = DroneWave.NAME_FORMAT % peer
			wave.setup(self, here[peer], tuning.wave_hold_s)
			wave.interacted.connect(_on_waved.bind(wave))
			add_child(wave)
			_waves[peer] = wave
		wave.global_position = here[peer].global_position


func _drop_waves() -> void:
	for peer: int in _waves.keys():
		if is_instance_valid(_waves[peer]):
			_waves[peer].queue_free()
	_waves.clear()


## The wave point of `peer`'s player while the drone flies, or null (tests).
func wave_of(peer: int) -> DroneWave:
	var wave: DroneWave = _waves.get(peer)
	return wave if is_instance_valid(wave) else null


func _on_waved(by: Node, wave: DroneWave) -> void:
	if by == wave.body:
		waved(wave.body)


# Host: a joiner or a player back in the run hears the pass while it flies, after the world state that
# loads its island.
func _send_to(peer: int) -> void:
	if not is_host() or not is_inside_tree() or peer == HOST_ID or not flying():
		return
	if not multiplayer.get_peers().has(peer):
		return
	receive_pass_state.rpc_id(peer, flight.point, flight.heading, flight.turn, flown_s, answered)
	sent_count += 1


static func _valid(at: Vector2, angle: float, way: int) -> bool:
	return at.is_finite() and absf(at.x) <= MAX_POINT_PX and absf(at.y) <= MAX_POINT_PX and is_finite(angle) and (way == 1 or way == -1)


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


# Whether any player of the session is on the island (with no session, a test's host: yes).
func _anyone_on_the_island() -> bool:
	if _session == null:
		return true
	for body: PlayerBody in _bodies():
		if on_the_island(body):
			return true
	return false


# Whether this peer's own player is on the island (with no session or out of the tree, a test's: yes).
func _own_on_the_island() -> bool:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return true
	return on_the_island(_session.body(_session.multiplayer.get_unique_id()))


# Host: the clients with a player in this run.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	if _session == null or not is_inside_tree() or not _session.is_inside_tree():
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers

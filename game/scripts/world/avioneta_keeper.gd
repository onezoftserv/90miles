class_name AvionetaKeeper
extends Node
## la-avioneta (island-generation "The patrol plane"; coop-networking "The patrol plane on every peer"):
## the American patrol plane over the island the party stands on. The island furnishes it when the
## plane's set piece fits the island's chain and its roll holds there: a session child at the same path
## on every peer, gone with the island's other furniture.
## - Host: once a run, by day and in weather it can see through, some time after the landing, it flies
##   `looks` passes, each over a player out on the island. What it sees for `spot_s` within `sight_tiles`
##   of the point under it is a player in the open and not hidden, or a lit fire. Then it has seen the
##   party: the run flag that radios the American cutter (CutterTuning.radio_flags), its wings rocked,
##   and its next pass is a drop: a box of water and food comes down by parachute by the place it saw,
##   and lies there as pick-ups.
## - A party it never sees gets neither the box nor the cutter.
## - Every peer: flies each pass from the host's word, counts its seconds itself and reads the lines (a
##   joiner reads none; a player off the island reads none). Its view draws it and plays its engine.
## Solo: the peer is the host and nothing is sent.

## The plane has seen the party.
signal saw()
## It is gone for this stay.
signal gone()

const NAME: StringName = &"Avioneta"
const TILE: float = 16.0
const HOST_ID: int = CoopSession.HOST_ID
const SET_PIECES: StringName = &"set_pieces"
const WHEN_SALT: String = "when"
const PICK_SALT: String = "pick"
## HUD lines (HudText.lines); the one for a party it saw is the flag's own (HudText.flag_lines).
const CAME_LINE: StringName = &"avioneta_came"
const GONE_LINE: StringName = &"avioneta_gone"
## A sanity bound on a pass from a message.
const MAX_POINT_PX: float = 65536.0

var tuning: AvionetaTuning = null
var piece: SetPieceData = null
var words: HudText = HudText.load_default()
var journey_index: int = 0
## Host: the land its box may lie on (RouteFinds.cells), and the middle of the island.
var land: Array[Vector2i] = []
var middle: Vector2 = Vector2.ZERO
## Host: seconds until it may come.
var come_in_s: float = 0.0
## The pass on this peer (null between and before them), and the seconds into it.
var flight: AvionetaPass = null
var flown_s: float = 0.0
## Passes started on this peer, and whether it has seen the party, dropped the box and gone.
var passes: int = 0
var seen: bool = false
var dropped: bool = false
var over: bool = false
## Host: what it laid.
var laid: Array[WorldItem] = []
## The HUD lines this peer's player read (tests).
var said: Array[StringName] = []
## Host: messages sent to clients.
var sent_count: int = 0
var view: AvionetaView = null

var _session: CoopSession = null
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
# Host: seconds each player has been in its sight on this pass, and the fires.
var _exposed_s: Dictionary[PlayerBody, float] = {}
var _fire_s: float = 0.0
var _seen_at: Vector2 = Vector2.INF
# lo-que-hay-aqui: what this peer read as it came, which asks whether to hide; "" once it is off the row.
var _asked: String = ""


## Every peer: the plane of the island `index` (1-based) of `session`'s run, on `built` of `chain`, or
## null when its set piece does not fit the chain or its roll does not hold (never at run seed 0).
static func furnish(session: CoopSession, built: IslandLayout, index: int, chain: ChainData) -> AvionetaKeeper:
	if session == null or built == null:
		return null
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = seed_value if seed_value is int else 0
	var of_piece: SetPieceData = piece_of(AvionetaTuning.standard())
	if not SetPieceSites.fits(of_piece, chain) or not SetPieceSites.rolled(of_piece, run_seed, index):
		return null
	var keeper := AvionetaKeeper.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, index, run_seed, IslandLayout.cell_center(built.size / 2), RouteFinds.cells(built))
	return keeper


## The set piece `of_tuning` flies for, or null.
static func piece_of(of_tuning: AvionetaTuning, catalog: ContentCatalog = null) -> SetPieceData:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if of_tuning == null or content == null or not content.has_entry(SET_PIECES, of_tuning.piece_id):
		return null
	return content.get_entry(SET_PIECES, of_tuning.piece_id) as SetPieceData


## The plane of `session`'s island, or null.
static func of(session: CoopSession) -> AvionetaKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as AvionetaKeeper


## Whether it would see `body` right under it: out on the island (not down, a captive, taken, gone or at
## sea), not hidden (crouched in the scrub, in the mangrove, under a roof, dived) and under no shelter.
static func shows(body: PlayerBody) -> bool:
	if body == null or body.meters == null or not body.storm_out_in_it():
		return false
	if body.stealth_state != MovementStep.Stealth.VISIBLE:
		return false
	return body.terrain == null or not body.terrain.is_sheltered(body.cell())


## Every peer (null `session` in unit tests: then it is the host and sends nothing).
func setup(session: CoopSession, index: int, run_seed: int = 0, island_middle: Vector2 = Vector2.ZERO, island_land: Array[Vector2i] = []) -> void:
	_session = session
	tuning = AvionetaTuning.standard() if tuning == null else tuning
	piece = piece_of(tuning)
	journey_index = index
	middle = island_middle
	land = island_land
	_dice.seed = hash([run_seed, index, String(tuning.piece_id), WHEN_SALT])
	come_in_s = lerpf(tuning.after_landing_s.x, tuning.after_landing_s.y, _dice.randf())
	_dice.seed = hash([run_seed, index, String(tuning.piece_id), PICK_SALT])
	if view == null:
		view = AvionetaView.new()
		add_child(view)
		view.bind(self)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


func _physics_process(delta: float) -> void:
	step(delta)
	_take_back()


func _exit_tree() -> void:
	if not _asked.is_empty():
		NoteLabel.take_off(_session, _asked)
	_asked = ""


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## `delta` seconds: the host waits for its moment, looks from the air, lays the box and starts each next
## pass; every peer flies the pass it was told of.
func step(delta: float) -> void:
	if over:
		return
	if flight == null:
		if is_host() and passes == 0:
			come_in_s -= delta
			if come_in_s <= 0.0 and may_come():
				_start_look()
		return
	flown_s += delta
	if not is_host():
		if flight.over(flown_s):
			flight = null
		return
	if flight.kind == AvionetaPass.Kind.LOOK and not seen:
		_look(delta)
	if flight.kind == AvionetaPass.Kind.DROP and not dropped and flight.fall_share(flown_s) >= 1.0:
		_lay_box()
	if flight.over(flown_s):
		_next()


## Host: whether it comes now: the run has not met it, it is its time of day, the weather lets it see,
## somebody is on the island and no drone flies there.
func may_come() -> bool:
	if _session == null:
		return true
	if _session.run_record != null and _session.run_record.has_flag(tuning.met_flag):
		return false
	if not tuning.phases.has(_session.climate.phase) or not sees_through_the_sky():
		return false
	var drone := DroneKeeper.of(_session)
	if drone != null and drone.flying():
		return false
	for body: PlayerBody in _bodies():
		if DroneKeeper.on_the_island(body):
			return true
	return false


## Whether the weather over the island lets it fly and see: what keeps the patrol boats in port (a squall,
## the hurricane) or blinds a lookout (fog) does not.
func sees_through_the_sky() -> bool:
	var sky: WorldSky = _session.sky if _session != null and _session.sky != null else WeatherManager.sky
	return sky == null or sky.clear_from_above()


## The point on the ground under it now, or Vector2.INF when it is not flying.
func ground() -> Vector2:
	return flight.ground_at(flown_s) if flight != null and not over else Vector2.INF


func flying() -> bool:
	return flight != null and not over


# Host: the next pass that looks, over a player its dice pick among those out on the island.
func _start_look() -> void:
	var out: Array[PlayerBody] = []
	for body: PlayerBody in _bodies():
		if body.storm_out_in_it():
			out.append(body)
	var at: Vector2 = middle
	if not out.is_empty():
		at = out[_dice.randi_range(0, out.size() - 1)].position
	if passes == 0 and _session != null and _session.run_record != null and not tuning.met_flag.is_empty():
		_session.run_record.set_flag(tuning.met_flag)
	_start(AvionetaPass.Kind.LOOK, at, tuning.lead_s if passes == 0 else 0.0)


func _start(kind: AvionetaPass.Kind, at: Vector2, lead: float) -> void:
	# It comes in from either side first, and back the way it went after.
	var way: int = -flight.way if flight != null else (1 if _dice.randf() < 0.5 else -1)
	_exposed_s.clear()
	_fire_s = 0.0
	for peer: int in _peers_in_run():
		receive_pass.rpc_id(peer, int(kind), at, way, lead)
		sent_count += 1
	_fly(kind, at, way, lead, 0.0, true)


# Host: what is under it for `delta` seconds; the first player or fire in its sight long enough, and it
# has seen the party.
func _look(delta: float) -> void:
	if not sees_through_the_sky():
		return
	var under: Vector2 = ground()
	var reach: float = tuning.sight_tiles * TILE
	for body: PlayerBody in _bodies():
		if shows(body) and body.position.distance_to(under) <= reach:
			_exposed_s[body] = _exposed_s.get(body, 0.0) + delta
			if _exposed_s[body] >= tuning.spot_s:
				see(body.position)
				return
	for fire: Vector2 in fires():
		if fire.distance_to(under) <= reach:
			_fire_s += delta
			if _fire_s >= tuning.spot_s:
				see(fire)
			return


## Host: where this island's lit fires stand (session coordinates).
func fires() -> Array[Vector2]:
	var found: Array[Vector2] = []
	if _session == null or not is_inside_tree():
		return found
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and not WorldEvents.is_leaving(fire) and CoopSession.of(fire) == _session:
			found.append(_session.to_local(fire.global_position))
	return found


## Host: it saw the party at `at`: the American cutter hears of it, and its next pass is the drop.
func see(at: Vector2) -> void:
	if seen or not is_host():
		return
	_mark_seen()
	_seen_at = at
	if _session != null and _session.run_record != null and not tuning.flag.is_empty():
		_session.run_record.set_flag(tuning.flag)
	for peer: int in _peers_in_run():
		receive_seen.rpc_id(peer)


# Host: a pass is over: the drop when it has seen the party, another look while it has any, or it goes.
func _next() -> void:
	if flight.kind == AvionetaPass.Kind.DROP:
		_leave()
	elif seen:
		_start(AvionetaPass.Kind.DROP, box_point(_seen_at), 0.0)
	elif passes < tuning.looks:
		_start_look()
	else:
		_leave()


func _leave() -> void:
	for peer: int in _peers_in_run():
		receive_gone.rpc_id(peer)
	_go()


## Host: where the box comes down for a party seen at `at`: the nearest cell a player can walk to.
func box_point(at: Vector2) -> Vector2:
	var near: Array[Vector2i] = box_cells(at, 1)
	return IslandLayout.cell_center(near[0]) if not near.is_empty() else at


## Host: the `count` cells of `land` nearest `at`, nearest first.
func box_cells(at: Vector2, count: int) -> Array[Vector2i]:
	var sorted: Array[Vector2i] = land.duplicate()
	sorted.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var to_a: float = IslandLayout.cell_center(a).distance_squared_to(at)
		var to_b: float = IslandLayout.cell_center(b).distance_squared_to(at)
		return to_a < to_b or (to_a == to_b and (a.y < b.y or (a.y == b.y and a.x < b.x))))
	return sorted.slice(0, count)


# Host: the box is down: what was in it lies round it.
func _lay_box() -> void:
	dropped = true
	if _session == null:
		return
	if _session.run_record != null and not tuning.box_flag.is_empty():
		_session.run_record.set_flag(tuning.box_flag)
	var what: Dictionary[StringName, int] = tuning.drops_for(_session.peer_ids().size())
	var spots: Array[Vector2i] = box_cells(flight.point, what.size())
	var index: int = 0
	for id: StringName in what:
		if what[id] <= 0:
			continue
		var at: Vector2 = IslandLayout.cell_center(spots[index % spots.size()]) if not spots.is_empty() else flight.point
		var item: WorldItem = _session.spawn_pickup(id, what[id], at, 0.0, flight.point)
		if item != null:
			laid.append(item)
		index += 1


## Clients: the host started a pass.
@rpc("authority", "call_remote", "reliable")
func receive_pass(kind: int, at: Vector2, way: int, lead: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or over or not _valid(kind, at, way, lead):
		return
	_fly(kind as AvionetaPass.Kind, at, way, lead, 0.0, true)


## Clients, a joiner or a player back in the run: the pass the host is flying, `flown` seconds along. No
## line.
@rpc("authority", "call_remote", "reliable")
func receive_pass_state(kind: int, at: Vector2, way: int, lead: float, flown: float, was_seen: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or over or not _valid(kind, at, way, lead) or not is_finite(flown) or flown < 0.0:
		return
	seen = was_seen
	_fly(kind as AvionetaPass.Kind, at, way, lead, flown, false)


## Clients: the host's plane saw the party.
@rpc("authority", "call_remote", "reliable")
func receive_seen() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or seen:
		return
	_mark_seen()


## Clients: it is gone.
@rpc("authority", "call_remote", "reliable")
func receive_gone() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or over:
		return
	_go()


func _fly(kind: AvionetaPass.Kind, at: Vector2, way: int, lead: float, flown: float, live: bool) -> void:
	flight = AvionetaPass.make(kind, at, way, lead, tuning)
	flown_s = minf(flown, flight.duration_s())
	passes += 1
	if live and passes == 1:
		_say(CAME_LINE)


func _mark_seen() -> void:
	seen = true
	saw.emit()


func _go() -> void:
	over = true
	flight = null
	if not seen:
		_say(GONE_LINE)
	gone.emit()


func _say(key: StringName) -> void:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		said.append(key)
		return
	if not DroneKeeper.on_the_island(_session.body(_session.multiplayer.get_unique_id())):
		return
	said.append(key)
	NoteLabel.show_in(_session, words.line(key, "es"), words.line(key, "en"))
	if key == CAME_LINE:
		_asked = words.line(key, "en" if CoopSession.locale_of(_session).begins_with("en") else "es")


# lo-que-hay-aqui: whoever has put to sea has nowhere to hide: the question goes off their row.
func _take_back() -> void:
	if _asked.is_empty() or _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return
	if DroneKeeper.on_the_island(_session.body(_session.multiplayer.get_unique_id())):
		return
	NoteLabel.take_off(_session, _asked)
	_asked = ""


# Host: a joiner or a player back in the run hears of the pass it flies, after the world state that
# loads its island.
func _send_to(peer: int) -> void:
	if not is_host() or not is_inside_tree() or peer == HOST_ID or not flying() or not multiplayer.get_peers().has(peer):
		return
	receive_pass_state.rpc_id(peer, int(flight.kind), flight.point, flight.way, flight.lead_s, flown_s, seen)
	sent_count += 1


static func _valid(kind: int, at: Vector2, way: int, lead: float) -> bool:
	return kind >= 0 and kind < AvionetaPass.Kind.size() and at.is_finite() and absf(at.x) <= MAX_POINT_PX \
		and absf(at.y) <= MAX_POINT_PX and (way == 1 or way == -1) and is_finite(lead) and lead >= 0.0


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
	if _session == null or not is_inside_tree() or not _session.is_inside_tree():
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers

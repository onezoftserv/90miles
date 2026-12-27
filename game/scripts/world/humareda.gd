class_name Humareda
extends Node
## la-humareda (island-generation "Someone else's signal fire"; guardacostas-stealth "The guard busy at
## someone else's fire"; coop-networking "Someone else's fire on every peer"): the signal fire someone
## else lit on the far point of the island the party stands on. The island furnishes it when the piece
## fits the island's own family (SetPieceSites.fits_family: the families whose patrol lands squads) and
## its roll holds for the island (SetPieceSites.rolled): a session child at the same path on every
## peer, gone with the island's other furniture.
## - Host: the fire is lit at a moment on its own dice, within `light_after_s` of the furnish, once a
##   player is on the island and no squall would put it out, unless the run lit it on an earlier island
##   (its flag); on the far point
##   (`far_point`): an ordinary fire spawned lit on every peer, burning `burn_s`. The run flag is set and
##   every client in the run hears where it stands.
## - Host: when it still burns `draw_after_s` after the lighting and no boat has docked for it, the
##   patrol is brought sooner (InformerKeeper.hurry); the patrol's own smoke rule does the rest. When it
##   goes out before any boat docked for it, every client hears it went out unseen.
## - Host: while a boat's squad is out for it (docked for its smoke), the guard is busy; every client
##   hears when that starts and ends. un-texto-a-la-vez: it ends `back_after_s` after the last squad is
##   back aboard, so with two boats at it the word and the way out do not flip by the second.
## - Every peer: `hides_launch` (read by LaunchSight by name) says a launch far from the fire is seen by
##   no boat while the guard is busy; this peer's player, on the island, reads each line, the compass
##   point from their own place. A joiner hears the state after its join state, with no line.
## Solo: the peer is the host and nothing is sent.

## The fire was lit at `at` (session space) on this peer (`live`: as it happened, not caught up).
signal lit(at: Vector2, live: bool)
## The guard started (true) or stopped (false) being busy with the fire on this peer.
signal busy_changed(on: bool)
## The fire went out before any boat docked for it, on this peer.
signal unseen()
## recien-llegao, sound only (GuardWord): this peer's player reads the line `key`.
signal told(key: StringName)

## Its node name in the session (LaunchSight.HUMAREDA_NAME reads it).
const NAME: StringName = &"Humareda"
const TILE: float = 16.0
const HOST_ID: int = CoopSession.HOST_ID
const SET_PIECES: StringName = &"set_pieces"
const RECIPES: StringName = &"recipes"
const WEATHER: StringName = &"weather"
## The fire it lights is the players' own fire.
const FIRE_RECIPE_ID: StringName = &"fire"
## Mixed into the set piece's dice for the moment it is lit.
const WHEN_SALT: String = "when"
## The cause a boat docks with for a fire's smoke (PatrolRoute._watch_smoke).
const SMOKE_CAUSE: StringName = &"smoke"
## Pixels within which a boat's dock point is this fire.
const SAME_POINT_PX: float = 1.0
## HUD lines (HudText.lines): where the smoke rose, by the compass point from the reader.
const LIT_NORTH: StringName = &"humareda_lit_n"
const LIT_SOUTH: StringName = &"humareda_lit_s"
const LIT_EAST: StringName = &"humareda_lit_e"
const LIT_WEST: StringName = &"humareda_lit_w"
const BUSY_LINE: StringName = &"humareda_busy"
## la-ultima-lectura: BUSY_LINE's words while the smoke's own line is still up: they go on from it.
const LIT_BUSY_LINE: StringName = &"humareda_lit_busy"
const WATCHING_LINE: StringName = &"humareda_watching"
const UNSEEN_LINE: StringName = &"humareda_unseen"
## No point yet: the fire is not lit.
const NO_POINT: Vector2 = Vector2.INF
const NO_CELL: Vector2i = Vector2i(-1, -1)
## A sanity bound on a point from a message: within this many pixels of the island's origin.
const MAX_POINT_PX: float = 65536.0

var tuning: HumaredaTuning = null
var piece: SetPieceData = null
var words: HudText = HudText.load_default()
## Which island of the journey this is (1-based): seeds the dice.
var journey_index: int = 0
## The island's grid size and its raft site (NO_CELL without one), for the far point.
var grid_size: Vector2i = Vector2i.ZERO
var raft_site: Vector2i = NO_CELL
## Host: seconds until the moment it is lit; it waits at 0 while nobody is on the island.
var light_in_s: float = 0.0
## Host: seconds since it was lit.
var lit_for_s: float = 0.0
## Where the fire stands (session space), NO_POINT before it is lit.
var fire_px: Vector2 = NO_POINT
## The guard is busy with it: a squad is out for its smoke.
var busy: bool = false
## It went out before any boat docked for it.
var went_unseen: bool = false
## Host: a boat has docked for it.
var seen: bool = false
## Host: the draw's moment has passed (the patrol brought sooner, or no need).
var drawn: bool = false
## Host: seconds since the last squad out for it was back aboard.
var back_for_s: float = 0.0
## Host: nothing more to light (lit, or no cell for it).
var done: bool = false
## Host: the fire it lit (the session's structure).
var fire: Fire = null
## Host: how many boats the draw brought sooner (tests).
var hurried: int = 0
## The HUD lines this peer said, and the host's messages to clients (tests, the run bot).
var said: Array[StringName] = []
var sent_count: int = 0

var _session: CoopSession = null
# la-ultima-lectura: the line this peer read of where the smoke rose, or "".
var _lit_key: StringName = &""
# Host: where the fire stands in the tree's space (a boat's smoke alert is raised there).
var _fire_global: Vector2 = NO_POINT


## Every peer: the signal fire of the island `index` (1-based) of `session`'s run, on an island of
## `family` whose grid is `size` and whose raft site is `site` (NO_CELL without one), or null when its
## set piece does not fit the family or its roll does not hold there (never at run seed 0). The run
## flag is not read here: a joiner's flags may come before or after its island is built, and the
## keeper must stand at the same path on every peer for the host's messages. The host reads it at the
## moment (`light_now`).
static func furnish(session: CoopSession, family: DataEnums.ChainFamily, size: Vector2i, site: Vector2i, index: int) -> Humareda:
	if session == null:
		return null
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = seed_value if seed_value is int else 0
	var of_tuning: HumaredaTuning = HumaredaTuning.standard()
	if not stands(piece_of(of_tuning), family, run_seed, index):
		return null
	var keeper := Humareda.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, size, site, index, run_seed)
	return keeper


## The set piece `of_tuning` lights, or null.
static func piece_of(of_tuning: HumaredaTuning, catalog: ContentCatalog = null) -> SetPieceData:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if of_tuning == null or content == null or not content.has_entry(SET_PIECES, of_tuning.piece_id):
		return null
	return content.get_entry(SET_PIECES, of_tuning.piece_id) as SetPieceData


## Whether the signal fire stands on the island `index` of the run `run_seed`, of `family`.
static func stands(of_piece: SetPieceData, family: DataEnums.ChainFamily, run_seed: int, index: int) -> bool:
	return SetPieceSites.fits_family(of_piece, family) and SetPieceSites.rolled(of_piece, run_seed, index)


## Seconds after the furnish at which the fire is lit on the island `index` of the run `run_seed`.
static func light_after(of_tuning: HumaredaTuning, run_seed: int, index: int) -> float:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, index, String(of_tuning.piece_id), WHEN_SALT])
	return lerpf(of_tuning.light_after_s.x, of_tuning.light_after_s.y, dice.randf())


## The signal fire of `session`'s island, or null.
static func of(session: CoopSession) -> Humareda:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as Humareda


## The far point of an island whose ground is `terrain`, `size` cells: among the cells where the fire
## recipe `recipe` may stand (SitePlacer.ground_fits, `taken` the spots already built on), under no roof
## and within `sea_tiles` of the open sea (`triggers`, the smoke rule's distance), the cell whose
## distance to the nearest of `anchors` (session space: the players and the raft site) is greatest; a
## tie goes to the first in reading order. NO_CELL when there is none. With no anchor, the first cell.
static func far_point(terrain: TerrainQuery, size: Vector2i, triggers: PatrolTriggers, recipe: RecipeData, taken: Array[Vector2], anchors: Array[Vector2], sea_tiles: float) -> Vector2i:
	var best: Vector2i = NO_CELL
	var best_px: float = -1.0
	if terrain == null or triggers == null or recipe == null:
		return best
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			var to_sea: float = triggers.distance_at(cell)
			if to_sea <= PatrolTriggers.NOT_LAND or to_sea > sea_tiles + 0.001 or terrain.is_roofed(cell):
				continue
			if not SitePlacer.ground_fits(cell, recipe, terrain, taken):
				continue
			var centre: Vector2 = IslandLayout.cell_center(cell)
			var nearest: float = INF
			for anchor: Vector2 in anchors:
				nearest = minf(nearest, centre.distance_to(anchor))
			if anchors.is_empty():
				nearest = 0.0
			if nearest > best_px:
				best_px = nearest
				best = cell
	return best


## The line key for smoke seen at `offset` (the fire's place less the reader's, session space): the
## larger of the two offsets names the compass point (north is up the screen; a tie reads east or west).
static func lit_line(offset: Vector2) -> StringName:
	if absf(offset.x) >= absf(offset.y):
		return LIT_EAST if offset.x >= 0.0 else LIT_WEST
	return LIT_SOUTH if offset.y > 0.0 else LIT_NORTH


## Every peer: follows the signal fire of island `index` in `session` (null in unit tests: then it is
## the host and sends nothing); the host's moment comes from `run_seed`.
func setup(session: CoopSession, size: Vector2i, site: Vector2i, index: int, run_seed: int = 0) -> void:
	_session = session
	tuning = HumaredaTuning.standard() if tuning == null else tuning
	piece = piece_of(tuning)
	grid_size = size
	raft_site = site
	journey_index = index
	light_in_s = light_after(tuning, run_seed, index)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)


func _physics_process(delta: float) -> void:
	step(delta)


func is_host() -> bool:
	return _session == null or not is_inside_tree() or not _session.is_inside_tree() or _session.multiplayer.is_server()


## Whether a launch at `point_px` (the tree's space, as LaunchSight reads it) is seen by no boat now: the
## guard is busy with the fire and the point lies more than `unseen_beyond_tiles` from it. Every peer.
func hides_launch(point_px: Vector2) -> bool:
	if not busy or fire_px == NO_POINT or tuning == null:
		return false
	var local: Vector2 = point_px
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		local = _session.to_local(point_px)
	return local.distance_to(fire_px) > tuning.unseen_beyond_tiles * TILE


## Whether the fire is lit on this peer's word (it may have gone out since).
func was_lit() -> bool:
	return fire_px != NO_POINT


## Host: whether the fire it lit still burns.
func burning() -> bool:
	return fire != null and is_instance_valid(fire) and not fire.is_queued_for_deletion() and fire.lit


## `delta` seconds, on the host: the moment, the draw, the fire gone out unseen and the guard busy.
func step(delta: float) -> void:
	if not is_host():
		return
	if not done:
		light_in_s -= delta
		# Its moment waits while nobody is on the island (the party put to sea before it came), and
		# while the weather puts fires out (a squall): nobody lights a signal fire in it.
		if light_in_s <= 0.0 and _anyone_on_the_island() and not weather_douses():
			light_now()
		return
	if fire_px == NO_POINT:
		return
	lit_for_s += delta
	var docked: bool = _docked_for_fire()
	if docked:
		seen = true
	if not drawn and lit_for_s >= tuning.draw_after_s:
		drawn = true
		if not seen and burning():
			hurried = InformerKeeper.hurry(_session)
	if not seen and not burning():
		mark_unseen()
	back_for_s = 0.0 if docked else back_for_s + delta
	if docked or back_for_s >= tuning.back_after_s:
		set_busy(docked)


## Host: the guard is busy with the fire (`on`), or no longer: every client in the run hears it, and
## this peer's player reads its line. Nothing when it already is so.
func set_busy(on: bool) -> void:
	if on == busy or not is_host():
		return
	busy = on
	for peer: int in _peers_in_run():
		receive_busy.rpc_id(peer, on)
		sent_count += 1
	_say_busy()
	busy_changed.emit(on)


# The guard is busy with the fire, or done with it. Not that they watch the sea again while another call has them
# ashore far from the raft (LureWatch says it when they are back from that one), nor in a squall or in fog, when no
# boat sees anything (palabra-de-balsero): the player's own bubble tells what the rain is good for.
func _say_busy() -> void:
	if is_instance_valid(_session) and LaunchSight.blind_in(LaunchSight.weather_of(_session)):
		return
	if busy:
		_say(BUSY_LINE)
	elif not _is_lured_away():
		_say(WATCHING_LINE)


func _is_lured_away() -> bool:
	if not is_instance_valid(_session):
		return false
	var raft: Vector2 = Objective.launch_point(_session)
	return raft != Vector2.ZERO and LaunchSight.lure_far_from(_session, raft) != null


## Host: the fire went out before any boat docked for it: every client in the run hears it, and this
## peer's player reads its line, once.
func mark_unseen() -> void:
	if went_unseen or not is_host():
		return
	went_unseen = true
	for peer: int in _peers_in_run():
		receive_unseen.rpc_id(peer)
		sent_count += 1
	_say(UNSEEN_LINE)
	unseen.emit()


## Whether the weather over the island now puts fires out (a squall: its `fire_extinguish_s`), read
## from the session's climate as a fire reads it; with no session or no weather, no.
func weather_douses() -> bool:
	if _session == null or not is_instance_valid(_session) or _session.climate == null:
		return false
	var id: StringName = _session.climate.weather_id
	if id.is_empty() or not GameState.content.has_entry(WEATHER, id):
		return false
	var weather := GameState.content.get_entry(WEATHER, id) as WeatherData
	return weather != null and weather.fire_extinguish_s >= 0.0


## Host: lights the fire now on the far point from the players on the island and the raft site, sets
## the run flag and tells every client in the run where. When the run lit it on an earlier island (its
## flag), or with no cell for it, nothing is lit and the flag is not set. Returns whether it was lit.
func light_now() -> bool:
	if done or not is_host():
		return false
	done = true
	if _session != null and _session.run_record != null and not tuning.flag.is_empty() and _session.run_record.has_flag(tuning.flag):
		return false
	var recipe := GameState.content.get_entry(RECIPES, FIRE_RECIPE_ID) as RecipeData if GameState.content.has_entry(RECIPES, FIRE_RECIPE_ID) else null
	if recipe == null or _session == null:
		return false
	var triggers: PatrolTriggers = PatrolTriggers.build(_session.terrain, grid_size, PatrolData.new())
	var anchors: Array[Vector2] = []
	for body: PlayerBody in _bodies():
		if DroneKeeper.on_the_island(body):
			anchors.append(body.position)
	if raft_site != NO_CELL:
		anchors.append(IslandLayout.cell_center(raft_site))
	var cell: Vector2i = far_point(_session.terrain, grid_size, triggers, recipe, _taken_spots(), anchors, tuning.sea_tiles)
	if cell == NO_CELL:
		return false
	var at: Vector2 = IslandLayout.cell_center(cell)
	fire = _session.spawn_structure(recipe, at) as Fire
	if fire == null:
		return false
	fire.burn_s = tuning.burn_s
	fire.burn_left_s = tuning.burn_s
	fire.low = fire.burn_left_s <= fire.tuning.fire_low_s
	_fire_global = fire.global_position
	if _session.run_record != null and not tuning.flag.is_empty():
		_session.run_record.set_flag(tuning.flag)
	for peer: int in _peers_in_run():
		receive_lit.rpc_id(peer, at)
		sent_count += 1
	_lit_at(at, true)
	return true


## Clients: the host lit the fire at `at` (session space).
@rpc("authority", "call_remote", "reliable")
func receive_lit(at: Vector2) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or fire_px != NO_POINT or not _valid(at):
		return
	_lit_at(at, true)


## Clients: the guard started (`on`) or stopped being busy with the fire.
@rpc("authority", "call_remote", "reliable")
func receive_busy(on: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or fire_px == NO_POINT or on == busy:
		return
	busy = on
	_say_busy()
	busy_changed.emit(on)


## Clients: the fire went out before any boat docked for it.
@rpc("authority", "call_remote", "reliable")
func receive_unseen() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or fire_px == NO_POINT or went_unseen:
		return
	went_unseen = true
	_say(UNSEEN_LINE)
	unseen.emit()


## Clients, a joiner or a player back in the run: where the fire stands, whether the guard is busy with
## it and whether it went out unseen. No line.
@rpc("authority", "call_remote", "reliable")
func receive_state(at: Vector2, on: bool, was_unseen: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or not _valid(at):
		return
	var first: bool = fire_px == NO_POINT
	fire_px = at
	busy = on
	went_unseen = was_unseen
	if first:
		lit.emit(at, false)


func _lit_at(at: Vector2, live: bool) -> void:
	fire_px = at
	if live:
		var own: PlayerBody = _own_body()
		var from: Vector2 = own.position if own != null else at
		_lit_key = lit_line(at - from)
		_say(_lit_key)
	lit.emit(at, live)


# Host: whether a boat of the island has its squad out for this fire's smoke.
func _docked_for_fire() -> bool:
	if _fire_global == NO_POINT:
		return false
	for boat: Creature in InformerKeeper.boats_of(_session):
		var route := boat.brain as PatrolRoute
		if route == null or not route.squad_ashore() or route.dock_cause() != SMOKE_CAUSE:
			continue
		if route.dock_point_px().distance_to(_fire_global) <= SAME_POINT_PX:
			return true
	return false


# This peer's player reads `key` while on the island: at sea, or gone by a route, it reads nothing.
func _say(key: StringName) -> void:
	if not _own_on_the_island():
		return
	said.append(key)
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, _words_of(key, "es"), _words_of(key, "en"))
	told.emit(key)


# la-ultima-lectura: a boat on its round is at the fire within a second, over the line that says where the smoke is and
# that it is somebody else's: the word that the guard is busy says that again then.
func _words_of(key: StringName, locale: String) -> String:
	if key != BUSY_LINE or _lit_key.is_empty() or not NoteLabel.shows(_session, words.line(_lit_key, CoopSession.locale_of(_session))):
		return words.line(key, locale)
	var smoke: String = words.line(_lit_key, locale)
	return words.line(LIT_BUSY_LINE, locale) % smoke.left(smoke.find("!") + 1)


# Host: a joiner or a player back in the run hears the fire's state, after the world state that loads
# its island.
func _send_to(peer: int) -> void:
	if not is_host() or not is_inside_tree() or peer == HOST_ID or fire_px == NO_POINT:
		return
	if not multiplayer.get_peers().has(peer):
		return
	receive_state.rpc_id(peer, fire_px, busy, went_unseen)
	sent_count += 1


static func _valid(at: Vector2) -> bool:
	return at.is_finite() and absf(at.x) <= MAX_POINT_PX and absf(at.y) <= MAX_POINT_PX


# Host: where the session's sites and structures stand (session space), so the fire takes a free cell.
func _taken_spots() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	if _session == null or not _session.is_inside_tree():
		return spots
	for group: StringName in [BuildSite.GROUP, PlayerBody.STRUCTURE_GROUP]:
		for node: Node in _session.get_tree().get_nodes_in_group(group):
			if node is Node2D and _session.is_ancestor_of(node) and not node.is_queued_for_deletion():
				spots.append(_session.to_local((node as Node2D).global_position))
	return spots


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
		if DroneKeeper.on_the_island(body):
			return true
	return false


# This peer's own player, or null.
func _own_body() -> PlayerBody:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return null
	return _session.body(_session.multiplayer.get_unique_id())


# Whether this peer's own player is on the island (with no session or out of the tree, a test's: yes).
func _own_on_the_island() -> bool:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return true
	return DroneKeeper.on_the_island(_own_body())


# Host: the clients with a player in this run.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	if _session == null or not is_inside_tree() or not _session.is_inside_tree():
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers

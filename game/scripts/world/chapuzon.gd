class_name Chapuzon
extends Node
## el-chapuzon (island-generation "The patrol that stops", "Robbing the anchored boat" and "The anchor
## ends at dusk"; guardacostas-stealth "A boat at anchor" and "The crew in the water sees";
## coop-networking "The patrol that stops on every peer"): Rodríguez's boat anchors off the island for
## the rest of a day while its crew swims round it. The island furnishes it when the piece fits the
## island's own family (SetPieceSites.fits_family: the families whose patrol lands squads) and its roll
## holds for the island (SetPieceSites.rolled): a session child at the same path on every peer, gone with
## the island's other furniture.
## - Host: the first time a boat of the island with a squad is on its lap, with no squad ashore and its
##   dinghy not stolen, by day before `latest_anchor_s`, while a player is on the island and the run never
##   saw it anchor (its flag, read then), the boat anchors where it stands (PatrolRoute.anchor). Its crew's
##   circles are fitted to the water round it (fit_radius), and the anchor, the stern, the circles and the
##   island-clock second the swim began go to every client in the run. Once a stay.
## - Every peer: the swimmers' places come from the anchor and the shared island clock (swimmer_px), so the
##   swim costs no traffic; this peer draws them (ChapuzonView) while the boat's synced state is ANCHORED.
## - Host, each step at anchor: a player on the island in sight of a swimmer (crew_sees) ends it: the boat
##   weighs anchor and answers as to a spot (PatrolRoute.crew_alarm), and every player reads the shout.
## - The theft (ChapuzonGrab at the stern): the host puts the piece's contents in the holder's bag, all or
##   nothing; the run flag; the grab off on every peer.
## - Host, at dusk of the day it anchored: the boat weighs anchor and every player reads the end line (the
##   missing vest when it was robbed). Any other end (the alarm, smoke, noise, a launch, a squall, the boat
##   gone) draws nothing more and says nothing.
## - A joiner gets the anchor while it holds, and whether it was robbed, after its join state, with no line.
## Solo: the peer is the host and nothing is sent.

## The boat anchored at `at` (session space) on this peer (`live`: as it happened, not caught up).
signal anchored(at: Vector2, live: bool)
## Host: `by` robbed the anchored boat.
signal robbed_by(by: PlayerBody)
## Host: the crew saw `body`.
signal crew_saw(body: PlayerBody)
## The anchor ended at dusk, on this peer (`was_robbed`: someone took the boat's gear).
signal dusk_came(was_robbed: bool)

## Its node name in the session.
const NAME: StringName = &"Chapuzon"
const GRAB_NAME: StringName = &"Grab"
const TILE: float = 16.0
const HOST_ID: int = CoopSession.HOST_ID
const SET_PIECES: StringName = &"set_pieces"
## The spot cause the crew's alarm gives the boat.
const CAUSE: StringName = &"crew"
## How an anchor ended (`ending`).
const ENDED_DUSK: StringName = &"dusk"
const ENDED_CREW: StringName = &"crew"
const ENDED_OTHER: StringName = &"other"
## HUD lines (HudText.lines).
const ANCHOR_LINE: StringName = &"chapuzon_anchor"
const SEEN_LINE: StringName = &"chapuzon_seen"
const TAKEN_LINE: StringName = &"chapuzon_taken"
const FULL_LINE: StringName = &"chapuzon_full"
const OVER_LINE: StringName = &"chapuzon_over"
const MISSING_LINE: StringName = &"chapuzon_missing"
## How many points round a circle must lie on water for it to fit.
const CIRCLE_POINTS: int = 24
## How far a swimmer with no circle stays from the anchor, at the boat's side, in tiles.
const SIDE_TILES: float = 1.0
## No point yet: the boat has not anchored.
const NO_POINT: Vector2 = Vector2.INF
## Sanity bounds on a message: a point within this many pixels of the island's origin, at most this many
## swimmers, and circles no wider than this many tiles.
const MAX_POINT_PX: float = 65536.0
const MAX_CREW: int = 8
const MAX_RADIUS_TILES: float = 16.0

var tuning: ChapuzonTuning = null
var piece: SetPieceData = null
var words: HudText = HudText.load_default()
## Which island of the journey this is (1-based).
var journey_index: int = 0
## The island as built: its terrain and size (the crew's circles must lie on its water).
var terrain: GridTerrain = null
var bounds: Vector2i = Vector2i.ZERO
## The clock the crew swims by: the session's climate (a test's own without a session).
var climate: ClimateState = null
## Host, tests: the boats and the players to watch, and the run's record, instead of the session's.
var watched_boats: Array[Creature] = []
var watched_bodies: Array[PlayerBody] = []
var record: RunRecord = null

## Where the boat anchored and where its stern lies (session space); NO_POINT until it anchors.
var anchor_px: Vector2 = NO_POINT
var stern_px: Vector2 = NO_POINT
## The crew's circles, swimmer by swimmer: radius in tiles (0: at the boat's side), start angle in
## radians, and direction (1 or -1).
var radii: PackedFloat32Array = PackedFloat32Array()
var starts: PackedFloat32Array = PackedFloat32Array()
var turns: PackedFloat32Array = PackedFloat32Array()
## The island-clock second the swim began.
var started_s: float = 0.0
## Host: the island-clock second of that day's dusk.
var dusk_at_s: float = 0.0
## The anchored boat's node name, the same on every peer.
var boat_name: StringName = &""
## The anchored boat (the host's creature; a client finds it by name).
var boat: Creature = null
## Someone took the boat's gear.
var robbed: bool = false
## The anchor is over on this peer (dusk, the crew's alarm, or any other end), and how it ended:
## ENDED_DUSK, ENDED_CREW or ENDED_OTHER (empty while it holds).
var over: bool = false
var ending: StringName = &""
## Host: nothing more to try this stay (anchored once, or the run already had it).
var done: bool = false
## The HUD lines this peer said, and the host's messages to clients (tests, the run bot).
var said: Array[StringName] = []
var sent_count: int = 0
## Host: how many thefts were refused.
var refusals: int = 0
## The grab at the stern and the swimmers' look.
var point: ChapuzonGrab = null
var view: ChapuzonView = null

var _session: CoopSession = null


## Every peer: the patrol that stops of the island `index` (1-based) of `session`'s run, built as `built`,
## on an island of `family`, or null when its set piece does not fit the family or its roll does not hold
## there (never at run seed 0). The run flag is not read here (a joiner's flags may come before or after
## its island is built, and the keeper must stand at the same path on every peer): the host reads it at
## the moment.
static func furnish(session: CoopSession, built: IslandLayout, family: DataEnums.ChainFamily, index: int) -> Chapuzon:
	if session == null:
		return null
	var seed_value: Variant = session.world_state.get("run_seed", 0)
	var run_seed: int = seed_value if seed_value is int else 0
	if not stands(piece_of(ChapuzonTuning.standard()), family, run_seed, index):
		return null
	var keeper := Chapuzon.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, index, built.terrain if built != null else null, built.size if built != null else Vector2i.ZERO)
	return keeper


## The set piece `of_tuning` names, or null.
static func piece_of(of_tuning: ChapuzonTuning, catalog: ContentCatalog = null) -> SetPieceData:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if of_tuning == null or content == null or not content.has_entry(SET_PIECES, of_tuning.piece_id):
		return null
	return content.get_entry(SET_PIECES, of_tuning.piece_id) as SetPieceData


## Whether the patrol that stops stands on the island `index` of the run `run_seed`, of `family`.
static func stands(of_piece: SetPieceData, family: DataEnums.ChainFamily, run_seed: int, index: int) -> bool:
	return SetPieceSites.fits_family(of_piece, family) and SetPieceSites.rolled(of_piece, run_seed, index)


## The patrol that stops of `session`'s island, or null.
static func of(session: CoopSession) -> Chapuzon:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as Chapuzon


## The radius that swimmer `index` of the crew swims at round `at_px`: its own from `radii_tiles` (the list
## repeats), else the smaller ones of the list, largest first, else `fallback_tiles`, the first whose
## CIRCLE_POINTS points all lie on cells `on_water` accepts; 0 (at the boat's side) when none fits.
static func fit_radius(at_px: Vector2, index: int, radii_tiles: Array[float], fallback_tiles: float, on_water: Callable) -> float:
	var tries: Array[float] = []
	if not radii_tiles.is_empty():
		var own: float = radii_tiles[index % radii_tiles.size()]
		tries.append(own)
		var smaller: Array[float] = []
		for radius: float in radii_tiles:
			if radius < own and not smaller.has(radius):
				smaller.append(radius)
		smaller.sort()
		smaller.reverse()
		tries.append_array(smaller)
	if fallback_tiles > 0.0 and not tries.has(fallback_tiles):
		tries.append(fallback_tiles)
	for radius: float in tries:
		if radius > 0.0 and circle_on_water(at_px, radius, on_water):
			return radius
	return 0.0


## Whether the CIRCLE_POINTS points of the circle of `radius_tiles` round `at_px` all lie on cells
## `on_water` (a Callable taking a cell, returning a bool) accepts.
static func circle_on_water(at_px: Vector2, radius_tiles: float, on_water: Callable) -> bool:
	for i: int in CIRCLE_POINTS:
		var turn: float = TAU * float(i) / float(CIRCLE_POINTS)
		var point_px: Vector2 = at_px + Vector2(cos(turn), sin(turn)) * radius_tiles * TILE
		if not bool(on_water.call(CreatureNav.cell_of(point_px))):
			return false
	return true


## Every peer: follows the patrol that stops of island `index` in `session` (null in unit tests: then it
## is the host and sends nothing), on `built_terrain` of `size`.
func setup(session: CoopSession, index: int, built_terrain: GridTerrain = null, size: Vector2i = Vector2i.ZERO) -> void:
	_session = session
	tuning = ChapuzonTuning.standard() if tuning == null else tuning
	piece = piece_of(tuning) if piece == null else piece
	journey_index = index
	terrain = built_terrain
	bounds = size
	if session != null:
		climate = session.climate
		if not session.join_state_sent.is_connected(_send_to):
			session.join_state_sent.connect(_send_to)
	if point == null:
		point = ChapuzonGrab.new()
		point.name = GRAB_NAME
		point.setup(self, tuning.hold_s)
		point.enabled = false
		point.interacted.connect(_on_grabbed)
		add_child(point)
	if view == null:
		view = ChapuzonView.new()
		add_child(view)
		view.bind(self)


func _physics_process(delta: float) -> void:
	step(delta)


## Whether this peer decides: with no session or out of the tree (a test), yes; otherwise the server of a
## live link (a client whose link is gone asks nothing of it).
func is_host() -> bool:
	if _session == null or not is_instance_valid(_session) or not is_inside_tree() or not _session.is_inside_tree():
		return true
	var peer: MultiplayerPeer = _session.multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _session.multiplayer.is_server()


## Whether the boat anchored on this peer's word (it may have weighed anchor since).
func was_anchored() -> bool:
	return anchor_px != NO_POINT


## The island's clock, in seconds: the climate's day and time of day, shared by every peer.
func island_clock_s() -> float:
	if climate == null:
		return 0.0
	return float(climate.day) * DayClock.DAY_S + climate.time_of_day_s


## `delta` seconds, on the host: the moment to anchor, then the crew's eyes, then dusk.
func step(_delta: float) -> void:
	if not is_host():
		return
	if anchor_px == NO_POINT:
		if not done:
			_watch_for_moment()
		return
	if over:
		return
	if not boat_at_anchor():
		# Any other end (the alarm, smoke, noise, a flare, a launch, a squall, the boat gone): no line.
		_end()
		return
	if island_clock_s() >= dusk_at_s:
		weigh_at_dusk()
		return
	_watch_crew()


## Whether the anchored boat is still at anchor on this peer: the host's brain, a client's synced state.
func boat_at_anchor() -> bool:
	var at_anchor: Creature = _boat()
	if at_anchor == null:
		return false
	var route := at_anchor.brain as PatrolRoute
	if route != null and is_host():
		return route.anchored()
	return at_anchor.state_id == PatrolRoute.State.ANCHORED


## Whether this peer draws the crew in the water now.
func crew_in_water() -> bool:
	return anchor_px != NO_POINT and not over and boat_at_anchor()


## Where swimmer `index` of the crew is at island-clock second `clock_s` (session space): round its
## circle from its start angle, its own way, at the crew's speed; a swimmer with no circle at the boat's
## side.
func swimmer_px(index: int, clock_s: float) -> Vector2:
	if anchor_px == NO_POINT or index < 0 or index >= radii.size():
		return NO_POINT
	var radius: float = radii[index]
	if radius <= 0.0:
		return side_px(index)
	var turn_rate: float = tuning.crew_speed_tiles_s / radius
	var angle: float = starts[index] + turns[index] * turn_rate * (clock_s - started_s)
	return anchor_px + Vector2(cos(angle), sin(angle)) * radius * TILE


## Where swimmer `index` waits with no circle: SIDE_TILES from the anchor, square to the boat's length,
## on alternate sides.
func side_px(index: int) -> Vector2:
	var along: Vector2 = anchor_px - stern_px
	var across: Vector2 = Vector2(-along.y, along.x).normalized() if along != Vector2.ZERO else Vector2.DOWN
	return anchor_px + across * SIDE_TILES * TILE * (1.0 if index % 2 == 0 else -1.0)


## How far along its circle swimmer `index` faces at `clock_s`: the direction it swims, or toward the
## anchor at the boat's side.
func swimmer_heading(index: int, clock_s: float) -> Vector2:
	if index < 0 or index >= radii.size():
		return Vector2.DOWN
	if radii[index] <= 0.0:
		return (anchor_px - side_px(index)).normalized()
	var turn_rate: float = tuning.crew_speed_tiles_s / radii[index]
	var angle: float = starts[index] + turns[index] * turn_rate * (clock_s - started_s)
	return Vector2(-sin(angle), cos(angle)) * turns[index]


## Whether the crew can see `body` at all: alive, on the island, nobody's captive and not hidden (not
## crouched in cover, not under water).
static func can_be_seen(body: PlayerBody) -> bool:
	if body == null or not is_instance_valid(body) or not CoopSession.is_alive(body) or body.captive:
		return false
	if not DroneKeeper.on_the_island(body):
		return false
	return body.stealth_state == MovementStep.Stealth.VISIBLE


## Whether a swimmer of the crew sees `body` at island-clock second `clock_s`: it can be seen and stands
## within `crew_sight_tiles` of one of them.
func crew_sees(body: PlayerBody, clock_s: float) -> bool:
	if not can_be_seen(body):
		return false
	var at: Vector2 = _place_of(body)
	for i: int in radii.size():
		if swimmer_px(i, clock_s).distance_to(at) <= tuning.crew_sight_tiles * TILE + 0.000001:
			return true
	return false


## Host: anchors `by` now if the run never saw a boat anchor (its flag, read now), sets the flag, fits the
## crew's circles to the water and tells every client in the run. Nothing more is tried this stay either
## way. Returns whether it anchored.
func anchor_now(by: Creature) -> bool:
	if done or not is_host() or by == null or not is_instance_valid(by):
		return false
	done = true
	var run: RunRecord = _record()
	if run != null and not tuning.flag.is_empty() and run.has_flag(tuning.flag):
		return false
	var route := by.brain as PatrolRoute
	if route == null or not route.anchor():
		return false
	if run != null and not tuning.flag.is_empty():
		run.set_flag(tuning.flag)
	boat = by
	boat_name = by.name
	var at: Vector2 = _place_of(by)
	var bow: Vector2 = by.facing.normalized() if by.facing != Vector2.ZERO else Vector2.RIGHT
	var stern: Vector2 = at - bow * tuning.stern_tiles * TILE
	var crew: int = maxi(by.data.patrol.squad_size if by.data != null and by.data.patrol != null else 0, 0)
	var circle_radii := PackedFloat32Array()
	var circle_starts := PackedFloat32Array()
	var circle_turns := PackedFloat32Array()
	for i: int in mini(crew, MAX_CREW):
		circle_radii.append(fit_radius(at, i, tuning.crew_radii_tiles, tuning.fallback_radius_tiles, on_water))
		circle_starts.append(bow.angle() + TAU * float(i) / float(maxi(crew, 1)))
		circle_turns.append(1.0 if i % 2 == 0 else -1.0)
	var now: float = island_clock_s()
	dusk_at_s = float(climate.day if climate != null else 0) * DayClock.DAY_S + DayClock.DUSK_START_S
	for peer: int in _peers_in_run():
		receive_anchor.rpc_id(peer, String(boat_name), at, stern, circle_radii, circle_starts, circle_turns, now)
		sent_count += 1
	_anchor_at(boat_name, at, stern, circle_radii, circle_starts, circle_turns, now, true)
	return true


## Whether `cell` is water of the island as built, inside its bounds (no terrain: every cell is).
func on_water(cell: Vector2i) -> bool:
	if terrain == null:
		return true
	if bounds != Vector2i.ZERO and (cell.x < 0 or cell.y < 0 or cell.x >= bounds.x or cell.y >= bounds.y):
		return false
	return TerrainQuery.is_water(terrain.terrain_at(cell))


## Whether `body` may rob the boat now: it is at anchor and not yet robbed, and `body` can act, is nobody's
## captive, swims or floats at the surface and is within `grab_tiles` of the stern.
func can_rob(body: PlayerBody) -> bool:
	if robbed or not crew_in_water() or body == null or not is_instance_valid(body):
		return false
	if not NpcRole.can_act(body) or body.captive:
		return false
	if body.movement_state != MovementStep.Move.SWIM and body.movement_state != MovementStep.Move.FLOAT:
		return false
	return _place_of(body).distance_to(stern_px) <= tuning.grab_tiles * TILE + 0.000001


## The stacks the boat carries: each ITEM row of the piece's contents, its low count.
func contents() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if piece == null:
		return rows
	for row: SpawnEntryData in piece.contents:
		if row == null or row.kind != SpawnEntryData.Kind.ITEM or row.count.x <= 0:
			continue
		rows.append({"id": row.ref_id, "count": row.count.x})
	return rows


## Host: `body`'s theft was held to its end. Taken when they may still rob it and every stack goes into
## their bag: the run flag, the grab off on every peer, the holder's line. Refused (no room for one of
## them), what went in comes back out and the holder reads why. Returns whether it was taken.
func rob(body: PlayerBody) -> bool:
	if not is_host() or not can_rob(body) or body.inventory == null:
		return false
	var added: Array[Dictionary] = []
	for row: Dictionary in contents():
		var count: int = row["count"]
		var got: int = body.inventory.add(row["id"], count)
		if got > 0:
			added.append({"id": row["id"], "count": got})
		if got < count:
			for back: Dictionary in added:
				body.inventory.remove_id(back["id"], back["count"])
			refusals += 1
			_tell(body, FULL_LINE)
			return false
	var run: RunRecord = _record()
	if run != null and not tuning.robbed_flag.is_empty():
		run.set_flag(tuning.robbed_flag)
	_mark_robbed()
	for peer: int in _peers_in_run():
		receive_robbed.rpc_id(peer)
		sent_count += 1
	_tell(body, TAKEN_LINE)
	robbed_by.emit(body)
	return true


## Host: dusk of the day it anchored: the crew climbs aboard and the boat weighs anchor; every player on
## the island reads the end, or the missing vest when it was robbed.
func weigh_at_dusk() -> void:
	if over or anchor_px == NO_POINT or not is_host():
		return
	var at_anchor: Creature = _boat()
	if at_anchor != null and at_anchor.brain is PatrolRoute:
		(at_anchor.brain as PatrolRoute).weigh_anchor()
	for peer: int in _peers_in_run():
		receive_dusk.rpc_id(peer, robbed)
		sent_count += 1
	_dusk(robbed)


## Clients: the host anchored the boat named `named` at `at` with its stern at `stern`, and the crew began
## to swim at island-clock second `since`.
@rpc("authority", "call_remote", "reliable")
func receive_anchor(named: String, at: Vector2, stern: Vector2, circle_radii: PackedFloat32Array, circle_starts: PackedFloat32Array, circle_turns: PackedFloat32Array, since: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or anchor_px != NO_POINT:
		return
	if not _valid_anchor(at, stern, circle_radii, circle_starts, circle_turns, since):
		return
	_anchor_at(StringName(named), at, stern, circle_radii, circle_starts, circle_turns, since, true)


## Clients, a joiner or a player back in the run: the anchor that still holds and whether it was robbed.
## No line.
@rpc("authority", "call_remote", "reliable")
func receive_state(named: String, at: Vector2, stern: Vector2, circle_radii: PackedFloat32Array, circle_starts: PackedFloat32Array, circle_turns: PackedFloat32Array, since: float, was_robbed: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	if not _valid_anchor(at, stern, circle_radii, circle_starts, circle_turns, since):
		return
	if was_robbed:
		_mark_robbed()
	_anchor_at(StringName(named), at, stern, circle_radii, circle_starts, circle_turns, since, false)


## Clients: someone robbed the anchored boat.
@rpc("authority", "call_remote", "reliable")
func receive_robbed() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or anchor_px == NO_POINT:
		return
	_mark_robbed()


## Clients: the crew saw someone; the anchor is over.
@rpc("authority", "call_remote", "reliable")
func receive_seen() -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or anchor_px == NO_POINT or over:
		return
	over = true
	ending = ENDED_CREW
	if point != null:
		point.enabled = false
	_say(SEEN_LINE)


## Clients: dusk ended the anchor (`was_robbed`: the boat's gear was taken).
@rpc("authority", "call_remote", "reliable")
func receive_dusk(was_robbed: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or anchor_px == NO_POINT or over:
		return
	if was_robbed:
		_mark_robbed()
	_dusk(was_robbed)


## Clients: a line for this peer's player alone (the theft's, or its refusal).
@rpc("authority", "call_remote", "reliable")
func receive_told(key: String) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	var line: StringName = StringName(key)
	if line != TAKEN_LINE and line != FULL_LINE:
		return
	_say(line)


func _anchor_at(named: StringName, at: Vector2, stern: Vector2, circle_radii: PackedFloat32Array, circle_starts: PackedFloat32Array, circle_turns: PackedFloat32Array, since: float, live: bool) -> void:
	boat_name = named
	anchor_px = at
	stern_px = stern
	radii = circle_radii.duplicate()
	starts = circle_starts.duplicate()
	turns = circle_turns.duplicate()
	started_s = since
	if point != null:
		point.position = stern
		point.enabled = not robbed
	if live:
		_say(ANCHOR_LINE)
	anchored.emit(at, live)


func _mark_robbed() -> void:
	robbed = true
	if point != null:
		point.enabled = false


func _dusk(was_robbed: bool) -> void:
	over = true
	ending = ENDED_DUSK
	if point != null:
		point.enabled = false
	_say(MISSING_LINE if was_robbed else OVER_LINE)
	dusk_came.emit(was_robbed)


# Host: any end but dusk: nothing more is drawn or offered, and nothing is said.
func _end() -> void:
	over = true
	ending = ENDED_OTHER
	if point != null:
		point.enabled = false


# cada-cosa-con-su-tiempo: whether a norte has closed the sky over, as the still and the drying rack ask it.
func _clouded_over() -> bool:
	return is_instance_valid(_session) and _session.sky != null and NorteTuning.standard().clouds(_session.sky.norte)


# Host: the first boat of the island with a squad that is on its lap, its dinghy not stolen, while no squad
# is ashore on the island, by day before the latest hour, with a player on the island. The captain lies down
# to sunbathe, so a sky the sun does not get through (fog, a squall, a norte that has closed it over) puts it off.
func _watch_for_moment() -> void:
	if climate == null or climate.phase != DataEnums.DayPhase.DAY or climate.time_of_day_s >= tuning.latest_anchor_s:
		return
	if not climate.direct_sun or _clouded_over():
		return
	if not _anyone_on_the_island():
		return
	var boats: Array[Creature] = _boats()
	for candidate: Creature in boats:
		var ashore := candidate.brain as PatrolRoute
		if ashore != null and ashore.squad_ashore():
			return
	for candidate: Creature in boats:
		var route := candidate.brain as PatrolRoute
		if route == null or candidate.data == null or candidate.data.patrol == null or not candidate.data.patrol.has_squad():
			continue
		if candidate.dinghy_stolen or route.state != PatrolRoute.State.LAP:
			continue
		anchor_now(candidate)
		return


# Host: the crew's eyes: the first player a swimmer sees ends the anchor.
func _watch_crew() -> void:
	var now: float = island_clock_s()
	for body: PlayerBody in _bodies():
		if crew_sees(body, now):
			_alarm(body)
			return


# Host: the crew saw `body`: the anchor is over, the boat answers the spot, and every player on the island
# reads the shout.
func _alarm(body: PlayerBody) -> void:
	over = true
	ending = ENDED_CREW
	if point != null:
		point.enabled = false
	for peer: int in _peers_in_run():
		receive_seen.rpc_id(peer)
		sent_count += 1
	_say(SEEN_LINE)
	var at_anchor: Creature = _boat()
	if at_anchor != null and at_anchor.brain is PatrolRoute:
		(at_anchor.brain as PatrolRoute).crew_alarm(body)
	crew_saw.emit(body)


func _on_grabbed(by: Node) -> void:
	var body := by as PlayerBody
	if body != null:
		rob(body)


# Host: `key` reaches the player `body`: read here for the host's own player (offline too), sent to a
# client's.
func _tell(body: PlayerBody, key: StringName) -> void:
	var peer: int = _session.peer_of(body) if _session != null and is_inside_tree() and _session.is_inside_tree() else HOST_ID
	if peer == HOST_ID or peer <= 0:
		_say(key)
		return
	if multiplayer.get_peers().has(peer):
		receive_told.rpc_id(peer, String(key))
		sent_count += 1


# The boat that anchored: the host's creature, or a client's by name under the session's entities.
func _boat() -> Creature:
	if boat != null and is_instance_valid(boat) and not boat.is_queued_for_deletion():
		return boat
	if boat_name.is_empty() or _session == null or not is_instance_valid(_session) or _session.entities == null:
		return null
	var found := _session.entities.get_node_or_null(NodePath(String(boat_name))) as Creature
	if found != null and not found.is_queued_for_deletion():
		boat = found
		return found
	return null


# The run's record: the session's (a test's own without a session).
func _record() -> RunRecord:
	if _session != null and is_instance_valid(_session):
		return _session.run_record
	return record


func _boats() -> Array[Creature]:
	if not watched_boats.is_empty():
		var alive: Array[Creature] = []
		for candidate: Creature in watched_boats:
			if is_instance_valid(candidate) and not candidate.is_queued_for_deletion():
				alive.append(candidate)
		return alive
	return InformerKeeper.boats_of(_session)


# Where `node` stands in the session's space (its own position without a session).
func _place_of(node: Node2D) -> Vector2:
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree() and node.is_inside_tree():
		return _session.to_local(node.global_position)
	return node.position


func _valid_anchor(at: Vector2, stern: Vector2, circle_radii: PackedFloat32Array, circle_starts: PackedFloat32Array, circle_turns: PackedFloat32Array, since: float) -> bool:
	if not _valid(at) or not _valid(stern) or not is_finite(since):
		return false
	if circle_radii.size() > MAX_CREW or circle_starts.size() != circle_radii.size() or circle_turns.size() != circle_radii.size():
		return false
	for i: int in circle_radii.size():
		if not is_finite(circle_radii[i]) or circle_radii[i] < 0.0 or circle_radii[i] > MAX_RADIUS_TILES:
			return false
		if not is_finite(circle_starts[i]) or absf(circle_turns[i]) != 1.0:
			return false
	return true


static func _valid(at: Vector2) -> bool:
	return at.is_finite() and absf(at.x) <= MAX_POINT_PX and absf(at.y) <= MAX_POINT_PX


# This peer's player reads `key` while on the island: at sea, or gone by a route, it reads nothing.
func _say(key: StringName) -> void:
	if not _own_on_the_island():
		return
	said.append(key)
	if _session != null and is_instance_valid(_session) and _session.is_inside_tree():
		NoteLabel.show_in(_session, words.line(key, "es"), words.line(key, "en"))


# Host: a joiner or a player back in the run hears the anchor while it holds, after the world state that
# loads its island.
func _send_to(peer: int) -> void:
	if not is_host() or not is_inside_tree() or peer == HOST_ID or anchor_px == NO_POINT or over:
		return
	if not multiplayer.get_peers().has(peer):
		return
	receive_state.rpc_id(peer, String(boat_name), anchor_px, stern_px, radii, starts, turns, started_s, robbed)
	sent_count += 1


# The players of the session, in peer order (a test's own without a session).
func _bodies() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if not watched_bodies.is_empty():
		for body: PlayerBody in watched_bodies:
			if is_instance_valid(body):
				found.append(body)
		return found
	if _session == null or not is_instance_valid(_session):
		return found
	var peers: Array[int] = _session.peer_ids()
	peers.sort()
	for peer: int in peers:
		var body: PlayerBody = _session.body(peer)
		if body != null:
			found.append(body)
	return found


# Whether any player of the session is on the island (with no session and no players to watch, a test's
# host: yes).
func _anyone_on_the_island() -> bool:
	if _session == null and watched_bodies.is_empty():
		return true
	for body: PlayerBody in _bodies():
		if DroneKeeper.on_the_island(body):
			return true
	return false


# This peer's own player, or null (no session, out of the tree, or a link that is gone).
func _own_body() -> PlayerBody:
	if _session == null or not is_instance_valid(_session) or not _session.is_inside_tree():
		return null
	var peer: MultiplayerPeer = _session.multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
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

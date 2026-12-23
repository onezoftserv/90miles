class_name CocoDrops
extends Node2D
## cocos-al-viento (island-generation "Coconuts in the wind"): in the gusts of a squall, from its
## warning until it ends, the island's palms shake coconuts down. The island adds it to the session
## in `furnish`, at the same path on every peer, so it goes with the island's furniture when the
## party travels. The host simulates: it picks a palm that still holds a coconut near a living
## player, tells every peer where the coconut will land (a shadow grows there for
## `tuning.warn_s`), and when it lands takes it from the palm, knocks whoever stands under it (never
## on the first islands, never below the floor) and lays it as a pick-up through
## `CoopSession.spawn_pickup`. Clients only draw the shadow and the fall. Nothing is ever laid from
## `furnish`: the keeper acts only once it knows it is the host of a connected or offline session.
## Solo has no client, so nothing is sent. A test steps it by hand (`step`).

## Every peer: a coconut will land at `at` (session coordinates) in `lands_in_s`.
signal drop_warned(palm_index: int, at: Vector2, lands_in_s: float)
## Host: it landed; `knocked` players stood under it.
signal drop_landed(palm_index: int, at: Vector2, knocked: int)

const NAME: StringName = &"CocoDrops"
const HOST_ID: int = 1
const TILE: float = 16.0
## Mixed into the run seed so the drops do not follow another system's rolls.
const SEED_SALT: int = 0x0c0c05
## Where a coconut may land beside its palm, in the order they are tried.
const LAND_STEPS: Array[Vector2i] = [
	Vector2i(0, 1), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(-1, 0), Vector2i(1, 0),
]
## Terrain a coconut lies on: dry land a player walks.
const LAND: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB,
	DataEnums.Terrain.SHINGLE, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CASUARINA,
]
## A message's landing time is held to this many seconds.
const MAX_WARN_S: float = 10.0

var tuning: CocoDropTuning = CocoDropTuning.standard()
var session: CoopSession = null
## The island's palms in layout order, the same on every peer.
var palms: Array[Palm] = []
var palm_cells: Array[Vector2i] = []
var terrain: GridTerrain = null
## The island's number in the journey (1 where the run starts).
var journey_index: int = 1
## The host's dice: seeded per island from the run seed at the first gust, unless `seeded` is
## already true (a test sets its own seed and this flag).
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var seeded: bool = false
## A test's gusts: -1 reads the sky, 0 still air, 1 gusting.
var gust_override: int = -1
## Host: the messages it sent (the solo test reads it).
var sent_count: int = 0
## Host: coconuts shaken down in the gusts running now.
var dropped: int = 0

# The coconuts in the air on this peer: [palm index, where it lands, seconds left].
var _drops: Array[Array] = []
var _gusting: bool = false
var _next_in_s: float = 0.0
var _falls: Node2D = Node2D.new()
var _nut: Texture2D = null


## Every peer: the keeper of the island's `island_palms` (standing on `cells` of `grid`) in
## `in_session`. The session's own node, added before anything is sent.
static func furnish(in_session: CoopSession, island_palms: Array[Palm], cells: Array[Vector2i], grid: GridTerrain, island_number: int) -> CocoDrops:
	var keeper := CocoDrops.new()
	keeper.name = NAME
	keeper.session = in_session
	keeper.palms = island_palms.duplicate()
	keeper.palm_cells = cells.duplicate()
	keeper.terrain = grid
	keeper.journey_index = island_number
	in_session.add_child(keeper)
	return keeper


func _init() -> void:
	# The shadows lie flat on the ground, under the players; the falling coconut is over them.
	z_index = -1
	_falls.name = &"Falls"
	_falls.z_index = 4
	_falls.draw.connect(_draw_falls)
	add_child(_falls)


func _physics_process(delta: float) -> void:
	if is_host():
		step(delta)
	else:
		_count_down(delta)


func is_host() -> bool:
	return _connected() and multiplayer.is_server()


## The coconuts in the air on this peer: where each lands and the seconds left.
func falling() -> Array[Array]:
	return _drops.duplicate(true)


## Whether the wind is shaking the palms now: the squall is warned or falling.
func gusting() -> bool:
	if gust_override >= 0:
		return gust_override > 0
	if tuning == null:
		return false
	var sky: WorldSky = WeatherManager.sky
	if sky == null or sky.weather == null:
		return false
	var cycle: WeatherCycle = sky.weather
	if cycle.pending != null and cycle.pending.id == tuning.weather_id:
		return true
	return cycle.current != null and cycle.current.id == tuning.weather_id


## Host: `delta` seconds of wind: the coconuts in the air come down, and while it gusts the next
## one is picked when its time comes.
func step(delta: float) -> void:
	if tuning == null or session == null or not is_host():
		return
	var by: float = maxf(delta, 0.0)
	for drop: Array in _count_down(by):
		_land(int(drop[0]), drop[1] as Vector2)
	var now: bool = gusting()
	if now and not _gusting:
		dropped = 0
		if not seeded:
			seeded = true
			var run_seed: Variant = session.world_state.get("run_seed", 0)
			rng.seed = hash([run_seed if run_seed is int else 0, journey_index, SEED_SALT])
		_next_in_s = rng.randf_range(tuning.first_min_s, maxf(tuning.first_max_s, tuning.first_min_s))
	_gusting = now
	if not now or dropped >= tuning.max_per_squall:
		return
	_next_in_s -= by
	if _next_in_s > 0.0:
		return
	_next_in_s = rng.randf_range(tuning.gap_min_s, maxf(tuning.gap_max_s, tuning.gap_min_s))
	shake()


## Host: shakes one coconut loose now from a palm near a player, if there is one. Returns the palm's
## index, or -1 when no palm can drop (none holds a coconut near a living player with dry ground
## beside it, or one is already falling from each).
func shake() -> int:
	if tuning == null or session == null or not is_host():
		return -1
	var ready: Array[int] = []
	for index: int in mini(palms.size(), palm_cells.size()):
		if _can_drop(index):
			ready.append(index)
	if ready.is_empty():
		return -1
	var index: int = ready[rng.randi_range(0, ready.size() - 1)]
	var spots: Array[Vector2i] = landing_cells(index)
	var at: Vector2 = IslandLayout.cell_center(spots[rng.randi_range(0, spots.size() - 1)])
	dropped += 1
	_warn(index, at, tuning.warn_s)
	for peer: int in _peers_in_run():
		receive_drop.rpc_id(peer, index, at, tuning.warn_s)
		sent_count += 1
	return index


## The dry cells beside palm `index` a coconut may land on.
func landing_cells(index: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if terrain == null or index < 0 or index >= palm_cells.size():
		return cells
	for step_by: Vector2i in LAND_STEPS:
		var cell: Vector2i = palm_cells[index] + step_by
		if terrain.cells.has(cell) and LAND.has(terrain.cells[cell]) and not palm_cells.has(cell):
			cells.append(cell)
	return cells


## Clients: the host's coconut. Anything not from the host, or malformed, is dropped.
@rpc("authority", "call_remote", "reliable")
func receive_drop(palm_index: int, at: Vector2, lands_in_s: float) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	if palm_index < 0 or palm_index >= palms.size() or not at.is_finite() or not is_finite(lands_in_s):
		return
	_warn(palm_index, at, clampf(lands_in_s, 0.0, MAX_WARN_S))


# Every peer: a coconut is in the air.
func _warn(palm_index: int, at: Vector2, lands_in_s: float) -> void:
	_drops.append([palm_index, at, lands_in_s])
	# el-tiempo-se-ve-venir: the crown it comes from shakes first.
	if palm_index >= 0 and palm_index < palms.size() and is_instance_valid(palms[palm_index]):
		var look := palms[palm_index].get_node_or_null(NodePath(StructureLook.NODE_NAME)) as StructureLook
		if look != null:
			look.rattle()
	drop_warned.emit(palm_index, at, lands_in_s)
	_redraw()


# Counts the coconuts in the air down by `delta` and returns the ones that land now (and plays
# their cue: every peer hears its own).
func _count_down(delta: float) -> Array[Array]:
	var landed: Array[Array] = []
	if _drops.is_empty():
		return landed
	var still: Array[Array] = []
	for drop: Array in _drops:
		drop[2] = float(drop[2]) - maxf(delta, 0.0)
		if float(drop[2]) <= 0.0:
			landed.append(drop)
		else:
			still.append(drop)
	_drops = still
	for drop: Array in landed:
		_cue(drop[1] as Vector2)
		PropPop.thud(self, drop[1] as Vector2, GroundDust.colours(terrain.terrain_at(Vector2i(((drop[1] as Vector2) / TILE).floor()))) if terrain != null else GroundDust.SAND)
	_redraw()
	return landed


# Host: the coconut from palm `index` lands at `at`. A palm stripped while it fell drops nothing.
func _land(index: int, at: Vector2) -> void:
	if index < 0 or index >= palms.size() or not is_instance_valid(palms[index]) or palms[index].coconuts <= 0:
		return
	palms[index].coconuts -= 1
	var knocked: int = 0
	if tuning.knocks_on(journey_index):
		for peer_id: int in session.peer_ids():
			var body := session.body(peer_id)
			if not _standing(body) or body.position.distance_to(at) > tuning.knock_radius_tiles * TILE:
				continue
			var amount: float = tuning.knock_for(body.meters.health)
			if amount > 0.0:
				body.meters.harm(amount, DeathCause.OTHER)
				knocked += 1
	session.spawn_pickup(tuning.item_id, maxi(tuning.item_count, 1), at, 0.0, at + Vector2(0.0, -1.0))
	drop_landed.emit(index, at, knocked)


# A palm that holds a coconut, has none in the air, has dry ground beside it and a player near.
func _can_drop(index: int) -> bool:
	var palm: Palm = palms[index]
	if not is_instance_valid(palm) or palm.coconuts <= 0 or landing_cells(index).is_empty():
		return false
	for drop: Array in _drops:
		if int(drop[0]) == index:
			return false
	var here: Vector2 = IslandLayout.cell_center(palm_cells[index])
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if _standing(body) and body.position.distance_to(here) <= tuning.near_tiles * TILE:
			return true
	return false


# A living player on the island and on their feet.
func _standing(body: PlayerBody) -> bool:
	if body == null or not is_instance_valid(body) or body.meters == null:
		return false
	return not body.meters.dead and not body.meters.downed and not body.meters.last_stand and not body.left_island and not body.taken


# The landing's cue, for a viewer near enough to hear it (EarSpot).
func _cue(at: Vector2) -> void:
	if tuning == null or tuning.land_sound_id.is_empty() or session == null or not _connected():
		return
	var ear: Variant = EarSpot.at(session, multiplayer.get_unique_id())
	if ear != null and session.to_local(ear as Vector2).distance_to(at) <= tuning.hear_tiles * TILE:
		AudioManager.play_sfx(tuning.land_sound_id, tuning.land_sound_db)


func _redraw() -> void:
	queue_redraw()
	_falls.queue_redraw()


# The shadows: a flat ellipse of stacked 1 px rows, growing in whole steps as the coconut nears.
func _draw() -> void:
	if tuning == null:
		return
	for drop: Array in _drops:
		var at: Vector2 = (drop[1] as Vector2).round()
		var radius: int = roundi(tuning.shadow_radius(float(drop[2])))
		var half_height: int = maxi(radius / 2, 1)
		for row: int in range(-half_height, half_height + 1):
			var half: int = roundi(radius * sqrt(maxf(1.0 - pow(float(row) / float(half_height + 1), 2.0), 0.0)))
			draw_rect(Rect2(at.x - half, at.y + row, half * 2 + 1, 1.0), tuning.shadow_color)


# The coconut itself, for the last `fall_s` of the warning.
func _draw_falls() -> void:
	if tuning == null or tuning.fall_s <= 0.0:
		return
	for drop: Array in _drops:
		var left_s: float = float(drop[2])
		if left_s > tuning.fall_s:
			continue
		var nut: Texture2D = _nut_texture()
		if nut == null:
			continue
		# las-manos-en-la-obra: it falls faster as it goes, and comes down on the same tick.
		var gone: float = 1.0 - left_s / tuning.fall_s
		var up: float = roundf(tuning.fall_px * (1.0 - gone * gone))
		var at: Vector2 = (drop[1] as Vector2).round() - Vector2(nut.get_width() / 2.0, nut.get_height() / 2.0 + up).floor()
		_falls.draw_texture(nut, at)


func _nut_texture() -> Texture2D:
	if _nut == null and tuning != null:
		var item := GameState.content.get_entry(&"items", tuning.item_id) as ItemData
		_nut = item.sprite if item != null else null
	return _nut


# Connected clients with a player in the session.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	for peer: int in multiplayer.get_peers():
		if session.body(peer) != null:
			peers.append(peer)
	return peers


# Whether this peer has a live connection (see LightKeeper: the keeper can outlive it for a moment).
func _connected() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

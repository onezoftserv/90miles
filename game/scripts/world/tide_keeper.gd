class_name TideKeeper
extends Node2D
## The island's tide on every peer (mareas; weather-daynight "Tides"). The island adds it to the
## session in `furnish`, so it goes with the island's other furniture when the party travels.
## - The state is `Tide.is_low` of the session's climate clock, which the host's sky writes and
##   every client's follows, so every peer turns the tide at the same time of day and nothing of
##   its own is sent for it.
## - The ground the players stand on is `live`, a copy of the island's terrain that the session,
##   the island and the bodies read from then on. The built layout's own terrain is never changed,
##   so everything that places things from it (caches, food, heavy finds, NPCs, creature spawns) is
##   the same on every peer whatever the tide. At low tide the band (TideBand.cells) reads as
##   beach; at high tide it is shallows again and a player standing there is simply wading.
## - The reef's cave gets an inner chamber (TideBand.chamber): dry rock at low tide, deep water at
##   high tide. Its cache (a CaveCache) can be searched only while it is dry; the host rolls what it
##   holds and tells the clients it is open (a joiner hears it once its island has loaded). A player
##   standing in the chamber when it floods is caught, on the host: they pay `caught_meters`, the
##   water may take what they have in hand (left floating there as a pick-up) and they swim out.
## - Host: the creatures' navigation grids follow every change (CreatureNav.set_tide_cell), and a
##   creature the turn left on a cell it cannot use is put on the nearest one it can.
## - Drawing (every peer, changes nothing): wet specks on the uncovered band (the band's ground is
##   the island's own terrain art, drawn again at each turn), the chamber's floor or water, and a
##   tide mark on the rocks beside the chamber.
## The same with exactly one player offline: the peer is the host and nothing is sent.

## The tide turned on this peer (also the first reading after the island loads).
signal turned(low: bool)
## Host: the flood caught `player` in the chamber; `swept` is what the water took from their hand
## (empty for nothing).
signal caught(player: PlayerBody, swept: StringName)
## The chamber's cache was searched on this peer.
signal cache_opened

const NAME: StringName = &"Tide"
const CACHE_NAME: StringName = &"Cache"
const HOST_ID: int = CoopSession.HOST_ID
const CREATURES_NAME: StringName = &"Creatures"
const TILE: float = float(IslandLayout.TILE)
## How far a stranded creature is moved at most, in tiles.
const UNSTICK_TILES: int = 8
const STEPS_8: Array[Vector2i] = [
	Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1),
	Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1),
]
## Where the cache's things land round it, in order.
const DROP_STEPS: Array[Vector2i] = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]
## Simple drawn shapes in the master palette until the tide has art.
const WET_SPECK: Color = Color("#8f563b")
## art-lo-que-falta: the chamber's cell (dry floor, deep water), the tide mark's post (dry, soaked)
## and its warning scratches.
const CHAMBER_ART: SpriteFrames = preload("res://assets/art/structures/cave_chamber_frames.tres")
const POST_ART: SpriteFrames = preload("res://assets/art/structures/tide_post_frames.tres")
const TICK_ART: SpriteFrames = preload("res://assets/art/fx/tide_ticks_frames.tres")
## The row under the post's foot in its frame: the soaked part rises from here.
const POST_FOOT_PX: int = 14
## Where the scratches stand in the mark's cell.
const TICKS_AT: Vector2 = Vector2(11.0, 2.0)

var tuning: TideTuning = null
## The ground the players read: the island's terrain with the tide on it.
var live: GridTerrain = null
var band: Array[Vector2i] = []
var chamber: Array[Vector2i] = []
var mark: Vector2i = TideBand.NO_CELL
var cache: CaveCache = null
## The tide on this peer.
var low: bool = false
## Host: the messages it sent (the solo test reads it).
var sent_count: int = 0
## Host: creatures the tide has moved off a cell they could not use.
var unstuck_count: int = 0
## Tests: a roll in [0, 1) in place of the keeper's own dice.
var roll: Callable = Callable()

var _session: CoopSession = null
var _built: IslandLayout = null
var _seed: int = 0
var _read: bool = false
var _warn: int = 0
var _nav: CreatureNav = null
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()


## Every peer: the tide of the island `built` from `layout`, the journey's island number
## `journey_index`, in `session`. The caller hands `live` on as its own ground. (The island's scene
## is never named here: this script is read by the HUD, and the island preloads scenes that read
## the HUD.) An off-graph layout (the secret cay) has a band and, with no cave, no chamber.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> TideKeeper:
	var keeper := TideKeeper.new()
	keeper.name = NAME
	session.add_child(keeper)
	keeper.setup(session, built, TideBand.layout_seed(layout, journey_index))
	return keeper


## The tide of `session`'s island, or null.
static func of(session: CoopSession) -> TideKeeper:
	if session == null or not is_instance_valid(session):
		return null
	return session.get_node_or_null(NodePath(NAME)) as TideKeeper


## Every peer: reads `built` and takes over the ground of `session`. Call once, with this node in it.
func setup(session: CoopSession, built: IslandLayout, chamber_seed: int, with_tuning: TideTuning = null) -> void:
	tuning = with_tuning if with_tuning != null else TideTuning.standard()
	_session = session
	_built = built
	_seed = chamber_seed
	_dice.seed = chamber_seed
	z_index = -1
	live = GridTerrain.new()
	live.cells = built.terrain.cells.duplicate()
	live.default_terrain = built.terrain.default_terrain
	live.current = built.terrain.current
	live.shaded = built.terrain.shaded
	band = TideBand.cells(built, tuning.band_tiles)
	chamber = TideBand.chamber(built, tuning, chamber_seed)
	mark = TideBand.mark_cell(built, chamber)
	if not chamber.is_empty():
		cache = CaveCache.new()
		cache.name = CACHE_NAME
		cache.position = IslandLayout.cell_center(chamber[0])
		cache.hold_time_s = tuning.cache_hold_s
		cache.interacted.connect(_on_cache_searched)
		add_child(cache)
	if session != null:
		var base: TerrainQuery = built.terrain
		if session.terrain == base or session.terrain == null:
			session.terrain = live
		for peer: int in session.peer_ids():
			var player := session.body(peer)
			if player != null and player.terrain == base:
				player.terrain = live
		session.join_state_sent.connect(_send_cache)
	step()


func _process(_delta: float) -> void:
	step()


## Reads the clock: turns the tide when its time has come and, on the host, keeps the creatures'
## grids with it.
func step() -> void:
	if tuning == null or live == null:
		return
	var now: float = time_s()
	var now_low: bool = Tide.is_low(tuning, now)
	if not _read or now_low != low:
		var first: bool = not _read
		_read = true
		_apply(now_low, first)
	if is_host():
		_bind_nav()
	var warn: int = Tide.warn_step(tuning, now)
	if warn != _warn:
		_warn = warn
		queue_redraw()


## Seconds since dawn on this peer's copy of the host's clock.
func time_s() -> float:
	if _session != null and is_instance_valid(_session) and _session.climate != null:
		return _session.climate.time_of_day_s
	return WeatherManager.time_of_day_s()


## Seconds until the tide turns.
func next_turn_in_s() -> float:
	return Tide.next_turn_in_s(tuning, time_s())


## Whether `cell` is uncovered sand of the band now.
func is_exposed(cell: Vector2i) -> bool:
	return low and band.has(cell)


func is_host() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()


## Whether the chamber's cache has been searched, on this peer.
func cache_is_open() -> bool:
	return cache != null and cache.opened


## What the chamber's cache holds: the tuning's roll for this island, the same whoever searches it.
func cache_contents() -> Array[TideLoot]:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed ^ 0x5eaca5e
	return tuning.roll_cache(rng)


@rpc("authority", "call_remote", "reliable")
func receive_cache_open() -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID:
		_open_cache()


func _apply(now_low: bool, first: bool) -> void:
	low = now_low
	var band_kind: DataEnums.Terrain = DataEnums.Terrain.BEACH if low else DataEnums.Terrain.SHALLOWS
	var chamber_kind: DataEnums.Terrain = DataEnums.Terrain.ROCK if low else DataEnums.Terrain.DEEP
	for cell: Vector2i in band:
		live.cells[cell] = band_kind
	for cell: Vector2i in chamber:
		live.cells[cell] = chamber_kind
	# The ground's art follows the tide: the island's TerrainView draws this grid again, so the
	# uncovered band is real beach with its shore foam, not squares laid over the water.
	live.revision += 1
	if cache != null:
		cache.dry = low
	if is_host():
		if _nav != null:
			_push_nav()
			_unstick()
		if not first and not low:
			_catch_players()
	queue_redraw()
	turned.emit(low)


# Host: the island's creature spawner is made after this keeper; once it is there its grids take
# the tide as it stands and its world reads the live ground. (Asked by name and by property: naming
# the spawner's class here would load every creature scene with the HUD.)
func _bind_nav() -> void:
	if _nav != null:
		return
	var spawner: Node = _spawner()
	var nav := spawner.get(&"nav") as CreatureNav if spawner != null else null
	if nav == null:
		return
	bind(nav)
	var world: Object = spawner.get(&"world")
	if world != null:
		world.set(&"terrain", live)
	_unstick()


func _spawner() -> Node:
	if _session == null or not is_instance_valid(_session):
		return null
	return _session.get_node_or_null(NodePath(CREATURES_NAME))


## Host: `nav` follows the tide from now on (the island's creature grids).
func bind(nav: CreatureNav) -> void:
	_nav = nav
	_push_nav()


func _push_nav() -> void:
	for cell: Vector2i in band:
		_nav.set_tide_cell(cell, live.cells[cell])
	for cell: Vector2i in chamber:
		_nav.set_tide_cell(cell, live.cells[cell])


# Host: a creature standing on a cell the tide changed into one it cannot use (a crab in the
# flooded chamber, a fish on the uncovered sand) is put on the nearest cell it can use, and plans
# its way again.
func _unstick() -> void:
	var spawner: Node = _spawner()
	if spawner == null or not spawner.has_method(&"creatures"):
		return
	var all: Array = spawner.call(&"creatures")
	for entry: Variant in all:
		if not is_instance_valid(entry) or not (entry is Node2D):
			continue
		var creature: Node2D = entry
		var data := creature.get(&"data") as CreatureData
		if data == null:
			continue
		var cell: Vector2i = CreatureNav.cell_of(creature.position)
		if not band.has(cell) and not chamber.has(cell):
			continue
		if suits(data.domains, live.terrain_at(cell)):
			continue
		var to: Vector2i = nearest_suited(cell, data.domains)
		if to == TideBand.NO_CELL:
			continue
		creature.position = CreatureNav.center_of(to)
		var brain: Variant = creature.get(&"brain")
		if brain is Object and (brain as Object).has_method(&"forget_path"):
			(brain as Object).call(&"forget_path")
		unstuck_count += 1


## Whether a creature of `domains` can stand on ground of `kind`: anything in the air; a land
## creature on dry ground, and in the shallows only if it also wades; a water creature in the water
## of its depth.
static func suits(domains: Array, kind: DataEnums.Terrain) -> bool:
	if domains.has(CreatureData.Domain.AIR) or domains.is_empty():
		return true
	if kind == DataEnums.Terrain.DEEP:
		return domains.has(CreatureData.Domain.DEEP)
	if kind == DataEnums.Terrain.SHALLOWS:
		return domains.has(CreatureData.Domain.SHALLOW)
	return domains.has(CreatureData.Domain.LAND)


## The nearest cell to `from` a creature of `domains` can stand on, within UNSTICK_TILES; NO_CELL
## when there is none.
func nearest_suited(from: Vector2i, domains: Array) -> Vector2i:
	var seen: Dictionary[Vector2i, bool] = {from: true}
	var queue: Array[Vector2i] = [from]
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		if cell != from and live.cells.has(cell) and suits(domains, live.cells[cell]):
			return cell
		for step: Vector2i in STEPS_8:
			var next: Vector2i = cell + step
			if seen.has(next) or maxi(absi(next.x - from.x), absi(next.y - from.y)) > UNSTICK_TILES:
				continue
			seen[next] = true
			queue.append(next)
	return TideBand.NO_CELL


# Host: the chamber flooded. Whoever stands in it pays for staying past the turn.
func _catch_players() -> void:
	if chamber.is_empty() or _session == null or not is_instance_valid(_session):
		return
	for peer: int in _session.peer_ids():
		var player := _session.body(peer)
		if player == null or not is_instance_valid(player) or player.terrain != live:
			continue
		if player.meters.dead or player.taken or not chamber.has(player.cell()):
			continue
		for meter: DataEnums.Meter in tuning.caught_meters:
			player.meters.add(meter, tuning.caught_meters[meter])
		caught.emit(player, _sweep(player))


# Host: the water may take what `player` has in hand; it is left floating in the chamber.
func _sweep(player: PlayerBody) -> StringName:
	var chance: float = float(roll.call()) if roll.is_valid() else _dice.randf()
	var slot: int = player.held_slot
	if chance >= tuning.sweep_chance or tuning.sweep_units <= 0 or slot < 0 or slot >= player.inventory.slots.size():
		return &""
	var id: StringName = player.inventory.slots[slot].item_id
	if id.is_empty():
		return &""
	var taken: int = player.inventory.take_from_slot(slot, tuning.sweep_units)
	if taken <= 0:
		return &""
	_session.spawn_pickup(id, taken, IslandLayout.cell_center(chamber[chamber.size() - 1]))
	return id


# Host: the first completed search on the dry floor lays what the cache holds beside it.
func _on_cache_searched(by: Node) -> void:
	if cache == null or cache.opened or not low or not is_host() or not (by is PlayerBody):
		return
	var rolled: Array[TideLoot] = cache_contents()
	var at: int = 0
	for row: TideLoot in rolled:
		if not GameState.content.has_entry(&"items", row.item_id):
			continue
		_session.spawn_pickup(row.item_id, row.count, cache.position + Vector2(DROP_STEPS[at % DROP_STEPS.size()]) * (TILE * 0.5))
		at += 1
	_open_cache()
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			receive_cache_open.rpc_id(peer)
			sent_count += 1


func _open_cache() -> void:
	if cache == null or cache.opened:
		return
	cache.opened = true
	cache_opened.emit()


# Host: a joiner or a rejoined player hears that the cache is open, after the world state that loads
# its island.
func _send_cache(peer: int) -> void:
	if cache_is_open() and is_host() and multiplayer.get_peers().has(peer):
		receive_cache_open.rpc_id(peer)
		sent_count += 1


## How far the coming turn shows, 0 to 1 (the water creeping back over the band, or off it).
func warn_fraction() -> float:
	return float(_warn) / float(tuning.warn_steps) if tuning != null and tuning.warn_steps > 0 else 0.0


func _draw() -> void:
	if live == null:
		return
	var coming: float = warn_fraction()
	# The band itself is drawn by the island's TerrainView (beach at low tide, shallows at high);
	# here only the wet specks that tell uncovered sand from the dry beach.
	if low:
		for cell: Vector2i in band:
			var origin: Vector2 = Vector2(cell) * TILE
			draw_rect(Rect2(origin + Vector2(float(posmod(cell.x * 7 + cell.y * 3, 11)) + 2.0, float(posmod(cell.x * 5 + cell.y * 11, 9)) + 3.0), Vector2(2.0, 1.0)), WET_SPECK)
	var dry: Texture2D = PropLook.frame_of(CHAMBER_ART, &"low")
	var wet: Texture2D = PropLook.frame_of(CHAMBER_ART, &"high")
	for cell: Vector2i in chamber:
		var origin: Vector2 = Vector2(cell) * TILE
		if not low:
			draw_texture(wet, origin)
			continue
		draw_texture(dry, origin)
		# The water creeping back in from the bottom of the cell as the turn comes.
		var rows: float = floorf((TILE - 2.0) * coming * 0.75)
		if coming > 0.0 and rows > 0.0:
			_draw_rows(wet, origin, TILE - 1.0 - rows, rows)
	_draw_mark()


# Draws the rows from `from_row` down, `rows` tall, of the frame `texture` at `origin`.
func _draw_rows(texture: Texture2D, origin: Vector2, from_row: float, rows: float) -> void:
	var atlas := texture as AtlasTexture
	if atlas == null:
		return
	var region := Rect2(atlas.region.position + Vector2(0.0, from_row), Vector2(atlas.region.size.x, rows))
	draw_texture_rect_region(atlas.atlas, Rect2(origin + Vector2(0.0, from_row), region.size), region)


# The tide mark on the rocks: a notched stone post with the waterline on it. Soaked up to the line;
# one red scratch beside it per warning step as the turn comes.
func _draw_mark() -> void:
	if mark == TideBand.NO_CELL:
		return
	var origin: Vector2 = Vector2(mark) * TILE
	draw_texture(PropLook.frame_of(POST_ART, &"dry"), origin)
	var wet: float = floorf(mark_level() * 10.0)
	if wet > 0.0:
		_draw_rows(PropLook.frame_of(POST_ART, &"wet"), origin, float(POST_FOOT_PX) - wet, wet)
	var ticks: Texture2D = PropLook.frame_of(TICK_ART, StringName("warn_%d" % mini(_warn, 3)))
	if _warn > 0 and ticks != null:
		draw_texture(ticks, origin + TICKS_AT)


## The waterline on the mark, 0 (lowest) to 1 (highest): under the notch at low tide, over it at
## high tide, and at the notch as the tide turns.
func mark_level() -> float:
	var swing: float = 0.5 * sin(PI * Tide.stretch_fraction(tuning, time_s()))
	return 0.5 - swing if low else 0.5 + swing

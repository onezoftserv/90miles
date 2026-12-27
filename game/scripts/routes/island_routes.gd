class_name IslandRoutes
extends Node
## The routes an island offers (escape-routes). The level adds one at the path `Routes` of the
## session on every peer. The host starts a route for a sender, picks the riders and tells the
## clients; the riders leave the island into the crossing and everyone else stays, with every route
## still on offer. Discovery is host-only state; no map UI reads it yet.
## rutas-claras: a found route is told to every peer, whose HUD shows the island chain's hint for it
## (`hint_of`); a start or a care step the host refuses is told to the sender with its reason
## (RouteRefusal), which the sender's HUD shows. Both reach the HUD through the session's
## `route_found` and `route_refused` signals, so they are the same for a solo player.

## Every peer: `route_id` started with these riders.
signal route_started(route_id: StringName, peer_ids: Array[int])
## Host: a route became known.
signal route_discovered(route_id: StringName)
## Host: `peer`'s launch of `route_id` was seen by a patrol and did not start (island-pressure).
signal launch_seen(route_id: StringName, peer: int)
## Host: `peer`'s launch of `route_id` was refused because the raft's lashings would not hold
## (la-travesia "Las amarras").
signal launch_refused(route_id: StringName, peer: int)
## Host (el-tigre, la-jefa-avisa): a hunting tiger heard the raft that left on `route_id` and follows
## it out: the crossing carries one pass of hers that takes `integrity` unless it is shooed.
signal launch_rammed(route_id: StringName, integrity: float)
## Host (fishing-boat): `peer` signalled the carrier of `route_id` and it did not stop: its roll
## failed, or it was already asked this in-game hour. Nothing was spent and nobody left.
signal carrier_passed(route_id: StringName, peer: int)
## Host (el-nido): `peer` dug up the nest of `route_id`'s carrier; she carries nobody from now on.
signal nest_dug(route_id: StringName, peer: int)
## rutas-claras, host: `peer`'s start of `route_id` (or a care step of its carrier) was refused for
## `key`, a RouteRefusal key the sender's HUD words.
signal start_refused(route_id: StringName, peer: int, key: StringName)
## A joiner: the host's departures and crossings under way arrived (crossing-late-join);
## `restored` are the crossings this peer built or refreshed from them.
signal progress_received(restored: Array[Crossing])

const GROUP: StringName = &"island_routes"
const HOST_ID: int = 1
## Host: seconds between the discovery checks a clock-gated route needs (dolphins, fishing-boat).
const DISCOVER_EVERY_S: float = 1.0
## primera-hora: a launch a patrol boat would see is only a warning on the first press; a second
## press within this many seconds is the launch it sees (and the spot that follows).
const CONFIRM_S: float = 6.0
## Cells (4-neighbour steps) apart two sightings keep.
const SIGHTING_APART_TILES: int = 4
## cada-cosa-a-mano: tiles a carrier keeps from the ground the raft lies on: twice the reach of a hand, so
## no spot by the carrier is the raft's too.
const CLEAR_OF_RAFT_TILES: int = 3
## The sea's water, where a sighting's carrier floats.
const SEA_WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS]
## la-desembocadura: where a carrier placed from its starter POI may float (the skiff on the river).
const STARTER_WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BRACKISH]
## el-nido: mixed into the island's seed so the nest's roll follows no other system's.
const NEST_SALT: int = 0x6e1d0
## el-nido: the nest lies on beach at least this many tiles (Chebyshev) from any water, above the
## wet sand, and this many clear of anything else on the island.
const NEST_DRY_TILES: int = 2
const NEST_CLEAR_TILES: int = 2
## la-esperanza: hex digits of the island hash that seed its rolled rows (15 fit in an int).
const ROWS_SEED_HEX: int = 15
## las-nasas: the largest cell coordinate a granted carrier may arrive at on a client (an island is far
## smaller).
const MAX_GRANT_CELL: int = 1024
## la-esperanza: the run flag the host sets when a named carrier takes riders, with its NPC id
## (`rode_with_ramon`): his dialogue reads it to remember the trip.
const RODE_FLAG: String = "rode_with_%s"

var offered: Array[RouteData] = []
var discovered: Dictionary[StringName, bool] = {}
## Every peer (la-libreta-contesta): the routes found on this island, whose hints the HUD has shown, in
## the order they were found; the libreta keeps them.
var told: Array[StringName] = []
## Host (no-ha-pasado): the island is being taken down (IslandTravel): nothing more is found on it. A hurricane
## that goes with it clears the sky for a moment, and everybody was told of a way out of the island left.
var closing: bool = false
## rutas-claras: the chain the island was generated from (its route rows carry the hints), or empty
## for a handmade island.
var chain_id: StringName = &""
## Peer id -> the route that player left by.
var departed: Dictionary[int, StringName] = {}
## Host: route id -> integrity of the vessel that left (the sandbar frees the raft as the route starts).
var departure_integrity: Dictionary[StringName, float] = {}
## Host: route id -> the fittings of the raft that left (island-stop): its maximum follows from them.
var departure_fittings: Dictionary[StringName, Array] = {}
## Host (fogon-a-bordo): route id -> the stove and pot of the raft that left (Raft.stove_to_sea),
## empty for a raft with no stove and every other vessel.
var departure_stove: Dictionary[StringName, Dictionary] = {}
## Host (la-jefa-avisa): route id -> what the tiger's pass at sea takes from the raft that left
## while she hunted within earshot of its launch (0 or absent: she did not hear it).
var departure_ram: Dictionary[StringName, float] = {}
## dolphins, fishing-boat: route id -> the carrier seen off the beach, on every peer.
var sightings: Dictionary[StringName, RouteSighting] = {}
## Host (fishing-boat): route id -> the in-game hour (`ask_key`) its carrier was last asked.
var _asked: Dictionary[StringName, int] = {}
## el-nido, every peer: route id -> its carrier's nest on this island.
var nests: Dictionary[StringName, TurtleNest] = {}
## el-nido, every peer: route id -> true once its carrier's nest was dug up (she carries nobody).
var spurned: Dictionary[StringName, bool] = {}
## la-esperanza, every peer: route id -> the NPC id that carries it on this island (a rolled row's
## `starter_npc_id`: Ramón's boat off the sandbar); its lines name him. Absent: no one by name.
var carriers: Dictionary[StringName, StringName] = {}
## las-nasas, every peer: route id -> {npc: StringName, cell: Vector2i} for each route an effect granted
## on this island (`grant`): who carries it by name (empty: nobody) and where its carrier floats.
var granted: Dictionary[StringName, Dictionary] = {}
var _discover_s: float = 0.0
## primera-hora, host: seconds of island time, and when each peer was last warned of the boat's sight.
var _clock_s: float = 0.0
var _seen_warned_s: Dictionary[int, float] = {}
# uno-se-apura: the same for the warning of a friend who would stay ashore.
var _leaves_warned_s: Dictionary[int, float] = {}
# lo-prometido: whom that warning named, by peer.
var _leaves_named: Dictionary[int, Array] = {}

var _session: CoopSession
# las-nasas: the island's ground and size (place_sightings), where a granted carrier is put on the host.
var _terrain: TerrainQuery = null
var _size: Vector2i = Vector2i.ZERO
# cada-cosa-a-mano: the ground the raft lies on when it is built, which the carriers keep clear of.
var _raft_ground: Array[Vector2i] = []
# las-nasas: this is the journey's last island (a route it does not offer is never granted here).
var _last_island: bool = false


func _ready() -> void:
	add_to_group(GROUP)


## Offers `route_ids` in `session`'s world; `chain` is the chain the island was generated from.
## los-prismaticos: on the journey's `last_island` a route not offered there is left out.
## la-esperanza: `rows` are the island's rolled route rows; an offered route whose row names a
## carrier NPC is carried by that NPC here (`carriers`).
func setup(session: CoopSession, route_ids: Array[StringName], chain: StringName = &"", last_island: bool = false, rows: Array[ChainRouteEntryData] = []) -> void:
	_session = session
	chain_id = chain
	_last_island = last_island
	var gated: Array[StringName] = closed_by_run(session.run_record if session != null else null, chain, rows)
	for id: StringName in route_ids:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		if route != null and (route.offered_on_last_island or not last_island) and not gated.has(id):
			offered.append(route)
			discovered[id] = route.starts_discovered
	for row: ChainRouteEntryData in rows:
		if row != null and route_ids.has(row.route_id) and not row.starter_npc_id.is_empty():
			carriers[row.route_id] = row.starter_npc_id
	WeatherManager.weather_changed.connect(_on_weather_changed)
	session.player_spawned.connect(_on_player_spawned)
	session.player_rebound.connect(_on_player_rebound)


## el-almendron-hundido (escape-routes "Almendrón capture"): the route ids a row of this island shuts
## for the run `record` is in. A row's `extra_requirements` of kind FLAG_SET are run conditions, read
## here against the run's flags (with `negate`): one that fails keeps the row's route off the island
## (the almendrón's rows need `almendron_hundido` unset, so a car sunk at sea is never offered again).
## The rows read are `rows` (the island's own and its variant's), then chain `chain`'s and its
## variants'. Every other kind is a starter's requirement and is left to the start. No record (a dev
## scene) shuts nothing.
static func closed_by_run(record: RunRecord, chain: StringName, rows: Array[ChainRouteEntryData] = []) -> Array[StringName]:
	var closed: Array[StringName] = []
	if record == null:
		return closed
	var all: Array[ChainRouteEntryData] = []
	all.append_array(rows)
	var chain_data := GameState.content.get_entry(&"chains", chain) as ChainData if not chain.is_empty() else null
	if chain_data != null:
		all.append_array(chain_data.routes)
		for variant: ChainVariantData in chain_data.variants:
			if variant != null:
				all.append_array(variant.routes)
	for row: ChainRouteEntryData in all:
		if row == null or closed.has(row.route_id):
			continue
		for condition: ConditionData in row.extra_requirements:
			if condition != null and condition.kind == ConditionData.Kind.FLAG_SET and not condition.ref_id.is_empty():
				if record.has_flag(condition.ref_id) == condition.negate:
					closed.append(row.route_id)
					break
	return closed


## la-esperanza: the routes island `layout` offers on this run: its `route_ids`, then each of its
## `route_rows` whose carrier is there this time (PoiPlacer.carrier_here, el-nido's roll), in row order.
## The rows roll only on the run's own island, which has an island hash (a dressed handmade island or a
## generated one): every peer holds the same hash, so every peer offers the same routes with nothing
## sent. A layout as drawn (run seed 0) offers its `route_ids` alone.
static func offered_ids(layout: IslandLayoutData) -> Array[StringName]:
	var ids: Array[StringName] = []
	if layout == null:
		return ids
	ids.assign(layout.route_ids)
	var island_hash: String = IslandSource.hash_of(layout)
	if island_hash.length() < ROWS_SEED_HEX:
		return ids
	var rows_seed: int = island_hash.substr(0, ROWS_SEED_HEX).hex_to_int()
	for row: ChainRouteEntryData in layout.route_rows:
		if row != null and not ids.has(row.route_id) and PoiPlacer.carrier_here(row, rows_seed):
			ids.append(row.route_id)
	return ids


## Every peer (dolphins, fishing-boat): puts each offered SIGHTING route's carrier on the water cell
## of `terrain` nearest to `near` that touches land (reading order breaks ties), each at least
## SIGHTING_APART_TILES from the ones before, in the order the routes are offered. The same layout
## gives the same cells on every peer. la-red-fantasma: a route with a cell in `starts` (its starter
## POI's anchor, such as Vieja's ghost net) is placed before the others, nearest that cell instead.
## cada-cosa-a-mano: every other carrier keeps CLEAR_OF_RAFT_TILES from `raft_ground`, the ground the raft
## lies on (the nearest shore water was always beside its site, and E there built the raft and never
## hailed the boat); where no shore water is that far, the nearest is taken as before.
func place_sightings(terrain: TerrainQuery, size: Vector2i, near: Vector2i, starts: Dictionary[StringName, Vector2i] = {}, raft_ground: Array[Vector2i] = []) -> void:
	if not is_instance_valid(_session):
		return
	_terrain = terrain
	_size = size
	_raft_ground = raft_ground
	var order: Array[RouteData] = []
	for route: RouteData in offered:
		if starts.has(route.id):
			order.append(route)
	for route: RouteData in offered:
		if not starts.has(route.id):
			order.append(route)
	var taken: Array[Vector2i] = []
	var sea: PackedByteArray = TerrainQuery.open_sea(terrain, size)
	for route: RouteData in order:
		if route.starter_kind != RouteData.StarterKind.SIGHTING or sightings.has(route.id):
			continue
		var from: Vector2i = starts.get(route.id, near)
		# la-desembocadura: a carrier placed from its starter POI (the skiff beside the river) may float on
		# brackish water; the others keep to the sea's.
		var kinds: Array[DataEnums.Terrain] = STARTER_WATER if starts.has(route.id) else SEA_WATER
		var clear_of: Array[Vector2i] = []
		if not starts.has(route.id):
			clear_of = raft_ground
		var cell: Vector2i = clear_shore_cell(terrain, size, from, taken, clear_of, kinds, sea)
		if cell.x < 0:
			continue
		taken.append(cell)
		_add_sighting(route, cell)


# The carrier of SIGHTING route `route` on `cell`, at the same path on every peer.
func _add_sighting(route: RouteData, cell: Vector2i) -> RouteSighting:
	var sighting := RouteSighting.new()
	sighting.name = RouteSighting.node_name(route.id)
	sighting.route = route
	sighting.climate = _session.climate
	sighting.routes = self
	sighting.position = IslandLayout.cell_center(cell)
	_session.add_child(sighting)
	sightings[route.id] = sighting
	return sighting


## las-nasas, host (escape-routes "A route granted by an effect"): offers `route_id` on this island from
## now on, discovered, carried by name by NPC `npc_id` when one is named (`carriers`: one boatload, and
## he sails with it), and a SIGHTING route's carrier floats on the free shore water cell nearest `near`,
## clear of the island's other carriers and, unless it is under guard, of the raft. Every client is told, with the cell (`receive_grant`), and so is
## a joiner (`send_progress`). False, changing nothing, for an unknown route, a route already offered, a
## route the journey's last island does not offer there, or a SIGHTING route with no shore water.
func grant(route_id: StringName, npc_id: StringName, near: Vector2i) -> bool:
	if not is_instance_valid(_session) or not _session.multiplayer.is_server() or _route(route_id) != null:
		return false
	var route := GameState.content.get_entry(&"routes", route_id) as RouteData
	if route == null or (_last_island and not route.offered_on_last_island):
		return false
	var cell := Vector2i(-1, -1)
	if route.starter_kind == RouteData.StarterKind.SIGHTING:
		if _terrain == null:
			return false
		var taken: Array[Vector2i] = []
		for id: StringName in sightings:
			if is_instance_valid(sightings[id]):
				taken.append(CreatureNav.cell_of(sightings[id].position))
		# cada-cosa-a-mano: a guarded carrier lies where it is seen (the dinghy, drawn by the squad that
		# beached it); every other keeps clear of the raft.
		var clear_of: Array[Vector2i] = []
		if route.guard_radius_tiles <= 0.0:
			clear_of = _raft_ground
		cell = clear_shore_cell(_terrain, _size, near, taken, clear_of)
		if cell.x < 0:
			return false
	_apply_grant(route, npc_id, cell)
	if not _session.multiplayer.get_peers().is_empty():
		receive_grant.rpc(String(route_id), String(npc_id), cell)
	return true


## Clients (las-nasas): the host granted `route_id` on this island, carried by `npc_id` (empty: nobody),
## its carrier on `cell`. Anything not from the host, an unknown route, one already offered, or a
## SIGHTING carrier off the map is ignored.
@rpc("authority", "call_remote", "reliable")
func receive_grant(route_id: String, npc_id: String, cell: Vector2i) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or not is_instance_valid(_session):
		return
	var route := GameState.content.get_entry(&"routes", StringName(route_id)) as RouteData
	if route == null or _route(route.id) != null:
		return
	if route.starter_kind == RouteData.StarterKind.SIGHTING and (cell.x < 0 or cell.y < 0 or cell.x > MAX_GRANT_CELL or cell.y > MAX_GRANT_CELL):
		return
	var carrier := StringName(npc_id)
	if not carrier.is_empty() and not GameState.content.has_entry(&"npcs", carrier):
		carrier = &""
	_apply_grant(route, carrier, cell)


func _apply_grant(route: RouteData, npc_id: StringName, cell: Vector2i) -> void:
	offered.append(route)
	discovered[route.id] = true
	if not npc_id.is_empty():
		carriers[route.id] = npc_id
	if route.starter_kind == RouteData.StarterKind.SIGHTING and not sightings.has(route.id):
		_add_sighting(route, cell)
	granted[route.id] = {"npc": npc_id, "cell": cell}


## el-nido, every peer: lays the nest of each offered route that has one and whose carrier was placed
## (place_sightings first), when the nest's roll for `nest_seed` passes: on the free beach cell of
## `built` nearest to the carrier (`nest_cell`), clear of `avoid` and of every interactable already in
## the session. The same layout gives the same nests on every peer, with nothing sent.
func place_nests(built: IslandLayout, nest_seed: int, avoid: Array[Vector2i] = []) -> void:
	if not is_instance_valid(_session) or built == null:
		return
	var taken: Array[Vector2i] = avoid.duplicate()
	taken.append_array(_fixed_cells())
	for route: RouteData in offered:
		var sighting := sightings.get(route.id) as RouteSighting
		if not route.has_nest() or nests.has(route.id) or not is_instance_valid(sighting) or not nest_rolls(route, nest_seed):
			continue
		var cell: Vector2i = nest_cell(built, CreatureNav.cell_of(sighting.global_position), taken)
		if cell.x < 0:
			continue
		taken.append(cell)
		var nest := TurtleNest.new()
		nest.name = TurtleNest.node_name(route.id)
		nest.setup(route)
		nest.position = IslandLayout.cell_center(cell)
		nest.interacted.connect(_on_nest_dug.bind(route.id))
		_session.add_child(nest)
		nests[route.id] = nest
		if spurned.get(route.id, false):
			_set_spurned(route.id)


# el-nido: the cells of the interactables the island's keepers laid in the session, the same on
# every peer: never a pick-up, a player's handles or a creature's, which come and go by peer.
func _fixed_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if not (node is Node2D) or node is WorldItem or not _session.is_ancestor_of(node):
			continue
		var moving: bool = false
		var up: Node = node.get_parent()
		while up != null and up != _session:
			if up is PlayerBody or up is Creature or up is WorldItem:
				moving = true
				break
			up = up.get_parent()
		if not moving:
			cells.append(CreatureNav.cell_of((node as Node2D).global_position))
	return cells


## el-nido: the seed of an island's nests: its rows and its place in the journey, which every peer has.
static func nest_seed(layout: IslandLayoutData, journey_index: int) -> int:
	return BuriedCaches.layout_seed(layout, journey_index) ^ NEST_SALT


## el-nido: the cells the nest keeps clear of that are laid after the routes or by their own dice:
## the island's buried caches and heavy finds.
static func nest_avoid(built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> Array[Vector2i]:
	var avoid: Array[Vector2i] = BuriedCaches.pick_cells(built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(layout, journey_index))
	for entry: Dictionary in HeavyLoads.pick(built, HeavyTable.standard(), HeavyLoads.layout_seed(layout, journey_index), avoid):
		avoid.append(entry["cell"])
	return avoid


## el-nido: whether an island seeded `nest_seed` has `route`'s nest: one draw of the route's
## `nest_chance`, with dice of its own.
static func nest_rolls(route: RouteData, seed_value: int) -> bool:
	if route == null or not route.has_nest():
		return false
	if route.nest_chance >= 1.0:
		return true
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, String(route.id)])
	return IslandSeeds.roll(rng, route.nest_chance)


## el-nido: the beach cell of `built` a player can walk to from the landing, at least NEST_DRY_TILES
## from any water and more than NEST_CLEAR_TILES from everything that stands on the island and from
## each cell of `taken`, nearest to `near` (reading order breaks ties); (-1, -1) when none.
static func nest_cell(built: IslandLayout, near: Vector2i, taken: Array[Vector2i]) -> Vector2i:
	var rows := BuriedCacheTable.new()
	rows.min_walk_tiles = 0
	rows.clear_tiles = NEST_CLEAR_TILES
	var best := Vector2i(-1, -1)
	var best_d: int = -1
	for cell: Vector2i in BuriedCaches.free_cells(built, rows):
		var crowded: bool = false
		for other: Vector2i in taken:
			if maxi(absi(other.x - cell.x), absi(other.y - cell.y)) <= NEST_CLEAR_TILES:
				crowded = true
				break
		if crowded or not _dry(built, cell):
			continue
		var d: int = (cell - near).length_squared()
		if best_d < 0 or d < best_d:
			best = cell
			best_d = d
	return best


# No water within NEST_DRY_TILES of `cell` (off the grid counts as sea).
static func _dry(built: IslandLayout, cell: Vector2i) -> bool:
	for dy: int in range(-NEST_DRY_TILES, NEST_DRY_TILES + 1):
		for dx: int in range(-NEST_DRY_TILES, NEST_DRY_TILES + 1):
			var at := cell + Vector2i(dx, dy)
			if at.x < 0 or at.y < 0 or at.x >= built.size.x or at.y >= built.size.y:
				return false
			var ground: DataEnums.Terrain = built.terrain.terrain_at(at)
			if _is_water(ground) or ground == DataEnums.Terrain.BRACKISH:
				return false
	return true


## Whether `route_id`'s carrier was spurned on this island (her nest dug up).
func is_spurned(route_id: StringName) -> bool:
	return spurned.get(route_id, false)


# Host (el-nido): the first completed hold digs the nest up: the eggs are laid beside the hole, the
# carrier refuses everyone from now on, and every client hears it.
func _on_nest_dug(by: Node, route_id: StringName) -> void:
	var nest := nests.get(route_id) as TurtleNest
	if not is_instance_valid(nest) or nest.dug or not is_instance_valid(_session) or not _session.multiplayer.is_server():
		return
	var digger := by as PlayerBody
	if digger == null:
		return
	_session.spawn_pickup(nest.route.nest_item_id, nest.route.nest_count, nest.position + Vector2(0.0, IslandLayout.TILE), 0.0, nest.position)
	_set_spurned(route_id)
	if not _session.multiplayer.get_peers().is_empty():
		receive_nest.rpc(route_id)
	nest_dug.emit(route_id, peer_of(digger))


## Clients (el-nido): the host's nest of `route_id` was dug up.
@rpc("authority", "call_remote", "reliable")
func receive_nest(route_id: StringName) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or _route(route_id) == null:
		return
	_set_spurned(route_id)


func _set_spurned(route_id: StringName) -> void:
	spurned[route_id] = true
	var nest := nests.get(route_id) as TurtleNest
	if is_instance_valid(nest):
		nest.dug = true
	var sighting := sightings.get(route_id) as RouteSighting
	if is_instance_valid(sighting):
		sighting.set_spurned(true)


## cada-cosa-a-mano: the shore water cell nearest `near` (see `shore_water_cell`) at least
## CLEAR_OF_RAFT_TILES, in a straight line, from every cell of `clear_of`; the nearest of all when none is.
static func clear_shore_cell(terrain: TerrainQuery, size: Vector2i, near: Vector2i, taken: Array[Vector2i], clear_of: Array[Vector2i], kinds: Array[DataEnums.Terrain] = SEA_WATER, sea: PackedByteArray = PackedByteArray()) -> Vector2i:
	if not clear_of.is_empty():
		var cell: Vector2i = shore_water_cell(terrain, size, near, taken, kinds, sea, clear_of)
		if cell.x >= 0:
			return cell
	return shore_water_cell(terrain, size, near, taken, kinds, sea)


## The water cell (of `kinds`: deep or shallows unless told) of a `size` grid nearest to `near` with a
## cell of no such kind beside it (4-neighbours: its shore), at least SIGHTING_APART_TILES from every
## cell of `taken`; (-1, -1) when none. el-hoyo-azul: only water joined to the open sea
## (TerrainQuery.open_sea). cada-cosa-a-mano: never within CLEAR_OF_RAFT_TILES of a cell of `clear_of`.
static func shore_water_cell(terrain: TerrainQuery, size: Vector2i, near: Vector2i, taken: Array[Vector2i], kinds: Array[DataEnums.Terrain] = SEA_WATER, sea: PackedByteArray = PackedByteArray(), clear_of: Array[Vector2i] = []) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d: int = -1
	# el-hoyo-azul: a carrier floats only on water joined to the open sea, never in a blue hole.
	if sea.is_empty():
		sea = TerrainQuery.open_sea(terrain, size)
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			if not kinds.has(terrain.terrain_at(cell)) or sea[y * size.x + x] == 0:
				continue
			var shore: bool = false
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var side := cell + step
				if side.x >= 0 and side.y >= 0 and side.x < size.x and side.y < size.y and not kinds.has(terrain.terrain_at(side)):
					shore = true
					break
			if not shore:
				continue
			var crowded: bool = false
			for other: Vector2i in taken:
				if absi(other.x - cell.x) + absi(other.y - cell.y) < SIGHTING_APART_TILES:
					crowded = true
					break
			for ground: Vector2i in clear_of:
				if crowded or (ground - cell).length_squared() < CLEAR_OF_RAFT_TILES * CLEAR_OF_RAFT_TILES:
					crowded = true
					break
			if crowded:
				continue
			var d: int = (cell - near).length_squared()
			if best_d < 0 or d < best_d:
				best = cell
				best_d = d
	return best


static func _is_water(terrain: DataEnums.Terrain) -> bool:
	return terrain == DataEnums.Terrain.DEEP or terrain == DataEnums.Terrain.SHALLOWS


## Host (fishing-boat): whether the carrier of `route` stops when asked in the in-game hour `ask_key`
## of the run `run_seed`: always at a success_chance of 1, otherwise one draw seeded by the three, so
## a hail is answered the same way however often it is repeated within that hour.
static func carrier_stops(route: RouteData, run_seed: int, ask_key: int) -> bool:
	if route.success_chance >= 1.0:
		return true
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run_seed, String(route.id), ask_key])
	return rng.randf() < route.success_chance


## la-candela-del-farallon (escape-routes "The cliff fire calls the fishing boat"): whether `route`'s
## carrier stops for `hailer` whatever its hourly answer: it lists `sure_when` and every one holds, or
## (que-te-vean) the hailer has the item it hears in hand.
static func stops_for_sure(route: RouteData, hailer: PlayerBody) -> bool:
	if route != null and hails_with(route, hailer) != null:
		return true
	if route == null or route.sure_when.is_empty() or hailer == null:
		return false
	return ConditionCheck.first_failing(route.sure_when, hailer) == null


## The in-game hour of `climate`'s clock, counted from the run's first dawn.
static func ask_key(climate: ClimateState) -> int:
	if climate == null:
		return 0
	return climate.day * 24 + int(climate.time_of_day_s / DayClock.HOUR_S)


func _process(delta: float) -> void:
	_clock_s += maxf(delta, 0.0)
	if not _is_live_host():
		return
	_discover_s += delta
	if _discover_s >= DISCOVER_EVERY_S:
		_discover_s = 0.0
		discover_check()
		reveal_from_keepsakes()


## The session's host with a connected peer: a peer dropped under the host-lost screen answers
## nothing, and asking it every frame prints an engine error.
func _is_live_host() -> bool:
	if not is_instance_valid(_session):
		return false
	var peer: MultiplayerPeer = _session.multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _session.multiplayer.is_server()


func _exit_tree() -> void:
	if WeatherManager.weather_changed.is_connected(_on_weather_changed):
		WeatherManager.weather_changed.disconnect(_on_weather_changed)


func is_discovered(route_id: StringName) -> bool:
	return discovered.get(route_id, false)


## The peer of `player` in this island's session, or 0 (coop-reconnect: never the node name,
## which a reclaimed body keeps from its first peer).
func peer_of(player: PlayerBody) -> int:
	return _session.peer_of(player) if is_instance_valid(_session) else 0


func has_left(peer_id: int) -> bool:
	return departed.has(peer_id)


## The route `peer_id`'s player left by, or empty.
func route_left_by(peer_id: int) -> StringName:
	return departed.get(peer_id, &"")


## que-te-vean: the item in `hailer`'s hand that `route`'s carrier hears (RouteData.hail_item_id), or null.
static func hails_with(route: RouteData, hailer: PlayerBody) -> ItemData:
	if route == null or route.hail_item_id.is_empty() or hailer == null:
		return null
	var held: ItemData = ItemUser.item_at(hailer, hailer.held_slot)
	return held if held != null and held.id == route.hail_item_id else null


## Host: starts `route_id` for `peer`'s player. False, changing nothing, when the route is not
## offered or not discovered, the player is not on the island, out of reach of the starter, the
## requirements or rider rules refuse, or a patrol boat sees a launch marked as seen (LaunchSight; that
## boat then raises an alert on the sender).
func start_for(peer: int, route_id: StringName) -> bool:
	if not is_instance_valid(_session) or not _session.multiplayer.is_server():
		return false
	discover_check()
	var route := _route(route_id)
	var sender := _session.body(peer)
	if sender == null or has_left(peer):
		return false
	if route == null:
		# rutas-claras: an item that starts a route this island does not offer says so.
		var known := GameState.content.get_entry(&"routes", route_id) as RouteData
		if known != null and known.starter_kind == RouteData.StarterKind.ITEM_USE:
			_refuse(peer, route_id, RouteRefusal.reason(RouteRefusal.NOT_HERE))
		return false
	if not is_discovered(route_id):
		# rutas-claras: an item that starts a route not found yet (the binoculars on a grey day) says
		# what is missing to find it.
		if route.starter_kind == RouteData.StarterKind.ITEM_USE:
			_refuse(peer, route_id, RouteRefusal.of_conditions(route.discover_conditions, sender))
		return false
	# tarp-sail, gulf-stream: a launch from the raft itself sails the raft's variant when it holds.
	route = launch_route(route, sender)
	route_id = route.id
	var anchor: Variant = _anchor(route, sender)
	if anchor == null:
		return false
	# el-ciclon (escape-routes "The sea closed by the hurricane"): nothing leaves the storm key while
	# its hurricane is warned or blowing, and nothing is spent.
	var hurricane := HurricaneKeeper.of(_session)
	if hurricane != null and hurricane.sea_closed():
		_refuse(peer, route_id, RouteRefusal.reason(RouteRefusal.SEA_CLOSED))
		return false
	# rutas-claras: a requirement that does not hold says which (the clear day, the fire, the item).
	# lo-que-dice-la-mar: it names what nobody who would board has.
	var boarding: Array[PlayerBody] = _boarding(route, sender, anchor)
	if not RouteLauncher.can_start(route, sender, boarding):
		_refuse(peer, route_id, RouteRefusal.of_conditions(route.requirements, sender, boarding))
		return false
	# turtle-route: a carrier that needs care carries nobody until it is freed and fed.
	if not carrier_ready(route):
		return false
	# la-travesia "Las amarras": a raft under the refusal line does not launch, and spends nothing.
	# (Its launch prompt already says so: no line is sent.)
	if raft_refused(route):
		launch_refused.emit(route_id, peer)
		return false
	# island-pressure: a launch the patrol sees does not start, spends nothing and is a spot.
	if route.seen_at_launch:
		var seen_by: Creature = LaunchSight.seen_in(_session, sender.global_position)
		if seen_by != null:
			# primera-hora: the first press in the boat's sight is only the warning, as the prompt's
			# (nothing spent, no spot); a second press within CONFIRM_S is the launch it sees.
			if not _confirms(_seen_warned_s, peer):
				var lit: bool = seen_by.data.patrol.searchlight_phases.has(_session.climate.phase)
				_refuse(peer, route_id, RouteRefusal.reason(RouteRefusal.SEEN_LIGHT if lit else RouteRefusal.SEEN_DAY))
				return false
			if seen_by.brain is PatrolRoute:
				(seen_by.brain as PatrolRoute).launch_seen(sender)
			launch_seen.emit(route_id, peer)
			_refuse(peer, route_id, RouteRefusal.reason(RouteRefusal.SEEN))
			return false
	var riders := RouteLauncher.riders(route, sender, _on_island(), anchor)
	if riders.is_empty():
		# rutas-claras: a swimmer who cannot ride hears which of their own rules fails (the energy).
		if route.capacity_mode == RouteData.CapacityMode.PER_SWIMMER:
			_refuse(peer, route_id, RouteRefusal.of_conditions(route.rider_requirements, sender))
		return false
	# uno-se-apura: a launch that would leave a friend ashore is only a warning the first time (nothing spent).
	var left: Array[PlayerBody] = RouteStay.friends(_session, _on_island(), riders)
	if not left.is_empty():
		# lo-prometido: a second press means the friends the first one named, and nobody else.
		var named: Array = _leaves_named.get(peer, [])
		if left.any(func(friend: PlayerBody) -> bool: return not named.has(peer_of(friend))):
			_leaves_warned_s.erase(peer)
		if not _confirms(_leaves_warned_s, peer):
			_leaves_named[peer] = left.map(func(friend: PlayerBody) -> int: return peer_of(friend))
			_warn_of(left, peer, route_id)
			return false
	# fishing-boat: the carrier may not stop; it is asked once an in-game hour, and a refusal spends nothing.
	# la-candela-del-farallon: unless its sure conditions hold for the hailer (a beacon on the cliffs).
	# que-te-vean: a hail made with the horn in hand is blown: the noise is heard, by the guard too.
	var horn: ItemData = hails_with(route, sender)
	if horn != null and not horn.uses.is_empty():
		for effect: EffectData in horn.uses[0].effects:
			EffectApplier.apply(effect, sender, sender)
	if route.success_chance < 1.0 and not stops_for_sure(route, sender):
		var key: int = ask_key(_session.climate)
		var asked_before: bool = _asked.get(route_id, -1) == key
		_asked[route_id] = key
		if asked_before or not carrier_stops(route, int(_session.world_state.get("run_seed", 0)), key):
			carrier_passed.emit(route_id, peer)
			_refuse(peer, route_id, passed_reason(route_id, asked_before))
			return false
	RouteLauncher.spend(route, sender, riders)
	# el-almendron: what starting the route does at the sender (the car's engine heard 25 tiles off,
	# the run's almendron_a_bordo flag), on the host, once the route is sure to leave.
	for effect: EffectData in route.on_start_effects:
		if effect != null:
			EffectApplier.apply(effect, sender, sender)
	# la-esperanza: a carrier with a name remembers who rode with him.
	if carriers.has(route_id):
		_session.run_record.set_flag(rode_flag(carriers[route_id]))
	_send_off(route, anchor, riders)
	return true


## las-noventa-millas (escape-routes "The tide takes the bar"), host: the last tide takes the island.
## Every player still on it who could board (not dead, downed, in a last stand, captive or taken) leaves on the raft
## as it stands, wherever they are: no requirement, no refusal line, no patrol sight, nothing spent.
## The raft's variant (the sail in the trade wind, the Gulf Stream) sails when it holds for them,
## the first of them launching, as a launch from the raft picks; companions beside the raft board as on any launch. With
## no raft standing (the site never finished) nothing leaves. Returns the route that left, or empty.
func force_out() -> StringName:
	if not is_instance_valid(_session) or not _session.multiplayer.is_server():
		return &""
	var riders: Array[PlayerBody] = []
	for player: PlayerBody in _on_island():
		if player != null and not player.meters.dead and not player.meters.downed and not player.meters.last_stand and not player.captive and not player.taken:
			riders.append(player)
	if riders.is_empty():
		return &""
	for route: RouteData in offered:
		if route.starter_kind != RouteData.StarterKind.BUILD_SITE or route.id != route.starter_id or route.vessel != DataEnums.Vessel.RAFT:
			continue
		var anchor: Variant = _structure_at(route)
		if anchor == null:
			continue
		discover_check()
		var sails: RouteData = launch_route(route, riders[0], riders)
		_send_off(sails, anchor, riders)
		return sails.id
	return &""


# Host: `route` leaves from `anchor` with `riders`, everything checked and spent: the vessel's state
# as it stands goes with it, a hunting tiger may follow, companions board, the clients hear first.
func _send_off(route: RouteData, anchor: Variant, riders: Array[PlayerBody]) -> void:
	var route_id: StringName = route.id
	var peers: Array[int] = []
	for rider: PlayerBody in riders:
		peers.append(peer_of(rider))
	departure_integrity[route_id] = _structure_integrity(route)
	# el-tigre, la-jefa-avisa: a hunting tiger that hears a raft leave its island follows it out once.
	# The raft sets out whole (the lashings floor reads what it launched with); her pass comes at sea,
	# warned like a fin, and takes her vessel damage unless a rider shoos her off.
	departure_ram.erase(route_id)
	if route.vessel == DataEnums.Vessel.RAFT:
		var rammed: float = TigerHunt.ram_for(_session, anchor)
		if rammed > 0.0:
			departure_ram[route_id] = rammed
			launch_rammed.emit(route_id, rammed)
	departure_fittings[route_id] = _structure_fittings(route)
	departure_stove[route_id] = _structure_stove(route)
	# papo: a companion beside the vessel boards if there is room after the players.
	# (Found by its group, so this script loads nothing of the run's NPC keepers.)
	for keeper: Node in get_tree().get_nodes_in_group(&"companion_keepers"):
		if keeper.multiplayer == _session.multiplayer and keeper.has_method(&"board"):
			keeper.call(&"board", route, anchor, riders)
	# Clients hear first: their crossing must exist before the host's plan reaches it.
	if not _session.multiplayer.get_peers().is_empty():
		receive_departure.rpc(route_id, peers)
	_depart(route_id, peers)


# primera-hora, uno-se-apura, host: true when `peer` was warned within CONFIRM_S (`book` keeps when), so
# this press is the second; otherwise this press is the warning, and it is remembered.
func _confirms(book: Dictionary[int, float], peer: int) -> bool:
	var warned_s: float = book.get(peer, -INF)
	if _clock_s - warned_s <= CONFIRM_S:
		book.erase(peer)
		return true
	book[peer] = _clock_s
	return false


# uno-se-apura, host: the first press of a launch that leaves friends ashore: whoever pressed reads who
# stays, and each of those friends reads who is about to go.
func _warn_of(left: Array[PlayerBody], peer: int, route_id: StringName) -> void:
	var one: String = _session.player_name(peer_of(left[0]))
	_refuse(peer, route_id, RouteRefusal.reason(RouteRefusal.LEAVES, StringName(one)) if left.size() == 1 else RouteRefusal.reason(RouteRefusal.LEAVES_MORE, &"", left.size()))
	for friend: PlayerBody in left:
		_refuse(peer_of(friend), route_id, RouteRefusal.reason(RouteRefusal.GOING, StringName(_session.player_name(peer))))


## tarp-sail, gulf-stream: what a launch asked of `route` by `sender` sails. A launch from the built
## structure itself (a BUILD_SITE route named as its recipe: the raft) hands over to the first offered,
## discovered route from the same structure whose requirements hold for the sender and whoever would
## board with them (the raft under sail in the trade wind, the raft riding the Gulf Stream); otherwise
## it is `route`. lo-que-dice-la-mar: `boarding` says who leaves (the last tide takes everybody); empty,
## the players beside the structure do.
func launch_route(route: RouteData, sender: PlayerBody, boarding: Array[PlayerBody] = []) -> RouteData:
	if route == null or sender == null or route.starter_kind != RouteData.StarterKind.BUILD_SITE or route.id != route.starter_id:
		return route
	for other: RouteData in offered:
		if other == route or other.starter_kind != RouteData.StarterKind.BUILD_SITE or other.starter_id != route.starter_id:
			continue
		if not is_discovered(other.id):
			continue
		if RouteLauncher.can_start(other, sender, boarding if not boarding.is_empty() else _boarding(other, sender, _structure_at(other))):
			return other
	return route


## Whether `sender`, and whoever would board with them, could leave on the raft's variant `route_id` now
## (`launch_route`): offered, found, and with all it asks.
func variant_holds(route_id: StringName, sender: PlayerBody) -> bool:
	var route: RouteData = _route(route_id)
	return route != null and sender != null and is_discovered(route_id) and RouteLauncher.can_start(route, sender, _boarding(route, sender, _structure_at(route)))


# lo-que-dice-la-mar: who would ride `route` with `sender` leaving from `anchor` (null: nowhere yet), the
# sender alone when they could not board.
func _boarding(route: RouteData, sender: PlayerBody, anchor: Variant) -> Array[PlayerBody]:
	var riders: Array[PlayerBody] = []
	if anchor is Vector2:
		riders = RouteLauncher.riders(route, sender, _on_island(), anchor)
	if riders.is_empty():
		riders.append(sender)
	return riders


## Whether `route`'s carrier takes riders: always, except a tended carrier (turtle-route) that is not
## yet freed and fed, or already left. la-caleta: a named skipper's boat (`carriers`) that already
## sailed with its boatload takes nobody more. la-chalupa: nor a guarded carrier while a shore soldier
## stands by it (RouteSighting.guarded), so a start request names the route and the host's own check
## still reads the guard, as the hold on the carrier does.
func carrier_ready(route: RouteData) -> bool:
	if route == null or route.starter_kind != RouteData.StarterKind.SIGHTING:
		return true
	var sighting := sightings.get(route.id) as RouteSighting
	if is_instance_valid(sighting) and sighting.guarded():
		return false
	if not route.needs_care():
		return not (is_instance_valid(sighting) and sighting.gone)
	return is_instance_valid(sighting) and sighting.ready_to_ride()


## Host (turtle-route): sets the care of `route_id`'s carrier and tells every client.
func share_care(route_id: StringName, freed: bool, fed: int, gone: bool) -> void:
	if not is_instance_valid(_session) or not _session.multiplayer.is_server():
		return
	_set_care(route_id, freed, fed, gone)
	if not _session.multiplayer.get_peers().is_empty():
		receive_care.rpc(route_id, freed, fed, gone)


## Clients (turtle-route): the host's care of a tended carrier.
@rpc("authority", "call_remote", "reliable")
func receive_care(route_id: StringName, freed: bool, fed: int, gone: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	_set_care(route_id, freed, fed, gone)


func _set_care(route_id: StringName, freed: bool, fed: int, gone: bool) -> void:
	var sighting := sightings.get(route_id) as RouteSighting
	if is_instance_valid(sighting) and sighting.route != null and leaves_with_riders(route_id):
		sighting.set_care(freed, fed, gone)


## el-bote-amarrado (escape-routes "Tying the family's boat down"): whether a carrier tied against the
## hurricane (RouteData.storm_tie) can be tied now on this peer: the island's hurricane is warned and
## its ties are open (HurricaneKeeper.ties_open, the raft's own window). False with no hurricane.
func storm_tie_open() -> bool:
	var hurricane := HurricaneKeeper.of(_session)
	return hurricane != null and hurricane.ties_open()


## el-bote-amarrado, host: ties `route_id`'s storm-tie carrier when its window is still open on the
## host: it is freed on every peer and the route's tied flag is set (its line on every peer). False,
## changing nothing, for a carrier that is not a storm tie, already tied or gone, or once the window
## has closed (a client's hold that ended inside the last seconds).
func tie_against_storm(route_id: StringName) -> bool:
	if not is_instance_valid(_session) or not _session.multiplayer.is_server():
		return false
	var sighting := sightings.get(route_id) as RouteSighting
	if not is_instance_valid(sighting) or sighting.route == null or not sighting.route.storm_tie:
		return false
	if sighting.freed or sighting.gone or not storm_tie_open():
		return false
	share_care(route_id, true, sighting.fed, false)
	_session.run_record.set_flag(sighting.route.storm_tied_flag())
	return true


## el-bote-amarrado, host: the island's hurricane came in. Every offered carrier tied against it that
## was not tied is lost: gone on every peer (a joiner hears it with the care), carrying nobody, and
## its route's lost flag is set (its line on every peer). A tied one holds. Returns the routes lost,
## in offer order.
func storm_came_in() -> Array[StringName]:
	var lost: Array[StringName] = []
	if not is_instance_valid(_session) or not _session.multiplayer.is_server():
		return lost
	for route: RouteData in offered:
		if route == null or not route.storm_tie:
			continue
		var sighting := sightings.get(route.id) as RouteSighting
		if not is_instance_valid(sighting) or sighting.freed or sighting.gone:
			continue
		share_care(route.id, false, sighting.fed, true)
		_session.run_record.set_flag(route.storm_lost_flag())
		lost.append(route.id)
	return lost


## Whether `route_id`'s carrier leaves the island with its riders, on every peer: a tended carrier
## (turtle-route) or, la-caleta, a boat a named skipper carries here (`carriers`: Ramón's boat takes
## one boatload, off the sandbar or out of the coast cay's cove), or, la-chalupa, a carrier marked so
## (`RouteData.carrier_leaves`: the guard's dinghy, which the host also takes away mid-stay).
func leaves_with_riders(route_id: StringName) -> bool:
	if carriers.has(route_id):
		return true
	var sighting := sightings.get(route_id) as RouteSighting
	return is_instance_valid(sighting) and sighting.route != null and (sighting.route.needs_care() or sighting.route.carrier_leaves)


## Whether `route` starts from a built raft too loose to launch (la-travesia "Las amarras"): a raft
## route from a build site whose structure stands under the tuning's refusal line. Never a route
## with no built vessel (a swim, a board). Every peer reads the same raft state.
func raft_refused(route: RouteData) -> bool:
	if route == null or route.starter_kind != RouteData.StarterKind.BUILD_SITE or route.vessel != DataEnums.Vessel.RAFT:
		return false
	return too_loose(_structure_integrity(route))


## Whether a raft at `integrity` is refused at launch.
static func too_loose(integrity: float) -> bool:
	return integrity < CrossingTuning.standard().launch_refuse_below


## Whether a raft at `integrity` launches with a warning.
static func loose(integrity: float) -> bool:
	return integrity < CrossingTuning.standard().launch_warn_below


## lo-que-ya-se-fue: whether `route_id` starts from a carrier that has left the island for good (the boat
## the hurricane took, the skipper who sailed, the turtle who swam off): nobody finds it any more, nobody
## who knows the ways off names it, and the libreta strikes it off. Every peer reads the same.
func has_gone(route_id: StringName) -> bool:
	var sighting := sightings.get(route_id) as RouteSighting
	return is_instance_valid(sighting) and sighting.gone


## Host, tomas: marks every offered route not yet discovered as discovered (an old balsero who knows
## each way off), each with `route_discovered`; the ids marked, in offer order. Whoever asks shows them in
## words of its own (his call, the lookout's pages), so no hint shows here; se-queda-escrito: every peer's
## libreta keeps them, as it keeps a route found on foot.
func reveal_all() -> Array[StringName]:
	var found: Array[StringName] = []
	for route: RouteData in offered:
		if is_discovered(route.id) or has_gone(route.id):
			continue
		discovered[route.id] = true
		found.append(route.id)
		_keep_told(route.id)
		route_discovered.emit(route.id)
	if not found.is_empty() and is_instance_valid(_session) and not _session.multiplayer.get_peers().is_empty():
		receive_told.rpc(found)
	return found


## los-recuerdos-que-faltan, host (escape-routes "The piece of map"): a keepsake that reveals routes on
## arrival (its `island_arrival_effects`, REVEAL_ROUTES) shows its holder the last `count` offered routes
## nobody has found, once `delay_s` seconds of island time have let the party see what the landing shows
## by itself. The last offered is the island's rarest, a carrier rolled for this run. With nothing
## hidden here it is kept for a later island: its limit is claimed only when it shows something. An
## off-graph island (the secret cay) is never shown.
func reveal_from_keepsakes() -> void:
	var hidden: Array[StringName] = []
	for route: RouteData in offered:
		if not is_discovered(route.id) and not has_gone(route.id):
			hidden.append(route.id)
	if hidden.is_empty():
		return
	var layout: IslandLayoutData = ChainVariants.layout_on(_session)
	if layout != null and layout.off_graph:
		return
	for player: PlayerBody in _on_island():
		if not CoopSession.is_alive(player):
			continue
		for keepsake: KeepsakeData in Recuerdos.carried(player):
			for effect: EffectData in keepsake.island_arrival_effects:
				if effect.kind != EffectData.Kind.REVEAL_ROUTES or _clock_s < effect.delay_s or hidden.is_empty() \
						or not ConditionCheck.all_hold(effect.conditions, player) or not EffectApplier.claimed(effect, player):
					continue
				for route_id: StringName in reveal_hidden(effect.count):
					hidden.erase(route_id)
					player.hear_keepsake(keepsake.id)


## la-gente-del-cayo, host (escape-routes "Someone who shows the ways out"): shows the last `count` offered
## routes nobody has found, the last offered first (the island's rarest, a carrier rolled for this run),
## to every peer. Returns the ids shown.
func reveal_hidden(count: int) -> Array[StringName]:
	var shown: Array[StringName] = []
	if not is_instance_valid(_session) or not _session.multiplayer.is_server():
		return shown
	for at: int in range(offered.size() - 1, -1, -1):
		if shown.size() >= maxi(count, 1):
			break
		var route_id: StringName = offered[at].id
		if is_discovered(route_id) or has_gone(route_id):
			continue
		discovered[route_id] = true
		shown.append(route_id)
		route_discovered.emit(route_id)
		_tell_found(route_id)
	return shown


## Host: marks every undiscovered route whose discover conditions hold for a player on the island.
func discover_check() -> void:
	if closing:
		return
	for route: RouteData in offered:
		# turtle-route: a SIGHTING route with no conditions of its own is found by seeing its carrier.
		var by_sight: bool = route.starter_kind == RouteData.StarterKind.SIGHTING
		if is_discovered(route.id) or (route.discover_conditions.is_empty() and not by_sight):
			continue
		for player: PlayerBody in _on_island():
			if ConditionCheck.all_hold(route.discover_conditions, player) and _sees_starter(route, player):
				discovered[route.id] = true
				route_discovered.emit(route.id)
				_tell_found(route.id)
				break


## rutas-claras: the hint of `route_id` in `locale`: the island's chain row for it, else the first
## chain row (by chain id) that names the route with a hint (a handmade island offering a reef route);
## "" when no row has one. el-hotel: a row the island's chain variant adds comes first (the resort's
## almendrón behind the hotel). el-caserio: before both, the island's own route rows (a hand-drawn
## island's, such as Ramón's cove, or the fishing village's almendrón behind the houses).
func hint_of(route_id: StringName, locale: String = Habla.locale) -> String:
	var row := hint_row(route_id)
	if row == null:
		return ""
	return Habla.both(row.hint_es, row.hint_en, locale)


## The row of a chain's routes that has `route_id`'s hint here, or null.
func hint_row(route_id: StringName) -> ChainRouteEntryData:
	var layout: IslandLayoutData = ChainVariants.layout_on(_session)
	var rows: Array[ChainRouteEntryData] = []
	if layout != null:
		rows.append_array(layout.route_rows)
	rows.append_array(ChainVariants.route_rows(layout))
	var own := GameState.content.get_entry(&"chains", chain_id) as ChainData if not chain_id.is_empty() else null
	if own != null:
		rows.append_array(own.routes)
	for id: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		if chain != null and chain != own:
			rows.append_array(chain.routes)
	for row: ChainRouteEntryData in rows:
		if row != null and row.route_id == route_id and not (row.hint_es.is_empty() and row.hint_en.is_empty()):
			return row
	return null


## rutas-claras, host: `peer` tried a care step of `route_id`'s carrier with nothing it takes in hand;
## they hear what it wants (the first item of the step under way).
func refuse_care(peer: int, route_id: StringName, item_id: StringName) -> void:
	if item_id.is_empty():
		return
	_refuse(peer, route_id, RouteRefusal.reason(RouteRefusal.ITEM, item_id))


# rutas-claras, host: tells `peer` why `route_id` did not start (`why` from RouteRefusal); the host's
# own player hears it here, a client through `receive_refusal`.
func _refuse(peer: int, route_id: StringName, why: Dictionary) -> void:
	var key: StringName = why.get("key", RouteRefusal.NONE)
	if key == RouteRefusal.NONE or not is_instance_valid(_session):
		return
	start_refused.emit(route_id, peer, key)
	var ref: StringName = why.get("ref", &"")
	var amount: int = int(why.get("amount", 0))
	if peer == _session.multiplayer.get_unique_id():
		_session.route_refused.emit(route_id, key, ref, amount)
	elif _session.multiplayer.get_peers().has(peer):
		receive_refusal.rpc_id(peer, route_id, key, ref, amount)


## The refused sender (rutas-claras): the host did not start `route_id` for this peer's player.
@rpc("authority", "call_remote", "reliable")
func receive_refusal(route_id: StringName, key: StringName, ref: StringName, amount: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or not GameState.content.has_entry(&"routes", route_id) or not is_instance_valid(_session):
		return
	_session.route_refused.emit(route_id, key, ref, amount)


# rutas-claras, host: a route was found on this island: every peer's HUD shows its hint.
func _tell_found(route_id: StringName) -> void:
	if not is_instance_valid(_session):
		return
	_keep_told(route_id)
	_session.route_found.emit(route_id)
	if not _session.multiplayer.get_peers().is_empty():
		receive_found.rpc(route_id)


## Clients (rutas-claras): the host found `route_id` on this island.
@rpc("authority", "call_remote", "reliable")
func receive_found(route_id: StringName) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or _route(route_id) == null or not is_instance_valid(_session):
		return
	_keep_told(route_id)
	_session.route_found.emit(route_id)


## A joiner (la-libreta-contesta): the routes already found here, for the libreta; no hint shows again.
## se-queda-escrito: and every client, those that somebody who knows them all has just named.
@rpc("authority", "call_remote", "reliable")
func receive_told(route_ids: Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	for id: Variant in route_ids:
		if (id is String or id is StringName) and _route(StringName(id)) != null:
			_keep_told(StringName(id))


func _keep_told(route_id: StringName) -> void:
	if not told.has(route_id):
		told.append(route_id)


## la-libreta-contesta: whether the island offers a way off, with a hint of its own, that this peer has
## not been told of (the raft, known from the start, has its own line). One granted here is no news: whoever gave it, or
## the car that brought the party, is why it is offered.
func has_untold() -> bool:
	return offered.any(func(route: RouteData) -> bool:
		return not route.starts_discovered and not granted.has(route.id) and not told.has(route.id) and not has_gone(route.id) and not hint_of(route.id).is_empty())


## cada-tabla-su-aleta: what the libreta writes in `locale` of the carrier that brought the party and lies off this
## landing still (RouteData.beached_line_es, or beached_ready_es once it wants for nothing), or "" with none: granted,
## and not gone with other riders.
func beached_line(locale: String = Habla.locale) -> String:
	for id: StringName in granted:
		var route: RouteData = _route(id)
		var carrier := sightings.get(id) as RouteSighting
		if route != null and route.beached_on_arrival and is_instance_valid(carrier) and not carrier.gone:
			return route.beached_text(carrier.ready_to_ride(), locale)
	return ""


## Clients: the host started a route; its riders leave here too.
@rpc("authority", "call_remote", "reliable")
func receive_departure(route_id: StringName, peer_ids: Array[int]) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or _route(route_id) == null:
		return
	_depart(route_id, peer_ids)


## Host (la-esperanza): why `route_id`'s carrier went past a hailer, as a RouteRefusal reason: asked
## again within the hour, or passed by, naming the island's carrier NPC when its row names one (the
## hailer's HUD then reads "Ramón siguió de largo. ¿No te vio, o no quiso?").
func passed_reason(route_id: StringName, asked_before: bool) -> Dictionary:
	if asked_before:
		return RouteRefusal.reason(RouteRefusal.ASKED)
	return RouteRefusal.reason(RouteRefusal.PASSED, carriers.get(route_id, &""))


## la-esperanza: the run flag set when NPC `npc_id`'s carrier takes riders (RODE_FLAG).
static func rode_flag(npc_id: StringName) -> StringName:
	return StringName(RODE_FLAG % npc_id)


## Host: tells `peer`, which just joined or took back its body, who left by which route, the next
## crossing number and every crossing under way, and sends it those crossings' messages from then on
## (crossing-late-join). CoopSession calls it after the join reply, so the joiner already holds
## every body under its current peer.
func send_progress(peer: int) -> void:
	if not is_instance_valid(_session) or not _session.multiplayer.is_server() or not _session.multiplayer.get_peers().has(peer):
		return
	var crossings := Crossing.under_way(_session)
	var snapshots: Array = []
	for crossing: Crossing in crossings:
		snapshots.append(CrossingSnapshot.of(crossing).to_dict())
	var departures: Dictionary = {}
	for rider: int in departed:
		departures[rider] = String(departed[rider])
	# las-nasas: the routes granted here first, so a departure on one and its carrier's state find it.
	for route_id: StringName in granted:
		var grant_of: Dictionary = granted[route_id]
		receive_grant.rpc_id(peer, String(route_id), String(grant_of["npc"]), grant_of["cell"])
	receive_progress.rpc_id(peer, departures, Crossing.next_serial(_session), snapshots)
	if not told.is_empty():
		var found: Array[String] = []
		for route_id: StringName in told:
			found.append(String(route_id))
		receive_told.rpc_id(peer, found)
	# turtle-route: the tended carriers' care as the host has it. la-caleta: and whether a named
	# skipper's boat already sailed.
	for route_id: StringName in sightings:
		var sighting := sightings[route_id]
		if is_instance_valid(sighting) and sighting.route != null and leaves_with_riders(route_id):
			receive_care.rpc_id(peer, route_id, sighting.freed, sighting.fed, sighting.gone)
	# el-nido: the nests already dug up.
	for route_id: StringName in spurned:
		receive_nest.rpc_id(peer, route_id)
	for crossing: Crossing in crossings:
		crossing.share_with(peer)


## A joiner: the host's departures replace this peer's (nothing starts: those players already left),
## the crossing counter follows the host's, and each crossing under way is built or refreshed.
@rpc("authority", "call_remote", "reliable")
func receive_progress(departures: Dictionary, host_next_serial: int, snapshots: Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or not is_instance_valid(_session):
		return
	_apply_departures(departures)
	if host_next_serial >= 0 and host_next_serial <= Crossing.MAX_SERIAL + 1:
		Crossing.follow_serial(_session, host_next_serial)
	var restored: Array[Crossing] = []
	for raw: Variant in snapshots.slice(0, NetPeers.MAX_PLAYERS):
		var crossing := Crossing.restore(_session, CrossingSnapshot.from_dict(raw))
		if crossing != null:
			restored.append(crossing)
	progress_received.emit(restored)


# Only peer ids leaving by a route the game has are kept. cada-tabla-su-aleta: not only one offered here, since a
# car that sank with its riders is offered no more to whoever builds the island now, and they did leave in it.
func _apply_departures(departures: Dictionary) -> void:
	var kept: Dictionary[int, StringName] = {}
	for rider: Variant in departures:
		var route_id: Variant = departures[rider]
		if rider is int and (route_id is String or route_id is StringName) and _is_a_route(route_id):
			kept[rider] = StringName(route_id)
	departed = kept


## Every peer (el-polizon): `peer`, who joined with the others gone, is gone by `route_id` too. Nothing starts.
## False for a route the game does not have.
func join_departed(peer: int, route_id: StringName) -> bool:
	if not _is_a_route(route_id):
		return false
	departed[peer] = route_id
	return true


static func _is_a_route(route_id: StringName) -> bool:
	return GameState.content.has_entry(&"routes", route_id)


func _depart(route_id: StringName, peer_ids: Array[int]) -> void:
	for peer: int in peer_ids:
		departed[peer] = route_id
	# turtle-route: a tended carrier swims off with its riders, on every peer. la-caleta: so does a
	# named skipper's boat.
	var sighting := sightings.get(route_id) as RouteSighting
	if is_instance_valid(sighting) and sighting.route != null and leaves_with_riders(route_id):
		sighting.set_care(sighting.freed, sighting.fed, true)
	route_started.emit(route_id, peer_ids)


## que-le-falta: whether this island offers `route_id` at all, found or not (every peer has the list).
func offers(route_id: StringName) -> bool:
	return _route(route_id) != null


func _route(route_id: StringName) -> RouteData:
	for route: RouteData in offered:
		if route.id == route_id:
			return route
	return null


# A SIGHTING route is found only within its reveal radius of the carrier while it shows; any
# other route needs nothing more than its discover conditions.
func _sees_starter(route: RouteData, player: PlayerBody) -> bool:
	if route.starter_kind != RouteData.StarterKind.SIGHTING:
		return true
	var sighting := sightings.get(route.id) as RouteSighting
	if not is_instance_valid(sighting) or sighting.gone or not RouteSighting.showing(route, _session.climate):
		return false
	return player.global_position.distance_to(sighting.global_position) <= route.reveal_radius_tiles * PlayerBody.TILE_SIZE


# Where riders must stand: the built structure of a BUILD_SITE route (the sender must be in
# reach of it), the carrier of a SIGHTING route (the riders gather within the boarding radius of
# it), the sender's own spot otherwise. Null when the structure or the carrier is missing or too far.
func _anchor(route: RouteData, sender: PlayerBody) -> Variant:
	if route.starter_kind == RouteData.StarterKind.SIGHTING:
		var sighting := sightings.get(route.id) as RouteSighting
		return sighting.global_position if is_instance_valid(sighting) else null
	if route.starter_kind != RouteData.StarterKind.BUILD_SITE:
		return sender.global_position
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		var structure := node as Node2D
		if structure != null and structure.get_meta(&"recipe_id", &"") == route.starter_id:
			var reach_px: float = PlayerBody.HOLD_REACH_PX
			return structure.global_position if sender.global_position.distance_to(structure.global_position) <= reach_px else null
	return null


# las-noventa-millas: where the built structure of a BUILD_SITE route stands, wherever its riders are;
# null when it is not built.
func _structure_at(route: RouteData) -> Variant:
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		var structure := node as Node2D
		if structure != null and structure.get_meta(&"recipe_id", &"") == route.starter_id and CoopSession.of(structure) == _session:
			return structure.global_position
	return null


# The integrity of the built structure a BUILD_SITE route starts from; the route's own otherwise.
# The fittings on the built structure a BUILD_SITE route starts from (a raft's); none otherwise.
func _structure_fittings(route: RouteData) -> Array[StringName]:
	var found: Array[StringName] = []
	if route.starter_kind == RouteData.StarterKind.BUILD_SITE:
		for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
			if node.get_meta(&"recipe_id", &"") == route.starter_id and node.get(&"fittings") is Array:
				found.assign(node.get(&"fittings"))
				return found
	return found


# fogon-a-bordo: the stove of the structure a BUILD_SITE route starts from (found by what it can
# do: naming the raft here loads in a cycle).
func _structure_stove(route: RouteData) -> Dictionary:
	if route.starter_kind == RouteData.StarterKind.BUILD_SITE:
		for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
			if node.get_meta(&"recipe_id", &"") == route.starter_id and node.has_method(&"stove_to_sea"):
				return node.call(&"stove_to_sea")
	return {}


func _structure_integrity(route: RouteData) -> float:
	if route.starter_kind == RouteData.StarterKind.BUILD_SITE:
		for node: Node in get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
			if node.get_meta(&"recipe_id", &"") == route.starter_id and node.get(&"integrity") is float:
				return node.get(&"integrity")
	return float(route.vessel_integrity)


func _on_island() -> Array[PlayerBody]:
	var list: Array[PlayerBody] = []
	if not is_instance_valid(_session):
		return list
	for peer: int in _session.peer_ids():
		if not has_left(peer):
			list.append(_session.body(peer))
	return list


func _on_weather_changed(_weather_id: StringName) -> void:
	if is_instance_valid(_session) and _session.multiplayer.is_server():
		discover_check()


func _on_player_spawned(_peer_id: int, _body: PlayerBody) -> void:
	if is_instance_valid(_session) and _session.multiplayer.is_server():
		discover_check.call_deferred()


# coop-reconnect: a player who left by a route and rejoined is still gone, under the new peer.
func _on_player_rebound(old_peer: int, new_peer: int, _body: PlayerBody) -> void:
	if departed.has(old_peer):
		departed[new_peer] = departed[old_peer]
		departed.erase(old_peer)

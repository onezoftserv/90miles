class_name HeavyLoads
extends Node2D
## The island's heavy finds on every peer (lo-pesao, player-movement "Heavy loads",
## island-generation "Heavy finds"). The island adds it to the session in `furnish`, so it goes with
## the island's other furniture when the party travels. Where the finds lie is worked out here,
## after the island is built, from the layout alone (its rows and its place in the journey), so
## every peer puts the same finds on the same free cells with nothing sent and the generator
## untouched. Carrying is the host's: a press on a find's handle makes that player a carrier until
## they let go; the find follows its carriers, a lone carrier moves at the find's slow share of
## their speed and two at walking speed, nobody runs with one or uses an item, and stepping into
## water drops it. The host tells every client who carries what and where each find is, and a
## client asks for it all when its island has loaded. A find carried to a build site or a raft job
## that still needs it goes into it; one left beside the raft when it launches rides to the next
## island. Solo has no client, so nothing is sent; one player rolls every find alone.

## A find changed on this peer (taken, let go, used up, laid).
signal load_changed(index: int)
## recien-llegao, sound only (HandSounds): `find` goes aboard a raft that sails.
signal went_aboard(find: HeavyLoad)

const NAME: StringName = &"HeavyLoads"
const LOAD_NAME: String = "Load%d"
const HOST_ID: int = CoopSession.HOST_ID
## Mixed into the layout's hash so the finds do not follow another system's rolls.
const SEED_SALT: int = 0x4ea7e
## The session meta that holds the raft's cargo between islands: {"from": journey index, "items": ids}.
const CARGO_META: StringName = &"heavy_cargo"
## A keeper never holds more finds than this, whatever a message says.
const MAX_LOADS: int = 16
## A client's copy closer than this to where the host says it is eases there; further, it jumps.
const SNAP_PX: float = 48.0
const EASE_PX_PER_S: float = 160.0
const TILE: float = float(IslandLayout.TILE)
## la-onda-corta: no cell for a POI's own find.
const NO_CELL: Vector2i = Vector2i(-1, -1)
## la-onda-corta: how many distances past a POI radio's battery distance its cell may go out to.
const BATTERY_WIDEN: int = 3

var table: HeavyTable = HeavyTable.standard()
## The finds, the rolled ones first in cell order, the same on every peer.
var loads: Array[HeavyLoad] = []
## Host: the messages it sent (the solo test reads it).
var sent_count: int = 0

var _session: CoopSession = null
var _send_left_s: float = 0.0


## Every peer: puts the heavy finds of the island `built` from `layout`, the journey's island
## number `journey_index`, in `session`. Only the table's families get any; the host also lays
## what rode with the raft. la-onda-corta: and every island the finds its POIs lay by their own rule
## (the radio cave's battery), the same on every peer.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> HeavyLoads:
	var keeper := HeavyLoads.new()
	keeper.name = NAME
	keeper.y_sort_enabled = true
	session.add_child(keeper)
	var avoid: Array[Vector2i] = BuriedCaches.pick_cells(built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(layout, journey_index))
	var fixed: Array[Dictionary] = poi_finds(built)
	for entry: Dictionary in fixed:
		avoid.append(entry["cell"])
	keeper.setup(session, built, layout_seed(layout, journey_index), rolls_on(layout), avoid, fixed)
	return keeper


## la-onda-corta (island-generation "The radio cave's battery"): the finds `built`'s POIs lay by their own
## rule, as {"cell": Vector2i, "item_id": StringName} in POI-id order: a POI whose radio names a battery
## and a distance gets one battery on `battery_cell` (none when it has no cell). Worked out from the
## layout and the content alone, so every peer has the same.
static func poi_finds(built: IslandLayout, catalog: ContentCatalog = null) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if built == null or content == null:
		return found
	var ids: Array[String] = []
	for poi_id: StringName in built.poi_cells:
		ids.append(String(poi_id))
	ids.sort()
	for id: String in ids:
		if not content.has_entry(&"pois", StringName(id)):
			continue
		var poi := content.get_entry(&"pois", StringName(id)) as PoiData
		if poi == null or poi.radio == null or poi.radio.battery_id.is_empty() or poi.radio.battery_tiles <= 0:
			continue
		var cell: Vector2i = battery_cell(built, built.poi_cells[StringName(id)], poi.radio.battery_tiles)
		if cell != NO_CELL:
			found.append({"cell": cell, "item_id": poi.radio.battery_id})
	return found


## la-onda-corta: the cell a POI radio's battery lies on: `tiles` from `at` (the larger of the two axes),
## else the next distance out, up to BATTERY_WIDEN more; a land cell reachable on foot from the first
## landing cell that holds nothing standing; the nearest to `at` in a straight line, then the first in
## reading order. NO_CELL when there is none.
static func battery_cell(built: IslandLayout, at: Vector2i, tiles: int) -> Vector2i:
	if built == null or tiles <= 0:
		return NO_CELL
	var landing: Array[Vector2i] = built.landing_cells()
	if landing.is_empty():
		return NO_CELL
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(landing[0])
	var taken: Array[Vector2i] = _standing_cells(built)
	for ring: int in range(tiles, tiles + BATTERY_WIDEN + 1):
		var best: Vector2i = NO_CELL
		for cell: Vector2i in walk:
			if _apart(cell, at) != ring or taken.has(cell) or TerrainQuery.is_water(built.terrain.terrain_at(cell)):
				continue
			if best == NO_CELL or _nearer(cell, best, at):
				best = cell
		if best != NO_CELL:
			return best
	return NO_CELL


## los-pies-de-el-loco (island-generation "Heavy finds and the people"): the cells the finds of the island
## `built` from `layout` are laid on (the rolled one and the POIs' own), as `furnish` lays them: the
## people keep clear of them, since a find under somebody's feet can be neither seen nor told apart
## from them by the interact button. What rode with the raft lies by its site and is not in it.
static func laid_cells(built: IslandLayout, layout: IslandLayoutData, journey_index: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if built == null or layout == null:
		return cells
	var fixed: Array[Dictionary] = poi_finds(built)
	for entry: Dictionary in fixed:
		cells.append(entry["cell"])
	if rolls_on(layout):
		var avoid: Array[Vector2i] = BuriedCaches.pick_cells(built, BuriedCacheTable.standard(), BuriedCaches.layout_seed(layout, journey_index))
		avoid.append_array(cells)
		for entry: Dictionary in pick(built, HeavyTable.standard(), layout_seed(layout, journey_index), avoid):
			cells.append(entry["cell"])
	return cells


## Whether islands of `layout`'s kind roll a find of the table.
static func rolls_on(layout: IslandLayoutData) -> bool:
	return layout != null and not layout.off_graph and HeavyTable.standard().families.has(layout.chain_family)


## The keeper of `session`'s island, or null.
static func of(session: Node) -> HeavyLoads:
	return session.get_node_or_null(NodePath(NAME)) as HeavyLoads if session != null else null


## Whether `item_id` is a heavy find (carried in both hands, never in an inventory).
static func is_heavy(item_id: StringName) -> bool:
	return HeavyTable.standard().row_for(item_id) != null


## The seed of an island's finds: its rows and its place in the journey, which every peer has.
static func layout_seed(layout: IslandLayoutData, journey_index: int) -> int:
	if layout == null:
		return SEED_SALT
	return hash("\n".join(layout.rows)) ^ (journey_index * 6007) ^ SEED_SALT


## The finds for `find_seed` on `built`, as {"cell": Vector2i, "item_id": StringName} in cell
## order: none when the island's roll fails; else up to the table's count, each on a free cell of
## the table's ground, reachable on foot from the first landing cell, at least `min_walk_tiles` of
## walking from it and `clear_tiles` clear of everything that stands on the island, of `avoid`
## (the buried caches) and of each other.
static func pick(built: IslandLayout, rows: HeavyTable, find_seed: int, avoid: Array[Vector2i] = []) -> Array[Dictionary]:
	var picked: Array[Dictionary] = []
	if built == null or rows == null or rows.max_per_island <= 0:
		return picked
	var rng := RandomNumberGenerator.new()
	rng.seed = find_seed
	if rng.randf() >= rows.island_chance:
		return picked
	var ground: Array[Vector2i] = free_cells(built, rows, avoid)
	var free: Array[Vector2i] = ground
	while picked.size() < rows.max_per_island and not free.is_empty():
		var cell: Vector2i = free[rng.randi_range(0, free.size() - 1)]
		var row := rows.roll(rng)
		if row == null:
			break
		picked.append({"cell": cell, "item_id": row.item_id})
		free = free.filter(func(other: Vector2i) -> bool: return _apart(other, cell) > rows.clear_tiles)
	# la-flecha-aparte: never under the arrow post, whose press it took until somebody carried it off.
	for entry: Dictionary in picked:
		var room: Array[Vector2i] = ground.filter(func(cell: Vector2i) -> bool:
			return picked.all(func(other: Dictionary) -> bool: return other == entry or _apart(cell, other["cell"]) > rows.clear_tiles))
		entry["cell"] = RumboKeeper.off_post(built, entry["cell"], room)
	picked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _reading_order(a["cell"], b["cell"]))
	return picked


## Every cell a find may lie on, in reading order.
static func free_cells(built: IslandLayout, rows: HeavyTable, avoid: Array[Vector2i] = []) -> Array[Vector2i]:
	var free: Array[Vector2i] = []
	var landing: Array[Vector2i] = built.landing_cells()
	if landing.is_empty():
		return free
	var taken: Array[Vector2i] = _standing_cells(built)
	taken.append_array(avoid)
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(landing[0])
	for cell: Vector2i in walk:
		if walk[cell] < rows.min_walk_tiles or not rows.terrains.has(built.terrain.terrain_at(cell)):
			continue
		var clear: bool = true
		for other: Vector2i in taken:
			if _apart(cell, other) <= rows.clear_tiles:
				clear = false
				break
		if clear:
			free.append(cell)
	free.sort_custom(_reading_order)
	return free


## Every peer: builds the finds of `built` for `find_seed` (none unless `rolled`), then `fixed` (each
## {"cell", "item_id"}: la-onda-corta, the POIs' own). The host then lays the raft's cargo beside the
## raft site. Call once, with this node in `session`.
func setup(session: CoopSession, built: IslandLayout, find_seed: int, rolled: bool = true, avoid: Array[Vector2i] = [], fixed: Array[Dictionary] = []) -> void:
	_session = session
	if rolled:
		for entry: Dictionary in pick(built, table, find_seed, avoid):
			_add(entry["item_id"], IslandLayout.cell_center(entry["cell"]))
	# la-onda-corta: the POIs' own finds (`poi_finds`: the radio cave's battery), after the rolled ones and
	# before the cargo, so they sit at the same index on every peer with nothing sent.
	for entry: Dictionary in fixed:
		_add(entry["item_id"], IslandLayout.cell_center(entry["cell"]))
	if session == null:
		return
	session.join_state_sent.connect(_send_all)
	if multiplayer.is_server():
		_unload_cargo(built)
	elif _connected():
		# A client whose island loaded after the host's: the finds as the host has them now.
		request_state.rpc_id.call_deferred(HOST_ID)


## The finds of `item_id` not used up within `radius_px` of `at` (global), nearest first: how a
## favour or a build asks whether its heavy part has been brought.
func loads_near(at: Vector2, item_id: StringName, radius_px: float) -> Array[HeavyLoad]:
	var found: Array[HeavyLoad] = []
	for thing: HeavyLoad in loads:
		if not thing.consumed and thing.item_id == item_id and thing.global_position.distance_to(at) <= radius_px:
			found.append(thing)
	found.sort_custom(func(a: HeavyLoad, b: HeavyLoad) -> bool: return a.global_position.distance_squared_to(at) < b.global_position.distance_squared_to(at))
	return found


## Whether `by` may take hold of `thing` now: a standing player on land with free hands (or one
## already carrying it), and room for a carrier. Read on every peer (the prompt).
func can_carry(thing: Variant, by: Variant) -> bool:
	var find := thing as HeavyLoad
	var player := by as PlayerBody
	if find == null or player == null or find.consumed or not loads.has(find):
		return false
	if player.downed or player.captive or player.left_island or player.meters.dead:
		return false
	var peer: int = _peer_of(player)
	if find.carriers.has(peer):
		return true
	return not player.heavy_hands and find.carriers.size() < table.max_carriers


## Whether `by` is one of `thing`'s carriers, as this peer has it.
func carries(thing: Variant, by: Variant) -> bool:
	var find := thing as HeavyLoad
	var player := by as PlayerBody
	return find != null and player != null and find.carriers.has(_peer_of(player))


## Host: `by` takes hold of `thing`. False, changing nothing, when they may not.
func take(thing: Variant, by: Variant) -> bool:
	var find := thing as HeavyLoad
	if not _is_host() or not can_carry(find, by):
		return false
	var peer: int = _peer_of(by as PlayerBody)
	if find.carriers.has(peer):
		return true
	find.carriers.append(peer)
	_changed(find)
	return true


## Host: `by` lets go of `thing`; it stays where it is.
func let_go(thing: Variant, by: Variant) -> void:
	var find := thing as HeavyLoad
	var player := by as PlayerBody
	if not _is_host() or find == null or player == null:
		return
	var peer: int = _peer_of(player)
	if find.carriers.has(peer):
		find.carriers.erase(peer)
		_changed(find)


## Host: `thing` is used up (it went into a build, a raft job or a favour): hidden for good, its
## carriers' hands free. False when it already was.
func consume(thing: HeavyLoad) -> bool:
	if not _is_host() or thing == null or thing.consumed or not loads.has(thing):
		return false
	thing.consumed = true
	thing.carriers.clear()
	_changed(thing)
	return true


## Host: lays a new find of `item_id` at `at` (this node's coordinates, the session's). Null for an
## item that is no heavy find, or with the keeper full.
func lay(item_id: StringName, at: Vector2) -> HeavyLoad:
	if not _is_host() or table.row_for(item_id) == null or loads.size() >= MAX_LOADS:
		return null
	var made := _add(item_id, at)
	_changed(made)
	return made


## Clients: find `index` as the host has it. A new index right after the last adds a find (one
## laid by the host); anything else out of range, or not shaped like a find, is dropped.
@rpc("authority", "call_remote", "reliable")
func receive_load(index: int, item_id: StringName, at: Vector2, carriers: PackedInt32Array, consumed: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	apply_load(index, item_id, at, carriers, consumed)


## The checks and the change of `receive_load`.
func apply_load(index: int, item_id: StringName, at: Vector2, carriers: PackedInt32Array, consumed: bool) -> void:
	if index < 0 or index > loads.size() or index >= MAX_LOADS or not at.is_finite() or carriers.size() > table.max_carriers:
		return
	if index == loads.size():
		if table.row_for(item_id) == null:
			return
		_add(item_id, at)
	var find := loads[index]
	if find.item_id != item_id:
		return
	find.net_target = at
	if find.position.distance_to(at) > SNAP_PX or carriers.is_empty():
		find.position = at
	find.carriers.assign(carriers)
	find.consumed = consumed
	_apply_hands()
	find.refresh()
	load_changed.emit(index)


## Clients: where every find is now, in order, while any is carried.
@rpc("authority", "call_remote", "unreliable_ordered")
func receive_spots(spots: PackedVector2Array) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID:
		return
	for index: int in mini(spots.size(), loads.size()):
		if spots[index].is_finite():
			loads[index].net_target = spots[index]


## Host: a client asks for every find as it is now (its island has just loaded).
@rpc("any_peer", "call_remote", "reliable")
func request_state() -> void:
	if _is_host():
		_send_all(multiplayer.get_remote_sender_id())


func _physics_process(delta: float) -> void:
	if not is_inside_tree():
		return
	# With the connection gone (the host was lost) this copy is a client's: it only eases.
	if not _is_host():
		for find: HeavyLoad in loads:
			if find.position != find.net_target:
				find.position = find.net_target if find.position.distance_to(find.net_target) > SNAP_PX else find.position.move_toward(find.net_target, EASE_PX_PER_S * delta)
		return
	advance(delta)


func _process(delta: float) -> void:
	if is_inside_tree() and _is_host():
		draw_off(delta)


## Host (camina-parejo D9): draws each find behind its carriers' figures, as far off its place as they are
## off their bodies. One nobody carries any more goes to its place in a few frames.
func draw_off(delta: float) -> void:
	for find: HeavyLoad in loads:
		var off: Vector2 = Vector2.ZERO
		var count: int = 0
		for peer: int in find.carriers:
			var body: PlayerBody = _session.body(peer) if _session != null else null
			if body != null:
				off += body.drawn_off
				count += 1
		if count > 0:
			find.drawn_off = off / float(count)
		elif find.drawn_off != Vector2.ZERO:
			var left: Vector2 = find.drawn_off * exp(-delta / NetMotion.SETTLE_S)
			find.drawn_off = left if left.length() >= NetMotion.SETTLED_PX else Vector2.ZERO


## Host: one step: carriers who can no longer carry let go, each carried find follows its carriers
## and goes into a build that needs it, and the clients hear where the carried ones are.
func advance(delta: float) -> void:
	var carried: bool = false
	for find: HeavyLoad in loads:
		if find.consumed or find.carriers.is_empty():
			continue
		_drop_lost_carriers(find)
		if find.carriers.is_empty():
			continue
		carried = true
		_follow(find)
		_deliver(find)
	_send_left_s -= delta
	if carried and _send_left_s <= 0.0:
		_send_left_s = table.send_every_s
		var spots := PackedVector2Array()
		for find: HeavyLoad in loads:
			spots.append(find.position)
		for peer: int in _peers_in_run():
			receive_spots.rpc_id(peer, spots)


# A carrier who is gone, down, captive, dead, off the island, in the water, too far or no longer
# holding interact lets go.
func _drop_lost_carriers(find: HeavyLoad) -> void:
	var reach_px: float = table.drop_reach_tiles * TILE
	for peer: int in find.carriers.duplicate():
		var body: PlayerBody = _session.body(peer) if _session != null else null
		var lost: bool = body == null or body.downed or body.captive or body.left_island or body.meters.dead or not body.intent.interact_held
		if not lost:
			lost = TerrainQuery.is_water(body.terrain.terrain_at(body.cell())) or body.global_position.distance_to(find.global_position) > reach_px
		if lost:
			find.carriers.erase(peer)
			if body != null:
				body.interaction_hold.cancel(body)
			_changed(find)


# A lone carrier's find trails them by the gap; two carriers' find stays between them. It never
# goes onto water.
func _follow(find: HeavyLoad) -> void:
	var sum: Vector2 = Vector2.ZERO
	var count: int = 0
	for peer: int in find.carriers:
		var body := _session.body(peer)
		if body != null:
			sum += body.global_position
			count += 1
	if count == 0:
		return
	var target: Vector2 = sum / float(count)
	if count == 1:
		var gap_px: float = table.follow_gap_tiles * TILE
		var away: Vector2 = find.global_position - target
		if away.length() <= gap_px:
			return
		target += away.normalized() * gap_px
	var at: Vector2 = to_local(target)
	var cell := Vector2i((at / TILE).floor())
	var ground: DataEnums.Terrain = _session.terrain.terrain_at(cell) if _session != null else DataEnums.Terrain.BEACH
	if TerrainQuery.is_water(ground) or TerrainQuery.blocks(ground):
		return
	find.position = at
	find.net_target = at


## Host (el-motor-al-lado): `player` feeds the build site or raft job `site`: every find it still needs
## that lies within a hold's reach of it, in nobody's hands or in theirs, goes in as their deposit, the
## nearest first. So an outboard dragged up to the raft before its job was opened is not left out.
## Returns the units put in.
func hand_in(site: BuildSite, player: PlayerBody) -> int:
	if not _is_host() or site == null or site.built or site.recipe == null or player == null:
		return 0
	var moved: int = 0
	for row: HeavyRow in table.rows:
		if not site.recipe.inputs.has(row.item_id):
			continue
		for find: HeavyLoad in handy(site.interactable, row.item_id, player):
			if not site.take_unit(find.item_id, player, find.icon.global_position):
				break
			consume(find)
			moved += 1
	return moved


## primero-el-remiendo: the finds of `item_id` that `player`'s press at `point` puts in: within a hold's reach of
## it (a raft's job answers along the whole raft), in nobody's hands or in theirs, the nearest first. Every
## peer.
func handy(point: Interactable, item_id: StringName, player: PlayerBody) -> Array[HeavyLoad]:
	var found: Array[HeavyLoad] = []
	if player == null or table.row_for(item_id) == null:
		return found
	var gaps: Dictionary[HeavyLoad, float] = {}
	for find: HeavyLoad in loads:
		if find.consumed or find.item_id != item_id or not (find.carriers.is_empty() or find.carriers.has(_peer_of(player))):
			continue
		gaps[find] = point.distance_from(find.global_position)
		if gaps[find] <= PlayerBody.HOLD_REACH_PX:
			found.append(find)
	found.sort_custom(func(a: HeavyLoad, b: HeavyLoad) -> bool: return gaps[a] < gaps[b])
	return found


## primero-el-remiendo: whether a find that `site` still needs is one `player`'s press there would put in.
func has_for(site: BuildSite, player: PlayerBody) -> bool:
	for id: StringName in site.missing_items():
		if not handy(site.interactable, id, player).is_empty():
			return true
	return false


# A carried find within reach of an unfinished build site or raft job that still needs it goes in.
func _deliver(find: HeavyLoad) -> void:
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site == null or site.built or site.is_queued_for_deletion() or site.multiplayer != multiplayer:
			continue
		if site.interactable.distance_from(find.global_position) > PlayerBody.HOLD_REACH_PX:
			continue
		var carrier: PlayerBody = _session.body(find.carriers[0]) if _session != null else null
		if site.take_unit(find.item_id, carrier, find.icon.global_position):
			consume(find)
			if carrier != null:
				# primero-el-remiendo: it went out of their hands by itself: they read where it went.
				carrier.fed_site.emit({find.item_id: 1} as Dictionary[StringName, int])
			return


## The finds that would sail with `raft` now, the nearest first, up to the table's count. lo-pesao-no-estorba:
## beside her is beside any part of her as she lies drawn (Raft.hull_distance): she is six tiles long and three
## deep, and who drags a drum from inland comes to her far end first. Those aboard her go by her own cell.
func cargo_for(raft: Raft) -> Array[HeavyLoad]:
	var near: Array[HeavyLoad] = []
	if raft == null or _session == null:
		return near
	var reach_px: float = table.cargo_reach_tiles * TILE
	var gaps: Dictionary[HeavyLoad, Vector2] = {}
	for find: HeavyLoad in loads:
		if find.consumed:
			continue
		var gap: float = Raft.hull_distance(raft, find.global_position)
		if gap <= reach_px:
			gaps[find] = Vector2(gap, find.global_position.distance_to(raft.global_position))
			near.append(find)
	near.sort_custom(func(a: HeavyLoad, b: HeavyLoad) -> bool: return gaps[a] < gaps[b] or (gaps[a] == gaps[b] and loads.find(a) < loads.find(b)))
	return near.slice(0, table.raft_cargo)


## Every peer: `raft` sails, and what is about to go with it is told. The host takes it right after (`load_cargo`).
func tell_aboard(raft: Raft) -> void:
	for find: HeavyLoad in cargo_for(raft):
		went_aboard.emit(find)


## Host: `raft` sails. The finds left beside it ride with it, up to the table's count. The island calls
## it before it takes the launched raft away (lo-tuyo: listening to the route here heard it too late).
func load_cargo(raft: Raft) -> void:
	if raft == null or not _is_host() or _session == null:
		return
	var items: Array[StringName] = []
	for find: HeavyLoad in cargo_for(raft):
		items.append(find.item_id)
		consume(find)
	if items.is_empty():
		return
	# A split party's second raft adds its find to the first's, as their lockers do.
	var stowed: Variant = _session.get_meta(CARGO_META, {})
	if stowed is Dictionary and (stowed as Dictionary).get("items") is Array:
		var before: Array[StringName] = []
		before.assign((stowed as Dictionary)["items"])
		items = before + items
	_session.set_meta(CARGO_META, {"items": items})


## Host (el-ultimo-en-llegar): the island being built is reached with no raft come ashore (lost at sea,
## a swim, a capture): what rode beside it is lost with it, as its locker's load is.
static func lose_cargo(session: CoopSession) -> void:
	if session.has_meta(CARGO_META):
		session.remove_meta(CARGO_META)


## lo-pesao-no-estorba: the cells a find that rode in with the raft may be laid on, the best first: dry, with
## nothing standing there, off the raft's berth (`IslandLayout.raft_berth`: on the cell she is mended from it
## took every press) and within `reach_tiles` of her length, so that it sails with her again if nobody moves
## it. First those within a hand of her work point, where a job on her takes the find from the ground, the
## furthest of them from it. With no such cell the berth's own, but never the work point's.
static func cargo_cells(built: IslandLayout, reach_tiles: float) -> Array[Vector2i]:
	var site: Vector2i = built.raft_site
	var work: Vector2i = site + Raft.work_side(built.terrain, site, built.palms)
	var length: Vector2 = Raft.length_from(built.terrain, site)
	var from: Vector2 = IslandLayout.cell_center(site)
	var berth: Array[Vector2i] = IslandLayout.raft_berth(site, StructureArt.land_side(built.terrain, site))
	var taken: Array[Vector2i] = _standing_cells(built)
	taken.append(RumboKeeper.cell_near_site(built))
	var free: Array[Vector2i] = []
	var close: Array[Vector2i] = []
	var out: int = ceili(reach_tiles + length.length() / TILE)
	for y: int in range(-out, out + 1):
		for x: int in range(-out, out + 1):
			var cell: Vector2i = site + Vector2i(x, y)
			var at: Vector2 = IslandLayout.cell_center(cell)
			if cell == work or taken.has(cell) or TerrainQuery.is_water(built.terrain.terrain_at(cell)):
				continue
			if at.distance_to(Geometry2D.get_closest_point_to_segment(at, from, from + length)) <= reach_tiles * TILE:
				(close if berth.has(cell) else free).append(cell)
	var at_work: Vector2 = IslandLayout.cell_center(work)
	var before := func(a: Vector2i, b: Vector2i) -> bool:
		var to_a: float = IslandLayout.cell_center(a).distance_to(at_work)
		var to_b: float = IslandLayout.cell_center(b).distance_to(at_work)
		var by_hand: bool = to_a <= PlayerBody.HOLD_REACH_PX
		if by_hand != (to_b <= PlayerBody.HOLD_REACH_PX):
			return by_hand
		if not is_equal_approx(to_a, to_b):
			return to_a > to_b if by_hand else to_a < to_b
		return _nearer(a, b, site)
	free.sort_custom(before)
	close.sort_custom(before)
	return free if not free.is_empty() else close


# Host: what rode with the raft from the island before lies beside this island's raft site.
func _unload_cargo(built: IslandLayout) -> void:
	var cargo: Variant = _session.get_meta(CARGO_META, {})
	_session.remove_meta(CARGO_META) if _session.has_meta(CARGO_META) else null
	if not cargo is Dictionary or built == null or built.raft_site.x < 0:
		return
	var items: Variant = (cargo as Dictionary).get("items")
	if not items is Array:
		return
	var spots: Array[Vector2i] = cargo_cells(built, table.cargo_reach_tiles)
	if spots.is_empty():
		spots.append(built.raft_site)
	var laid: int = 0
	for id: Variant in items:
		if id is StringName:
			var made := lay(id, IslandLayout.cell_center(spots[laid % spots.size()]))
			if made != null:
				made.brought = true
			laid += 1


func _add(item_id: StringName, at: Vector2) -> HeavyLoad:
	var made := HeavyLoad.create(item_id, at, self)
	made.name = LOAD_NAME % loads.size()
	add_child(made)
	loads.append(made)
	made.refresh()
	return made


# Host: a find changed: hands, look, and every client hears.
func _changed(find: HeavyLoad) -> void:
	_apply_hands()
	find.refresh()
	var index: int = loads.find(find)
	load_changed.emit(index)
	for peer: int in _peers_in_run():
		receive_load.rpc_id(peer, index, find.item_id, find.position, PackedInt32Array(find.carriers), find.consumed)
		sent_count += 1


# Every peer: each player's hands and pace from who carries what: free hands at full speed, a lone
# carrier at the find's slow share, carriers of a shared find at the pair's.
func _apply_hands() -> void:
	if _session == null:
		return
	var factors: Dictionary[int, float] = {}
	for find: HeavyLoad in loads:
		if find.consumed:
			continue
		var row := table.row_for(find.item_id)
		var solo: float = row.solo_speed_factor if row != null else 1.0
		for peer: int in find.carriers:
			factors[peer] = solo if find.carriers.size() < 2 else table.pair_speed_factor
	for peer: int in _session.peer_ids():
		var body := _session.body(peer)
		if body != null:
			body.heavy_hands = factors.has(peer)
			body.heavy_factor = factors.get(peer, 1.0)


# Host: a joiner, a rejoined player or a client that asks gets every find as it is now.
func _send_all(peer: int) -> void:
	if not _is_host() or not multiplayer.get_peers().has(peer):
		return
	for index: int in loads.size():
		var find := loads[index]
		receive_load.rpc_id(peer, index, find.item_id, find.position, PackedInt32Array(find.carriers), find.consumed)
		sent_count += 1


func _exit_tree() -> void:
	# The island goes: nobody is left with heavy hands.
	if _session != null and is_instance_valid(_session):
		for find: HeavyLoad in loads:
			find.carriers.clear()
		_apply_hands()


# Asking a closed peer whether it is the server is an engine error: no live connection, no host.
func _is_host() -> bool:
	return is_inside_tree() and _connected() and multiplayer.is_server()


func _connected() -> bool:
	var peer := multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED


func _peer_of(player: PlayerBody) -> int:
	return _session.peer_of(player) if _session != null else 0


# Connected clients with a player in the session.
func _peers_in_run() -> Array[int]:
	var peers: Array[int] = []
	if _session == null:
		return peers
	for peer: int in multiplayer.get_peers():
		if _session.body(peer) != null:
			peers.append(peer)
	return peers


# Everything that stands on the island: spawns, palms, pick-ups, tide pools, the workbench, the raft
# site, the hut, drinking spots, signs, the chest and the decor.
static func _standing_cells(built: IslandLayout) -> Array[Vector2i]:
	var taken: Array[Vector2i] = [built.solo_spawn, built.workbench, built.raft_site, built.chest]
	taken.append_array(built.coop_spawns)
	taken.append_array(built.palms)
	taken.append_array(built.tide_pools)
	taken.append_array(built.drink_spots)
	taken.append_array(built.hut_cells)
	for list: Array[Dictionary] in [built.pickups, built.signs, built.decor]:
		for entry: Dictionary in list:
			taken.append(entry["cell"])
	return taken


# Chebyshev distance in tiles.
static func _apart(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# la-onda-corta: whether `a` is nearer `at` than `b` in a straight line, ties to the first in reading order.
static func _nearer(a: Vector2i, b: Vector2i, at: Vector2i) -> bool:
	var to_a: int = (a - at).length_squared()
	var to_b: int = (b - at).length_squared()
	return to_a < to_b or (to_a == to_b and _reading_order(a, b))


static func _reading_order(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)

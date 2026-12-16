class_name RouteFinds
extends RefCounted
## wreck-repair, gulf-stream (escape-routes "Route finds"): what an offered route asks for, laid on the
## island so it is there to find: the wreck's nails, resin and fuel drum, the Gulf Stream's compass and
## charts (`RouteData.island_finds`). Host only: they are ordinary pick-ups, which the session shows
## to every client. One stack per item, on land a player can walk to from the landing, at least
## MIN_WALK_TILES from it and APART_TILES from each other, picked with their own dice from the
## island's seed, after everything else, so nothing else on the island moves. Never scaled by party.

const SEED_SALT: int = 0x7f1d5
const MIN_WALK_TILES: int = 10
const APART_TILES: int = 8
## el-almendron-flotante: the salt of a beached carrier's find.
const BEACHED_SALT: int = 0x2a1d0
const WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BRACKISH]


## Lays the finds of every route `offered` names, in offer order and item id order. Nothing on a
## client or without a layout. Returns what was laid.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int, offered: Array[RouteData]) -> Array[WorldItem]:
	var laid: Array[WorldItem] = []
	if session == null or built == null or layout == null or not session.multiplayer.is_server():
		return laid
	var wanted: Array[Array] = []
	var own: Dictionary[StringName, bool] = laid_by_island(layout)
	for route: RouteData in offered:
		if own.has(route.id):
			continue
		var ids: Array = route.island_finds.keys()
		ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
		for item_id: StringName in ids:
			var units: int = route.island_finds[item_id]
			if units > 0:
				wanted.append([item_id, units])
	if wanted.is_empty():
		return laid
	var rng := RandomNumberGenerator.new()
	rng.seed = BuriedCaches.layout_seed(layout, journey_index) ^ SEED_SALT
	var free: Array[Vector2i] = cells(built)
	for entry: Array in wanted:
		if free.is_empty():
			break
		var cell: Vector2i = free[rng.randi_range(0, free.size() - 1)]
		free = free.filter(func(other: Vector2i) -> bool: return maxi(absi(other.x - cell.x), absi(other.y - cell.y)) >= APART_TILES)
		var find := session.spawn_pickup(entry[0], entry[1], IslandLayout.cell_center(cell))
		if find != null:
			laid.append(find)
	return laid


## la-piedra: the routes whose finds the chain `layout` was generated from lays in its own POIs (a
## chain row's `island_lays_finds`); none for a handmade island. el-hotel: the rows its chain variant
## adds count too.
static func laid_by_island(layout: IslandLayoutData, catalog: ContentCatalog = null) -> Dictionary[StringName, bool]:
	var own: Dictionary[StringName, bool] = {}
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null or layout == null:
		return own
	var chain := content.get_entry(&"chains", IslandSource.source_id(layout)) as ChainData
	if chain == null:
		return own
	var rows: Array[ChainRouteEntryData] = ChainVariants.route_rows(layout, content)
	rows.append_array(chain.routes)
	for row: ChainRouteEntryData in rows:
		if row != null and row.island_lays_finds:
			own[row.route_id] = true
	return own


## The land cells a player can walk to from the landing, at least MIN_WALK_TILES steps from it, in
## reading order; cells where the layout lays a pick-up are left out.
## el-almendron-flotante, host: lays `units` of `item_id` on a free cell of `built` as a route's find
## (the same cells `furnish` uses), drawn on a stream of its own so it never lands on the cell the
## island's first find took. Null when the island has no free cell or the item is unknown.
static func lay_one(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int, item_id: StringName, units: int) -> WorldItem:
	if session == null or built == null or layout == null or not session.multiplayer.is_server() or units <= 0:
		return null
	var free: Array[Vector2i] = cells(built)
	if free.is_empty():
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = BuriedCaches.layout_seed(layout, journey_index) ^ SEED_SALT ^ BEACHED_SALT
	var cell: Vector2i = free[rng.randi_range(0, free.size() - 1)]
	return session.spawn_pickup(item_id, units, IslandLayout.cell_center(cell))


static func cells(built: IslandLayout) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	var landing: Array[Vector2i] = built.landing_cells()
	if landing.is_empty():
		return found
	var taken: Dictionary[Vector2i, bool] = {}
	for pickup: Dictionary in built.pickups:
		taken[pickup["cell"]] = true
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(landing[0])
	for cell: Vector2i in walk:
		if walk[cell] >= MIN_WALK_TILES and not taken.has(cell) and not WATER.has(built.terrain.terrain_at(cell)):
			found.append(cell)
	found.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return found

class_name NailonFinds
extends RefCounted
## agua-dulce (island-generation "The nailon at the landing"): the solar still's plastic sheet, which
## the sea snags on the shore of the cays: on every journey island from `tuning.nailon_from_island`
## (the reefs) one, and `tuning.nailon_per_extra_player` more for each player past the first, each on
## a free land cell a player can walk to within `tuning.nailon_within_tiles` of the landing, never
## next to the raft's site. Host only: ordinary pick-ups, which the session shows to every client.
## Rolled with their own dice from the island's seed, after everything else, so nothing else on the
## island moves. Never on an off-graph island (the secret cay) and never laid again on the same
## island.

const TUNING: CraftingTuning = preload("res://resources/crafting_tuning.tres")
const SEED_SALT: int = 0x4a1b0
const WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BRACKISH]


## Lays the island's nailons for a party of `players`. Nothing on a client or without a layout.
## Returns what was laid.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int, players: int, numbers: CraftingTuning = null) -> Array[WorldItem]:
	var laid: Array[WorldItem] = []
	if session == null or built == null or layout == null or layout.off_graph or not session.multiplayer.is_server():
		return laid
	var tuning: CraftingTuning = numbers if numbers != null else TUNING
	for cell: Vector2i in cells(built, layout, journey_index, players, tuning):
		var sheet := session.spawn_pickup(tuning.nailon_item_id, 1, IslandLayout.cell_center(cell))
		if sheet != null:
			laid.append(sheet)
	return laid


## The cells the nailons go on (see the class notes), at most the party's count; none before the
## tuning's island.
static func cells(built: IslandLayout, layout: IslandLayoutData, journey_index: int, players: int, tuning: CraftingTuning) -> Array[Vector2i]:
	var picked: Array[Vector2i] = []
	if journey_index < tuning.nailon_from_island:
		return picked
	var wanted: int = 1 + maxi(players - 1, 0) * maxi(tuning.nailon_per_extra_player, 0)
	var free: Array[Vector2i] = near_landing(built, tuning)
	var rng := RandomNumberGenerator.new()
	rng.seed = BuriedCaches.layout_seed(layout, journey_index) ^ SEED_SALT
	while picked.size() < wanted and not free.is_empty():
		var at: int = rng.randi_range(0, free.size() - 1)
		picked.append(free[at])
		free.remove_at(at)
	return picked


## The land cells a player can walk to from the landing within the tuning's tiles of it, in reading
## order; never a cell the layout lays a pick-up on, and never within a tile of the raft's site.
static func near_landing(built: IslandLayout, tuning: CraftingTuning) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	var taken: Dictionary[Vector2i, bool] = {}
	for pickup: Dictionary in built.pickups:
		taken[pickup["cell"]] = true
	var landing: Array[Vector2i] = built.landing_cells()
	if landing.is_empty():
		return found
	var anchor: Vector2i = landing[0]
	var site: Vector2i = built.raft_site
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(anchor)
	var reach: int = maxi(tuning.nailon_within_tiles, 0)
	for cell: Vector2i in walk:
		if maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)) > reach:
			continue
		if site.x >= 0 and maxi(absi(cell.x - site.x), absi(cell.y - site.y)) <= 1:
			continue
		if taken.has(cell) or WATER.has(built.terrain.terrain_at(cell)):
			continue
		found.append(cell)
	found.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return found

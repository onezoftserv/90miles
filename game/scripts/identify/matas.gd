class_name Matas
extends RefCounted
## fruta-roja (island-generation "Unknown plants on the islands"): the identify game's plants on an
## island once it is built: `per_island` of them on every journey island (none on an off-graph one,
## the secret cay), ordinary pick-ups on the tuning's terrains (dune and scrub; the beach when too
## few are free) on cells a player can walk to from the landing, at least `min_walk_tiles` steps
## from it and `apart_tiles` apart, never where the layout lays a pick-up. On `manzanillo_chance` of
## islands one of them is the manchineel; the rest are drawn by spawn weight among the other unknown
## plants. Host only: the session shows them to every client. Rolled with their own dice from the
## island's seed, after the island's furnishings and before the layout's own pick-ups (whose cells
## they never take), so nothing else on the island moves; not scaled by party size, and never laid
## again on the same island (the caller lays them once).

const SEED_SALT: int = 0x6d47a5


## Lays the island's plants. Nothing on a client, on an off-graph island or without a layout.
## Returns what was laid.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int, numbers: IdentifyTuning = null) -> Array[WorldItem]:
	var laid: Array[WorldItem] = []
	if session == null or built == null or layout == null or layout.off_graph or not session.multiplayer.is_server():
		return laid
	var tuning: IdentifyTuning = numbers if numbers != null else IdentifyTuning.standard()
	# What the island's furnishings already laid (salt, the nailon, route finds) is not grown over.
	# la-misma-mar: what the party left on the island before is still in the tree, on its way out, and counts for
	# nothing: the same run seed grows the same plants whatever was left lying there.
	var lying: Dictionary[Vector2i, bool] = {}
	for node: Node in session.pickups.get_children():
		if node is Node2D and not node.is_queued_for_deletion():
			var at: Vector2 = (node as Node2D).position
			lying[Vector2i(floori(at.x / IslandLayout.TILE), floori(at.y / IslandLayout.TILE))] = true
	var plan: Array[Dictionary] = plan_for(built, layout, journey_index, tuning, lying)
	for entry: Dictionary in plan:
		var plant := session.spawn_pickup(entry["id"], 1, IslandLayout.cell_center(entry["cell"]))
		if plant != null:
			laid.append(plant)
	return laid


## The island's plants as [{id, cell}], in the order laid (the dice's): `per_island` cells (fewer
## when the island has no room) and an id for each.
## `taken` holds more cells to leave free (what the session already laid there).
static func plan_for(built: IslandLayout, layout: IslandLayoutData, journey_index: int, tuning: IdentifyTuning, taken: Dictionary[Vector2i, bool] = {}) -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	if built == null or layout == null or layout.off_graph or tuning == null:
		return plan
	var dice := RandomNumberGenerator.new()
	dice.seed = BuriedCaches.layout_seed(layout, journey_index) ^ SEED_SALT
	var wanted: int = dice.randi_range(mini(tuning.per_island.x, tuning.per_island.y), maxi(tuning.per_island.x, tuning.per_island.y))
	var cells: Array[Vector2i] = pick_cells(built, tuning, wanted, dice, taken)
	var ids: Array[StringName] = pick_ids(cells.size(), tuning, dice)
	for i: int in cells.size():
		plan.append({"id": ids[i], "cell": cells[i]})
	return plan


## Up to `wanted` cells, apart, on the tuning's terrains a player can walk to (the fallback terrains
## when the first give too few).
static func pick_cells(built: IslandLayout, tuning: IdentifyTuning, wanted: int, dice: RandomNumberGenerator, taken: Dictionary[Vector2i, bool] = {}) -> Array[Vector2i]:
	var picked: Array[Vector2i] = []
	var free: Array[Vector2i] = free_cells(built, tuning.terrains, tuning.min_walk_tiles, taken)
	if free.size() < wanted:
		for cell: Vector2i in free_cells(built, tuning.fallback_terrains, tuning.min_walk_tiles, taken):
			if not free.has(cell):
				free.append(cell)
	var apart: int = maxi(tuning.apart_tiles, 0)
	while picked.size() < wanted and not free.is_empty():
		var cell: Vector2i = free[dice.randi_range(0, free.size() - 1)]
		picked.append(cell)
		free = free.filter(func(other: Vector2i) -> bool: return maxi(absi(other.x - cell.x), absi(other.y - cell.y)) >= maxi(apart, 1))
	return picked


## `count` plant ids: the manchineel first on `manzanillo_chance` of rolls, then draws by spawn
## weight among the other unknown plants (an empty id when there is none to draw).
static func pick_ids(count: int, tuning: IdentifyTuning, dice: RandomNumberGenerator) -> Array[StringName]:
	var ids: Array[StringName] = []
	if count <= 0:
		return ids
	var with_manzanillo: bool = dice.randf() < tuning.manzanillo_chance
	if with_manzanillo:
		ids.append(tuning.manzanillo_id)
	var pool: Array[ItemData] = PlantLooks.plants().filter(func(item: ItemData) -> bool: return item.id != tuning.manzanillo_id and item.spawn_weight > 0.0)
	var total: float = 0.0
	for item: ItemData in pool:
		total += item.spawn_weight
	while ids.size() < count:
		if pool.is_empty() or total <= 0.0:
			ids.append(tuning.manzanillo_id)
			continue
		var draw: float = dice.randf() * total
		var chosen: ItemData = pool[pool.size() - 1]
		for item: ItemData in pool:
			draw -= item.spawn_weight
			if draw < 0.0:
				chosen = item
				break
		ids.append(chosen.id)
	return ids


## The cells of `terrains` a player can walk to from the first landing cell, at least `min_walk`
## steps from it, where the layout lays no pick-up, not in `taken` and not within a tile of the
## raft's site, in reading order.
static func free_cells(built: IslandLayout, terrains: Array[DataEnums.Terrain], min_walk: int, taken: Dictionary[Vector2i, bool] = {}) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	var landing: Array[Vector2i] = built.landing_cells()
	if landing.is_empty() or terrains.is_empty():
		return found
	var laid: Dictionary[Vector2i, bool] = {}
	for pickup: Dictionary in built.pickups:
		laid[pickup["cell"]] = true
	var site: Vector2i = built.raft_site
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(landing[0])
	for cell: Vector2i in walk:
		if walk[cell] < min_walk or laid.has(cell) or taken.has(cell) or not terrains.has(built.terrain.terrain_at(cell)):
			continue
		if site.x >= 0 and maxi(absi(cell.x - site.x), absi(cell.y - site.y)) <= 1:
			continue
		found.append(cell)
	found.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return found

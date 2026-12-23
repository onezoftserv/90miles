class_name FoodSpots
extends RefCounted
## What the food changes lay on an island once it is built (island-generation "Salt crusts and the
## old net"): salt crusts to scrape on the rocks by the water (salpreso) and, on some islands, an old
## net washed up on the tide line (enredado). Host only: they are ordinary pick-ups, which the
## session shows to every client. Rolled from the island's rows and its place in the journey with
## their own dice, after everything else, so nothing else on the island moves.

const SEED_SALT: int = 0x5a17
const WATER: Array[DataEnums.Terrain] = [DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BRACKISH, DataEnums.Terrain.DEEP]
const AROUND: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


## Lays the island's salt and, by the tuning's odds, its net. Nothing on a client, on an off-graph
## island (the secret cay) or without a layout.
static func furnish(session: CoopSession, built: IslandLayout, layout: IslandLayoutData, journey_index: int, numbers: FoodTuning = null) -> Array[WorldItem]:
	var laid: Array[WorldItem] = []
	if session == null or built == null or layout == null or layout.off_graph or not session.multiplayer.is_server():
		return laid
	var tuning: FoodTuning = numbers if numbers != null else Spoilage.tuning()
	var rng := RandomNumberGenerator.new()
	rng.seed = BuriedCaches.layout_seed(layout, journey_index) ^ SEED_SALT
	var hold_s: float = tuning.salt_hold(journey_index)
	var crusts: Array[Vector2i] = salt_cells(built, tuning, rng)
	for cell: Vector2i in crusts:
		var crust := session.spawn_pickup(tuning.salt_item_id, tuning.salt_units, IslandLayout.cell_center(cell), hold_s)
		if crust != null:
			laid.append(crust)
	if rng.randf() < tuning.net_chance:
		var shore: Array[Vector2i] = _cells(built, tuning.salt_fallback_terrain, tuning.salt_min_walk_tiles, true)
		shore = shore.filter(func(cell: Vector2i) -> bool: return not crusts.has(cell))
		if not shore.is_empty():
			var cell: Vector2i = built.off_the_site(shore[rng.randi_range(0, shore.size() - 1)], shore)
			var net := session.spawn_pickup(tuning.net_item_id, 1, IslandLayout.cell_center(cell))
			if net != null:
				laid.append(net)
	return laid


## The cells of the island's salt crusts: up to the tuning's count of cells a player can walk to,
## on the crust terrains beside water (the tide line's terrains on an island with none), apart.
## Never a cell the layout lays a pick-up on: a crust does not lie under or over another pick-up; nor the raft's
## site (ultima-vuelta).
static func salt_cells(built: IslandLayout, tuning: FoodTuning, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var picked: Array[Vector2i] = []
	var free: Array[Vector2i] = _cells(built, tuning.salt_terrain, tuning.salt_min_walk_tiles, false)
	if free.is_empty():
		free = _cells(built, tuning.salt_fallback_terrain, tuning.salt_min_walk_tiles, true)
	while picked.size() < tuning.salt_spots and not free.is_empty():
		var cell: Vector2i = built.off_the_site(free[rng.randi_range(0, free.size() - 1)], free)
		picked.append(cell)
		free = free.filter(func(other: Vector2i) -> bool: return maxi(absi(other.x - cell.x), absi(other.y - cell.y)) >= tuning.salt_apart_tiles)
	return picked


# The cells of `terrains` a player can walk to from the landing, at least `min_walk` steps away,
# in reading order; with `by_water`, only those with water on one side. Cells where the layout lays
# a pick-up are left out.
static func _cells(built: IslandLayout, terrains: Array[DataEnums.Terrain], min_walk: int, by_water: bool) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	var landing: Array[Vector2i] = built.landing_cells()
	if landing.is_empty() or terrains.is_empty():
		return found
	var taken: Dictionary[Vector2i, bool] = built.map_cells()
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(landing[0])
	for cell: Vector2i in walk:
		if walk[cell] < min_walk or taken.has(cell) or not terrains.has(built.terrain.terrain_at(cell)):
			continue
		if by_water and not _beside_water(built, cell):
			continue
		found.append(cell)
	found.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return found


static func _beside_water(built: IslandLayout, cell: Vector2i) -> bool:
	for step: Vector2i in AROUND:
		if WATER.has(built.terrain.terrain_at(cell + step)):
			return true
	return false

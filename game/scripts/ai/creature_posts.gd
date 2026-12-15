class_name CreaturePosts
extends RefCounted
## Host only: puts the creatures that stand at posts on an island (noisy-nests: gull colonies and
## the fisherman's dog; perro-flaco: the stray dog), after the island is built, from
## CreaturePostTable. Each rule is rolled once per island from a stream seeded with the run seed
## and the island, so a run repeats and runs differ; the island generator is not touched. A post is
## a free land cell of the rule's terrain, walked far enough from the landing and clear of
## everything that stands on the island, the crab nest and the earlier posts included.

## la-iguana: kinds whose posts are rolled as ever but not stood (the run-bot table's `--posts-off=`),
## so a band can measure an island with and without them while every other post stays where it was.
## Empty in the game.
static var left_out: Array[StringName] = []


## The posts' dice for `run_seed` on the island `layout_id`: seeded with the first 15 hex digits of
## sha256("<run seed>|<layout id>|posts").
static func stream(run_seed: int, layout_id: StringName) -> RandomNumberGenerator:
	var dice := RandomNumberGenerator.new()
	dice.seed = ("%d|%s|posts" % [run_seed, layout_id]).sha256_text().substr(0, 15).hex_to_int()
	return dice


## The posts of the island `built`, number `index` of the run, for `dice`: one entry per post of a
## rule that passed its roll and found a cell, `{"id": StringName, "cell": Vector2i}`, in the table's
## order. Every rule rolls, whether or not the island may have it, so one rule never moves another's
## roll; a rule of several posts (la-piedra) draws its count and every spot each time for the same
## reason. `source` is the chain the island was generated from (IslandSource.source_id), for the rules
## that name chains.
static func pick(built: IslandLayout, table: CreaturePostTable, index: int, dice: RandomNumberGenerator, also_taken: Array[Vector2i] = [], source: StringName = &"") -> Array[Dictionary]:
	var picked: Array[Dictionary] = []
	var origin: Vector2i = built.solo_spawn
	if origin.x < 0 and not built.landing_cells().is_empty():
		origin = built.landing_cells()[0]
	var walked: Dictionary[Vector2i, int] = built.walk_distances_from(origin) if origin.x >= 0 else ({} as Dictionary[Vector2i, int])
	var taken: Array[Vector2i] = []
	taken.assign(RaidDirector._taken(built).keys())
	taken.append_array(also_taken)
	for rule: CreaturePostRule in table.rules:
		var roll: float = dice.randf()
		var spots: Array[int] = [dice.randi()]
		var posts: int = 1
		if rule != null and rule.count.y > 1:
			posts = dice.randi_range(maxi(1, rule.count.x), rule.count.y)
			for k: int in rule.count.y - 1:
				spots.append(dice.randi())
		if rule == null or index < rule.first_island_index or roll >= rule.chance:
			continue
		if not rule.chain_ids.is_empty() and not rule.chain_ids.has(source):
			continue
		var near := Vector2i(-1, -1)
		if not rule.near_poi_id.is_empty():
			if not built.poi_cells.has(rule.near_poi_id):
				continue
			near = built.poi_cells[rule.near_poi_id]
		for k: int in posts:
			var free: Array[Vector2i] = _free(built, rule, walked, taken, near, origin)
			if free.is_empty():
				break
			var cell: Vector2i = free[spots[k] % free.size()]
			taken.append(cell)
			picked.append({"id": rule.creature_id, "cell": cell})
	return picked


# The cells `rule` may stand a post on, in reading order: its terrain, walked far enough from the
# landing, clear of everything taken and, for a rule round a POI, near enough to `near`.
# la-desembocadura: a rule round a POI whose terrains include water nobody walks (brackish, deep)
# also takes those cells near the POI, at least `min_landing_tiles` (Chebyshev) from `origin`.
static func _free(built: IslandLayout, rule: CreaturePostRule, walked: Dictionary[Vector2i, int], taken: Array[Vector2i], near: Vector2i, origin: Vector2i) -> Array[Vector2i]:
	var free: Array[Vector2i] = []
	for cell: Vector2i in walked:
		if walked[cell] < rule.min_landing_tiles or not rule.terrain.has(built.terrain.terrain_at(cell)):
			continue
		if near.x >= 0 and maxi(absi(cell.x - near.x), absi(cell.y - near.y)) > rule.near_tiles:
			continue
		if _clear(cell, taken, rule.clear_tiles):
			free.append(cell)
	var swum: Array[DataEnums.Terrain] = []
	for kind: DataEnums.Terrain in rule.terrain:
		if TerrainQuery.is_water(kind) and not IslandLayout.WALKABLE.has(kind):
			swum.append(kind)
	if not swum.is_empty() and near.x >= 0 and origin.x >= 0:
		for y: int in range(maxi(0, near.y - rule.near_tiles), mini(built.size.y, near.y + rule.near_tiles + 1)):
			for x: int in range(maxi(0, near.x - rule.near_tiles), mini(built.size.x, near.x + rule.near_tiles + 1)):
				var cell := Vector2i(x, y)
				if walked.has(cell) or not swum.has(built.terrain.terrain_at(cell)):
					continue
				if maxi(absi(cell.x - origin.x), absi(cell.y - origin.y)) < rule.min_landing_tiles:
					continue
				if _clear(cell, taken, rule.clear_tiles):
					free.append(cell)
	free.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return free


## Host: places `spawner`'s island's posts through its session; returns the creatures. The
## creatures the layout itself stands come first (los-parajes: a dressed island's parajes write
## them in its rows, IslandLayout.creature_posts); the table's rolled posts keep clear of them.
static func place(spawner: CreatureSpawner, table: CreaturePostTable = null) -> Array[Creature]:
	var made: Array[Creature] = []
	var rules: CreaturePostTable = table if table != null else CreaturePostTable.standard()
	var also: Array[Vector2i] = []
	if is_instance_valid(spawner.raid.nest):
		also.append(CreatureNav.cell_of(spawner.raid.nest.position))
	for post: Dictionary in spawner.built.creature_posts:
		var standing: Creature = _stand(spawner, post["creature_id"], post["cell"])
		if standing != null:
			made.append(standing)
	var dice := stream(spawner.world.island_run_seed, spawner.layout.id)
	for post: Dictionary in pick(spawner.built, rules, spawner.island_index(), dice, also, IslandSource.source_id(spawner.layout)):
		if left_out.has(post["id"]):
			continue
		var creature: Creature = _stand(spawner, post["id"], post["cell"])
		if creature != null:
			made.append(creature)
	return made


# Host: creature `creature_id` stood at `cell` with its nest there; null when unknown or refused.
static func _stand(spawner: CreatureSpawner, creature_id: StringName, cell: Vector2i) -> Creature:
	var data: CreatureData = spawner.world.creature_data(creature_id)
	if data == null:
		return null
	var creature := spawner.session.spawn_creature(data, CreatureNav.center_of(cell))
	if creature == null:
		return null
	creature.world = spawner.world
	creature.nest = creature.position
	creature.advance(0.0)
	return creature


static func _clear(cell: Vector2i, taken: Array[Vector2i], gap: int) -> bool:
	for other: Vector2i in taken:
		if maxi(absi(cell.x - other.x), absi(cell.y - other.y)) <= gap:
			return false
	return true

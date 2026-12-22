extends GutTest
## las-gaviotas, the pure rules (creatures-ai "Gulls in the lighthouse garden"): the posts row that
## stands a pair of gulls by the lighthouse key's old garden, where it stands them over many run
## seeds on the standard and the dark lighthouse, that no older rule's posts move, and that no other
## chain gets them. The behaviour through the shell is in test_las_gaviotas_solo.gd and over the
## network in test_las_gaviotas_net.gd.

const CHAIN: StringName = &"lighthouse_caridad"
const DARK: StringName = &"apagado"
const GARDEN: StringName = &"old_garden"
const GULL: StringName = &"seagull"
const INDEX: int = 4
const T := DataEnums.Terrain


func after_each() -> void:
	ChainVariants.unpin_all()


func _cheb(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


# Where this change's row stands in the shipped table.
# los-ratones re-pin (2026-12-16): the freighter's hull rats are appended after the gulls, so their
# row is no longer the last one. The tables here end at the gulls' row.
func _garden_at() -> int:
	var standard: CreaturePostTable = CreaturePostTable.standard()
	var at: int = -1
	for k: int in standard.rules.size():
		if standard.rules[k].creature_id == GULL and standard.rules[k].near_poi_id == GARDEN:
			at = k
	return at


# The shipped table up to this change's row, and the same table without it.
func _tables() -> Array[CreaturePostTable]:
	var standard: CreaturePostTable = CreaturePostTable.standard()
	var at: int = _garden_at()
	var upto := CreaturePostTable.new()
	upto.rules = standard.rules.slice(0, at + 1)
	var before := CreaturePostTable.new()
	before.rules = standard.rules.slice(0, at)
	return [upto, before]


func test_the_row_is_the_last_and_names_the_garden() -> void:
	var standard: CreaturePostTable = CreaturePostTable.standard()
	var at: int = _garden_at()
	assert_gt(at, -1, "the garden gulls' rule")
	var later_ids: Array[StringName] = []
	for later: CreaturePostRule in standard.rules.slice(at + 1):
		later_ids.append(later.creature_id)
	# los-bobos-de-la-boya re-pin (2026-12-22): then the buoy's boobies.
	assert_eq(later_ids, [&"rata", &"pajaro_bobo"] as Array[StringName], "only the hull rats' rule (los-ratones) comes after it")
	var rule: CreaturePostRule = standard.rules[at]
	assert_eq(rule.creature_id, GULL, "after every older rule, so no other rule's roll moves")
	assert_eq(rule.chance, 1.0, "on every lighthouse key")
	assert_eq(rule.chain_ids, [CHAIN] as Array[StringName], "on the lighthouse only, either variant")
	assert_eq(rule.count, Vector2i(2, 2), "a pair")
	assert_eq(rule.near_poi_id, GARDEN)
	assert_eq(rule.near_tiles, 3)
	assert_eq(rule.terrain, [T.SCRUB, T.BEACH, T.DUNE, T.ROCK] as Array[DataEnums.Terrain])
	assert_eq(rule.clear_tiles, 1, "clear of the garden's fruit and of each other")
	assert_eq(rule.min_landing_tiles, 4)
	var data := GameState.content.get_entry(&"creatures", GULL) as CreatureData
	assert_not_null(data)
	if data == null:
		return
	assert_eq(data.behavior, CreatureData.Behavior.SWOOP_STEAL, "the seagull's own ways")
	assert_string_contains(data.description_es, "jardín viejo", "the album says where they nest")
	assert_string_contains(data.description_en, "old garden")


func test_the_pair_stands_by_the_garden_on_every_lighthouse() -> void:
	var catalog: ContentCatalog = GameState.content
	var chain := catalog.get_entry(&"chains", CHAIN) as ChainData
	var tables := _tables()
	for variant: StringName in [&"", DARK]:
		ChainVariants.pin(CHAIN, variant)
		for seed_value: int in range(1, 41):
			var island: GeneratedIsland = IslandSource.reef_island(chain, INDEX, seed_value, catalog)
			var built: IslandLayout = island.built
			assert_true(built.poi_cells.has(GARDEN), "seed %d %s: the garden" % [seed_value, variant])
			if not built.poi_cells.has(GARDEN):
				continue
			var garden: Vector2i = built.poi_cells[GARDEN]
			var posts: Array[Dictionary] = CreaturePosts.pick(built, tables[0], INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
			var others: Array[Dictionary] = CreaturePosts.pick(built, tables[1], INDEX, CreaturePosts.stream(seed_value, island.layout.id), [], CHAIN)
			assert_eq(posts.slice(0, others.size()), others, "seed %d %s: every older rule's posts stay where they were" % [seed_value, variant])
			var mine: Array[Dictionary] = posts.slice(others.size())
			assert_eq(mine.size(), 2, "seed %d %s: a pair" % [seed_value, variant])
			var fruit: Array[Vector2i] = []
			for entry: Dictionary in built.pickups:
				if _cheb(entry["cell"], garden) <= 3:
					fruit.append(entry["cell"])
			for k: int in mine.size():
				var cell: Vector2i = mine[k]["cell"]
				assert_eq(mine[k]["id"], GULL)
				assert_lte(_cheb(cell, garden), 3, "seed %d %s: within 3 tiles of the garden" % [seed_value, variant])
				assert_true([T.SCRUB, T.BEACH, T.DUNE, T.ROCK].has(built.terrain.terrain_at(cell)), "seed %d %s: on scrub, beach, dune or rock" % [seed_value, variant])
				for at: Vector2i in fruit:
					assert_gt(_cheb(cell, at), 1, "seed %d %s: clear of the garden's fruit" % [seed_value, variant])
				for j: int in k:
					assert_gt(_cheb(cell, mine[j]["cell"]), 1, "seed %d %s: clear of each other" % [seed_value, variant])


func test_no_other_chain_gets_them() -> void:
	var catalog: ContentCatalog = GameState.content
	var tables := _tables()
	for pair: Array in [[&"reef_traps", 4], [&"rock_colony", 4], [&"mangrove_maze", 3], [&"storm_family", 5], [&"final_sandbar", 6]]:
		var chain := catalog.get_entry(&"chains", pair[0]) as ChainData
		for seed_value: int in [1, 2, 3, 7, 14]:
			var island: GeneratedIsland = IslandSource.reef_island(chain, pair[1], seed_value, catalog)
			var posts: Array[Dictionary] = CreaturePosts.pick(island.built, tables[0], pair[1], CreaturePosts.stream(seed_value, island.layout.id), [], pair[0])
			var others: Array[Dictionary] = CreaturePosts.pick(island.built, tables[1], pair[1], CreaturePosts.stream(seed_value, island.layout.id), [], pair[0])
			assert_eq(posts, others, "%s seed %d: the same posts as before the row" % [pair[0], seed_value])

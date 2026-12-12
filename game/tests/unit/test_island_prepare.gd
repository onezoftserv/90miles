extends GutTest
## coop-full-run: the next island is generated on a worker thread ahead of the travel, and the island
## it makes is the one the travel would have made in its own frame. Solo: one peer, offline.

const RUN_SEED: int = 3
const INDEX: int = 4


func before_each() -> void:
	IslandSource.clear_cache()


func after_each() -> void:
	IslandSource.clear_cache()


func test_a_prepared_island_is_the_island_generated_in_the_frame() -> void:
	var chain := GameState.content.get_entry(&"chains", &"reef_traps") as ChainData
	var direct: GeneratedIsland = IslandGenerator.generate(RUN_SEED, INDEX, chain, GameState.content)
	IslandSource.prepare(&"reef_traps", INDEX, RUN_SEED)
	assert_true(IslandSource.is_preparing(&"reef_traps", INDEX, RUN_SEED), "under way on a thread")
	var resolved: Dictionary = IslandSource.resolve(&"reef_traps", INDEX, RUN_SEED)
	assert_false(IslandSource.is_preparing(&"reef_traps", INDEX, RUN_SEED), "taken by the resolve")
	assert_eq(resolved["island_hash"], direct.island_hash, "the same island, hash for hash")
	assert_eq(IslandLayoutWriter.write(resolved["layout"]), IslandLayoutWriter.write(direct.layout), "the same text")


func test_a_finished_island_is_kept_and_costs_nothing_later() -> void:
	IslandSource.prepare(&"reef_traps", INDEX, RUN_SEED)
	IslandSource.settle()
	assert_false(IslandSource.is_preparing(&"reef_traps", INDEX, RUN_SEED))
	var started: int = Time.get_ticks_msec()
	var resolved: Dictionary = IslandSource.resolve(&"reef_traps", INDEX, RUN_SEED)
	assert_lt(Time.get_ticks_msec() - started, 50, "read from the cache")
	assert_not_null(resolved.get("layout"))


func test_a_handmade_island_or_an_unknown_id_starts_nothing() -> void:
	IslandSource.prepare(&"sandbar", 1, RUN_SEED)
	IslandSource.prepare(&"no_such_island", 2, RUN_SEED)
	assert_false(IslandSource.is_preparing(&"sandbar", 1, RUN_SEED))
	assert_false(IslandSource.is_preparing(&"no_such_island", 2, RUN_SEED))


func test_preparing_twice_starts_one_thread() -> void:
	IslandSource.prepare(&"reef_traps", INDEX, RUN_SEED)
	IslandSource.prepare(&"reef_traps", INDEX, RUN_SEED)
	assert_true(IslandSource.is_preparing(&"reef_traps", INDEX, RUN_SEED))
	IslandSource.settle()
	assert_false(IslandSource.is_preparing(&"reef_traps", INDEX, RUN_SEED))


func test_a_swapped_growth_table_is_another_island() -> void:
	IslandSource.prepare(&"reef_traps", INDEX, RUN_SEED)
	var shipped: IslandGrowthData = IslandGrowth.data()
	IslandGrowth.use(shipped.duplicate(true) as IslandGrowthData)
	assert_false(IslandSource.is_preparing(&"reef_traps", INDEX, RUN_SEED), "the prepared island was for the other table")
	IslandGrowth.use(null)
	IslandSource.settle()

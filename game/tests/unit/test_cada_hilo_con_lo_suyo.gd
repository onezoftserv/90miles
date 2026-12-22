extends GutTest
## cada-hilo-con-lo-suyo: the thread that makes the next island ahead reads and fills its own copy of
## the catalog, never the game's, and makes the same island the main thread would. 1 player, offline:
## what IslandTravel prepares, with no peer.

const SEED: int = 7

var _game_catalog: ContentCatalog


func before_each() -> void:
	_game_catalog = GameState.content
	IslandSource.clear_cache()


func after_each() -> void:
	IslandSource.clear_cache()
	GameState.content = _game_catalog


func test_the_thread_leaves_the_games_catalog_alone() -> void:
	var caller := ContentCatalog.new()
	# Stands for the main thread's catalog while the thread works: nothing may reach it.
	var watched := ContentCatalog.new()
	GameState.content = watched
	IslandSource.prepare(&"reef_traps", 3, SEED, caller)
	assert_true(IslandSource.is_preparing(&"reef_traps", 3, SEED, caller), "made on a thread")
	IslandSource.settle()
	assert_eq(watched._cache.keys(), [], "the game's catalog holds nothing it did not hold before")


func test_the_island_is_the_one_the_main_thread_makes() -> void:
	var catalog := ContentCatalog.new()
	var chain := catalog.get_entry(&"chains", &"reef_traps") as ChainData
	IslandSource.prepare(&"reef_traps", 3, SEED, catalog)
	IslandSource.settle()
	var ahead: GeneratedIsland = IslandSource.generated_island(chain, 3, SEED, catalog)
	var ahead_built: IslandLayout = IslandSource.take_built(ahead.layout)
	var here: GeneratedIsland = IslandSource.reef_island(chain, 3, SEED, catalog)
	var here_built: IslandLayout = IslandLayout.build(here.layout)
	assert_false(ahead_built.poi_cells.is_empty(), "the island has standing POIs")
	assert_eq(ahead.island_hash, here.island_hash, "the same hash")
	assert_eq(IslandLayoutWriter.write(ahead.layout), IslandLayoutWriter.write(here.layout), "the same text")
	assert_eq(ahead_built.decor, here_built.decor, "drawn the same")

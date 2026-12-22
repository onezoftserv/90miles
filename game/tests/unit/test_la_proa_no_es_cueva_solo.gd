extends GutTest
## la-proa-no-es-cueva (island-generation "A ship's shade is no cave") with exactly 1 player, offline: the
## freighter's camp is shade over rock, which the tide used to take for the reef's cave, and it dug its
## chamber in the camp or before the bow: three cells of deep water at every high tide, on some islands
## right across the ship's one way out on foot. With the high tide in, a lone player walks dry from the
## catwalk to the raft on every seed; a reef's own cave keeps its chamber.

const WRECK: StringName = &"wreck_freighter"
const REEF: StringName = &"reef_traps"
const HULL: StringName = &"casco_carguero"
## 10: the chamber was the bow's own door; 13: the camp's floor; 38: both cells between the camp and the
## passage, so nobody aft could walk out.
const SEEDS: Array[int] = [10, 13, 38]
const HIGH_TIDE_S: float = 300.0
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const T := DataEnums.Terrain

var session: CoopSession
var chain: ChainData


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	chain = GameState.content.get_entry(&"chains", WRECK) as ChainData
	session = CrossingRig.make_session(self, 1)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# The tide of `island` as the island's scene sets it up, with the high tide in.
func _high_tide(of_chain: ChainData, island: GeneratedIsland, index: int) -> TideKeeper:
	session.terrain = island.built.terrain
	session.climate.time_of_day_s = HIGH_TIDE_S
	var keeper := TideKeeper.furnish(session, island.built, island.layout, index, of_chain)
	assert_false(keeper.low, "the high tide is in")
	return keeper


func test_no_pit_opens_in_the_ship_and_the_way_out_stays_dry() -> void:
	for run_seed: int in SEEDS:
		var island: GeneratedIsland = IslandSource.reef_island(chain, 5, run_seed, GameState.content)
		var built: IslandLayout = island.built
		var was: Array[Vector2i] = TideBand.chamber(built, TideTuning.standard(), TideBand.layout_seed(island.layout, 5))
		assert_gt(was.size(), 0, "seed %d: the camp reads as a cave" % run_seed)
		var keeper := _high_tide(chain, island, 5)
		assert_true(keeper.chamber.is_empty(), "seed %d: and gets no chamber" % run_seed)
		assert_null(keeper.cache, "seed %d: nor its crevice" % run_seed)
		assert_eq(keeper.mark, TideBand.NO_CELL, "seed %d: nor the tide's mark on the rock" % run_seed)
		var origin: Vector2i = chain.hull.origin_from(built.poi_cells[HULL])
		for y: int in chain.hull.size().y:
			for x: int in chain.hull.size().x:
				var cell := origin + Vector2i(x, y)
				assert_eq(keeper.live.terrain_at(cell), built.terrain.terrain_at(cell), "seed %d: the ship's cell %d,%d" % [run_seed, x, y])
		assert_true(_dry_way(keeper.live, origin + chain.hull.cells_of(&"pasarela")[0], built.raft_site), "seed %d: dry from the catwalk to the raft" % run_seed)
		keeper.free()


func test_a_reefs_cave_keeps_its_chamber() -> void:
	var reef := GameState.content.get_entry(&"chains", REEF) as ChainData
	for run_seed: int in range(1, 13):
		var island: GeneratedIsland = IslandSource.reef_island(reef, 4, run_seed, GameState.content)
		var expected: Array[Vector2i] = TideBand.chamber(island.built, TideTuning.standard(), TideBand.layout_seed(island.layout, 4))
		if expected.is_empty():
			continue
		var keeper := _high_tide(reef, island, 4)
		assert_eq(keeper.chamber, expected)
		assert_not_null(keeper.cache)
		assert_eq(keeper.live.terrain_at(expected[0]), T.DEEP, "flooded")
		return
	fail_test("no reef with a cave in twelve seeds")


# Whether somebody dragging a heavy find, which no water takes, gets from `from` to `to`.
func _dry_way(ground: GridTerrain, from: Vector2i, to: Vector2i) -> bool:
	var seen: Dictionary[Vector2i, bool] = {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		if cell == to:
			return true
		for step: Vector2i in STEPS:
			var next := cell + step
			var kind: DataEnums.Terrain = ground.terrain_at(next)
			if seen.has(next) or TerrainQuery.is_water(kind) or TerrainQuery.blocks(kind):
				continue
			seen[next] = true
			queue.append(next)
	return false

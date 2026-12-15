extends GutTest
## los-rumbos (journey "The journey's data"): a journey stop as a pool, and the offers the run seed
## deals at each stop: the same on every call with nothing else read, the main line first for run
## seed 0, by weight, and a line where the journey has no stops. Pure lookups: nothing here knows the
## party size, so with exactly 1 player they are the same.


func after_each() -> void:
	Journey.use(null)


# A three-stop journey: stop 1 the main line alone, stop 2 a pool of `options` offering `offered`.
func _journey(options: Array[StringName], weights: PackedFloat32Array = PackedFloat32Array(), offered: int = 2) -> JourneyData:
	var journey := JourneyData.new()
	journey.total_miles = 30
	journey.islands = [&"chain_a", options[0], &"chain_c"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 10, 20])
	journey.act_starts = PackedInt32Array([1])
	journey.act_names_es = PackedStringArray(["Uno"])
	journey.act_names_en = PackedStringArray(["One"])
	var first := JourneyStopData.new()
	first.options = [&"chain_a"] as Array[StringName]
	first.offered = 1
	var fork := JourneyStopData.new()
	fork.options = options
	fork.weights = weights
	fork.offered = offered
	var last := JourneyStopData.new()
	last.options = [&"chain_c"] as Array[StringName]
	journey.stops = [first, fork, last] as Array[JourneyStopData]
	return journey


# el-faro (2026-12-13): the shipped journey forks at island 3 (the reef or the mangrove), island 4
# (la-piedra: two of the reef, the lighthouse key and the rocky key) and island 5 (el-ciclon and
# el-carguero: two of the reef, the storm key and the shipwreck reef); every other stop is its main
# line alone.
func test_the_shipped_journey_forks_at_islands_3_4_and_5() -> void:
	assert_eq(Journey.data().stops.size(), Journey.island_count(), "one stop per island")
	# Re-pinned 2026-12-15 (el-reparto): the rocky key may come at island 3 and the mangrove at
	# island 4 (each pool lists its guest last), and a shared chain is offered at one stop a run.
	var forks: Dictionary[int, Array] = {
		3: [&"reef_traps", &"mangrove_maze", &"rock_colony"] as Array[StringName],
		4: [&"reef_traps", &"lighthouse_caridad", &"rock_colony", &"mangrove_maze"] as Array[StringName],
		5: [&"reef_traps", &"storm_family", &"wreck_freighter"] as Array[StringName],
	}
	# el-carguero: island 5's pool is now exact, so no pool is read by what it holds alone.
	var open_pools: Dictionary[int, Array] = {}
	for index: int in range(1, Journey.island_count() + 1):
		if forks.has(index) or open_pools.has(index):
			continue
		for run_seed: int in [0, 1, 7, 90]:
			assert_eq(Journey.offers(index, run_seed), [Journey.island_id(index)] as Array[StringName], "island %d, seed %d" % [index, run_seed])
			assert_false(Journey.is_fork(index, run_seed))
		assert_eq(Journey.pool(index), [Journey.island_id(index)] as Array[StringName])
	for index: int in forks:
		assert_eq(Journey.pool(index), forks[index])
		assert_eq(Journey.offers(index, 0), forks[index].slice(0, 2), "island %d, seed 0: the main line first" % index)
		for run_seed: int in [1, 7, 90]:
			assert_true(Journey.is_fork(index, run_seed), "island %d is a fork, seed %d" % [index, run_seed])
			assert_eq(Journey.offers(index, run_seed).size(), 2)
	assert_true(Journey.holds(3, &"reef_traps"))
	assert_true(Journey.holds(3, &"mangrove_maze"))
	assert_true(Journey.holds(4, &"lighthouse_caridad"))
	assert_true(Journey.holds(4, &"rock_colony"))
	assert_false(Journey.holds(3, &"lighthouse_caridad"))
	assert_true(Journey.holds(3, &"rock_colony"), "el-reparto: the rocky key may come at island 3")
	assert_true(Journey.holds(4, &"mangrove_maze"), "el-reparto: the mangrove may come at island 4")
	assert_false(Journey.holds(3, &"coast_cay"))
	for index: int in open_pools:
		for chain_id: StringName in open_pools[index]:
			assert_true(Journey.holds(index, chain_id), "island %d holds %s" % [index, chain_id])
		assert_eq(Journey.pool(index)[0], Journey.island_id(index), "island %d lists the main line first" % index)
		assert_eq(Journey.offers(index, 0)[0], Journey.island_id(index), "island %d, seed 0: the main line first" % index)
		for run_seed: int in [1, 7, 90]:
			assert_true(Journey.is_fork(index, run_seed), "island %d is a fork, seed %d" % [index, run_seed])
			assert_eq(Journey.offers(index, run_seed).size(), 2)
	assert_false(Journey.holds(4, &"storm_family"), "the storm key is island 5's only")
	assert_false(Journey.holds(6, &"storm_family"))
	assert_false(Journey.holds(5, &"rock_colony"))
	assert_false(Journey.holds(4, &"wreck_freighter"), "the shipwreck reef is island 5's only")
	assert_false(Journey.holds(6, &"wreck_freighter"))
	assert_eq(Journey.offers(7, 1), [] as Array[StringName], "past the journey there is nothing")


func test_a_pool_lists_the_main_line_first() -> void:
	Journey.use(_journey([&"chain_b", &"chain_c", &"chain_b"] as Array[StringName]))
	assert_eq(Journey.pool(2), [&"chain_b", &"chain_c"] as Array[StringName], "the main line first, each once")
	assert_true(Journey.holds(2, &"chain_c"))
	assert_false(Journey.holds(2, &"chain_a"))
	assert_false(Journey.holds(2, &""))
	assert_eq(Journey.offers(1, 5), [&"chain_a"] as Array[StringName], "a stop of one option is no fork")


func test_seed_zero_is_the_island_as_drawn() -> void:
	Journey.use(_journey([&"chain_b", &"chain_c", &"chain_d"] as Array[StringName]))
	assert_eq(Journey.offers(2, 0), [&"chain_b", &"chain_c"] as Array[StringName])
	assert_true(Journey.is_fork(2, 0))


func test_the_deal_is_the_same_on_every_call() -> void:
	Journey.use(_journey([&"chain_b", &"chain_c", &"chain_d"] as Array[StringName]))
	var seen: Dictionary[String, bool] = {}
	for run_seed: int in range(1, 41):
		var dealt: Array[StringName] = Journey.offers(2, run_seed)
		assert_eq(dealt.size(), 2, "seed %d is offered two islands" % run_seed)
		assert_ne(dealt[0], dealt[1], "two different islands")
		assert_eq(Journey.offers(2, run_seed), dealt, "seed %d deals the same again" % run_seed)
		seen[",".join(PackedStringArray(dealt))] = true
	assert_gt(seen.size(), 3, "seeds deal different pairs and orders")


func test_a_choice_never_changes_the_deal() -> void:
	# The deal reads the seed and the index only: an earlier stop's island is not an input.
	var journey := _journey([&"chain_b", &"chain_c"] as Array[StringName])
	Journey.use(journey)
	var before: Array[StringName] = Journey.offers(2, 11)
	journey.islands[0] = &"chain_x"
	assert_eq(Journey.offers(2, 11), before)


func test_weights_deal_more_often_and_zero_never() -> void:
	Journey.use(_journey([&"chain_b", &"chain_c", &"chain_d"] as Array[StringName], PackedFloat32Array([1.0, 1.0, 0.0]), 1))
	var counts: Dictionary[StringName, int] = {}
	for run_seed: int in range(1, 201):
		var dealt: Array[StringName] = Journey.offers(2, run_seed)
		assert_eq(dealt.size(), 1)
		counts[dealt[0]] = counts.get(dealt[0], 0) + 1
	assert_eq(counts.get(&"chain_d", 0), 0, "a weight of 0 is never dealt")
	assert_gte(counts.get(&"chain_b", 0), 60)
	assert_gte(counts.get(&"chain_c", 0), 60)
	assert_false(Journey.is_fork(2, 3), "a stop that offers one island is no fork")


func test_offered_is_capped_by_the_pool() -> void:
	Journey.use(_journey([&"chain_b", &"chain_c"] as Array[StringName], PackedFloat32Array(), 4))
	var dealt: Array[StringName] = Journey.offers(2, 9)
	assert_eq(dealt.size(), 2)
	assert_true(dealt.has(&"chain_b") and dealt.has(&"chain_c"))


func test_stops_that_do_not_match_the_islands_are_a_line() -> void:
	var journey := _journey([&"chain_b", &"chain_c"] as Array[StringName])
	journey.islands = [&"chain_a", &"chain_b"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 10])
	Journey.use(journey)
	assert_null(Journey.stop(2))
	assert_eq(Journey.offers(2, 9), [&"chain_b"] as Array[StringName], "a journey cut short (ShortJourney) keeps its line")


func test_island_names_come_from_the_content() -> void:
	assert_eq(Journey.island_name(&"sandbar"), "El banco de arena")
	assert_eq(Journey.island_name(&"reef_traps"), "El cayo del arrecife")
	assert_eq(Journey.island_name(&"no_such_island"), "no_such_island")

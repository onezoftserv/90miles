extends GutTest
## el-reparto (journey "The journey's data", "The shipped forks", "The island 3 fork", "The rocky key at
## island 4"): a chain two stops' pools hold is offered at one of them at most in a run. The stops are
## dealt in order and a stop's deal leaves out every chain an earlier stop's deal offered but its own
## main line, so the deal still reads the seed and the index alone. The shipped journey's island 3
## holds the reef, the mangrove and the rocky key; island 4 the reef, the lighthouse, the rocky key and
## the mangrove; seed 0 deals as before; both guests generate at their guest index.

const REEF: StringName = &"reef_traps"
const MANGROVE: StringName = &"mangrove_maze"
const ROCK: StringName = &"rock_colony"
const LIGHTHOUSE: StringName = &"lighthouse_caridad"
const STORM: StringName = &"storm_family"
const SEEDS: int = 2000


func after_each() -> void:
	Journey.use(null)


# A fixture journey of four: stops 2 and 3 both hold `chain_b` beside their main line `chain_a`, each
# with one option of its own, both offering 2.
static func _shared() -> JourneyData:
	var journey := JourneyData.new()
	journey.islands = [&"sandbar", &"chain_a", &"chain_a", &"chain_x"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 10, 20, 30])
	journey.act_starts = PackedInt32Array([1])
	var stops: Array[JourneyStopData] = []
	for options: Array in [[&"sandbar"], [&"chain_a", &"chain_b", &"chain_c"], [&"chain_a", &"chain_b", &"chain_d"], [&"chain_x"]]:
		var at := JourneyStopData.new()
		at.options.assign(options)
		at.offered = 2 if options.size() > 1 else 1
		stops.append(at)
	journey.stops = stops
	return journey


static func _chain(id: StringName) -> ChainData:
	return GameState.content.get_entry(&"chains", id) as ChainData


# --- the rule ------------------------------------------------------------------------------------

func test_a_shared_chain_is_offered_once_a_run() -> void:
	Journey.use(_shared())
	var at_2: int = 0
	var at_3: int = 0
	var main_both: int = 0
	for seed_value: int in range(1, 501):
		var second: Array[StringName] = Journey.offers(2, seed_value)
		var third: Array[StringName] = Journey.offers(3, seed_value)
		assert_eq(second.size(), 2, "seed %d: stop 2 offers two" % seed_value)
		assert_false(second.has(&"chain_b") and third.has(&"chain_b"), "seed %d: chain_b at one stop" % seed_value)
		if second.has(&"chain_b"):
			at_2 += 1
		if third.has(&"chain_b"):
			at_3 += 1
		if second.has(&"chain_a") and third.has(&"chain_a"):
			main_both += 1
	assert_gt(at_2, 0, "offered at stop 2 on some seeds")
	assert_gt(at_3, 0, "and at stop 3 on others")
	assert_gt(main_both, 0, "the main line may come at both")


func test_a_stop_left_short_offers_what_it_has() -> void:
	var journey := _shared()
	# Stop 3 then holds chain_a and chain_b alone: when stop 2 dealt chain_b, it has its main line.
	journey.stops[2].options = [&"chain_a", &"chain_b"] as Array[StringName]
	Journey.use(journey)
	for seed_value: int in range(1, 201):
		var second: Array[StringName] = Journey.offers(2, seed_value)
		var third: Array[StringName] = Journey.offers(3, seed_value)
		if second.has(&"chain_b"):
			assert_eq(third, [&"chain_a"] as Array[StringName], "seed %d: the main line alone, no fork" % seed_value)
			assert_false(Journey.is_fork(3, seed_value))
		else:
			assert_eq(third.size(), 2, "seed %d: both" % seed_value)


func test_seed_0_leaves_out_the_same_chains_from_the_pool_in_order() -> void:
	Journey.use(_shared())
	assert_eq(Journey.offers(2, 0), [&"chain_a", &"chain_b"] as Array[StringName], "the main line, then the pool")
	assert_eq(Journey.offers(3, 0), [&"chain_a", &"chain_d"] as Array[StringName], "chain_b left out")


func test_the_deal_reads_the_seed_and_the_index_alone() -> void:
	for seed_value: int in [1, 7, 42, 1994]:
		var first: Array[StringName] = Journey.offers(4, seed_value)
		# Whatever was asked before (another stop, another seed), the same deal.
		Journey.offers(3, seed_value)
		Journey.offers(5, seed_value + 1)
		assert_eq(Journey.offers(4, seed_value), first, "seed %d deals island 4 the same again" % seed_value)


# --- the shipped forks ---------------------------------------------------------------------------

func test_island_3_holds_the_rocky_key_too_and_seed_0_deals_as_before() -> void:
	var at := Journey.stop(3)
	assert_not_null(at)
	if at == null:
		return
	assert_eq(at.options, [REEF, MANGROVE, ROCK] as Array[StringName], "the guest last")
	assert_almost_eq(at.weight_of(0), 1.0, 0.0001)
	assert_almost_eq(at.weight_of(1), 1.0, 0.0001)
	assert_almost_eq(at.weight_of(2), 0.25, 0.0001, "the rocky key a guest at island 3")
	assert_eq(at.offered, 2)
	assert_eq(Journey.offers(3, 0), [REEF, MANGROVE] as Array[StringName], "seed 0: the reef, then the mangrove")
	assert_eq(Journey.mile_at(3), 20)
	assert_eq(Journey.stage(3), 1)
	assert_eq(Journey.act(3), 1, "the second act (0-based 1) opens there")
	assert_eq(Journey.act_name(Journey.act(3)), "Los cayos")


func test_island_4_holds_the_mangrove_too_and_seed_0_deals_as_before() -> void:
	var at := Journey.stop(4)
	assert_not_null(at)
	if at == null:
		return
	assert_eq(at.options, [REEF, LIGHTHOUSE, ROCK, MANGROVE] as Array[StringName], "the guest last")
	for k: int in 4:
		assert_almost_eq(at.weight_of(k), 1.0, 0.0001)
	assert_eq(at.offered, 2)
	assert_eq(Journey.offers(4, 0), [REEF, LIGHTHOUSE] as Array[StringName], "seed 0: the reef, then the lighthouse")
	assert_eq(Journey.mile_at(4), 35)
	assert_eq(Journey.stage(4), 2)


func test_island_3_is_a_fork_of_two_of_three() -> void:
	var counts: Dictionary[StringName, int] = {}
	for seed_value: int in range(1, SEEDS + 1):
		var dealt: Array[StringName] = Journey.offers(3, seed_value)
		assert_eq(dealt.size(), 2, "seed %d: two" % seed_value)
		assert_ne(dealt[0], dealt[1] if dealt.size() > 1 else &"", "seed %d: different" % seed_value)
		for id: StringName in dealt:
			assert_true([REEF, MANGROVE, ROCK].has(id), "seed %d: %s is the stop's" % [seed_value, id])
			counts[id] = counts.get(id, 0) + 1
	gut.p("island 3 over %d seeds: %s" % [SEEDS, counts])
	assert_gte(counts.get(MANGROVE, 0), 1600, "the mangrove most runs")
	assert_between(counts.get(ROCK, 0), 400, 800, "the rocky key on about three runs in ten")


func test_island_4_deals_two_never_a_chain_island_3_offered() -> void:
	var counts: Dictionary[StringName, int] = {}
	for seed_value: int in range(1, SEEDS + 1):
		var third: Array[StringName] = Journey.offers(3, seed_value)
		var dealt: Array[StringName] = Journey.offers(4, seed_value)
		assert_eq(dealt.size(), 2, "seed %d: two" % seed_value)
		for id: StringName in dealt:
			counts[id] = counts.get(id, 0) + 1
			if id != REEF:
				assert_false(third.has(id), "seed %d: %s was offered at island 3" % [seed_value, id])
	gut.p("island 4 over %d seeds: %s" % [SEEDS, counts])
	assert_between(counts.get(ROCK, 0), 800, 1200, "the rocky key about half the runs")
	assert_between(counts.get(MANGROVE, 0), 100, 400, "the mangrove about one run in ten")
	assert_gte(counts.get(LIGHTHOUSE, 0), 1300, "the lighthouse no less than before (2 of 3)")


func test_every_runs_forks() -> void:
	for seed_value: int in range(1, 301):
		var seen: Dictionary[StringName, int] = {}
		for index: int in range(1, Journey.island_count() + 1):
			var dealt: Array[StringName] = Journey.offers(index, seed_value)
			if index in [1, 2, 6]:
				assert_eq(dealt, [Journey.island_id(index)] as Array[StringName], "seed %d: island %d holds its main line alone" % [seed_value, index])
			else:
				assert_eq(dealt.size(), 2, "seed %d: island %d is a fork" % [seed_value, index])
			for id: StringName in dealt:
				if id != REEF:
					assert_false(seen.has(id), "seed %d: %s offered at islands %d and %d" % [seed_value, id, seen.get(id, 0), index])
				seen[id] = index
	assert_eq(Journey.offers(5, 1).size(), 2, "the storm key's fork keeps its two")
	assert_true(Journey.holds(5, STORM))


# --- at the guest index --------------------------------------------------------------------------

func test_the_rocky_key_generates_as_island_3_and_the_mangrove_as_island_4() -> void:
	for pair: Array in [[ROCK, 3], [MANGROVE, 4]]:
		var chain := _chain(pair[0])
		assert_not_null(chain)
		if chain == null:
			continue
		for seed_value: int in range(1, 13):
			var island: GeneratedIsland = IslandSource.reef_island(chain, pair[1], seed_value, GameState.content)
			assert_false(island.fallback, "seed %d: %s as island %d is generated, not the fallback" % [seed_value, pair[0], pair[1]])
			assert_false(island.pois.is_empty(), "seed %d: %s keeps its places" % [seed_value, pair[0]])

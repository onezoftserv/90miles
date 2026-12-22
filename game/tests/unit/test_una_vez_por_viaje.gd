extends GutTest
## una-vez-por-viaje (island-generation "A scene once a run", "Chain variants"): the run deals the
## reef's scenes round the stops that may hold a reef, so none can stand on two of a run's reefs; every
## peer reads the same deal from the run seed; every scene comes to every stop on some run; and the blue
## hole is drawn once a run at most, on the first reef offered that draws it. The reefs of whole runs with
## exactly 1 player are in test_una_vez_por_viaje_solo.gd.

const REEF: StringName = &"reef_traps"
const HOLE: StringName = &"hoyo"
const REEF_STOPS: Array[int] = [3, 4, 5]
const RUNS: int = 40
const SCENES: Array[StringName] = [
	&"antena", &"ciclo_balsa", &"espantapajaros", &"faro_muerto", &"palo_de_los_nombres", &"parada",
	&"rancho_del_mal_tiempo", &"refri", &"valla",
]


func after_each() -> void:
	ChainVariants.unpin_all()


func _hand(run_seed: int, index: int) -> Array[StringName]:
	return ParajeDeck.dealt(REEF, run_seed, index, GameState.content)


func test_the_nine_scenes_are_data() -> void:
	assert_eq(ParajeDeck.cards(REEF, GameState.content), SCENES, "the scenes a run deals to its reefs")
	assert_eq(ParajeDeck.stops(REEF), REEF_STOPS, "the stops that may hold a reef")
	for id: StringName in SCENES:
		var scene := GameState.content.get_entry(ParajeDeck.CATALOG_TYPE, id) as ParajeData
		assert_true(scene.layout_ids.is_empty(), "%s stands on reefs alone" % id)
		assert_false(scene.landmark_id.is_empty(), "%s has a landmark" % id)
		assert_false(scene.name_es.is_empty() or scene.name_en.is_empty(), "%s has a name" % id)
		assert_eq(scene.sign_es.is_empty(), scene.sign_en.is_empty(), "%s: a sign in both languages" % id)


func test_each_run_deals_all_nine_and_none_twice() -> void:
	var came: Dictionary[String, bool] = {}
	for run_seed: int in range(1, RUNS + 1):
		var seen: Dictionary[StringName, int] = {}
		for index: int in REEF_STOPS:
			var hand: Array[StringName] = _hand(run_seed, index)
			assert_eq(hand.size(), 3, "run %d island %d is dealt three" % [run_seed, index])
			assert_eq(_hand(run_seed, index), hand, "the same on every ask")
			for id: StringName in hand:
				seen[id] = seen.get(id, 0) + 1
				came["%s %d" % [id, index]] = true
		assert_eq(seen.size(), SCENES.size(), "run %d deals them all" % run_seed)
		assert_eq(seen.values().max(), 1, "run %d deals none twice" % run_seed)
	assert_eq(came.size(), SCENES.size() * REEF_STOPS.size(), "every scene comes to every stop on some run")


func test_an_island_at_no_reef_stop_may_lay_them_all() -> void:
	assert_eq(_hand(1, 9), SCENES, "a reef painted off the journey")
	assert_eq(ParajeDeck.dealt(&"rock_colony", 1, 4, GameState.content), [] as Array[StringName], "a chain with no scenes deals none")


func test_the_blue_hole_comes_once_a_run() -> void:
	ChainVariants.unpin(REEF)
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	var kept_back: int = 0
	var runs_with: int = 0
	var runs: int = 0
	for run_seed: int in range(1, 201):
		var offered: Array[int] = REEF_STOPS.filter(func(at: int) -> bool: return Journey.offers(at, run_seed).has(REEF))
		var holes: Array[int] = offered.filter(func(at: int) -> bool: return ChainVariants.pick(chain, at, run_seed) != null)
		var draws: Array[int] = offered.filter(func(at: int) -> bool: return ChainVariants._raffle(REEF, chain.variants, chain.variant_weight, at, run_seed) != null)
		assert_lte(holes.size(), 1, "run %d: one blue hole at most" % run_seed)
		if not draws.is_empty():
			assert_eq(holes, [draws[0]] as Array[int], "run %d: the first reef that draws it keeps it" % run_seed)
		kept_back += draws.size() - holes.size()
		if offered.size() > 1:
			runs += 1
			runs_with += holes.size()
	assert_gt(kept_back, 0, "some run would have had two")
	assert_gt(runs_with * 10, runs * 6, "most runs of two reefs have one: %d of %d" % [runs_with, runs])


func test_a_pinned_hole_is_not_held_back() -> void:
	var chain := GameState.content.get_entry(&"chains", REEF) as ChainData
	ChainVariants.pin(REEF, HOLE)
	for index: int in REEF_STOPS:
		assert_eq(ChainVariants.pick(chain, index, 1).id, HOLE, "island %d: a test's pin has the last word" % index)

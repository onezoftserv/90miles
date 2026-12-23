extends GutTest
## otro-viaje-otra-isla (island-generation "An island kept is the island asked for") with exactly 1 player,
## offline: what shape and which parajes a reef gets depend on which other stops of the journey may be a reef, so
## an island made for one journey is never handed to another with the same seed, chain and stop.

const REEF: StringName = &"reef_traps"
const AT: int = 3


func before_each() -> void:
	NetManager.start_solo()
	IslandSource.clear_cache()


func after_each() -> void:
	Journey.use(null)
	IslandSource.clear_cache()
	NetManager.leave()


func _hash(run_seed: int) -> String:
	return IslandSource.resolve(REEF, AT, run_seed)["island_hash"]


func test_solo_a_reef_made_for_another_journey_is_not_handed_out() -> void:
	var other: JourneyData = preload("res://tests/unit/test_la_piedra_solo.gd")._piedra_journey()
	assert_eq(other.islands[AT - 1], REEF, "both journeys may stop at a reef there")
	Journey.use(other)
	var theirs: String = _hash(1)
	Journey.use(null)
	var after_theirs: String = _hash(1)
	IslandSource.clear_cache()
	assert_eq(after_theirs, _hash(1), "the island of this journey, as if the other had never been")
	assert_ne(after_theirs, theirs, "which is another one")
	Journey.use(other)
	assert_eq(_hash(1), theirs, "and theirs is the same as before")

extends GutTest
## fogon-a-bordo: the sea stove's seed skips malformed parts, with exactly 1 player, offline: a flag
## that is not a bool counts as false and the rest of the state is still seeded.

const FOGON: Array[StringName] = [&"raft_fogon"]
const FISH: StringName = &"fish_raw"


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _seeded(state: Dictionary) -> CrossingStove:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [] as Array[RefCounted], FOGON)
	crossing.stove.seed(crossing, state)
	return crossing.stove


func test_a_lit_flag_that_is_not_a_bool_is_cold_and_the_pot_is_still_seeded() -> void:
	var stove := _seeded({"lit": 1, "burn_left_s": 30.0, "mounted": true, "ids": [FISH], "spoiled": true})
	assert_false(stove.lit)
	assert_eq(stove.burn_left_s, 30.0)
	assert_true(stove.mounted)
	assert_eq(stove.ids, [FISH] as Array[StringName])
	assert_true(stove.spoiled)


func test_a_mounted_flag_that_is_not_a_bool_is_no_pot() -> void:
	var stove := _seeded({"lit": true, "burn_left_s": 30.0, "mounted": "yes", "ids": [FISH]})
	assert_true(stove.lit)
	assert_false(stove.mounted)
	assert_true(stove.ids.is_empty())


func test_a_spoiled_flag_that_is_not_a_bool_is_a_good_stew() -> void:
	var stove := _seeded({"lit": true, "burn_left_s": 30.0, "mounted": true, "ids": [FISH], "spoiled": 1.0})
	assert_true(stove.lit)
	assert_true(stove.mounted)
	assert_eq(stove.ids, [FISH] as Array[StringName])
	assert_false(stove.spoiled)

extends GutTest
## de-a-dos (ui-shell "The raft is everyone's"): the places of the party at the raft are dealt as
## it lands, so that whoever stands by the tubes looks for the tubes. Alone, and with everybody on one spot,
## nothing is dealt.

const SIZE: Vector2i = Vector2i(40, 12)
const HOST: int = 1
const MARI: int = 900
const PAPO: int = 40
const ANA: int = 77

var raft: RecipeData = GameState.content.get_entry(&"recipes", &"raft") as RecipeData


# Two bars of sand, four rows each, with four rows of water between.
func _bars() -> GridTerrain:
	var terrain := GridTerrain.new()
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			terrain.set_cell(Vector2i(x, y), DataEnums.Terrain.SHALLOWS if y >= 4 and y < 8 else DataEnums.Terrain.BEACH)
	return terrain


func _deal(starts: Dictionary[int, Vector2i], things: Dictionary[StringName, Array]) -> Array[int]:
	return ErrandDeal.deal(starts, things, raft, _bars(), SIZE)


func test_whoever_lands_by_the_tubes_looks_for_the_tubes() -> void:
	var things: Dictionary[StringName, Array] = {
		&"inner_tube": [Vector2i(12, 9), Vector2i(20, 9)], &"rope": [Vector2i(12, 2), Vector2i(12, 2), Vector2i(14, 2)],
	}
	assert_eq(_deal({HOST: Vector2i(5, 2), MARI: Vector2i(5, 9)}, things), [MARI, HOST] as Array[int])
	assert_eq(_deal({HOST: Vector2i(5, 9), MARI: Vector2i(5, 2)}, things), [HOST, MARI] as Array[int])


func test_the_water_between_counts_for_more_than_the_sand() -> void:
	# The tubes are nearer the host as the pelican flies, but across the water.
	var things: Dictionary[StringName, Array] = {
		&"inner_tube": [Vector2i(5, 8), Vector2i(5, 8)], &"rope": [Vector2i(5, 2), Vector2i(5, 2), Vector2i(5, 2)],
	}
	assert_eq(_deal({HOST: Vector2i(5, 3), MARI: Vector2i(14, 9)}, things), [MARI, HOST] as Array[int])


func test_four_friends_and_the_wood_for_two_of_them() -> void:
	var things: Dictionary[StringName, Array] = {
		&"inner_tube": [Vector2i(35, 2), Vector2i(36, 2)], &"rope": [Vector2i(20, 2), Vector2i(20, 2), Vector2i(21, 2)],
		&"driftwood": [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1)],
	}
	var order := _deal({HOST: Vector2i(3, 3), PAPO: Vector2i(5, 3), ANA: Vector2i(34, 3), MARI: Vector2i(19, 3)}, things)
	assert_eq(order.slice(0, 2), [ANA, MARI] as Array[int], "the tubes, then the rope")
	assert_eq(order.size(), 4)


func test_on_one_spot_or_alone_nothing_is_dealt() -> void:
	var things: Dictionary[StringName, Array] = {&"inner_tube": [Vector2i(12, 9)], &"rope": [Vector2i(2, 2)]}
	assert_eq(_deal({MARI: Vector2i(5, 2), HOST: Vector2i(5, 2)}, things), [HOST, MARI] as Array[int], "by peer id, as ever")
	assert_eq(_deal({HOST: Vector2i(5, 2)}, things), [HOST] as Array[int])

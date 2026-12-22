extends GutTest
## crossing "Leaks": CrossingLeaks as plain values (test_crossing_leaks.gd plays them on a deck, and
## already holds the script's name): where each new leak goes and its east mirror, the board's own
## spots, the cap per vessel, ids, plugging, a vessel sinking or changing rider, and the rows that go
## over the wire, with every malformed list refused and the held one left as it was. A lone rider's
## run has the shared deck (vessel 0) or their one board.

# Above the three the tuning allows, so the spots run out before the cap does.
const ROOMY: int = 9
const BOARD: int = 1
const OTHER_BOARD: int = 7

var leaks: CrossingLeaks
var cap: int


func before_each() -> void:
	leaks = CrossingLeaks.new()
	cap = CrossingTuning.standard().max_leaks


func _spot(id: int) -> Vector2:
	var leak: Dictionary = leaks.get_leak(id)
	return Vector2(leak["x"], leak["y"])


func test_the_shared_deck_fills_its_spots_in_order_on_the_west_half() -> void:
	for expected: Vector2 in CrossingLeaks.DECK_SPOTS:
		assert_lt(expected.x, 0.0, "west half")
		assert_eq(_spot(leaks.open(0, false, ROOMY)), expected)


func test_an_east_hit_mirrors_the_spots() -> void:
	for west: Vector2 in CrossingLeaks.DECK_SPOTS:
		assert_eq(_spot(leaks.open(0, true, ROOMY)), Vector2(-west.x, west.y))


func test_west_and_east_leaks_do_not_take_each_others_spots() -> void:
	var first: Vector2 = CrossingLeaks.DECK_SPOTS[0]
	assert_eq(_spot(leaks.open(0, false, ROOMY)), first)
	assert_eq(_spot(leaks.open(0, true, ROOMY)), Vector2(-first.x, first.y), "the mirror is still free")
	assert_eq(_spot(leaks.open(0, false, ROOMY)), CrossingLeaks.DECK_SPOTS[1])


func test_a_plugged_spot_is_used_again_under_a_new_id() -> void:
	var first: int = leaks.open(0, false, cap)
	var second: int = leaks.open(0, false, cap)
	assert_true(leaks.plug(first))
	var third: int = leaks.open(0, false, cap)
	assert_eq(_spot(third), CrossingLeaks.DECK_SPOTS[0], "the freed spot")
	assert_eq([first, second, third] as Array[int], [1, 2, 3] as Array[int], "ids are never reused")


func test_a_board_has_its_own_spots_and_no_mirror() -> void:
	for expected: Vector2 in CrossingLeaks.BOARD_SPOTS:
		assert_eq(_spot(leaks.open(BOARD, true, ROOMY)), expected, "on a 1x2 board, whichever side was hit")


func test_with_every_spot_taken_a_leak_opens_at_the_middle() -> void:
	for spot: Vector2 in CrossingLeaks.DECK_SPOTS:
		leaks.open(0, false, ROOMY)
	var extra: int = leaks.open(0, false, ROOMY)
	assert_gt(extra, 0)
	assert_eq(_spot(extra), Vector2.ZERO)


func test_the_cap_is_per_vessel() -> void:
	for index: int in cap:
		assert_gt(leaks.open(BOARD, false, cap), 0)
	assert_eq(leaks.open(BOARD, false, cap), 0, "no more on that board")
	assert_eq(leaks.count_on(BOARD), cap)
	assert_gt(leaks.open(OTHER_BOARD, false, cap), 0, "another vessel has its own room")
	assert_eq(leaks.list.size(), cap + 1)


func test_a_refused_leak_spends_no_id() -> void:
	var first: int = leaks.open(0, false, 1)
	assert_eq(leaks.open(0, false, 1), 0)
	leaks.plug(first)
	assert_eq(leaks.open(0, false, 1), first + 1)


func test_plug_closes_that_leak_only() -> void:
	var first: int = leaks.open(0, false, cap)
	var second: int = leaks.open(0, true, cap)
	assert_true(leaks.plug(first))
	assert_eq(leaks.get_leak(first), {})
	assert_eq(leaks.get_leak(second)["id"], second)
	assert_false(leaks.plug(first), "already closed")
	assert_false(leaks.plug(99), "never opened")
	assert_eq(leaks.list.size(), 1)


func test_clear_vessel_takes_that_vessels_leaks_only() -> void:
	leaks.open(BOARD, false, cap)
	var kept: int = leaks.open(OTHER_BOARD, false, cap)
	leaks.open(BOARD, false, cap)
	leaks.clear_vessel(BOARD)
	assert_eq(leaks.count_on(BOARD), 0)
	assert_eq(leaks.list.size(), 1)
	assert_eq(leaks.list[0]["id"], kept)


func test_rename_vessel_moves_a_rejoined_riders_board() -> void:
	var mine: int = leaks.open(BOARD, false, cap)
	var theirs: int = leaks.open(OTHER_BOARD, false, cap)
	leaks.rename_vessel(BOARD, 12)
	assert_eq(leaks.count_on(BOARD), 0)
	assert_eq(leaks.get_leak(mine)["vessel"], 12)
	assert_eq(leaks.get_leak(theirs)["vessel"], OTHER_BOARD)


func test_the_rows_go_over_the_wire_and_come_back_the_same() -> void:
	leaks.open(0, false, cap)
	leaks.open(0, true, cap)
	leaks.open(BOARD, false, cap)
	var rows: Array = leaks.to_array()
	assert_eq(rows.size(), 3)
	var client := CrossingLeaks.new()
	assert_true(client.read(rows, rows.size()), "exactly the room given is enough")
	assert_eq(client.to_array(), rows)
	assert_eq(client.list, leaks.list)
	assert_true(client.read([], rows.size()), "and an empty list closes them all")
	assert_eq(client.list.size(), 0)


func test_whole_numbers_are_taken_for_the_spot() -> void:
	assert_true(leaks.read([[4, 0, -1, 2]], cap))
	assert_eq(_spot(4), Vector2(-1.0, 2.0))


func test_every_malformed_list_is_refused_and_changes_nothing() -> void:
	leaks.open(0, false, cap)
	var held: Array = leaks.to_array()
	var good: Array = [5, 0, 0.5, 0.5]
	var bad: Dictionary = {
		"not a list": "leaks",
		"no data": null,
		"more rows than the room": [good, good, good, good],
		"a row that is not a list": [good, 3],
		"a short row": [good, [1, 0, 0.0]],
		"a long row": [good, [1, 0, 0.0, 0.0, 0.0]],
		"an id that is not a whole number": [good, [1.0, 0, 0.0, 0.0]],
		"a vessel that is not a whole number": [good, [1, "0", 0.0, 0.0]],
		"an x that is not a number": [good, [1, 0, "0", 0.0]],
		"a y that is not a number": [good, [1, 0, 0.0, null]],
		"an x that is not finite": [good, [1, 0, NAN, 0.0]],
		"a y that is not finite": [good, [1, 0, 0.0, INF]],
		"an x off the deck": [good, [1, 0, -2.5, 0.0]],
		"a y off the deck": [good, [1, 0, 0.0, 2.5]],
	}
	for case: String in bad:
		assert_false(leaks.read(bad[case], 3), case)
		assert_eq(leaks.to_array(), held, "%s: unchanged" % case)

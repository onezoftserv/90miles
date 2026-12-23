extends GutTest
## cada-tabla-su-aleta (crossing "Shooing the shark", "A call its reader can obey"), offline: on a board of one's own
## the fin's call asks for no step, which would be into the water, and with 1 player holding from where they stand is
## enough. With 2 to 4 boards a fin is shooed by whoever rides the board it circles, on either side and at either end
## of the row, and nobody else is told to go to it.

const K := CrossingBeat.Kind
const W := CrossingBeat.Side.WEST
const E := CrossingBeat.Side.EAST
const BOARD: StringName = &"tabla"


func _shark_pass(riders: int, side: int, board: int) -> Crossing:
	var crossing := CrossingRig.make(self, BOARD, riders, 60.0, 60.0, [CrossingBeat.create(30.0, K.SHARK_PASS, 0, side)])
	crossing._board_turn = board
	CrossingRig.run(crossing, 25.1)
	assert_true(crossing.fins.has(0), "the fin is there")
	return crossing


func _hud(crossing: Crossing, peer: int) -> CrossingHud:
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud.local_peer = peer
	return hud


func test_solo_reads_what_a_board_allows_and_it_works() -> void:
	for side: int in [W, E]:
		var crossing := _shark_pass(1, side, 0)
		var body := crossing.body_of(1)
		var side_word: String = "derecha" if side == E else "izquierda"
		assert_eq(_hud(crossing, 1).danger_line("es"), "¡Aleta por la %s! No te bajes: mantén pa' espantarla." % side_word)
		body.global_position = crossing.deck_rect_of(1).get_center()
		CrossingRig.hold(crossing, body, 1.1)
		CrossingRig.release(crossing, body)
		assert_true(crossing.shooed.has(0), "held from the middle of the board, it goes")
		assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "and nobody stepped off")
		assert_eq(_hud(crossing, 1).danger_line("es"), "", "nothing left to ask")


# "Don't get off" holds wherever they stand: from the far corners a hold used to paddle instead.
func test_solo_shoos_it_from_the_far_corner_too() -> void:
	for side: int in [W, E]:
		var crossing := _shark_pass(1, side, 0)
		var body := crossing.body_of(1)
		var inside := crossing.deck_rect_of(1).grow(-DeckEdge.INSIDE_PX)
		body.global_position = inside.position if side == E else inside.end
		CrossingRig.hold(crossing, body, 1.1)
		CrossingRig.release(crossing, body)
		assert_true(crossing.shooed.has(0), "side %d" % side)


# A pass takes its turn as its fin comes: whatever hits a board meanwhile, it bites the one that was told.
func test_the_shark_bites_the_board_it_circled() -> void:
	var crossing := CrossingRig.make(self, BOARD, 2, 60.0, 60.0, [CrossingBeat.create(27.0, K.ROCK, 0, W), CrossingBeat.create(30.0, K.SHARK_PASS, 0, W)])
	CrossingRig.run(crossing, 25.1)
	assert_string_contains(_hud(crossing, 1).danger_line("es"), "No te bajes")
	crossing.hit_vessel(20.0)
	assert_eq([crossing.boards[1].value, crossing.boards[2].value], [60.0, 40.0], "the next hit goes to the next board")
	crossing.hit_vessel(crossing.shark_hit_for(crossing.plan.beat_at(1)), true, crossing.circled_by(crossing.plan.beat_at(1)))
	assert_lt(crossing.boards[1].value, 60.0, "the first one's shark is the first one's")
	assert_eq(crossing.boards[2].value, 40.0)
	assert_eq(crossing.rider_state(2), Crossing.Rider.ABOARD, "whoever was told it was not theirs stays dry")


func test_two_passes_close_together_circle_two_boards() -> void:
	var crossing := CrossingRig.make(self, BOARD, 2, 60.0, 60.0, [CrossingBeat.create(27.0, K.SHARK_PASS, 0, W), CrossingBeat.create(30.0, K.SHARK_PASS, 0, E)])
	CrossingRig.run(crossing, 25.1)
	assert_true(crossing.fin_is_at(0, 1))
	assert_true(crossing.fin_is_at(1, 2))
	CrossingRig.run(crossing, 5.1)
	assert_eq([crossing.boards[1].value, crossing.boards[2].value], [40.0, 40.0], "one each")


func test_a_board_that_broke_meanwhile_is_not_paid_for_by_another() -> void:
	var crossing := _shark_pass(2, W, 0)
	crossing.boards[1].hit(60.0)
	CrossingRig.run(crossing, 5.1)
	assert_eq(crossing.boards[2].value, 60.0)
	assert_eq(crossing.rider_state(2), Crossing.Rider.ABOARD)


func test_the_tiger_is_named_there_too() -> void:
	var crossing := _shark_pass(2, W, 0)
	var text := CrossingText.standard()
	assert_eq(CrossingCalls.fin(crossing, 1, false, true, text)[0], "¡La Jefa por la izquierda! No te bajes: mantén pa' espantarla.")
	assert_eq(CrossingCalls.fin(crossing, 1, true, true, text)[1], "La Jefa on the right! Stay on your board and hold to shoo her.")
	assert_eq(CrossingCalls.fin(crossing, 2, true, true, text, false)[0], "¡La Jefa en otra tabla! Desde la tuya no la alcanzas.")


func test_a_raft_and_a_swimmer_read_what_they_did() -> void:
	var raft := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(30.0, K.SHARK_PASS, 0, W)])
	CrossingRig.run(raft, 25.1)
	assert_true(raft.fin_is_at(0, 1))
	assert_eq(_hud(raft, 1).danger_line("es"), "¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!")
	var board := _shark_pass(2, E, 0)
	board.throw_in(2)
	assert_eq(_hud(board, 2).danger_line("es"), "¡Aleta por la derecha! ¡Súbete, rápido!", "off their board, the order is to climb")


func test_each_board_has_its_own_fin() -> void:
	for riders: int in [2, 3, 4]:
		for board: int in riders:
			for side: int in [W, E]:
				var crossing := _shark_pass(riders, side, board)
				var point := crossing._shoo_points[0] as RescuePoint
				var where: String = "%d boards, the %d, side %d" % [riders, board, side]
				for peer: int in crossing.peers():
					var inside := crossing.deck_rect_of(peer).grow(-DeckEdge.INSIDE_PX)
					var near: float = point.global_position.distance_to(point.global_position.clamp(inside.position, inside.end))
					var line: String = _hud(crossing, peer).danger_line("es")
					if peer == crossing.peers()[board]:
						assert_true(crossing.fin_is_at(0, peer), where)
						for corner: Vector2 in [inside.position, inside.end, Vector2(inside.end.x, inside.position.y), Vector2(inside.position.x, inside.end.y)]:
							assert_lte(point.global_position.distance_to(corner), InteractionPicker.REACH_PX, "%s: its own rider reaches it from anywhere aboard" % where)
						assert_string_contains(line, "por la %s! No te bajes" % ("derecha" if side == E else "izquierda"), where)
					else:
						assert_false(crossing.fin_is_at(0, peer), where)
						assert_gt(near, InteractionPicker.REACH_PX, "%s: rider %d cannot, wherever they stand" % [where, peer])
						assert_eq(line, "¡Aleta en otra tabla! Desde la tuya no la alcanzas.", where)


# Before: the point was drawn towards the middle of the sea, out of reach of the board at the end of the row.
func test_whoever_rides_the_last_board_shoos_the_one_between() -> void:
	var crossing := _shark_pass(3, E, 0)
	var body := crossing.body_of(1)
	body.global_position = crossing.deck_rect_of(1).get_center()
	CrossingRig.hold(crossing, body, 1.1)
	CrossingRig.release(crossing, body)
	assert_true(crossing.shooed.has(0))


func test_somebody_elses_fin_is_said_once() -> void:
	var crossing := _shark_pass(2, W, 0)
	assert_ne(_hud(crossing, 2).danger_line("es"), "")
	CrossingRig.run(crossing, CrossingText.standard().line_s + 0.2)
	assert_eq(_hud(crossing, 2).danger_line("es"), "", "it asks nothing of them")
	assert_ne(_hud(crossing, 1).danger_line("es"), "", "whoever it circles still reads it")


# A client may reach the moment of the call before the host's word of where the fin is.
func test_a_board_waits_to_know_whose_it_is() -> void:
	var crossing := _shark_pass(2, W, 0)
	var spot: Vector2 = crossing.fins[0]
	crossing.fins.clear()
	assert_eq(_hud(crossing, 1).danger_line("es"), "")
	crossing.fins[0] = spot
	assert_string_contains(_hud(crossing, 1).danger_line("es"), "No te bajes")

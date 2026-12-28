extends GutTest
## crossing, offline: what a rider alone (and, where the rule needs a friend, two or three on one screen) can count
## on at sea and no test looked at: which pieces a fin, a grab point or a call go by, what a broken vessel leaves,
## what the friend of a full bag gets, and what the crossing says of itself as it ends.

const ROCK := CrossingBeat.Kind.ROCK
const DEBRIS := CrossingBeat.Kind.DEBRIS
const FLOTSAM := CrossingBeat.Kind.FLOTSAM
const SHARK := CrossingBeat.Kind.SHARK_PASS
const TOLDO: StringName = &"raft_toldo"
const T: float = Crossing.TILE_PX

var tuning: CrossingTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	FixtureRoutes.put_in()
	tuning = CrossingTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	FixtureRoutes.take_out()


func _raft(players: int = 1, beats: Array[RefCounted] = [], length_s: float = 90.0, fitted: Array[StringName] = []) -> Crossing:
	return CrossingRig.make(self, &"raft", players, 90.0, length_s, beats, fitted)


func _piece(id: StringName) -> int:
	return tuning.flotsam_items.find(id)


static func _fill(body: PlayerBody) -> void:
	while body.inventory.add(&"driftwood", 1) > 0:
		pass


static func _deck_cell(crossing: Crossing) -> Vector2i:
	return Vector2i((crossing.deck_center() / T).floor())


# --- What a broken vessel leaves -------------------------------------------------------------------

func test_a_broken_raft_has_no_leak_no_tight_rope_and_nobody_tied() -> void:
	var crossing := _raft()
	crossing.hole_vessel(CrossingBeat.create(50.0, DEBRIS))
	crossing.ropes.pulled.fill(1.0)
	crossing.tie(1)
	assert_true(crossing.body_of(1).pinned, "tied down, nobody walks")
	crossing.integrity.hit(500.0)
	assert_true(crossing.leaks.list.is_empty())
	assert_true(crossing._plug_points.is_empty(), "nothing left to plug")
	assert_eq(crossing.ropes.pulled.count(0.0), crossing.ropes.pulled.size())
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	assert_false(crossing.body_of(1).pinned)
	CrossingRig.run(crossing, 0.1)
	assert_false(crossing._lash.enabled, "nor anywhere to tie down")
	for paddle: RescuePoint in crossing._paddles:
		assert_false(paddle.enabled, "nor a paddle")


func test_the_word_that_the_raft_broke_takes_its_leaks_and_ropes_too() -> void:
	var crossing := _raft()
	crossing.hole_vessel(CrossingBeat.create(50.0, DEBRIS))
	crossing.ropes.pulled.fill(1.0)
	crossing._apply_state({1: Crossing.Rider.IN_WATER}, 0.0, 3.0)
	assert_true(crossing.integrity.broken)
	assert_true(crossing.leaks.list.is_empty())
	assert_true(crossing._plug_points.is_empty())
	assert_eq(crossing.ropes.pulled.count(0.0), crossing.ropes.pulled.size())


func test_a_broken_board_has_no_leak() -> void:
	var crossing := CrossingRig.make(self, &"test_board", 2, 0.0, 90.0)
	crossing.leaks.open(1, false, tuning.max_leaks)
	crossing.leaks.open(2, false, tuning.max_leaks)
	crossing._sync_plug_points()
	assert_eq(crossing.bow_spots().size(), 2)
	crossing.boards[1].hit(500.0)
	assert_eq(crossing.leaks.count_on(1), 0)
	assert_eq(crossing.leaks.count_on(2), 1, "the friend's is still open")
	assert_eq(crossing._plug_points.size(), 1)
	assert_eq(crossing.bow_spots(), [crossing.bow_spot(2)] as Array[Vector2], "nor a bow to stand watch at")
	crossing.body_of(1).global_position = crossing.deck_rect_of(1).get_center()
	CrossingRig.run(crossing, 0.1)
	assert_true(crossing.deck_rect_of(1).has_point(crossing.body_of(1).global_position), "a swimmer goes over where it sank")


func test_only_a_raft_leaves_its_tubes() -> void:
	var raft := _raft()
	raft.integrity.hit(500.0)
	assert_true(raft.clinging(1))
	var skiff := CrossingRig.make(self, &"esquife", 1, 40.0, 90.0)
	skiff.integrity.hit(500.0)
	assert_eq(skiff.rider_state(1), Crossing.Rider.IN_WATER)
	assert_false(skiff.clinging(1), "a skiff goes down whole")


func test_the_toldo_shades_the_deck_and_does_so_again_when_the_raft_floats() -> void:
	var crossing := _raft(1, [], 90.0, [TOLDO] as Array[StringName])
	assert_true(crossing.sea.is_shaded(_deck_cell(crossing)))
	crossing.integrity.hit(500.0)
	assert_false(crossing.sea.is_shaded(_deck_cell(crossing)))
	crossing.body_of(1).inventory.add(tuning.refloat_item, tuning.refloat_count)
	assert_true(crossing.refloat_by(1))
	assert_true(crossing.sea.is_shaded(_deck_cell(crossing)))
	assert_false(_raft().sea.is_shaded(Vector2i.ZERO), "and a raft without one has none")


func test_friends_put_in_only_the_wood_that_is_missing() -> void:
	var crossing := _raft(2)
	crossing.integrity.hit(500.0)
	var mine := crossing.body_of(1).inventory
	var theirs := crossing.body_of(2).inventory
	mine.add(tuning.refloat_item, 1)
	theirs.add(tuning.refloat_item, tuning.refloat_count + 1)
	assert_true(crossing.refloat_by(1))
	assert_eq(mine.count_id(tuning.refloat_item), 0)
	assert_eq(theirs.count_id(tuning.refloat_item), 2, "one of theirs, and the rest stays in their bag")


# --- What comes down the sea -----------------------------------------------------------------------

func test_a_fin_circles_the_swimmers_where_there_is_no_vessel() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(30.0, SHARK, 0, 1)]
	var crossing := CrossingRig.make(self, &"binoculars_swim", 2, 0.0, 90.0, beats)
	crossing.body_of(1).global_position = crossing.deck_center() + Vector2(-60.0, 40.0)
	crossing.body_of(2).global_position = crossing.deck_center() + Vector2(-20.0, 20.0)
	assert_eq(crossing.fin_spot(beats[0] as CrossingBeat), crossing.deck_center() + Vector2(-40.0 + T * 1.5, 30.0), "off the east side of the middle of them")


func test_a_piece_is_taken_once_and_a_shark_shooed_once() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(5.0, SHARK, 0, 1), CrossingBeat.create(60.0, FLOTSAM, 9, _piece(&"rope"))]
	var crossing := _raft(1, beats)
	var had: int = crossing.body_of(1).inventory.count_id(&"rope")
	assert_true(crossing.take_flotsam(1, 1))
	assert_false(crossing.take_flotsam(1, 1))
	assert_eq(crossing.body_of(1).inventory.count_id(&"rope"), had + 1)
	CrossingRig.run(crossing, 1.0)
	assert_true(crossing.shoo_shark(0))
	assert_false(crossing.shoo_shark(0), "it is gone already")


func test_a_swimmer_takes_what_they_touch_and_nothing_further_off() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, FLOTSAM, 5, _piece(&"rope"))]
	var crossing := _raft(1, beats)
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 20.0)
	crossing.throw_in(1)
	body.global_position = crossing.beat_center(beats[0] as CrossingBeat) + Vector2(0.0, -T * 1.5)
	crossing.advance(0.0)
	assert_false(crossing.taken.has(0), "a tile and a half away")
	body.global_position = crossing.beat_center(beats[0] as CrossingBeat)
	crossing.advance(0.0)
	assert_eq(crossing.taken.get(0, 0), 1)


func test_the_place_to_grab_a_piece_goes_down_the_sea_with_it() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, FLOTSAM, 3, _piece(&"rope")), CrossingBeat.create(21.0, FLOTSAM, -5, _piece(&"cardumen"))]
	var crossing := _raft(1, beats)
	CrossingRig.run(crossing, 18.0)
	assert_false(crossing.encounter_of(&"cardumen").tuning.hailed)
	for index: int in 2:
		var point: RescuePoint = crossing._grab_points[index]
		var at: Vector2 = crossing.beat_center(beats[index] as CrossingBeat)
		assert_eq(point.target_id, index)
		assert_almost_eq(point.global_position.y, at.y, 0.01)
		assert_almost_eq(absf(point.global_position.x - crossing.deck_center().x), absf(at.x - crossing.deck_center().x) - T * 0.5, 0.01, "half a tile nearer the deck than the piece")
		assert_true(point.enabled)


func test_a_swimmer_in_the_sargassum_is_not_cut() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, DEBRIS, 6, CrossingBeat.SARGASSUM), CrossingBeat.create(30.0, DEBRIS, 6)]
	var crossing := _raft(1, beats)
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 19.0)
	crossing.throw_in(1)
	body.meters.health = 90.0
	body.global_position = crossing.beat_center(beats[0] as CrossingBeat)
	crossing.advance(0.0)
	assert_eq(body.meters.health, 90.0)
	crossing.elapsed_s = 29.0
	body.global_position = crossing.beat_center(beats[1] as CrossingBeat)
	crossing.advance(0.0)
	assert_eq(body.meters.health, 90.0 - tuning.debris_cut_health, "as they are by a plank with nails")


func test_only_rocks_and_debris_are_called_and_only_before_their_time() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(12.0, ROCK, 8), CrossingBeat.create(20.0, FLOTSAM, 8, _piece(&"rope")), CrossingBeat.create(24.0, DEBRIS, 8)]
	var crossing := _raft(1, beats)
	CrossingRig.run(crossing, 12.0 - tuning.hazard_lead_s + 0.2 - tuning.vigia_stand_s)
	crossing.body_of(1).global_position = crossing.bow_spot(1)
	CrossingRig.run(crossing, tuning.vigia_stand_s + 0.1)
	assert_eq(crossing.lookout, 1)
	assert_false(crossing.warned_early(0), "the rock is on the sea already: nobody saw it first")
	CrossingRig.run(crossing, 24.0 - tuning.hazard_lead_s - crossing.elapsed_s - 0.5)
	assert_false(crossing.warned_early(1), "a rope is no news")
	assert_true(crossing.warned_early(2))


func test_the_word_on_the_sargassum_lasts_as_long_as_it_does() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(10.0, DEBRIS, 0), CrossingBeat.create(40.0, DEBRIS, 0, CrossingBeat.SARGASSUM)]
	var crossing := _raft(1, beats)
	crossing.elapsed_s = 10.0
	assert_eq(crossing.sargassum_line("es"), "", "a plank is not weed")
	crossing.elapsed_s = 40.0 - tuning.hazard_lead_s - 0.5
	assert_eq(crossing.sargassum_line("es"), "")
	crossing.elapsed_s = 40.0 - tuning.hazard_lead_s + 0.5
	assert_ne(crossing.sargassum_line("es"), "")
	crossing.elapsed_s = 40.0 + tuning.sargassum_hold_s + 0.5
	assert_eq(crossing.sargassum_line("es"), "")


func test_a_blow_begins_with_its_squall_and_ends() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, CrossingBeat.Kind.SQUALL)]
	var crossing := _raft(1, beats)
	assert_false(crossing.beat_shown(beats[0] as CrossingBeat), "a squall comes down no lane")
	for pair: Array in [[19.0, false], [20.0, true], [20.0 + tuning.squall_blow_s - 0.5, true], [20.0 + tuning.squall_blow_s + 0.5, false]]:
		crossing.elapsed_s = pair[0]
		assert_eq(crossing.in_blow(), pair[1], "at %s s" % pair[0])
	var calm := _raft()
	assert_false(calm.in_blow(), "and never without one")


func test_only_who_needs_help_calls_for_it() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, FLOTSAM, 5, _piece(&"cardumen"))]
	var crossing := _raft(1, beats)
	CrossingRig.run(crossing, 18.0)
	assert_ne(crossing.sight_call("es"), "")
	assert_eq(crossing.sight_call("es", true), "", "a school of fish is in no trouble")


func test_the_tiger_bites_as_the_tiger_only_when_there_is_one() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, SHARK), CrossingBeat.create(40.0, SHARK)]
	var crossing := _raft(1, beats)
	assert_false(crossing.is_boss_pass(-1), "no tiger, no pass of hers")
	crossing.boss_pass = 0
	assert_eq(crossing.shark_hit_for(beats[0] as CrossingBeat), tuning.shark_hit, "nobody said how hard she bites")
	crossing.boss_hit = 77.0
	assert_eq(crossing.shark_hit_for(beats[0] as CrossingBeat), 77.0)
	assert_eq(crossing.shark_hit_for(beats[1] as CrossingBeat), tuning.shark_hit)
	crossing._read_boss(-1)
	assert_eq(crossing.boss_pass, -1, "and the host can say there is none")
	crossing._read_boss(1)
	assert_eq(crossing.boss_pass, 1)


func test_a_sky_that_is_already_turning_is_left_alone() -> void:
	var weather := WeatherManager.sky.weather
	weather.warn_weather(&"neblina")
	assert_not_null(weather.pending)
	var crossing := _raft(1, [CrossingBeat.create(1.0, CrossingBeat.Kind.SQUALL_WARN)] as Array[RefCounted])
	CrossingRig.run(crossing, 1.5)
	assert_eq(weather.pending.id, &"neblina")


# --- What the riders do ----------------------------------------------------------------------------

func test_whoever_falls_by_themself_comes_up_at_the_nearest_side() -> void:
	var crossing := _raft()
	var deck := crossing.deck_rect()
	crossing.body_of(1).global_position = Vector2(deck.end.x - 3.0, deck.get_center().y)
	crossing.throw_in(1)
	crossing.advance(0.0)
	assert_almost_eq(crossing.body_of(1).global_position.x, deck.end.x + Crossing.EDGE_GAP_PX, 0.01)
	crossing.tie(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "and there is nothing to tie down to")


func test_only_heads_in_the_water_make_room() -> void:
	var crossing := _raft(3)
	var deck := crossing.deck_rect()
	crossing.body_of(2).global_position = Vector2(deck.end.x, deck.get_center().y)
	crossing.body_of(1).global_position = deck.get_center()
	crossing.throw_in(1, 1.0)
	assert_eq(crossing.body_of(1).global_position, Vector2(deck.end.x + Crossing.EDGE_GAP_PX, deck.get_center().y), "a friend on the deck is in nobody's way")
	crossing.body_of(3).global_position = deck.get_center()
	crossing.throw_in(3, 1.0)
	assert_gte(crossing.body_of(3).global_position.distance_to(crossing.body_of(1).global_position), Crossing.SWIM_APART_PX)


func test_the_first_back_aboard_stands_in_the_middle() -> void:
	var crossing := _raft(2)
	var deck := crossing.deck_rect()
	crossing.throw_in(1)
	crossing.throw_in(2)
	assert_eq(crossing._clear_spot(), crossing.deck_center())
	crossing.body_of(2).global_position = crossing.deck_center()
	crossing.bring_aboard(1)
	assert_eq(crossing.body_of(1).global_position, crossing.deck_center(), "whoever still swims takes no place on the deck")
	crossing.body_of(2).global_position = Vector2(deck.end.x + 4.0, deck.get_center().y)
	crossing.bring_aboard(2)
	assert_gt(absf(crossing.body_of(2).global_position.x - crossing.deck_center().x), 12.0, "and the next, away from the first")


func test_the_fish_of_the_weed_go_to_who_has_room() -> void:
	var crossing := _raft(3)
	_fill(crossing.body_of(1))
	watch_signals(crossing.body_of(1).inventory)
	crossing.tangle_in(CrossingBeat.create(10.0, DEBRIS, 0, CrossingBeat.SARGASSUM))
	assert_signal_not_emitted(crossing.body_of(1).inventory, "overflowed")
	assert_eq(crossing.body_of(2).inventory.count_id(Crossing.SARGASSUM_FISH), tuning.sargassum_fish)
	assert_eq(crossing.body_of(3).inventory.count_id(Crossing.SARGASSUM_FISH), 0, "one pull, one pair of hands")


func test_what_has_no_room_floats_beside_the_deck() -> void:
	var crossing := _raft()
	assert_true(crossing.lay_afloat(crossing.body_of(1), &"rope", 1, -1, -1.0))
	assert_false(crossing.lay_afloat(crossing.body_of(1), &"rope", 0, -1, -1.0), "nothing is nothing")


func test_a_hand_that_lets_go_paddles_no_more() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	for side: int in [CrossingSteer.WEST, CrossingSteer.EAST]:
		crossing.steer.start(1, side)
		body.global_position = crossing._paddles[0 if side == CrossingSteer.WEST else 1].global_position
		assert_false(crossing.is_at_paddle(1))
		assert_eq(crossing._active_paddlers(), [] as Array[int])
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		assert_true(crossing.is_at_paddle(1), "on either side")
		assert_eq(crossing._active_paddlers(), [1] as Array[int])
		crossing.tie(1)
		assert_false(crossing.is_at_paddle(1), "tied down, nobody reaches it")
		crossing.untie(1)
		body.intent = MoveIntent.new()


func test_whoever_lets_go_before_the_swell_is_not_holding_on() -> void:
	var crossing := _raft(1, [CrossingBeat.create(20.0, CrossingBeat.Kind.SWELL, 0, 1)] as Array[RefCounted])
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 19.0)
	body.global_position = crossing.swell.spot_of(crossing, 1)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	crossing.swell.holders[1] = crossing.elapsed_s
	crossing.advance(0.1)
	assert_true(crossing.swell.holders.has(1))
	body.intent = MoveIntent.new()
	crossing.advance(0.1)
	assert_false(crossing.swell.holders.has(1))


func test_a_line_with_no_raft_under_it_cannot_be_held() -> void:
	var crossing := _raft()
	crossing.troll.state = CrossingTroll.State.BITE
	crossing.troll.setup(crossing)
	crossing.troll.state = CrossingTroll.State.BITE
	assert_not_null(crossing.troll.point)
	crossing._refresh_points()
	assert_true(crossing.troll.point.enabled)
	crossing.troll.state = CrossingTroll.State.NONE
	crossing._refresh_points()
	assert_false(crossing.troll.point.enabled)


func test_who_is_back_aboard_before_the_word_comes() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	assert_false(crossing.has_come_aboard(1), "whoever never left has not come back")
	crossing.throw_in(1)
	assert_false(crossing.has_come_aboard(1), "still on the way over the side")
	CrossingRig.put_beside_deck(crossing, body, 8.0)
	assert_false(crossing.has_come_aboard(1))
	body.global_position = crossing.deck_center()
	assert_true(crossing.has_come_aboard(1))
	crossing.bring_aboard(1)
	assert_false(crossing.has_come_aboard(1), "aboard by the host's word too")
	crossing.throw_in(1)
	body.global_position = crossing.deck_center()
	assert_false(crossing.has_come_aboard(1), "a second fall starts over")
	CrossingRig.put_beside_deck(crossing, body, 8.0)
	assert_false(crossing.has_come_aboard(1))
	crossing.integrity.hit(500.0)
	body.global_position = crossing.deck_center()
	assert_false(crossing.has_come_aboard(1), "and there is no coming back to a raft that sank")


func test_ones_own_steps_stay_on_the_planks_tied_or_not() -> void:
	var crossing := _raft()
	var body := crossing.body_of(1)
	var deck := crossing.deck_rect()
	body.net.role = PlayerNet.Role.PREDICTED
	for tied: bool in [false, true]:
		if tied:
			crossing.tie(1)
		body.global_position = Vector2(deck.end.x + 1.0, deck.get_center().y)
		crossing._keep_step(body, deck.get_center())
		assert_true(deck.has_point(body.global_position))


func test_the_dead_have_no_strength_to_count_and_strangers_no_place() -> void:
	var crossing := _raft()
	crossing.throw_in(1)
	assert_lt(crossing.strength_left_s(1), INF)
	crossing.body_of(1).meters.dead = true
	assert_eq(crossing.strength_left_s(1), INF)
	crossing._apply_state({77: Crossing.Rider.ABOARD}, 90.0, 1.0)
	assert_eq(crossing.rider_state(77), Crossing.Rider.DEAD, "no such rider")


func test_a_crossing_on_its_way_out_carries_nobody() -> void:
	var crossing := _raft()
	var session := crossing.session()
	assert_eq(Crossing.ridden_by(session, 1), crossing)
	assert_null(Crossing.ridden_by(null, 1))
	crossing.queue_free()
	assert_null(Crossing.ridden_by(session, 1))


func test_nobody_swims_out_of_the_picture() -> void:
	var crossing := _raft()
	crossing.throw_in(1)
	crossing.body_of(1).global_position = crossing.sea_rect().position - Vector2(500.0, 500.0)
	crossing.advance(0.0)
	assert_eq(crossing.body_of(1).global_position, crossing.swim_rect().position)
	assert_true(crossing.swim_rect().encloses(crossing.body_of(1).room), "nor do they try")


func test_jobs_that_matter_most_come_first() -> void:
	var crossing := _raft()
	crossing.hole_vessel(CrossingBeat.create(50.0, DEBRIS))
	var plug: RescuePoint = crossing._plug_points.values()[0]
	assert_eq(plug.priority, tuning.plug_priority)
	crossing._sync_plug_points()
	assert_eq(crossing._plug_points.values(), [plug], "one leak, one place to plug it")


# --- What the crossing says of itself --------------------------------------------------------------

func test_another_copy_of_the_crossing_reads_all_of_it() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(5.0, SHARK, 0, 1), CrossingBeat.create(60.0, FLOTSAM, 9, _piece(&"rope"))]
	var crossing := _raft(1, beats)
	crossing.hole_vessel(CrossingBeat.create(50.0, DEBRIS))
	crossing.take_flotsam(1, 1)
	crossing.ropes.pulled[0] = 3.0
	CrossingRig.run(crossing, 0.5)
	crossing.shoo_shark(0)
	crossing.wood_shared = 2
	var copy := _raft(1, [CrossingBeat.create(5.0, SHARK, 0, 1), CrossingBeat.create(60.0, FLOTSAM, 9, _piece(&"rope"))] as Array[RefCounted])
	copy.fins.clear()
	copy._shoo_points.clear()
	copy.apply_play(crossing.play_state())
	assert_eq(copy.taken, crossing.taken)
	assert_gt(copy.ropes.pulled[0], 0.0)
	assert_eq(copy.wood_shared, 2)
	assert_eq(copy.leaks.list.size(), 1)
	assert_eq(copy._plug_points.size(), 1, "with its place to plug it")
	assert_eq(copy.fins, crossing.fins)
	assert_true(copy.shooed.has(0))
	assert_true(copy._shoo_points.has(0))


func test_what_the_crossing_ends_with() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(1.0, FLOTSAM, 9, _piece(&"cardumen"))]
	var crossing := _raft(1, beats, 3.0)
	var body := crossing.body_of(1)
	crossing.take_flotsam(0, 1)
	crossing.tie(1)
	body.meters.energy = 80.0
	CrossingRig.run(crossing, 3.0)
	assert_true(crossing.finished)
	var result: CrossingResult = crossing.result
	assert_eq(result.launched, 90.0)
	assert_false(result.broken)
	assert_eq(result.tubes_left, 0, "a raft that lands whole leaves none")
	assert_eq(result.floats_worn, 0)
	assert_eq(result.helped, [&"cardumen"] as Array[StringName], "and nobody they did not meet")
	assert_almost_eq(body.meters.energy, 80.0, 1.0, "nobody overshot anything")
	assert_false(body.pinned, "on the beach nobody is tied down")


func test_what_a_crossing_that_lost_its_raft_ends_with() -> void:
	var crossing := _raft(1, [], 3.0)
	crossing.integrity.hit(500.0)
	CrossingRig.run(crossing, 3.0)
	assert_true(crossing.result.broken)
	assert_eq(crossing.result.tubes_left, tuning.wreck_floats - 1, "one is under the rider")
	assert_eq(crossing.result.launched, 90.0)


func test_a_ram_teaches_nobody_to_sail_and_ends_the_search() -> void:
	var landed := _raft(1, [], 60.0)
	var sailed: Practica = Practica.of(landed.body_of(1))
	assert_not_null(sailed)
	landed._finish()
	var caught := _raft(1, [], 60.0)
	var body := caught.body_of(1)
	body.spot_meter.spot_time_s = 2.0
	body.spot_meter.value = 1.0
	caught.catch_all()
	assert_true(caught.result.caught)
	assert_eq(body.spot_meter.value, 0.0, "they have them: nobody looks for them any more")
	assert_gt(_learned(landed.body_of(1)), 0)
	assert_eq(_learned(body), 0)


static func _learned(body: PlayerBody) -> int:
	var practica := Practica.of(body)
	return practica.xp(DataEnums.Skill.NAVIGATION) if practica != null else 0

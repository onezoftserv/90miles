extends GutTest
## la-balsa-se-mece (art-pass "The vessel rides the sea", "Blows and what they throw up", "A broken vessel goes
## down in stages", "The sail is cloth", "The sargassum holds the vessel", "The gulls fly each their own way"),
## with exactly 1 player, offline: everything on the planks takes one step from one answer and no body or rect
## moves; any vessel rides; the big swell lifts, tilts and slides the sea; a rock meets the bow when it hits; a
## broken hull goes down in stages; and none of it changes what the crossing counts.

const K := CrossingBeat.Kind
const STEP_S: float = 1.0 / 30.0
const VESSELS: Array[StringName] = [&"raft", &"almendron", &"turtle", &"fishing_boat", &"tabla"]
const FITTED: Array[StringName] = [&"raft_vela", &"raft_toldo", &"raft_defensas"]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	HurtCues.reduce_flashes = false


func _lane(at_s: float, kind: CrossingBeat.Kind, lane: int, extra: int = 0) -> RefCounted:
	return CrossingBeat.create(at_s, kind, lane, extra)


func _make(route: StringName, beats: Array[RefCounted] = [], fitted: Array[StringName] = [], integrity: float = 100.0) -> Crossing:
	var crossing := CrossingRig.make(self, route, 1, integrity, 90.0, beats, fitted)
	crossing.set_physics_process(false)
	_draw(crossing, 0.0)
	return crossing


# One frame of the drawing, in the order the tree runs it.
func _draw(crossing: Crossing, delta: float) -> void:
	CrossingHits.of(crossing).step(delta)
	CrossingRide.of(crossing).step(delta)
	(crossing.get_node("Wreck") as CrossingWreck).step(delta)
	CrossingWeed.of(crossing).step()
	(crossing.get_node("Deck") as CrossingDeck)._follow()
	(crossing.get_node("Boards") as CrossingBoards)._follow()
	if crossing.sail.mast != null:
		crossing.sail.mast._process(delta)


func _run(crossing: Crossing, seconds: float, each: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		crossing.advance(STEP_S)
		_draw(crossing, STEP_S)
		if each.is_valid():
			each.call()


func _wildlife(crossing: Crossing) -> WildlifeView:
	return crossing.get_node("Wildlife") as WildlifeView


# --- the ride ---------------------------------------------------------------------------------

func test_the_ride_is_whole_steps_from_the_clock_and_never_jolts() -> void:
	var tuning := RideTuning.standard()
	for table: Array[Vector2i] in [tuning.calm, tuning.rough, tuning.blow]:
		assert_gt(table.size(), 0)
		for index: int in table.size():
			var turn: Vector2i = table[(index + 1) % table.size()] - table[index]
			assert_lte(absi(turn.x), 2, "it rises and sinks by steps")
			assert_lte(absi(turn.y), 2, "and rolls by steps")
	var most := Vector2i(3, 2)
	assert_eq(RideMotion.step_of(tuning.blow, 0.4, most), RideMotion.step_of(tuning.blow, 7.4, most), "the same clock, the same step")
	assert_eq(RideMotion.step_of(tuning.blow, 0.2, Vector2i.ZERO), Vector2i.ZERO, "held to the vessel's most")
	# A squall's blow comes in the middle of a wave: the count of waves goes on from there.
	var before: float = RideMotion.cycles(19.999, 20.0, 6.0, tuning)
	assert_almost_eq(RideMotion.cycles(20.001, 20.0, 6.0, tuning), before, 0.01)
	assert_gt(RideMotion.cycles(23.0, 20.0, 6.0, tuning) - before, RideMotion.cycles(23.0, -1.0, 6.0, tuning) - before, "faster in the blow")
	assert_eq(RideMotion.column_px(2, -1.0), -2, "the west end up")
	assert_eq(RideMotion.column_px(2, 0.0), 0)
	assert_eq(RideMotion.column_px(2, 1.0), 2, "the east end down")


func test_everything_on_the_planks_goes_with_them_and_no_body_moves() -> void:
	var crossing := _make(&"raft", [CrossingRig.beat(3.0, K.SQUALL)] as Array[RefCounted], FITTED)
	crossing.tie(1)
	var body := crossing.body_of(1)
	body.global_position = crossing.deck_center() + Vector2(20.0, 0.0)
	var stood: Vector2 = body.global_position
	var ride := CrossingRide.of(crossing)
	var deck := crossing.get_node("Deck") as CrossingDeck
	var look := body.get_node("Look") as PlayerLook
	var seen: Dictionary[Vector2, bool] = {}
	var rolled: Dictionary[int, bool] = {}
	_run(crossing, 7.0, func() -> void:
		seen[ride.moved(0)] = true
		rolled[ride.roll(0)] = true
		assert_eq(deck.offset, ride.moved(0), "the hull")
		assert_eq(deck.offset, deck.offset.round(), "in whole pixels")
		assert_eq(look.ride_px, ride.moved_at(stood), "its rider")
		assert_eq(crossing.sail.mast._ridden, ride.moved_at(crossing.sail.mast.global_position), "its mast")
		assert_eq(body.global_position, stood, "who has not moved")
		assert_eq(deck.position, crossing.deck_center(), "nor has the deck"))
	assert_gt(seen.size(), 8, "it rides")
	assert_true(rolled.has(2) and rolled.has(-2), "and rolls both ways in a blow")
	# East of the middle goes down as much as west of it goes up.
	ride._rolls[0] = 2
	ride._moved[0] = Vector2.ZERO
	var rect: Rect2 = crossing.deck_rect()
	assert_eq(ride.moved_at(Vector2(rect.end.x, 0.0)), Vector2(0.0, 2.0))
	assert_eq(ride.moved_at(Vector2(rect.position.x, 0.0)), Vector2(0.0, -2.0))


func test_every_vessel_rides_within_its_own_most_and_a_board_never_rolls() -> void:
	for route: StringName in VESSELS:
		var crossing := _make(route, [CrossingRig.beat(12.0, K.SQUALL)] as Array[RefCounted])
		var ride := CrossingRide.of(crossing)
		var most: Vector2i = RideTuning.standard().most_of(int(crossing.route.vessel))
		var seen: Dictionary[float, bool] = {}
		var rolls: Dictionary[int, bool] = {}
		_run(crossing, 9.0, func() -> void:
			seen[ride.moved(0).y] = true
			rolls[ride.roll(0)] = true)
		assert_gt(seen.size(), 1, "%s rides" % route)
		assert_lte(float(seen.keys().max()), float(most.x), "%s" % route)
		assert_gte(float(seen.keys().min()), -float(most.x), "%s" % route)
		for roll: int in rolls:
			assert_lte(absi(roll), most.y, "%s rolls no more than it may" % route)
		if crossing.is_board_route():
			assert_eq(rolls.keys(), [0], "a board has no width to roll on")
			assert_eq((crossing.get_node("Boards") as CrossingBoards).sprite_for(1).offset, ride.moved(0))


func test_the_big_swell_lifts_the_hull_and_the_sea_slides_where_it_was_shoved() -> void:
	var crossing := _make(&"raft", [CrossingBeat.create(8.0, K.SWELL, 0, CrossingBeat.Side.WEST)] as Array[RefCounted])
	crossing.tie(1)
	var ride := CrossingRide.of(crossing)
	_run(crossing, 7.0)
	var highest: Array[int] = [0]
	var rolled: Array[int] = [0, 0]
	var last: Array[float] = [CrossingRide.drawn_lateral(crossing)]
	var farthest: Array[float] = [0.0]
	_run(crossing, 4.0, func() -> void:
		highest[0] = mini(highest[0], ride.water_px(0))
		rolled[0] = maxi(rolled[0], ride.roll(0))
		rolled[1] = mini(rolled[1], ride.roll(0))
		farthest[0] = maxf(farthest[0], absf(CrossingRide.drawn_lateral(crossing) - last[0]))
		last[0] = CrossingRide.drawn_lateral(crossing))
	assert_lte(highest[0], -6, "up on the swell's back, its water with it")
	assert_true(rolled[0] >= 2 and rolled[1] <= -2, "tilted one way as it comes under and the other as it goes")
	assert_lt(farthest[0], 0.5, "the sea never jumps, though the vessel's place did")
	assert_eq(ride.slip_tiles, 0.0, "and in the end it is where the vessel is")


func test_the_sea_slides_as_the_vessel_is_rowed_and_its_wake_trails_behind_the_turn() -> void:
	var crossing := _make(&"raft")
	assert_eq(CrossingArt.sea_shift_px(crossing), 0.0)
	assert_eq(CrossingArt.wake_lean_px(crossing, 20.0, 14), 0, "straight astern on a straight course")
	var body := crossing.body_of(1)
	body.global_position = Vector2(crossing.deck_rect().end.x - 6.0, crossing.deck_center().y)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 15:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		_draw(crossing, CrossingRig.STEP_S)
	assert_gt(crossing.steer.position, 1.0, "rowed east")
	assert_almost_eq(CrossingArt.sea_shift_px(crossing), roundf(crossing.steer.position * 16.0), 0.01)
	assert_lt(CrossingArt.wake_lean_px(crossing, 20.0, 14), -4, "the wake lies west, where it came from")
	assert_gte(CrossingArt.wake_lean_px(crossing, 20.0, 14), -14, "and no farther than it may")


# --- blows ------------------------------------------------------------------------------------

func test_a_rock_meets_the_bow_when_it_hits_and_goes_round() -> void:
	var rock := _lane(5.0, K.ROCK, 1) as CrossingBeat
	var by := _lane(5.0, K.ROCK, 5) as CrossingBeat
	var crossing := _make(&"raft", [rock, by] as Array[RefCounted])
	var hits := CrossingHits.of(crossing)
	watch_signals(hits)
	var ride := CrossingRide.of(crossing)
	_run(crossing, 4.9)
	assert_signal_not_emitted(hits, "struck")
	var look: Dictionary = CrossingArt.hazard_look(crossing, rock)
	var bottom: float = float(look["at"].y) + (look["texture"] as Texture2D).get_height() + hits.shift_of(crossing, rock).y
	assert_between(bottom - CrossingRide.drawn_rect(crossing, 0).position.y, -4.0, 6.0, "its foot at the bow, not under the planks")
	assert_eq(hits.shift_of(crossing, by), Vector2.ZERO, "one that goes by is drawn where it is")
	var place: Vector2 = crossing.beat_center(rock)
	_run(crossing, 0.2)
	assert_signal_emitted_with_parameters(hits, "struck", [CrossingHits.ROCK, get_signal_parameters(hits, "struck")[1]])
	assert_signal_emit_count(hits, "struck", 1, "once")
	assert_ne(ride.moved(0), Vector2.ZERO, "the hull recoils")
	assert_false(hits.throws.is_empty(), "water and splinters fly")
	assert_eq(crossing.beat_center(rock).x, place.x, "the beat itself goes on as ever")
	_run(crossing, 1.0)
	var beside: Vector2 = crossing.beat_center(rock) + hits.shift_of(crossing, rock)
	assert_gte(beside.x - 16.0, crossing.deck_rect().end.x, "round the side it lay on")
	assert_eq(hits.shift_of(crossing, rock).y, 0.0, "back level with its own place")
	_run(crossing, 2.0)
	assert_true(hits.throws.is_empty(), "all of it has fallen")
	assert_signal_emit_count(hits, "struck", 1)


## la-balsa-de-verdad: the hulls are drawn wider than the rules' deck. What the rules let by is drawn clear of the
## picture, and drifts there and back so slowly that no one sees it.
func test_what_goes_by_never_slides_over_the_picture() -> void:
	for route: StringName in [&"raft", &"fishing_boat", &"almendron"] as Array[StringName]:
		var rock := _lane(6.0, K.ROCK, 3) as CrossingBeat
		var crossing := _make(route, [rock] as Array[RefCounted])
		var hits := CrossingHits.of(crossing)
		var hull: Rect2 = CrossingRide.drawn_rect(crossing, 0)
		var last: Array[float] = [0.0]
		for i: int in roundi(9.0 / STEP_S):
			crossing.advance(STEP_S)
			_draw(crossing, STEP_S)
			var shift: Vector2 = hits.shift_of(crossing, rock)
			assert_eq(shift.y, 0.0)
			if absf(shift.x - last[0]) > 1.5:
				fail_test("%s: it jumps from %s to %s at %s" % [route, last[0], shift.x, crossing.elapsed_s])
				return
			last[0] = shift.x
			var at: Vector2 = crossing.beat_center(rock) + shift
			if absf(crossing.elapsed_s - rock.time_s) < 0.8:
				assert_gte(at.x - 16.0, hull.end.x, "%s: clear of the picture" % route)
		assert_eq(crossing.integrity.value, 100.0, "%s: the rules let it by" % route)
		assert_eq(last[0], 0.0, "%s: and it is back in its place" % route)


## The broken hull is drawn by the deck's own shader, a raft in two halves, and none of it is left once it is under.
func test_a_wreck_is_the_hull_itself_in_the_pieces_it_breaks_into() -> void:
	for row: Array in [[&"raft", 2], [&"tabla", 2], [&"fishing_boat", 1], [&"turtle", 1]]:
		var crossing := _make(row[0])
		_run(crossing, 0.2)
		crossing.hit_vessel(400.0)
		_run(crossing, 0.3)
		var wreck := crossing.get_node("Wreck") as CrossingWreck
		assert_eq(wreck.losses.size(), 1, String(row[0]))
		assert_eq(wreck.losses[0].parts.size(), int(row[1]), "%s breaks into" % row[0])
		for part: Sprite2D in wreck.losses[0].parts:
			assert_true(part.material is ShaderMaterial, "it goes under the water line")
		_run(crossing, 6.0)
		assert_eq(wreck.losses.size(), 0)
		await wait_physics_frames(2)
		assert_eq(wreck.get_child_count(), 0, "%s: gone" % row[0])


func test_each_blow_is_told_by_its_name_and_debris_comes_apart() -> void:
	var debris := _lane(3.0, K.DEBRIS, -1) as CrossingBeat
	var crossing := _make(&"raft", [debris, CrossingRig.beat(5.0, K.SQUALL), CrossingBeat.create(12.0, K.SWELL, 0, CrossingBeat.Side.EAST), _lane(15.0, K.ROCK, 0, 1)] as Array[RefCounted], [], 300.0)
	crossing.tie(1)
	var hits := CrossingHits.of(crossing)
	var told: Array[StringName] = []
	hits.struck.connect(func(kind: StringName, _at: Vector2) -> void: told.append(kind))
	_run(crossing, 3.5)
	assert_true(hits.has_struck(crossing, debris), "its picture comes apart")
	_run(crossing, 13.0)
	assert_eq(told, [CrossingHits.DEBRIS, CrossingHits.SQUALL, CrossingHits.SWELL, CrossingHits.SPOUT] as Array[StringName])
	assert_true(crossing.integrity.intact())
	# What no beat explains: something bit.
	crossing.hit_vessel(10.0)
	_run(crossing, 0.1)
	assert_eq(told.back(), CrossingHits.BITE)


func test_a_leak_bursts_out_of_its_crack_and_an_old_one_is_whole() -> void:
	var growth := LeakGrowth.new()
	growth.meet([{"id": 1}] as Array[Dictionary], 10.0)
	assert_eq(growth.share(1, 10.0), 1.0, "open when this player came")
	growth.meet([{"id": 1}, {"id": 2}] as Array[Dictionary], 12.0)
	assert_almost_eq(growth.share(2, 12.0), 1.0 / 3.0, 0.01)
	assert_almost_eq(growth.share(2, 12.1), 2.0 / 3.0, 0.01)
	assert_eq(growth.share(2, 12.2), 1.0)


func test_whoever_comes_after_a_blow_is_shown_none_of_it() -> void:
	var rock := _lane(5.0, K.ROCK, 0) as CrossingBeat
	var crossing := _make(&"raft", [rock] as Array[RefCounted])
	var hits := CrossingHits.of(crossing)
	watch_signals(hits)
	crossing.elapsed_s = 6.0
	crossing._fired_to_s = 6.0
	crossing.integrity.value = 40.0
	_draw(crossing, STEP_S)
	assert_signal_not_emitted(hits, "struck")
	assert_true(hits.throws.is_empty())
	assert_eq(hits.shift_of(crossing, rock), Vector2.ZERO, "the rock is where it is")


# --- the wreck --------------------------------------------------------------------------------

func test_a_broken_raft_goes_down_in_stages_and_leaves_what_can_float_it() -> void:
	var crossing := _make(&"raft", [], FITTED)
	var wreck := crossing.get_node("Wreck") as CrossingWreck
	watch_signals(wreck)
	_run(crossing, 0.2)
	crossing.hit_vessel(200.0)
	_run(crossing, 0.1)
	assert_signal_emitted(wreck, "broke_up")
	assert_false((crossing.get_node("Deck") as CrossingDeck).visible, "nobody can stand on it")
	assert_eq(wreck.losses.size(), 1, "but it is seen to go")
	assert_signal_not_emitted(wreck, "went_under")
	_run(crossing, 1.8)
	assert_signal_emitted(wreck, "went_under")
	assert_gt(wreck.afloat.size(), 3)
	_run(crossing, 8.0)
	assert_true(crossing.can_refloat())
	assert_eq(wreck.afloat.size(), 3, "what can float it again stays")
	for piece: CrossingWreck.Piece in wreck.afloat:
		assert_has([CrossingWreck.TUBE, CrossingWreck.RAG], piece.frame, "but no wood: that has to be brought")
	var body := crossing.body_of(1)
	body.inventory.add(crossing.tuning.refloat_item, crossing.tuning.refloat_count)
	assert_true(crossing.refloat_by(1))
	_draw(crossing, STEP_S)
	assert_eq(wreck.afloat.size(), 0, "and is in the raft again")
	assert_gt(CrossingRide.of(crossing).moved(0).y, 4.0, "which comes up out of the water")
	_run(crossing, 1.5)
	assert_lt(absf(CrossingRide.of(crossing).moved(0).y), 4.0)


func test_a_hull_sinks_by_whole_steps_and_the_turtle_leaves_nothing() -> void:
	var going := CrossingWreck.Going.new(0.25, 1.3, 9.0, 5.0)
	var last: int = 0
	for index: int in 24:
		var down: int = CrossingWreck.sunk_px(going, index * 0.07, 0.0, 27.0)
		assert_gte(down, last, "never up again")
		last = down
	assert_gte(last, 27, "under at last")
	assert_lt(CrossingWreck.sunk_px(going, 1.0, 1.0, 27.0), CrossingWreck.sunk_px(going, 1.0, 0.0, 27.0), "the break first")
	for route: StringName in [&"turtle", &"almendron"] as Array[StringName]:
		var crossing := _make(route)
		_run(crossing, 0.2)
		crossing.hit_vessel(400.0)
		_run(crossing, 0.2)
		var wreck := crossing.get_node("Wreck") as CrossingWreck
		assert_eq(wreck.losses.size(), 1, "%s goes under" % route)
		assert_eq(wreck.afloat.size(), 0, "%s leaves no planks" % route)

	var boat := _make(&"fishing_boat")
	_run(boat, 0.2)
	boat.hit_vessel(400.0)
	_run(boat, 2.6)
	var planks := boat.get_node("Wreck") as CrossingWreck
	assert_eq(planks.afloat.size(), 2, "a boat's planks come up")
	assert_true(planks.afloat.all(func(piece: CrossingWreck.Piece) -> bool: return piece.down_s > planks._clock_s + 1.0), "and are carried off for a while")
	_run(boat, 5.0)
	assert_eq(planks.afloat.size(), 0, "none stays: it cannot be floated again")


func test_whoever_comes_to_a_wreck_sees_only_what_floats() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	crossing.set_physics_process(false)
	crossing.integrity.value = 0.0
	crossing.integrity.broken = true
	var wreck := crossing.get_node("Wreck") as CrossingWreck
	wreck.step(STEP_S)
	assert_eq(wreck.losses.size(), 0)
	assert_eq(wreck.afloat.size(), 3)


# --- the sail ---------------------------------------------------------------------------------

func test_the_sail_breathes_ripples_and_goes_up_in_steps() -> void:
	var cloth := SailCloth.new()
	var poses: Dictionary[Array, bool] = {}
	for i: int in 60:
		cloth.step(1.0 / 12.0, &"set", SailCloth.Air.LIGHT, 0)
		poses[cloth.pose()] = true
	assert_gt(poses.size(), 1, "it breathes in a light air")
	poses.clear()
	for i: int in 24:
		cloth.step(1.0 / 12.0, &"set", SailCloth.Air.LUFFING, 0)
		poses[cloth.pose()] = true
	assert_gt(poses.size(), 4, "it ripples with no wind to fill it")
	cloth.step(1.0 / 12.0, &"set", SailCloth.Air.STILL, 0)
	assert_eq(cloth.pose()[3], 2, "it hangs narrow in still air")
	cloth.step(0.01, &"furled", SailCloth.Air.LIGHT, 0)
	assert_eq(cloth.pose()[0], &"set", "on its way up")
	assert_gt(int(cloth.pose()[1]), 0)
	for i: int in 4:
		cloth.step(1.0 / 12.0, &"furled", SailCloth.Air.LIGHT, 0)
	assert_eq(cloth.pose()[0], &"furled")
	assert_false(cloth.step(1.0 / 12.0, &"furled", SailCloth.Air.LIGHT, 0), "a furled sail is drawn once")
	cloth.step(0.01, &"set", SailCloth.Air.LIGHT, 0)
	assert_gt(int(cloth.pose()[1]), 0, "and comes down again in steps")
	var late := SailCloth.new()
	late.step(0.1, &"set", SailCloth.Air.LIGHT, 0)
	late.step(0.1, &"ripped", SailCloth.Air.LIGHT, 0)
	assert_eq(late.pose()[0], &"ripped", "whoever comes later finds it torn")
	assert_eq(late.pose()[5], -1, "with nothing flying off it")


func test_the_air_on_the_sail_is_the_crossings() -> void:
	var crossing := _make(&"raft", [CrossingRig.beat(3.0, K.SQUALL_WARN), CrossingRig.beat(6.0, K.SQUALL)] as Array[RefCounted], FITTED)
	assert_eq(SailCloth.air_of(crossing), SailCloth.Air.LIGHT)
	WeatherManager.sky.weather.current = GameState.content.get_entry(&"weather", &"brisa") as WeatherData
	assert_eq(SailCloth.air_of(crossing), SailCloth.Air.FULL, "the trade wind")
	WeatherManager.sky.weather.current = GameState.content.get_entry(&"weather", &"neblina") as WeatherData
	assert_eq(SailCloth.air_of(crossing), SailCloth.Air.STILL, "fog")
	_run(crossing, 3.2)
	assert_eq(SailCloth.air_of(crossing), SailCloth.Air.LUFFING, "a squall is called: furl it")


# --- weed and gulls ---------------------------------------------------------------------------

func test_a_mat_that_catches_the_raft_hangs_on_it_and_one_that_misses_does_not() -> void:
	var crossing := _make(&"raft", [_lane(3.0, K.DEBRIS, 0, 1)] as Array[RefCounted])
	assert_true((crossing.plan.events[0] as CrossingBeat).is_sargassum())
	var weed := CrossingWeed.of(crossing)
	var free_at: Array[float] = []
	weed.loosened.connect(func(_at: Vector2) -> void: free_at.append(crossing.elapsed_s))
	_run(crossing, 2.9)
	assert_false(weed.holds(0))
	_run(crossing, 1.0)
	assert_true(crossing.is_tangled() and weed.holds(0), "as long as it does hold")
	assert_eq(weed.tufts().size(), CrossingWeed.ON_DECK.size())
	_run(crossing, crossing.tuning.sargassum_hold_s - 1.2)
	assert_true(weed.tufts().any(func(tuft: Dictionary) -> bool: return tuft["loose"]), "they let go one by one")
	assert_true(weed.tufts().any(func(tuft: Dictionary) -> bool: return not tuft["loose"]))
	_run(crossing, 0.5)
	assert_false(crossing.is_tangled() or weed.holds(0))
	_run(crossing, 3.0)
	assert_eq(weed.tufts().size(), 0)
	assert_eq(free_at.size(), 1, "it says once that the raft is free")
	assert_almost_eq(free_at[0], 3.0 + crossing.tuning.sargassum_hold_s, 0.4, "as the last tuft comes loose, not once it is out of sight")
	var missed := _make(&"raft", [_lane(3.0, K.DEBRIS, 6, 1)] as Array[RefCounted])
	_run(missed, 4.0)
	assert_eq(CrossingWeed.of(missed).tufts().size(), 0, "a mat in another lane leaves nothing")


func test_the_gulls_fly_each_their_own_way_round_the_same_places() -> void:
	var crossing := _make(&"raft")
	var view := _wildlife(crossing)
	view.set_process(false)
	view.step(STEP_S)
	var homes: Array[Vector2] = []
	for node: Node2D in view.critters:
		homes.append((node as WildlifeCritter).home)
	var apart: int = 0
	var crossed: bool = false
	for i: int in roundi(22.0 / STEP_S):
		view.step(STEP_S)
		var gulls: Array[WildlifeCritter] = []
		for node: Node2D in view.critters:
			gulls.append(node as WildlifeCritter)
		apart += int(gulls[0].glide.frame != gulls[1].glide.frame or gulls[1].glide.frame != gulls[2].glide.frame)
		for gull: WildlifeCritter in gulls:
			assert_lte(absf(gull.glide.offset().x), GullGlide.DRIFT_PX.x)
			assert_lte(absf(gull.glide.offset().y), GullGlide.DRIFT_PX.y)
			crossed = crossed or gull.going_over
		if i == roundi(10.0 / STEP_S):
			for index: int in gulls.size():
				assert_eq(gulls[index].home, homes[index], "it keeps its place")
	assert_gt(apart, 100, "their wings are not one")
	assert_true(crossed, "and now and then one goes over to the other side")


func test_gulls_leave_a_waterspout_and_a_squalls_blow() -> void:
	for beats: Array in [[_lane(6.0, K.ROCK, -4, 1)], [CrossingRig.beat(6.0, K.SQUALL)]]:
		var plan: Array[RefCounted] = []
		plan.assign(beats)
		var crossing := _make(&"raft", plan)
		var view := _wildlife(crossing)
		view.set_process(false)
		var gone: Array[bool] = [false]
		_run(crossing, 8.0, func() -> void:
			view.step(STEP_S)
			gone[0] = gone[0] or view.critters.any(func(node: Node2D) -> bool: return (node as WildlifeCritter).scatters > 0))
		assert_true(gone[0])


# --- drawing only -----------------------------------------------------------------------------

func test_the_crossing_counts_the_same_with_and_without_any_of_it() -> void:
	var counted: Array[Array] = []
	for drawn: bool in [true, false]:
		var beats: Array[RefCounted] = [_lane(3.0, K.ROCK, 1), _lane(5.0, K.DEBRIS, -1), CrossingRig.beat(7.0, K.SQUALL_WARN), CrossingRig.beat(9.0, K.SQUALL), CrossingBeat.create(16.0, K.SWELL, 0, CrossingBeat.Side.WEST), _lane(20.0, K.DEBRIS, 1, 1)]
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats, FITTED)
		crossing.set_physics_process(false)
		if not drawn:
			for looked: String in ["Hits", "Ride", "Wreck", "Weed", "Wake", "Sea", "Deck"]:
				crossing.get_node(looked).free()
		for i: int in roundi(30.0 / STEP_S):
			crossing.advance(STEP_S)
			if drawn:
				_draw(crossing, STEP_S)
		counted.append([crossing.integrity.value, crossing.steer.position, crossing.leaks.to_array(), crossing.rider_state(1), crossing.body_of(1).global_position, crossing.sail.code(), crossing.play_state()])
	assert_eq(counted[0], counted[1])

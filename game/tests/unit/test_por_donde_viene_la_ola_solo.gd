extends GutTest
## por-donde-viene-la-ola (art-pass "What comes over the sea comes from outside the picture", "What is won flies to
## the hands", "The stern line is worked by hand"; crossing "Golpe de mar"), with exactly 1 player, offline: the swell,
## the cutter, the fisherman's boat, a waterspout and a bird that leaves pass the picture's edge, at any zoom,
## and never begin or end inside it; what the sea gives flies once from where it is drawn; the stern line is cast,
## runs out, comes back out after a fight and shows its bars at the feet; and a swell throws its rider to the
## side it runs to, and what they held out of their hands. With company: test_por_donde_viene_la_ola_net.gd.

const K := CrossingBeat.Kind
const S := CrossingTroll.State
const WEST: int = CrossingBeat.Side.WEST
const EAST: int = CrossingBeat.Side.EAST
const STEP_S: float = 0.1
const LINE: StringName = &"fishing_line"

var tuning: TrollTuning


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = TrollTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _at_sea(beats: Array = [], length_s: float = 60.0) -> Crossing:
	var typed: Array[RefCounted] = []
	typed.assign(beats)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, length_s, typed)
	PeopleRig.empty_hands(crossing.body_of(1))
	return crossing


func _child(crossing: Crossing, type: Variant) -> Node:
	for child: Node in crossing.get_children():
		if is_instance_of(child, type):
			return child
	return null


func _flights(crossing: Crossing) -> Array[TakeFly]:
	var found: Array[TakeFly] = []
	for child: Node in crossing.session().get_children():
		if child is TakeFly and not child.is_queued_for_deletion():
			found.append(child as TakeFly)
	return found


# The picture as a window or a zoom that shows `share` of what a plain one does in each direction.
func _see(crossing: Crossing, share: float) -> void:
	crossing.get_viewport().canvas_transform = Transform2D.IDENTITY.scaled(Vector2.ONE / share)


# --- what comes over the sea ------------------------------------------------------------------------

func test_the_picture_is_what_the_window_and_the_zoom_show_and_never_less_than_the_sea() -> void:
	var crossing := _at_sea()
	var sea: Rect2 = crossing.sea_rect()
	var port: Viewport = crossing.get_viewport()
	var was: Transform2D = port.canvas_transform
	for share: float in [1.0, 1.25, 2.0]:
		_see(crossing, share)
		var picture: Rect2 = CrossingArt.picture(crossing)
		assert_almost_eq(picture.size.x, maxf(port.get_visible_rect().size.x * share, sea.size.x), 1.0, "%s of it" % share)
		assert_almost_eq(picture.size.y, maxf(port.get_visible_rect().size.y * share, sea.size.y), 1.0)
		assert_almost_eq(picture.get_center(), sea.get_center(), Vector2.ONE, "round the deck")
	_see(crossing, 0.1)
	assert_eq(CrossingArt.picture(crossing).size, sea.size, "never less than the sea")
	port.canvas_transform = was


func test_a_swell_comes_in_over_the_edge_and_leaves_over_the_other() -> void:
	for side: int in [WEST, EAST]:
		for share: float in [1.0, 1.5]:
			var crossing := _at_sea([CrossingBeat.create(20.0, K.SWELL, 0, side)])
			var was: Transform2D = crossing.get_viewport().canvas_transform
			_see(crossing, share)
			var look := _child(crossing, CrossingSwellLook) as CrossingSwellLook
			var picture: Rect2 = CrossingArt.picture(crossing)
			var way: float = 1.0 if side == WEST else -1.0
			var seen: Array[float] = []
			var last: float = NAN
			crossing.elapsed_s = 20.0 - crossing.swell.tuning.lead_s - 0.5
			while crossing.elapsed_s < 50.0:
				crossing.elapsed_s += STEP_S
				var now: Array[Dictionary] = look.crests()
				if now.is_empty():
					if not seen.is_empty():
						break
					continue
				last = float(now[0]["x"])
				seen.append(last)
			assert_gt(seen.size(), 60, "all the way over")
			var tip: float = CrossingSwellLook.CHEVRON_AHEAD_PX + (CrossingSwellLook.CHEVRONS - 1) * CrossingSwellLook.CHEVRON_APART_PX
			var pace: float = absf(seen[1] - seen[0])
			var enters: float = seen[0] + way * tip
			assert_true(enters <= picture.position.x + pace if way > 0.0 else enters >= picture.end.x - pace, "its first chevron at the edge it comes over")
			var tail: float = last - way * CrossingSwellLook.LIP_PX
			assert_true(tail >= picture.end.x - pace - 1.0 if way > 0.0 else tail <= picture.position.x + pace + 1.0, "its last foam at the other")
			for index: int in range(1, seen.size()):
				assert_almost_eq((seen[index] - seen[index - 1]) * way, pace, 0.1, "one pace all the way")
				if absf((seen[index] - seen[index - 1]) * way - pace) > 0.1:
					break
			crossing.get_viewport().canvas_transform = was


func test_a_swell_is_at_the_hull_on_its_beat() -> void:
	for side: int in [WEST, EAST]:
		var crossing := _at_sea([CrossingBeat.create(20.0, K.SWELL, 0, side)])
		var look := _child(crossing, CrossingSwellLook) as CrossingSwellLook
		crossing.elapsed_s = 20.0
		var deck: Rect2 = crossing.deck_rect()
		assert_almost_eq(float(look.crests()[0]["x"]), deck.position.x if side == WEST else deck.end.x, 1.0)
		assert_true(look.crests()[0]["landed"])


func test_the_cutter_comes_from_outside_and_leaves_to_it_bow_first() -> void:
	for side: int in [WEST, EAST]:
		for how: CrossingCutter.Outcome in [CrossingCutter.Outcome.PASSED, CrossingCutter.Outcome.LOST]:
			var crossing := _at_sea([CrossingBeat.create(20.0, K.CUTTER, 0, side)])
			var look := _child(crossing, CrossingCutterLook) as CrossingCutterLook
			var picture: Rect2 = CrossingArt.picture(crossing)
			var out_px := func(rect: Rect2) -> float: return rect.end.x - picture.position.x if side == WEST else picture.end.x - rect.position.x
			crossing.elapsed_s = 20.0 - crossing.cutter.tuning.lead_s + 0.05
			assert_between(float(out_px.call(look.hull_rect())), -2.0, 4.0, "its bow at the edge as it is called")
			look.step()
			var bow_out: bool = look.mirrored
			crossing.elapsed_s = 24.0
			if how == CrossingCutter.Outcome.LOST:
				crossing.cutter.spotted_at_s = 24.0
				crossing.elapsed_s = 24.0 + crossing.cutter.tuning.chase_s
			var lay: Rect2 = look.hull_rect()
			crossing.cutter.outcome = how
			crossing.cutter.outcome_at_s = crossing.elapsed_s
			assert_almost_eq(look.hull_rect().position, lay.position, Vector2.ONE * 2.0, "it leaves from where it lay")
			look.step()
			assert_ne(look.mirrored, bow_out, "its bow the way it goes")
			var last: Rect2 = lay
			for step: int in 80:
				crossing.elapsed_s += STEP_S
				var rect: Rect2 = look.hull_rect()
				if not rect.has_area():
					break
				assert_lte(float(out_px.call(rect)), float(out_px.call(last)) + 0.1, "never back")
				last = rect
			assert_false(look.hull_rect().has_area(), "it is gone")
			assert_lt(float(out_px.call(last)), 16.0, "and no more than its stern was still in the picture")


func test_a_waterspout_is_drawn_until_its_top_is_out_too() -> void:
	var crossing := _at_sea([CrossingBeat.create(20.0, K.ROCK, 4, 1)])
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	var picture: Rect2 = CrossingArt.picture(crossing)
	var foot: float = 0.0
	crossing.elapsed_s = 19.0
	while crossing.elapsed_s < 50.0 and not hazards.shown_beats().is_empty():
		foot = (hazards.shown_beats()[0][1] as Vector2).y + hazards.global_position.y
		crossing.elapsed_s += STEP_S
	assert_gt(foot, picture.end.y + 80.0, "its foot is far enough below the edge for the whole of it")


func test_a_bird_that_leaves_flies_out_of_any_picture() -> void:
	var crossing := _at_sea()
	var booby := GameState.content.get_entry(&"creatures", &"pajaro_bobo") as CreatureData
	var brain := Ambient.new()
	var bird := crossing.session().spawn_creature(booby, crossing.deck_rect().position)
	bird.set_physics_process(false)
	var world := CreatureWorld.for_crossing(crossing)
	bird.world = world
	var wide := CrossingArt.picture(crossing).grow_individual(80.0, 0.0, 80.0, 0.0)
	for at: Vector2 in [crossing.deck_rect().position, crossing.deck_rect().end]:
		bird.position = at
		assert_false(wide.grow(8.0).has_point(brain._exit_point(bird, world)), "past the edge of a wide phone's")
		assert_lte(at.distance_to(brain._exit_point(bird, world)) / (booby.speed_tiles_s * Crossing.TILE_PX), Ambient.LEAVE_S + 0.1, "and it has the time to get there")


# --- what is won --------------------------------------------------------------------------------------

func test_a_piece_grabbed_from_the_deck_flies_once_from_where_it_is_drawn() -> void:
	var piece: int = CrossingTuning.standard().flotsam_items.find(&"coco")
	var crossing := _at_sea([CrossingBeat.create(20.0, K.FLOTSAM, 3, piece)])
	var body := crossing.body_of(1)
	var deck: Rect2 = crossing.deck_rect()
	body.global_position = Vector2(deck.end.x - 1.0, deck.get_center().y)
	CrossingRig.run(crossing, 19.7)
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	assert_true(_flights(crossing).is_empty())
	CrossingRig.hold(crossing, body, crossing.tuning.grab_hold_s + 0.1)
	CrossingRig.release(crossing, body)
	assert_eq(body.inventory.count_id(&"coco"), 1)
	var flown: Array[TakeFly] = _flights(crossing)
	assert_eq(flown.size(), 1, "one flight, not the press's as well")
	if flown.is_empty():
		return
	var look: Dictionary = hazards.piece_look(crossing.plan.beat_at(0))
	var drawn: Vector2 = hazards.global_position + Vector2(look["at"]) + (look["texture"] as Texture2D).get_size() / 2.0
	assert_lt(flown[0].from.distance_to(drawn), 10.0, "from the sea beside the hull")
	assert_gt(flown[0].from.distance_to(body.global_position + TakeFly.HANDS), 12.0, "not from over the head")


func test_what_a_swimmer_touches_flies_to_them() -> void:
	var piece: int = CrossingTuning.standard().flotsam_items.find(&"coco")
	var crossing := _at_sea([CrossingBeat.create(20.0, K.FLOTSAM, 5, piece)])
	var body := crossing.body_of(1)
	crossing.throw_in(1)
	crossing.elapsed_s = 20.0
	body.global_position = crossing.beat_center(crossing.plan.beat_at(0))
	crossing._touch_flotsam()
	assert_eq(body.inventory.count_id(&"coco"), 1)
	assert_eq(_flights(crossing).size(), 1, "off the sea")
	# And what went over the side: it is taken back by touch too.
	var thing: Dictionary = crossing.overboard.lay(crossing, 1, &"rope", 1)
	body.global_position = crossing.overboard.position_of(crossing, thing)
	crossing.overboard.step(crossing)
	assert_eq(body.inventory.count_id(&"rope"), 1)
	assert_eq(_flights(crossing).size(), 2)
	assert_lt(_flights(crossing)[1].from.distance_to(body.global_position), 16.0, "from where it floated")


func test_the_weed_an_encounter_the_bale_and_a_bottle_fly_too() -> void:
	var table: Array[StringName] = CrossingTuning.standard().flotsam_items
	for id: StringName in [&"naufrago", &"fardo", BottleTuning.PIECE_ID]:
		var crossing := _at_sea([CrossingBeat.create(20.0, K.FLOTSAM, 3, table.find(id))])
		crossing.elapsed_s = 20.0
		assert_true(crossing.take_flotsam(0, 1), String(id))
		var flown: Array[TakeFly] = _flights(crossing)
		assert_eq(flown.size(), 1, "%s: what it gives" % id)
		if not flown.is_empty():
			assert_not_null(flown[0].texture, "with its own picture")
			assert_lt(flown[0].from.distance_to(SeaTakes.piece_at(crossing, crossing.plan.beat_at(0))), 1.0)
	var crossing := _at_sea([CrossingBeat.create(20.0, K.DEBRIS, 0, 1)])
	crossing.elapsed_s = 20.0
	crossing.tangle_in(crossing.plan.beat_at(0))
	assert_eq(crossing.body_of(1).inventory.count_id(Crossing.SARGASSUM_FISH), crossing.tuning.sargassum_fish)
	assert_eq(_flights(crossing).size(), 1, "the fish out of the weed")
	assert_true(CrossingArt.drawn_hull(crossing, crossing.deck_rect()).grow(1.0).has_point(_flights(crossing)[0].from), "at the bow it caught on")


func test_nothing_flies_when_nothing_fits() -> void:
	var crossing := _at_sea([CrossingBeat.create(20.0, K.DEBRIS, 0, 1)])
	var body := crossing.body_of(1)
	while body.inventory.add(&"hardwood", 1) > 0:
		pass
	crossing.elapsed_s = 20.0
	crossing.tangle_in(crossing.plan.beat_at(0))
	if body.inventory.count_id(Crossing.SARGASSUM_FISH) == 0:
		assert_eq(_flights(crossing).size(), 0, "it floats instead")
	else:
		assert_eq(_flights(crossing).size(), 1)


# --- the stern line ---------------------------------------------------------------------------------

func _angler() -> Crossing:
	var crossing := _at_sea([], 90.0)
	var body := crossing.body_of(1)
	body.inventory.add(LINE, 1)
	body.held_slot = ToolVerbs.NO_SLOT
	body.global_position = crossing.troll.point.global_position
	crossing.troll.bites = [10.0] as Array[float]
	return crossing


func test_the_cast_is_seen_in_the_hands_and_the_float_runs_on_from_where_it_fell() -> void:
	var crossing := _angler()
	var body := crossing.body_of(1)
	var point: TrollPoint = crossing.troll.point
	var look := body.get_node(^"Look") as PlayerLook
	look.set_process(false)
	point.set_process(false)
	var fishing: FishingLook = look.hands.fishing
	var frames: Array[int] = []
	var fell: Vector2 = Vector2.INF
	point.step(0.0)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for step: int in 40:
		if crossing.troll.state != S.IN:
			break
		CrossingRig.run(crossing, STEP_S)
		look.step(STEP_S)
		if fishing.kind == FishingLook.Kind.LINE:
			if frames.is_empty() or frames.back() != fishing.body_frame():
				frames.append(fishing.body_frame())
			if fishing.out():
				fell = fishing.water
	CrossingRig.release(crossing, body)
	assert_eq(frames.slice(0, 2), [FishingLook.BACK, FishingLook.CAST] as Array[int], "the arm goes back and out")
	assert_eq(crossing.troll.state, S.OUT)
	assert_true(fell.is_finite(), "the float fell on the water")
	look.step(STEP_S)
	assert_eq(fishing.kind, FishingLook.Kind.NONE, "and it is the stern's from now on")
	point.step(0.0)
	assert_lt((point.global_position + point.float_at()).distance_to(fell), 2.0, "which has it where it fell")
	var last: float = point.float_at().y
	for step: int in 4:
		point.step(TrollPoint.OUT_S / 4.0)
		assert_gt(point.float_at().y, last, "it runs out")
		last = point.float_at().y
	assert_eq(last, TrollPoint.TRAIL_PX, "to where it trails")


func test_a_landed_fish_flies_off_the_hook_and_the_float_runs_back_out() -> void:
	var crossing := _angler()
	var body := crossing.body_of(1)
	var point: TrollPoint = crossing.troll.point
	point.set_process(false)
	CrossingRig.hold(crossing, body, tuning.cast_hold_s + 0.1)
	CrossingRig.release(crossing, body)
	while crossing.troll.state != S.BITE:
		CrossingRig.run(crossing, STEP_S)
		point.step(STEP_S)
	var spent: float = 0.0
	var bars := point.get_node(^"Bars") as Node2D
	while crossing.troll.state in [S.BITE, S.FIGHT] and spent < 40.0:
		body.intent = MoveIntent.new() if crossing.troll.running else MoveIntent.create(Vector2.ZERO, false, false, true)
		CrossingRig.run(crossing, STEP_S)
		if crossing.troll.state == S.FIGHT:
			point.step(STEP_S)
			assert_eq(bars.z_index, TrollPoint.BARS_Z)
			assert_lt((point.global_position + bars.position).distance_to(body.global_position + TrollPoint.BARS_AT), 3.0, "the bars at the feet of who fights")
		spent += STEP_S
	body.intent = MoveIntent.new()
	assert_false(bars.z_as_relative, "over everybody aboard")
	assert_eq(crossing.troll.outcome, CrossingTroll.Outcome.LANDED)
	var flown: Array[TakeFly] = _flights(crossing)
	assert_eq(flown.size(), 1, "the fish is seen")
	if not flown.is_empty():
		assert_lt(flown[0].from.distance_to(point.hook_at()), 2.0, "off the hook")
		assert_gt(flown[0].from.y, crossing.deck_rect().end.y, "out of the water astern")
	point.step(0.0)
	var from_px: float = point.float_at().y
	assert_lt(from_px, TrollPoint.TRAIL_PX - 10.0, "the float is still at the stern")
	point.step(TrollPoint.BACK_OUT_S * 0.5)
	assert_between(point.float_at().y, from_px + 1.0, TrollPoint.TRAIL_PX - 1.0, "half way out")
	point.step(TrollPoint.BACK_OUT_S)
	assert_eq(point.float_at().y, TrollPoint.TRAIL_PX)


func test_a_run_gone_on_with_finds_the_line_as_it_lies() -> void:
	var crossing := _angler()
	crossing.troll.state = S.OUT
	var point: TrollPoint = crossing.troll.point
	point.set_process(false)
	point.step(0.0)
	assert_eq(point.float_at().y, TrollPoint.TRAIL_PX, "no cast that nobody made")


# --- over the side ------------------------------------------------------------------------------------

func test_a_swell_throws_you_to_the_side_it_runs_to_wherever_you_stand() -> void:
	for side: int in [WEST, EAST]:
		for from: float in [0.1, 0.5, 0.9]:
			var crossing := _at_sea([CrossingBeat.create(20.0, K.SWELL, 0, side)])
			var body := crossing.body_of(1)
			var deck: Rect2 = crossing.deck_rect()
			body.global_position = Vector2(lerpf(deck.position.x, deck.end.x, from), deck.position.y + 2.0)
			crossing.elapsed_s = 19.95
			crossing.advance(STEP_S)
			assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
			var x: float = body.global_position.x
			assert_true(x >= deck.end.x if side == WEST else x <= deck.position.x, "side %d, from %s: with the wave" % [side, from])
			assert_almost_eq(body.global_position.y, deck.position.y + 2.0, 4.0, "level with where they stood")


func test_any_other_fall_is_over_the_nearest_edge() -> void:
	var crossing := _at_sea()
	var body := crossing.body_of(1)
	var deck: Rect2 = crossing.deck_rect()
	body.global_position = Vector2(deck.position.x + 2.0, deck.get_center().y)
	crossing.throw_in(1)
	CrossingRig.run(crossing, STEP_S)
	assert_lt(body.global_position.x, deck.position.x)


func test_what_you_held_leaves_your_hands_where_you_are_seen() -> void:
	for side: int in [WEST, EAST]:
		for from: float in [0.1, 0.5, 0.9]:
			var crossing := _at_sea([CrossingBeat.create(20.0, K.SWELL, 0, side)])
			var body := crossing.body_of(1)
			var look := body.get_node(^"Look") as PlayerLook
			var deck: Rect2 = crossing.deck_rect()
			body.inventory.add(&"coco", 1)
			body.held_slot = 0
			body.global_position = Vector2(lerpf(deck.position.x, deck.end.x, from), deck.position.y + 14.0)
			crossing.elapsed_s = 19.95
			look.step(STEP_S)
			var seen: Vector2 = look.global_position
			crossing.advance(STEP_S)
			assert_eq(crossing.overboard.adrift.size(), 1, "it went in with them")
			var point := _child(crossing, AdriftPoint) as AdriftPoint
			var told: String = "side %d, from %s" % [side, from]
			assert_almost_eq(point.drawn_at(), seen + TakeFly.HANDS, Vector2(1.0, 1.0), told + ": out of their hands")
			# And on from there, whichever of the two is drawn first.
			look.step(0.0)
			point.step(0.0)
			assert_almost_eq(point.drawn_at(), look.global_position + TakeFly.HANDS, Vector2(1.0, 1.0), told)
			crossing.elapsed_s += AdriftPoint.FLY_S
			assert_eq(point.drawn_at(), point.floats_at(), told + ": it falls in its lane, as before")

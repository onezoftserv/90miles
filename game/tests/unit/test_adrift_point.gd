extends GutTest
## AdriftPoint (crossing "What the sea takes"): who is offered the fish-out, what the prompt names,
## how it flies out of the hands and how it sinks. test_lo_que_se_lleva_el_mar plays the drop and the fishing.
## 1 player, offline, on hand-written plans.


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


# A raft whose lone rider has just gone in with a rope in hand: it floats astern.
func _adrift() -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"rope", 1)
	body.held_slot = 0
	crossing.throw_in(1)
	crossing.advance(CrossingRig.STEP_S)
	return crossing


func _point(crossing: Crossing) -> AdriftPoint:
	for child: Node in crossing.get_children():
		if child is AdriftPoint and not child.is_queued_for_deletion():
			return child as AdriftPoint
	return null


# The same thing as whoever hears of it `seconds` after it went over makes it.
func _told_of(crossing: Crossing, seconds: float) -> AdriftPoint:
	_point(crossing).queue_free()
	crossing.overboard._points.clear()
	crossing.elapsed_s = float(crossing.overboard.adrift[0]["from_s"]) + seconds
	crossing.overboard.refresh(crossing)
	return _point(crossing)


func test_solo_the_swimmer_is_not_offered_the_hold_and_a_rider_aboard_is() -> void:
	var crossing := _adrift()
	var point := _point(crossing)
	assert_not_null(point)
	var body := crossing.body_of(1)
	assert_false(point.usable_by(body), "a swimmer takes it by touch")
	assert_false(point.usable_by(null))
	crossing._set_state(1, Crossing.Rider.ABOARD)
	assert_true(point.usable_by(body))
	crossing.tie(1)
	assert_false(point.usable_by(body), "tied down reaches for nothing")


func test_solo_the_prompt_is_grab_and_names_the_item() -> void:
	var point := _point(_adrift())
	var rope := GameState.content.get_entry(&"items", &"rope") as ItemData
	assert_eq(point.prompt_id_for(null), &"grab")
	assert_eq(point.prompt_target(null, "es"), rope.get_display_name("es"))
	assert_eq(point.prompt_target(null, "en"), rope.get_display_name("en"))


func test_solo_it_flies_out_of_the_hands_and_falls_in() -> void:
	var crossing := _adrift()
	var point := _point(crossing)
	var entry: Dictionary = crossing.overboard.adrift[0]
	var hands: Vector2 = crossing.body_of(1).global_position + crossing.body_of(1).drawn_off + TakeFly.HANDS
	crossing.elapsed_s = float(entry["from_s"])
	point.step(CrossingRig.STEP_S)
	assert_true(point.in_the_air())
	assert_eq(point.z_index, AdriftPoint.FLY_Z, "over the deck")
	assert_eq(point.drawn_at(), hands.round())
	crossing.elapsed_s = float(entry["from_s"]) + AdriftPoint.FLY_S * 0.5
	assert_lt(point.drawn_at().y, (hands.y + point.floats_at().y) * 0.5, "in an arc")
	assert_true(point._marks == null, "and the water is still")
	crossing.elapsed_s = float(entry["from_s"]) + AdriftPoint.FLY_S
	point.step(CrossingRig.STEP_S)
	assert_false(point.in_the_air())
	assert_eq(point.z_index, AdriftPoint.FLOAT_Z, "under the deck")
	assert_eq(point.drawn_at(), point.floats_at())
	assert_eq(point._marks.rings(), 1, "a ring opens where it fell")


# A client's is made when the host's word comes, and may be drawn before it has had a frame of its own.
func test_one_just_told_of_is_in_the_hands_before_its_first_frame() -> void:
	var crossing := _adrift()
	var point := _told_of(crossing, 0.0)
	assert_true(point.in_the_air())
	assert_eq(point.z_index, AdriftPoint.FLY_Z)
	assert_eq(point.drawn_at(), (crossing.body_of(1).global_position + crossing.body_of(1).drawn_off + TakeFly.HANDS).round())


func test_solo_whoever_comes_later_finds_it_afloat() -> void:
	var crossing := _adrift()
	var point := _told_of(crossing, 1.0)
	assert_eq(point.drawn_at(), point.floats_at())
	point.step(CrossingRig.STEP_S)
	assert_eq(point.drawn_at(), point.floats_at())
	assert_true(point._marks == null, "with no splash of its own")


func test_solo_it_goes_under_only_through_its_last_seconds() -> void:
	var crossing := _adrift()
	var point := _point(crossing)
	var until: float = float(crossing.overboard.adrift[0]["until_s"])
	var last_s: float = crossing.overboard.tuning.sink_s
	crossing.elapsed_s = until - last_s - 0.05
	assert_true(point.shown())
	assert_eq(point.sunk_px(), 0, "whole before its end")
	var before: int = 0
	for share: float in [0.25, 0.5, 0.75] as Array[float]:
		crossing.elapsed_s = until - last_s * (1.0 - share)
		assert_true(point.shown(), "never blinking")
		assert_gt(point.sunk_px(), before)
		before = point.sunk_px()
	crossing.elapsed_s = until
	assert_eq(float(point.sunk_px()), point._waterline().size.y, "nothing of it is left")


func test_solo_once_it_is_gone_nothing_is_offered_or_shown() -> void:
	var crossing := _adrift()
	var point := _point(crossing)
	crossing._set_state(1, Crossing.Rider.ABOARD)
	crossing.overboard.adrift.clear()
	assert_false(point.usable_by(crossing.body_of(1)))
	assert_false(point.shown())
	assert_eq(point.prompt_target(null, "es"), "")

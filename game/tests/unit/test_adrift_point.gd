extends GutTest
## AdriftPoint (crossing "What the sea takes"): who is offered the fish-out, what the prompt names,
## and the blink of its last seconds. test_lo_que_se_lleva_el_mar plays the drop and the fishing.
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


func test_solo_it_blinks_only_through_its_last_seconds() -> void:
	var crossing := _adrift()
	var point := _point(crossing)
	var until: float = float(crossing.overboard.adrift[0]["until_s"])
	crossing.elapsed_s = until - crossing.overboard.tuning.blink_s - 0.05
	assert_true(point.shown(), "steady before its end")
	var seen: Array[bool] = []
	for i: int in 4:
		# The middle of each blink step, counted back from the end.
		crossing.elapsed_s = until - (float(i) + 0.5) * AdriftPoint.BLINK_S
		seen.append(point.shown())
	assert_eq(seen, [true, false, true, false] as Array[bool])


func test_solo_once_it_is_gone_nothing_is_offered_or_shown() -> void:
	var crossing := _adrift()
	var point := _point(crossing)
	crossing._set_state(1, Crossing.Rider.ABOARD)
	crossing.overboard.adrift.clear()
	assert_false(point.usable_by(crossing.body_of(1)))
	assert_false(point.shown())
	assert_eq(point.prompt_target(null, "es"), "")

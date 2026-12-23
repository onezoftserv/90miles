extends GutTest
## pesca-de-arrastre (crossing "Stern line", "Blood in the water"), with exactly 1 player, offline,
## on hand-written plans unless a test says two riders: a rider with a line pays it out at the
## stern; a bite waits for a hand; reeling while the fish rests and easing while it runs lands it;
## reeling through its runs parts the line; a landed fish goes to the rider, wears the line and
## draws a shark through the crossing's own shark pass; and 1 or 2 bites are rolled a crossing.

const K := CrossingBeat.Kind
const S := CrossingTroll.State
const O := CrossingTroll.Outcome
const LINE: StringName = &"fishing_line"

var tuning: TrollTuning


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = TrollTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()


# A raft crossing of `length_s` whose lone rider stands at the stern line with a fishing line and
# an otherwise empty inventory; the bites are the test's own.
func _fishing(length_s: float = 90.0, beats: Array[RefCounted] = [], bites: Array[float] = [10.0]) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, length_s, beats)
	var body := crossing.body_of(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(LINE, 1)
	body.held_slot = ToolVerbs.NO_SLOT
	body.global_position = crossing.troll.point.global_position
	crossing.troll.bites = bites
	return crossing


func _cast(crossing: Crossing) -> void:
	var body := crossing.body_of(1)
	CrossingRig.hold(crossing, body, tuning.cast_hold_s + 0.1)
	CrossingRig.release(crossing, body)


# Reels while the fish rests and eases while it runs, until the fight ends or `limit_s` passes.
func _reel_and_ease(crossing: Crossing, limit_s: float = 30.0) -> void:
	var body := crossing.body_of(1)
	var spent: float = 0.0
	while crossing.troll.state == S.FIGHT and spent < limit_s:
		body.intent = MoveIntent.new() if crossing.troll.running else MoveIntent.create(Vector2.ZERO, false, false, true)
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		spent += CrossingRig.STEP_S
	body.intent = MoveIntent.new()


func test_the_numbers_and_words_live_in_data() -> void:
	assert_eq(tuning.bites, Vector2i(1, 2), "1 or 2 bites a crossing")
	assert_gt(tuning.landed_count, 1, "a fish worth having")
	assert_not_null(GameState.content.get_entry(&"items", tuning.landed_item))
	assert_gte(tuning.blood_delay_s, CrossingTuning.standard().shark_lead_s, "the fin is always warned")
	for pair: PackedStringArray in [tuning.bite, tuning.landed, tuning.landed_over, tuning.snapped, tuning.got_away]:
		assert_eq(pair.size(), 2)
		assert_lte(pair[0].length(), 38, "fits the crossing's 320 px line: " + pair[0])
		assert_lte(pair[1].length(), 38, "fits the crossing's 320 px line: " + pair[1])
	var line := GameState.content.get_entry(&"items", LINE) as ItemData
	assert_true(line.capabilities.has(DataEnums.Capability.LINE_FISH), "the line that exists is the line")
	var text := HudText.load_default()
	for id: StringName in [&"cast_line", &"reel_line"]:
		assert_eq(text.prompt_verbs.get(id, PackedStringArray()).size(), 2, String(id))
		assert_eq(text.prompt_labels.get(id, PackedStringArray()).size(), 2, String(id))


func test_solo_the_line_is_paid_out_only_by_a_rider_who_carries_one() -> void:
	var crossing := _fishing()
	var body := crossing.body_of(1)
	var point: TrollPoint = crossing.troll.point
	assert_eq(crossing.troll.state, S.IN, "a raft leaves with the line aboard")
	assert_true(point.usable_by(body))
	assert_eq(point.prompt_id_for(body), &"cast_line")
	body.inventory.remove_id(LINE, 1)
	assert_false(point.usable_by(body), "no line, no fishing")
	body.inventory.add(LINE, 1)
	_cast(crossing)
	assert_eq(crossing.troll.state, S.OUT)
	assert_false(point.usable_by(body), "a trailing line needs no hand")
	assert_ne(point.float_at(), Vector2.ZERO, "the float trails astern")


func test_solo_a_bite_on_a_line_that_is_aboard_is_missed() -> void:
	var crossing := _fishing()
	CrossingRig.run(crossing, 12.0)
	assert_eq(crossing.troll.state, S.IN)
	assert_true(crossing.troll.bites.is_empty(), "the fish went by")
	assert_eq(crossing.troll.line_for(crossing, "es"), "")


func test_solo_a_bite_waits_for_a_hand_then_the_fish_spits_the_hook() -> void:
	var crossing := _fishing()
	_cast(crossing)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	assert_eq(crossing.troll.state, S.BITE)
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.bite[0])
	assert_eq(crossing.troll.point.prompt_id_for(crossing.body_of(1)), &"reel_line")
	CrossingRig.run(crossing, tuning.bite_window_s + 0.1)
	assert_eq(crossing.troll.state, S.OUT, "the line still trails")
	assert_eq(crossing.troll.outcome, O.GOT_AWAY)
	assert_eq(crossing.troll.line_for(crossing, "es"), tuning.got_away[0])


func test_solo_reel_and_ease_lands_a_fish_worth_having() -> void:
	var crossing := _fishing()
	var body := crossing.body_of(1)
	var uses: int = body.inventory.slots[0].uses_left
	_cast(crossing)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, 0.1)
	assert_eq(crossing.troll.state, S.FIGHT, "the press takes the line")
	_reel_and_ease(crossing)
	assert_eq(crossing.troll.outcome, O.LANDED)
	assert_eq(crossing.troll.state, S.OUT, "the line goes on trailing")
	assert_eq(body.inventory.count_id(tuning.landed_item), tuning.landed_count)
	assert_eq(body.inventory.slots[0].uses_left, uses - tuning.land_wear, "the line wears")
	assert_eq(crossing.troll.line_for(crossing, "es"), tuning.landed[0])


## con-el-oido-puesto: "¡Pa' dentro!" said the contrary of what they saw float away.
func test_solo_a_fish_that_does_not_fit_is_said_to_float_astern() -> void:
	var crossing := _fishing()
	var body := crossing.body_of(1)
	_cast(crossing)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, 0.1)
	var full: int = 0
	while body.inventory.add(&"caldero", 1) == 1:
		full += 1
	assert_gt(full, 0)
	_reel_and_ease(crossing)
	assert_eq(crossing.troll.outcome, O.LANDED)
	assert_eq(body.inventory.count_id(tuning.landed_item), 0)
	assert_eq(crossing.overboard.adrift.size(), 1)
	assert_eq(crossing.troll.line_for(crossing, "es"), tuning.landed_over[0])
	assert_eq(crossing.troll.line_for(crossing, "en"), tuning.landed_over[1])
	crossing.overboard.adrift.clear()
	assert_eq(crossing.troll.line_for(crossing, "es"), tuning.landed[0], "fished out in time, it is aboard")


func test_solo_reeling_through_its_runs_parts_the_line() -> void:
	var crossing := _fishing()
	var body := crossing.body_of(1)
	var uses: int = body.inventory.slots[0].uses_left
	_cast(crossing)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, 12.0)
	CrossingRig.release(crossing, body)
	assert_eq(crossing.troll.outcome, O.SNAPPED)
	assert_eq(crossing.troll.state, S.IN, "the line is aboard again")
	assert_eq(body.inventory.count_id(tuning.landed_item), 0)
	assert_eq(body.inventory.slots[0].uses_left, uses - tuning.snap_wear)
	assert_eq(crossing.troll.sharks_drawn, 0, "no fish, no blood")


# sin-soga-pero-zarpa: "hold it" alone would part the line: with a fish on, the answer to a tap says when to ease.
func test_solo_a_tap_with_a_fish_on_says_to_hold_and_when_to_ease() -> void:
	var crossing := _fishing()
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(crossing.session(), 1, true)
	hud.prompt.set_physics_process(false)
	hud.prompt.target = crossing.troll.point
	hud._say_hold()
	assert_eq(hud.notice.shown_text(), "Mantén [E] apretá.", "paying it out is a plain hold")
	_cast(crossing)
	CrossingRig.run(crossing, 12.0)
	assert_eq(crossing.troll.state, S.BITE)
	hud._say_hold()
	assert_eq(hud.notice.shown_text(), "Mantén [E] y afloja cuando tire.")


func test_solo_a_fish_nobody_reels_gets_away() -> void:
	var crossing := _fishing(120.0)
	var body := crossing.body_of(1)
	_cast(crossing)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, 0.1)
	CrossingRig.release(crossing, body)
	CrossingRig.run(crossing, tuning.fight_max_s + 0.2)
	assert_eq(crossing.troll.outcome, O.GOT_AWAY)
	assert_eq(body.inventory.count_id(tuning.landed_item), 0)


func test_solo_blood_draws_a_shark_where_none_was_coming() -> void:
	var crossing := _fishing()
	var body := crossing.body_of(1)
	_cast(crossing)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, 0.1)
	_reel_and_ease(crossing)
	assert_eq(crossing.troll.outcome, O.LANDED)
	assert_eq(crossing.plan.appended, 1, "the plan holds one pass more")
	var drawn := crossing.plan.beat_at(crossing.plan.events.size() - 1)
	assert_eq(drawn.kind, K.SHARK_PASS)
	assert_almost_eq(drawn.time_s, crossing.troll.outcome_at_s + tuning.blood_delay_s, 0.001)
	CrossingRig.run(crossing, drawn.time_s - crossing.tuning.shark_lead_s - crossing.elapsed_s + 0.1)
	assert_true(crossing.fins.has(crossing.plan.events.size() - 1), "its fin is warned like any other")
	var before: float = crossing.integrity.value
	CrossingRig.run(crossing, crossing.tuning.shark_lead_s + 0.2)
	assert_eq(crossing.integrity.value, before - crossing.tuning.shark_hit, "and it strikes unless shooed")


func test_solo_blood_brings_the_plans_shark_sooner_and_it_can_be_shooed() -> void:
	var crossing := _fishing(90.0, [CrossingRig.beat(70.0, K.SHARK_PASS)])
	var body := crossing.body_of(1)
	_cast(crossing)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, 0.1)
	_reel_and_ease(crossing)
	assert_eq(crossing.troll.outcome, O.LANDED)
	assert_true(crossing.shooed.has(0), "the pass at 70 s is called off")
	assert_eq(crossing.plan.appended, 1)
	var index: int = crossing.plan.events.size() - 1
	var drawn := crossing.plan.beat_at(index)
	assert_lt(drawn.time_s, 70.0, "one comes sooner instead")
	CrossingRig.run(crossing, drawn.time_s - crossing.tuning.shark_lead_s - crossing.elapsed_s + 0.2)
	assert_true(crossing.shoo_shark(index), "shooed like any fin")
	CrossingRig.run(crossing, 80.0 - crossing.elapsed_s)
	assert_eq(crossing.integrity.value, 100.0, "neither pass struck")
	assert_eq(crossing.troll.sharks_drawn, tuning.blood_sharks)
	assert_eq(crossing.troll.draw_shark(crossing), -1, "at most the tuning's count a crossing")


func test_solo_no_shark_is_drawn_while_a_fin_already_circles() -> void:
	var crossing := _fishing(90.0, [CrossingRig.beat(16.0, K.SHARK_PASS)])
	CrossingRig.run(crossing, 12.0)
	assert_true(crossing.fins.has(0))
	assert_eq(crossing.troll.draw_shark(crossing), -1)
	assert_eq(crossing.plan.appended, 0)


func test_late_beats_keep_their_index_on_the_wire() -> void:
	var beats: Array[RefCounted] = [CrossingRig.beat(20.0, K.ROCK), CrossingRig.beat(70.0, K.SHARK_PASS)]
	var plan := CrossingPlan.create(90.0, beats.duplicate())
	var index: int = plan.append_late(CrossingBeat.create(30.0, K.SHARK_PASS, 0, 1))
	assert_eq(index, 2, "after the sorted beats, whatever its time")
	var back := CrossingPlan.from_array(plan.to_array())
	assert_not_null(back)
	assert_eq(back.appended, 1)
	assert_eq(back.beat_at(2).time_s, 30.0, "a joiner's plan keeps the host's order")
	assert_eq(back.beat_at(1).time_s, 70.0)
	var client := CrossingPlan.from_array(CrossingPlan.create(90.0, beats).to_array())
	assert_true(client.read_late(plan.late_array(), 1))
	assert_eq(client.events.size(), 3)
	assert_false(client.read_late(plan.late_array(), 1), "the same list adds nothing twice")
	assert_false(client.read_late([[30.0, int(K.SHARK_PASS), 0, 1], [31.0, int(K.ROCK), 2, 0]], 4), "only shark passes come late")
	assert_false(client.read_late([[30.0, int(K.SHARK_PASS), 0, 1], [31.0, int(K.SHARK_PASS)]], 1), "never more than the host may add")
	assert_eq(client.events.size(), 3)
	assert_null(CrossingPlan.from_array([90.0, [], 3]), "more late beats than beats")


func test_the_line_and_its_shark_travel_in_the_play_state() -> void:
	var crossing := _fishing()
	var body := crossing.body_of(1)
	_cast(crossing)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, 0.1)
	_reel_and_ease(crossing)
	var play: Dictionary = crossing.play_state()
	assert_eq((play["late"] as Array).size(), 1)
	var mirror := CrossingTroll.new()
	mirror.point = crossing.troll.point
	mirror.read(play["troll"], crossing)
	assert_eq(mirror.state, S.OUT)
	assert_eq(mirror.outcome, O.LANDED)
	mirror.read([99, 0.0, 0.0, false, 0, 0, 0.0, 0.0], crossing)
	assert_eq(mirror.state, S.OUT, "malformed data changes nothing")


func test_one_or_two_bites_are_rolled_a_crossing() -> void:
	var counts: Dictionary[int, int] = {}
	for length: int in range(60, 100):
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, float(length), [CrossingRig.beat(float(length) - 4.0, K.ROCK)])
		var bites: Array[float] = crossing.troll.bites
		counts[bites.size()] = counts.get(bites.size(), 0) + 1
		for at: float in bites:
			assert_between(at, tuning.bite_margin_s, float(length) - tuning.bite_margin_s)
		if bites.size() == 2:
			assert_gte(bites[1] - bites[0], tuning.bite_apart_s)
		crossing.queue_free()
	for count: int in counts:
		assert_between(count, 1, 2, "never more than the tuning's range: %s" % [counts])
	assert_true(counts.has(1) and counts.has(2), "both happen: %s" % [counts])


func test_boards_and_swimmers_have_no_stern_line() -> void:
	FixtureRoutes.put_in()
	var boards := CrossingRig.make(self, &"test_board", 1, 0.0, 60.0)
	assert_eq(boards.troll.state, S.NONE)
	assert_null(boards.troll.point)


func test_two_riders_one_reels_while_the_other_paddles() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0)
	var angler := crossing.body_of(1)
	var mate := crossing.body_of(2)
	for slot: InventorySlot in angler.inventory.slots:
		slot.clear()
	angler.inventory.add(LINE, 1)
	crossing.troll.bites = [10.0]
	angler.global_position = crossing.troll.point.global_position
	var deck := crossing.deck_rect()
	mate.global_position = Vector2(deck.position.x + 4.0, deck.get_center().y)
	CrossingRig.hold(crossing, angler, tuning.cast_hold_s + 0.1)
	CrossingRig.release(crossing, angler)
	CrossingRig.run(crossing, 10.1 - crossing.elapsed_s)
	mate.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	angler.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	CrossingRig.run(crossing, 0.3)
	assert_eq(crossing.troll.state, S.FIGHT)
	assert_eq(crossing.troll.reeler, 1)
	assert_lt(crossing.steer.position, 0.0, "the mate paddles west all the while")
	mate.intent = MoveIntent.new()
	angler.intent = MoveIntent.new()

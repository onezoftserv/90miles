extends GutTest
## a-bordo-con-nombre, two riders of one raft, offline, each reading their own row (crossing "Falling in", "The
## lookout's earlier warnings", "Stern line", "What the sea takes has a name", "Overshoot warning line", "Crossing play
## state on every peer"): the friend who falls in, keeps watch, loses a fish or drops something is named, and nobody
## reads as theirs what happened to the other.

const K := CrossingBeat.Kind
const NAME: String = "Yadira"
const FELL: String = "¡Yadira 'tá en el agua! Arrímate y dale la mano."

var text: CrossingText = CrossingText.standard()
var troll_text: TrollTuning = TrollTuning.standard()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	FixtureRoutes.take_out()
	Letra.size = Letra.Size.NORMAL


# A raft with rider 1, whose row is the crossing's own HUD, and rider 2, Yadira, with a row of hers; empty bags.
func _two(beats: Array[RefCounted] = [], route: StringName = &"raft") -> Crossing:
	var crossing := CrossingRig.make(self, route, 2, 100.0, 120.0, beats)
	crossing.session().roster[2] = NAME
	for peer: int in crossing.peers():
		for slot: InventorySlot in crossing.body_of(peer).inventory.slots:
			slot.clear()
	var hers := CrossingHud.new()
	hers.name = "Hers"
	hers.local_peer = 2
	crossing.add_child(hers)
	return crossing


func _says(crossing: Crossing, viewer: int = 1, locale: String = "es") -> String:
	var hud := crossing.get_node(^"Hud" if viewer == 1 else ^"Hers") as CrossingHud
	hud._refresh()
	return hud.current_line(locale)


# What rider 1's row says over the next `seconds`, looked at each step as on a screen, each line once in its order.
func _rows(crossing: Crossing, seconds: float) -> Array[String]:
	var read: Array[String] = []
	for step: int in roundi(seconds / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		var line: String = _says(crossing)
		if read.is_empty() or read.back() != line:
			read.append(line)
	return read


# --- the fall ----------------------------------------------------------------------------------

func test_whoever_held_reads_who_the_swell_swept_and_not_their_own_joke() -> void:
	var crossing := _two([CrossingBeat.create(12.0, K.SWELL, 0, CrossingBeat.Side.WEST)])
	crossing.tie(1)
	CrossingRig.run(crossing, 12.1)
	assert_eq(crossing.rider_state(2), Crossing.Rider.IN_WATER)
	assert_eq(_says(crossing), FELL)
	assert_eq(_says(crossing, 1, "en"), "Yadira is in the water! Get close and pull them in.")
	assert_true(SwellTuning.standard().swept.has(_says(crossing, 2)), "she reads her own")
	CrossingRig.run(crossing, text.line_s + 0.1)
	assert_eq(_says(crossing), "", "said once, and no word of who held on after it")


func test_a_friend_back_aboard_is_in_the_water_no_more() -> void:
	var crossing := _two()
	_says(crossing)
	crossing.throw_in(2)
	assert_string_contains(_says(crossing), NAME)
	crossing.bring_aboard(2)
	assert_eq(_says(crossing), "")


# al-caido-lo-suyo: whoever lies on the deck gives nobody a hand and runs to no line.
func test_whoever_is_down_reads_who_fell_and_no_order() -> void:
	var crossing := _two()
	_says(crossing)
	crossing.body_of(1).meters.downed = true
	crossing.throw_in(2)
	assert_eq(_says(crossing), "¡Yadira 'tá en el agua!")
	assert_eq(_says(crossing, 1, "en"), "Yadira is in the water!")
	crossing.body_of(1).inventory.add(&"fishing_line", 1)
	assert_true(crossing.troll._only_watches(crossing, 1), "a bite is not theirs to answer either")
	crossing.body_of(1).meters.downed = false
	assert_false(crossing.troll._only_watches(crossing, 1))


func test_only_who_is_aboard_the_same_whole_deck_is_told() -> void:
	var both := _two()
	_says(both)
	both.throw_in(2)
	both.throw_in(1)
	assert_eq(_says(both), text.fell_in[0], "in the water too, their own fall")
	var broken := _two()
	_says(broken)
	broken.hit_vessel(200.0)
	assert_false(_says(broken).contains(NAME), "with no deck there is nowhere to pull her to")
	FixtureRoutes.put_in()
	var boards := _two([], &"test_board")
	_says(boards)
	boards.throw_in(2)
	assert_true(boards.vessel_of(2).intact())
	assert_false(_says(boards).contains(NAME), "a board cannot get close to another")


func test_the_fall_waits_for_the_danger_and_is_read_after_it() -> void:
	var fin: Array[RefCounted] = [CrossingBeat.create(30.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)]
	var crossing := _two(fin)
	CrossingRig.run(crossing, 26.0)
	_says(crossing)
	crossing.throw_in(2)
	assert_eq(_rows(crossing, 3.8), [text.fin_west[0]] as Array[String], "the fin, for longer than a line's time")
	crossing.shooed[0] = true
	assert_eq(_says(crossing), FELL, "shooed, and she is still in the water")
	assert_eq(_rows(crossing, text.line_s - 0.2), [FELL] as Array[String], "for a line's time")
	assert_false(_rows(crossing, 0.5).back() == FELL, "and no longer")
	var out := _two(fin)
	CrossingRig.run(out, 26.0)
	_says(out)
	out.throw_in(2)
	assert_eq(_rows(out, 1.0), [text.fin_west[0]] as Array[String])
	out.bring_aboard(2)
	out.shooed[0] = true
	assert_false(_says(out).contains(NAME), "out by then: there is nothing left to say")


# The usual case: the next beat comes some four seconds after the swell, so its call is up as the swell lands.
func test_a_rock_called_as_the_swell_lands_does_not_swallow_the_fall() -> void:
	var crossing := _two([CrossingBeat.create(20.0, K.SWELL, 0, CrossingBeat.Side.WEST), CrossingBeat.create(24.0, K.ROCK, 3)])
	crossing.tie(1)
	CrossingRig.run(crossing, 19.5)
	_says(crossing)
	var read: Array[String] = _rows(crossing, 8.0)
	assert_eq(crossing.rider_state(2), Crossing.Rider.IN_WATER)
	assert_true(read.any(func(line: String) -> bool: return text.rock_go_east.has(line) or text.rock_go_west.has(line)), "the rock: %s" % [read])
	assert_true(read.has(FELL), "and who is in the water: %s" % [read])


func test_a_friend_pulled_out_at_once_leaves_no_joke_behind() -> void:
	var crossing := _two([CrossingBeat.create(12.0, K.SWELL, 0, CrossingBeat.Side.WEST)])
	crossing.tie(1)
	CrossingRig.run(crossing, 12.1)
	assert_eq(_says(crossing), FELL)
	CrossingRig.run(crossing, 1.0)
	crossing.bring_aboard(2)
	assert_eq(_rows(crossing, 2.5), [""] as Array[String], "nor a word of how they held on")


# --- the watch, the stern line, the course ------------------------------------------------------

func test_the_lookout_is_named_to_the_others() -> void:
	var crossing := _two()
	crossing.body_of(2).global_position = crossing.bow_spot(2)
	CrossingRig.run(crossing, 2.2)
	assert_eq(crossing.lookout, 2)
	assert_eq(_says(crossing), "Yadira de vigía en la proa: se ve más lejos.")
	assert_eq(_says(crossing, 1, "en"), "Yadira is on lookout at the bow: everybody sees farther.")
	assert_eq(_says(crossing, 2), "Vigía en la proa: se ve más lejos.")


func test_a_bite_sends_to_the_stern_only_who_can_take_the_line() -> void:
	var crossing := _two()
	crossing.body_of(2).inventory.add(&"fishing_line", 1)
	crossing.troll.bites = [1.0] as Array[float]
	assert_true(crossing.troll.cast(crossing))
	CrossingRig.run(crossing, 1.2)
	assert_eq(_says(crossing, 2), "¡Picó! ¡Al cordel, a popa!")
	assert_eq(_says(crossing), "¡Picó algo en el cordel de popa!")
	assert_eq(_says(crossing, 1, "en"), "Something's biting on the stern line!")


func test_a_lost_fish_is_told_as_whoevers_it_was() -> void:
	var crossing := _two()
	var angler := crossing.body_of(2)
	angler.inventory.add(&"fishing_line", 1)
	angler.global_position = crossing.troll.point.global_position
	crossing.troll.bites = [1.0, 40.0] as Array[float]
	assert_true(crossing.troll.cast(crossing))
	CrossingRig.run(crossing, 1.2)
	angler.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	while crossing.troll.outcome == CrossingTroll.Outcome.NOTHING and crossing.elapsed_s < 30.0:
		CrossingRig.run(crossing, 0.1)
	angler.intent = MoveIntent.new()
	assert_eq(crossing.troll.outcome, CrossingTroll.Outcome.SNAPPED)
	assert_eq(_says(crossing), "¡A Yadira se le partió el nylon!")
	assert_eq(_says(crossing, 1, "en"), "Yadira's line parted!")
	assert_eq(_says(crossing, 2), "¡Se partió el nylon! Afloja si tira.")
	crossing.troll.outcome = CrossingTroll.Outcome.GOT_AWAY
	assert_eq(_says(crossing), "Se le soltó a Yadira.")
	assert_eq(_says(crossing, 1, "en"), "It got away from Yadira.")
	assert_eq(_says(crossing, 2), "Se soltó. Ese no era pa' ti.")
	# The next one nobody answers: it is not Yadira's.
	assert_true(crossing.troll.cast(crossing))
	CrossingRig.run(crossing, 40.1 + troll_text.bite_window_s - crossing.elapsed_s)
	assert_eq(crossing.troll.outcome, CrossingTroll.Outcome.GOT_AWAY)
	assert_eq(_says(crossing), "Se soltó. Ese no era pa' ti.")


func test_only_the_navigator_climbs_back_dripping() -> void:
	var crossing := _two()
	crossing.route = CrossingDrift.with_current(crossing.route, 1.0)
	for id: StringName in [&"compass", &"charts"] as Array[StringName]:
		crossing.body_of(2).inventory.add(id, 1)
	crossing.body_of(2).held_slot = ToolVerbs.NO_SLOT
	assert_true(crossing.drift.is_navigator(crossing.body_of(2)))
	CrossingRig.run(crossing, 0.2)
	crossing.throw_in(2)
	CrossingRig.run(crossing, 0.2)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.STEERED)
	crossing.bring_aboard(2)
	CrossingRig.run(crossing, 0.2)
	assert_true(text.drift_held_again.has(_says(crossing, 2)), _says(crossing, 2))
	assert_true(text.drift_held.has(_says(crossing)), _says(crossing))


# Both swept off with the GPS's reading, which holds the course for whoever is aboard: nobody who fell in is cheered for
# the steering, navigator or not, and whoever is still in the water reads nothing of the course.
func test_with_both_swept_off_nobody_who_fell_in_is_cheered() -> void:
	var crossing := _two()
	crossing.route = CrossingDrift.with_current(crossing.route, 1.0)
	crossing.drift.fixed = true
	CrossingRig.run(crossing, 0.2)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.HELD)
	for peer: int in [1, 2]:
		assert_false(crossing.drift.is_navigator(crossing.body_of(peer)))
		crossing.throw_in(peer)
	CrossingRig.run(crossing, 0.2)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.PUSHED, "nobody is aboard")
	crossing.bring_aboard(1)
	CrossingRig.run(crossing, 0.2)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.HELD)
	assert_true(text.drift_held_again.has(crossing.drift.line_for(crossing, text, "es", 1)), crossing.drift.line_for(crossing, text, "es", 1))
	assert_eq(crossing.drift.line_for(crossing, text, "es", 2), "", "Yadira is in the water")
	crossing.bring_aboard(2)
	CrossingRig.run(crossing, 0.2)
	assert_true(text.drift_held_again.has(crossing.drift.line_for(crossing, text, "es", 2)), "and dripping as well")


# --- what floats -------------------------------------------------------------------------------

func test_what_fell_from_a_friends_hands_is_named_as_theirs() -> void:
	var crossing := _two()
	var hers := crossing.body_of(2)
	hers.inventory.add(&"pliers", 1)
	hers.held_slot = 0
	crossing.throw_in(2)
	crossing.overboard.refresh(crossing)
	var point := crossing.overboard._points.values()[0] as AdriftPoint
	assert_eq(point.prompt_target(crossing.body_of(1), "es"), "%s de Yadira" % HudText.item_name(&"pliers", "es"))
	assert_eq(point.prompt_target(crossing.body_of(1), "en"), "Yadira's %s" % HudText.item_name(&"pliers", "en"))
	assert_eq(point.prompt_target(hers, "es"), HudText.item_name(&"pliers", "es"), "she knows whose it is")


func test_what_a_friend_threw_over_is_nobodys() -> void:
	var crossing := _two()
	var hers := crossing.body_of(2)
	hers.inventory.add(&"rope", 1)
	crossing.overboard.throw_over(crossing, 2, hers.inventory.take_whole(0))
	crossing.overboard.refresh(crossing)
	var point := crossing.overboard._points.values()[0] as AdriftPoint
	assert_eq(point.prompt_target(crossing.body_of(1), "es"), HudText.item_name(&"rope", "es"))


# --- whoever comes back ------------------------------------------------------------------------

func _comes_back(crossing: Crossing) -> CrossingHud:
	var joiner := CrossingRig.make_session(self, 2)
	var wire: Variant = bytes_to_var(var_to_bytes(CrossingSnapshot.of(crossing).to_dict()))
	var restored := Crossing.restore(joiner, CrossingSnapshot.from_dict(wire))
	var hud := restored.get_node(^"Hud") as CrossingHud
	hud._refresh()
	return hud


func test_whoever_comes_back_is_not_told_rocks_refloats_and_falls_of_before() -> void:
	var crossing := _two([CrossingBeat.create(10.0, K.ROCK, 0), CrossingBeat.create(60.0, K.ROCK, 0)])
	crossing.steer.position = 6.0
	crossing.steer.velocity = 0.0
	CrossingRig.run(crossing, 9.0)
	crossing.steer.position = 6.0
	CrossingRig.run(crossing, 11.0)
	crossing.steer.position = 0.0
	assert_eq(crossing.integrity.value, 100.0, "the rock went by, and its lane is the raft's now")
	crossing.integrity.refloated = true
	crossing.throw_in(2)
	var hud := _comes_back(crossing)
	assert_false(text.rock_struck.has(hud.current_line("es")), hud.current_line("es"))
	assert_ne(hud.current_line("es"), text.refloated[0])
	assert_eq(hud._friend_fell, 0, "nor of a fall they were not there for")
	assert_eq(hud._times_struck, 0, "so the first rock that does hit teaches how to dodge")
	# What comes from now on is told as to anybody.
	var restored := hud.get_parent() as Crossing
	restored.elapsed_s = 60.05
	hud._refresh()
	assert_eq(hud._times_struck, 1)
	assert_true(text.rock_struck.has(hud.current_line("es")), hud.current_line("es"))


# --- the row -----------------------------------------------------------------------------------

func test_the_lines_with_a_name_fit_two_rows() -> void:
	var fills: Array[PackedStringArray] = [text.friend_fell_in, text.lookout_friend, troll_text.snapped_friend, troll_text.got_away_friend, troll_text.bite_seen]
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL] as Array[Letra.Size]:
		Letra.size = size
		for pair: PackedStringArray in fills:
			assert_eq(pair.size(), 2)
			for line: String in pair:
				var said: String = line.replace("%s", "M".repeat(GameSettings.MAX_NAME_LENGTH))
				assert_lte(Letra.wrap(said, CrossingHud.line_width()).size(), CrossingHud.LINE_ROWS, "%s: %s" % [Letra.LABELS[size], said])

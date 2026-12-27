extends GutTest
## a-bordo-con-nombre with exactly 1 player, offline: nobody is named to a rider alone. Their swell, their watch at the
## bow, their fish, what fell from their hands and the course they hold again read as they always did
## (test_a_bordo_con_nombre has two riders on one deck, test_a_bordo_con_nombre_net a host and a client).

const K := CrossingBeat.Kind

var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


func _afloat(beats: Array[RefCounted] = []) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 120.0, beats)
	assert_eq(crossing.peers().size(), 1, "exactly one player")
	for slot: InventorySlot in crossing.body_of(1).inventory.slots:
		slot.clear()
	return crossing


func _says(crossing: Crossing, locale: String = "es") -> String:
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud._refresh()
	return hud.current_line(locale)


func test_solo_a_swell_held_and_a_fall_read_as_before() -> void:
	var crossing := _afloat([CrossingBeat.create(12.0, K.SWELL, 0, CrossingBeat.Side.WEST)])
	crossing.tie(1)
	CrossingRig.run(crossing, 12.2)
	assert_true(SwellTuning.standard().held.has(_says(crossing)), "they held")
	CrossingRig.run(crossing, 4.0)
	crossing.untie(1)
	_says(crossing)
	crossing.throw_in(1)
	assert_eq(_says(crossing), "¡Al agua! Súbete, que nadando se te va la fuerza.")


func test_solo_the_lookout_reads_what_the_bow_gives() -> void:
	var crossing := _afloat()
	crossing.body_of(1).global_position = crossing.bow_spot(1)
	CrossingRig.run(crossing, 2.2)
	assert_eq(crossing.lookout, 1)
	assert_eq(_says(crossing), "Vigía en la proa: se ve más lejos.")
	assert_eq(_says(crossing, "en"), "Lookout at the bow: you see farther.")


func test_solo_the_bite_and_the_lost_fish_read_as_before() -> void:
	var crossing := _afloat()
	var tuning := crossing.troll.tuning
	crossing.troll.bites = [1.0] as Array[float]
	assert_true(crossing.troll.cast(crossing))
	CrossingRig.run(crossing, 1.2)
	assert_eq(crossing.troll.state, CrossingTroll.State.BITE)
	assert_eq(_says(crossing), "¡Picó! ¡Al cordel, a popa!", "with the line in the bag or, by now, without it")
	crossing.body_of(1).inventory.add(&"fishing_line", 1)
	crossing.body_of(1).global_position = crossing.troll.point.global_position
	assert_eq(_says(crossing), "¡Picó! ¡Al cordel, a popa!")
	CrossingRig.hold(crossing, crossing.body_of(1), 8.0)
	CrossingRig.release(crossing, crossing.body_of(1))
	assert_eq(crossing.troll.outcome, CrossingTroll.Outcome.SNAPPED)
	crossing.troll.outcome_at_s = crossing.elapsed_s
	assert_eq(crossing.troll.line_for(crossing, "es", 1), tuning.snapped[0], "their own line")
	crossing.troll.outcome = CrossingTroll.Outcome.GOT_AWAY
	assert_eq(crossing.troll.line_for(crossing, "es", 1), "Se soltó. Ese no era pa' ti.")


func test_solo_their_own_thing_has_no_name_on_it() -> void:
	var crossing := _afloat()
	var body := crossing.body_of(1)
	body.inventory.add(&"pliers", 1)
	body.held_slot = 0
	crossing.throw_in(1)
	crossing.overboard.refresh(crossing)
	var point := crossing.overboard._points.values()[0] as AdriftPoint
	assert_eq(point.prompt_target(body, "es"), HudText.item_name(&"pliers", "es"))
	assert_eq(point.prompt_target(body, "en"), HudText.item_name(&"pliers", "en"))


# The GPS's reading holds the course for a lone rider who is no navigator: the words of who climbs back are theirs too.
func test_solo_back_aboard_keeps_its_joke_navigator_or_not() -> void:
	var crossing := _afloat()
	crossing.route = CrossingDrift.with_current(crossing.route, 1.0)
	assert_gt(CrossingDrift.cap_of(crossing.route), 0.0, "a sea that drifts")
	crossing.drift.fixed = true
	assert_false(crossing.drift.is_navigator(crossing.body_of(1)))
	CrossingRig.run(crossing, 0.2)
	crossing.throw_in(1)
	CrossingRig.run(crossing, 0.2)
	crossing._set_state(1, Crossing.Rider.ABOARD)
	CrossingRig.run(crossing, 0.2)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.HELD)
	assert_eq(crossing.drift.line_for(crossing, text, "es", 1), "De vuelta arriba, y la corriente haciéndose la boba.")

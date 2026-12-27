extends GutTest
## a-nado (crossing "What is called to a swimmer"), with exactly 1 player, offline: once the raft is gone the
## row calls what comes down on the swimmer with the way to swim, until they are out of its lane; the cutter's
## light asks for no rope and no paddle; and a wound that starts in the water is not said as if on land.

const K := CrossingBeat.Kind

var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


# A raft that has come apart under its only rider, and the hud that is theirs.
func _swum(beats: Array[RefCounted]) -> Crossing:
	var crossing := CrossingRig.make(self, &"raft", 1, 1.0, 90.0, beats)
	(crossing.get_node(^"Hud") as CrossingHud).local_peer = 1
	crossing.integrity.hit(5.0)
	return crossing


func _danger(crossing: Crossing, locale: String = "es") -> String:
	return (crossing.get_node(^"Hud") as CrossingHud).danger_line(locale)


func _put(crossing: Crossing, tiles_east: float) -> PlayerBody:
	var body := crossing.body_of(1)
	body.global_position = crossing.deck_center() + Vector2(tiles_east * Crossing.TILE_PX, 0.0)
	return body


func test_solo_a_rock_ahead_says_which_way_to_swim() -> void:
	var crossing := _swum([CrossingBeat.create(20.0, K.ROCK, 0)])
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "the lone rider swims")
	CrossingRig.run(crossing, 14.0)
	_put(crossing, 0.5)
	assert_eq(_danger(crossing), "", "not on the sea yet")
	CrossingRig.run(crossing, 1.5)
	_put(crossing, 0.5)
	assert_eq(_danger(crossing), text.rock_swim_east[0], "the nearer side")
	assert_eq(_danger(crossing, "en"), text.rock_swim_east[1])
	_put(crossing, 3.0)
	assert_eq(_danger(crossing), "", "out of its lane")
	# la-ultima-lectura: in it again, on the other side of its middle (while they are in it the side stays).
	_put(crossing, -0.5)
	assert_eq(_danger(crossing), text.rock_swim_west[0])


# si-tienes-balsa: the raft's lamp or a lookout had it called aboard before its usual time, and then they fell in.
func test_solo_a_rock_called_early_aboard_is_called_as_early_to_the_swimmer() -> void:
	var crossing := _swum([CrossingBeat.create(20.0, K.ROCK, 0), CrossingBeat.create(60.0, K.ROCK, 0)])
	var usual_s: float = 20.0 - crossing.tuning.hazard_lead_s
	CrossingRig.run(crossing, usual_s - 1.0)
	_put(crossing, 0.5)
	assert_eq(_danger(crossing), "", "nobody has called it")
	crossing.early[0] = true
	assert_eq(_danger(crossing), text.rock_swim_east[0], "called already")
	_put(crossing, 3.0)
	assert_eq(_danger(crossing), "", "and out of its lane, nothing")


func test_solo_following_the_call_saves_the_swimmer() -> void:
	var crossing := _swum([CrossingBeat.create(20.0, K.ROCK, 0)])
	CrossingRig.run(crossing, 15.5)
	var body := _put(crossing, 0.0)
	body.meters.health = 100.0
	body.meters.energy = 100.0
	for i: int in 80:
		body.meters.energy = 100.0
		var line: String = _danger(crossing)
		if line == text.rock_swim_east[0]:
			body.global_position.x += 4.0
		elif line == text.rock_swim_west[0]:
			body.global_position.x -= 4.0
		CrossingRig.run(crossing, 0.1)
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "nothing cut them")


func test_solo_a_waterspout_and_debris_have_their_own_words() -> void:
	var spout := CrossingBeat.create(30.0, K.ROCK, 0, CrossingBeat.WATERSPOUT)
	var crossing := _swum([spout])
	CrossingRig.run(crossing, 11.0)
	_put(crossing, 1.0)
	assert_eq(_danger(crossing), text.spout_swim_east[0], "called as early as on a raft")
	_put(crossing, 4.0)
	assert_eq(_danger(crossing), "", "nobody tells a swimmer to paddle")
	var wood := _swum([CrossingBeat.create(20.0, K.DEBRIS, 0)])
	CrossingRig.run(wood, 16.0)
	_put(wood, -0.2)
	assert_eq(_danger(wood), text.debris_swim_west[0])


func test_solo_the_cutters_light_asks_for_no_rope() -> void:
	var beat := CrossingBeat.create(40.0, K.CUTTER, 0, CrossingBeat.Side.EAST)
	var crossing := _swum([beat])
	var tuning: CutterTuning = crossing.cutter.tuning
	CrossingRig.run(crossing, 40.0 - tuning.lead_s + 0.2)
	crossing.body_of(1).meters.health = 100.0
	var hud := crossing.get_node(^"Hud") as CrossingHud
	assert_eq(hud.current_line("es"), text.cutter_swim_east[0])
	CrossingRig.run(crossing, tuning.sweep_s + tuning.lead_s + 1.0)
	assert_lt(crossing.cutter.spotted_at_s, 0.0, "and a head in the water is not seen")


func test_solo_adrift_nobody_ties_down_or_holds_on() -> void:
	var crossing := _swum([CrossingBeat.create(30.0, K.SQUALL), CrossingBeat.create(12.0, K.SWELL, 0, CrossingBeat.Side.EAST)])
	var said: Dictionary[String, bool] = {}
	for i: int in 58:
		CrossingRig.run(crossing, 0.5)
		crossing.body_of(1).meters.energy = 100.0
		said[_danger(crossing)] = true
	assert_true(said.has(text.squall_swim[0]), "the squall is still news")
	said.erase("")
	assert_eq(said.size(), 1, "and nothing is asked that cannot be done: %s" % [said.keys()])


func test_solo_aboard_nothing_changes() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(20.0, K.ROCK, 0)] as Array[RefCounted])
	(crossing.get_node(^"Hud") as CrossingHud).local_peer = 1
	CrossingRig.run(crossing, 16.0)
	assert_true([text.rock_go_east[0], text.rock_go_west[0]].has(_danger(crossing)), "a rider paddles")


func test_a_wound_in_the_water_has_its_own_words() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	var wet := StringName("bleeding" + MeterVoices.IN_WATER_SUFFIX)
	assert_gt(lines.count(wet), 0)
	for nth: int in lines.count(wet):
		assert_false(lines.line_for(wet, 0, nth).text_es.contains("ni me meto"), "they are in it")


func test_no_landing_line_speaks_of_a_raft_that_may_be_gone() -> void:
	var data := load("res://resources/dialogue/libreta_lines.tres") as DialogueData
	var lines := DeathLines.from_dialogue(data)
	assert_gt(lines.count(&"landing"), 3)
	for nth: int in lines.count(&"landing"):
		assert_false(lines.line_for(&"landing", 0, nth).text_es.contains("balsa"))

extends GutTest
## crossing "Free hands are told a job" (las-manos-libres), with exactly 1 player, offline, unless a test
## says four: after a quiet spell the row names a job nobody is at, once a crossing, never over anything
## else, and no more once the viewer has done it.

const K := CrossingBeat.Kind

var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	CrossingJobs.learned.clear()


func after_each() -> void:
	WeatherManager.stop()
	CrossingJobs.learned.clear()


# A raft on a quiet sea; `lines` of its riders carry a fishing line. la-ultima-lectura: a rock comes at the very end, far
# off its course, so there is always something for a watch at the bow to see.
func _quiet(players: int = 1, lines: bool = false, beats: Array[RefCounted] = []) -> Crossing:
	beats.append(CrossingBeat.create(88.0, K.ROCK, 9))
	var crossing := CrossingRig.make(self, &"raft", players, 100.0, 90.0, beats)
	for peer: int in crossing.peers():
		var body := crossing.body_of(peer)
		for slot: InventorySlot in body.inventory.slots:
			slot.clear()
		if lines:
			body.inventory.add(&"fishing_line", 1)
	return crossing


func _hud(crossing: Crossing, peer: int = 1) -> CrossingHud:
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud.local_peer = peer
	return hud


# Runs to `at_s`, the HUD drawn every tenth of a second; the lines the row said, in order.
func _watch(crossing: Crossing, at_s: float) -> PackedStringArray:
	var hud := crossing.get_node(^"Hud") as CrossingHud
	var said: PackedStringArray = []
	while crossing.elapsed_s < at_s - 0.001:
		CrossingRig.run(crossing, 0.1)
		hud._process(0.0)
		var line: String = hud.current_line("es")
		if not line.is_empty() and (said.is_empty() or said[-1] != line):
			said.append(line)
	return said


func test_solo_free_hands_hear_of_each_job_once() -> void:
	var crossing := _quiet(1, true)
	_hud(crossing)
	assert_eq(_watch(crossing, text.job_quiet_s - 1.0), PackedStringArray(), "a breath first")
	assert_eq(_watch(crossing, 80.0), PackedStringArray([text.job_paddle[0], text.job_bow[0], text.job_stern[0], text.job_rope[0]]), "the paddle, the watch, the line, then the ropes, once each")


func test_solo_without_a_line_there_is_no_word_of_fishing() -> void:
	var crossing := _quiet()
	_hud(crossing)
	assert_eq(_watch(crossing, 80.0), PackedStringArray([text.job_paddle[0], text.job_bow[0], text.job_rope[0]]))


func test_solo_the_lookout_is_never_told_again() -> void:
	var crossing := _quiet()
	_hud(crossing)
	crossing.body_of(1).global_position = crossing.bow_spot(1)
	assert_eq(_watch(crossing, 80.0), PackedStringArray([text.lookout_on[0]]), "they are at it")
	assert_true(CrossingJobs.learned.has(CrossingJobs.Job.BOW))
	var next := _quiet()
	_hud(next)
	assert_eq(_watch(next, 80.0), PackedStringArray([text.job_paddle[0], text.job_rope[0]]), "nor on the next crossing")


func test_solo_a_danger_takes_the_row() -> void:
	var crossing := _quiet(1, false, [CrossingBeat.create(14.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)])
	var hud := _hud(crossing)
	_watch(crossing, 8.5)
	assert_eq(hud.current_line("es"), text.job_paddle[0])
	_watch(crossing, 9.2)
	assert_eq(hud.current_line("es"), text.fin_west[0])


func test_solo_busy_or_tied_hands_are_left_alone() -> void:
	var crossing := _quiet()
	_hud(crossing)
	crossing.tie(1)
	assert_eq(_watch(crossing, 40.0), PackedStringArray())


func test_four_idle_riders_are_not_all_sent_to_the_bow() -> void:
	var said: Array[String] = []
	for place: int in 4:
		var crossing := _quiet(4, true)
		_hud(crossing, crossing.peers()[place])
		said.append(_watch(crossing, text.job_quiet_s + 1.0)[0])
	assert_eq(said, [text.job_paddle[0], text.job_stern[0], text.job_rope[0], text.job_rope[0]] as Array[String])


func test_the_watch_taken_is_not_offered() -> void:
	var crossing := _quiet(4)
	_hud(crossing, 1)
	crossing.body_of(3).global_position = crossing.bow_spot(3)
	# a-bordo-con-nombre: whoever is not the lookout reads who is.
	var watching: String = text.lookout_friend[0] % crossing.session().player_name(3)
	assert_eq(_watch(crossing, 60.0), PackedStringArray([watching, text.job_paddle[0], text.job_rope[0]]))

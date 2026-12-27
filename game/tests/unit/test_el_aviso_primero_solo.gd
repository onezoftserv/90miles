extends GutTest
## crossing "A danger's call comes first" (el-aviso-primero), with exactly 1 player, offline, unless a
## test says otherwise: the newest danger called has the line row, then the one that lands soonest; a
## call stays until it is done or lands; the opening's pages wait for it; the libreta and the sunstroke
## blur leave it readable.

const K := CrossingBeat.Kind
const WEST := CrossingBeat.Side.WEST
const EAST := CrossingBeat.Side.EAST
const METERS_HUD: PackedScene = preload("res://scenes/ui/meters_hud.tscn")

var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


func _hud(crossing: Crossing, peer: int = 1) -> CrossingHud:
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud.local_peer = peer
	return hud


func _to(crossing: Crossing, at_s: float) -> void:
	CrossingRig.run(crossing, at_s - crossing.elapsed_s)


# Runs to `at_s` with the HUD drawn every tenth of a second, as its frames would.
func _watch(crossing: Crossing, hud: CrossingHud, at_s: float) -> void:
	while crossing.elapsed_s < at_s - 0.001:
		CrossingRig.run(crossing, 0.1)
		hud._process(0.0)


func test_solo_tie_down_stays_until_they_are_tied() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingRig.beat(20.0, K.SQUALL)])
	var hud := _hud(crossing)
	_to(crossing, 10.1)
	assert_eq(hud.current_line("es"), text.squall_near[0])
	_to(crossing, 17.0)
	assert_eq(hud.current_line("es"), text.squall_near[0], "still loose, still told")
	crossing.tie(1)
	assert_eq(hud.current_line("es"), "", "tied: nothing left to ask")
	crossing.untie(1)
	_to(crossing, 19.8)
	assert_eq(hud.current_line("en"), text.squall_near[1])
	_to(crossing, 20.2)
	assert_ne(hud.current_line("es"), text.squall_near[0], "it has hit")


func test_solo_a_fin_is_read_under_a_sargassum_mat() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.DEBRIS, 6, CrossingBeat.SARGASSUM), CrossingBeat.create(22.0, K.SHARK_PASS, 0, WEST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_to(crossing, 15.5)
	assert_string_contains(hud.current_line("es"), "Sargazo")
	_to(crossing, 17.2)
	assert_eq(hud.current_line("es"), text.fin_west[0], "the newest call takes the row")
	_to(crossing, 21.8)
	assert_eq(hud.current_line("es"), text.fin_west[0], "and the fin keeps it until it strikes")
	crossing.shooed[1] = true
	assert_ne(hud.current_line("es"), text.fin_west[0], "shooed: no more")


func test_solo_the_soonest_to_land_has_the_last_seconds() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(24.0, K.SHARK_PASS, 0, EAST), CrossingBeat.create(30.0, K.SQUALL, 0)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_to(crossing, 19.2)
	assert_eq(hud.current_line("es"), text.fin_east[0])
	_to(crossing, 20.2)
	assert_eq(hud.current_line("es"), text.squall_near[0], "called just now")
	_to(crossing, 23.2)
	assert_eq(hud.current_line("es"), text.fin_east[0], "the fin strikes first")
	_to(crossing, 24.2)
	assert_eq(hud.current_line("es"), text.squall_near[0], "then the squall is next")


func test_solo_a_squall_running_at_launch_is_told_and_the_opening_waits() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(10.0, K.SQUALL)])
	crossing.in_stream = true
	var hud := _hud(crossing)
	_watch(crossing, hud, 9.8)
	assert_eq(hud.current_line("es"), text.squall_near[0], "still told, the opening behind it")
	# a-su-hora: the opening waits for whoever is overboard, so the lone player does as they are told and stays on her.
	crossing._set_state(1, Crossing.Rider.TIED)
	_watch(crossing, hud, 10.2)
	assert_eq(hud.current_line("es"), text.stream_opening[0], "the Stream's line comes after it")
	_watch(crossing, hud, 15.5)
	assert_eq(hud.current_line("es"), text.stream_opening[0], "with its whole time to be read")
	_watch(crossing, hud, 16.5)
	assert_ne(hud.current_line("es"), text.stream_opening[0])


func test_solo_every_call_is_read_however_they_pile_up() -> void:
	# Every pair of dangers, the second landing from 8 s before to 8 s after the first.
	var kinds: Array[Array] = [[K.SQUALL, 0], [K.SHARK_PASS, WEST], [K.SWELL, EAST], [K.ROCK, CrossingBeat.WATERSPOUT]]
	var swell: SwellTuning = SwellTuning.standard()
	var starts: PackedStringArray = [text.squall_near[0], text.fin_west[0], swell.from_east[0], "¡Una tromba"]
	for first: int in kinds.size():
		for second: int in kinds.size():
			if first == second:
				continue
			for apart: int in range(-8, 9, 2):
				var pair: Array[CrossingBeat] = [
					CrossingBeat.create(40.0, kinds[first][0], 9, kinds[first][1]),
					CrossingBeat.create(40.0 + apart, kinds[second][0], 9, kinds[second][1])]
				# The plan sorts the list it is given: `pair` keeps its own order.
				var beats: Array[RefCounted] = [pair[0], pair[1]]
				var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats)
				var hud := _hud(crossing)
				var seen: Array[float] = [0.0, 0.0]
				for tick: int in 300:
					crossing.elapsed_s = 19.0 + tick * 0.1
					var line: String = hud.current_line("es")
					for which: int in 2:
						if line.begins_with(starts[[first, second][which]]) and crossing.elapsed_s < pair[which].time_s:
							seen[which] += 0.1
				assert_gt(minf(seen[0], seen[1]), 1.5, "%s then %s, %d s apart: %s" % [starts[first], starts[second], apart, seen])
				crossing.queue_free()


# la-ola-manda: a swell sweeps off whoever lets go, so its last seconds are not a newer call's.
func test_solo_a_swell_about_to_land_keeps_the_row_from_a_newer_call() -> void:
	var swell: SwellTuning = SwellTuning.standard()
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SWELL, 0, EAST), CrossingBeat.create(23.0, K.SHARK_PASS, 0, WEST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_to(crossing, 18.3)
	assert_eq(hud.current_line("es"), swell.from_east[0], "the fin was called 2 s before the wave: it waits")
	_to(crossing, 19.4)
	assert_eq(hud.current_line("es"), swell.from_east[0], "to the last")
	CrossingRig.hold(crossing, crossing.body_of(1), 0.8)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "they held on")
	assert_eq(hud.current_line("es"), text.fin_west[0], "the wave has passed: the fin, with time left to shoo it")


func test_solo_a_call_before_the_swells_last_seconds_is_read_first() -> void:
	var swell: SwellTuning = SwellTuning.standard()
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SWELL, 0, EAST), CrossingBeat.create(21.0, K.SHARK_PASS, 0, WEST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_to(crossing, 16.2)
	assert_eq(hud.current_line("es"), text.fin_west[0], "called just now")
	_to(crossing, 20.0 - text.grip_s - 0.1)
	assert_eq(hud.current_line("es"), text.fin_west[0], "2 s and more to read it")
	_to(crossing, 20.0 - text.grip_s + 0.1)
	assert_eq(hud.current_line("es"), swell.from_east[0], "and the wave has the end")


func test_solo_a_hole_opened_under_a_swell_is_told_as_it_passes() -> void:
	var swell: SwellTuning = SwellTuning.standard()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(20.0, K.SWELL, 0, EAST)] as Array[RefCounted])
	var hud := _hud(crossing)
	_watch(crossing, hud, 18.5)
	crossing.leaks.open(0, false, 3)
	_watch(crossing, hud, 19.4)
	assert_eq(hud.current_line("es"), swell.from_east[0], "hold on first")
	CrossingRig.hold(crossing, crossing.body_of(1), 0.7)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "they held on")
	var read_s: float = 0.0
	while crossing.elapsed_s < 24.0:
		_watch(crossing, hud, crossing.elapsed_s + 0.1)
		read_s += 0.1 if hud.current_line("es") == text.leak[0] else 0.0
	assert_gt(read_s, text.line_s - 0.3, "then the hole, with its whole time")


func test_solo_a_line_the_wave_put_off_leaves_the_end_to_what_lands_next() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SWELL, 0, EAST), CrossingBeat.create(23.0, K.SHARK_PASS, 0, WEST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_watch(crossing, hud, 18.5)
	crossing.leaks.open(0, false, 3)
	_watch(crossing, hud, 19.4)
	CrossingRig.hold(crossing, crossing.body_of(1), 0.8)
	hud._process(0.0)
	assert_eq(hud.current_line("es"), text.leak[0], "the hole, as the wave has passed")
	_watch(crossing, hud, 23.0 - text.grip_s + 0.1)
	assert_eq(hud.current_line("es"), text.fin_west[0], "and the fin before it strikes")


func test_solo_a_fish_draws_a_shark_as_a_wave_comes_and_the_wave_has_the_end() -> void:
	var swell: SwellTuning = SwellTuning.standard()
	var beats: Array[RefCounted] = [CrossingBeat.create(19.2, K.SHARK_PASS, 0, WEST), CrossingBeat.create(20.0, K.SWELL, 0, EAST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_to(crossing, 18.3)
	assert_eq(hud.current_line("es"), text.fin_west[0])
	_to(crossing, 18.7)
	assert_eq(hud.current_line("es"), swell.from_east[0], "its last seconds are its own")


func test_solo_a_squall_that_asks_nothing_is_read_after_the_wave() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SWELL, 0, EAST), CrossingBeat.create(20.0 + text.squall_near_s - 2.5, K.SQUALL, 0)]
	var crossing := CrossingRig.make(self, &"fishing_boat", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	assert_false(CrossingCalls.squall_asks(crossing, 1), "it throws nobody from this boat")
	_watch(crossing, hud, 19.4)
	assert_eq(hud.current_line("es"), SwellTuning.standard().from_east[0])
	CrossingRig.hold(crossing, crossing.body_of(1), 0.7)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "they held on")
	var read_s: float = 0.0
	while crossing.elapsed_s < 24.0:
		_watch(crossing, hud, crossing.elapsed_s + 0.1)
		read_s += 0.1 if hud.current_line("es") == CrossingCalls.squall(crossing, 1, text)[0] else 0.0
	assert_gt(read_s, text.line_s - 0.3, "its whole time, once")


func test_solo_whoever_is_tied_reads_the_newer_call_at_once() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SWELL, 0, EAST), CrossingBeat.create(23.0, K.SHARK_PASS, 0, WEST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_to(crossing, 14.0)
	crossing.tie(1)
	_to(crossing, 18.3)
	assert_eq(hud.current_line("es"), text.fin_west[0], "the wave asks nothing of them")


func test_each_of_four_reads_their_own_need() -> void:
	var crossing := CrossingRig.make(self, &"raft", 4, 100.0, 60.0, [CrossingRig.beat(20.0, K.SQUALL)])
	_to(crossing, 15.0)
	var ids: Array[int] = crossing.peers()
	crossing.tie(ids[1])
	assert_eq(_hud(crossing, ids[0]).current_line("es"), text.squall_near[0], "the loose one is still told")
	assert_eq(_hud(crossing, ids[1]).current_line("es"), "", "the tied one is not")


func test_solo_the_blur_leaves_the_warning_sharp() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingRig.beat(20.0, K.SQUALL)])
	var hud := _hud(crossing)
	_to(crossing, 12.0)
	hud._process(0.0)
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	var panel := METERS_HUD.instantiate() as MetersHud
	var layer := CanvasLayer.new()
	add_child_autofree(layer)
	layer.add_child(panel)
	panel.set_process(false)
	meters.heat = meters.tuning.sunstroke_at
	meters.sunstroke = true
	panel.bind(meters)
	panel.step(0.1)
	assert_true(panel.blurred())
	for wanted: Rect2 in [hud.strip_rect(), hud.line_rect()]:
		var kept: bool = false
		for rect: Rect2 in panel.blur_clear_rects():
			kept = kept or rect.encloses(wanted)
		assert_true(kept, "%s is sharp in %s" % [wanted, panel.blur_clear_rects()])


# al-pasar-la-ola: what a wave put off counts as called when it lands, all of it, and the one that hits first is read first.
func test_solo_a_rock_put_off_by_a_wave_is_read_before_a_squall_that_is_far() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(30.0, K.SWELL, 0, EAST), CrossingBeat.create(33.0, K.ROCK, 0), CrossingBeat.create(39.5, K.SQUALL, 0)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	assert_true(CrossingCourse.hits(crossing, beats[1] as CrossingBeat), "it lies in their way")
	var hud := _hud(crossing)
	_to(crossing, 29.4)
	assert_eq(hud.current_line("es"), SwellTuning.standard().from_east[0])
	CrossingRig.hold(crossing, crossing.body_of(1), 0.7)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "they held on")
	var rock: Array[String] = [text.rock_go_east[0], text.rock_go_west[0]]
	while crossing.elapsed_s < 32.8:
		assert_has(rock, hud.current_line("es"), "second %.1f: a pace aside takes them past it" % crossing.elapsed_s)
		_watch(crossing, hud, crossing.elapsed_s + 0.2)
	_to(crossing, 33.3)
	assert_eq(hud.current_line("es"), text.squall_near[0], "and now the squall, with time to tie down")


# The same rock, and a squall called a moment after the wave: the newest call does not cover what is about to hit.
func test_solo_a_squall_called_as_the_wave_has_passed_waits_for_the_rock() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(30.0, K.SWELL, 0, EAST), CrossingBeat.create(33.0, K.ROCK, 0), CrossingBeat.create(40.3, K.SQUALL, 0)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_to(crossing, 29.4)
	CrossingRig.hold(crossing, crossing.body_of(1), 0.7)
	var rock: Array[String] = [text.rock_go_east[0], text.rock_go_west[0]]
	while crossing.elapsed_s < 32.7:
		assert_has(rock, hud.current_line("es"), "second %.1f" % crossing.elapsed_s)
		_watch(crossing, hud, crossing.elapsed_s + 0.2)
	_to(crossing, 33.2)
	assert_eq(hud.current_line("es"), text.squall_near[0])


# And one called well before the wave, by a lookout at the bow, that lands right after it.
func test_solo_what_waited_does_not_cover_a_rock_called_long_before() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(30.0, K.SWELL, 0, EAST), CrossingBeat.create(33.5, K.ROCK, 0), CrossingBeat.create(39.3, K.SQUALL, 0)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	crossing.early[1] = true
	_to(crossing, 26.8)
	var rock: Array[String] = [text.rock_go_east[0], text.rock_go_west[0]]
	assert_has(rock, hud.current_line("es"), "seen from the bow, before the wave has the row")
	_to(crossing, 29.4)
	CrossingRig.hold(crossing, crossing.body_of(1), 0.7)
	while crossing.elapsed_s < 33.2:
		assert_has(rock, hud.current_line("es"), "second %.1f" % crossing.elapsed_s)
		_watch(crossing, hud, crossing.elapsed_s + 0.2)


# al-pasar-la-ola: one that waited for the wave that swept them off is still to be told as they climb back.
func test_solo_a_hole_that_waited_for_the_wave_is_told_once_aboard() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.SWELL, 0, EAST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	_watch(crossing, hud, 18.6)
	crossing.leaks.open(0, false, 3)
	_watch(crossing, hud, 19.9)
	assert_eq(hud.current_line("es"), SwellTuning.standard().from_east[0], "the wave has the row")
	_watch(crossing, hud, 20.2)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "they did not hold on")
	_watch(crossing, hud, 25.0)
	assert_ne(hud.current_line("es"), text.leak[0])
	crossing.bring_aboard(1)
	var read_s: float = 0.0
	for tick: int in 50:
		_watch(crossing, hud, crossing.elapsed_s + 0.1)
		read_s += 0.1 if hud.current_line("es") == text.leak[0] else 0.0
	assert_almost_eq(read_s, text.line_s, 0.25)


# al-pasar-la-ola: nobody plugs a hole from the water.
func test_solo_a_hole_is_no_call_for_whoever_swims() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var hud := _hud(crossing)
	_watch(crossing, hud, 5.0)
	crossing.throw_in(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	hud._process(0.0)
	crossing.leaks.open(0, false, 3)
	for tick: int in 5:
		_watch(crossing, hud, crossing.elapsed_s + 0.1)
		assert_eq(hud.current_line("es"), text.fell_in[0], "climb first")
	crossing.bring_aboard(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD)
	var read_s: float = 0.0
	for tick: int in 50:
		_watch(crossing, hud, crossing.elapsed_s + 0.1)
		read_s += 0.1 if hud.current_line("es") == text.leak[0] else 0.0
	assert_almost_eq(read_s, text.line_s, 0.25, "then the hole, its whole time")

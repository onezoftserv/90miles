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

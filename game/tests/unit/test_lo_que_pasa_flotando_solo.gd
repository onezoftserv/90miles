extends GutTest
## crossing "Things that float by" (lo-que-pasa-flotando), with exactly 1 player, offline, unless a test
## says otherwise: one or two far-off things pass a crossing in its quiet stretches, the same on every
## peer, none twice in a run's first five crossings, out of reach of the vessel, with a rider's line that
## a danger or a bubble keeps back; the crossing itself never changes.

const K := CrossingBeat.Kind

var table: SeaSightTable = SeaSightTable.standard()


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()


func _plan(length_s: float, beats: Array[RefCounted] = []) -> CrossingPlan:
	return CrossingPlan.create(length_s, beats)


func _sights(crossing: Crossing) -> CrossingSights:
	return crossing.get_node(^"Sights") as CrossingSights


func test_every_sight_has_its_picture_and_both_languages() -> void:
	assert_gte(table.sights.size(), 10, "a run's five first crossings see no thing twice")
	for sight: SeaSightData in table.sights:
		assert_not_null(sight.texture, sight.id)
		assert_true(Rect2(Vector2.ZERO, sight.texture.get_size()).encloses(sight.region), "%s: its region is in its picture" % sight.id)
		assert_eq(sight.line.size() % 2, 0, sight.id)
		assert_gte(LineWays.count(sight.line), 1, sight.id)


func test_one_on_a_short_crossing_and_two_on_a_long_one_none_twice() -> void:
	for run_seed: int in 20:
		var seen: Dictionary[StringName, bool] = {}
		for island: int in range(1, 6):
			var long: bool = island > 2
			var found: Array[Dictionary] = CrossingSights.roll(_plan(110.0 if long else 70.0), run_seed, island, [1], table)
			assert_eq(found.size(), 2 if long else 1)
			for entry: Dictionary in found:
				var id: StringName = (entry["sight"] as SeaSightData).id
				assert_false(seen.has(id), "seed %d island %d: %s again" % [run_seed, island, id])
				seen[id] = true


func test_every_peer_sees_the_same() -> void:
	var on_host: Array[Dictionary] = CrossingSights.roll(_plan(110.0), 7, 3, [1, 22, 5], table)
	var on_client: Array[Dictionary] = CrossingSights.roll(_plan(110.0), 7, 3, [5, 1, 22], table)
	assert_eq(on_host, on_client)
	assert_ne(on_host, CrossingSights.roll(_plan(110.0), 8, 3, [1, 22, 5], table), "another run, another sea")


func test_none_by_a_called_beat() -> void:
	for run_seed: int in 40:
		for entry: Dictionary in CrossingSights.roll(_plan(110.0, [CrossingRig.beat(50.0, K.SQUALL), CrossingRig.beat(20.0, K.ROCK)]), run_seed, 3, [1], table):
			var at: float = entry["time_s"]
			assert_true(at <= 50.0 - table.before_beat_s or at >= 50.0 + table.after_beat_s, "at %.0f" % at)
	assert_eq(CrossingSights.roll(_plan(25.0), 1, 1, [1], table), [] as Array[Dictionary], "nor on a crossing with no room")


func test_solo_it_passes_out_of_reach_and_says_its_line_once() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 70.0)
	var sights := _sights(crossing)
	sights._process(0.0)
	assert_eq(sights.passing.size(), 1)
	var entry: Dictionary = sights.passing[0]
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, float(entry["time_s"]) - table.speak_before_s - 0.5)
	sights._process(0.0)
	assert_eq(sights.on_sea(crossing).size(), 1, "already on the sea")
	assert_false(body.has_node(NodePath(CoopSession.BUBBLE_NAME)))
	CrossingRig.run(crossing, 0.7)
	sights._process(0.0)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble)
	if bubble != null:
		assert_true((entry["sight"] as SeaSightData).line.has(bubble.text))
		body.remove_child(bubble)
		bubble.free()
	CrossingRig.run(crossing, float(entry["time_s"]) - crossing.elapsed_s)
	sights._process(0.0)
	assert_false(body.has_node(NodePath(CoopSession.BUBBLE_NAME)), "once")
	var away: float = absf(sights.spot_of(entry, crossing).x - crossing.deck_center().x)
	assert_gt(away, crossing.deck_rect().size.x, "far off the raft's side")
	assert_eq(crossing.integrity.value, 100.0)


func test_solo_nobody_remarks_on_it_under_a_danger() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 70.0)
	var sights := _sights(crossing)
	sights._process(0.0)
	var at: float = sights.passing[0]["time_s"]
	crossing.plan.events.append(CrossingBeat.create(at + 1.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST))
	CrossingRig.run(crossing, at - 2.5)
	sights._process(0.0)
	assert_false(crossing.body_of(1).has_node(NodePath(CoopSession.BUBBLE_NAME)))

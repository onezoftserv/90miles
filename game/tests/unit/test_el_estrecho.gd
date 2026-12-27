extends GutTest
## el-estrecho (crossing "The Strait", endings-progression "The ending scene"), with exactly 1 player,
## offline: how the final crossing's plan is built (the last stretch, the squall, the sharks, the
## cutter's last pass, the reef line last), the Gulf Stream for every vessel, the opening line, a lone
## rider who answers every beat crossing it, and which ending a run gets with its handwritten pages.

const K := CrossingBeat.Kind

var tuning: EstrechoTuning = EstrechoTuning.standard()
var crossing_tuning: CrossingTuning = CrossingTuning.standard()
var cutter: CutterTuning = CutterTuning.standard()


func after_each() -> void:
	WeatherManager.stop()


# A rolled final crossing of `length_s`: flotsam every 8 s from the calm start, and the reef line.
func _rolled(length_s: float) -> CrossingPlan:
	var beats: Array[RefCounted] = []
	var at: float = 8.0
	var reef: float = length_s - crossing_tuning.reef_before_end_s
	while at < reef - crossing_tuning.min_gap_s:
		beats.append(CrossingBeat.create(at, K.FLOTSAM, 3, 1))
		at += 8.0
	beats.append(CrossingBeat.create(reef, K.ROCK, -5))
	beats.append(CrossingBeat.create(reef, K.ROCK, 5))
	return CrossingPlan.create(length_s, beats)


func _first(plan: CrossingPlan, kind: CrossingBeat.Kind) -> CrossingBeat:
	for item: RefCounted in plan.events:
		if (item as CrossingBeat).kind == kind:
			return item as CrossingBeat
	return null


func test_the_data_reads() -> void:
	assert_gte(tuning.extra_s, cutter.window_s(), "the last stretch holds the cutter's whole pass")
	assert_gt(tuning.current_tiles_per_s, 0.0)
	assert_gte(tuning.min_shark_passes, 2)
	# letra-entera: the opening is pages of Spanish then English.
	assert_gte(tuning.opening.size(), 2, "Spanish then English")
	assert_eq(tuning.opening.size() % 2, 0, "in pairs")
	# papo (2026-12-12): Todos is written too.
	for kind: DataEnums.Ending in [DataEnums.Ending.SOLO, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.DEVUELTO, DataEnums.Ending.TODOS]:
		var scene := GameState.content.get_entry(&"dialogue", EndingScene.IDS[kind]) as DialogueData
		assert_not_null(scene, "the %s scene is written" % EndingScene.IDS[kind])
		if scene == null:
			continue
		assert_eq(scene.kind, DialogueData.Kind.ENDING)
		assert_eq(scene.ending, kind)
		for entry: DialogueStateData in scene.states:
			for line: DialogueLineData in entry.lines:
				# papo: a slot line has no words of its own; the companions' roles fill it.
				if not line.slot.is_empty():
					assert_true(line.text_es.is_empty(), "%s is a slot, not a page" % line.id)
					continue
				assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)


func test_only_the_final_crossing_is_the_strait() -> void:
	var plan := _rolled(120.0)
	assert_same(EstrechoPass.applied(plan, false, crossing_tuning), plan, "any other crossing is left alone")
	assert_ne(EstrechoPass.applied(plan, true, crossing_tuning).length_s, plan.length_s)


func test_the_strait_is_longer_and_holds_the_hardest_beats_in_order() -> void:
	var plan := _rolled(120.0)
	var strait := EstrechoPass.applied(plan, true, crossing_tuning)
	var rolled_reef: float = 120.0 - crossing_tuning.reef_before_end_s
	assert_almost_eq(strait.length_s, 120.0 + tuning.extra_s, 0.001, "a last stretch longer")
	# The reef line moved with the end and is still the last thing.
	var last: float = 0.0
	for item: RefCounted in strait.events:
		last = maxf(last, (item as CrossingBeat).time_s)
	var reef := 0
	for item: RefCounted in strait.events:
		var beat := item as CrossingBeat
		if beat.kind == K.ROCK:
			reef += 1
			assert_almost_eq(beat.time_s, rolled_reef + tuning.extra_s, 0.001, "the reef line comes last")
	assert_eq(reef, 2)
	assert_almost_eq(last, rolled_reef + tuning.extra_s, 0.001)
	# A squall, warned by the sky's lead, its blow clear.
	var hit := _first(strait, K.SQUALL)
	var warn := _first(strait, K.SQUALL_WARN)
	assert_not_null(hit, "a squall the sky did not bring")
	assert_not_null(warn)
	if hit != null and warn != null:
		assert_almost_eq(hit.time_s - warn.time_s, 60.0, 0.001, "warned by the sky's own lead")
		for item: RefCounted in strait.events:
			var beat := item as CrossingBeat
			if beat.kind != K.SQUALL and beat.kind != K.SQUALL_WARN:
				assert_false(beat.time_s > hit.time_s - crossing_tuning.min_gap_s and beat.time_s < hit.time_s + crossing_tuning.squall_blow_s, "the blow is clear (%s at %.1f)" % [beat.kind, beat.time_s])
	assert_gte(EstrechoPass.count_of(strait, K.SHARK_PASS), tuning.min_shark_passes, "two fins at least")
	# The cutter's last pass, in the last stretch, before the reef.
	var last_pass := CutterPass.beat_of(strait)
	assert_not_null(last_pass, "the cutter's last pass")
	if last_pass != null:
		assert_ne(last_pass.extra, CrossingBeat.CUTTER_IN_PORT)
		assert_gte(last_pass.time_s - cutter.lead_s, rolled_reef - 0.001, "in the last stretch")
		assert_lte(last_pass.time_s + cutter.sweep_s + cutter.chase_s + cutter.after_s, rolled_reef + tuning.extra_s + 0.001, "done before the reef")
	assert_eq(CrossingPlan.from_array(strait.to_array()).to_array(), strait.to_array(), "it travels")
	assert_eq(EstrechoPass.applied(plan, true, crossing_tuning).to_array(), strait.to_array(), "the same roll, the same Strait")


# A sparse roll (no flotsam, no debris, one rock) still gets its two fins: the rock first, then a new
# pass at a free time, both clear of the squall's blow and before the reef line.
func test_a_sparse_roll_still_gets_two_fins() -> void:
	var reef: float = 120.0 - crossing_tuning.reef_before_end_s
	var beats: Array[RefCounted] = []
	beats.append(CrossingBeat.create(20.0, K.ROCK, 2))
	beats.append(CrossingBeat.create(reef, K.ROCK, -5))
	beats.append(CrossingBeat.create(reef, K.ROCK, 5))
	var strait := EstrechoPass.applied(CrossingPlan.create(120.0, beats), true, crossing_tuning)
	assert_gte(EstrechoPass.count_of(strait, K.SHARK_PASS), tuning.min_shark_passes, "two fins on a sparse roll")
	var hit := _first(strait, K.SQUALL)
	for item: RefCounted in strait.events:
		var beat := item as CrossingBeat
		if beat.kind != K.SHARK_PASS:
			continue
		assert_lt(beat.time_s, reef, "before the reef line")
		assert_gte(beat.time_s, crossing_tuning.shark_lead_s)
		if hit != null:
			assert_false(beat.time_s >= hit.time_s and beat.time_s < hit.time_s + crossing_tuning.squall_blow_s, "not in the blow")
	assert_eq(CrossingPlan.from_array(strait.to_array()).to_array(), strait.to_array(), "it travels")


# A late squall the sky brought pushes the last pass back into the rolled plan, over the beats the
# fins were made from: the fins are made again outside its window.
func test_fins_stay_when_a_late_squall_moves_the_last_pass() -> void:
	var beats: Array[RefCounted] = []
	for at: float in [7.0, 14.0, 21.0, 28.0, 35.0, 42.0, 49.0, 64.0, 71.0]:
		beats.append(CrossingBeat.create(at, K.FLOTSAM, 3, 1))
	beats.append(CrossingBeat.create(15.78, K.SQUALL_WARN))
	beats.append(CrossingBeat.create(75.78, K.SQUALL))
	beats.append(CrossingBeat.create(86.0, K.ROCK, -5))
	beats.append(CrossingBeat.create(86.0, K.ROCK, 5))
	var strait := EstrechoPass.applied(CrossingPlan.create(90.0, beats), true, crossing_tuning)
	var last_pass := CutterPass.beat_of(strait)
	assert_not_null(last_pass)
	assert_gte(EstrechoPass.count_of(strait, K.SHARK_PASS), tuning.min_shark_passes, "two fins")
	if last_pass == null:
		return
	for item: RefCounted in strait.events:
		var beat := item as CrossingBeat
		if beat.kind == K.SHARK_PASS:
			assert_false(beat.time_s >= last_pass.time_s - cutter.lead_s and beat.time_s < last_pass.time_s + cutter.sweep_s + cutter.chase_s + cutter.after_s, "no fin in the cutter's window (%.1f)" % beat.time_s)
	assert_eq(EstrechoPass.applied(CrossingPlan.create(90.0, beats), true, crossing_tuning).to_array(), strait.to_array(), "the same roll, the same Strait")


func test_a_squall_the_sky_brought_is_the_only_one() -> void:
	var plan := _rolled(120.0)
	plan.events.append(CrossingBeat.create(30.0, K.SQUALL))
	var strait := EstrechoPass.applied(CrossingPlan.create(plan.length_s, plan.events), true, crossing_tuning)
	assert_eq(EstrechoPass.count_of(strait, K.SQUALL), 1)
	assert_eq(EstrechoPass.count_of(strait, K.SQUALL_WARN), 0, "the sky's warning is the sky's")


func test_the_gulf_stream_pushes_every_vessel_on_the_final_crossing() -> void:
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var strait_raft := EstrechoPass.strait_route(raft, tuning)
	assert_ne(strait_raft, raft, "a copy, never the shared route")
	assert_eq(raft.current_tiles_per_s, 0.0, "the shared route is untouched")
	assert_eq(strait_raft.current_tiles_per_s, tuning.current_tiles_per_s)
	assert_eq(strait_raft.id, raft.id)
	var stream := GameState.content.get_entry(&"routes", &"gulf_stream") as RouteData
	assert_same(EstrechoPass.strait_route(stream, tuning), stream, "a route with more current keeps its own")
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	assert_same(EstrechoPass.strait_route(swim, tuning), swim, "swimmers are not a vessel")
	# On a crossing: only once it knows it is the final one.
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	assert_false(crossing.in_strait, "a session with no island keeper has no final crossing")
	assert_eq(crossing.route.current_tiles_per_s, 0.0)
	crossing.fe.set_final(true)
	crossing.enter_strait()
	assert_true(crossing.in_strait)
	assert_eq(crossing.route.current_tiles_per_s, tuning.current_tiles_per_s)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	assert_eq(hud.current_line("es"), tuning.calm_opening[0], "the Strait says what is coming: this plan has no squall")
	# al-pasar-la-ola: one that would fall after they land is none either.
	crossing.plan.events.append(CrossingBeat.create(crossing.plan.length_s + 5.0, CrossingBeat.Kind.SQUALL))
	assert_eq(hud._opening_line(crossing, "es"), tuning.calm_opening[0])
	crossing.plan.events.append(CrossingBeat.create(30.0, CrossingBeat.Kind.SQUALL))
	crossing.plan.events.reverse()
	assert_eq(hud._opening_line(crossing, "es"), tuning.opening[0], "with one on the way it is named")
	crossing.plan.events.clear()
	CrossingRig.run(crossing, 10.0)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.STEERED, "a rider aboard cuts the push")
	assert_almost_eq(crossing.drift.offset_tiles, 10.0 * tuning.current_tiles_per_s * DriftTuning.standard().steered_factor, 0.15)


# al-pasar-la-ola: a squall that leaves no window for the last patrol keeps it in port, and then no page promises it.
func test_solo_a_patrol_in_port_is_not_promised() -> void:
	var port := CrossingBeat.create(6.0, CrossingBeat.Kind.CUTTER, 0, CrossingBeat.CUTTER_IN_PORT)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [port, CrossingRig.beat(60.0, CrossingBeat.Kind.SQUALL)])
	crossing.fe.set_final(true)
	crossing.enter_strait()
	var hud := crossing.get_node(^"Hud") as CrossingHud
	assert_eq(hud._opening_line(crossing, "es"), tuning.opening[0])
	var seen: Array[String] = []
	while crossing.elapsed_s < tuning.line_s + 3.0:
		CrossingRig.run(crossing, 0.5)
		seen.append(hud.current_line("es"))
	assert_does_not_have(seen, tuning.opening[2])
	assert_has(seen, CutterTuning.standard().in_port[0], "what is said instead")
	assert_gte(seen.count(CutterTuning.standard().in_port[0]), 7, "with the whole time of the page it stands for")


# Whoever puts to sea as the squall falls has it behind them by the time the page can be read.
func test_solo_a_squall_that_has_hit_is_not_said_to_come() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(10.0, CrossingBeat.Kind.SQUALL)])
	crossing.fe.set_final(true)
	crossing.enter_strait()
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud.set_process(false)
	var seen: Array[String] = []
	# Loose, with the call to tie themselves on the row, so the first page waits; swept off, and back on deck.
	while crossing.elapsed_s < 20.0:
		CrossingRig.run(crossing, 0.2)
		hud._process(0.2)
		if crossing.elapsed_s > 12.0 and crossing.rider_state(1) == Crossing.Rider.IN_WATER:
			crossing.bring_aboard(1)
		if crossing.elapsed_s > 10.0:
			seen.append(hud.shown_line)
	assert_does_not_have(seen, tuning.opening[0])
	assert_has(seen, tuning.calm_opening[0], "%s" % [seen])


func test_solo_answering_every_beat_crosses_the_strait() -> void:
	var strait := EstrechoPass.applied(_rolled(90.0), true, crossing_tuning)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, strait.length_s, strait.events)
	crossing.fe.set_final(true)
	crossing.enter_strait()
	var body := crossing.body_of(1)
	var hit: float = strait.squall_hit_s()
	var last_pass := CutterPass.beat_of(strait)
	assert_gte(hit, 0.0)
	assert_not_null(last_pass)
	var cut_end: float = last_pass.time_s + cutter.sweep_s if last_pass != null else -1.0
	var shooed: int = 0
	while not crossing.finished:
		var now: float = crossing.elapsed_s
		var lying_flat: bool = (now >= hit - 2.0 and now < hit + crossing_tuning.squall_blow_s) or (now >= last_pass.time_s - 2.0 and now < cut_end)
		if lying_flat and crossing.rider_state(1) == Crossing.Rider.ABOARD:
			crossing.tie(1)
		elif not lying_flat and crossing.rider_state(1) == Crossing.Rider.TIED:
			crossing.untie(1)
		for index: int in crossing.fins:
			if crossing.shoo_shark(index):
				shooed += 1
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_gte(shooed, tuning.min_shark_passes, "every fin shooed")
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED, "the last pass saw nobody")
	assert_false(crossing.result.caught)
	assert_false(crossing.integrity.broken, "the raft held")
	assert_false(body.meters.dead, "and so did the balsero")


func test_solo_ignoring_the_last_cutter_is_caught() -> void:
	var strait := EstrechoPass.applied(_rolled(90.0), true, crossing_tuning)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, strait.length_s, strait.events)
	crossing.fe.set_final(true)
	crossing.enter_strait()
	var last_pass := CutterPass.beat_of(strait)
	# Tied for the squall only, then standing for the last pass.
	var hit: float = strait.squall_hit_s()
	CrossingRig.run(crossing, hit - 1.0)
	crossing.tie(1)
	CrossingRig.run(crossing, crossing_tuning.squall_blow_s + 2.0)
	crossing.untie(1)
	CrossingRig.run(crossing, last_pass.time_s + cutter.sweep_s + cutter.chase_s + 0.5 - crossing.elapsed_s)
	assert_true(crossing.finished)
	assert_true(crossing.result.caught, "the last lancha took them")
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), "«%s»" % cutter.caught[0])


func test_the_coast_warning_is_not_said_on_the_final_crossing() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(40.0, K.CUTTER, 0, CrossingBeat.Side.EAST)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 80.0, beats)
	crossing.fe.set_final(true)
	crossing.enter_strait()
	CrossingRig.run(crossing, tuning.line_s + 0.5)
	assert_eq(crossing.cutter.line_for(crossing, "es"), "", "the Strait's opening already named the last pass")


# --- the ending ------------------------------------------------------------------------------------

func test_the_ending_is_picked_in_the_designs_order() -> void:
	assert_eq(EndingScene.pick(false, true, 0), DataEnums.Ending.DEVUELTO, "devuelto first")
	assert_eq(EndingScene.pick(true, false, 1), DataEnums.Ending.SOLO, "one survivor")
	assert_eq(EndingScene.pick(true, false, 3), DataEnums.Ending.LOS_QUE_LLEGAMOS)
	assert_eq(EndingScene.pick(false, false, 1), EndingScene.NONE, "a lost run has no ending scene")
	assert_eq(EndingScene.pick(true, false, 0), EndingScene.NONE)


func test_the_scene_is_its_pages_title_first() -> void:
	var solo := EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es")
	assert_gte(solo.size(), 3)
	assert_eq(solo[0]["text"], "Solo.", "the title first")
	assert_eq(solo[0]["header"], "")
	var english := EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "en")
	assert_eq(english.size(), solo.size())
	assert_ne(english[1]["text"], solo[1]["text"])
	assert_eq(EndingScene.pages(EndingScene.NONE, GameState.content, "es"), [] as Array[Dictionary])
	# papo (2026-12-12): Todos is written; with no companion its beach slot adds nothing.
	assert_eq(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "es")[0]["text"], "Todos.")
	# la-cuenta: with nobody lost the chair line is not set either; the slots are no pages by themselves.
	# los-finales (2026-12-13): 3 -> 4, the piling line ("Pisamos arena...") is on every landing card.
	assert_eq(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es").size(), 4, "the empty chair slot is no page by itself")


func test_a_returned_party_has_no_arrival_lines() -> void:
	var made := RunSummary.new()
	made.entries.append({"name": "Yo", "dead": false, "cause": &"", "line": "Llegó en una balsa.", "line_id": &"x", "peer": 1, "route": "Balsa", "route_id": &"raft"})
	EndingScene.fill(made, true, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.DEVUELTO)
	assert_eq(made.ending_pages[0]["text"], "Devuelto.")
	assert_eq(made.entries[0]["line"], "")
	assert_false(made.entries[0].has("route"))
	assert_eq(SummaryScreen.heading_for(made, 1), SummaryScreen.RETURNED_HEADING)

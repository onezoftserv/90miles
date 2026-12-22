extends GutTest
## lo-que-dice-la-mar: what the crossing and the routes tell the player is what the code does. The
## numbers and the words, with no island: the tow and the motor on the crossings the game really
## rolls, the calls that fit each vessel, the hints of the routes, and the small rules of the sea
## that a line on the screen promises. The parts that need a run are in the _solo file, the ones
## that need a second player in the _net file.

const SEEDS: int = 25
## The floor of every tow and of the outboard.
const FLOOR_S: float = 20.0

var tuning: CrossingTuning = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	tuning = CrossingTuning.standard()


func after_each() -> void:
	NetManager.leave()
	WeatherManager.stop()


# --- the tow and the motor -------------------------------------------------------------------------

## Every tow the game sells, as [its name, its share, its floor, the journey's islands it is sold on].
func _tows() -> Array[Array]:
	var yoyo := BoatmanData.of(&"yoyo")
	var smugglers := SmugglersData.of(&"lancheros")
	var owners := SmugglersData.of(&"lancheros_del_fardo")
	var last: int = Journey.island_count()
	return [
		["Yoyo", yoyo.tow_cut, yoyo.tow_min_left_s, 4, 4],
		["los lancheros", smugglers.tow_cut, smugglers.tow_min_left_s, 3, last],
		["los del fardo", owners.tow_cut, owners.tow_min_left_s, 2, last],
		["the motor", MotorPush.share([&"raft_fuera_borda"] as Array[StringName]), tuning.motor_min_left_s, 1, last],
	]


func _cut(plan: CrossingPlan, tow: Array) -> CrossingPlan:
	return LancheroTow.towed(plan, tow[1], tow[2], tuning.min_gap_s, tuning.squall_blow_s, tuning.hazard_lead_s)


func _beats(plan: CrossingPlan) -> Array[CrossingBeat]:
	var list: Array[CrossingBeat] = []
	for item: RefCounted in plan.events:
		list.append(item as CrossingBeat)
	return list


## What went wrong with a cut plan, or "": the rules a rolled plan keeps, and the squall's own time.
func _fault(before: CrossingPlan, after: CrossingPlan) -> String:
	if after.squall_hit_s() != before.squall_hit_s():
		return "the sky's squall was moved"
	var reef: int = 0
	var at: Array[float] = []
	for beat: CrossingBeat in _beats(after):
		if beat.kind == CrossingBeat.Kind.SQUALL_WARN or beat.kind == CrossingBeat.Kind.SQUALL:
			continue
		if beat.time_s < tuning.hazard_lead_s - 0.001:
			return "a beat at %.1f s, before a rider can be warned" % beat.time_s
		if beat.kind == CrossingBeat.Kind.ROCK and is_equal_approx(beat.time_s, after.length_s - tuning.reef_before_end_s):
			reef += 1
			continue
		if not at.has(beat.time_s):
			at.append(beat.time_s)
	if reef != 2:
		return "%d rocks in the reef line" % reef
	at.append(after.length_s - tuning.reef_before_end_s)
	at.sort()
	for index: int in range(1, at.size()):
		if at[index] - at[index - 1] < tuning.min_gap_s - 0.001:
			return "two beats %.1f s apart" % (at[index] - at[index - 1])
	return ""


func test_every_tow_really_shortens_every_crossing_it_is_sold_for() -> void:
	var routes: Array[StringName] = GameState.content.list_ids(&"routes")
	var whole: Array[String] = []
	var faults: Array[String] = []
	for tow: Array in _tows():
		for left: int in range(tow[3], int(tow[4]) + 1):
			for id: StringName in routes:
				for seed_value: int in range(1, SEEDS + 1):
					var plan := CrossingRig.rolled(id, left, seed_value)
					var cut := _cut(plan, tow)
					var share: float = plan.length_s * (1.0 - tow[1])
					var row: String = "%s, %s from island %d, seed %d: %.1f s to %.1f s" % [tow[0], id, left, seed_value, plan.length_s, cut.length_s]
					if not is_equal_approx(cut.length_s, maxf(share, FLOOR_S)):
						whole.append(row)
					var fault: String = _fault(plan, cut)
					if not fault.is_empty():
						faults.append("%s: %s" % [row, fault])
	assert_eq(whole.size(), 0, "crossings not cut to their share, or to the floor: %s" % [whole.slice(0, 5)])
	assert_eq(faults.size(), 0, "cut crossings that break a rule of the sea: %s" % [faults.slice(0, 5)])


func test_a_towed_last_crossing_is_still_the_strait() -> void:
	var estrecho := EstrechoTuning.standard()
	var last: int = Journey.island_count()
	for tow: Array in _tows():
		if tow[4] < last:
			continue
		for seed_value: int in range(1, SEEDS + 1):
			var cut := _cut(CrossingRig.rolled(&"raft", last, seed_value), tow)
			var strait := EstrechoPass.applied(cut, true, tuning)
			var row: String = "%s, seed %d" % [tow[0], seed_value]
			assert_almost_eq(strait.length_s, cut.length_s + estrecho.extra_s, 0.001, "%s: the last stretch is on top of the tow" % row)
			assert_gte(EstrechoPass.count_of(strait, CrossingBeat.Kind.SHARK_PASS), estrecho.min_shark_passes, "%s: her sharks" % row)
			for beat: CrossingBeat in _beats(strait):
				assert_true(beat.kind == CrossingBeat.Kind.SQUALL_WARN or beat.time_s >= tuning.hazard_lead_s, "%s: every beat can be warned of (%.1f s)" % [row, beat.time_s])


func test_a_towed_crossing_keeps_the_skys_squall_and_its_reef_line() -> void:
	# A squall called when the riders put to sea hits at its own time, tow or no tow: the crossing is
	# cut from 40 to 120 s and the squall lands anywhere in it.
	var faults: Array[String] = []
	for length: int in range(40, 121, 4):
		for hit: int in range(6, length, 5):
			var beats: Array[RefCounted] = [CrossingBeat.create(float(hit), CrossingBeat.Kind.SQUALL)]
			for at: int in range(7, length - 8, 4):
				beats.append(CrossingBeat.create(float(at), CrossingBeat.Kind.DEBRIS, 1))
			for lane: int in [-4, 6]:
				beats.append(CrossingBeat.create(length - tuning.reef_before_end_s, CrossingBeat.Kind.ROCK, lane))
			var plan := CrossingPlan.create(float(length), beats)
			for tow: Array in _tows():
				var cut := _cut(plan, tow)
				var fault: String = _fault(plan, cut)
				for beat: CrossingBeat in _beats(cut):
					if beat.kind == CrossingBeat.Kind.DEBRIS and beat.time_s > hit - tuning.min_gap_s and beat.time_s < hit + tuning.squall_blow_s:
						fault = "debris at %.1f s inside the blow" % beat.time_s
				if not fault.is_empty():
					faults.append("%s, %d s, squall at %d s: %s" % [tow[0], length, hit, fault])
	assert_eq(faults.size(), 0, "%s" % [faults.slice(0, 5)])


func test_a_crossing_already_at_the_floor_loses_its_worst_beat() -> void:
	var short := CrossingPlan.create(FLOOR_S, [
		CrossingBeat.create(8.0, CrossingBeat.Kind.SHARK_PASS, 0, 1),
		CrossingBeat.create(12.0, CrossingBeat.Kind.DEBRIS, 1),
		CrossingBeat.create(16.0, CrossingBeat.Kind.ROCK, 5),
	] as Array[RefCounted])
	for tow: Array in _tows():
		assert_eq(tow[2], FLOOR_S, "%s: the same floor everywhere" % tow[0])
		var cut := _cut(short, tow)
		assert_eq(cut.length_s, FLOOR_S, "%s: nothing left to cut" % tow[0])
		assert_eq(_beats(cut).map(func(beat: CrossingBeat) -> int: return beat.kind), [CrossingBeat.Kind.DEBRIS, CrossingBeat.Kind.ROCK], "%s: the shark goes" % tow[0])

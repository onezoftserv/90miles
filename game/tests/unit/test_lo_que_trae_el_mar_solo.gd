extends GutTest
## lo-que-trae-el-mar with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell: what is said of a castaway, of a thing that floats by and by the fisherman is the plain line in the
## first run, then a way this player has not read, over several runs of one profile, and stays while it shows.

const K := CrossingBeat.Kind
const CASTAWAY: StringName = &"naufrago"
const OTHERS: StringName = &"otra_balsa"

var rig: PeopleRig
var shell: GameShell


func before_each() -> void:
	rig = PeopleRig.new(self, "test_lo_que_trae_el_mar_solo")
	rig.before()


func after_each() -> void:
	rig.after()


func _end_run() -> void:
	RecuerdosKeeper.of(shell.session).close_run(RunSummary.new())
	shell.free()
	shell = null


# A crossing of a new run whose plan holds encounter `id` at 40 s in lane 3.
func _crossing_with(id: StringName) -> Crossing:
	shell = rig.shell()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")
	var beats: Array[RefCounted] = [CrossingBeat.create(40.0, K.FLOTSAM, 3, CrossingTuning.standard().flotsam_items.find(id))]
	return CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 60.0, beats)


func _row(crossing: Crossing, locale: String = "es") -> String:
	return (crossing.get_node(^"Hud") as CrossingHud).current_line(locale)


func test_solo_every_castaway_is_told_in_other_words_until_all_were_read() -> void:
	var ways: PackedStringArray = EncounterTuning.of(CrossingTuning.standard(), CASTAWAY).taken_line
	assert_eq(LineWays.count(ways), 3)
	for run: int in 4:
		var crossing := _crossing_with(CASTAWAY)
		CrossingRig.run(crossing, 39.0)
		assert_true(crossing.take_flotsam(0, 1))
		var at: int = (run % 3) * 2
		assert_eq(_row(crossing), ways[at], "run %d" % (run + 1))
		assert_eq(_row(crossing, "en"), ways[at + 1], "the same one in English")
		CrossingRig.run(crossing, 2.0)
		assert_eq(_row(crossing), ways[at], "the same words while it shows")
		_end_run()


func test_solo_the_other_raft_is_remembered_apart_by_what_the_run_did_to_them() -> void:
	var tuning := EncounterTuning.of(CrossingTuning.standard(), OTHERS)
	var seen: Array[String] = []
	for robbed: bool in [false, true, false, true]:
		var crossing := _crossing_with(OTHERS)
		if robbed:
			shell.session.run_record.set_flag(&"balseros_robados")
		var met := crossing.encounter_of(OTHERS)
		crossing.elapsed_s = 40.0 - crossing.tuning.hazard_lead_s + 0.1
		seen.append(met.line_for(crossing, "es"))
		_end_run()
	var robbed_mood: EncounterMood = tuning.moods[0]
	assert_eq(robbed_mood.flag, &"balseros_robados")
	assert_eq(seen, [tuning.sight_line[0], robbed_mood.sight_line[0], tuning.sight_line[2], robbed_mood.sight_line[2]] as Array[String])


func test_solo_what_floats_by_is_remarked_on_in_other_words_the_next_run() -> void:
	var said: Array[String] = []
	var ids: Array[StringName] = []
	var ways: PackedStringArray = []
	for run: int in 2:
		shell = rig.shell()
		var crossing := CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 70.0, [] as Array[RefCounted])
		var sights := crossing.get_node(^"Sights") as CrossingSights
		sights._process(0.0)
		var entry: Dictionary = sights.passing[0]
		CrossingRig.run(crossing, float(entry["time_s"]) - sights.table.speak_before_s + 0.2 - crossing.elapsed_s)
		sights._process(0.0)
		var bubble := crossing.body_of(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		assert_not_null(bubble)
		if bubble != null:
			said.append(bubble.text)
		ids.append((entry["sight"] as SeaSightData).id)
		ways = (entry["sight"] as SeaSightData).line
		_end_run()
	assert_eq(ids[0], ids[1], "the same seed, the same thing")
	assert_eq(said, [ways[0], ways[2]] as Array[String])


func test_solo_the_fisherman_says_both_his_pages_the_same_way() -> void:
	var strait: EstrechoTuning = EstrechoTuning.standard()
	var ways: Array[PackedStringArray] = [strait.fisherman_pages]
	ways.append_array(strait.fisherman_more)
	for run: int in 2:
		shell = rig.shell()
		var crossing := CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 140.0, [CrossingRig.beat(100.0, K.FISHERMAN)] as Array[RefCounted])
		crossing.fe.set_final(true)
		crossing.enter_strait()
		crossing.set_physics_process(false)
		crossing.elapsed_s = 101.0
		assert_eq(_row(crossing), ways[run][0], "his line thrown, run %d" % (run + 1))
		crossing.elapsed_s = 105.0
		assert_eq(_row(crossing), ways[run][2], "he lets go")
		_end_run()

extends GutTest
## el-megafono (audio "The cutter's engine", "The cutter's loudhailer", "The cutter's siren", "The
## cutter's sound never changes the crossing"), with exactly 1 player, offline: what CutterSwell reads
## from a pass (the motor's level through the call, the sweep, the chase and the fade; the loudhailer
## lines counted as line_for shows them; the spot; the side), and RunSounds playing it on a crossing
## of its own with a recorder of its own, whose repeat guard runs on the crossing's clock.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const K := CrossingBeat.Kind
const WEST: int = CrossingBeat.Side.WEST
const EAST: int = CrossingBeat.Side.EAST
const AT_S: float = 20.0

var tuning: CutterTuning = CutterTuning.standard()
var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
var recorder: Node = null
var sounds: RunSounds = null
var played: Array[StringName] = []
var placed: Array[float] = []
## The pitch of each arrival tune placed (the tired one).
var pitches: Array[float] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	played.clear()
	placed.clear()
	pitches.clear()


func after_each() -> void:
	for node: Node in [sounds, recorder]:
		if is_instance_valid(node):
			remove_child(node)
			node.free()
	sounds = null
	recorder = null
	WeatherManager.stop()
	NetManager.leave()


func _cutter(at_s: float, side: int) -> Array[RefCounted]:
	var beats: Array[RefCounted] = [CrossingBeat.create(at_s, K.CUTTER, 0, side)]
	return beats


func _crossing(side: int = EAST, length_s: float = 60.0) -> Crossing:
	return CrossingRig.make(self, &"raft", 1, 100.0, length_s, _cutter(AT_S, side))


# `body` stands at the `side` edge of the shared deck, on its paddle, holding it.
func _paddle_toward(crossing: Crossing, body: PlayerBody, side: int) -> void:
	var deck := crossing.deck_rect()
	var x: float = deck.end.x - 4.0 if side == CrossingSteer.EAST else deck.position.x + 4.0
	body.global_position = Vector2(x, deck.get_center().y)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)


# RunSounds on the crossing's session as player 1, into a recorder of its own on the crossing's clock.
func _listen(crossing: Crossing) -> void:
	recorder = MANAGER_SCRIPT.new()
	add_child(recorder)
	recorder.set(&"clock", func() -> float: return crossing.elapsed_s)
	recorder.sfx_played.connect(func(id: StringName) -> void: played.append(id))
	recorder.sfx_placed.connect(func(id: StringName, _db: float, pan: float, pitch: float) -> void:
		if id == &"loudhailer" or id == &"cutter_siren":
			placed.append(pan)
		elif id == &"arrival":
			pitches.append(pitch))
	sounds = RunSounds.new()
	sounds.audio = recorder
	add_child(sounds)
	sounds.bind(crossing.get_parent() as CoopSession, CoopSession.HOST_ID)


func _count(id: StringName) -> int:
	return played.count(id)


# la-ultima-lectura: what comes out of it is on the row in quotation marks.
func _is_loudhailer(line: String) -> bool:
	var words: String = line.trim_prefix("«").trim_suffix("»")
	return line == "«%s»" % words and (tuning.loudhailer + tuning.chase_hail + tuning.caught).has(words)


# One step of the crossing, then of the sound when it listens.
func _tick(crossing: Crossing) -> void:
	CrossingRig.run(crossing, CrossingRig.STEP_S)
	if sounds != null:
		sounds.step(CrossingRig.STEP_S)


# --- the motor ---------------------------------------------------------------------------------------

func test_no_cutter_and_a_cutter_in_port_are_silent() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	assert_eq(CutterSwell.level(crossing, bank), 0.0, "no cutter beat")
	assert_eq(CutterSwell.hails(crossing), 0)
	assert_false(CutterSwell.spotted(crossing))
	assert_eq(CutterSwell.pan(crossing, bank), 0.0)
	var beats: Array[RefCounted] = [CrossingBeat.create(AT_S, K.CUTTER, 0, CrossingBeat.CUTTER_IN_PORT)]
	crossing.plan = CrossingPlan.create(60.0, beats)
	crossing.elapsed_s = AT_S + 1.0
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.IN_PORT)
	assert_eq(CutterSwell.level(crossing, bank), 0.0, "a squall kept it in port")
	assert_eq(CutterSwell.hails(crossing), 0, "its line is the riders'")
	assert_eq(CutterSwell.level(null, bank), 0.0)


func test_away_it_is_silent_and_through_the_call_it_rises_steadily_in_db() -> void:
	var crossing := _crossing()
	var called_at: float = AT_S - tuning.lead_s
	crossing.elapsed_s = called_at - 1.0
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.AWAY)
	assert_eq(CutterSwell.level(crossing, bank), 0.0, "not here yet")
	var last: float = 0.0
	for share: float in [0.0, 0.25, 0.5, 0.75, 0.99]:
		crossing.elapsed_s = called_at + share * tuning.lead_s
		assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.CALLED)
		var expected: float = db_to_linear(lerpf(bank.motor_low_db, bank.motor_high_db, share))
		assert_almost_eq(CutterSwell.level(crossing, bank), expected, 0.0001, "%.2f of the call" % share)
		assert_gt(CutterSwell.level(crossing, bank), last, "louder as it comes")
		last = CutterSwell.level(crossing, bank)
	crossing.elapsed_s = AT_S
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.SWEEP)
	assert_eq(CutterSwell.level(crossing, bank), db_to_linear(bank.motor_high_db), "high as the sweep comes")


func test_the_sweep_the_chase_and_the_ram_hold_it_high() -> void:
	var crossing := _crossing()
	var high: float = db_to_linear(bank.motor_high_db)
	crossing.elapsed_s = AT_S + 1.0
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.SWEEP)
	assert_eq(CutterSwell.level(crossing, bank), high)
	crossing.cutter.spotted_at_s = AT_S + 1.0
	crossing.elapsed_s = AT_S + 2.0
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.CHASE)
	assert_eq(CutterSwell.level(crossing, bank), high)
	crossing.cutter.outcome = CrossingCutter.Outcome.CAUGHT
	crossing.cutter.outcome_at_s = AT_S + 1.0 + tuning.chase_s
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.CAUGHT)
	assert_eq(CutterSwell.level(crossing, bank), high)


func test_after_a_pass_or_a_loss_it_fades_over_the_banks_seconds() -> void:
	var crossing := _crossing()
	var high: float = db_to_linear(bank.motor_high_db)
	assert_gt(bank.cutter_fade_s, 0.0)
	for how: CrossingCutter.Outcome in [CrossingCutter.Outcome.PASSED, CrossingCutter.Outcome.LOST]:
		var since: float = AT_S + tuning.sweep_s
		crossing.cutter.outcome = how
		crossing.cutter.outcome_at_s = since
		crossing.elapsed_s = since
		assert_almost_eq(CutterSwell.level(crossing, bank), high, 0.0001, "high as it ends")
		crossing.elapsed_s = since + bank.cutter_fade_s * 0.5
		assert_almost_eq(CutterSwell.level(crossing, bank), high * 0.5, 0.0001, "half way")
		crossing.elapsed_s = since + bank.cutter_fade_s
		assert_eq(CutterSwell.level(crossing, bank), 0.0, "gone")
		crossing.elapsed_s = since + bank.cutter_fade_s * 3.0
		assert_eq(CutterSwell.level(crossing, bank), 0.0)
	# A client whose pass ran out before the host's outcome lands fades from the sweep's end.
	crossing.cutter.outcome = CrossingCutter.Outcome.NONE
	crossing.cutter.outcome_at_s = -1.0
	crossing.elapsed_s = AT_S + tuning.sweep_s + bank.cutter_fade_s * 0.25
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.PASSED)
	assert_almost_eq(CutterSwell.level(crossing, bank), high * 0.75, 0.0001)


func test_it_is_heard_from_its_side() -> void:
	var east := _crossing(EAST)
	assert_almost_eq(CutterSwell.pan(east, bank), bank.cutter_pan, 0.0001, "east is right")
	var west := _crossing(WEST)
	assert_almost_eq(CutterSwell.pan(west, bank), -bank.cutter_pan, 0.0001, "west is left")
	assert_gt(bank.cutter_pan, 0.0)
	assert_lte(bank.cutter_pan, 1.0)


# --- the loudhailer and the siren ------------------------------------------------------------------

# The number of loudhailer lines line_for has shown, step by step over the crossing until it ends or
# `seconds` pass, checking CutterSwell.hails against it every step. Returns the count.
func _count_lines(crossing: Crossing, seconds: float, before_step: Callable = Callable()) -> int:
	var shown: int = 0
	var last_line: String = crossing.cutter.line_for(crossing, "es")
	for step: int in roundi(seconds / CrossingRig.STEP_S):
		if before_step.is_valid():
			before_step.call()
		_tick(crossing)
		if crossing.finished:
			break
		var line: String = crossing.cutter.line_for(crossing, "es")
		if line != last_line and _is_loudhailer(line):
			shown += 1
		last_line = line
		assert_eq(CutterSwell.hails(crossing), shown, "at %.1f s (%s)" % [crossing.elapsed_s, line])
		if CutterSwell.hails(crossing) != shown:
			break
	return shown


func test_tied_down_the_hails_are_the_sweep_lines_and_no_siren() -> void:
	var crossing := _crossing(EAST)
	crossing.tie(1)
	var shown: int = _count_lines(crossing, AT_S + tuning.sweep_s + 3.0)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED)
	var expected: int = ceili((tuning.lead_s + tuning.sweep_s - tuning.line_s) / tuning.line_s)
	assert_eq(shown, expected, "one line each %.0f s from the call's end to the sweep's" % tuning.line_s)
	assert_eq(CutterSwell.hails(crossing), expected)
	assert_false(CutterSwell.spotted(crossing), "never spotted")
	assert_eq(crossing.cutter.line_for(crossing, "es"), tuning.passed[0], "the riders' own word, not a hail")


func test_standing_the_hails_stop_at_the_spot_and_the_chase_adds_its_own() -> void:
	var crossing := _crossing(WEST)
	var shown: int = _count_lines(crossing, AT_S + tuning.sweep_s + tuning.chase_s)
	assert_true(crossing.finished, "rammed")
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT)
	var spot: float = crossing.cutter.spotted_at_s
	assert_gte(spot, AT_S)
	var first: float = AT_S - tuning.lead_s + tuning.line_s
	var sweep_lines: int = ceili((spot - first) / tuning.line_s)
	assert_eq(shown, sweep_lines + 1, "the lines before the spot and the chase's hail")
	assert_eq(CutterSwell.hails(crossing), sweep_lines + 1, "still counted on the finished crossing")
	assert_true(CutterSwell.spotted(crossing))
	assert_eq(crossing.cutter.line_for(crossing, "es"), "«%s»" % tuning.caught[0], "the arrest line shows once rammed")


func test_spotted_then_lost_in_the_dark_hails_the_chase_once() -> void:
	var crossing := _crossing(EAST)
	var body := crossing.body_of(1)
	# A box the step's callable can write through.
	var paddling: Dictionary[String, bool] = {"on": false}
	var shown: int = _count_lines(crossing, AT_S + tuning.sweep_s + tuning.chase_s + 2.0, func() -> void:
		if not paddling["on"] and crossing.cutter.spotted_at_s >= 0.0:
			paddling["on"] = true
			_paddle_toward(crossing, body, CrossingSteer.WEST))
	body.intent = MoveIntent.new()
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.LOST, "it lost the raft in the dark")
	assert_false(crossing.finished)
	var first: float = AT_S - tuning.lead_s + tuning.line_s
	assert_eq(shown, ceili((crossing.cutter.spotted_at_s - first) / tuning.line_s) + 1)
	assert_eq(crossing.cutter.line_for(crossing, "es"), "", "its lines are over")


# --- RunSounds -------------------------------------------------------------------------------------

func test_solo_ignoring_it_runs_the_engine_hails_the_siren_once_and_the_arrest_not_the_arrival() -> void:
	var crossing := _crossing(WEST)
	_listen(crossing)
	var ended: Array[CrossingResult] = []
	crossing.ended.connect(func(result: CrossingResult) -> void: ended.append(result))
	var motor_in_sweep: float = 0.0
	var pan_in_sweep: float = 0.0
	var quiet_before_call: bool = true
	var hails_before_ram: int = 0
	for step: int in roundi((AT_S + tuning.sweep_s + tuning.chase_s) / CrossingRig.STEP_S):
		_tick(crossing)
		if crossing.finished:
			break
		hails_before_ram = CutterSwell.hails(crossing)
		var phase: CrossingCutter.Phase = crossing.cutter.phase(crossing)
		if phase == CrossingCutter.Phase.AWAY:
			quiet_before_call = quiet_before_call and recorder.loop_target(&"patrol_motor") == 0.0
		elif phase == CrossingCutter.Phase.SWEEP:
			motor_in_sweep = recorder.loop_target(&"patrol_motor")
			pan_in_sweep = recorder.loop_pan(&"patrol_motor")
	assert_true(quiet_before_call, "no motor before the call")
	assert_almost_eq(motor_in_sweep, db_to_linear(bank.motor_high_db), 0.0001, "the engine high in the sweep")
	assert_almost_eq(pan_in_sweep, -bank.cutter_pan, 0.0001, "heard from the west")
	assert_eq(ended.size(), 1)
	assert_true(not ended.is_empty() and ended[0].caught)
	assert_eq(_count(&"cutter_siren"), 1, "the siren once, at the spot")
	assert_eq(_count(&"loudhailer"), hails_before_ram + 1, "every line it called, and the arrest")
	assert_eq(_count(&"ram_crunch"), 1, "its bow meets the raft (2026-12-22, change la-balsa-suena)")
	assert_eq(_count(&"arrival"), 0, "a captive has not arrived")
	for pan: float in placed:
		assert_almost_eq(pan, -bank.cutter_pan, 0.0001, "every call from its side")
	sounds.step(0.0)
	assert_eq(recorder.loop_target(&"patrol_motor"), 0.0, "the motor stops with the crossing")


func test_solo_tied_down_hears_the_sweep_no_siren_and_the_motor_fades() -> void:
	var crossing := _crossing(EAST)
	crossing.tie(1)
	_listen(crossing)
	var high: float = db_to_linear(bank.motor_high_db)
	while not crossing.finished and crossing.cutter.outcome == CrossingCutter.Outcome.NONE:
		_tick(crossing)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED)
	assert_almost_eq(recorder.loop_target(&"patrol_motor"), high, 0.0001, "high as the light passes")
	for step: int in roundi(bank.cutter_fade_s * 0.5 / CrossingRig.STEP_S):
		_tick(crossing)
	assert_almost_eq(recorder.loop_target(&"patrol_motor"), high * 0.5, 0.03, "fading")
	for step: int in roundi(bank.cutter_fade_s * 0.5 / CrossingRig.STEP_S) + 2:
		_tick(crossing)
	assert_eq(recorder.loop_target(&"patrol_motor"), 0.0, "gone")
	assert_eq(_count(&"cutter_siren"), 0, "never spotted")
	assert_eq(_count(&"loudhailer"), CutterSwell.hails(crossing), "each sweep line once")
	assert_gt(_count(&"loudhailer"), 0)
	assert_eq(recorder.loop_pan(&"patrol_motor"), 0.0, "back to the centre once it is quiet")


func test_a_pass_first_heard_mid_sweep_plays_nothing_old() -> void:
	var crossing := _crossing(EAST)
	crossing.tie(1)
	CrossingRig.run(crossing, AT_S + 0.5)
	assert_gt(CutterSwell.hails(crossing), 1, "lines already called")
	_listen(crossing)
	assert_eq(_count(&"loudhailer"), 0, "a crossing first heard only seeds")
	var before: int = CutterSwell.hails(crossing)
	while CutterSwell.hails(crossing) == before:
		_tick(crossing)
	assert_eq(_count(&"loudhailer"), 1, "the next line plays")


func test_a_riders_own_lines_never_play_the_loudhailer() -> void:
	var crossing := _crossing(EAST)
	crossing.tie(1)
	_listen(crossing)
	# Through the start's warning and the riders' call, until the first loudhailer line.
	var first: float = AT_S - tuning.lead_s + tuning.line_s
	while crossing.elapsed_s < first - CrossingRig.STEP_S - 0.001:
		_tick(crossing)
	assert_false(_is_loudhailer(crossing.cutter.line_for(crossing, "es")), "the riders' call")
	assert_eq(_count(&"loudhailer"), 0)
	_tick(crossing)
	_tick(crossing)
	assert_true(_is_loudhailer(crossing.cutter.line_for(crossing, "es")), "the first hail")
	assert_eq(_count(&"loudhailer"), 1)


# --- the simulation ------------------------------------------------------------------------------

# The crossing and its rider each step, standing until the ram.
func _run_pass(with_sound: bool) -> Array:
	var crossing := _crossing(WEST)
	if with_sound:
		_listen(crossing)
	var frames: Array = []
	for step: int in roundi((AT_S + tuning.sweep_s + tuning.chase_s) / CrossingRig.STEP_S):
		_tick(crossing)
		var body := crossing.body_of(1)
		frames.append([crossing.elapsed_s, crossing.cutter.to_array(), crossing.finished, crossing.rider_state(1), body.global_position, body.captive, body.meters.health, body.meters.thirst, crossing.integrity.value])
		if crossing.finished:
			break
	if with_sound:
		for node: Node in [sounds, recorder]:
			remove_child(node)
			node.free()
		sounds = null
		recorder = null
	var session := crossing.get_parent() as CoopSession
	remove_child(session)
	session.free()
	return frames


func test_the_sound_never_changes_the_pass() -> void:
	var quiet: Array = _run_pass(false)
	var heard: Array = _run_pass(true)
	assert_eq(heard.size(), quiet.size(), "the same number of steps")
	assert_gt(quiet.size(), 0)
	for index: int in mini(quiet.size(), heard.size()):
		if heard[index] != quiet[index]:
			fail_test("step %d differs: %s against %s" % [index, heard[index], quiet[index]])
			return
	assert_true(quiet[quiet.size() - 1][2], "both runs end in the ram")
	assert_eq(played.count(&"cutter_siren"), 1, "and the sound run heard it")


# 2026-12-22, change la-balsa-suena.
func test_a_party_carried_past_its_island_lands_to_a_tired_tune() -> void:
	var crossing := _crossing(WEST)
	_listen(crossing)
	var route: RouteData = crossing.route
	for past: bool in [false, true]:
		var result := CrossingResult.new()
		result.riders = {1: {"dead": false}} as Dictionary[int, Dictionary]
		result.drift_offset_tiles = float(route.overshoot_tiles) if past else 0.0
		crossing.elapsed_s += 5.0
		sounds._on_crossing_ended(result, route)
	assert_eq(_count(&"arrival"), 2, "both are ashore")
	assert_eq(pitches, [RunSounds.OVERSHOT_PITCH] as Array[float], "one of them lower")

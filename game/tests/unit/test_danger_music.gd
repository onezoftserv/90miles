extends GutTest
## danger-music (specs/danger-music "The danger state holds", "The patrol layer follows the boat in
## steps", "Music numbers are data", "A missing stem is silent"): the pure rules, with no run.

var tuning: DangerMusicTuning


func before_each() -> void:
	tuning = load(DangerMusicTuning.STANDARD_PATH) as DangerMusicTuning
	AudioManager.stop_loops()


func after_each() -> void:
	AudioManager.stop_loops()


func _run(state: DangerState, threat: bool, seconds: float) -> void:
	for i: int in roundi(seconds * 10.0):
		state.step(threat, 0.1, tuning)


# --- data --------------------------------------------------------------------------------------------

func test_the_tuning_loads_with_no_problems() -> void:
	assert_not_null(tuning)
	assert_eq(tuning.problems(), PackedStringArray())
	assert_lt(tuning.engage_tiles, tuning.disengage_tiles, "leaving takes a wider reach than entering")
	assert_gt(tuning.calm_after_s, tuning.enter_after_s, "the danger ends slower than it starts")


func test_every_listed_state_is_a_real_state_of_a_real_behaviour() -> void:
	# 2026-12-27, change con-otra-melodia: and those of a creature at sea that waits to bite again.
	for key: StringName in tuning.near_states + tuning.water_states + tuning.island_states:
		var parts: PackedStringArray = String(key).split(".")
		assert_eq(parts.size(), 2, key)
		assert_true(CreatureData.Behavior.has(parts[0]), "%s names a behaviour" % key)
		var brain := CreatureBrain.for_behavior(CreatureData.Behavior[parts[0]] as CreatureData.Behavior)
		assert_not_null(brain, "%s has a brain" % key)
		if brain != null:
			assert_true(brain.names().has(StringName(parts[1])), "%s names one of its states" % key)


func test_warnings_are_not_threats() -> void:
	# The raid gathered at its nest and the boat on its lap or on the horizon are warnings, with
	# their own cues: the danger stem is for a threat that is engaged.
	for calm: StringName in [&"NIGHT_RAID.GATHER", &"NIGHT_RAID.RETREAT", &"PATROL_ROUTE.LAP", &"PATROL_ROUTE.HORIZON", &"PATROL_ROUTE.AWAY", &"SEARCH_CAPTURE.RETURN", &"NIGHT_THIEF.WANDER"]:
		assert_false(tuning.near_states.has(calm) or tuning.island_states.has(calm), calm)


func test_a_bad_table_is_named() -> void:
	var bad := DangerMusicTuning.new()
	bad.near_states = [&"NOT_A_BEHAVIOUR.CHASE", &"NIGHT_RAID"]
	bad.disengage_tiles = bad.engage_tiles - 1.0
	bad.patrol_far_tiles = bad.patrol_near_tiles
	var problems: String = "\n".join(bad.problems())
	assert_string_contains(problems, "NOT_A_BEHAVIOUR.CHASE")
	assert_string_contains(problems, "NIGHT_RAID is not")
	assert_string_contains(problems, "disengage_tiles")
	assert_string_contains(problems, "patrol_far_tiles")


func test_the_stems_are_loops_of_the_sound_bank() -> void:
	assert_true(AudioManager.has_loop(tuning.danger_id), "the danger stem")
	assert_true(AudioManager.has_loop(tuning.patrol_id), "the patrol layer")
	assert_eq(tuning.boss_id, &"music_boss")
	# 2026-12-22, change la-vitrola: the night's song left this table for Vitrola's, and the turns decide.
	var turns: Array[int] = []
	for id: StringName in [tuning.patrol_id, tuning.danger_id, tuning.boss_id]:
		turns.append(AudioManager.bank.entry(id).turn)
	assert_true(turns[0] < turns[1] and turns[1] < turns[2], "the march, then the conga, then the boss")


# --- the state machine -----------------------------------------------------------------------------

func test_a_threat_must_last_before_the_danger_starts() -> void:
	var state := DangerState.new()
	state.step(true, tuning.enter_after_s * 0.5, tuning)
	assert_false(state.danger, "a brush is not a danger")
	state.step(false, 0.1, tuning)
	state.step(true, tuning.enter_after_s * 0.75, tuning)
	assert_false(state.danger, "the run of the threat starts again after a gap")
	assert_true(state.step(true, tuning.enter_after_s * 0.5, tuning), "the change is reported")
	assert_true(state.danger)


func test_the_danger_plays_its_minimum_and_then_waits_for_quiet() -> void:
	var state := DangerState.new()
	_run(state, true, 1.0)
	assert_true(state.danger)
	_run(state, false, tuning.calm_after_s - 0.5)
	assert_true(state.danger, "still within the quiet wait")
	_run(state, false, 1.0)
	assert_false(state.danger, "quiet for calm_after_s")
	# A long fight: the quiet wait still counts from the last threat, not from the start.
	state.reset()
	_run(state, true, tuning.min_danger_s + 20.0)
	_run(state, false, tuning.calm_after_s - 0.5)
	assert_true(state.danger)


func test_a_threat_that_comes_back_starts_the_wait_again() -> void:
	var state := DangerState.new()
	_run(state, true, 1.0)
	for i: int in 4:
		_run(state, false, tuning.calm_after_s - 1.0)
		_run(state, true, 0.2)
		assert_true(state.danger, "round %d" % i)
	_run(state, false, tuning.calm_after_s + 0.2)
	assert_false(state.danger)


func test_a_short_minimum_never_cuts_a_danger_short() -> void:
	var quick := tuning.duplicate() as DangerMusicTuning
	quick.calm_after_s = 1.0
	quick.min_danger_s = 6.0
	var state := DangerState.new()
	state.step(true, 1.0, quick)
	for i: int in 40:
		state.step(false, 0.1, quick)
	assert_true(state.danger, "4 s in: quiet long enough, but the minimum holds")
	for i: int in 25:
		state.step(false, 0.1, quick)
	assert_false(state.danger)


func test_calm_holds_its_minimum_before_a_new_danger() -> void:
	var state := DangerState.new()
	_run(state, true, 1.0)
	_run(state, false, tuning.calm_after_s + 0.2)
	assert_false(state.danger)
	_run(state, true, tuning.min_calm_s - 0.5)
	assert_false(state.danger, "the calm lasts min_calm_s at least")
	_run(state, true, 1.0)
	assert_true(state.danger)


# --- the patrol layer ------------------------------------------------------------------------------

func test_a_boat_is_louder_the_nearer_it_is() -> void:
	var lap: int = PatrolRoute.State.LAP
	var none: int = PatrolRoute.Squad.NONE
	assert_eq(DangerMusic.boat_level(lap, none, 0.0, 10.0, tuning.patrol_near_tiles - 1.0, tuning), 1.0)
	assert_eq(DangerMusic.boat_level(lap, none, 0.0, 10.0, tuning.patrol_far_tiles + 1.0, tuning), 0.0)
	var middle: float = (tuning.patrol_near_tiles + tuning.patrol_far_tiles) / 2.0
	assert_almost_eq(DangerMusic.boat_level(lap, none, 0.0, 10.0, middle, tuning), 0.5, 0.0001)
	assert_eq(DangerMusic.boat_level(PatrolRoute.State.AWAY, none, 0.0, 10.0, 1.0, tuning), 0.0, "a boat away is silent")


func test_the_horizon_warning_grows_and_a_squad_out_is_full() -> void:
	var none: int = PatrolRoute.Squad.NONE
	assert_eq(DangerMusic.boat_level(PatrolRoute.State.HORIZON, none, 0.0, 10.0, 99.0, tuning), 0.0)
	assert_almost_eq(DangerMusic.boat_level(PatrolRoute.State.HORIZON, none, 5.0, 10.0, 99.0, tuning), tuning.patrol_horizon_level * 0.5, 0.0001)
	assert_almost_eq(DangerMusic.boat_level(PatrolRoute.State.HORIZON, none, 20.0, 10.0, 99.0, tuning), tuning.patrol_horizon_level, 0.0001)
	assert_eq(DangerMusic.boat_level(PatrolRoute.State.HORIZON, none, 5.0, 0.0, 99.0, tuning), 0.0, "a boat with no warning")
	for squad: int in [PatrolRoute.Squad.ROWING_IN, PatrolRoute.Squad.ASHORE, PatrolRoute.Squad.ROWING_OUT]:
		assert_eq(DangerMusic.boat_level(PatrolRoute.State.DOCKED, squad, 0.0, 10.0, 99.0, tuning), tuning.patrol_squad_level)


func test_the_layer_moves_in_steps_and_does_not_flutter_at_an_edge() -> void:
	var steps: int = tuning.patrol_steps
	assert_eq(DangerMusic.next_patrol_step(0, 0.0, tuning), 0)
	assert_eq(DangerMusic.next_patrol_step(0, 1.0, tuning), steps)
	assert_eq(DangerMusic.next_patrol_step(steps, 0.0, tuning), 0, "a boat gone is silent at once")
	# Sitting on step 2, a level that wobbles around the edge to step 3 changes nothing.
	var edge: float = 2.5 / steps
	var step: int = 2
	var changes: int = 0
	for i: int in 40:
		var next: int = DangerMusic.next_patrol_step(step, edge + (0.02 if i % 2 == 0 else -0.02), tuning)
		changes += 1 if next != step else 0
		step = next
	assert_eq(changes, 0)
	# A real move past the slack does.
	assert_eq(DangerMusic.next_patrol_step(2, (2.5 + tuning.patrol_step_slack + 0.05) / steps, tuning), 3)
	assert_eq(DangerMusic.next_patrol_step(3, (2.5 - tuning.patrol_step_slack - 0.05) / steps, tuning), 2)


# --- AudioManager ----------------------------------------------------------------------------------

func test_a_stem_the_bank_lacks_is_silent_and_warns_nobody() -> void:
	watch_signals(AudioManager)
	var warned: int = AudioManager.warned_ids().size()
	AudioManager.set_music_level(&"music_not_made_yet", 1.0)
	assert_signal_emitted_with_parameters(AudioManager, "music_level_set", [&"music_not_made_yet", 1.0])
	assert_eq(AudioManager.music_target(&"music_not_made_yet"), 1.0, "the request is kept")
	assert_false(AudioManager.loop_playing(&"music_not_made_yet"))
	assert_eq(AudioManager.warned_ids().size(), warned, "no warning")
	AudioManager.set_music_level(&"", 1.0)
	assert_signal_emit_count(AudioManager, "music_level_set", 1, "an empty id is nothing")


func test_a_stem_of_the_bank_plays_as_a_loop_and_fades_out() -> void:
	watch_signals(AudioManager)
	AudioManager.set_music_level(tuning.danger_id, 0.0)
	assert_signal_emit_count(AudioManager, "music_level_set", 0, "silence asked of a silent stem is nothing")
	AudioManager.set_music_level(tuning.danger_id, 1.0)
	AudioManager.set_music_level(tuning.danger_id, 1.0)
	assert_signal_emit_count(AudioManager, "music_level_set", 1, "the same level twice is one request")
	assert_true(AudioManager.loop_playing(tuning.danger_id))
	assert_eq(AudioManager.loop_target(tuning.danger_id), 1.0)
	assert_eq(AudioManager.loop_player(tuning.danger_id).bus, AudioBuses.MUSIC)
	AudioManager.set_music_level(tuning.danger_id, 0.0)
	AudioManager.step_loops(60.0)
	assert_false(AudioManager.loop_playing(tuning.danger_id), "faded out and stopped")

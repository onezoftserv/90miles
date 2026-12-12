extends GutTest
## el-megafono with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## game: the raft launched from the coast cay (island 2, the last of act 1) meets the cutter, and the
## RunSounds the shell attaches hears it. A balsero who ignores it hears the engine come up from the
## cutter's side, every loudhailer line, the siren once at the spot and the arrest at the ram, never
## the arrival. One who ties down hears the sweep's lines and no siren, and the engine fades once the
## light has passed. The crossing is stepped by hand and the shell's RunSounds after each step, and
## AudioManager's repeat guard runs on the crossing's clock (as test_sound_pass_solo reads it, the
## checks read what AudioManager was asked for, never an audio device).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 1
const COAST: StringName = &"coast_cay"

var settings_path: String = UserTmp.path("test_el_megafono_solo_settings.cfg")
var tuning: CutterTuning = CutterTuning.standard()
var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
var played: Array[StringName] = []
var placed: Array[float] = []
var wall_clock: Callable


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	wall_clock = AudioManager.clock
	played.clear()
	placed.clear()
	AudioManager.sfx_played.connect(_on_played)
	AudioManager.sfx_placed.connect(_on_placed)


func after_each() -> void:
	if AudioManager.sfx_played.is_connected(_on_played):
		AudioManager.sfx_played.disconnect(_on_played)
	if AudioManager.sfx_placed.is_connected(_on_placed):
		AudioManager.sfx_placed.disconnect(_on_placed)
	AudioManager.clock = wall_clock
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _on_played(id: StringName) -> void:
	played.append(id)


func _on_placed(id: StringName, _db_offset: float, pan: float, _pitch: float) -> void:
	if id == &"loudhailer" or id == &"cutter_siren":
		placed.append(pan)


func _count(id: StringName) -> int:
	return played.count(id)


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = RUN_SEED
	# No creatures: a patrol boat that sees a launch refuses it, which is another spec's rule.
	shell.island.with_creatures = false
	return shell


func _build_raft(shell: GameShell) -> Raft:
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	return shell.session.get_node_or_null("Raft") as Raft


# The real launch from the island the party is on; returns its crossing, or null.
func _launch(shell: GameShell) -> Crossing:
	var raft := _build_raft(shell)
	assert_not_null(raft, "a raft on island %d" % shell.travel.history.current_index())
	if raft == null:
		return null
	shell.session.body(1).global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	return shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null


# The party on the coast cay, as island 2.
func _to_coast(shell: GameShell) -> void:
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.island.with_creatures = false
	assert_eq(shell.travel.history.current_index(), 2)
	assert_eq(shell.travel.closes_act(), 0, "leaving the coast cay closes act 1")


# The crossing's plan cut to the rolled cutter alone, at the same time and side.
func _only_the_cutter(crossing: Crossing) -> CrossingBeat:
	var rolled := CutterPass.beat_of(crossing.plan)
	assert_not_null(rolled, "the crossing out of the coast meets the cutter")
	if rolled == null:
		return null
	assert_ne(rolled.extra, CrossingBeat.CUTTER_IN_PORT, "no squall at the start of a run")
	var beat := CrossingBeat.create(rolled.time_s, CrossingBeat.Kind.CUTTER, 0, rolled.extra)
	crossing.plan = CrossingPlan.create(rolled.time_s + tuning.sweep_s + tuning.chase_s + tuning.after_s + 2.0, [beat] as Array[RefCounted])
	return beat


# The shell's RunSounds, on the crossing's clock from now on.
func _sounds(shell: GameShell, crossing: Crossing) -> RunSounds:
	var sounds := shell.hud.get_node_or_null(^"RunSounds") as RunSounds
	assert_not_null(sounds, "the shell attached its RunSounds")
	AudioManager.clock = func() -> float: return crossing.elapsed_s
	if sounds != null:
		sounds.step(0.0)
	return sounds


# `seconds` of the crossing in its own steps, the sound after each; stops when it ends.
func _ride(crossing: Crossing, sounds: RunSounds, seconds: float, each_step: Callable = Callable()) -> void:
	for step: int in roundi(seconds / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		sounds.step(CrossingRig.STEP_S)
		if each_step.is_valid():
			each_step.call()
		if crossing.finished:
			return


func test_solo_ignoring_the_cutter_hears_it_come_hail_spot_and_arrest() -> void:
	var shell := _shell()
	await _to_coast(shell)
	var crossing := _launch(shell)
	if crossing == null:
		return
	var beat := _only_the_cutter(crossing)
	if beat == null:
		return
	var sounds := _sounds(shell, crossing)
	if sounds == null:
		return
	var side: float = bank.cutter_pan * (1.0 if beat.extra == CrossingBeat.Side.EAST else -1.0)
	var heard: Dictionary[String, float] = {"before_call": 0.0, "sweep": 0.0, "sweep_pan": 0.0, "hails": 0.0}
	_ride(crossing, sounds, crossing.plan.length_s, func() -> void:
		var phase: CrossingCutter.Phase = crossing.cutter.phase(crossing)
		if phase == CrossingCutter.Phase.AWAY:
			heard["before_call"] = maxf(heard["before_call"], AudioManager.loop_target(&"patrol_motor"))
		elif phase == CrossingCutter.Phase.SWEEP:
			heard["sweep"] = AudioManager.loop_target(&"patrol_motor")
			heard["sweep_pan"] = AudioManager.loop_pan(&"patrol_motor")
		if not crossing.finished:
			heard["hails"] = float(CutterSwell.hails(crossing)))
	assert_true(crossing.finished, "rammed")
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT, "standing on the line: spotted and rammed")
	assert_true(crossing.result != null and crossing.result.caught)
	assert_eq(heard["before_call"], 0.0, "no engine before the call")
	assert_almost_eq(heard["sweep"], db_to_linear(bank.motor_high_db), 0.0001, "the engine high in the sweep")
	assert_almost_eq(heard["sweep_pan"], side, 0.0001, "from the cutter's side")
	# The sweep lines before the spot and the chase's hail, as line_for showed them, then the arrest.
	var first: float = beat.time_s - tuning.lead_s + tuning.line_s
	var sweep_lines: int = ceili((crossing.cutter.spotted_at_s - first) / tuning.line_s)
	assert_eq(int(heard["hails"]), sweep_lines + 1, "the lines it called before the ram")
	assert_eq(_count(&"loudhailer"), sweep_lines + 2, "each line once, and the arrest")
	assert_eq(_count(&"cutter_siren"), 1, "the siren once, at the spot")
	assert_eq(_count(&"arrival"), 0, "a captive has not arrived")
	assert_eq(placed.size(), sweep_lines + 3, "every call and the siren placed")
	for pan: float in placed:
		assert_almost_eq(pan, side, 0.0001, "from the cutter's side")
	sounds.step(0.0)
	assert_eq(AudioManager.loop_target(&"patrol_motor"), 0.0, "the engine stops with the crossing")


func test_solo_tied_down_hears_the_sweep_no_siren_and_the_engine_fades() -> void:
	var shell := _shell()
	await _to_coast(shell)
	var crossing := _launch(shell)
	if crossing == null:
		return
	var beat := _only_the_cutter(crossing)
	if beat == null:
		return
	var sounds := _sounds(shell, crossing)
	if sounds == null:
		return
	_ride(crossing, sounds, beat.time_s - 2.0)
	crossing.tie(1)
	var passed: Dictionary[String, float] = {"at": -1.0}
	_ride(crossing, sounds, tuning.sweep_s + 2.2, func() -> void:
		if passed["at"] < 0.0 and crossing.cutter.outcome == CrossingCutter.Outcome.PASSED:
			passed["at"] = crossing.elapsed_s)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED, "the beam passed over a rider lying flat")
	assert_false(crossing.finished)
	var lines: int = ceili((tuning.lead_s + tuning.sweep_s - tuning.line_s) / tuning.line_s)
	assert_eq(_count(&"loudhailer"), lines, "the sweep's lines, once each")
	assert_eq(_count(&"cutter_siren"), 0, "never spotted")
	var high: float = db_to_linear(bank.motor_high_db)
	var faded: float = clampf((crossing.elapsed_s - passed["at"]) / bank.cutter_fade_s, 0.0, 1.0)
	assert_gt(faded, 0.0)
	assert_almost_eq(AudioManager.loop_target(&"patrol_motor"), high * (1.0 - faded), 0.01, "fading since the light passed")
	_ride(crossing, sounds, bank.cutter_fade_s)
	assert_eq(AudioManager.loop_target(&"patrol_motor"), 0.0, "gone")
	assert_eq(AudioManager.loop_pan(&"patrol_motor"), 0.0, "and back to the centre")
	_ride(crossing, sounds, crossing.plan.length_s - crossing.elapsed_s + 0.2)
	assert_true(crossing.finished)
	assert_eq(_count(&"arrival"), 1, "alive at the end of the crossing")
	assert_eq(_count(&"loudhailer"), lines, "no more calls")

extends GutTest
## el-guardacostas, with exactly 1 player, offline (no hosting, no port, no second peer), through the
## real game: the raft launched from the coast cay (island 2, the last of act 1) meets the cutter and
## the one from the sandbar does not; a balsero who ties down slips it and lands on the first reef;
## one who ignores it is rammed, La captura plays, and they start the previous island again with no
## raft (the capture rules' price). The test writes the crossing's plan short around the rolled
## cutter, as the other shell tests do.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 1
const COAST: StringName = &"coast_cay"
const SANDBAR: StringName = &"sandbar"

var settings_path: String = UserTmp.path("test_el_guardacostas_solo_settings.cfg")
var tuning: CutterTuning = CutterTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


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


func test_the_sandbar_crossing_has_no_cutter() -> void:
	var shell := _shell()
	assert_eq(shell.travel.closes_act(), -1, "the sandbar and the coast cay are both act 1")
	var crossing := _launch(shell)
	assert_not_null(crossing)
	if crossing != null:
		assert_null(CutterPass.beat_of(crossing.plan))


func test_solo_tied_down_slips_the_cutter_and_reaches_the_reef() -> void:
	var shell := _shell()
	await _to_coast(shell)
	var crossing := _launch(shell)
	if crossing == null:
		return
	var beat := _only_the_cutter(crossing)
	if beat == null:
		return
	var body := shell.session.body(1)
	CrossingRig.run(crossing, beat.time_s - 2.0)
	crossing.tie(1)
	CrossingRig.run(crossing, crossing.plan.length_s - crossing.elapsed_s + 0.2)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED, "the beam passed over a rider lying flat")
	assert_true(crossing.finished)
	assert_false(crossing.result.caught)
	assert_false(body.captive)
	for i: int in 8:
		await wait_process_frames(1)
		if shell.travel.history.current_index() == 3:
			break
	assert_eq(shell.travel.history.current_index(), 3, "on to the first reef, act 2")
	assert_eq(Journey.act(shell.travel.history.current_index()), 1)


func test_solo_ignoring_the_cutter_is_caught_and_sent_back() -> void:
	var shell := _shell()
	await _to_coast(shell)
	var crossing := _launch(shell)
	if crossing == null:
		return
	var beat := _only_the_cutter(crossing)
	if beat == null:
		return
	var body := shell.session.body(1)
	var keeper := CaptureScene.of(shell.session)
	assert_not_null(keeper)
	var scenes: Array[int] = []
	keeper.scene_started.connect(func() -> void: scenes.append(1))
	CrossingRig.run(crossing, crossing.plan.length_s)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT, "standing on the line: spotted and rammed")
	assert_true(body.captive, "taken aboard the cutter")
	for i: int in 6:
		await wait_process_frames(1)
		if keeper.playing:
			break
	assert_eq(scenes.size(), 1, "La captura plays")
	assert_true(keeper.playing)
	assert_eq(shell.travel.history.current_index(), 2, "nobody travels while it plays")
	for i: int in 64:
		if not keeper.playing:
			break
		keeper.skip()
		await wait_process_frames(1)
	assert_false(keeper.playing, "the scene ends")
	for i: int in 8:
		await wait_process_frames(1)
	assert_false(body.captive, "free again")
	assert_eq(shell.travel.history.current_id(), SANDBAR, "the coast cay's previous island, rebuilt")
	assert_null(shell.session.get_node_or_null("Raft"), "the raft is gone")
	assert_eq(shell.flow, GameShell.Flow.RUN, "the run goes on")
	assert_eq(shell.travel.islands_reached, 2, "nothing counted twice")

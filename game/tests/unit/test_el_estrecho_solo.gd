extends GutTest
## el-estrecho, with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## game on the two-island journey (ShortJourney: the coast cay is the last island, so leaving it is
## the final crossing): the launch rolls the Strait (the Gulf Stream, a squall, two fins, the cutter's
## last pass, the reef line last); a balsero who answers every beat lands, and the card opens on the
## handwritten *Solo*; one who stands in the last cutter's beam is returned, and the run ends as
## *Devuelto*. The test writes the crossing's plan short around the same set piece, as the other
## shell tests do.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 1
const COAST: StringName = &"coast_cay"
const K := CrossingBeat.Kind

var settings_path: String = UserTmp.path("test_el_estrecho_solo_settings.cfg")
var tuning: EstrechoTuning = EstrechoTuning.standard()
var cutter: CutterTuning = CutterTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ShortJourney.use()


func after_each() -> void:
	ShortJourney.restore()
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
	shell.island.with_creatures = false
	return shell


# The party on the coast cay, the journey's last island, with a raft launched: the Strait.
func _launch_the_strait(shell: GameShell) -> Crossing:
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.island.with_creatures = false
	assert_true(shell.travel.is_final_crossing(), "leaving the coast cay ends this journey")
	assert_eq(shell.travel.closes_act(), -1, "the final crossing closes the run, not an act")
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft)
	if raft == null:
		return null
	body.global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	return shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null


# What the launch rolled is the Strait; then the plan is written short around the same set piece.
func _the_strait(crossing: Crossing) -> CrossingPlan:
	var rolled := crossing.plan
	assert_true(crossing.in_strait, "the final crossing rides the Strait")
	assert_eq(crossing.route.current_tiles_per_s, tuning.current_tiles_per_s, "the Gulf Stream pushes the raft")
	assert_not_null(CutterPass.beat_of(rolled), "the cutter's last pass")
	assert_gte(EstrechoPass.count_of(rolled, K.SQUALL), 1, "a squall")
	assert_gte(EstrechoPass.count_of(rolled, K.SHARK_PASS), tuning.min_shark_passes, "two fins")
	var beats: Array[RefCounted] = []
	for at: float in [8.0, 16.0, 24.0, 32.0, 40.0, 48.0, 56.0, 64.0, 72.0]:
		beats.append(CrossingBeat.create(at, K.FLOTSAM, 3, 1))
	beats.append(CrossingBeat.create(86.0, K.ROCK, -5))
	beats.append(CrossingBeat.create(86.0, K.ROCK, 5))
	var short := EstrechoPass.applied(CrossingPlan.create(90.0, beats), true, crossing.tuning)
	crossing.plan = short
	return short


func _summary_shown(shell: GameShell) -> SummaryScreen:
	for i: int in 12:
		await wait_process_frames(1)
		if shell.flow == GameShell.Flow.SUMMARY:
			break
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the run is over")
	return shell.screen as SummaryScreen


func test_solo_answering_every_beat_lands_and_plays_solo() -> void:
	var shell := _shell()
	var crossing := await _launch_the_strait(shell)
	if crossing == null:
		return
	var strait := _the_strait(crossing)
	var body := shell.session.body(1)
	# Lying flat (tied) the whole way: the squall and the beam pass over; every fin is shooed.
	crossing.tie(1)
	while not crossing.finished:
		for index: int in crossing.fins:
			crossing.shoo_shark(index)
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_almost_eq(crossing.elapsed_s, strait.length_s, 0.11)
	assert_eq(crossing.cutter.outcome, CrossingCutter.Outcome.PASSED)
	assert_false(crossing.result.caught)
	assert_false(body.meters.dead)
	var summary := await _summary_shown(shell)
	assert_true(shell.travel.landed, "landed: noventa millas")
	assert_false(shell.travel.devuelto)
	assert_eq(summary.summary.ending_id, DataEnums.Ending.SOLO, "one survivor: Solo")
	assert_not_null(summary.ending, "the card plays")
	if summary.ending != null:
		assert_eq(summary.ending.texts()[0], "Solo.", "and opens on the ending's scene")
		summary.ending.set_process(false)
		summary.ending.advance(600.0)
	assert_eq(summary.heading.text, SummaryScreen.LANDED_HEADING)


func test_solo_standing_in_the_last_beam_is_returned() -> void:
	var shell := _shell()
	var crossing := await _launch_the_strait(shell)
	if crossing == null:
		return
	var strait := _the_strait(crossing)
	var body := shell.session.body(1)
	var last_pass := CutterPass.beat_of(strait)
	var hit: float = strait.squall_hit_s()
	CrossingRig.run(crossing, hit - 1.0)
	crossing.tie(1)
	CrossingRig.run(crossing, crossing.tuning.squall_blow_s + 2.0)
	crossing.untie(1)
	while not crossing.finished:
		for index: int in crossing.fins:
			crossing.shoo_shark(index)
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_true(crossing.result.caught, "the last lancha took the balsero")
	assert_lt(crossing.elapsed_s, strait.length_s, "before the reef")
	assert_true(body.captive)
	var summary := await _summary_shown(shell)
	assert_true(shell.travel.devuelto, "devuelto")
	assert_false(shell.travel.landed, "no landing")
	assert_false(CaptureScene.of(shell.session).playing, "no La captura on the final crossing")
	assert_eq(summary.summary.ending_id, DataEnums.Ending.DEVUELTO)
	assert_false(summary.summary.landed, "a loss")
	assert_not_null(summary.ending, "the card plays the scene alone")
	if summary.ending != null:
		assert_eq(summary.ending.texts()[0], "Devuelto.")
		summary.ending.set_process(false)
		summary.ending.advance(600.0)
	assert_eq(summary.heading.text, Habla.t(SummaryScreen.RETURNED_HEADING))
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_gte(perfil.count_of(Perfil.CAPTURED_COUNT), 1, "caught by the coast guard: toward the Pluma")
	assert_eq(perfil.landings, 0)
	assert_eq(last_pass.kind, K.CUTTER)

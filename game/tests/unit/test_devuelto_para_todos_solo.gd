extends GutTest
## devuelto-para-todos with exactly 1 player, offline (no hosting, no port, no second peer), through the
## real game on the two-island journey (ShortJourney: leaving the coast cay is the final crossing): the
## cutter rams the lone balsero on the Strait, and from the crossing's end the run waits for the capture
## router, never lands, and ends as devuelto. A crossing that ends uncaught still lands.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 1
const COAST: StringName = &"coast_cay"

var settings_path: String = UserTmp.path("test_devuelto_para_todos_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ShortJourney.use()


func after_each() -> void:
	ShortJourney.restore()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = RUN_SEED
	shell.island.with_creatures = false
	return shell


# The lone balsero on the coast cay, the journey's last island, with a raft launched: the Strait.
func _launch_the_strait(shell: GameShell) -> Crossing:
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.island.with_creatures = false
	assert_true(shell.travel.is_final_crossing(), "leaving the coast cay ends this journey")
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


func _summary_shown(shell: GameShell) -> void:
	for i: int in 12:
		await wait_process_frames(1)
		if shell.flow == GameShell.Flow.SUMMARY:
			break
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the run is over")


func test_solo_rammed_on_the_final_crossing_waits_and_is_returned() -> void:
	var shell := _shell()
	var crossing := await _launch_the_strait(shell)
	if crossing == null:
		return
	var heard: Array[int] = []
	shell.travel.journey_landed.connect(func() -> void: heard.append(1))
	crossing.catch_all()
	assert_true(crossing.result.caught, "the ram ends the crossing caught")
	assert_true(shell.travel.caught_whole_party(), "a lone balsero rammed is the whole party")
	assert_false(shell.travel.landed)
	assert_eq(shell.travel.check(), IslandTravel.Outcome.PLAYING, "the run waits for the router's word")
	await _summary_shown(shell)
	assert_true(shell.travel.devuelto, "devuelto")
	assert_false(shell.travel.landed, "no landing")
	assert_eq(heard.size(), 0, "nothing ever landed")
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).landings, 0, "the profile counts a loss")


func test_solo_an_uncaught_final_crossing_still_lands() -> void:
	var shell := _shell()
	var crossing := await _launch_the_strait(shell)
	if crossing == null:
		return
	crossing.plan = CrossingPlan.create(1.0)
	CrossingRig.run(crossing, 2.0)
	assert_true(crossing.finished)
	assert_false(crossing.result.caught)
	assert_false(shell.travel.caught_whole_party(), "nobody was rammed")
	await _summary_shown(shell)
	assert_true(shell.travel.landed, "landed")
	assert_false(shell.travel.devuelto)


# mientras-duerme: whoever died on the way is no captive, and the dead stay where they lie.
func test_solo_one_who_died_aboard_is_nobody_to_return() -> void:
	var shell := _shell()
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	var rammed := CrossingResult.new()
	rammed.route_id = &"raft"
	rammed.caught = true
	for dead: bool in [false, true]:
		rammed.riders[1] = {"dead": dead}
		shell.travel._results = [rammed] as Array[CrossingResult]
		assert_eq(shell.travel.caught_whole_party(), not dead)

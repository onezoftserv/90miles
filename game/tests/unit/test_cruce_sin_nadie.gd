extends GutTest
## cruce-sin-nadie (escape-routes "Split parties"): when the last rider of a crossing dies at sea and the
## rest of the party already waits on the next shore, the next island loads and that crossing goes with
## the island left. The shell forgets it too: it kept a freed crossing in its list for the rest of the run,
## and whoever walked the list (the run bot, every step) stopped there.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAPO: int = 2
const COAST: StringName = &"coast_cay"

var settings_path: String = UserTmp.path("test_cruce_sin_nadie_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell(players: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 0
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	if players > 1:
		shell.session._add_player(PAPO)
	for peer: int in shell.session.peer_ids():
		shell.session.body(peer).player_input.enabled = false
		shell.session.body(peer).auto_advance = false
	return shell


# Player 1 puts to sea alone on the raft; the plan is 60 s with no beats.
func _launch(shell: GameShell) -> Crossing:
	var body := shell.session.body(1)
	var site := shell.session.get_node(^"RaftSite") as BuildSite
	body.global_position = site.global_position
	body.inventory.add(&"driftwood", 6)
	body.inventory.add(&"inner_tube", 2)
	body.inventory.add(&"rope", 3)
	site.deposit(body)
	site.work(1.0)
	(shell.session.get_node(^"Raft") as Raft).interactable.interacted.emit(body)
	# uno-se-apura: with a friend left ashore the first press is only the warning.
	if shell.crossings.is_empty():
		(shell.session.get_node(^"Raft") as Raft).interactable.interacted.emit(body)
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0, [] as Array[RefCounted])
	return crossing


func test_a_crossing_whose_last_rider_died_goes_with_the_island() -> void:
	var shell := _shell(2)
	var landed := CrossingResult.new()
	landed.route_id = &"raft"
	landed.integrity = 100.0
	landed.riders[PAPO] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	var crossing := _launch(shell)
	assert_eq(crossing.peers(), [1] as Array[int], "one of the two put to sea")
	shell.travel.crossing_ended(landed)
	assert_eq(shell.island.layout.id, &"sandbar", "the one at sea holds the load")
	shell.session.body(1).meters._die(DeathCause.THIRST)
	assert_true(await wait_until(func() -> bool: return shell.island.layout.id == COAST, 5.0), "nobody left at sea: the next island loads")
	await wait_frames(2)
	assert_false(is_instance_valid(crossing), "the crossing went with the sandbar")
	assert_true(shell.crossings.is_empty(), "and the shell follows none")
	assert_eq(shell.flow, GameShell.Flow.RUN, "Papo plays on")


func test_solo_a_death_at_sea_ends_the_run_and_the_next_one_starts_with_no_crossing() -> void:
	var shell := _shell(1)
	_launch(shell)
	shell.session.body(1).meters._die(DeathCause.THIRST)
	await wait_frames(2)
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "alone, that is the end of the run")
	(shell.screen as SummaryScreen).restart_requested.emit()
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_true(shell.crossings.is_empty(), "a new run starts ashore")

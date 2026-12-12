extends GutTest
## rest-and-sleep on a real island, with exactly 1 player, offline, through the shell: every island
## the run builds has its rest keeper at the session's `Rest`, the sandbar's hut is its roof, the
## keeper finds the shell's own screen fade, and what wakes the party is read from the island's own
## raid director. The rate goes to a recorder.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note

var settings_path: String = UserTmp.path("test_rest_and_sleep_island_settings.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var keeper: RestKeeper
var rates: Array[float] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	rates.clear()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	WeatherManager.stop()
	session = shell.session
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	keeper = session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	if keeper != null:
		keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
		keeper.set_physics_process(false)


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _spawner() -> CreatureSpawner:
	return session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


func _night() -> void:
	session.climate.phase = P.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S


func test_the_first_island_has_its_keeper_and_the_hut_is_a_roof() -> void:
	assert_not_null(keeper, "the island furnished the session with Rest")
	if keeper == null:
		return
	var hut: Array[Vector2i] = shell.travel.island.built.shelter_cells
	assert_gt(hut.size(), 0, "the sandbar has a hut")
	_night()
	body.global_position = session.to_global(IslandLayout.cell_center(hut[0]))
	assert_eq(keeper.refusal_for(body), N.NONE, "under the roof, no fire needed")
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(0.1)
	assert_eq(keeper.state_of(1), S.SLEEP)
	assert_eq(rates, [keeper.tuning.sleep_rate] as Array[float], "solo: the whole party sleeps")
	keeper._process(0.016)
	assert_true(shell.fade.is_busy(), "the shell's own fade closes the eyes")
	assert_eq(shell.fade.colour, keeper.tuning.sleep_color)
	keeper.wake_for(1, N.NONE)
	keeper.step(0.1)
	keeper._process(0.016)
	assert_eq(rates.back(), 1.0)
	for i: int in 5:
		shell.fade.advance(0.1)
	assert_false(shell.fade.is_busy(), "and opens them")


func test_the_islands_own_raid_wakes_the_sleeper() -> void:
	assert_not_null(keeper)
	var spawner := _spawner()
	assert_not_null(spawner, "the island has its creatures")
	if keeper == null or spawner == null:
		return
	spawner.set_physics_process(false)
	assert_false(RestKeeper.island_threat(session), "a quiet island")
	_night()
	body.global_position = session.to_global(IslandLayout.cell_center(shell.travel.island.built.shelter_cells[0]))
	keeper.rest_for(1)
	keeper.step(0.1)
	assert_eq(keeper.state_of(1), S.SLEEP)
	spawner.raid.state = RaidDirector.Stage.WAITING
	keeper.step(0.1)
	assert_eq(keeper.state_of(1), S.SLEEP, "a raid still counting down wakes nobody")
	spawner.raid.state = RaidDirector.Stage.WARNING
	assert_true(RestKeeper.island_threat(session))
	keeper.step(0.1)
	assert_eq(keeper.state_of(1), S.AWAKE, "the warning does")
	assert_eq(keeper.last_note, N.WOKE_THREAT)
	assert_eq(rates.back(), 1.0)
	assert_eq(keeper.rest_for(1), N.THREAT)
	spawner.raid.state = RaidDirector.Stage.IDLE


func test_leaving_the_run_restores_the_pace() -> void:
	assert_not_null(keeper)
	if keeper == null:
		return
	keeper.rate_sink = RestKeeper._set_engine_rate
	_night()
	body.global_position = session.to_global(IslandLayout.cell_center(shell.travel.island.built.shelter_cells[0]))
	keeper.rest_for(1)
	keeper.step(0.1)
	assert_eq(Engine.time_scale, keeper.tuning.sleep_rate)
	shell.free()
	assert_eq(Engine.time_scale, 1.0, "the keeper going with the run puts time back")

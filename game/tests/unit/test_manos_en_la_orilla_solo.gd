extends GutTest
## manos-en-la-orilla with exactly 1 player, offline, on the real sandbar by day: with the raft ready and the
## dark to wait for, the lone player reads what one person can do, never what takes a friend.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const DAY_S: float = 240.0

var settings_path: String = UserTmp.path("test_manos_en_la_orilla_settings.cfg")
var shell: GameShell
var session: CoopSession
var me: PlayerBody
var jobs: ShoreJobs


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	await wait_physics_frames(3)
	me.set_physics_process(false)
	jobs = shell.hud.shore_jobs
	jobs.set_process(false)
	jobs.busy = Callable()


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _wait(seconds: float) -> void:
	for i: int in ceili(seconds / ShoreJobs.MAX_FRAME_S) + 1:
		jobs.notice.clear()
		jobs.step(ShoreJobs.MAX_FRAME_S)


func test_solo_nothing_while_there_is_a_raft_to_build() -> void:
	_wait(60.0)
	assert_eq(jobs.told, [] as Array[ShoreJobs.Job])


func test_solo_waiting_for_the_dark_reads_what_one_person_can_do() -> void:
	var site := session.get_node(^"RaftSite") as BuildSite
	site.put_in(site.recipe.inputs)
	site.work(1.0)
	await wait_process_frames(2)
	assert_not_null(session.get_node_or_null(^"Raft"), "the raft is built")
	assert_eq(Objective.from(session, 1, null, HudText.load_default(), "es").step, Objective.Step.WAIT_DARK)
	_wait(300.0)
	assert_eq(jobs.told, [ShoreJobs.Job.DRINK, ShoreJobs.Job.SPARES, ShoreJobs.Job.FOOD, ShoreJobs.Job.FISH] as Array[ShoreJobs.Job], "the lone player is a fisherman, with his line")
	assert_string_contains(jobs.line_of(ShoreJobs.Job.DRINK, "es"), "0/1")
	assert_string_contains(jobs.line_of(ShoreJobs.Job.DRINK, "es"), "lleva pa' cuando llegues")

extends GutTest
## mirando-pa-otro-lado with exactly 1 player, offline: a solo run that is there while the player looks at another
## window begins stopped on its menu, and the lobby's figures leave nothing in memory.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var shell: GameShell
var _path: String = UserTmp.path("test_mirando_pa_otro_lado.cfg")


func before_each() -> void:
	NetManager.start_solo()
	RunSave.enabled = true
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = _path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)


func after_each() -> void:
	shell.back_to_title()
	get_tree().paused = false
	RunSave.new(Perfil.path_beside(_path)).forget()
	RunSave.enabled = false
	for path: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))


func _look(away: bool) -> void:
	shell.notification(NOTIFICATION_APPLICATION_FOCUS_OUT if away else NOTIFICATION_APPLICATION_FOCUS_IN)


func _is_stopped() -> bool:
	return get_tree().paused and shell.hud.pause_menu.visible


func test_a_new_run_waits_for_a_player_who_looks_away() -> void:
	_look(true)
	shell.start_solo()
	assert_true(_is_stopped())
	_look(false)
	assert_true(_is_stopped(), "coming back does not start it by itself")
	shell.hud.pause_menu.resume()
	assert_false(get_tree().paused)
	await wait_process_frames(2)


func test_so_does_a_run_gone_on_with() -> void:
	shell.start_solo()
	assert_false(_is_stopped(), "with the player there it just begins")
	await wait_process_frames(2)
	shell._leave_for_later()
	_look(true)
	assert_true(shell.go_on_solo())
	assert_true(_is_stopped())
	await wait_process_frames(2)


func test_a_player_who_is_back_in_time_waits_for_nothing() -> void:
	_look(true)
	_look(false)
	shell.start_solo()
	assert_false(_is_stopped())
	await wait_process_frames(2)


func test_dressing_a_figure_leaves_nothing_in_memory() -> void:
	LobbyCrew.clothes_of(0)
	var before: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	for slot: int in 4:
		LobbyCrew.clothes_of(slot)
	assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), before)

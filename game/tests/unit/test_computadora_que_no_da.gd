extends GutTest
## computadora-que-no-da: a computer that cannot draw what its screen shows looks at what only tells in every other
## picture, and one that keeps up is left as it was. Every case is one player's, offline.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var _now_us: int = 0


func before_each() -> void:
	_now_us = 1000000


func _teller() -> Node:
	return RunSounds.new()


# On a screen that shows sixty, whatever this one does.
func _spare() -> ComputerThrift:
	var spare := ComputerThrift.new()
	spare.screen_hz = func() -> float: return 60.0
	return spare


# `seconds` of play at `fps`, told to `spare`.
func _play(spare: ComputerThrift, root: Node, fps: float, seconds: float, playing: bool = true) -> void:
	for picture: int in ceili(fps * seconds):
		_now_us += int(1000000.0 / fps)
		spare.picture(root, 1.0 / fps, _now_us, playing)


func _root() -> Node:
	var root := Node.new()
	add_child_autofree(root)
	root.add_child(_teller())
	return root


func test_a_computer_that_keeps_up_is_not_touched() -> void:
	var root := _root()
	var spare := _spare()
	_play(spare, root, 60.0, 30.0)
	assert_false(spare.is_on())
	assert_true(root.get_child(0).is_processing())
	assert_eq(spare.count(), 0)


func test_a_slow_one_is_spared_after_eight_seconds_of_play_and_until_it_ends() -> void:
	var root := _root()
	var spare := _spare()
	_play(spare, root, 30.0, 6.0)
	assert_false(spare.is_on(), "a hard moment is not a slow computer")
	_play(spare, root, 30.0, 4.0)
	assert_true(spare.is_on())
	assert_false(root.get_child(0).is_processing(), "it is called in its turn")
	var late := _teller()
	root.add_child(late)
	assert_false(late.is_processing(), "whoever comes later takes turns too")
	_play(spare, root, 60.0, 30.0)
	assert_true(spare.is_on(), "it does not come and go")
	spare.end()
	assert_true(root.get_child(0).is_processing(), "each looks for itself again")
	assert_true(late.is_processing())
	var after := _teller()
	root.add_child(after)
	assert_true(after.is_processing())


func test_what_is_no_play_says_nothing_of_the_computer() -> void:
	var root := _root()
	var spare := _spare()
	for turn: int in 5:
		_play(spare, root, 20.0, 6.0)
		_play(spare, root, 20.0, 1.0, false)
	assert_false(spare.is_on())


func test_a_screen_that_shows_thirty_is_not_a_slow_computer() -> void:
	var root := _root()
	var spare := _spare()
	spare.screen_hz = func() -> float: return 30.0
	_play(spare, root, 30.0, 40.0)
	assert_false(spare.is_on())
	assert_true(root.get_child(0).is_processing())


func test_only_a_run_that_is_played_is_measured() -> void:
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = "user://test_no_da_%d.cfg" % OS.get_process_id()
	add_child_autofree(shell)
	assert_false(shell.is_played(), "the title")
	shell.start_solo()
	for frame: int in 600:
		if shell.is_played():
			break
		await get_tree().process_frame
	assert_true(shell.is_played(), "alone on the island")
	Engine.time_scale = 4.0
	assert_false(shell.is_played(), "a night slept through takes more steps")
	Engine.time_scale = 1.0
	shell.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_false(shell.is_played(), "nobody looks at it")
	shell.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert_true(shell.is_played())
	shell.hud.pause_menu.visible = true
	assert_false(shell.is_played(), "paused")
	shell.hud.pause_menu.visible = false
	assert_false(shell.spare.is_on(), "and in a test, with no screen, nothing is spared")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(shell.settings_path))

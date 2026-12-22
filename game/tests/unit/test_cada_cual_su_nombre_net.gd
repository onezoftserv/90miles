extends GutTest
## cada-cual-su-nombre: two players who chose the same name can be told apart, and every summary of a
## run shows the host's length (real shells over ENet on localhost, ShellHarness; one offline test).

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _shown(shell: GameShell) -> RunSummary:
	return (shell.screen as SummaryScreen).summary


func test_a_taken_name_gets_the_first_free_number() -> void:
	var aboard: Dictionary[int, String] = {1: "Balsero"}
	assert_eq(CoopSession.free_name(aboard, "Yuni"), "Yuni", "a free name stays as it is")
	assert_eq(CoopSession.free_name(aboard, "Balsero"), "Balsero 2")
	aboard[2] = "Balsero 2"
	assert_eq(CoopSession.free_name(aboard, "Balsero"), "Balsero 3")
	var long_name: String = "N".repeat(GameSettings.MAX_NAME_LENGTH)
	aboard[3] = long_name
	assert_eq(CoopSession.free_name(aboard, long_name), "N".repeat(GameSettings.MAX_NAME_LENGTH - 2) + " 2", "and still fits")


func test_two_with_one_name_and_one_length_on_both_summaries() -> void:
	var host := shells.add_host("Balsero", func() -> int: return 101)
	var early := await shells.join_lobby("Balsero")
	assert_not_null(early)
	assert_eq(host.session.player_name(shells.peer_id(early)), "Balsero 2")
	assert_true(await shells.begin_run())
	# The run is 100 s old on the host when a third one joins.
	host._run_started_s -= 100.0
	var late := shells.add_client("Balsero")
	assert_true(await shells.wait(func() -> bool: return late.flow == GameShell.Flow.RUN))
	host.session.send_sky()
	await wait_physics_frames(10)
	for shell: GameShell in [host, early, late]:
		assert_eq(shell.session.player_name(shells.peer_id(late)), "Balsero 3")
	assert_true(await shells.end_run())
	for shell: GameShell in [early, late]:
		assert_almost_eq(_shown(shell).length_s, _shown(host).length_s, 1.0, "the run's length, not this player's")
	assert_gt(_shown(late).length_s, 99.0)


func test_alone_the_name_and_the_length_are_the_players_own() -> void:
	var shell := (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = "user://test_cada_cual_%d.cfg" % Time.get_ticks_usec()
	add_child_autofree(shell)
	shell.start_solo()
	assert_eq(shell.flow, GameShell.Flow.RUN)
	shell._run_started_s -= 65.0
	assert_almost_eq(float(shell.session.run_age.call()), 65.0, 1.0)
	assert_false(shell._run_age_heard, "nobody else tells it")


# Two aboard a raft stand shoulder to shoulder: the teammate's tag hung over the words.
func test_what_somebody_says_is_drawn_over_the_names() -> void:
	var bubble := (load("res://scenes/ui/speech_bubble.tscn") as PackedScene).instantiate() as SpeechBubble
	var tag := (load("res://scenes/ui/name_tag.tscn") as PackedScene).instantiate() as NameTag
	assert_gt(bubble.z_index, tag.z_index)
	bubble.free()
	tag.free()

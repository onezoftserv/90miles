extends GutTest
## una-sola-cuenta: every summary of a run shows the host's length, whenever the player came in, and speech
## is drawn over the names (real shells over ENet on localhost, ShellHarness; one offline test).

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


func test_one_length_on_every_summary() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 101)
	var early := await shells.join_lobby("Papo")
	assert_not_null(early)
	assert_true(await shells.begin_run())
	# The run is 100 s old on the host when a third one joins.
	host._run_started_s -= 100.0
	var late := shells.add_client("Dayana")
	assert_true(await shells.wait(func() -> bool: return late.flow == GameShell.Flow.RUN))
	host.session.send_sky()
	await wait_physics_frames(10)
	assert_true(host.session.join_state().has(CoopSession.RUN_AGE_KEY))
	assert_true(await shells.end_run())
	assert_false(host.session.join_state().has(CoopSession.RUN_AGE_KEY), "a run that is over tells no length")
	for shell: GameShell in [early, late]:
		assert_almost_eq(_shown(shell).length_s, _shown(host).length_s, 1.0, "the run's length, not this player's")
	assert_gt(_shown(late).length_s, 99.0)


func test_alone_the_length_is_the_players_own() -> void:
	var shell := (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = UserTmp.path("test_una_sola_cuenta.cfg")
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

extends GutTest
## de-a-dos over the network: two friends begin a run on the sandbar, the host by the hut, where
## the ropes are, and the other by the raft, with a tube a few steps away. Both screens agree on who looks for
## what, the crew lists too, and nobody changes errand as they walk. A player alone reads what they always did.

var harness: ShellHarness


func before_each() -> void:
	harness = ShellHarness.new(self)


func after_each() -> void:
	harness.teardown()
	WeatherManager.stop()
	NetManager.leave()


static func _line(shell: GameShell, peer: int) -> String:
	return Objective.from(shell.session, peer, null, HudText.load_default(), "es").thing


func test_each_friend_is_sent_for_what_lies_beside_them() -> void:
	var host := harness.add_host("Yuni", func() -> int: return 3)
	var client := await harness.join_lobby("Mari")
	assert_not_null(client)
	if client == null or not await harness.begin_run():
		return
	harness.silence_input()
	var mari: int = harness.peer_id(client)
	var dealt := func() -> bool: return not (client.session.get_node(Objective.RAFT_SITE_NAME) as BuildSite).turns.is_empty()
	assert_true(await harness.wait(dealt), "the client hears the places")
	for shell: GameShell in [host, client] as Array[GameShell]:
		assert_eq(_line(shell, mari), "cámaras", "Mari landed by a tube")
		assert_eq(_line(shell, 1), "sogas", "and Yuni by the ropes")
	assert_eq(Objective.errands(host.session, 1, HudText.load_default(), "es"), {mari: "cámaras"} as Dictionary[int, String])
	host.session.body(mari).global_position = host.session.body(1).global_position
	await wait_seconds(1.5)
	assert_eq(_line(host, mari), "cámaras", "walking deals nothing again")


func test_alone_the_stage_says_what_comes_first() -> void:
	var host := harness.add_host("Yuni", func() -> int: return 3)
	host.session.begin_run()
	await wait_seconds(1.5)
	assert_eq(_line(host, 1), "cámaras")
	assert_true((host.session.get_node(Objective.RAFT_SITE_NAME) as BuildSite).turns.is_empty())

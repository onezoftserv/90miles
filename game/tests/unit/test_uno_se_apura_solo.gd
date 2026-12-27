extends GutTest
## uno-se-apura with exactly 1 player, offline: there is no friend to leave, so the first press of the raft goes,
## the prompt names nobody and the sea lays nothing again.

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	NetManager.leave()


func test_alone_the_first_press_goes() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	assert_true(await shells.begin_run(), "in the run")
	host.island.with_creatures = false
	host.island.beach_raft(100.0)
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		node.free()
	await get_tree().process_frame
	var body := host.session.body(1)
	var raft := host.session.get_node(NodePath(SandbarIsland.RAFT_NAME)) as Raft
	body.global_position = raft.global_position
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_eq(InteractPrompt.companion_lines(route, raft.global_position, body, host.session, HudText.load_default(), "es"), PackedStringArray())
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	assert_true(routes.start_for(1, &"raft"), "no second press asked")


func test_alone_a_lost_bag_brings_nothing() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	assert_true(await shells.begin_run(), "in the run")
	var before: int = host.island.laid_pickups().size()
	host.session.player_leaving.emit(1, host.session.body(1))
	assert_eq(host.island.laid_pickups().size(), before)


func test_names_as_they_are_said() -> void:
	assert_eq(RouteStay.said(PackedStringArray(["Papo"]), "es"), "Papo")
	assert_eq(RouteStay.said(PackedStringArray(["Papo", "chela"]), "es"), "Papo y chela")
	assert_eq(RouteStay.said(PackedStringArray(["Papo", "chela", "Yuni"]), "en"), "Papo, chela and Yuni")

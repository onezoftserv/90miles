extends GutTest
## la-balsa-de-los-que-quedan, one offline player: leaving on the raft leaves nobody behind, so the sea
## brings nothing, nothing is said and the island's own pick-ups stay as they were.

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


func test_alone_the_sea_brings_nothing() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	assert_true(await shells.begin_run(), "in the run")
	host.island.beach_raft(100.0)
	for item: WorldItem in host.island.laid_pickups():
		if item.item_id == &"inner_tube":
			item.queue_free()
	await get_tree().process_frame
	var before: int = host.island.laid_pickups().size()
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	assert_eq(routes.force_out(), &"raft", "the raft leaves")
	assert_eq(host.island.laid_pickups().size(), before, "nothing new lies on the sand")
	for node: Node in get_tree().get_nodes_in_group(NoteLabel.GROUP):
		assert_ne((node as NoteLabel).label.text, HudText.load_default().line(SandbarIsland.LEFT_BEHIND, "es") % "Yuni")

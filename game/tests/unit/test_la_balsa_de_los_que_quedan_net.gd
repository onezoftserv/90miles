extends GutTest
## la-balsa-de-los-que-quedan (island-generation "The sea brings what the next raft needs"), host and
## client in real shells over ENet (ShellHarness) on the lighthouse key, whose two inner tubes never
## come back on their own. The first raft used all of them and Yuni leaves on it alone: the fresh site
## asks Papo for one player's raft on both screens, the island holds everything it asks for again,
## Papo reads so, and with it he builds and leaves, so the party lands together.

const CHAIN: StringName = &"lighthouse_caridad"
const LAND_S: float = 40.0
const SYNC_S: float = 10.0
const RAFT_IDS: Array[StringName] = [&"driftwood", &"inner_tube", &"rope"]

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func _site(shell: GameShell) -> BuildSite:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite


func _lying(shell: GameShell, id: StringName) -> int:
	var count: int = 0
	for item: WorldItem in shell.island.laid_pickups():
		if item.item_id == id:
			count += item.count
	return count


func test_the_one_left_behind_can_build_again() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	host.travel.travel(CHAIN)
	var here := func(s: GameShell) -> bool:
		return s.travel.history.current_id() == CHAIN and is_instance_valid(s.island) and s.session.body(shells.peer_id(s)) != null
	assert_true(await shells.wait(func() -> bool: return here.call(host) and here.call(papo), LAND_S), "both on the lighthouse key")
	shells.silence_input()
	assert_true(await shells.wait(func() -> bool: return _site(papo).party == 2, SYNC_S), "two build the first raft")
	for shell: GameShell in [host, papo]:
		shell.island.beach_raft(100.0)
	for item: WorldItem in host.island.laid_pickups():
		if RAFT_IDS.has(item.item_id):
			item.queue_free()
	await get_tree().process_frame
	var papo_peer: int = shells.peer_id(papo)
	var body := host.session.body(papo_peer)
	body.inventory.add(&"rope", 1)
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	routes.receive_departure.rpc(&"raft", [1] as Array[int])
	routes._depart(&"raft", [1] as Array[int])
	assert_true(await shells.wait(func() -> bool: return _site(papo) != null, SYNC_S), "a fresh site on Papo's screen")
	for shell: GameShell in [host, papo]:
		assert_eq(_site(shell).recipe.inputs[&"driftwood"], 6, "it asks for one player's raft")
	assert_eq(_lying(host, &"driftwood"), 6)
	assert_eq(_lying(host, &"inner_tube"), 2)
	assert_eq(_lying(host, &"rope"), 2, "the one Papo carries counts")
	assert_true(_reads(papo), "Papo reads it")
	assert_false(_reads(host), "Yuni, at sea, does not")
	await shells.wait(func() -> bool: return false, 1.5)
	assert_eq(_site(papo).party, 1, "and it still asks for one after the host's next count of the party")


func _reads(shell: GameShell) -> bool:
	var line: String = HudText.load_default().line(SandbarIsland.LEFT_BEHIND, "es") % "Yuni"
	for node: Node in get_tree().get_nodes_in_group(NoteLabel.GROUP):
		var note := node as NoteLabel
		if note.session == shell.session and note.label.text == line and note.is_visible_in_tree():
			return true
	return false

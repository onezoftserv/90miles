extends GutTest
## uno-se-apura, three friends in real shells over ENet (ShellHarness) on the lighthouse key, whose inner tubes
## never come back by themselves: the first press of a launch that leaves somebody ashore is only a warning, read
## on every screen it touches, and raft materials that leave in one friend's bag come back with the tide.

const CHAIN: StringName = &"lighthouse_caridad"
const LAND_S: float = 40.0
const SYNC_S: float = 10.0
const RAFT_IDS: Array[StringName] = [&"driftwood", &"inner_tube", &"rope"]

var shells: ShellHarness
var host: GameShell
var papo: GameShell
var chela: GameShell
var heard: Dictionary[String, Array] = {}


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	heard = {}


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func _three_ashore() -> bool:
	host = shells.add_host("Yuni", func() -> int: return 7)
	papo = await shells.join_lobby("Papo")
	chela = await shells.join_lobby("chela")
	for shell: GameShell in [papo, chela]:
		shell.session.sky = null
	if not await shells.begin_run():
		return false
	host.travel.travel(CHAIN)
	var here := func(s: GameShell) -> bool:
		return s.travel.history.current_id() == CHAIN and is_instance_valid(s.island) and s.session.body(shells.peer_id(s)) != null
	if not await shells.wait(func() -> bool: return here.call(host) and here.call(papo) and here.call(chela), LAND_S):
		return false
	shells.silence_input()
	for shell: GameShell in [host, papo, chela]:
		var who: String = shell.session.player_name(shells.peer_id(shell))
		heard[who] = []
		shell.session.route_refused.connect(func(_route: StringName, key: StringName, ref: StringName, amount: int) -> void:
			heard[who].append(RouteRefusal.line(key, ref, amount, HudText.load_default(), "es")))
	return true


func _body(shell: GameShell) -> PlayerBody:
	return host.session.body(shells.peer_id(shell))


func _lying(id: StringName) -> int:
	var count: int = 0
	for node: Node in host.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == id and not item.is_queued_for_deletion():
			count += item.count
	return count


func _clear_beach() -> void:
	for node: Node in host.session.pickups.get_children():
		if node is WorldItem and RAFT_IDS.has((node as WorldItem).item_id):
			node.queue_free()
	await get_tree().process_frame


func _reads(shell: GameShell, line: String) -> bool:
	for node: Node in get_tree().get_nodes_in_group(NoteLabel.GROUP):
		var note := node as NoteLabel
		if note.session == shell.session and note.label.text == line and note.is_visible_in_tree():
			return true
	return false


func test_the_first_press_warns_and_the_second_goes() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	for shell: GameShell in [host, papo, chela]:
		shell.island.beach_raft(100.0)
	WeatherManager.sky.weather.start_weather(&"calm")
	var raft := host.session.get_node(NodePath(SandbarIsland.RAFT_NAME)) as Raft
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	var far: Vector2 = raft.global_position + Vector2(20.0 * PlayerBody.TILE_SIZE, 0.0)
	_body(host).global_position = raft.global_position
	_body(chela).global_position = raft.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	_body(papo).global_position = far
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_has(Array(InteractPrompt.companion_lines(route, raft.global_position, _body(host), host.session, HudText.load_default(), "es")), "Papo se queda", "the prompt names him")
	assert_false(routes.start_for(1, &"raft"), "the first press is a warning")
	assert_eq(heard["Yuni"], ["¿Y Papo? Se queda en tierra. Si es de verdad, dale otra vez."])
	assert_true(await shells.wait(func() -> bool: return not heard["Papo"].is_empty(), SYNC_S))
	assert_eq(heard["Papo"], ["Yuni se va ya. ¡Pega un grito, que te deja!"])
	assert_eq(heard["chela"], [], "chela rides: nothing to read")
	_body(chela).global_position = far
	_body(papo).global_position = raft.global_position
	assert_false(routes.start_for(shells.peer_id(papo), &"raft"), "each one has their own warning")
	_body(chela).global_position = raft.global_position
	_body(papo).global_position = far
	assert_true(routes.start_for(1, &"raft"), "the second press goes")
	var line: String = HudText.load_default().line(SandbarIsland.LEFT_BEHIND_MORE, "es") % "Yuni y chela"
	assert_true(await shells.wait(func() -> bool: return _reads(papo, line), SYNC_S), "Papo reads who went")


# lo-prometido: the second press means the friends the first one named.
func test_a_second_press_that_would_leave_another_friend_warns_again() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	for shell: GameShell in [host, papo, chela]:
		shell.island.beach_raft(100.0)
	WeatherManager.sky.weather.start_weather(&"calm")
	var raft := host.session.get_node(NodePath(SandbarIsland.RAFT_NAME)) as Raft
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	var far: Vector2 = raft.global_position + Vector2(20.0 * PlayerBody.TILE_SIZE, 0.0)
	_body(host).global_position = raft.global_position
	_body(chela).global_position = raft.global_position
	_body(papo).global_position = far
	assert_false(routes.start_for(1, &"raft"), "Papo would stay")
	_body(papo).global_position = raft.global_position
	_body(chela).global_position = far
	assert_false(routes.start_for(1, &"raft"), "now it is chela, who has read nothing")
	assert_true(await shells.wait(func() -> bool: return not heard["chela"].is_empty(), SYNC_S))
	assert_eq(heard["chela"], ["Yuni se va ya. ¡Pega un grito, que te deja!"])
	assert_true(routes.start_for(1, &"raft"), "and the next one goes")


func test_whoever_cannot_leave_themselves_leaves_nobody() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	var swim := GameState.content.get_entry(&"routes", &"binoculars_swim") as RouteData
	_body(host).meters.energy = 99.0
	assert_eq(RouteStay.names(swim, _body(host), host.session, "es"), PackedStringArray(), "tired: the binoculars say what they do")
	_body(host).meters.energy = 100.0
	_body(papo).meters.energy = 50.0
	assert_has(Array(RouteStay.names(swim, _body(host), host.session, "es")), "Papo")


func test_two_rowed_away_together_both_count_for_the_raft() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	await _clear_beach()
	var recipe := GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	var asked: int = DifficultyScaling.for_players(3).crewed(recipe).inputs[&"rope"]
	for body: PlayerBody in [_body(host), _body(papo), _body(chela)]:
		body.inventory.remove_id(&"rope", 99)
	for shell: GameShell in [papo, chela]:
		_body(shell).inventory.add(&"rope", 3)
		_body(shell).set_captive(true, null, false)
	_scene().on_rowed_out([_body(papo), _body(chela)] as Array[PlayerBody], _body(papo).global_position)
	assert_eq(_lying(&"rope"), mini(asked, 6), "a raft for the three who will be there")


# A friend whom the cutter rammed at sea waits for the next island, not for this one.
func test_a_friend_rammed_at_sea_does_not_count_for_the_raft() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	await _clear_beach()
	var recipe := GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	for body: PlayerBody in [_body(host), _body(papo), _body(chela)]:
		body.inventory.remove_id(&"rope", 99)
	(host.session.get_node(^"Routes") as IslandRoutes).departed[shells.peer_id(chela)] = &"raft"
	_body(chela).taken = true
	_body(papo).inventory.add(&"rope", 6)
	_body(papo).set_captive(true, null, false)
	_scene().on_rowed_out([_body(papo)] as Array[PlayerBody], _body(papo).global_position)
	var two: int = DifficultyScaling.for_players(2).crewed(recipe).inputs[&"rope"]
	assert_lt(two, DifficultyScaling.for_players(3).crewed(recipe).inputs[&"rope"])
	assert_eq(_lying(&"rope"), two, "a raft for two")


func test_a_note_waits_for_whoever_reads_the_libreta() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	papo.hud.pause_menu.open()
	papo.hud.pause_menu.open_libreta()
	assert_not_null(papo.hud.pause_menu.view)
	NoteLabel.show_read(papo.session, "Yuni se llevó la balsa.")
	await wait_process_frames(2)
	assert_true(papo.hud.note_label.is_covered())
	papo.hud.note_label._process(60.0)
	papo.hud.pause_menu.resume()
	await wait_process_frames(2)
	assert_true(_reads(papo, "Yuni se llevó la balsa."), "still there to read")


func test_whoever_loses_the_line_reads_the_time_they_have() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	var own: PlayerBody = papo.session.body(shells.peer_id(papo))
	assert_eq(papo.session.place_kept_s(own), CoopSession.DISCONNECT_DOWNED_S)
	IslandArrival.hold(papo.session.body(shells.peer_id(host)))
	assert_eq(papo.session.place_kept_s(own), CoopSession.DISCONNECT_DOWNED_S, "chela still plays here")
	IslandArrival.hold(papo.session.body(shells.peer_id(chela)))
	assert_eq(papo.session.place_kept_s(own), IslandTravel.DROPPED_HOLD_S, "everybody waits for him")
	(papo.session.get_node(^"Routes") as IslandRoutes).departed[shells.peer_id(papo)] = &"raft"
	assert_eq(papo.session.place_kept_s(own), CoopSession.DISCONNECT_DOWNED_S, "at sea he has all of it")


# el-del-telefono-tambien: whoever left the game for a message is ashore too, and may be back in a moment.
func test_a_friend_at_their_phone_is_warned_of_too() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	for shell: GameShell in [host, papo, chela]:
		shell.island.beach_raft(100.0)
	WeatherManager.sky.weather.start_weather(&"calm")
	var raft := host.session.get_node(NodePath(SandbarIsland.RAFT_NAME)) as Raft
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var stays := func() -> bool:
		return InteractPrompt.companion_lines(route, raft.global_position, _body(host), host.session, HudText.load_default(), "es").has("Papo se queda")
	_body(host).global_position = raft.global_position
	_body(chela).global_position = raft.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	_body(papo).global_position = raft.global_position + Vector2(20.0 * PlayerBody.TILE_SIZE, 0.0)
	papo.session.say_away(true)
	assert_true(await shells.wait(func() -> bool: return host.session.is_away(shells.peer_id(papo)), SYNC_S))
	assert_true(stays.call(), "the prompt names him")
	_body(papo).net.net_away = false
	assert_true(host.session.is_dropped(shells.peer_id(papo)))
	assert_false(stays.call(), "whose line fell and said nothing cannot come")
	_body(papo).net.net_away = true
	assert_false(routes.start_for(1, &"raft"), "the first press is a warning")
	assert_eq(heard["Yuni"], ["¿Y Papo? Se queda en tierra. Si es de verdad, dale otra vez."])
	assert_true(routes.start_for(1, &"raft"), "the second press goes")


func test_what_leaves_in_one_bag_comes_back_with_the_tide() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	await _clear_beach()
	var line: String = HudText.load_default().line(&"tide_back", "es") % "Papo"
	_body(papo).inventory.add(&"inner_tube", 2)
	_body(chela).inventory.add(&"inner_tube", 1)
	_body(papo).set_captive(true, null, false)
	var landing: Vector2 = _body(papo).global_position
	_scene().on_rowed_out([_body(papo)] as Array[PlayerBody], landing)
	assert_true(_body(papo).taken)
	assert_eq(_lying(&"inner_tube"), 1, "two make a raft and chela has one")
	assert_eq(_lying(&"driftwood"), 0, "nothing he did not carry")
	for shell: GameShell in [host, chela]:
		assert_true(await shells.wait(func() -> bool: return _reads(shell, line), SYNC_S), "it is read ashore")
	assert_false(_reads(papo, line), "not in the guard's boat")


func test_a_friend_who_quits_with_the_tubes_does_not_take_the_raft() -> void:
	assert_true(await _three_ashore(), "three on the lighthouse key")
	await _clear_beach()
	_body(papo).inventory.add(&"inner_tube", 2)
	host.session._remove_player(shells.peer_id(papo))
	assert_eq(_lying(&"inner_tube"), 2)


func _scene() -> CaptureScene:
	for node: Node in host.find_children("*", "", true, false):
		if node is CaptureScene:
			return node as CaptureScene
	return null

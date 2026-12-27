extends GutTest
## el-polizon over ENet on localhost, in whole shells (ShellHarness): somebody who joins with the others at
## sea turns up on their raft, or waits ahead when there is no place; on the island they are met. Solo has
## nobody to join it.

const TIMEOUT_S: float = 8.0

var net: ShellHarness


func before_each() -> void:
	net = ShellHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _soon(what: Callable, why: String) -> bool:
	var done: bool = await wait_until(what, TIMEOUT_S)
	assert_true(done, why)
	return done


# Yuni and Papo in a run, and what each of the host's players brings to it.
func _pair() -> Array[GameShell]:
	var host := net.add_host("Yuni", func() -> int: return 21)
	var papo: GameShell = await net.join_lobby("Papo")
	assert_not_null(papo)
	assert_true(await net.begin_run())
	return [host, papo] as Array[GameShell]


func _launch(host: GameShell, route_id: StringName, peers: Array[int]) -> void:
	var riders: Array[PlayerBody] = []
	for peer_id: int in peers:
		riders.append(host.session.body(peer_id))
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	routes._send_off(routes._route(route_id), host.session.body(1).position, riders)
	(Crossing.under_way(host.session)[0]).plan = CrossingPlan.create(600.0)


func _chela() -> GameShell:
	var chela := net.add_client("Chela")
	await _soon(func() -> bool: return chela.flow == GameShell.Flow.RUN and chela.session.body(net.peer_id(chela)) != null and chela.hud != null, "Chela is in the run")
	net.silence_input()
	return chela


static func _ride(shell: GameShell, peer_id: int) -> Crossing:
	return Crossing.ridden_by(shell.session, peer_id)


func _lines(shell: GameShell) -> String:
	return "|".join(shell.hud._return_lines) + "|" + shell.hud.notice.shown_text()


func test_one_who_joins_at_sea_is_on_the_raft_on_every_screen() -> void:
	var pair := await _pair()
	_launch(pair[0], &"raft", [1, net.peer_id(pair[1])])
	await _soon(func() -> bool: return _ride(pair[1], 1) != null, "both are at sea")
	var chela := await _chela()
	var id: int = net.peer_id(chela)
	for shell: GameShell in [pair[0], pair[1], chela]:
		await _soon(func() -> bool: return _ride(shell, id) != null, "aboard on every screen")
		var ride := _ride(shell, id)
		if ride == null:
			return
		assert_eq(ride.peers().size(), 3)
		assert_eq(ride.rider_state(id), Crossing.Rider.ABOARD)
		assert_true(shell.session.has_left(id))
		assert_false(shell.session.body(id).left_island)
		assert_eq(shell.session.body(id).terrain, ride.sea)
	var deck: Rect2 = _ride(pair[0], id).deck_rect()
	await _soon(func() -> bool: return deck.has_point(chela.session.body(id).global_position), "on the planks on her own screen")
	await _soon(func() -> bool: return _lines(pair[1]).contains("Chela"), "Papo reads who it is")
	await _soon(func() -> bool: return _lines(chela).contains("polizón"), "and she reads where she is")
	var watch := chela.hud.find_child("VariantWatch", true, false) as VariantWatch
	watch.step(60.0)
	watch.step(60.0)
	assert_eq(watch.told.size(), 0, "nothing about an island she never stood on")
	var host_ride := _ride(pair[0], id)
	host_ride.advance(700.0)
	await _soon(func() -> bool: return pair[0].travel.islands_reached == 2 and chela.travel.islands_reached == 2, "they land together")
	for shell: GameShell in [pair[0], pair[1], chela]:
		await _soon(func() -> bool: return not shell.session.body(id).left_island and shell.session.body(id).visible, "all three ashore")


func test_with_no_place_aboard_they_wait_ahead() -> void:
	var pair := await _pair()
	_launch(pair[0], &"raft", [1, net.peer_id(pair[1])])
	_ride(pair[0], 1).integrity.hit(1000.0)
	assert_false(_ride(pair[0], 1).has_room(), "a broken raft takes nobody on")
	var chela := await _chela()
	var id: int = net.peer_id(chela)
	for shell: GameShell in [pair[0], pair[1], chela]:
		await _soon(func() -> bool: return shell.session.body(id) != null and shell.session.body(id).left_island, "out of play on every screen")
	assert_null(_ride(pair[0], id))
	_ride(pair[0], 1).advance(700.0)
	await _soon(func() -> bool: return pair[0].travel.islands_reached == 2, "nobody holds the landing")
	await _soon(func() -> bool: return not chela.session.body(id).left_island, "and she lands with them")


func test_with_somebody_on_the_island_they_join_them() -> void:
	var pair := await _pair()
	_launch(pair[0], &"raft", [1])
	var chela := await _chela()
	var id: int = net.peer_id(chela)
	assert_false(pair[0].session.has_left(id), "Papo is still on the island")
	assert_false(pair[0].session.body(id).left_island)
	assert_false(pair[0].session.body(id).inventory.count_id(&"driftwood") > 0, "the first island has wood enough")
	await _soon(func() -> bool: return _lines(pair[1]).contains("Chela"), "Papo reads who came")


func test_later_in_the_run_they_bring_their_share_once() -> void:
	var pair := await _pair()
	pair[0].travel.islands_reached = 2
	var chela := await _chela()
	var id: int = net.peer_id(chela)
	var bag: Inventory = pair[0].session.body(id).inventory
	await _soon(func() -> bool: return bag.count_id(&"driftwood") == 2 and bag.count_id(&"rope") == 1, "her share of the raft")
	await _soon(func() -> bool: return _lines(chela).contains("tu parte"), "and she reads it")
	var keeper := Llegadas.of(pair[0].session)
	assert_false(keeper._give_share(id, pair[0].session.body(id)), "once")


func test_alone_nobody_arrives() -> void:
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	watch_signals(Llegadas.of(session))
	assert_not_null(session.body(1))
	assert_eq(Llegadas.of(session).place(1), Llegadas.How.ASHORE)
	assert_eq(session.body(1).inventory.count_id(&"driftwood"), 0)
	assert_signal_not_emitted(Llegadas.of(session), "arrived")


func test_every_line_is_in_both_languages() -> void:
	var words := LlegadasTuning.standard()
	for pair: Array in [[words.ashore_es, words.ashore_en], [words.aboard_es, words.aboard_en], [words.ahead_es, words.ahead_en]]:
		assert_eq(pair[0].size(), pair[1].size())
		for line: String in Array(pair[0]) + Array(pair[1]):
			assert_eq(line.count("%s"), 1, line)
	for pair: PackedStringArray in [words.gift_line, words.own_ashore, words.own_aboard, words.own_ahead, words.own_ashore_one, words.own_ahead_one]:
		assert_eq(pair.size(), 2)

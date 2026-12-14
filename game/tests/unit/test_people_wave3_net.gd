extends GutTest
## comite-del-cayo, el-inspector and las-consignas with a host and a client over ENet on
## localhost. Real shells (ShellHarness): the client's readings, lobster and place in the light
## are judged on the host's own copy of the client's player; answers go to the one peer and
## state to every peer. And a session pair (NetHarness): a player who joins late is told where
## the slogans stand, that the cache shows, and that the inspector is bribed. The 1-player cases
## are in test_comite_del_cayo.gd, test_el_inspector.gd and test_las_consignas.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"
const GARRIDO: StringName = &"garrido"
const FEFA: StringName = &"fefa"

var shells: ShellHarness
var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)
	net = null


func after_each() -> void:
	shells.teardown()
	if net != null:
		net.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_island(shell: GameShell, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == index


# The first run seed from 1 on which the inspector turns up.
func _inspector_seed() -> int:
	var data := InspectorData.of(GARRIDO)
	for run_seed: int in range(1, 200):
		if data.turns_up(run_seed, GARRIDO):
			return run_seed
	return 1


# Both shells in a run of `run_seed`, on island `index`, no creatures. [host, client], or [].
func _pair_on(index: int, run_seed: int = 7) -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return run_seed)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	while host.travel.history.current_index() < index:
		var next: int = host.travel.history.current_index() + 1
		host.travel.travel(COAST if next == 2 else REEF)
		assert_true(await shells.wait(func() -> bool: return _on_island(papo, next)), "both on island %d" % next)
	return [host, papo]


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	NpcKeeper.attach(travel)


func test_the_clients_readings_are_counted_on_the_host() -> void:
	var pair: Array[GameShell] = await _pair_on(5)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var host_signs := NpcKeeper.of(host.session).consignas
	var papo_signs := NpcKeeper.of(papo.session).consignas
	assert_true(await shells.wait(func() -> bool: return papo_signs.hint() != null), "the client sees the slogans")
	var spot: Dictionary = host_signs.placement(5)
	var order: PackedInt32Array = spot["order"]
	assert_eq(papo_signs.placement(5)["cells"], spot["cells"], "on the same cells")
	assert_eq(papo_signs.placement(5)["rows"], spot["rows"], "the same slogans")
	for slot: int in order.size():
		assert_eq(papo_signs.slogan(slot).position, host_signs.slogan(slot).position)
		assert_eq(papo_signs.slogan(slot).line("es"), host_signs.slogan(slot).line("es"))
	assert_eq(papo_signs.hint().line("es"), host_signs.hint().line("es"), "and the same note")
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	# A reading from afar is the client's word only: the host counts nothing.
	papo_on_host.global_position = host_signs.slogan(order[0]).global_position + Vector2(10.0 * IslandLayout.TILE, 0.0)
	papo_signs.send_read(order[0])
	await wait_process_frames(10)
	assert_eq(host_signs.progress(5), 0)
	assert_eq(papo_signs.kept_rows.size(), 0)
	# Standing at each, in the note's order.
	for at: int in order.size():
		papo_on_host.global_position = host_signs.slogan(order[at]).global_position + Vector2(8.0, 0.0)
		host_signs.advance(1.0)
		papo_signs.send_read(order[at])
		assert_true(await shells.wait(func() -> bool: return papo_signs.kept_rows.size() == at + 1), "the client's libreta is told to keep slogan %d" % at)
	assert_eq(host_signs.kept_rows.size(), 0, "the host's own player read nothing and keeps nothing")
	assert_not_null(host_signs.cache(), "the order read whole: the cache shows on the host")
	assert_true(await shells.wait(func() -> bool: return papo_signs.cache() != null), "and on the client")
	assert_eq(papo_signs.cache().position, host_signs.cache().position)
	assert_true(LibretaKeeper.of(papo.session).book().has_note(StringName(ConsignaKeeper.SOLVED_KEY % 5)), "the client's libreta notes it")
	assert_true(LibretaKeeper.of(host.session).book().has_note(StringName(ConsignaKeeper.SOLVED_KEY % 5)), "and the host's")
	# The client digs: the host lays the contents and both see the hole.
	papo_on_host.global_position = host_signs.cache().global_position
	host_signs.cache().use(papo_on_host)
	assert_true(host_signs.cache().dug)
	assert_true(await shells.wait(func() -> bool: return papo_signs.cache().dug), "the client sees it dug")


func test_the_clients_lobster_is_taken_from_the_hosts_copy() -> void:
	var pair: Array[GameShell] = await _pair_on(3, _inspector_seed())
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var host_keeper := NpcKeeper.of(host.session)
	var papo_keeper := NpcKeeper.of(papo.session)
	var data := InspectorData.of(GARRIDO)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.body_of(GARRIDO) != null), "the client sees the inspector")
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	var yuni: PlayerBody = host.session.body(1)
	var garrido := host_keeper.body_of(GARRIDO)
	yuni.global_position = garrido.global_position + Vector2(60.0 * IslandLayout.TILE, 0.0)
	papo_on_host.inventory.add(&"lobster", 1)
	papo_on_host.inventory.add(&"cuc_coin", 2)
	papo_on_host.global_position = garrido.global_position + Vector2(2.0 * IslandLayout.TILE, 0.0)
	host_keeper.inspectors.step(0.1)
	assert_true(host_keeper.inspectors.stopped(GARRIDO, papo_id), "the client's player is stopped")
	assert_false(host_keeper.inspectors.stopped(GARRIDO, 1), "the host's is not")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.last_call == &"garrido_call_halt_1"), "the client reads his call")
	host_keeper.inspectors.step(data.halt_s + 0.1)
	assert_eq(papo_on_host.inventory.count_id(&"lobster"), 0, "taken on the host")
	assert_eq(papo_on_host.inventory.count_id(&"cuc_coin"), 1, "and the fine")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.last_call == &"garrido_call_seize_1"))
	# The host's player bribes him: the client knows the party is left alone.
	garrido.interactable.use(yuni)
	host_keeper.panel.close()
	PeopleRig.hold(yuni, &"cuc_coin", 1)
	garrido.interactable.use(yuni)
	host_keeper.panel.close()
	assert_true(host_keeper.inspectors.bribed(GARRIDO))
	assert_true(await shells.wait(func() -> bool: return papo_keeper.inspectors.bribed(GARRIDO)), "bribed, for everyone")


func test_the_client_in_the_porch_light_is_seen_on_the_host() -> void:
	# las-noventa-millas: Fefa's porch is on the last reef, island 5 (island 6 is the final bar).
	var pair: Array[GameShell] = await _pair_on(5)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var host_keeper := NpcKeeper.of(host.session)
	var papo_keeper := NpcKeeper.of(papo.session)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.body_of(FEFA) != null), "the client sees the keeper")
	assert_not_null(papo_keeper.body_of(FEFA).get_node_or_null(NodePath(ComitePost.NODE_NAME)), "and the post beside her")
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	var yuni: PlayerBody = host.session.body(1)
	var lamp: Vector2 = host_keeper.comite.lamp_at(FEFA)
	yuni.global_position = lamp + Vector2(60.0 * IslandLayout.TILE, 0.0)
	var clock: DayClock = host_keeper.comite.sky().clock
	# Both shells share the one WeatherManager sky here: a clock message already on its way would
	# put the old time back, so the night is set, sent, and set again once that has landed.
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
	host.session.send_sky()
	await wait_process_frames(10)
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
	host.session.send_sky()
	assert_true(host_keeper.comite.lit(FEFA))
	# The client's ask at night is refused by the host.
	papo_on_host.global_position = lamp + Vector2(20.0 * IslandLayout.TILE, 0.0)
	PeopleRig.hold(papo_on_host, &"cuc_coin", 1)
	papo_keeper.trade.send_ask(FEFA, 2, &"cuc_coin")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.trade.last_answer == TradeRules.Answer.NOT_NOW), "closed at night")
	assert_eq(papo_on_host.inventory.count_id(&"cuc_coin"), 1)
	assert_false(host_keeper.comite.alarmed(FEFA))
	# In the light: seen on the host, and every peer's light changes.
	papo_on_host.global_position = lamp
	assert_true(host_keeper.comite.lit(FEFA), "still night")
	host_keeper.comite.step(0.1)
	assert_eq(host_keeper.comite.watch_of(FEFA).state, InformerWatch.State.SEEN)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.comite.alarmed(FEFA)), "the client knows somebody was seen")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.last_call == &"fefa_call_notice_1"), "and reads her call")


func test_a_joiner_is_told_of_the_slogans_and_the_cache() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var travel := host.get_node("Travel") as IslandTravel
	travel.travel(COAST)
	for reef: int in 3:
		travel.travel(REEF)
	await wait_process_frames(2)
	assert_eq(travel.history.current_index(), 5)
	var host_signs := NpcKeeper.of(host).consignas
	var yuni := host.body(1)
	var order: PackedInt32Array = host_signs.placement(5)["order"]
	for slot: int in order:
		yuni.global_position = host_signs.slogan(slot).global_position
		host_signs.advance(1.0)
		host_signs.send_read(slot)
	assert_not_null(host_signs.cache())
	host_signs.cache().use(yuni)
	assert_true(host_signs.cache().dug)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	var client_signs := NpcKeeper.of(client).consignas
	assert_true(await wait_until(func() -> bool: return client_signs.hint() != null, 6.0), "the joiner sees the slogans")
	assert_eq(client_signs.slogan(0).position, host_signs.slogan(0).position)
	assert_not_null(client_signs.cache(), "and the cache that already shows")
	assert_true(client_signs.cache().dug, "already dug")


func test_a_joiner_is_told_the_inspector_is_bribed() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = _inspector_seed()
	var travel := host.get_node("Travel") as IslandTravel
	travel.travel(COAST)
	travel.travel(REEF)
	await wait_process_frames(2)
	assert_eq(travel.history.current_index(), 3)
	var host_keeper := NpcKeeper.of(host)
	var yuni := host.body(1)
	var garrido := host_keeper.body_of(GARRIDO)
	assert_not_null(garrido)
	if garrido == null:
		return
	yuni.global_position = garrido.global_position
	garrido.interactable.use(yuni)
	PeopleRig.hold(yuni, &"cuc_coin", 1)
	garrido.interactable.use(yuni)
	assert_true(host_keeper.inspectors.bribed(GARRIDO))
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	var client_keeper := NpcKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(GARRIDO) != null, 6.0), "the joiner sees him")
	assert_true(await wait_until(func() -> bool: return client_keeper.inspectors.bribed(GARRIDO), 6.0), "and knows he is bribed")

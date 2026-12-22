extends GutTest
## trade, el-chivato, el-lanchero and candado-de-domino with a host and a client over ENet on
## localhost. Real shells (ShellHarness): the client's asks, tries and hand-overs are intents the
## host decides from its own copy of the client's player; answers go to the asker alone and state
## to every peer. And a session pair (NetHarness): a player who joins late is told each role's
## state. The 1-player cases are in test_trade.gd, test_el_chivato.gd, test_el_lanchero.gd and
## test_candado_de_domino.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"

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


# Both shells in a run, on island `index`, no creatures. Returns [host, client], or [] on a failure.
func _pair_on(index: int) -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	await _travel_to(host, papo, index)
	return [host, papo]


func _travel_to(host: GameShell, papo: GameShell, index: int) -> void:
	while host.travel.history.current_index() < index:
		var next: int = host.travel.history.current_index() + 1
		host.travel.travel(COAST if next == 2 else REEF)
		assert_true(await shells.wait(func() -> bool: return _on_island(papo, next)), "both on island %d" % next)


func test_the_clients_trade_is_decided_on_the_host() -> void:
	var pair: Array[GameShell] = await _pair_on(3)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var host_keeper := NpcKeeper.of(host.session)
	var papo_keeper := NpcKeeper.of(papo.session)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.body_of(&"ramon") != null), "the client sees Ramón")
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	var ramon := host_keeper.body_of(&"ramon")
	assert_almost_eq(papo_keeper.trade.wariness_of(&"ramon"), TraderData.of(&"ramon").wary_start, 0.0001, "the client knows how wary he is")
	# A stranger's ask is refused, and the refusal reaches the client alone.
	papo_on_host.global_position = ramon.global_position + Vector2(8.0, 0.0)
	PeopleRig.hold(papo_on_host, &"coco", 6)
	papo_keeper.trade.send_ask(&"ramon", 0, &"coco")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.trade.last_answer == TradeRules.Answer.NOT_NOW), "no trade before he is met")
	assert_eq(host_keeper.trade.last_answer, -1, "the host's own player was told nothing")
	# Met, the client's ask is paid from the host's copy of the client's inventory.
	ramon.interactable.use(papo_on_host)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.met(&"ramon")), "Papo met him")
	papo_keeper.panel.close()
	host_keeper.trade.advance(1.0)
	papo_keeper.trade.send_ask(&"ramon", 0, &"coco")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.trade.last_answer == TradeRules.Answer.OK), "the host says yes")
	assert_eq(papo_on_host.inventory.count_id(&"coco"), 3, "three cocos taken on the host")
	assert_eq(papo_on_host.inventory.count_id(&"rope"), 1)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.trade.sold_of(&"ramon", 0) == 1), "every peer knows the stock")
	assert_eq(host_keeper.trade.sold_of(&"ramon", 0), 1)
	var papo_own: PlayerBody = papo.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return papo_own.inventory.count_id(&"rope") == 1), "the rope reaches Papo's own inventory")
	# A client cannot name an item it does not hold: the host reads the hand itself.
	host_keeper.trade.advance(1.0)
	papo_keeper.trade.send_ask(&"ramon", 0, &"cuc_coin")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.trade.last_answer == TradeRules.Answer.NOT_NOW))
	assert_eq(papo_on_host.inventory.count_id(&"rope"), 1, "nothing for a forged hand")
	# A gift from the client calms him for the whole party.
	host_keeper.trade.advance(1.0)
	papo_keeper.trade.send_ask(&"ramon", TradeKeeper.GIFT, &"coco")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.trade.last_answer == TradeRules.Answer.GIFT))
	assert_true(await shells.wait(func() -> bool: return papo_keeper.trade.wariness_of(&"ramon") < TraderData.of(&"ramon").wary_start), "the client knows he is calmer")
	assert_eq(host_keeper.trade.wariness_of(&"ramon"), papo_keeper.trade.wariness_of(&"ramon"))


func test_the_clients_tries_at_the_lock_are_scored_on_the_host() -> void:
	var pair: Array[GameShell] = await _pair_on(4)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var host_locks := NpcKeeper.of(host.session).locks
	var papo_locks := NpcKeeper.of(papo.session).locks
	assert_true(await shells.wait(func() -> bool: return papo_locks.box() != null and papo_locks.clue() != null), "the client sees the box and the clue")
	assert_eq(papo_locks.box().position, host_locks.box().position, "on the same spot")
	assert_eq(papo_locks.clue().position, host_locks.clue().position)
	assert_eq(papo_locks.clue().line("es"), host_locks.clue().line("es"), "reading the same")
	assert_true(papo_locks.code_of(4).is_empty(), "the code never leaves the host")
	var code: PackedInt32Array = host_locks.code_of(4)
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	# Papo taps the lock: the dials open on Papo's HUD only.
	papo_on_host.global_position = host_locks.box().global_position
	host_locks.box().interactable.use(papo_on_host)
	assert_true(await shells.wait(func() -> bool: return papo_locks.panel.is_open()), "the dials open for the one who tapped")
	assert_false(host_locks.panel.is_open(), "not on the host's HUD")
	var wrong := PackedInt32Array()
	for value: int in code:
		wrong.append(posmod(value + 2, DominoCode.FACES))
	papo_locks.send_try(wrong)
	assert_true(await shells.wait(func() -> bool: return papo_locks.last_score == DominoCode.score(code, wrong)), "the host's score reaches Papo")
	assert_eq(host_locks.last_score, Vector2i(-1, -1), "and nobody else")
	assert_false(host_locks.box().opened)
	host_locks.advance(host_locks.table.try_gap_s + 0.1)
	papo_locks.send_try(code)
	assert_true(await shells.wait(func() -> bool: return papo_locks.box().opened), "the client sees it open")
	assert_true(host_locks.box().opened)
	assert_false(papo_locks.panel.is_open(), "and its dials close")
	var dropped: int = 0
	for node: Node in host.session.pickups.get_children():
		dropped += 1 if (node as WorldItem).position == host_locks.box().position else 0
	assert_eq(dropped, host_locks.table.loot_picks, "the host dropped the contents")


func test_the_boatman_and_the_informer_are_the_partys() -> void:
	var pair: Array[GameShell] = await _pair_on(4)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var host_keeper := NpcKeeper.of(host.session)
	var papo_keeper := NpcKeeper.of(papo.session)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.body_of(&"yoyo") != null), "the client sees him")
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	var yuni: PlayerBody = host.session.body(1)
	var yoyo := host_keeper.body_of(&"yoyo")
	# The boatman: Papo meets him and hands parts; the motor is the party's.
	yoyo.interactable.use(papo_on_host)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.met(&"yoyo")))
	papo_keeper.panel.close()
	papo_on_host.inventory.add(&"spark_plug", 2)
	yoyo.interactable.use(papo_on_host)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.boatmen.given_of(&"yoyo") == 2), "the client knows two parts are in")
	papo_keeper.panel.close()
	yuni.global_position = yoyo.global_position + Vector2(8.0, 0.0)
	yoyo.interactable.use(yuni)
	host_keeper.panel.close()
	yuni.inventory.add(&"fuel_hose", 1)
	yoyo.interactable.use(yuni)
	assert_eq(host_keeper.last_heard[0], &"yoyo_fixed_1", "the host's player brings the last one")
	host_keeper.panel.close()
	assert_true(await shells.wait(func() -> bool: return papo_keeper.boatmen.fixed_of(&"yoyo")), "the client knows the motor runs")
	assert_true(host.session.run_record.has_flag(BoatmanData.of(&"yoyo").tow_flag))
	# At dusk he leaves on every peer.
	WeatherManager.sky.clock.set_time(DayClock.DUSK_START_S + 1.0, WeatherManager.sky.clock.day)
	host_keeper.boatmen.step(BoatmanData.of(&"yoyo").min_stay_s + 1.0)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.body_of(&"yoyo") == null), "gone on the client")
	assert_null(host_keeper.body_of(&"yoyo"))
	assert_eq(papo_keeper.boatmen.last_notice, "Yoyo salió con el motor tosiendo. Te espera mar afuera pa'l remolque.")
	assert_not_null(papo_keeper.body_of(&"mirta"), "the healer stays")
	# On to the informer's reef, by day.
	WeatherManager.sky.clock.set_time(DayClock.DAY_START_S + 10.0, WeatherManager.sky.clock.day + 1)
	await _travel_to(host, papo, 5)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.body_of(&"eusebio") != null), "the client sees the informer")
	papo_on_host = host.session.body(papo_id)
	yuni = host.session.body(1)
	var eusebio := host_keeper.body_of(&"eusebio")
	# He notices Papo: every peer knows, and his call shows on the client.
	yuni.global_position = eusebio.global_position + Vector2(60.0 * IslandLayout.TILE, 0.0)
	papo_on_host.global_position = eusebio.global_position + Vector2(2.0 * IslandLayout.TILE, 0.0)
	host_keeper.informers.step(0.1)
	assert_eq(host_keeper.informers.state_of(&"eusebio"), InformerWatch.State.SEEN)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.informers.state_of(&"eusebio") == InformerWatch.State.SEEN), "the client knows he was seen")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.last_call == &"eusebio_call_notice_1"), "and reads his call")
	# Papo pays for the party, from the host's copy of his inventory.
	eusebio.interactable.use(papo_on_host)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.met(&"eusebio")))
	papo_keeper.panel.close()
	PeopleRig.hold(papo_on_host, &"cuc_coin", 1)
	eusebio.interactable.use(papo_on_host)
	assert_eq(papo_on_host.inventory.count_id(&"cuc_coin"), 0, "the tribute is taken on the host")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.informers.state_of(&"eusebio") == InformerWatch.State.PAID), "paid, for everyone")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.last_heard.has(&"eusebio_paid_1")))
	papo_keeper.panel.close()
	host_keeper.informers.step(InformerData.of(&"eusebio").grace_s * 2.0)
	assert_false(host.session.run_record.has_flag(InformerKeeper.INFORMED_FLAG), "he informs on neither")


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


# A host alone on reef number `index` of the journey (4 or 5).
func _host_on_reef(index: int) -> CoopSession:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var travel := host.get_node("Travel") as IslandTravel
	travel.travel(COAST)
	while travel.history.current_index() < index:
		travel.travel(REEF)
	await wait_process_frames(2)
	assert_eq(travel.history.current_index(), index)
	return host


func test_a_joiner_is_told_the_informer_is_paid() -> void:
	var host: CoopSession = await _host_on_reef(5)
	var host_keeper := NpcKeeper.of(host)
	var yuni := host.body(1)
	var eusebio := host_keeper.body_of(&"eusebio")
	assert_not_null(eusebio)
	yuni.global_position = eusebio.global_position
	eusebio.interactable.use(yuni)
	PeopleRig.hold(yuni, &"cuc_coin", 1)
	eusebio.interactable.use(yuni)
	assert_eq(host_keeper.informers.state_of(&"eusebio"), InformerWatch.State.PAID)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	var client_keeper := NpcKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(&"eusebio") != null, 6.0), "the joiner sees him")
	assert_true(await wait_until(func() -> bool: return client_keeper.informers.state_of(&"eusebio") == InformerWatch.State.PAID, 6.0), "and knows he is paid")


func test_a_joiner_is_told_how_many_parts_are_in() -> void:
	var host: CoopSession = await _host_on_reef(4)
	var host_keeper := NpcKeeper.of(host)
	var yuni := host.body(1)
	var yoyo := host_keeper.body_of(&"yoyo")
	assert_not_null(yoyo)
	yuni.global_position = yoyo.global_position
	yoyo.interactable.use(yuni)
	yuni.inventory.add(&"spark_plug", 1)
	yoyo.interactable.use(yuni)
	assert_eq(host_keeper.boatmen.given_of(&"yoyo"), 1)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	var client_keeper := NpcKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(&"yoyo") != null, 6.0), "the joiner sees him")
	assert_true(await wait_until(func() -> bool: return client_keeper.boatmen.given_of(&"yoyo") == 1, 6.0), "and how many parts are in")
	assert_false(client_keeper.boatmen.fixed_of(&"yoyo"))


func test_a_joiner_is_told_of_the_box_and_the_traders_mood() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var travel := host.get_node("Travel") as IslandTravel
	travel.travel(COAST)
	for reef: int in 2:
		travel.travel(REEF)
	await wait_process_frames(2)
	assert_eq(travel.history.current_index(), 4)
	var host_keeper := NpcKeeper.of(host)
	var yuni := host.body(1)
	var mirta := host_keeper.body_of(&"mirta")
	assert_not_null(mirta)
	assert_not_null(host_keeper.locks.box())
	yuni.global_position = mirta.global_position
	mirta.interactable.use(yuni)
	PeopleRig.hold(yuni, &"cuc_coin", 2)
	host_keeper.trade.send_ask(&"mirta", TradeKeeper.GIFT, &"cuc_coin")
	assert_eq(host_keeper.trade.last_answer, TradeRules.Answer.GIFT)
	var calmer: float = host_keeper.trade.wariness_of(&"mirta")
	assert_lt(calmer, TraderData.of(&"mirta").wary_start)
	yuni.global_position = host_keeper.locks.box().global_position
	host_keeper.locks.send_try(host_keeper.locks.code_of(4))
	assert_true(host_keeper.locks.box().opened)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	var client_keeper := NpcKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.locks.box() != null, 6.0), "the joiner sees the box")
	assert_true(client_keeper.locks.box().opened, "already open")
	assert_eq(client_keeper.locks.box().position, host_keeper.locks.box().position)
	assert_true(await wait_until(func() -> bool: return is_equal_approx(client_keeper.trade.wariness_of(&"mirta"), calmer), 6.0), "and knows Mirta is calmer")

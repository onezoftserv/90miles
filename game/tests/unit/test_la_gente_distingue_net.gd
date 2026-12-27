extends GutTest
## la-gente-distingue with a host and a client over ENet on localhost. A session pair (NetHarness): the companion a
## friend brought along says who it is to the player who never talked with it, in this run or another, after what it needs
## and what is graver, and once, with no first meeting for the libreta. Real shells (ShellHarness), Yuni hosting and Papo
## joining, along the journey: an errand one of them paid is told by name to the other when they had been asked for it too,
## under the inspector's eye or not, whoever comes after a friend settled with Garrido, Eusebio or Yoyo is not asked for it
## again, and an opened domino padlock names who opened it to whoever is on the island. Who robbed
## the camp is in test_los_otros_balseros_net.gd; what one player alone reads in test_la_gente_distingue_solo.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_la_gente_distingue_net"
const COAST: StringName = &"coast_cay"
const REEF: StringName = &"reef_traps"
const CHINO: StringName = &"el_chino"
const RAMON: StringName = &"ramon"
const GARRIDO: StringName = &"garrido"
const YOYO: StringName = &"yoyo"
const EUSEBIO: StringName = &"eusebio"
const TRAP_FAVOUR: StringName = &"ramon_la_nasa"
const TRAPS_FAVOUR: StringName = &"ramon_las_nasas"
const PHOTO_FAVOUR: StringName = &"ramon_la_foto"
const TRAP: StringName = &"nasa_de_ramon"
const PRESENTO: Array[StringName] = [&"el_chino_presento_1"]
const TIMEOUT_S: float = 6.0
const NOTICE_S: float = 20.0
const CHINO_NPC: String = "npcs/el_chino"

var net: NetHarness
var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	net = null
	shells = null


func after_each() -> void:
	if net != null:
		net.teardown()
	if shells != null:
		shells.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase(CHINO_NPC)
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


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


# `player`, a body of the host's, completes the hold on `point` standing beside it.
func _use(point: NpcBody, player: PlayerBody) -> void:
	player.global_position = point.global_position + Vector2(8.0, 0.0)
	point.interactable.use(player)


# A session pair on the sandbar whose host's player has brought El Chino along: the client's never talked with him.
# Whether he walks with them.
func _with_chino() -> bool:
	# A test copy of the sandbar stands in for the coast cay, El Chino sure to be on it (as test_la_jama_net.gd).
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", CHINO) as NpcData).duplicate(true) as NpcData
	npc.spawn_rules[0].stand_terrains = [] as Array[DataEnums.Terrain]
	npc.spawn_rules[0].chance = 1.0
	GameState.content._cache[CHINO_NPC] = npc
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	(host.get_node("Travel") as IslandTravel).travel(COPY_ID)
	var hosts := NpcKeeper.of(host)
	var clients := NpcKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return clients.body_of(CHINO) != null, TIMEOUT_S), "the client sees El Chino")
	var standing := hosts.body_of(CHINO)
	assert_not_null(standing)
	if standing == null:
		return false
	_use(standing, host.body(1))
	assert_true(PeopleRig.say_yes(host.body(1), standing), "the host's player says yes")
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(host).body_of(CHINO) != null, TIMEOUT_S), "he comes along")
	host.body(1).held_slot = -1
	host.body(net.peer_id(client)).held_slot = -1
	return CompanionKeeper.of(host).body_of(CHINO) != null


func test_the_companion_a_friend_brought_says_who_it_is() -> void:
	if not await _with_chino():
		return
	var host: CoopSession = net.sessions[0]
	var client: CoopSession = net.sessions[1]
	var hosts := NpcKeeper.of(host)
	var clients := NpcKeeper.of(client)
	var chino := CompanionKeeper.of(host).body_of(CHINO)
	var member: CompanionKeeper.Member = CompanionKeeper.of(host).members[CHINO]
	var on_host: PlayerBody = host.body(net.peer_id(client))
	watch_signals(clients)
	# Hungry, he says so first: who he is can wait.
	member.state.hunger = 0.05
	_use_companion(chino, on_host)
	assert_true(await wait_until(func() -> bool: return not clients.last_heard.is_empty(), TIMEOUT_S), "he answers")
	assert_true(String(clients.last_heard[0]).begins_with("el_chino_hungry"), "what he needs comes first: %s" % [clients.last_heard])
	assert_signal_emitted_with_parameters(clients, "heard", [CHINO, clients.last_heard, false])
	# Fed, he says who he is and what the deal is, to this player.
	member.state.hunger = CompanionState.FULL
	clients.last_heard = []
	_use_companion(chino, on_host)
	assert_true(await wait_until(func() -> bool: return clients.last_heard == PRESENTO, TIMEOUT_S), "who he is: %s" % [clients.last_heard])
	assert_signal_emitted_with_parameters(clients, "heard", [CHINO, PRESENTO, false])
	assert_eq(clients._note_for, &"", "no page about somebody found standing on a cay")
	# Once.
	clients.last_heard = []
	_use_companion(chino, on_host)
	assert_true(await wait_until(func() -> bool: return not clients.last_heard.is_empty(), TIMEOUT_S))
	assert_ne(clients.last_heard, PRESENTO, "and not again")
	# Whoever took him along heard it all on the cay.
	hosts.last_heard = []
	_use_companion(chino, host.body(1))
	assert_false(hosts.last_heard.is_empty(), "he answers the host's player")
	assert_ne(hosts.last_heard, PRESENTO, "who knows who he is")


# What the client's player hears of the talk that `chino` has with their body on the host.
func _told_by(chino: CompanionBody, on_host: PlayerBody, clients: NpcKeeper) -> String:
	clients.last_heard = []
	_use_companion(chino, on_host)
	assert_true(await wait_until(func() -> bool: return not clients.last_heard.is_empty(), TIMEOUT_S), "he answers")
	return String(clients.last_heard[0]) if not clients.last_heard.is_empty() else ""


func test_who_it_is_waits_for_what_is_graver_and_is_not_said_to_a_known_face() -> void:
	if not await _with_chino():
		return
	var host: CoopSession = net.sessions[0]
	var clients := NpcKeeper.of(net.sessions[1])
	var chino := CompanionKeeper.of(host).body_of(CHINO)
	var on_host: PlayerBody = host.body(net.peer_id(net.sessions[1]))
	# A friend has died: that first, with no introduction on top of it, and in the hurricane there is only the hurricane.
	host.run_record.set_flag(NewsKeeper.DIED_FLAG)
	host.climate.weather_id = NewsKeeper.QUIET_WEATHER
	assert_eq(await _told_by(chino, on_host, clients), "el_chino_noticias_murio", "who is missing comes first")
	host.climate.weather_id = NewsKeeper.QUIET_WEATHER
	assert_eq(await _told_by(chino, on_host, clients), "el_chino_noticias_huracan", "then what is on top of them")
	host.climate.weather_id = &""
	assert_eq(await _told_by(chino, on_host, clients), String(PRESENTO[0]), "and who he is once it has gone")
	# The same player in a run after it: they know him, and the deal.
	var talk := NpcKeeper.of(host).talk_of(CHINO)
	talk._met.clear()
	on_host.known_by = {CHINO: 1}
	var said: String = await _told_by(chino, on_host, clients)
	assert_true(said.begins_with("el_chino_chat"), "no stranger: %s" % said)
	assert_true(talk.introduction(on_host.get_instance_id(), on_host).is_empty(), "nor later")


func _use_companion(companion: CompanionBody, player: PlayerBody) -> void:
	player.global_position = companion.global_position + Vector2(8.0, 0.0)
	companion.interactable.use(player)


func _on_island(shell: GameShell, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == index


func _go_on(host: GameShell, papo: GameShell, index: int) -> void:
	while host.travel.history.current_index() < index:
		var next: int = host.travel.history.current_index() + 1
		host.travel.travel(COAST if next == 2 else REEF)
		assert_true(await shells.wait(func() -> bool: return _on_island(papo, next)), "both on island %d" % next)


# The first run seed on which Garrido stands on Ramón's reef.
func _garrido_seed() -> int:
	for run_seed: int in range(1, 200):
		if InspectorData.of(GARRIDO).turns_up(run_seed, GARRIDO):
			return run_seed
	return -1


# `shell`'s player heard exactly `lines` from the last talk; the panel is put away.
func _heard(shell: GameShell, lines: Array[StringName], why: String) -> void:
	var keeper := NpcKeeper.of(shell.session)
	assert_true(await shells.wait(func() -> bool: return keeper.last_heard == lines), "%s: %s" % [why, keeper.last_heard])
	keeper.panel.close()
	keeper.last_heard = []


func test_what_a_friend_did_ashore_has_their_name() -> void:
	shells = ShellHarness.new(self)
	var on_seed: int = _garrido_seed()
	var host := shells.add_host("Yuni", func() -> int: return on_seed)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	shells.silence_input()
	await _go_on(host, papo, 3)
	var papos := NpcKeeper.of(papo.session)
	var yuni: PlayerBody = host.session.body(1)
	var his: PlayerBody = host.session.body(shells.peer_id(papo))
	assert_true(await shells.wait(func() -> bool: return papos.body_of(RAMON) != null and papos.body_of(GARRIDO) != null), "Papo sees Ramón and Garrido")
	PeopleRig.empty_hands(yuni)
	PeopleRig.empty_hands(his)
	await _the_errand_under_his_eye(host, papo, yuni, his)
	await _the_inspector(host, papo, yuni, his)
	await _the_errands(host, papo, yuni, his)
	await _go_on(host, papo, 4)
	assert_true(await shells.wait(func() -> bool: return papos.body_of(YOYO) != null and papos.locks.box() != null), "Papo sees Yoyo and the box")
	yuni = host.session.body(1)
	his = host.session.body(shells.peer_id(papo))
	await _the_boatman(host, papo, yuni, his)
	await _the_padlock(host, papo, his)
	await _go_on(host, papo, 5)
	assert_true(await shells.wait(func() -> bool: return papos.body_of(EUSEBIO) != null), "Papo sees Eusebio")
	await _the_informer(host, papo, host.session.body(1), host.session.body(shells.peer_id(papo)))


# Yuni settles with Garrido; Papo, meeting him after, is greeted as somebody of a group that paid.
func _the_inspector(host: GameShell, papo: GameShell, yuni: PlayerBody, his: PlayerBody) -> void:
	var hosts := NpcKeeper.of(host.session)
	var garrido := hosts.body_of(GARRIDO)
	hosts.last_heard = []
	_use(garrido, yuni)
	assert_eq(hosts.last_heard[0], &"garrido_greet_1", "nobody has paid: his fine")
	hosts.panel.close()
	PeopleRig.hold(yuni, &"cuc_coin", 1)
	_use(garrido, yuni)
	assert_true(hosts.inspectors.bribed(GARRIDO))
	hosts.panel.close()
	_use(garrido, his)
	await _heard(papo, [&"garrido_greet_bribed_1", &"garrido_greet_bribed_2"], "paid for already")
	_use(garrido, his)
	await _heard(papo, [&"garrido_chat_bribed_1"], "and he knows him from then on")
	_forget(hosts, GARRIDO, his)
	_use(garrido, his)
	await _heard(papo, [&"garrido_greet_bribed_otra_vez_1", &"garrido_greet_bribed_2"], "a face from another run is not told his name again")
	# la-ultima-lectura "The inspector knows whom he has stopped", with a friend who has paid since.
	for flag: StringName in [InspectorKeeper.FINED_FLAG, InspectorKeeper.CALLED_FLAG]:
		host.session.run_record.set_flag(flag)
		_forget(hosts, GARRIDO, his)
		_use(garrido, his)
		var first: StringName = &"garrido_greet_bribed_multa_1" if flag == InspectorKeeper.FINED_FLAG else &"garrido_greet_bribed_fuga_1"
		await _heard(papo, [first, &"garrido_greet_bribed_2"], "%s: he needs no introduction" % flag)
		host.session.run_record.clear_flag(flag)


# `notice` shows on `shell`'s HUD, once what was there before it (a landing's own words) has been read.
func _shown(shell: GameShell, notice: String) -> void:
	assert_true(await shells.wait(func() -> bool: return shell.hud.notice.shown_text() == notice, NOTICE_S), "on the HUD: %s" % shell.hud.notice.shown_text())


# `his` player as in the next run: not talked with yet, and known from this one.
func _forget(hosts: NpcKeeper, id: StringName, his: PlayerBody) -> void:
	hosts.talk_of(id)._met.erase(his.get_instance_id())
	his.known_by = {id: 1}


# With Garrido there Ramón asks for his wood in other words. Both hear them; Yuni brings it, and Papo reads it.
func _the_errand_under_his_eye(host: GameShell, papo: GameShell, yuni: PlayerBody, his: PlayerBody) -> void:
	var hosts := NpcKeeper.of(host.session)
	var papos := NpcKeeper.of(papo.session)
	var ramon := hosts.body_of(RAMON)
	assert_true(hosts.inspectors.watching(RAMON))
	_use(ramon, yuni)
	hosts.panel.close()
	_use(ramon, his)
	assert_true(await shells.wait(func() -> bool: return papos.last_heard.has(&"ramon_watched_ramon_la_nasa_offer_1")), "asked in a low voice: %s" % [papos.last_heard])
	papos.panel.close()
	yuni.inventory.add(&"driftwood", 2)
	_use(ramon, yuni)
	hosts.panel.close()
	# The lobster he pays with is contraband, and Garrido is not settled with yet.
	PeopleRig.empty_hands(yuni)
	assert_true(await shells.wait(func() -> bool: return not papos.last_notice.is_empty()), "Papo is told")
	assert_eq(papos.last_notice, "Yuni ya cumplió ese encargo: lo de Ramón.")
	await _shown(papo, papos.last_notice)
	assert_eq(hosts.last_notice, "", "Yuni knows what she did")
	papos.last_notice = ""


# Garrido settled with, both are asked for the traps; Yuni brings them. What Papo never heard of stays hers.
func _the_errands(host: GameShell, papo: GameShell, yuni: PlayerBody, his: PlayerBody) -> void:
	var hosts := NpcKeeper.of(host.session)
	var papos := NpcKeeper.of(papo.session)
	var ramon := hosts.body_of(RAMON)
	var told: Array[StringName] = []
	papos.favour_changed.connect(func(_id: StringName, quest_id: StringName, _done: bool) -> void: told.append(quest_id))
	hosts.set_favour.rpc(String(RAMON), String(PHOTO_FAVOUR), true, 1)
	assert_true(await shells.wait(func() -> bool: return told.size() == 1))
	assert_eq(papos.last_notice, "", "Papo never heard of the photo")
	_use(ramon, his)
	assert_true(await shells.wait(func() -> bool: return papos.offers_heard.has(TRAPS_FAVOUR)), "Papo is asked for the traps")
	papos.panel.close()
	assert_eq(papos.errand_lines().size(), 1, "it is in his libreta")
	# To a player who has gone to sea it says nothing, and a joiner's word names nobody.
	papo.session.body(shells.peer_id(papo)).left_island = true
	hosts.set_favour.rpc(String(RAMON), String(TRAPS_FAVOUR), true, 1)
	assert_true(await shells.wait(func() -> bool: return told.size() == 2))
	assert_eq(papos.last_notice, "", "at sea there are no errands")
	papo.session.body(shells.peer_id(papo)).left_island = false
	hosts.set_favour.rpc(String(RAMON), String(TRAPS_FAVOUR), true)
	assert_true(await shells.wait(func() -> bool: return told.size() == 3))
	assert_eq(papos.last_notice, "", "told as done before he came")
	hosts.set_favour.rpc(String(RAMON), String(TRAPS_FAVOUR), false)
	assert_true(await shells.wait(func() -> bool: return told.size() == 4))
	yuni.inventory.add(TRAP, 4)
	_use(ramon, yuni)
	hosts.panel.close()
	assert_true(hosts.talk_of(RAMON).is_done(TRAPS_FAVOUR), "Yuni brought them")
	assert_true(await shells.wait(func() -> bool: return papos.last_notice == "Yuni ya cumplió ese encargo: lo de Ramón."), papos.last_notice)
	assert_true(papos.errand_lines().is_empty(), "and it is off his libreta")
	assert_eq(hosts.last_notice, "")


# Yuni brings Yoyo his parts; he greets Papo with the tow.
func _the_boatman(host: GameShell, papo: GameShell, yuni: PlayerBody, his: PlayerBody) -> void:
	var hosts := NpcKeeper.of(host.session)
	var yoyo := hosts.body_of(YOYO)
	_use(yoyo, yuni)
	hosts.panel.close()
	yuni.inventory.add(&"spark_plug", 2)
	yuni.inventory.add(&"fuel_hose", 1)
	_use(yoyo, yuni)
	hosts.panel.close()
	assert_true(hosts.boatmen.fixed_of(YOYO), "the motor runs")
	NpcKeeper.of(papo.session).last_heard = []
	_use(yoyo, his)
	await _heard(papo, [&"yoyo_greet_remolque_1"], "he asks for no parts he has")
	# What he says of the weather after it is not that the motor is broken.
	for line: StringName in [&"yoyo_noticias_turbonada", &"yoyo_noticias_neblina_b", &"yoyo_noticias_caloron_b"]:
		var says := hosts.talk_of(YOYO).line(line)
		assert_true(says.conditions.any(func(each: ConditionData) -> bool: return each.negate and each.ref_id == &"lanchero_tow"), "%s" % line)
	# His tow goes with the first raft that leaves (LancheroTow.applied): whoever stays is not asked for parts he has.
	host.session.run_record.clear_flag(&"lanchero_tow")
	_use(yoyo, his)
	await _heard(papo, [&"yoyo_sin_remolque_1"], "the rope is gone too")
	_forget(hosts, YOYO, his)
	_use(yoyo, his)
	await _heard(papo, [&"yoyo_sin_remolque_1"], "also to a face he knows, met for the first time in the run")


# Papo dials the code: he reads what the lock did, Yuni who opened it. Forced, the same the other way round.
func _the_padlock(host: GameShell, papo: GameShell, his: PlayerBody) -> void:
	var hosts := NpcKeeper.of(host.session).locks
	var papos := NpcKeeper.of(papo.session).locks
	his.global_position = hosts.box().global_position
	hosts.advance(hosts.table.try_gap_s + 0.1)
	papos.send_try(hosts.code_of(4))
	assert_true(await shells.wait(func() -> bool: return papos.box().opened), "it opens")
	assert_eq(papos.last_notice, "El candado cedió sin un ruido.", "who opened it reads what they always did")
	assert_eq(hosts.last_notice, "Papo abrió una caja con candado de dominó, sin un ruido.")
	await _shown(host, hosts.last_notice)
	hosts.set_open.rpc(4, true, 1)
	assert_eq(hosts.last_notice, "El candado saltó. Lo oyó medio cayo.")
	assert_true(await shells.wait(func() -> bool: return papos.last_notice == "Yuni le reventó el candado de dominó a una caja. Lo oyó medio cayo."), papos.last_notice)
	# At sea it is none of his.
	var opened: Array[int] = []
	papos.box_opened.connect(func(index: int, _forced: bool) -> void: opened.append(index))
	papos.last_notice = ""
	papo.session.body(shells.peer_id(papo)).left_island = true
	hosts.set_open.rpc(4, true, 1)
	assert_true(await shells.wait(func() -> bool: return not opened.is_empty()))
	assert_eq(papos.last_notice, "", "Papo has put to sea")
	papo.session.body(shells.peer_id(papo)).left_island = false


# Yuni pays Eusebio's tribute; he wants nothing of Papo that day.
func _the_informer(host: GameShell, papo: GameShell, yuni: PlayerBody, his: PlayerBody) -> void:
	var hosts := NpcKeeper.of(host.session)
	var eusebio := hosts.body_of(EUSEBIO)
	hosts.last_heard = []
	_use(eusebio, yuni)
	assert_eq(hosts.last_heard[0], &"eusebio_greet_1", "nobody has paid: his little something")
	hosts.panel.close()
	PeopleRig.hold(yuni, &"cuc_coin", 1)
	_use(eusebio, yuni)
	hosts.panel.close()
	assert_eq(hosts.informers.state_of(EUSEBIO), InformerWatch.State.PAID)
	NpcKeeper.of(papo.session).last_heard = []
	_use(eusebio, his)
	await _heard(papo, [&"eusebio_greet_paid_1", &"eusebio_greet_paid_2"], "paid for already")
	_use(eusebio, his)
	await _heard(papo, [&"eusebio_chat_paid_1"], "and he knows him from then on")
	_forget(hosts, EUSEBIO, his)
	_use(eusebio, his)
	await _heard(papo, [&"eusebio_greet_paid_otra_vez_1", &"eusebio_greet_paid_2"], "a face from another run is not told his name again")

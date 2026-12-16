extends GutTest
## el-fardo over the network (coop-networking "The bale on every peer"). Over ENet on localhost with
## bare islands (NetHarness, as test_crossing_flotsam_net.gd): the client's hold from the deck takes the
## bale on the host, into the client's bag on both peers, the host sets the run flag its owners come
## for (mirrored to the client as every run flag), and both peers read the taken line. With real shells (ShellHarness, as
## test_el_chapuzon_net.gd): Yuni hosting and Papo land on the coast cay in a run that took the bale;
## at nightfall the owners come ashore on both screens and Papo reads their notice; Tito, joining after,
## sees them ashore and reads no notice. The 1-player cases are in test_el_fardo.gd and
## test_el_fardo_solo.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const K := CrossingBeat.Kind
const TIMEOUT_S: float = 6.0
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const COAST: StringName = &"coast_cay"
const OWNERS: StringName = &"lancheros_del_fardo"
## Ten in the morning (DayClock: 06:00 at 0 s, 30 s an hour) and a little after nightfall.
const MORNING_S: float = 120.0
const NIGHT_S: float = DayClock.NIGHT_START_S + 10.0

var net: NetHarness
var shells: ShellHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
var tuning: FardoTuning = FardoTuning.standard()
var _deal_chance: float = 0.5


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(MORNING_S)
	ChainVariants.pin(COAST, &"")
	_deal_chance = SmugglersData.of(OWNERS).deal_chance
	SmugglersData.of(OWNERS).deal_chance = 1.0


func after_each() -> void:
	if net != null:
		net.teardown()
		net = null
	if shells != null:
		shells.teardown()
		shells = null
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	SmugglersData.of(OWNERS).deal_chance = _deal_chance
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


# --- the bale at sea, bare islands --------------------------------------------------------------

func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


func _bale() -> int:
	return CrossingFardo.piece(CrossingTuning.standard())


func test_a_client_takes_the_bale_and_both_read_the_taken_line() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var client_id: int = net.peer_id(client)
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(1)
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with both")
	var hosts := host.get_node_or_null("Crossing0") as Crossing
	var theirs := await _crossing_on(client)
	if hosts == null or theirs == null:
		fail_test("no crossing")
		return
	# Both plans become one with the bale in lane 3, three seconds on.
	var arrives_s: float = hosts.elapsed_s + 3.0
	hosts.plan = CrossingPlan.create(600.0, [CrossingBeat.create(arrives_s, K.FLOTSAM, 3, _bale())] as Array[RefCounted])
	theirs.plan = CrossingPlan.create(600.0, [CrossingBeat.create(arrives_s, K.FLOTSAM, 3, _bale())] as Array[RefCounted])
	var deck := hosts.deck_rect()
	var edge := Vector2(deck.end.x - 1.0, deck.get_center().y)
	hosts.body_of(client_id).global_position = edge
	theirs.body_of(client_id).global_position = edge
	# A press locks what it reaches when it starts, so the client presses as the bale comes alongside.
	assert_true(await wait_until(func() -> bool: return hosts.elapsed_s >= arrives_s - 0.3, TIMEOUT_S))
	theirs.body_of(client_id).intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(await wait_until(func() -> bool: return hosts.taken.has(0), TIMEOUT_S), "the host gives the client the bale")
	theirs.body_of(client_id).intent = MoveIntent.new()
	assert_eq(hosts.fardo.taker, client_id, "the client took it")
	assert_eq(host.body(client_id).inventory.count_id(tuning.item_id), 1, "in the client's bag on the host")
	assert_true(host.run_record.has_flag(tuning.taken_flag), "the host keeps the flag its owners come for")
	assert_eq(hosts.fardo.line_for(hosts, "es"), tuning.taken_line[0], "the host reads the taken line")
	var told := func() -> bool: return theirs.fardo.taker == client_id and theirs.fardo.line_for(theirs, "es") == tuning.taken_line[0]
	assert_true(await wait_until(told, TIMEOUT_S), "and so does the client, from the host's take")
	var owned := func() -> bool: return client.body(client_id).inventory.count_id(tuning.item_id) == 1
	assert_true(await wait_until(owned, TIMEOUT_S), "the bale in the client's own bag")
	var mirrored := func() -> bool: return client.run_record.has_flag(tuning.taken_flag)
	assert_true(await wait_until(mirrored, TIMEOUT_S), "the flag is mirrored to the client, as every run flag")


# --- the owners on land, real shells -------------------------------------------------------------

static func _smugglers(shell: GameShell) -> SmugglersKeeper:
	var keeper := NpcKeeper.of(shell.session) if is_instance_valid(shell.session) else null
	return keeper.smugglers if keeper != null else null


static func _on_the_coast(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_index() == 2 \
		and is_instance_valid(shell.island) and shell.island.layout.chain_family == DataEnums.ChainFamily.COAST


static func _owners_stand(shell: GameShell) -> bool:
	var keeper := NpcKeeper.of(shell.session) if is_instance_valid(shell.session) else null
	return keeper != null and keeper.body_of(OWNERS) != null


func test_the_owners_arrival_reaches_the_client_and_a_joiner_sees_them_with_no_notice() -> void:
	NetManager.start_solo()
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	# The bale was taken on the crossing (test_a_client_takes_the_bale_and_both_read_the_taken_line).
	host.session.run_record.set_flag(tuning.taken_flag)
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool:
		return _on_the_coast(host) and _on_the_coast(papo) and _owners_stand(host) and _owners_stand(papo) \
			and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the coast cay, the owners placed on both")
	if not landed.call():
		return
	shells.silence_input()
	var hosts := _smugglers(host)
	var papos := _smugglers(papo)
	var crew: NpcBody = NpcKeeper.of(papo.session).body_of(OWNERS)
	assert_false(papos.is_ashore(OWNERS), "by day they are out at sea")
	assert_false(crew.visible)
	# One process holds both peers' sky: the host stops sending it on a change (as test_el_chapuzon_net.gd)
	# and the night falls on the stopped sky.
	if host.session.sky.changed.is_connected(host.session.send_sky):
		host.session.sky.changed.disconnect(host.session.send_sky)
	WeatherManager.stop()
	await wait_seconds(0.5)
	WeatherManager.sky.start_at(NIGHT_S)
	var arrive: String = NpcTalk.create(GameState.content.get_entry(&"npcs", OWNERS) as NpcData, GameState.content).form_text(SmugglersKeeper.ARRIVE_NOTICE, "es")
	var told := func() -> bool: return papos.arrival_notice == arrive and papos.is_ashore(OWNERS)
	assert_true(await shells.wait(told, SYNC_S), "their boat runs up on Papo's beach too, with the notice")
	assert_true(crew.visible, "Papo sees them")
	assert_eq(hosts.arrival_notice, arrive, "the host reads it too")
	# Tito joins after: he sees them ashore and is told nothing.
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return _on_the_coast(tito) and tito.session.body(shells.peer_id(tito)) != null and _owners_stand(tito) \
			and _smugglers(tito).is_ashore(OWNERS)
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the coast cay and has them ashore")
	assert_eq(_smugglers(tito).arrival_notice, "", "a joiner reads no notice")

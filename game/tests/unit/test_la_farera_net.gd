extends GutTest
## la-farera with a host and a client over ENet on localhost (NetHarness), on a two-island journey
## whose last island is the lighthouse key (restored after each test; never a pinned seed): Caridad
## and Alfredo stand at the keeper's house on both peers. The client's player meets her on the host and
## her two drums lie at the same spots on the client; hauled and paid on the host, the lamp's flag
## reaches the client with the letter's ask (a downed Maestro in the party earns no medal). With Alfredo along, the client's player hears the
## letter's question; its pick, sent to the host, sets the flag every peer reads and plays her answer
## to that player alone. The host's own player cannot answer for it, a pick for a line not last heard
## changes nothing, and the pick is taken once. The final crossing leaves the lit lighthouse on both
## peers: half the Stream's push on each, and the beam drawn on the client. (The harness turns the
## island's creatures off.)

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const CARIDAD: StringName = &"caridad"
const ALFREDO: StringName = &"alfredo"
const CHAIN: StringName = &"lighthouse_caridad"
const DRUM: StringName = &"bidon"
const LETTER: StringName = &"carta_de_caridad"
const LAMP: StringName = &"caridad_lamp"
const TOLD_FLAG: StringName = &"caridad_verdad"
const KEPT_FLAG: StringName = &"caridad_callado"
const RUN_SEED: int = 3
const TIMEOUT_S: float = 8.0
## Two islands are built in this process for each landing: give it the solo landing's time.
const LAND_S: float = 20.0
const GREET: Array[StringName] = [&"caridad_greet_1", &"caridad_greet_2"]
const OFFER: Array[StringName] = [&"caridad_el_queroseno_offer_1", &"caridad_el_queroseno_offer_2", &"caridad_el_queroseno_offer_3"]
const DONE: Array[StringName] = [&"caridad_el_queroseno_done_1", &"caridad_el_queroseno_done_2", &"caridad_el_queroseno_done_3"]
const CARTA_OFFER: Array[StringName] = [&"caridad_la_carta_offer_1", &"caridad_la_carta_offer_2", &"caridad_la_carta_offer_3"]
const ASKED: StringName = &"caridad_la_carta_done_alfredo_3"
const CARTA_ALFREDO: Array[StringName] = [&"caridad_la_carta_done_alfredo_1", &"caridad_la_carta_done_alfredo_2", ASKED]
const TOLD: Array[StringName] = [&"caridad_la_carta_told_1", &"caridad_la_carta_told_2", &"caridad_la_carta_told_3"]

var net: NetHarness
var rng := RandomNumberGenerator.new()


# el-faro-apagado: these cases need Caridad's lighthouse, so the lighthouse key is pinned to its
# standard variant for the whole file (a run seed's own draw may give the dark lighthouse, which has no Caridad).
func before_all() -> void:
	ChainVariants.pin(&"lighthouse_caridad", &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	Journey.use(null)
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


# What the shell does when a route starts: every peer launches the crossing. The island's routes are
# made again on each island, so this is hooked once the party stands on the one it leaves.
func _launch_crossings(session: CoopSession) -> void:
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func _on_island(session: CoopSession, index: int) -> bool:
	var travel := _travel(session)
	return travel.island != null and travel.history.current_index() == index


func _drums(session: CoopSession) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == DRUM:
			found.append(item.position)
	found.sort()
	return found


func _crossing_on(session: CoopSession) -> Crossing:
	var found: Array[Crossing] = []
	var built := func() -> bool:
		for child: Node in session.get_children():
			var crossing := child as Crossing
			if crossing != null and not crossing.is_queued_for_deletion() and crossing.plan != null:
				found.append(crossing)
				return true
		return false
	if not await wait_until(built, TIMEOUT_S):
		return null
	return found[0]


# The host's player and the client's on the lighthouse key, the journey's last island, Caridad and
# Alfredo standing on both peers.
func _on_the_lighthouse() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = RUN_SEED
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(CHAIN)
	assert_true(await wait_until(func() -> bool: return _on_island(host, 2) and _on_island(client, 2), LAND_S), "both on the lighthouse key")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(CARIDAD) != null and NpcKeeper.of(client).body_of(ALFREDO) != null, TIMEOUT_S), "the client sees Caridad and Alfredo")
	var pair: Array[CoopSession] = [host, client]
	return pair


func test_a_client_lights_the_lamp_tells_her_and_crosses_by_her_light() -> void:
	var pair := await _on_the_lighthouse()
	var host := pair[0]
	var client := pair[1]
	var keeper := NpcKeeper.of(host)
	var client_keeper := NpcKeeper.of(client)
	var standing := keeper.body_of(CARIDAD)
	var alfredo := keeper.body_of(ALFREDO)
	assert_not_null(standing, "Caridad on the host")
	assert_not_null(alfredo, "Alfredo on the host")
	if standing == null or alfredo == null:
		return
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	for peer: int in host.peer_ids():
		host.body(peer).background_id = &"pescador"
	# The client's player meets her on the host: the kerosene's ask, and the drums at the same spots.
	assert_eq(_drums(host), [] as Array[Vector2], "no drum before she asks")
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard == GREET + OFFER, TIMEOUT_S), "the client's player hears her ask")
	assert_true(keeper.last_heard.is_empty(), "not the host's player")
	var drums := _drums(host)
	assert_eq(drums.size(), 2, "two drums on the host")
	assert_true(await wait_until(func() -> bool: return _drums(client) == drums, TIMEOUT_S), "at the same spots on the client")
	# Hauled and paid on the host (it keeps every bag): the lamp's flag reaches the client.
	for node: Node in host.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == DRUM:
			on_host.global_position = item.global_position
			item.interactable.use(on_host)
	assert_eq(on_host.inventory.count_id(DRUM), 2)
	assert_true(await wait_until(func() -> bool: return _drums(client).is_empty(), TIMEOUT_S), "gone from the client's shore")
	# The host's player is a Maestro, but downed: the medal needs one standing.
	var teacher := host.body(1)
	teacher.background_id = &"maestro"
	teacher.meters.downed_time_left_s = 60.0
	teacher.meters.downed = true
	client_keeper.last_heard = []
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard == DONE + CARTA_OFFER, TIMEOUT_S), "her plain thanks and the letter's ask")
	teacher.meters.downed = false
	teacher.meters.downed_time_left_s = 0.0
	assert_false(teacher.meters.dead, "he got up")
	assert_true(host.run_record.has_flag(LAMP), "the lamp burns")
	assert_false(host.run_record.has_flag(&"keepsake_medalla_caridad"), "no medal for a downed Maestro")
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(LAMP), TIMEOUT_S), "and the client knows it")
	# Alfredo joins on the client's talk.
	on_host.global_position = alfredo.global_position + Vector2(8.0, 0.0)
	alfredo.interactable.use(on_host)
	assert_true(PeopleRig.say_yes(on_host, alfredo), "he asks, and the client says yes")
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(host).has_joined(ALFREDO), TIMEOUT_S), "the doctor joins")
	# The letter: his whisper and her question reach the client's player; the letter is in its bag.
	client_keeper.last_heard = []
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard == CARTA_ALFREDO, TIMEOUT_S), "his whisper, her question")
	assert_eq(on_host.inventory.count_id(LETTER), 1, "the letter in the client's player's bag")
	assert_eq(keeper.choices.offer_of(client_id), {"npc": CARIDAD, "line": ASKED}, "the host holds what that player heard")
	assert_false(keeper.choices.decide(1, CARIDAD, ASKED, &"callar"), "the host's own player cannot answer for it")
	# A pick for a line not last heard changes nothing; the right one is taken on the host.
	client_keeper.choices.send_ask(CARIDAD, &"caridad_la_carta_after_alfredo_1", &"callar")
	client_keeper.last_heard = []
	client_keeper.choices.send_ask(CARIDAD, ASKED, &"verdad")
	assert_true(await wait_until(func() -> bool: return host.run_record.has_flag(TOLD_FLAG), TIMEOUT_S), "told, on the host")
	assert_false(host.run_record.has_flag(KEPT_FLAG), "the stale pick changed nothing")
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(TOLD_FLAG), TIMEOUT_S), "every peer reads it")
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard == TOLD, TIMEOUT_S), "her answer to the one who told")
	assert_true(keeper.last_heard.is_empty(), "not to the host's player")
	client_keeper.choices.send_ask(CARIDAD, ASKED, &"callar")
	await wait_process_frames(10)
	assert_false(host.run_record.has_flag(KEPT_FLAG), "taken once")
	# The final crossing leaves the lit lighthouse: half the Stream on both peers, the beam on the client.
	assert_true(_travel(host).is_final_crossing(), "leaving the lighthouse ends this journey")
	_launch_crossings(host)
	_launch_crossings(client)
	var site := host.get_node_or_null("RaftSite") as BuildSite
	assert_not_null(site, "the raft site")
	if site == null:
		return
	var builder := host.body(1)
	for peer: int in host.peer_ids():
		host.body(peer).global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		builder.inventory.add(id, site.recipe.inputs[id])
	site.deposit(builder)
	site.work(1.0)
	var raft := host.get_node_or_null("Raft") as Node2D
	assert_not_null(raft, "the raft")
	if raft == null:
		return
	for peer: int in host.peer_ids():
		host.body(peer).global_position = raft.global_position
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with both")
	var mine := await _crossing_on(host)
	var theirs := await _crossing_on(client)
	assert_not_null(mine, "the host's crossing")
	assert_not_null(theirs, "the client's crossing")
	if mine == null or theirs == null:
		return
	var tuning := EstrechoTuning.standard()
	var eased: float = tuning.current_tiles_per_s * tuning.beam_current_factor
	assert_true(mine.in_strait and mine.lamp_lit, "the host's crossing rides the Strait by her light")
	assert_true(await wait_until(func() -> bool: return theirs.in_strait, TIMEOUT_S), "so does the client's")
	assert_true(theirs.lamp_lit, "lit on the client too")
	assert_almost_eq(mine.route.current_tiles_per_s, eased, 0.0001, "half the Stream on the host")
	assert_almost_eq(theirs.route.current_tiles_per_s, eased, 0.0001, "and on the client")
	assert_not_null(theirs.get_node_or_null(NodePath(String(FaroBeamView.NODE_NAME))), "her beam on the client's sea")

extends GutTest
## por-que-se-mueve, a-bordo-no and al-despertar over ENet on localhost (NetHarness), a host and one client: what a
## player reads about their own body is made on their own peer from what it has synced, so a client reads its own
## bill on waking, its own "not now" and its own strength in the water, and the others do not.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 8.0
const M := DataEnums.Meter

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()


func _on_the_sandbar(session: CoopSession) -> void:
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


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_on_the_sandbar)
	var client := await net.join(_on_the_sandbar)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = [host, client]
	return pair


func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


# Both players build the raft and the host launches it; the host's crossing gets a 600 s plan.
func _raft_for_both(host: CoopSession) -> Crossing:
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
	var crossing := host.get_node_or_null("Crossing0") as Crossing
	if crossing != null:
		crossing.plan = CrossingPlan.create(600.0)
	return crossing

# --- by a fire at night, on bare ground (test_rest_and_sleep_net's stage) -------------------------------

func _by_a_fire(session: CoopSession) -> void:
	session.spawn_points = [Vector2(40.0, 56.0), Vector2(72.0, 56.0), Vector2(104.0, 56.0), Vector2(136.0, 56.0)] as Array[Vector2]
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.setup(session)


func _keeper(session: CoopSession) -> RestKeeper:
	return session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


func _bars(session: CoopSession, peer: int) -> MetersHud:
	var hud := (load("res://scenes/ui/meters_hud.tscn") as PackedScene).instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(session.body(peer).meters)
	return hud


func test_a_client_that_wakes_reads_its_own_bill() -> void:
	var fire := Node2D.new()
	add_child_autofree(fire)
	fire.global_position = Vector2(40.0, 56.0)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	var host := net.add_host(_by_a_fire)
	var client := await net.join(_by_a_fire)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var body := host.body(peer)
	body.meters.energy = 20.0
	body.meters.health = 50.0
	var theirs := _bars(client, peer)
	var mine := _bars(host, 1)
	assert_true(await wait_until(func() -> bool: return client.body(peer).meters.energy < 21.0 and client.body(peer).meters.health < 52.0, TIMEOUT_S))
	_keeper(client).ask_rest()
	assert_true(await wait_until(func() -> bool: return client.body(peer).rest_state != 0, TIMEOUT_S))
	await wait_process_frames(5)
	assert_eq(_keeper(client).overlay.health_shown(), -1.0, "con-un-ojo-abierto: the host is up, so the client's own HUD is in sight")
	body.meters.energy = 60.0
	body.meters.hunger -= 10.0
	assert_true(await wait_until(func() -> bool: return client.body(peer).meters.energy >= 60.0, TIMEOUT_S))
	_keeper(client).ask_wake()
	assert_true(await wait_until(func() -> bool: return theirs.why_tags().word_of(M.ENERGY).begins_with("+4"), TIMEOUT_S), "told on their screen: " + theirs.why_tags().word_of(M.ENERGY))
	assert_has(["-10", "-11"], theirs.why_tags().word_of(M.HUNGER), "and what the wait itself took")
	assert_eq(mine.why_tags().word_of(M.ENERGY), "", "and nothing to whoever stayed up")


func test_a_hurt_client_sees_their_salud_over_closed_eyes() -> void:
	var fire := Node2D.new()
	add_child_autofree(fire)
	fire.global_position = Vector2(40.0, 56.0)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	var host := net.add_host(_by_a_fire)
	var client := await net.join(_by_a_fire)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	host.body(peer).meters.health = 50.0
	assert_true(await wait_until(func() -> bool: return client.body(peer).meters.health < 52.0, TIMEOUT_S))
	_keeper(client).ask_rest()
	_keeper(host).ask_rest()
	assert_true(await wait_until(func() -> bool: return _keeper(client).overlay.health_shown() > 0.0, TIMEOUT_S), "a hurt client sees their Salud over closed eyes")
	assert_eq(_keeper(host).overlay.health_shown(), -1.0, "and a whole host only their energy")


func test_a_client_refused_in_the_afternoon_reads_what_helps() -> void:
	var host := net.add_host(_by_a_fire)
	var client := await net.join(_by_a_fire)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	for session: CoopSession in [host, client] as Array[CoopSession]:
		session.climate.phase = DataEnums.DayPhase.DAY
		session.climate.time_of_day_s = 300.0
	host.body(peer).meters.energy = 10.0
	assert_true(await wait_until(func() -> bool: return client.body(peer).meters.energy < 20.0, TIMEOUT_S))
	_keeper(client).ask_rest()
	assert_true(await wait_until(func() -> bool: return _keeper(client).last_note == RestKeeper.Note.NOT_TIME, TIMEOUT_S))
	assert_string_contains(_keeper(client).note_text(RestKeeper.Note.NOT_TIME), "Mientras, párate a coger aire y come algo.")
	assert_false(_keeper(host).note_text(RestKeeper.Note.NOT_TIME).contains("Mientras"), "the rested host has no use for it")


func test_a_client_reads_the_music_a_friend_plays_and_the_sea_water_they_drank() -> void:
	var host := net.add_host(_by_a_fire)
	var client := await net.join(_by_a_fire)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var theirs := _bars(client, peer)
	var body := host.body(peer)
	body.meters.morale = 40.0
	body.meters.energy = 60.0
	# Only the host knows what they drank: their own screen has how fast Sed falls.
	body.meters.add_over_time(M.THIRST, -30.0, 120.0)
	host.body(1).background_id = &"musico"
	var sabor := Sabor.of(host.body(1))
	sabor.value = sabor.tuning.max_value
	assert_true(sabor.play())
	assert_true(await wait_until(func() -> bool: return theirs.why_key(M.MORALE) == MeterWhy.MUSIC, TIMEOUT_S), "a song gives more than company: %s" % theirs.why_key(M.MORALE))
	assert_true(await wait_until(func() -> bool: return theirs.why_key(M.ENERGY) == MeterWhy.MUSIC, TIMEOUT_S), "the bolero gives strength too")
	assert_true(await wait_until(func() -> bool: return theirs.why_key(M.THIRST) == MeterWhy.SALT, 2.0 * TIMEOUT_S), "and the salt takes water: %s" % theirs.why_key(M.THIRST))


# --- at sea -------------------------------------------------------------------------------------------

func test_a_client_in_the_water_is_told_in_time_on_its_own_screen() -> void:
	var pair := await _pair()
	var host_crossing := _raft_for_both(pair[0])
	var theirs := await _crossing_on(pair[1])
	if host_crossing == null or theirs == null:
		assert_not_null(theirs)
		return
	var peer: int = net.peer_id(pair[1])
	for slot: InventorySlot in pair[0].body(peer).inventory.slots:
		slot.clear()
	var hud := theirs.get_node("Hud") as CrossingHud
	var host_hud := host_crossing.get_node("Hud") as CrossingHud
	assert_true(await wait_until(func() -> bool: return pair[1].body(peer).inventory.slots[0].is_empty(), TIMEOUT_S))
	host_crossing.throw_in(peer)
	assert_true(await wait_until(func() -> bool: return hud.current_line("es").begins_with("¡Al agua! Súbete"), TIMEOUT_S), "the fall is said to who fell: " + hud.current_line("es"))
	assert_false(host_hud.current_line("es").begins_with("¡Al agua! Súbete"))
	pair[0].body(peer).meters.energy = theirs.tuning.pace_drain_per_s * 6.0
	assert_true(await wait_until(func() -> bool: return hud.danger_line("es") == "¡Súbete ya, que sin fuerza te ahogas!", TIMEOUT_S), hud.danger_line("es"))
	assert_eq(host_hud.danger_line("es"), "", "aboard nobody reads another's strength as their own")
	pair[0].body(peer).meters.energy = 0.0
	assert_true(await wait_until(func() -> bool: return hud.danger_line("es") == "¡Te ahogas! ¡Súbete!", TIMEOUT_S), hud.danger_line("es"))

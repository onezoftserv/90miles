extends GutTest
## a-bordo with a host and a client over ENet on localhost (NetHarness), on a test copy of the sandbar
## that offers the wreck: Papo joins; while he stands beyond the launch's boarding radius the client's
## own launch prompt says "Papo se queda" from what the host synced; then he boards the launch with both
## players and every peer draws him seated on the crossing's deck, from the record the host sent.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_a_bordo_net"
const COAST: StringName = &"coast_cay"
const PAPO: StringName = &"papo"
const TIMEOUT_S: float = 6.0

var net: NetHarness
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	copy.route_ids = [&"raft", &"wreck_repair"] as Array[StringName]
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	WeatherManager.stop()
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


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func _wreck(session: CoopSession) -> RouteSighting:
	return (session.get_node("Routes") as IslandRoutes).sightings.get(&"wreck_repair") as RouteSighting


func test_every_peer_warns_he_stays_and_draws_him_aboard() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COAST)
	assert_true(await wait_until(func() -> bool: return _travel(client).island != null and _travel(client).island.layout.id == COAST, TIMEOUT_S), "both on the coast cay")
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return _travel(client).island != null and _travel(client).island.layout.id == COPY_ID and NpcKeeper.of(client).body_of(PAPO) != null, TIMEOUT_S), "the client sees Papo by the wreck")
	var standing := NpcKeeper.of(host).body_of(PAPO)
	assert_not_null(standing)
	if standing == null:
		return
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	var yuni: PlayerBody = host.body(1)
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	assert_true(PeopleRig.say_yes(on_host, standing), "he asks, and the client says yes")
	var host_keeper := CompanionKeeper.of(host)
	var client_keeper := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(PAPO) != null and client_keeper.has_joined(PAPO), TIMEOUT_S), "he joins on every peer")
	var wreck_host := _wreck(host)
	var wreck_client := _wreck(client)
	assert_not_null(wreck_client, "the client has the wreck")
	if wreck_client == null:
		return
	var route: RouteData = wreck_host.route
	var radius_px: float = route.board_radius_tiles * PlayerBody.TILE_SIZE
	# The party walks off; he follows, beyond the launch's boarding radius, as the client sees him.
	var far := Vector2.INF
	for cell: Vector2i in NpcPlacement.free_cells(_travel(host).island.built):
		var at := IslandLayout.cell_center(cell)
		if at.distance_to(wreck_host.global_position) > radius_px + 6.0 * PlayerBody.TILE_SIZE:
			far = at
			break
	assert_ne(far, Vector2.INF, "a spot far from the wreck")
	yuni.global_position = far
	on_host.global_position = far
	var papo_client := client_keeper.body_of(PAPO)
	assert_true(await wait_until(func() -> bool: return is_instance_valid(papo_client) and papo_client.global_position.distance_to(wreck_client.global_position) > radius_px + PlayerBody.TILE_SIZE, TIMEOUT_S), "the client sees him far from the launch")
	var own := client.body(client_id)
	var words := HudText.load_default()
	assert_eq(InteractPrompt.companion_lines(wreck_client.route, wreck_client.global_position, own, client, words, "es"), PackedStringArray(["Papo se queda"]), "the client's launch prompt warns")
	assert_eq(InteractPrompt.companion_lines(route, wreck_host.global_position, yuni, host, words, "es"), PackedStringArray(["Papo se queda"]), "and the host's")
	# Everyone at the launch: he boards with both players.
	var papo_host := host_keeper.body_of(PAPO)
	yuni.global_position = wreck_host.global_position
	on_host.global_position = wreck_host.global_position + Vector2(8.0, 0.0)
	papo_host.global_position = wreck_host.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_eq(InteractPrompt.companion_lines(route, wreck_host.global_position, yuni, host, words, "es"), PackedStringArray(), "beside it, nobody stays")
	host_keeper.board(route, wreck_host.global_position, [yuni, on_host] as Array[PlayerBody])
	assert_eq(host_keeper.members[PAPO].where, CompanionKeeper.Where.ABOARD)
	assert_true(await wait_until(func() -> bool: return client_keeper.members[PAPO].where == CompanionKeeper.Where.ABOARD, TIMEOUT_S), "the client hears he is aboard")
	var peers: Array[int] = [1, client_id]
	var on_client := Crossing.launch(client, route, peers, 100.0, DataEnums.DistanceBand.COAST, rng)
	var on_host_crossing := Crossing.launch(host, route, peers, 100.0, DataEnums.DistanceBand.COAST, rng)
	on_host_crossing.plan = CrossingPlan.create(600.0)
	assert_true(await wait_until(func() -> bool: return on_client.plan != null, TIMEOUT_S), "the client has the crossing")
	for crossing: Crossing in [on_host_crossing, on_client]:
		var look := crossing.get_node_or_null(^"Companions") as CrossingCompanionsLook
		assert_not_null(look)
		if look == null:
			continue
		look.step()
		assert_eq(look.shown(), [PAPO] as Array[StringName], "%s draws him aboard" % ("the host" if crossing == on_host_crossing else "the client"))
		assert_true(look.seated(PAPO), "seated on the deck")
		assert_true(crossing.deck_rect().has_point(look.sprites[PAPO].global_position))
	assert_eq((on_client.get_node(^"Companions") as CrossingCompanionsLook).sprites[PAPO].global_position, (on_host_crossing.get_node(^"Companions") as CrossingCompanionsLook).sprites[PAPO].global_position, "in the same seat on both")
	assert_null(client_keeper.body_of(PAPO), "with no body at sea")

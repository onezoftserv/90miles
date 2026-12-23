extends GutTest
## la-esperanza over ENet on localhost (NetHarness): the run's own sandbar rolls Ramón's boat the same
## way on every peer, with nothing sent (the roll reads the island hash both hold), so the boat stands
## at the same path and cell and is Ramón's on both. When a client hails it and it goes past, only that
## client hears it, by his name (rutas-claras' refusal, sent to the hailer alone); the host hears nothing.
## When it carries a client, the host's run remembers who carried them, and on the first reef (real
## shells, ShellHarness) a client who talks to Ramón hears the greeting that remembers the trip, picked
## on the host.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const BOAT: StringName = &"fishing_boat"
const TIMEOUT_S: float = 5.0
## Seconds since dawn: 20:15, the boat's first hour.
const AFTER_DUSK_S: float = 427.0

var net: NetHarness
var shells: ShellHarness = null
var islands: Array[SandbarIsland] = []
var layout: IslandLayoutData = null


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(AFTER_DUSK_S)
	layout = _rolling_copy()


func after_each() -> void:
	if shells != null:
		shells.teardown()
		shells = null
	net.teardown()
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	WeatherManager.sky.start_at(0.0)


# A sandbar standing in for a run's own, with an island hash whose roll gives Ramón's boat.
func _rolling_copy() -> IslandLayoutData:
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = &"test_sandbar_esperanza"
	for i: int in 100:
		copy.set_meta(IslandSource.ART_KEY_META, StringName(("la-esperanza net %d" % i).sha256_text()))
		if IslandRoutes.offered_ids(copy).has(BOAT):
			return copy
	return copy


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = layout
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = [host, client]
	return pair


func test_every_peer_rolls_ramons_boat_the_same_way() -> void:
	assert_true(IslandRoutes.offered_ids(layout).has(BOAT), "the stand-in hash rolls the boat")
	var pair := await _pair()
	var on_host := pair[0].get_node_or_null(RouteSighting.node_name(BOAT)) as RouteSighting
	var on_client := pair[1].get_node_or_null(RouteSighting.node_name(BOAT)) as RouteSighting
	assert_not_null(on_host, "the boat on the host")
	assert_not_null(on_client, "the boat on the client, with nothing sent for it")
	if on_host != null and on_client != null:
		assert_eq(on_client.position, on_host.position, "at the same cell")
	for session: CoopSession in pair:
		var routes := session.get_node("Routes") as IslandRoutes
		assert_eq(routes.carriers.get(BOAT, &""), &"ramon", "Ramón's boat on every peer")


func test_only_the_client_who_hailed_hears_ramon_go_past() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	var host_routes := host.get_node("Routes") as IslandRoutes
	var client_routes := client.get_node("Routes") as IslandRoutes
	var boat := host.get_node(RouteSighting.node_name(BOAT)) as Node2D
	host.body(client_id).global_position = boat.global_position
	host_routes.discover_check()
	assert_true(host_routes.is_discovered(BOAT), "seen in its hour")
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.position = boat.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	host.add_child(fire)
	fire.call(&"light")
	# The host's copy of the route never stops (the roll itself is fishing-boat's).
	for i: int in host_routes.offered.size():
		if host_routes.offered[i].id == BOAT:
			var never := host_routes.offered[i].duplicate() as RouteData
			never.success_chance = 0.0
			host_routes.offered[i] = never
	var passed: Array = []
	host_routes.carrier_passed.connect(func(id: StringName, peer: int) -> void: passed.append([id, peer]))
	var heard: Array = []
	client.route_refused.connect(func(id: StringName, key: StringName, ref: StringName, _amount: int) -> void: heard.append([id, key, ref]))
	var host_heard: Array = []
	host.route_refused.connect(func(id: StringName, key: StringName, ref: StringName, _amount: int) -> void: host_heard.append([id, key, ref]))
	client.start_route(BOAT)  # the first press only warns who stays (uno-se-apura)
	assert_true(await wait_until(func() -> bool: return not heard.is_empty(), TIMEOUT_S), "the client hears who stays")
	assert_eq(passed, [], "nobody was hailed yet")
	heard.clear()
	host_heard.clear()
	client.start_route(BOAT)
	assert_true(await wait_until(func() -> bool: return not heard.is_empty(), TIMEOUT_S), "the client hears it")
	assert_eq(passed, [[BOAT, client_id]], "the host's answer: it went past the client")
	assert_eq(heard, [[BOAT, RouteRefusal.PASSED, &"ramon"]], "by his name")
	assert_eq(RouteRefusal.line(RouteRefusal.PASSED, &"ramon", 0, HudText.load_default(), "es"), "Ramón siguió de largo. ¿No te vio, o no quiso?")
	assert_eq(host_heard, [], "the host's own HUD hears nothing")
	assert_false(host_routes.has_left(client_id), "nobody left")


func test_a_client_who_rides_ramons_boat_is_remembered_by_the_host() -> void:
	var pair := await _pair()
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	var host_routes := host.get_node("Routes") as IslandRoutes
	var boat := host.get_node(RouteSighting.node_name(BOAT)) as Node2D
	host.body(client_id).global_position = boat.global_position
	host_routes.discover_check()
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.position = boat.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	host.add_child(fire)
	fire.call(&"light")
	# The host's copy of the route always stops (the roll itself is fishing-boat's).
	for i: int in host_routes.offered.size():
		if host_routes.offered[i].id == BOAT:
			var always := host_routes.offered[i].duplicate() as RouteData
			always.success_chance = 1.0
			host_routes.offered[i] = always
	assert_false(host.run_record.has_flag(IslandRoutes.rode_flag(&"ramon")))
	client.start_route(BOAT)  # the first press only warns who stays (uno-se-apura)
	client.start_route(BOAT)
	assert_true(await wait_until(func() -> bool: return host_routes.has_left(client_id), TIMEOUT_S), "the client boards")
	assert_true(host.run_record.has_flag(&"rode_with_ramon"), "the host's run remembers who carried them")


func test_a_client_hears_ramon_remember_the_trip_on_the_first_reef() -> void:
	NetManager.start_solo()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	# The party left the sandbar aboard Ramón's boat: the host's run remembers it (the ride is above).
	host.session.run_record.set_flag(IslandRoutes.rode_flag(&"ramon"))
	host.travel.travel(&"coast_cay")
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 2)), "both on the coast cay")
	host.travel.travel(&"reef_traps")
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 3) and _ramon(papo.session) != null), "both on the first reef")
	var on_host := _ramon(host.session)
	assert_not_null(on_host)
	if on_host == null:
		return
	var papo_keeper := NpcKeeper.of(papo.session)
	var papo_on_host: PlayerBody = host.session.body(shells.peer_id(papo))
	papo_on_host.global_position = on_host.global_position + Vector2(8.0, 0.0)
	on_host.interactable.use(papo_on_host)
	assert_true(await shells.wait(func() -> bool: return not papo_keeper.last_heard.is_empty()), "Papo hears him")
	assert_eq(papo_keeper.last_heard.slice(0, 4), [&"ramon_greet_rode_1", &"ramon_greet_rode_2", &"ramon_greet_4", &"ramon_greet_5"] as Array[StringName], "the trip, then the blue raft")
	# Re-pinned 2026-12-13 (los-finales): run flags now reach every peer (coop-networking "Run flags
	# on every peer"), so the client holds the host's flag too; the host still picked the lines.
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(IslandRoutes.rode_flag(&"ramon"))), "the client holds the host's flag")
	papo_keeper.panel.close()


func _on_island(shell: GameShell, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == index


func _ramon(session: CoopSession) -> NpcBody:
	var keeper := NpcKeeper.of(session)
	return keeper.body_of(&"ramon") if keeper != null else null

extends GutTest
## los-restos (crossing "Salvage from a raft lost to the landing") over ENet on localhost
## (NetHarness): the host lays what a raft worn to 0 by the landing leaves, and the client sees the
## same site deposits and the cajón's load and hears the notice once; a client never salvages on its
## own. Each branch builds the island and the IslandTravel the way the shell does.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const COAST: StringName = &"coast_cay"
const KIT: Dictionary[StringName, int] = {&"inner_tube": 2, &"driftwood": 3, &"rope": 1}

var net: NetHarness
var told: Dictionary[CoopSession, int] = {}


func before_each() -> void:
	net = NetHarness.new(self)
	told.clear()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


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
	told[session] = 0
	session.raft_salvaged.connect(func() -> void: told[session] += 1)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func _result(peer: int, integrity: float, launched: float) -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = integrity
	result.launched = launched
	result.maximum = 100.0
	result.riders[peer] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	return result


func _site(session: CoopSession) -> BuildSite:
	return session.get_node_or_null(^"RaftSite") as BuildSite


func _knives(session: CoopSession, uses: int) -> int:
	var found: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"knife" and not item.is_queued_for_deletion():
			found += 1 if uses < 0 or item.uses_left == uses else 0
	return found


func test_the_client_sees_what_the_raft_left_and_hears_it_once() -> void:
	var host := net.add_host(_setup)
	_travel(host).island.place_pickups(host)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var client_id: int = net.peer_id(client)
	var knife := InventorySlot.new()
	knife.item_id = &"knife"
	knife.count = 1
	knife.uses_left = 25
	_travel(host).stow_cargo(&"raft", [knife] as Array[InventorySlot])
	# Both rode the raft: set out at 50, ended at 20; the sandbar's wear takes it to 0.
	for peer: int in [1, client_id]:
		var result := _result(peer, 20.0, 50.0)
		for session: CoopSession in [host, client]:
			_travel(session).crossing_ended(result)
	var both_on_the_cay := func() -> bool:
		return _travel(host).island.layout.id == COAST and _travel(client).island.layout.id == COAST
	assert_true(await wait_until(both_on_the_cay, TIMEOUT_S), "both land on the coast cay")
	var same_site := func() -> bool:
		var site := _site(client)
		return site != null and site.deposited == KIT
	assert_true(await wait_until(same_site, TIMEOUT_S), "the client's site holds the salvage")
	assert_eq(_site(host).deposited, KIT, "as the host's does")
	assert_null(client.get_node_or_null(^"Raft"), "no raft on the client")
	var knife_arrived := func() -> bool: return _knives(client, -1) == _knives(host, -1) and _knives(host, 25) == 1
	assert_true(await wait_until(knife_arrived, TIMEOUT_S), "the cajón's knife lies on both peers")
	var own: int = 0
	for spec: Dictionary in _travel(host).island.built.pickups:
		own += 1 if spec["item_id"] == &"knife" else 0
	assert_eq(_knives(host, -1), own + 1, "one knife more than the island's own")
	var heard := func() -> bool: return told[client] == 1
	assert_true(await wait_until(heard, TIMEOUT_S), "the client hears it")
	await wait_frames(5)
	assert_eq(told[host], 1, "the host once")
	assert_eq(told[client], 1, "the client once")


func test_a_client_never_salvages_on_its_own() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	_travel(client)._results = [_result(net.peer_id(client), 20.0, 50.0)] as Array[CrossingResult]
	assert_eq(_travel(client).salvage_kit(), KIT, "the client reads the same rule")
	_travel(client).travel(COAST)
	await wait_frames(5)
	assert_ne(_travel(client).island.layout.id, COAST, "but loads nothing")
	assert_eq(told[client], 0, "and is told nothing")
	client.receive_raft_salvaged()
	assert_eq(told[client], 0, "nor from itself")

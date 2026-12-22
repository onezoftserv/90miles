extends GutTest
## con-que-cumplir with a host and a client over ENet on localhost (NetHarness): the nails the motor's
## crew are short of are counted over the whole party, whoever is asked. The client's player asks with
## one nail in the host's bag and one in their own: the host lays two, at the same spots on both peers,
## and not again when the host's player asks; with a Mecánico among them it lays none.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const MOTOR: StringName = &"los_del_motor"
const FAVOUR: StringName = &"motor_de_la_discordia"
const NAILS: StringName = &"nails"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	SetPieceSites.pin(&"other_raft", true)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	SetPieceSites.hold_off()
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


func _nails(session: CoopSession) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == NAILS:
			found.append(item.position)
	found.sort()
	return found


func test_the_whole_party_s_nails_count() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	(host.get_node("Travel") as IslandTravel).travel(&"coast_cay")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(MOTOR) != null, TIMEOUT_S), "the client sees the crew")
	for node: Node in host.pickups.get_children():
		if node is WorldItem and (node as WorldItem).item_id == NAILS:
			node.queue_free()
	await wait_process_frames(2)
	var standing := NpcKeeper.of(host).body_of(MOTOR)
	assert_not_null(standing)
	if standing == null:
		return
	var own: PlayerBody = host.body(1)
	var other: PlayerBody = host.body(net.peer_id(client))
	for player: PlayerBody in [own, other]:
		PeopleRig.empty_hands(player)
		player.inventory.add(NAILS, 1)
	var lays := NpcKeeper.of(host).favour_lays
	own.background_id = &"mecanico"
	assert_eq(lays.short_of(MOTOR, FAVOUR, NAILS, 4), 0, "a Mecánico among them can start it")
	own.background_id = &""
	assert_eq(lays.short_of(MOTOR, FAVOUR, NAILS, 4), 2, "two in the party, two short")
	other.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(other)
	var laid := _nails(host)
	assert_eq(laid.size(), 2, "the host lays the two")
	assert_true(await wait_until(func() -> bool: return _nails(client) == laid, TIMEOUT_S), "at the same spots on the client")
	own.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(own)
	assert_eq(_nails(host), laid, "asked again by the other, nothing more")

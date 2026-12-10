extends GutTest
## lo-pesao and desbaratar over ENet on localhost (NetHarness), a host and one client on a
## featureless beach: the host lays a heavy find and the client's keeper, which asked when it was
## made, holds it; the host takes it for the client's player and the client's own copy slows them;
## the find used up is gone on the client; a client's own take reaches no one. And a rain catcher
## the host takes down for the client's player goes on the client, whose inventory gets the kit.

const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(120.0, 56.0), Vector2(200.0, 56.0), Vector2(280.0, 56.0)]
const DRUM: StringName = &"wreck_drum"
const KIT: StringName = &"rain_catcher_kit"
const TIMEOUT_S: float = 5.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


# Every peer: the island's keeper, with nothing rolled (a featureless beach).
func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var keeper := HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	keeper.setup(session, null, 0, 0, false)


func _catchers(session: CoopSession) -> Array[RainCatcher]:
	var found: Array[RainCatcher] = []
	for node: Node in session.entities.get_children():
		if node is RainCatcher and not node.is_queued_for_deletion():
			found.append(node as RainCatcher)
	return found


func test_a_client_holds_the_hosts_heavy_find() -> void:
	var host := net.add_host(_setup)
	var theirs := HeavyLoads.of(host)
	# The host's keeper is stepped by nobody here: a carrier whose player holds no button would let go.
	theirs.set_physics_process(false)
	var early := theirs.lay(DRUM, Vector2(300.0, 56.0))
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var mine := HeavyLoads.of(client)
	assert_true(await wait_until(func() -> bool: return mine.loads.size() == 1, TIMEOUT_S), "the find laid before the client came reaches it")
	assert_eq(mine.loads[0].item_id, DRUM)
	assert_eq(mine.loads[0].position, early.position)
	# The host takes it for the client's player: the client's own copy has heavy hands.
	var carrier := host.body(peer)
	var own := net.own_body(client)
	carrier.global_position = early.global_position + Vector2(6.0, 0.0)
	assert_true(theirs.take(early, carrier))
	assert_true(await wait_until(func() -> bool: return own.heavy_hands, TIMEOUT_S), "the client's own player is slowed on the client")
	assert_almost_eq(own.heavy_factor, HeavyTable.standard().row_for(DRUM).solo_speed_factor, 0.0001)
	assert_eq(mine.loads[0].carriers, [peer] as Array[int])
	# A client's own take or use-up of its copy reaches no one.
	assert_false(mine.take(mine.loads[0], net.own_body(client)))
	assert_false(mine.consume(mine.loads[0]))
	assert_null(mine.lay(DRUM, Vector2.ZERO))
	# Used up on the host: gone on the client, hands free.
	assert_true(theirs.consume(early))
	assert_true(await wait_until(func() -> bool: return mine.loads[0].consumed and not own.heavy_hands, TIMEOUT_S), "used up on the client too")
	assert_false(mine.loads[0].visible)
	# One laid later reaches the client as a new find.
	theirs.lay(&"wreck_motor", Vector2(100.0, 100.0))
	assert_true(await wait_until(func() -> bool: return mine.loads.size() == 2, TIMEOUT_S), "a find laid later")
	assert_eq(mine.loads[1].item_id, &"wreck_motor")


func test_a_client_sees_a_catcher_taken_down_and_gets_the_kit() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var recipe := GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData
	var catcher := host.spawn_structure(recipe, Vector2(160.0, 120.0)) as RainCatcher
	assert_true(await wait_until(func() -> bool: return _catchers(client).size() == 1, TIMEOUT_S), "the catcher reaches the client")
	var copy := _catchers(client)[0]
	var own := net.own_body(client)
	var copy_point := copy.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	assert_true(copy_point.usable_by(own), "the client's prompt offers the take-down")
	assert_eq(copy_point.hold_time_for(own), 3.0)
	assert_false(copy_point.take_down(own), "a client takes nothing down itself")
	assert_eq(_catchers(client).size(), 1)
	var point := catcher.get_node(NodePath(Dismantle.NODE_NAME)) as Dismantle
	assert_true(point.take_down(host.body(peer)), "the host takes it down for the client's player")
	assert_true(await wait_until(func() -> bool: return _catchers(client).size() == 0, TIMEOUT_S), "gone on the client")
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(KIT) == 1, TIMEOUT_S), "and the kit is in the client's inventory")

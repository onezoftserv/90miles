extends GutTest
## tool-verbs over ENet on localhost (NetHarness): the host keeps what each client has in hand
## (player-movement "The tool in hand"), a cache the host digs up opens on every client and lays
## its things there too, and a player who joins later finds the hole already open (island-generation
## "Buried caches").

const SANDBAR: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const TIMEOUT_S: float = 6.0
const CACHE_SEED: int = 4242

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


# Every branch buries the same sure cache at the same path, as the island's furnish does.
func _setup(session: CoopSession) -> void:
	var table := BuriedCacheTable.standard().duplicate() as BuriedCacheTable
	table.island_chance = 1.0
	var keeper := BuriedCaches.new()
	keeper.name = BuriedCaches.NAME
	keeper.table = table
	session.add_child(keeper)
	keeper.setup(session, IslandLayout.build(SANDBAR), CACHE_SEED)


func _keeper(session: CoopSession) -> BuriedCaches:
	return session.get_node(NodePath(BuriedCaches.NAME)) as BuriedCaches


func _pickups(session: CoopSession) -> int:
	var count: int = 0
	for node: Node in session.pickups.get_children():
		if node is WorldItem and not node.is_queued_for_deletion():
			count += 1
	return count


func test_the_host_keeps_what_a_client_has_in_hand() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	assert_eq(host.body(id).held_slot, -1)
	client.hold_slot(4)
	assert_true(await wait_until(func() -> bool: return host.body(id).held_slot == 4, TIMEOUT_S))
	assert_eq(host.body(CoopSession.HOST_ID).held_slot, -1, "only the sender's own hand")
	client.hold_slot(500)
	client.hold_slot(-1)
	assert_true(await wait_until(func() -> bool: return host.body(id).held_slot == -1, TIMEOUT_S), "a slot that is not there is dropped")


func test_a_cache_the_host_opens_is_open_for_a_client_and_for_a_joiner() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	assert_eq(_keeper(host).cells, _keeper(client).cells, "the same sand on both")
	var id: int = net.peer_id(client)
	# A client cannot open it by saying so: only the host's interaction digs.
	_keeper(client).caches[0].interacted.emit(net.own_body(client))
	await wait_process_frames(5)
	assert_false(_keeper(client).caches[0].dug)
	assert_false(_keeper(host).caches[0].dug)
	# The client's player digs, on the host.
	_keeper(host).caches[0].interacted.emit(host.body(id))
	assert_true(_keeper(host).caches[0].dug)
	assert_true(await wait_until(func() -> bool: return _keeper(client).caches[0].dug, TIMEOUT_S))
	assert_false(_keeper(client).caches[0].enabled)
	var rolls: int = _keeper(host).table.rolls
	assert_eq(_pickups(host), rolls)
	assert_true(await wait_until(func() -> bool: return _pickups(client) == rolls, TIMEOUT_S), "its things lie on the client's sand too")
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool: return _keeper(late).caches[0].dug, TIMEOUT_S), "a joiner finds the hole open")

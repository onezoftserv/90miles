extends GutTest
## crafting-inventory "Pick-up" over ENet on localhost (NetHarness): what is left of a pick-up
## reaches every client. A take that leaves some behind (a bag that holds only part of it) changes
## the count on the host, and a client's copy follows; a client that joins later sees what is
## left, not what was laid. el-faro found it: the garden's two mangoes read 1 on the host and 2 on
## every client after a press at the raft site took one.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const PILE_AT: Vector2 = Vector2(160.0, 48.0)
const TIMEOUT_S: float = 5.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func _island(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


## The client's copy of the host's pick-up `item`, or null while it has none.
func _copy(client: CoopSession, item: WorldItem) -> WorldItem:
	return client.pickups.get_node_or_null(NodePath(String(item.name))) as WorldItem


func test_a_take_that_leaves_some_reaches_the_client() -> void:
	var host := net.add_host(_island)
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	var pile := host.spawn_pickup(&"driftwood", 3, PILE_AT)
	var arrived := func() -> bool: return _copy(client, pile) != null
	assert_true(await wait_until(arrived, TIMEOUT_S), "the client has the pile")
	assert_eq(_copy(client, pile).count, 3)
	# The client's player has room for one piece more: weight 28 of 30, 2 a piece.
	var taker := host.body(net.peer_id(client))
	taker.inventory.add(&"driftwood", 14)
	pile.interactable.use(taker)
	assert_eq(pile.count, 2, "one fit, two stay on the host")
	var followed := func() -> bool: return _copy(client, pile) != null and _copy(client, pile).count == 2
	assert_true(await wait_until(followed, TIMEOUT_S), "the client's copy shows the two left")


func test_a_joiner_sees_what_is_left() -> void:
	var host := net.add_host(_island)
	var pile := host.spawn_pickup(&"coco", 3, PILE_AT)
	pile.count = 1
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	var arrived := func() -> bool: return _copy(client, pile) != null
	assert_true(await wait_until(arrived, TIMEOUT_S), "the joiner has the pile")
	assert_eq(_copy(client, pile).count, 1, "what is left, not the 3 laid")


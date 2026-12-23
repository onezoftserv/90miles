extends GutTest
## la-jaba-aparte over a real connection (coop-networking "The bag is sent when it changes"): a player's
## bag goes to the others at once when it changes, seldom while it does not, and whole to who joins.

const TIMEOUT_S: float = 5.0
## Longer than SyncPace.REST_S, so the bags have settled.
const SETTLED_S: float = 1.0
const WATCHED_S: float = 2.0

var net: NetHarness
var host: CoopSession


func before_each() -> void:
	net = NetHarness.new(self)
	host = net.add_host()


func after_each() -> void:
	net.teardown()


# How many messages of `body`'s `sync` come in `seconds`.
func _heard(body: PlayerBody, sync: NodePath, seconds: float) -> int:
	var count: Array[int] = [0]
	var hear := func() -> void: count[0] += 1
	(body.get_node(sync) as MultiplayerSynchronizer).synchronized.connect(hear)
	await wait_seconds(seconds)
	(body.get_node(sync) as MultiplayerSynchronizer).synchronized.disconnect(hear)
	return count[0]


func test_a_bag_nobody_opens_is_seldom_sent() -> void:
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	await wait_seconds(SETTLED_S)
	var mine := net.own_body(client)
	var bags: int = await _heard(mine, ^"BagSync", WATCHED_S)
	assert_between(bags, 2, 6, "about two a second")
	assert_gt(await _heard(mine, ^"StateSync", WATCHED_S), 20, "where they stand keeps its pace")


func test_what_a_player_picks_up_shows_at_once_on_their_own_screen_and_a_friends() -> void:
	var client := await net.join()
	var friend := await net.join()
	assert_not_null(friend)
	if client == null or friend == null:
		return
	net.silence_input()
	assert_true(await net.settle())
	await wait_seconds(SETTLED_S)
	var peer: int = net.peer_id(client)
	var before: int = Time.get_ticks_msec()
	host.body(peer).inventory.add(&"mango", 2)
	var shown := func() -> bool:
		return client.body(peer).inventory.count_id(&"mango") == 2 and friend.body(peer).inventory.count_id(&"mango") == 2
	assert_true(await wait_until(shown, TIMEOUT_S))
	assert_lt(Time.get_ticks_msec() - before, 300, "not after the slow pace")
	host.body(peer).inventory.remove_id(&"mango", 1)
	assert_true(await wait_until(func() -> bool: return client.body(peer).inventory.count_id(&"mango") == 1, TIMEOUT_S))


func test_who_joins_sees_a_bag_that_has_not_changed_for_a_while() -> void:
	host.body(CoopSession.HOST_ID).inventory.add(&"rope", 3)
	await wait_seconds(SETTLED_S)
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	assert_eq(client.body(CoopSession.HOST_ID).inventory.count_id(&"rope"), 3, "with the first state")


func test_one_player_alone_keeps_their_bag_as_always() -> void:
	# Exactly 1 player, offline: nobody to send it to.
	var body := host.body(CoopSession.HOST_ID)
	body.inventory.add(&"mango", 1)
	await wait_physics_frames(3)
	assert_eq(body.inventory.count_id(&"mango"), 1)
	assert_eq(body.net.net_inventory, body.inventory.to_net())

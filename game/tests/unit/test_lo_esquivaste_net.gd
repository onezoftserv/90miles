extends GutTest
## lo-esquivaste over a real connection: the host knows how late a client answers, and never waits for its
## own player.

const TIMEOUT_S: float = 5.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func test_the_host_measures_its_clients_and_not_itself() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	var friend: PlayerBody = host.body(net.peer_id(client))
	assert_true(await wait_until(func() -> bool: return friend.net.line.wait_s() > 0.0, TIMEOUT_S), "the client says what it has seen")
	await wait_seconds(1.0)
	assert_lt(friend.net.line.wait_s(), 0.2, "one machine: a few frames")
	assert_eq(net.own_body(host).net.line.wait_s(), 0.0, "the host's own player answers at once")
	var here := CreatureWorld.new()
	assert_eq(here.line_wait_s(net.own_body(host)), 0.0)
	assert_eq(here.line_wait_s(friend), friend.net.line.wait_s())

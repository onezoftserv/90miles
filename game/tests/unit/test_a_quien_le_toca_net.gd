extends GutTest
## a-quien-le-toca over ENet on localhost (NetHarness): a host and a client play, neither sees the other's
## hand before both have chosen, and a third who joined later sees them play.

const TIMEOUT_S: float = 6.0
const H := Suertes.Hand

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _soon(what: Callable, why: String) -> void:
	assert_true(await wait_until(what, TIMEOUT_S), why)


static func _says(session: CoopSession, peer_id: int) -> String:
	var bubble := session.body(peer_id).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.label.text if bubble != null else ""


func test_a_client_dares_the_host() -> void:
	var host := net.add_host()
	var client := await net.join()
	var third := await net.join()
	assert_not_null(third)
	if client == null or third == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	for peer_id: int in host.peer_ids():
		host.body(peer_id).position = host.body(1).position
	var hosts := Suertes.of(host)
	var own := Suertes.of(client)
	own.ask(CoopSession.HOST_ID)
	await _soon(func() -> bool: return hosts.dared_by == id, "the host's player is dared")
	hosts.ask(id)
	await _soon(func() -> bool: return own.against == 1 and hosts.against == id, "both play")
	assert_eq(Suertes.of(third).against, 0)
	own.choose(H.PAPER)
	await _soon(func() -> bool: return hosts.game_of(id).hands.has(id), "the host has the client's hand")
	assert_false(_says(third, id).contains("Papel"), "and shows it to nobody yet")
	hosts.choose(H.ROCK)
	await _soon(func() -> bool: return _says(third, id).contains("Papel") and _says(client, 1).contains("Piedra"), "both hands at once, on every screen")
	await _soon(func() -> bool: return own.against == 0 and hosts.against == 0, "and it is over")

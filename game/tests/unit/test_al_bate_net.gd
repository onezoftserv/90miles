extends GutTest
## al-bate over ENet on localhost: the host pitches, a client bats it with the attack button, both see it.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(96.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0

var net: NetHarness
var host: CoopSession
var client: CoopSession
var cid: int = 0
var results: Array[AlBate.Result] = []
# What the client saw its own player swing (null: a bare hand).
var swung: Array[Texture2D] = []


func before_each() -> void:
	net = NetHarness.new(self)
	results.clear()
	swung.clear()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


# A host with a coconut and a client with a stick in hand, both known to both.
func _at_bat() -> bool:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	host = net.add_host(flat)
	client = await net.join()
	assert_not_null(client)
	if client == null:
		return false
	net.silence_input()
	cid = net.peer_id(client)
	host.body(cid).inventory.add(&"driftwood", 1)
	host.body(CoopSession.HOST_ID).inventory.add(&"coco", 1)
	assert_true(await wait_until(func() -> bool: return client.body(cid).inventory.count_id(&"driftwood") == 1, TIMEOUT_S))
	client.body(cid).held_slot = 0
	client.hold_slot(0)
	assert_true(await wait_until(func() -> bool: return AlBate.of(host).would_pitch(&"coco", host.body(cid)), TIMEOUT_S), "the host knows what is in hand")
	AlBate.of(host).settled.connect(func(_batter: int, result: AlBate.Result) -> void: results.append(result))
	assert_true(await wait_until(func() -> bool: return AlBate.of(client).would_pitch(&"coco", client.body(cid)), TIMEOUT_S), "the client knows what is in hand")
	client.body(cid).child_entered_tree.connect(func(child: Node) -> void:
		if child is SwingArc:
			swung.append((child as SwingArc).weapon))
	return true


func _flying() -> bool:
	return client.get_children().any(func(node: Node) -> bool: return node is BallFly)


func _stick() -> Texture2D:
	return (GameState.content.get_entry(&"items", &"driftwood") as ItemData).sprite


func test_a_client_bats_what_the_host_pitches() -> void:
	if not await _at_bat():
		return
	host.toss_item(0, cid)
	assert_true(await wait_until(_flying, TIMEOUT_S), "the batter sees it come")
	assert_eq(host.body(CoopSession.HOST_ID).inventory.count_id(&"coco"), 0, "out of the pitcher's hands")
	await wait_seconds(AlBateTuning.standard().pitch_s)
	client.attack()
	assert_true(await wait_until(func() -> bool: return not results.is_empty(), TIMEOUT_S))
	assert_has([AlBate.Result.FOUL, AlBate.Result.HIT, AlBate.Result.HOMER], results[0], "about on time")
	assert_true(await wait_until(func() -> bool: return not swung.is_empty(), TIMEOUT_S))
	assert_eq(swung, [_stick()] as Array[Texture2D], "the batter sees their stick go round, once")
	var down := func() -> bool: return client.pickups.get_child_count() == 1 or host.body(CoopSession.HOST_ID).inventory.count_id(&"coco") == 1
	assert_true(await wait_until(down, TIMEOUT_S), "it comes down on every screen")


# golpe-al-momento: a swing at the ball is drawn with the ball, not as the button is pressed.
func test_a_client_who_swings_too_soon_sees_one_swing_and_hears_it_then() -> void:
	if not await _at_bat():
		return
	host.toss_item(0, cid)
	assert_true(await wait_until(_flying, TIMEOUT_S))
	client.attack()
	assert_eq(swung.size(), 0, "not at the press")
	await wait_seconds(0.3)
	assert_eq(swung.size(), 0, "nor while the ball comes")
	assert_true(await wait_until(func() -> bool: return not results.is_empty(), TIMEOUT_S))
	assert_eq(results[0], AlBate.Result.STRIKE)
	assert_true(await wait_until(func() -> bool: return not swung.is_empty(), TIMEOUT_S))
	assert_eq(swung, [_stick()] as Array[Texture2D])
	client.attack()
	assert_eq(swung.size(), 2, "the ball is past: the next swing is seen as it is pressed")


# The host threw the ball before it heard the press, and the client pressed before it saw the ball.
func test_a_press_that_crosses_the_pitch_on_the_way_hides_no_stick() -> void:
	if not await _at_bat():
		return
	host.toss_item(0, cid)
	client.attack()
	assert_eq(swung.size(), 1, "an ordinary swing, as far as the client knows")
	assert_true(await wait_until(func() -> bool: return not results.is_empty(), TIMEOUT_S))
	assert_eq(results[0], AlBate.Result.STRIKE)
	assert_true(await wait_until(func() -> bool: return swung.size() > 1, TIMEOUT_S))
	assert_eq(swung[-1], _stick(), "the swing at the ball is seen too")


func test_a_client_reads_who_has_a_stick() -> void:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var host := net.add_host(flat)
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var yuni := host.body(CoopSession.HOST_ID)
	yuni.inventory.add(&"driftwood", 1)
	yuni.held_slot = 0
	var seen := func() -> bool: return AlBate.of(client).would_pitch(&"coco", client.body(CoopSession.HOST_ID))
	assert_true(await wait_until(seen, TIMEOUT_S), "so their line says what the throw will be")
	var late := await net.join()
	assert_true(await wait_until(func() -> bool: return AlBate.of(late).would_pitch(&"coco", late.body(CoopSession.HOST_ID)), TIMEOUT_S), "a newcomer too")
	yuni.held_slot = -1
	assert_true(await wait_until(func() -> bool: return not seen.call(), TIMEOUT_S), "put away")

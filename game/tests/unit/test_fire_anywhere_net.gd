extends GutTest
## fire-anywhere over ENet on localhost (NetHarness), a host and one client on a featureless beach:
## the client's own prompt offers the fogatica once the host's inventory reaches it, the host makes
## it for the client's player, and the client holds the host's fire: lit, burning low, fed, and gone
## when it burns out. A client's own change to its copy reaches no one.

const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(120.0, 56.0), Vector2(200.0, 56.0), Vector2(280.0, 56.0)]
const SMALL_FIRE: StringName = &"small_fire"
const TIMEOUT_S: float = 5.0

var net: NetHarness
var recipe: RecipeData


func before_each() -> void:
	net = NetHarness.new(self)
	recipe = GameState.content.get_entry(&"recipes", SMALL_FIRE) as RecipeData
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _fires(session: CoopSession) -> Array[Fire]:
	var found: Array[Fire] = []
	for node: Node in session.entities.get_children():
		if node is Fire and not node.is_queued_for_deletion():
			found.append(node as Fire)
	return found


func test_a_client_makes_a_fogatica_and_sees_it_burn_low_be_fed_and_go() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var maker := host.body(peer)
	var own := net.own_body(client)
	assert_false(own.crafter.ground_point.usable_by(own), "empty-handed: no prompt on the client")
	maker.inventory.add(&"driftwood", 3)
	maker.inventory.add(&"dry_grass", 1)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"driftwood") == 3 and own.inventory.count_id(&"dry_grass") == 1, TIMEOUT_S), "the client has its inventory")
	assert_true(own.crafter.ground_point.usable_by(own), "the client's own prompt offers the fogatica")
	assert_eq(own.crafter.ground_point.prompt_target(own, "es"), "Fogatica")
	assert_null(own.crafter.make_on_ground(own.position), "a client makes nothing itself")
	assert_eq(_fires(client).size(), 0)
	var fire := maker.crafter.make_on_ground(maker.position) as Fire
	assert_not_null(fire, "the host makes it for the client's player")
	if fire == null:
		return
	fire.set_physics_process(false)
	assert_eq(_fires(host).size(), 1)
	assert_true(await wait_until(func() -> bool: return _fires(client).size() == 1, TIMEOUT_S), "the fogatica reaches the client")
	var copy := _fires(client)[0]
	assert_eq(copy.position, fire.position, "where the host made it")
	assert_true(copy.lit and copy.is_in_group(PlayerBody.FIRE_GROUP), "lit on the client")
	assert_false(copy.low)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"driftwood") == 1, TIMEOUT_S), "the client sees 2 driftwood spent")
	assert_eq(own.inventory.count_id(&"dry_grass"), 0)
	assert_false(copy.feed_point.usable_by(own), "burning well: no feed prompt")
	fire.advance(recipe.burn_s - fire.tuning.fire_low_s)
	assert_true(fire.low)
	assert_true(await wait_until(func() -> bool: return copy.low, TIMEOUT_S), "burning low on the client")
	assert_true(copy.feed_point.enabled and copy.feed_point.usable_by(own), "the client is offered to feed it")
	# A client's own feed or put-out of its copy reaches no one.
	copy.put_out()
	await wait_physics_frames(5)
	assert_true(fire.lit, "the host's fire still burns")
	copy.lit = true
	copy.low = true
	assert_true(fire.feed(maker), "the host feeds it from the client's player")
	assert_almost_eq(fire.burn_left_s, fire.tuning.fire_low_s + fire.tuning.fire_feed_s, 0.001)
	assert_true(await wait_until(func() -> bool: return not copy.low and own.inventory.count_id(&"driftwood") == 0, TIMEOUT_S), "fed on the client: not low, the driftwood gone")
	assert_true(copy.lit)
	fire.advance(fire.burn_left_s)
	assert_true(await wait_until(func() -> bool: return _fires(client).is_empty() and _fires(host).is_empty(), TIMEOUT_S), "burnt out on the host: gone on both")

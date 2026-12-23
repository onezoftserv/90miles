extends GutTest
## la-candela-viva over ENet on localhost (NetHarness), a host and one client: what the client sees of a fire, a
## torch and a flare is worked out from the state it already gets, with nothing new sent. The host's fogatica sinks
## low and leaps when it is fed on the client's screen too, and leaves its burnt place there when it goes; the
## host's torch is in the host's hand on the client; a flare is seen thrown by who was there and only burning by
## who joins later.

const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(120.0, 56.0), Vector2(200.0, 56.0), Vector2(280.0, 56.0)]
const NIGHT := DataEnums.DayPhase.NIGHT
const S := FireLife.Stage
const TIMEOUT_S: float = 6.0

var net: NetHarness
var host: CoopSession
var client: CoopSession


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(470.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _join() -> bool:
	host = net.add_host(_setup)
	client = await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return false
	net.silence_input()
	for session: CoopSession in [host, client]:
		LightKeeper.of(session).phase_override = NIGHT
	return true


func _fire_of(session: CoopSession) -> Fire:
	for node: Node in session.entities.get_children():
		if node is Fire and not node.is_queued_for_deletion():
			return node as Fire
	return null


func _flames(fire: Fire) -> FireLook:
	for child: Node in fire.get_children():
		if child is StructureLook:
			return (child as StructureLook).flames
	return null


func _spot(session: CoopSession, source: LightSpot.Source) -> LightSpot:
	for spot: LightSpot in LightSpot.all(session):
		if spot.source == source:
			return spot
	return null


func _ends(session: CoopSession) -> int:
	var count: int = 0
	for child: Node in session.get_children():
		count += int(child is FireOut)
	return count


func test_a_client_sees_the_fire_sink_leap_and_leave_its_place() -> void:
	if not await _join():
		return
	var fire := host.spawn_structure(GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData, Vector2(150.0, 90.0)) as Fire
	fire.set_physics_process(false)
	assert_true(await wait_until(func() -> bool: return _fire_of(client) != null, TIMEOUT_S))
	var copy := _fire_of(client)
	assert_true(await wait_until(func() -> bool: return _flames(copy) != null and _flames(copy).life.stage == S.WHOLE, TIMEOUT_S), "it catches and burns whole")
	fire.low = true
	assert_true(await wait_until(func() -> bool: return _flames(copy).picture() == &"flame_low", TIMEOUT_S), "low on the client")
	fire.low = false
	assert_true(await wait_until(func() -> bool: return _flames(copy).life.stage == S.FED, TIMEOUT_S), "fed on the host, it leaps on the client")
	fire.put_out()
	assert_true(await wait_until(func() -> bool: return _fire_of(client) == null and _ends(client) == 1, TIMEOUT_S), "gone, its burnt place and its smoke left on the client")
	assert_eq(_ends(host), 1, "and on the host")


func test_a_client_sees_the_torch_in_the_hosts_hand() -> void:
	if not await _join():
		return
	var holder := host.body(CoopSession.HOST_ID)
	holder.inventory.add(&"torch", 1)
	for i: int in holder.inventory.slots.size():
		if holder.inventory.slots[i].item_id == &"torch":
			holder.held_slot = i
	assert_true(await wait_until(func() -> bool: return _spot(client, LightSpot.Source.CARRIED) != null, TIMEOUT_S))
	var look := client.body(CoopSession.HOST_ID).get_node(^"Look") as PlayerLook
	assert_true(await wait_until(func() -> bool: return look.get_node_or_null(^"HeldLight") != null, TIMEOUT_S), "in the hand of the host's body as the client draws it")
	holder.held_slot = -1
	assert_true(await wait_until(func() -> bool: return _spot(client, LightSpot.Source.CARRIED) == null and look.get_node_or_null(^"HeldLight") == null, TIMEOUT_S), "and out of it")


func test_a_flare_is_seen_thrown_by_who_was_there_and_burning_by_who_comes_later() -> void:
	if not await _join():
		return
	assert_true(await wait_until(func() -> bool: return LightKeeper.of(client)._stood_s > LightKeeper.JOINED_S, TIMEOUT_S))
	LightKeeper.of(host).throw_flare(host.body(CoopSession.HOST_ID), 6.0, 4.0)
	assert_true(await wait_until(func() -> bool: return _spot(client, LightSpot.Source.FLARE) != null, TIMEOUT_S))
	assert_gt(_spot(client, LightSpot.Source.FLARE).landing_s, 0.0, "through the air on the client")
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool: return _spot(late, LightSpot.Source.FLARE) != null, TIMEOUT_S))
	assert_eq(_spot(late, LightSpot.Source.FLARE).landing_s, 0.0, "lying there, for who joins")
	assert_true(_spot(late, LightSpot.Source.FLARE).decoy, "and the same decoy")


func test_a_peer_that_joins_sees_a_fire_as_it_is_and_the_flare_in_its_throwers_hand() -> void:
	if not await _join():
		return
	# Joining: the host's fires come before the word of how its world stands.
	client.world_state = {}
	var fire := host.spawn_structure(GameState.content.get_entry(&"recipes", &"small_fire") as RecipeData, Vector2(150.0, 90.0)) as Fire
	fire.set_physics_process(false)
	var seen: Dictionary[int, bool] = {}
	assert_true(await wait_until(func() -> bool:
		var copy := _fire_of(client)
		if copy == null or _flames(copy) == null:
			return false
		seen[_flames(copy).life.stage] = true
		return true, TIMEOUT_S))
	assert_eq(seen.keys(), [S.WHOLE], "it burned before they came: no catching")
	assert_true(await wait_until(func() -> bool: return LightKeeper.of(client)._stood_s > LightKeeper.JOINED_S, TIMEOUT_S))
	var thrower: int = net.peer_id(client) if net.has_method(&"peer_id") else client.multiplayer.get_unique_id()
	var hand := host.body(thrower)
	# The host's own body stands where it comes down.
	host.body(CoopSession.HOST_ID).position = hand.position + Vector2(80.0, 0.0)
	LightKeeper.of(host).set_facing(hand, Vector2.RIGHT)
	LightKeeper.of(host).throw_flare(hand, 6.0, 4.0)
	assert_true(await wait_until(func() -> bool: return _spot(client, LightSpot.Source.FLARE) != null, TIMEOUT_S))
	for session: CoopSession in [host, client]:
		assert_eq(_spot(session, LightSpot.Source.FLARE).stands_on, session.body(thrower), "from the hand of who threw it, on both screens")

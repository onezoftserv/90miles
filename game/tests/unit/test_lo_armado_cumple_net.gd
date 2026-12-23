extends GutTest
## lo-armado-cumple over ENet on localhost (NetHarness), a host and one client: a catch that rots on the
## rack says so on the client too, and not that the sun is on it; a client with rotten fish in hand reads that
## the rack takes none, and the host hangs none; a client's flare with nowhere to land is
## refused by the host, stays in the client's bag, and the client's own HUD gives the reason; a client is
## stung by the host for the man o' war it kills bare-handed.

const TIMEOUT_S: float = 6.0
const FISH: StringName = &"fish_raw"
const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(120.0, 56.0), Vector2(200.0, 56.0), Vector2(280.0, 56.0)]
const T := DataEnums.Terrain

var net: NetHarness
var host: CoopSession
var client: CoopSession


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _join() -> bool:
	host = net.add_host(func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate())
	client = await net.join(func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate())
	assert_not_null(client)
	if client == null:
		return false
	net.silence_input()
	return await net.settle()


func _rack_of(session: CoopSession) -> Tendedero:
	for node: Node in session.entities.get_children():
		if node is Tendedero and not node.is_queued_for_deletion():
			return node as Tendedero
	return null


func test_what_rotted_on_the_line_says_so_on_the_client() -> void:
	if not await _join():
		return
	var rack := host.spawn_structure(GameState.content.get_entry(&"recipes", &"tendedero") as RecipeData, Vector2(80, 40)) as Tendedero
	assert_true(await wait_until(func() -> bool: return _rack_of(client) != null, TIMEOUT_S))
	var theirs := _rack_of(client)
	var own := net.own_body(client)
	rack.set_physics_process(false)
	rack.climate = ClimateState.new()
	rack.climate.phase = DataEnums.DayPhase.NIGHT
	rack.item_id = FISH
	rack.dry_left_s = 200.0
	rack.spoil_left_s = 5.0
	rack.count = 1
	assert_true(await wait_until(func() -> bool: return theirs.count == 1, TIMEOUT_S))
	assert_ne(theirs.wait_key(own), &"wait_rack_rotten", "not yet")
	rack.advance(6.0)
	assert_true(await wait_until(func() -> bool: return theirs.wait_key(own) == &"wait_rack_rotten", TIMEOUT_S), "the client reads that it rotted")
	assert_eq(theirs.point_prompt(own), Tendedero.PROMPT_TAKE, "and may take it down")
	rack.interactable.interacted.emit(host.body(net.peer_id(client)))
	assert_eq(rack.count, 0)
	assert_true(await wait_until(func() -> bool: return theirs.count == 0 and not theirs.rotten, TIMEOUT_S), "the line is free on both")


func test_a_clients_flare_with_nowhere_to_land_stays_in_the_bag() -> void:
	if not await _join():
		return
	var peer: int = net.peer_id(client)
	var thrower := host.body(peer)
	var own := net.own_body(client)
	var sea := GridTerrain.new()
	sea.default_terrain = T.DEEP
	thrower.terrain = sea
	own.terrain = sea
	thrower.inventory.add(&"flare", 1)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"flare") == 1, TIMEOUT_S))
	var slot: int = -1
	for i: int in own.inventory.slots.size():
		if own.inventory.slots[i].item_id == &"flare":
			slot = i
	assert_eq(ItemUser.check(own, slot, 0, own), ItemUser.Reason.FLARE_LOST, "the client's HUD knows why")
	client.request_use.rpc_id(CoopSession.HOST_ID, slot, 0, 0)
	await wait_seconds(0.5)
	assert_eq(LightKeeper.of(host).flares_left_s().size(), 0, "the host throws nothing")
	assert_eq(thrower.inventory.count_id(&"flare"), 1, "and spends nothing")
	assert_eq(own.inventory.count_id(&"flare"), 1)


# The way a client's own player faces is their own peer's: it must read as the host's does, or the HUD would
# refuse a flare the host lets fly.
func test_a_client_who_turns_to_the_beach_may_throw_on_both_peers() -> void:
	if not await _join():
		return
	var thrower := host.body(net.peer_id(client))
	var own := net.own_body(client)
	var bay := GridTerrain.new()
	bay.default_terrain = T.DEEP
	bay.fill_rect(Rect2i(-40, -40, 45, 80), T.BEACH)
	bay.fill_rect(Rect2i(5, -40, 5, 80), T.SHALLOWS)
	for body: PlayerBody in [thrower, own]:
		body.terrain = bay
	thrower.inventory.add(&"flare", 1)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"flare") == 1, TIMEOUT_S))
	var slot: int = -1
	for i: int in own.inventory.slots.size():
		if own.inventory.slots[i].item_id == &"flare":
			slot = i
	for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		own.intent = MoveIntent.create(way)
		var turned := func() -> bool:
			return LightKeeper.of(host).facing_of(thrower).is_equal_approx(way) and LightKeeper.of(client).facing_of(own).is_equal_approx(way)
		assert_true(await wait_until(turned, TIMEOUT_S), "both peers see them face %s" % way)
		own.intent = MoveIntent.create()
		await wait_physics_frames(6)
		var reason: ItemUser.Reason = ItemUser.Reason.FLARE_LOST if way == Vector2.RIGHT else ItemUser.Reason.OK
		assert_eq(ItemUser.check(own, slot, 0, own), reason, "the client's HUD, facing %s" % way)
		assert_eq(ItemUser.check(thrower, slot, 0, thrower), reason, "and the host, facing %s" % way)
	client.request_use.rpc_id(CoopSession.HOST_ID, slot, 0, 0)
	assert_true(await wait_until(func() -> bool: return LightKeeper.of(host).flares_left_s().size() == 1, TIMEOUT_S), "it flies")
	assert_true(await wait_until(func() -> bool: return LightKeeper.of(client).flares_burning() == 1, TIMEOUT_S), "and the client counts it")


func test_a_client_who_kills_a_man_o_war_with_a_bare_hand_is_stung() -> void:
	if not await _join():
		return
	var striker := host.body(net.peer_id(client))
	var own := net.own_body(client)
	var jelly := host.spawn_creature(GameState.content.get_entry(&"creatures", &"aguaviva") as CreatureData, striker.position + Vector2(12.0, 0.0))
	jelly.set_physics_process(false)
	jelly.world = CreatureWorld.new()
	var near: Array[Node] = [jelly]
	assert_eq(Pelea.new().swing(striker, near, 0.0), Pelea.Outcome.KILLED)
	assert_true(striker.meters.has_status(DataEnums.Status.STUNG), "stung on the host")
	assert_true(await wait_until(func() -> bool: return own.meters.has_status(DataEnums.Status.STUNG), TIMEOUT_S), "and on their own screen")


func test_a_client_with_rotten_fish_in_hand_reads_that_the_rack_takes_none() -> void:
	if not await _join():
		return
	var hanger := host.body(net.peer_id(client))
	var own := net.own_body(client)
	var rack := host.spawn_structure(GameState.content.get_entry(&"recipes", &"tendedero") as RecipeData, Vector2(80, 40)) as Tendedero
	assert_true(await wait_until(func() -> bool: return _rack_of(client) != null, TIMEOUT_S))
	var theirs := _rack_of(client)
	hanger.inventory.add(FISH, 1, -1, 0.0)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(FISH) == 1, TIMEOUT_S))
	for body: PlayerBody in [hanger, own]:
		body.held_slot = _slot_of(body, FISH)
	assert_eq(theirs.point_prompt(own), &"", "the client is offered nothing")
	assert_eq(theirs.wait_key(own), &"wait_rack_refused", "and reads why")
	rack.interactable.interacted.emit(hanger)
	assert_eq(rack.count, 0, "the host hangs nothing")
	assert_eq(hanger.inventory.count_id(FISH), 1, "and takes nothing from their hand")


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1

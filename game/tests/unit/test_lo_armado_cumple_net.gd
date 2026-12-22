extends GutTest
## lo-armado-cumple over ENet on localhost (NetHarness), a host and one client: a catch that rots on the
## rack says so on the client too, and not that the sun is on it; a client's flare with nowhere to land is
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

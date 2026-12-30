extends GutTest
## la-misma-suerte over ENet on localhost: a friend's rolls are their seat's, so whoever drops and comes back goes
## on from the count they had (NetHarness); two in one seat are put in the order they joined; and the first island
## waits for the trip (ShellHarness): however long the lobby is open, nothing walks on the sandbar and nothing is
## gone from its sand, and it comes alive as the trip starts.

const TIMEOUT_S: float = 6.0
const SEED: int = 7
## A number whose sandbar has food on the sand within sight of a gull's palm (design D9); the test says so if a
## change of the island moves it.
const GULLS_SEED: int = 18
const LOBBY_S: float = 20.0
const HURRY: float = 10.0

var net: NetHarness = null
var shells: ShellHarness = null


func after_each() -> void:
	Engine.time_scale = 1.0
	if net != null:
		net.teardown()
	if shells != null:
		shells.teardown()
	net = null
	shells = null
	WeatherManager.stop()
	NetManager.leave()


func _as(identity: PlayerIdentity) -> Callable:
	return func(session: CoopSession) -> void: session.local_identity = identity


func _of_the_run(session: CoopSession) -> void:
	session.world_state["run_seed"] = SEED


func _drops(host: CoopSession, client: CoopSession) -> void:
	var id: int = net.peer_id(client)
	net.drop(client)
	assert_true(await wait_until(func() -> bool: return host.is_dropped(id), TIMEOUT_S))


func test_a_friend_who_comes_back_goes_on_from_the_next_cast() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_of_the_run)
	var papo := PlayerIdentity.create()
	var client := await net.join(_as(papo))
	var other := await net.join(_as(PlayerIdentity.create()))
	assert_not_null(client)
	assert_not_null(other)
	if client == null or other == null:
		return
	var body := host.body(net.peer_id(client))
	assert_eq(body.look_slot, 1)
	RunDice.next(host, body, &"cast")
	RunDice.next(host, host.body(1), &"cast")
	RunDice.next(host, host.body(net.peer_id(other)), &"cast")
	await _drops(host, client)
	var back := await net.join(_as(papo))
	assert_not_null(back)
	if back == null:
		return
	var again := host.body(net.peer_id(back))
	assert_same(again, body)
	assert_eq(again.look_slot, 1, "the same seat")
	assert_eq(RunDice.next(host, again, &"cast").seed, RunDice.seed_for(SEED, 1, "1", "cast", 2), "and the second cast of it")
	assert_true(back.run_record.rolls.is_empty(), "a client hears nothing of the dice")


func test_two_in_one_seat_are_in_the_order_they_joined() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_of_the_run)
	var papo := PlayerIdentity.create()
	var client := await net.join(_as(papo))
	for each: int in 2:
		assert_not_null(await net.join(_as(PlayerIdentity.create())))
	if client == null:
		return
	var body := host.body(net.peer_id(client))
	await _drops(host, client)
	var fifth := await net.join(_as(PlayerIdentity.create()))
	assert_not_null(fifth)
	if fifth == null:
		return
	var new_body := host.body(net.peer_id(fifth))
	assert_eq(new_body.look_slot, body.look_slot, "the seat of whoever dropped, for now")
	assert_eq(host.bodies_by_seat().slice(1, 3), [body, new_body])
	var back := await net.join(_as(papo))
	assert_not_null(back)
	if back != null:
		assert_eq(host.bodies_by_seat().slice(1, 3), [body, new_body], "and once they are back, on a newer connection")
		assert_eq(host.peer_ids().size(), 5)
		assert_false(host.is_dropped(net.peer_id(back)))


func _on_the_sand(shell: GameShell) -> Array[String]:
	var lying: Array[String] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if not item.is_queued_for_deletion() and item.count > 0:
			lying.append("%s x%d at %s" % [item.item_id, item.count, item.position.round()])
	lying.sort()
	return lying


# Whether some of the food that lies at `food` is within sight of a gull's nest.
func _a_gull_sees(spawner: CreatureSpawner, food: Array[Vector2]) -> bool:
	for gull: Creature in spawner.creatures(&"seagull"):
		for at: Vector2 in food:
			if at.distance_to(gull.nest) <= gull.data.sight_radius_tiles * CreatureNav.TILE:
				return true
	return false


# The first island keeps the one boat it had when it was laid out in the lobby: a second one would be on its lap beside
# the beach in the first second.
func test_a_lobby_of_four_begins_with_one_boat() -> void:
	shells = ShellHarness.new(self)
	NetManager.start_solo()
	WeatherManager.stop()
	var host := shells.add_host("Yuni", func() -> int: return SEED)
	for friend: String in ["Papo", "Dayana", "Chino"]:
		assert_not_null(await shells.join_lobby(friend))
	assert_true(await shells.begin_run())
	var spawner := host.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_eq(host.session.peer_ids().size(), 4)
	assert_eq(spawner.creatures(&"patrol_boat").size(), 1, "the sandbar's own")


func test_however_long_the_lobby_the_sandbar_is_as_its_number_laid_it() -> void:
	shells = ShellHarness.new(self)
	NetManager.start_solo()
	WeatherManager.stop()
	var host := shells.add_host("Yuni", func() -> int: return GULLS_SEED)
	await wait_physics_frames(2)
	var laid: Array[String] = _on_the_sand(host)
	assert_false(laid.is_empty())
	var spawner := host.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var food: Array[Vector2] = []
	for item: WorldItem in spawner.world.food_pickups():
		food.append(item.global_position)
	Engine.time_scale = HURRY
	await wait_seconds(LOBBY_S)
	Engine.time_scale = 1.0
	assert_eq(_on_the_sand(host), laid, "nothing is gone from the sand")
	assert_true(spawner.creatures().is_empty(), "nobody walks there yet")
	var client := await shells.join_lobby("Papo")
	assert_not_null(client)
	assert_true(await shells.begin_run())
	assert_false(spawner.creatures(&"seagull").is_empty(), "the trip begins and it is alive")
	assert_true(spawner.is_physics_processing())
	assert_true(_a_gull_sees(spawner, food), "and there was food there a gull goes for (else pick another number)")
	assert_true(await shells.wait(func() -> bool: return client.session.entities.get_child_count() == host.session.entities.get_child_count()), "and the friend sees them")

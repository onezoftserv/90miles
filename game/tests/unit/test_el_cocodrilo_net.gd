extends GutTest
## el-cocodrilo over the network: a real host and client (ENet on localhost). A crocodile on the host
## grabs the client's player: the client's own copy is held (it predicts no step of its own) and dragged
## where the host drags it, its presses reach the host's roll, and it walks again once free.

const SYNC_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func test_the_clients_player_is_dragged_on_its_own_screen_and_mashes_free() -> void:
	var host: CoopSession = net.add_host()
	var client: CoopSession = await net.join()
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(peer)
	var mine: PlayerBody = client.body(peer)
	var terrain := GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.SHALLOWS
	var world := CreatureWorld.new()
	world.terrain = terrain
	world.nav = CreatureNav.build(terrain, Vector2i(60, 60))
	world.pickups = host.pickups
	world.phase = DataEnums.DayPhase.NIGHT
	var at := CreatureNav.center_of(Vector2i(20, 20))
	on_host.global_position = at
	host.body(1).global_position = CreatureNav.center_of(Vector2i(40, 40))
	var croc: Creature = host.spawn_creature(GameState.content.get_entry(&"creatures", &"cocodrilo") as CreatureData, at + Vector2(16.0, 0.0))
	croc.nest = croc.position
	croc.world = world
	var brain := croc.brain as HiddenAmbush
	var dice: Array[float] = [1.0]
	brain.roll = func() -> float: return dice[0]
	assert_true(await wait_until(func() -> bool: return mine.gripped, SYNC_S), "held on its own screen")
	mine.intent = MoveIntent.create(Vector2.LEFT, false, false, false)
	assert_true(await wait_until(func() -> bool: return on_host.global_position.distance_to(at) > 24.0, SYNC_S), "dragged on the host")
	assert_lt(mine.global_position.distance_to(on_host.global_position), 8.0, "and on its own screen, whatever it holds")
	dice[0] = 0.0
	var tick: int = 0
	while on_host.gripped and tick < 120:
		tick += 1
		mine.intent = MoveIntent.create(Vector2.ZERO, false, false, tick / 5 % 2 == 0)
		await get_tree().physics_frame
	assert_eq(brain.mashed_free, 1, "its presses freed it")
	assert_true(await wait_until(func() -> bool: return not mine.gripped, SYNC_S), "free on its own screen")

extends GutTest
## comodidad over the network: a real host and client (ENet on localhost). A crocodile on the host grabs
## the client's player, who holds the key down with "Zafarse manteniendo la tecla": the host rolls the
## escape as for one who taps, though its own install has the option off or on.

const SYNC_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	Input.action_release(&"interact")
	PlayerInput.hold_to_break_free = false
	net.teardown()


func test_a_client_breaks_free_by_holding() -> void:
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
	# The client's own key, held without a break.
	mine.player_input.enabled = true
	Input.action_press(&"interact")
	dice[0] = 0.0
	await wait_physics_frames(40)
	assert_true(on_host.gripped, "a held key alone is one press at most, already spent: it does not free")
	PlayerInput.hold_to_break_free = true
	assert_true(await wait_until(func() -> bool: return not on_host.gripped, 4.0), "the hold frees it")
	assert_eq(brain.mashed_free, 1)
	assert_true(await wait_until(func() -> bool: return not mine.gripped, SYNC_S), "free on its own screen")

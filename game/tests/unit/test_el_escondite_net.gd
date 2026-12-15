extends GutTest
## el-escondite with a host and a client over ENet on localhost (NetHarness; npcs-dialogue "El Chino
## hides in the mangrove's roots", "El Chino waits crouched"): on a run whose companion lot leaves El
## Chino out, the party lands on the coast cay (island 2), then on the mangrove key (island 3, its
## standard look); the host stands him in the roots beside the hideout, and the client shows him at
## the host's position under the same node name, crouched, as nothing new is sent for it.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const T := DataEnums.Terrain
const CHINO: StringName = &"el_chino"
const CHAIN: StringName = &"mangrove_maze"
const COAST: StringName = &"coast_cay"
const HIDEOUT: StringName = &"escondite"
const TIMEOUT_S: float = 10.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ChainVariants.pin(CHAIN, &"")
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	NpcKeeper.attach(travel)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func _on(session: CoopSession, island_id: StringName) -> bool:
	return _travel(session).history.current_id() == island_id


# The first run seed whose companion lot leaves El Chino out.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		if not CompanionLot.plan_for(run_seed, GameState.content).has(CHINO):
			return run_seed
	return 0


func test_a_client_sees_him_crouched_in_the_roots() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = _seed()
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COAST)
	assert_true(await wait_until(func() -> bool: return _on(host, COAST) and _on(client, COAST), TIMEOUT_S), "both on the coast cay")
	assert_null(NpcKeeper.of(host).body_of(CHINO), "the lot left him out of the coast cay")
	_travel(host).travel(CHAIN)
	assert_true(await wait_until(func() -> bool: return _on(client, CHAIN) and NpcKeeper.of(client).body_of(CHINO) != null, TIMEOUT_S), "the client sees El Chino on the mangrove key")
	var on_host := NpcKeeper.of(host).body_of(CHINO)
	var on_client := NpcKeeper.of(client).body_of(CHINO)
	assert_not_null(on_host)
	if on_host == null or on_client == null:
		return
	assert_eq(_travel(client).history.current_index(), 3, "island 3")
	var travel := _travel(host)
	var cell: Vector2i = CreatureNav.cell_of(on_host.global_position)
	assert_eq(travel.island.built.terrain.terrain_at(cell), T.MANGROVE, "the host stood him in the roots")
	var anchor: Vector2i = NpcPlacement.anchor_of(NpcKeeper.of(host)._pois(CHAIN, 3), HIDEOUT)
	assert_eq(maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)), 1, "beside the hideout")
	assert_eq(on_client.name, on_host.name, "the same node name")
	assert_eq(on_client.position, on_host.position, "at the host's position")
	assert_same(on_client.sprite.texture, NpcLookData.waiting_frame_of(CHINO), "crouched on the client too")

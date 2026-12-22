extends GutTest
## se-habla-a-bordo with a host and a client over ENet on localhost (NetHarness): the host has Papo speak on the
## crossing they all ride and both players get the same words over him, each on their own screen, in their own
## profile; on a crossing the client does not ride, the host alone hears him.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const PAPO: StringName = &"papo"
const RAFT: StringName = &"raft"
const TIMEOUT_S: float = 6.0

var net: NetHarness
var rng := RandomNumberGenerator.new()
# Peer id -> what it was shown.
var said: Dictionary[int, Array] = {}


func before_each() -> void:
	said.clear()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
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


# Host and client with Papo aboard a raft with the host and, if `both`, the client: [the host's crossing, the
# client's], or [] when one is missing.
func _sail(both: bool) -> Array[Crossing]:
	var none: Array[Crossing] = []
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var client_id: int = net.peer_id(client)
	for session: CoopSession in [host, client]:
		var peer: int = session.multiplayer.get_unique_id()
		said[peer] = []
		session.call_shown.connect(func(_speaker: Node2D, words: String) -> void:
			(said[peer] as Array).append(words))
	var yuni: PlayerBody = host.body(1)
	var riders: Array[PlayerBody] = [yuni]
	var peers: Array[int] = [1]
	if both:
		riders.append(host.body(client_id))
		peers.append(client_id)
	CompanionKeeper.of(host)._join(PAPO, yuni.global_position)
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(client).has_joined(PAPO), TIMEOUT_S), "he joins on every peer")
	var route := GameState.content.get_entry(&"routes", RAFT) as RouteData
	CompanionKeeper.of(host).board(route, yuni.global_position, riders)
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(client).members[PAPO].where == CompanionKeeper.Where.ABOARD, TIMEOUT_S), "aboard on every peer")
	var on_client := Crossing.launch(client, route, peers, 100.0, DataEnums.DistanceBand.COAST, rng)
	var on_host := Crossing.launch(host, route, peers, 100.0, DataEnums.DistanceBand.COAST, rng)
	on_host.plan = CrossingPlan.create(600.0)
	assert_true(await wait_until(func() -> bool: return on_client.plan != null, TIMEOUT_S), "the client has the crossing")
	if on_client.plan == null:
		return none
	return [on_host, on_client] as Array[Crossing]


func test_every_rider_gets_the_same_words() -> void:
	var sea := await _sail(true)
	if sea.is_empty():
		return
	var client_id: int = sea[1].multiplayer.get_unique_id()
	assert_true(await wait_until(func() -> bool: return not said[client_id].is_empty(), TIMEOUT_S), "the client sees him speak")
	assert_eq(said[client_id], said[1], "the same words on both screens")
	assert_eq(said[1].size(), 1)
	assert_eq(CompanionKeeper.of(sea[1].session()).last_call, &"papo_mar_salida_1")


func test_nobody_ashore_hears_what_is_said_at_sea() -> void:
	var sea := await _sail(false)
	if sea.is_empty():
		return
	var client_id: int = sea[1].multiplayer.get_unique_id()
	assert_true(await wait_until(func() -> bool: return not said[1].is_empty(), TIMEOUT_S), "the host, who rides with him, does")
	await wait_seconds(0.3)
	assert_eq(said[client_id], [])

extends GutTest
## agua-con-azucar (guardacostas-stealth "Capture outcome") over ENet on localhost (NetHarness): a host and
## a client sent back together have both drunk and carry a jabita each, both peers are told, and a friend
## rowed away later on that island gets no second one there.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"

var net: NetHarness
var patrol: PatrolData
var words: SinGasolinaTuning


func before_each() -> void:
	net = NetHarness.new(self)
	patrol = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	words = SinGasolinaTuning.standard()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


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


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


func _has_jabita(body: PlayerBody) -> bool:
	return words.jabita.keys().all(func(id: StringName) -> bool: return body.inventory.count_id(id) == words.jabita[id])


func test_both_are_fed_and_told_and_nobody_gets_two_on_one_island() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	var told: Array[int] = [0, 0]
	SinGasolina.of(host).back_from_the_station.connect(func() -> void: told[0] += 1)
	SinGasolina.of(client).back_from_the_station.connect(func() -> void: told[1] += 1)
	_travel(host).travel(COAST)
	assert_true(await wait_until(func() -> bool: return _travel(client).island.layout.id == COAST, TIMEOUT_S))
	for peer_id: int in host.peer_ids():
		host.body(peer_id).meters.thirst = 40.0
	var keeper := CaptureScene.of(host)
	for peer_id: int in host.peer_ids():
		CaptureRules.capture(host.body(peer_id), host.body(peer_id), patrol)
	keeper.on_captured(host.body(CoopSession.HOST_ID), null)
	assert_true(await wait_until(func() -> bool: return keeper.playing, TIMEOUT_S))
	while keeper.playing:
		keeper.skip()
		await wait_process_frames(1)
	assert_true(await wait_until(func() -> bool: return _travel(client).island.layout.id == SANDBAR, TIMEOUT_S), "sent back to the sandbar")
	for peer_id: int in host.peer_ids():
		assert_almost_eq(host.body(peer_id).meters.thirst, words.thirst_to, 1.0, "peer %d drank" % peer_id)
		assert_true(_has_jabita(host.body(peer_id)), "peer %d has a jabita of their own" % peer_id)
	assert_true(await wait_until(func() -> bool: return _has_jabita(client.body(id)), TIMEOUT_S), "and the client sees theirs")
	assert_true(await wait_until(func() -> bool: return told[1] == 1, TIMEOUT_S), "the client is told")
	assert_eq(told[0], 1)
	# Rowed away later on this same island: they had this island's jabita.
	var station := SinGasolina.of(host)
	station.tuning = station.tuning.duplicate() as SinGasolinaTuning
	station.tuning.wait_s = 0.2
	var body := host.body(id)
	CaptureRules.capture(body, body, patrol)
	keeper.on_rowed_out([body] as Array[PlayerBody], body.position)
	assert_true(body.taken)
	assert_true(await wait_until(func() -> bool: return not body.taken, TIMEOUT_S), "set ashore again")
	assert_eq(body.inventory.count_id(&"milordo"), 0, "with the empty bag, and no second jabita")

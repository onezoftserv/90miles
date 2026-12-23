extends GutTest
## cada-oficio-cumple with a host and a client over ENet on localhost (NetHarness): the motor's crew
## take a Mecánico who stands beside whoever talks to them, and keep off his teammate's nails; and the
## ring a client draws over a repair is the hold the host counts, for a Mecánico who has levels of
## Construcción and the pliers in hand.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const MOTOR: StringName = &"los_del_motor"
const FAVOUR: StringName = &"motor_de_la_discordia"
const FIXED: StringName = &"otra_balsa_arreglada"
const NAILS: StringName = &"nails"
const MECANICO: StringName = &"mecanico"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	SetPieceSites.pin(&"other_raft", true)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	SetPieceSites.hold_off()
	WeatherManager.stop()
	get_tree().paused = false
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


func test_a_mecanico_beside_the_one_who_talks_starts_the_motor() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	(host.get_node("Travel") as IslandTravel).travel(&"coast_cay")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(MOTOR) != null, TIMEOUT_S), "the client sees the crew")
	var crew := NpcKeeper.of(host).body_of(MOTOR)
	if crew == null:
		return
	var talker: PlayerBody = host.body(net.peer_id(client))
	var fixer: PlayerBody = host.body(1)
	talker.background_id = &"pescador"
	fixer.background_id = MECANICO
	for player: PlayerBody in [talker, fixer]:
		PeopleRig.empty_hands(player)
		player.global_position = crew.global_position + Vector2(8.0, 0.0)
	assert_eq(NpcKeeper.of(host).favour_lays.short_of(MOTOR, FAVOUR, NAILS, 4), 0, "nobody is short of nails")
	crew.interactable.use(talker)
	assert_false(host.run_record.has_flag(FIXED), "first they ask")
	talker.inventory.add(NAILS, 4)
	crew.interactable.use(talker)
	assert_true(host.run_record.has_flag(FIXED), "the Mecánico of the party is enough")
	assert_eq(talker.inventory.count_id(NAILS), 4, "and nobody's nails go")
	assert_eq(talker.inventory.count_id(&"inner_tube"), 2, "their two tubes")


func test_a_mecanico_who_cannot_stand_fixes_nothing() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	(host.get_node("Travel") as IslandTravel).travel(&"coast_cay")
	await wait_process_frames(2)
	var crew := NpcKeeper.of(host).body_of(MOTOR)
	if crew == null:
		fail_test("the crew stand on the coast cay")
		return
	var talker: PlayerBody = host.body(net.peer_id(client))
	var fixer: PlayerBody = host.body(1)
	talker.background_id = &"pescador"
	fixer.background_id = MECANICO
	for player: PlayerBody in [talker, fixer]:
		PeopleRig.empty_hands(player)
		player.global_position = crew.global_position + Vector2(8.0, 0.0)
	fixer.meters.downed = true
	crew.interactable.use(talker)
	crew.interactable.use(talker)
	assert_false(host.run_record.has_flag(FIXED), "he is on the ground")
	talker.inventory.add(NAILS, 4)
	crew.interactable.use(talker)
	assert_true(host.run_record.has_flag(FIXED), "four nails do it all the same")
	assert_eq(talker.inventory.count_id(NAILS), 0)


func _cut_generator(session: CoopSession) -> Generator:
	var generator := Generator.new()
	session.add_child(generator)
	generator.setup(session, GameState.content.get_entry(&"pois", &"planta_electrica") as PoiData)
	generator.state = Generator.State.CUT
	return generator


func test_a_client_s_ring_is_the_host_s_hold() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_true(await net.settle())
	net.silence_input()
	var peer: int = net.peer_id(client)
	var own: PlayerBody = client.body(peer)
	var on_host: PlayerBody = host.body(peer)
	Oficio.of(own).choose(MECANICO)
	assert_true(await wait_until(func() -> bool: return own.background_id == MECANICO and on_host.background_id == MECANICO, TIMEOUT_S))
	Practica.of(on_host).teach(DataEnums.Skill.BUILDING, 2)
	assert_true(await wait_until(func() -> bool: return Practica.of(own).level(DataEnums.Skill.BUILDING) == 3, TIMEOUT_S), "his levels on his own peer")
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"pliers") == 1, TIMEOUT_S), "his kit too")
	var there := _cut_generator(host)
	var here := _cut_generator(client)
	assert_almost_eq(there.hold_time_for(on_host), 10.0 / (2.0 * 1.21), 0.001, "his trade and three levels")
	assert_almost_eq(here.hold_time_for(own), there.hold_time_for(on_host), 0.0001, "the ring is the hold")
	for body: PlayerBody in [own, on_host]:
		for slot: int in body.inventory.slots.size():
			if body.inventory.slots[slot].item_id == &"pliers":
				body.held_slot = slot
	assert_almost_eq(there.hold_time_for(on_host), 10.0 / (2.0 * 1.21) / 2.0, 0.001, "half of it with the pliers in hand")
	assert_almost_eq(here.hold_time_for(own), there.hold_time_for(on_host), 0.0001)

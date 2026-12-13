extends GutTest
## la-foto with a host and a client over ENet on localhost (NetHarness), on a journey of four islands
## (restored after each test): Ramón waits on the last island on both peers; the client's player, who
## holds the photo, meets him and hands it over on the host; the favour is done and its flags set on
## both peers, his standing figure goes and his companion body appears on both, the hand-over is
## heard by the client's player alone, and the knot's flag that reached the client opens the knot in
## the client's own profile. A player who joins later is told the favour is done.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const RAMON: StringName = &"ramon"
const PHOTO: StringName = &"foto_del_hijo"
const FAVOUR: StringName = &"ramon_la_foto"
const KNOT: StringName = &"nudo_pescador"
const TIMEOUT_S: float = 6.0

var net: NetHarness
var perfil_path: String = UserTmp.path("test_la_foto_net_perfil.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", &"reef_traps", &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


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


func _on_island(session: CoopSession, index: int) -> bool:
	var travel := _travel(session)
	return travel.island != null and travel.history.current_index() == index


func test_a_client_hands_over_the_photo_and_every_peer_knows() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	for index: int in [2, 3, 4]:
		_travel(host).travel(&"coast_cay" if index == 2 else &"reef_traps")
		assert_true(await wait_until(func() -> bool: return _on_island(client, index), TIMEOUT_S), "both on island %d" % index)
	assert_true(_travel(host).on_last_island(), "island 4 is the last")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(RAMON) != null, TIMEOUT_S), "the client sees Ramón waiting")
	var standing := NpcKeeper.of(host).body_of(RAMON)
	assert_not_null(standing)
	if standing == null:
		return
	assert_eq(NpcKeeper.of(client).body_of(RAMON).position, standing.position, "on the same spot")
	# The client's player holds the photo (on the host, which keeps every inventory) and meets him.
	var client_id: int = net.peer_id(client)
	var on_host: PlayerBody = host.body(client_id)
	on_host.inventory.add(PHOTO, 1)
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	var client_keeper := NpcKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return not client_keeper.last_heard.is_empty(), TIMEOUT_S), "the client's player hears him")
	assert_eq(client_keeper.last_heard, [&"ramon_greet_photo_1", &"ramon_greet_photo_2", &"ramon_la_foto_offer_1"] as Array[StringName], "his photo greeting, then his ask")
	client_keeper.last_heard = []
	standing.interactable.use(on_host)
	assert_true(await wait_until(func() -> bool: return client_keeper.last_heard.has(&"ramon_la_foto_done_1"), TIMEOUT_S), "the hand-over, to the client's player")
	assert_true(NpcKeeper.of(host).last_heard.is_empty(), "not to the host's player")
	assert_eq(on_host.inventory.count_id(PHOTO), 0, "the host took the photo")
	assert_eq(on_host.inventory.count_id(&"bidon"), 1, "and paid the drum")
	# Every peer knows the favour is done, and holds its flags.
	assert_true(NpcKeeper.of(host).talk_of(RAMON).is_done(FAVOUR))
	assert_true(await wait_until(func() -> bool: return client_keeper.talk_of(RAMON) != null and client_keeper.talk_of(RAMON).is_done(FAVOUR), TIMEOUT_S), "the client knows the favour is done")
	for flag: StringName in [&"ramon_la_foto_done", &"ramon_photo", &"keepsake_nudo_pescador", &"companion_ramon_alive"]:
		assert_true(host.run_record.has_flag(flag), "host: %s" % flag)
		assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(flag), TIMEOUT_S), "client: %s" % flag)
	# He joins: the standing figure goes, the companion body appears, on both peers.
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(client).body_of(RAMON) != null, TIMEOUT_S), "his body reaches the client")
	assert_true(CompanionKeeper.of(host).has_joined(RAMON))
	assert_null(NpcKeeper.of(host).body_of(RAMON), "his standing figure is gone on the host")
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(RAMON) == null, TIMEOUT_S), "and on the client")
	assert_eq(CompanionKeeper.of(client).body_of(RAMON).name, CompanionKeeper.of(host).body_of(RAMON).name, "at the same path")
	# The knot opens in the client's own profile, from the flag it holds.
	var perfil := Perfil.load_from(perfil_path)
	assert_eq(Recuerdos.open_from_flags(perfil, client.run_record.flags), [KNOT] as Array[StringName], "the client's player gets the knot too")
	# A player who joins later is told the favour is done.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(late) != null and NpcKeeper.of(late).talk_of(RAMON) != null and NpcKeeper.of(late).talk_of(RAMON).is_done(FAVOUR), TIMEOUT_S), "a joiner knows")


func test_only_the_hosts_word_marks_a_favour() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	var host_keeper := NpcKeeper.of(host)
	var talk := host_keeper.talk_of(RAMON)
	assert_not_null(talk, "every NPC has its talk from the run's start")
	if talk == null:
		return
	# A call that is not the host's changes nothing.
	var client_talk := NpcKeeper.of(client).talk_of(RAMON)
	NpcKeeper.of(client).set_favour(String(RAMON), String(FAVOUR), true)
	assert_false(client_talk.is_done(FAVOUR), "only the host's word counts")
	assert_false(talk.is_done(FAVOUR))
	# The host's word reaches the client; an unknown favour is ignored.
	host_keeper.set_favour.rpc(String(RAMON), String(FAVOUR), true)
	host_keeper.set_favour.rpc(String(RAMON), "no_such_favour", true)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).talk_of(RAMON).is_done(FAVOUR), TIMEOUT_S))
	assert_eq(NpcKeeper.of(client).talk_of(RAMON).later_done(), [FAVOUR] as Array[StringName], "the unknown id marked nothing")

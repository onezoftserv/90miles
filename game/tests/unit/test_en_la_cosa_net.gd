extends GutTest
## en-la-cosa with a host and a client over ENet on localhost (NetHarness): what El Chino shouts on the client's
## screen is not what he then says to the client's player, though only the host knows both; the word that he died
## reaches a client once and somebody who joins later never; and a client's landings are checked by the host. A
## test copy of the sandbar stands in for the coast cay, as in test_la_jama_net.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_en_la_cosa_net"
const CHINO: StringName = &"el_chino"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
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


# The client talks to El Chino through the host; what the client's player hears.
func _asks(host: CoopSession, client: CoopSession) -> StringName:
	var asking: PlayerBody = host.body(net.peer_id(client))
	var chino := CompanionKeeper.of(host).body_of(CHINO)
	var ears := NpcKeeper.of(client)
	asking.held_slot = -1
	asking.global_position = chino.global_position + Vector2(8.0, 0.0)
	ears.last_heard = []
	chino.interactable.use(asking)
	await wait_until(func() -> bool: return not ears.last_heard.is_empty(), TIMEOUT_S)
	return ears.last_heard[0] if not ears.last_heard.is_empty() else &""


func test_a_client_hears_another_line_and_the_word_of_a_death_once() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	(host.get_node("Travel") as IslandTravel).travel(COPY_ID)
	await wait_seconds(0.5)
	var companions := CompanionKeeper.of(host)
	NpcKeeper.of(host).talk_of(CHINO)
	companions._join(CHINO, host.body(net.peer_id(client)).global_position + Vector2(8.0, 0.0))
	var theirs := CompanionKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return theirs.body_of(CHINO) != null, TIMEOUT_S), "he is with the party on the client too")
	var member: CompanionKeeper.Member = companions.members[CHINO]
	member.state.hunger = (load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning).hunger_need_at + 0.01
	companions._physics_process(1.0)
	assert_true(await wait_until(func() -> bool: return theirs.last_call != &"", TIMEOUT_S), "the client hears his hungry call")
	var shouted: StringName = theirs.last_call
	var said: StringName = await _asks(host, client)
	assert_true(String(said).begins_with("el_chino_hungry_"), String(said))
	assert_ne(said, shouted, "in other words")
	# He dies: each peer hears it once.
	var told: Array[String] = []
	host.companion_died.connect(func(id: StringName) -> void: told.append("host %s" % id))
	client.companion_died.connect(func(id: StringName) -> void: told.append("client %s" % id))
	companions._died(member)
	assert_true(await wait_until(func() -> bool: return told.size() >= 2, TIMEOUT_S))
	companions._tell(member)
	await wait_seconds(0.3)
	told.sort()
	assert_eq(told, ["client el_chino", "host el_chino"] as Array[String])
	# Somebody who joins now knows that he died, and is not told.
	var late := await net.join(func(session: CoopSession) -> void:
		_setup(session)
		session.companion_died.connect(func(id: StringName) -> void: told.append("late %s" % id)))
	assert_not_null(late)
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late) != null and CompanionKeeper.of(late).fates().get(CHINO) == EndingRoleData.NpcEndState.DIED, TIMEOUT_S), "a joiner knows")
	assert_eq(told.size(), 2, "and reads nothing about it")


func test_a_clients_landings_are_checked_and_taken_once() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	var theirs := host.body(net.peer_id(client))
	client.ask_carried([], PackedInt32Array(), PackedStringArray(), PackedStringArray(), PackedStringArray(), {}, PackedInt32Array(), {CHINO: 2, &"nobody": 9})
	assert_true(await wait_until(func() -> bool: return not theirs.landed_with.is_empty(), TIMEOUT_S), "the host heard")
	assert_eq(theirs.landed_with, {CHINO: 2} as Dictionary[StringName, int], "only people who remember")
	assert_true(theirs.known_by.is_empty())
	assert_true(host.body(CoopSession.HOST_ID).landed_with.is_empty(), "the host's own past is another")
	client.ask_carried([], PackedInt32Array(), PackedStringArray(), PackedStringArray(), PackedStringArray(), {}, PackedInt32Array(), {CHINO: 50})
	await wait_seconds(0.3)
	assert_eq(theirs.landed_with[CHINO], 2, "told once a run")

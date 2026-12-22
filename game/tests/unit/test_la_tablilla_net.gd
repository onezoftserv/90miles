extends GutTest
## la-tablilla (art-pass "A companion's status drawn on its figure") with a host and a client over
## ENet on localhost (NetHarness): the client's figure of Dayana standing on the cay shows her
## splint; the client's player talks her into the party on the host, and her companion body reaches
## the client with the splint drawn from the synced statuses; the host cures the ankle and the
## client's figure takes the splint off; a joiner after the cure draws her without it. A test copy
## of the sandbar stands in for a reef cay (her rule's chain and range are opened for it in the
## catalog's cache), as in test_dayana_net.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COPY_ID: StringName = &"test_sandbar_la_tablilla_net"
const COAST: StringName = &"coast_cay"
const DAYANA: StringName = &"dayana"
const TOBILLO: StringName = &"tobillo"
const TIMEOUT_S: float = 6.0

var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var copy := (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).duplicate() as IslandLayoutData
	copy.id = COPY_ID
	GameState.content._cache["islands/%s" % COPY_ID] = copy
	var npc := (GameState.content.get_entry(&"npcs", DAYANA) as NpcData).duplicate(true) as NpcData
	npc.spawn_rules[0].chain_ids = [] as Array[StringName]
	npc.spawn_rules[0].chance = 1.0
	npc.spawn_rules[0].min_island = 3
	npc.spawn_rules[0].max_island = 3
	GameState.content._cache["npcs/%s" % DAYANA] = npc
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()
	GameState.content._cache.erase("islands/%s" % COPY_ID)
	GameState.content._cache.erase("npcs/%s" % DAYANA)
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


func _hold(player: PlayerBody, id: StringName) -> void:
	for index: int in player.inventory.slots.size():
		if player.inventory.slots[index].item_id == id:
			player.held_slot = index
			return


# Whether `session`'s companion figure of Dayana shows the splint now.
func _splinted(session: CoopSession) -> bool:
	var keeper := CompanionKeeper.of(session)
	var body: CompanionBody = keeper.body_of(DAYANA) if keeper != null else null
	return body != null and StatusOverlays.shows(body.sprite, TOBILLO)


func test_a_client_draws_her_splint_and_takes_it_off_with_the_cure() -> void:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_true(await net.settle())
	net.silence_input()
	_travel(host).travel(COAST)
	assert_true(await wait_until(func() -> bool: return _travel(client).island != null and _travel(client).island.layout.id == COAST, TIMEOUT_S), "both on the coast cay")
	_travel(host).travel(COPY_ID)
	assert_true(await wait_until(func() -> bool: return NpcKeeper.of(client).body_of(DAYANA) != null, TIMEOUT_S), "the client sees Dayana on island 3")
	var seen := NpcKeeper.of(client).body_of(DAYANA)
	if seen != null and seen.sprite != null:
		assert_true(StatusOverlays.shows(seen.sprite, TOBILLO), "the client's standing figure of her is splinted")
	var standing := NpcKeeper.of(host).body_of(DAYANA)
	assert_not_null(standing)
	if standing == null:
		return
	# The client's player talks; the host decides, and she joins with the ankle.
	var on_host: PlayerBody = host.body(net.peer_id(client))
	on_host.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(on_host)
	assert_true(PeopleRig.say_yes(on_host, standing), "she asks, and the client says yes")
	var host_keeper := CompanionKeeper.of(host)
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(client).body_of(DAYANA) != null, TIMEOUT_S), "her body reaches the client")
	assert_true(_splinted(host), "the host draws the splint")
	assert_true(await wait_until(func() -> bool: return _splinted(client), TIMEOUT_S), "and so does the client")
	# The host splints her ankle for good: the client's figure takes the splint off.
	on_host.inventory.add(&"aloe", 1)
	on_host.inventory.add(&"cloth", 1)
	_hold(on_host, &"aloe")
	var dayana_host := host_keeper.body_of(DAYANA)
	on_host.global_position = dayana_host.global_position + Vector2(8.0, 0.0)
	dayana_host.interactable.use(on_host)
	assert_true(host_keeper.members[DAYANA].state.statuses.is_empty(), "the host cured her")
	assert_false(_splinted(host), "the host takes the splint off")
	assert_true(await wait_until(func() -> bool: return CompanionState.of_node(CompanionKeeper.of(client).body_of(DAYANA)).statuses.is_empty(), TIMEOUT_S), "the client sees her cured")
	assert_false(_splinted(client), "and draws her without it")
	# A joiner after the cure draws her without the splint, though she was made with her starting ankle.
	var late := await net.join(_setup)
	assert_true(await net.settle())
	assert_true(await wait_until(func() -> bool: return CompanionKeeper.of(late) != null and CompanionKeeper.of(late).body_of(DAYANA) != null, TIMEOUT_S), "a joiner sees her")
	assert_true(await wait_until(func() -> bool: return CompanionState.of_node(CompanionKeeper.of(late).body_of(DAYANA)).statuses.is_empty(), TIMEOUT_S), "already cured")
	assert_false(_splinted(late), "with no splint on")

extends GutTest
## la-vuelta over ENet on localhost (NetHarness): a client whose connection drops while the whole
## party sleeps gets up at once, so the night's pace drops to 1 and their 90 s are real seconds; a
## dropped player gets no seat at the dominoes; and a client who heard the smugglers' offer reads
## that the next talk pays.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(56.0, 56.0), Vector2(72.0, 56.0), Vector2(88.0, 56.0)]
const TIMEOUT_S: float = 6.0
const LANCHEROS: StringName = &"lancheros"
const S := RestKeeper.State

var net: NetHarness
var tuning: RestTuning = RestTuning.standard()
var rates: Array[float] = []
var fire: Node2D


func before_each() -> void:
	NetManager.start_solo()
	net = NetHarness.new(self)
	rates.clear()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	fire = Node2D.new()
	add_child_autofree(fire)
	fire.global_position = SPAWNS[0]
	fire.add_to_group(PlayerBody.FIRE_GROUP)


func after_each() -> void:
	Engine.time_scale = 1.0
	net.teardown()
	WeatherManager.stop()
	NetManager.leave()


func _by_the_fire(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = DayClock.NIGHT_START_S
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.setup(session)
	DominoNight.furnish(session)


func _on_the_sandbar(session: CoopSession) -> void:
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


func test_a_sleeper_who_drops_gets_up_and_the_night_slows() -> void:
	var host := net.add_host(_by_the_fire)
	var client := await net.join(_by_the_fire)
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	var rest := host.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	(client.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper).ask_rest()
	assert_true(await wait_until(func() -> bool: return rest.state_of(peer) == S.SLEEP, TIMEOUT_S))
	rest.ask_rest()
	assert_true(await wait_until(func() -> bool: return rates == ([tuning.sleep_rate] as Array[float]), TIMEOUT_S), "both asleep: the faster night")
	net.drop(client)
	assert_true(await wait_until(func() -> bool: return host.is_dropped(peer), TIMEOUT_S))
	assert_true(await wait_until(func() -> bool: return rates == ([tuning.sleep_rate, 1.0] as Array[float]), TIMEOUT_S), "the ordinary pace while they can come back")
	assert_eq(rest.state_of(peer), S.AWAKE)
	assert_eq(rest.state_of(1), S.SLEEP, "whoever is here sleeps on")
	assert_gt(host.disconnect_time_left(peer), 80.0, "their 90 s are real seconds")
	assert_false(DominoNight.of(host).partners(1).has(peer), "and no seat at the dominoes")


func test_a_client_reads_that_the_next_talk_pays() -> void:
	var host := net.add_host(_on_the_sandbar)
	var client := await net.join(_on_the_sandbar)
	assert_true(await net.settle())
	net.silence_input()
	var peer: int = net.peer_id(client)
	var on_host := host.body(peer)
	var own := client.body(peer)
	var hosts := NpcKeeper.of(host).smugglers
	var clients := NpcKeeper.of(client).smugglers
	var npc_talk := NpcKeeper.of(host).talk_of(LANCHEROS)
	assert_not_null(npc_talk)
	on_host.inventory.add(&"rope", 2)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"rope") == 2, TIMEOUT_S))
	hosts.book_of(LANCHEROS).mood = SmugglersKeeper.Mood.DEAL
	assert_eq(clients.prompt(LANCHEROS, own, npc_talk, "es", true), "", "nothing offered yet")
	hosts.talk(LANCHEROS, on_host, npc_talk)
	assert_true(await wait_until(func() -> bool: return clients.prompt(LANCHEROS, own, npc_talk, "es", true) == "Pagar el viaje", TIMEOUT_S), "the button says it pays")
	assert_eq(hosts.prompt(LANCHEROS, host.body(1), npc_talk, "es", true), "", "the host's own player heard no offer")
	assert_eq(on_host.inventory.count_id(&"rope"), 2, "the offer takes nothing")
	hosts.leave.rpc(String(LANCHEROS), false)
	assert_true(await wait_until(func() -> bool: return clients.prompt(LANCHEROS, own, npc_talk, "es", true) == "", TIMEOUT_S), "gone with them")

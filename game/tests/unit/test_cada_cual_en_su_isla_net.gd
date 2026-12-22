extends GutTest
## cada-cual-en-su-isla with a host and clients over ENet on localhost: a client, and a player who
## joins while the party is on the secret cay, see none of the last island's people, box or slogans;
## and Tito takes nothing from a client who knows the lashing, whose own panel dims the row. The
## 1-player cases are in test_cada_cual_en_su_isla.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const CAY: StringName = &"cayo_sin_norte"
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"

var net: NetHarness


func before_each() -> void:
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


# A host and one client on island number `index` of the journey.
func _pair_on(index: int) -> Array[CoopSession]:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return []
	var travel := host.get_node("Travel") as IslandTravel
	var theirs := client.get_node("Travel") as IslandTravel
	while travel.history.current_index() < index:
		var next: int = travel.history.current_index() + 1
		travel.travel(COAST if next == 2 else REEF)
		assert_true(await wait_until(func() -> bool: return theirs.history.current_index() == next, 6.0))
		await wait_seconds(0.3)
	return [host, client]


func _strays(session: CoopSession, on_host: CoopSession) -> Array[StringName]:
	var keeper := NpcKeeper.of(session)
	var placed: Array[StringName] = NpcKeeper.of(on_host).cells_placed()
	var found: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"npcs"):
		if keeper.body_of(id) != null and not placed.has(id):
			found.append(id)
	return found


func _on_cay(session: CoopSession) -> bool:
	return (session.get_node("Travel") as IslandTravel).history.current_id() == CAY


func _assert_bare(session: CoopSession, host: CoopSession, who: String) -> void:
	var keeper := NpcKeeper.of(session)
	assert_eq(_strays(session, host), [] as Array[StringName], "%s: nobody of the last island" % who)
	assert_null(keeper.locks.box(), "%s: no box" % who)
	assert_null(keeper.locks.clue(), "%s: no clue" % who)
	assert_null(keeper.consignas.hint(), "%s: no note" % who)
	assert_null(keeper.consignas.slogan(0), "%s: no slogan" % who)


func _cay_from(index: int) -> void:
	var pair: Array[CoopSession] = await _pair_on(index)
	if pair.is_empty():
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var theirs := NpcKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return theirs.locks.box() != null if index == 4 else theirs.consignas.hint() != null, 6.0), "the client had the island's things")
	(host.get_node("Travel") as IslandTravel).travel(CAY)
	assert_true(await wait_until(func() -> bool: return _on_cay(client), 6.0))
	await wait_seconds(0.5)
	_assert_bare(host, host, "host")
	_assert_bare(client, host, "client")
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool: return _on_cay(late), 6.0))
	await wait_seconds(0.5)
	_assert_bare(late, host, "joiner")


func test_a_client_and_a_joiner_find_the_cay_bare_after_island_4() -> void:
	await _cay_from(4)


func test_a_client_and_a_joiner_find_the_cay_bare_after_island_5() -> void:
	await _cay_from(5)


func test_tito_takes_nothing_from_a_client_who_knows_the_line() -> void:
	var pair: Array[CoopSession] = await _pair_on(5)
	if pair.is_empty():
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var trades := NpcKeeper.of(host).trade
	var theirs := NpcKeeper.of(client).trade
	var peer: int = client.multiplayer.get_unique_id()
	var on_host: PlayerBody = host.body(peer)
	var offers := TraderData.of(&"tito").offers
	var offer: int = offers.find(offers.filter(func(each: TradeOfferData) -> bool: return each.id == &"cabo")[0])
	var tito := NpcKeeper.of(host).body_of(&"tito")
	assert_not_null(tito)
	on_host.global_position = tito.global_position + Vector2(8.0, 0.0)
	NpcKeeper.of(host).talk_of(&"tito").mark_met(on_host.get_instance_id())
	PeopleRig.empty_hands(on_host)
	PeopleRig.hold(on_host, &"cuc_coin", 12)
	assert_true(Oficio.of(on_host).learn(&"raft_amarre"))
	assert_true(await wait_until(func() -> bool: return Oficio.of(client.body(peer)).has_learned(&"raft_amarre"), 6.0), "the client hears what they know")
	theirs.send_ask(&"tito", offer, &"cuc_coin")
	assert_true(await wait_until(func() -> bool: return theirs.last_answer >= 0, 6.0))
	assert_eq(theirs.last_answer, TradeRules.Answer.get("KNOWN", -99))
	assert_eq(on_host.inventory.count_id(&"cuc_coin"), 12)
	assert_eq(trades.sold_of(&"tito", offer), 0)

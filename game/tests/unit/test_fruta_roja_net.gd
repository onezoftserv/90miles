extends GutTest
## fruta-roja over ENet on localhost (NetHarness): every peer draws the run's looks from the host's
## run seed, so a client shows the host's; a client's bite (its intent, run on the host) names the plant for the party,
## every peer knows it and says it; a client's profile plants reach the party through the carry
## (unknown plants only); a player who joins later gets the looks and the known list on arrival,
## unsaid. A client never names a plant by itself, and a message that is not the host's is dropped.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0
const NONI: StringName = &"noni"

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _host_setup(session: CoopSession) -> void:
	_setup(session)
	session.world_state = {"run_seed": 7}


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


func test_the_party_shares_its_looks_and_what_it_learns() -> void:
	var host := net.add_host(_host_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var on_host := IdentifyKeeper.find(host)
	var on_client := IdentifyKeeper.find(client)
	assert_not_null(on_host, "the host's session keeps the identify game")
	assert_not_null(on_client, "and the client's")
	if on_host == null or on_client == null:
		return
	var same_looks := func() -> bool: return not on_host.looks.is_empty() and on_client.looks == on_host.looks
	assert_true(await wait_until(same_looks, TIMEOUT_S), "the client draws the host's looks from its run seed")
	assert_eq(on_host.looks, PlantLooks.draw(7), "drawn from the run seed")
	# A client names nothing by itself, and drops what is not the host's.
	assert_false(on_client.identify(NONI), "a client's keeper names nothing")
	on_client.receive_state(PackedStringArray(["manzanillo"]), "manzanillo")
	assert_false(on_client.knows(&"manzanillo"), "a message that is not the host's is dropped")
	# The client's player eats a noni: the intent runs on the host, which names it for the party.
	var mine := net.own_body(client)
	var theirs := host.body(net.peer_id(client))
	theirs.inventory.add(NONI, 2)
	theirs.meters.set_value(DataEnums.Meter.HUNGER, 50.0)
	var heard: Array[bool] = []
	on_client.identified.connect(func(id: StringName, said: bool) -> void:
		if id == NONI:
			heard.append(said))
	client.use_item(_slot_of(theirs, NONI), 0, 0)
	var named := func() -> bool: return on_client.knows(NONI)
	assert_true(await wait_until(named, TIMEOUT_S), "the client learns it")
	assert_true(on_host.knows(NONI), "the host named it")
	assert_eq(theirs.inventory.count_id(NONI), 1, "one eaten, on the host")
	assert_eq(heard, [true] as Array[bool], "said once on the client")
	assert_eq(PlantLooks.shown_name(_item(NONI), mine), "Noni", "the client's own HUD reads it")
	# The client's profile plants reach the party through the carry; anything else is dropped.
	client.ask_carried([], PackedInt32Array(), PackedStringArray(), PackedStringArray(), PackedStringArray(["jaguey", "coco"]))
	var carried := func() -> bool: return on_host.knows(&"jaguey") and on_client.knows(&"jaguey")
	assert_true(await wait_until(carried, TIMEOUT_S), "a client's profile plants are the party's")
	assert_false(on_host.known.has(&"coco"), "unknown plants only")
	# A player who joins later gets the looks and what the party knows, unsaid.
	var late := net.add_client(_setup)
	var on_late := IdentifyKeeper.find(late)
	assert_not_null(on_late)
	if on_late == null:
		return
	var late_heard: Array[bool] = []
	on_late.identified.connect(func(_id: StringName, said: bool) -> void: late_heard.append(said))
	var caught_up := func() -> bool: return on_late.looks == on_host.looks and on_late.known == on_host.known
	assert_true(await wait_until(caught_up, TIMEOUT_S), "a joiner draws the looks and gets the known list")
	assert_eq(late_heard.size(), on_host.known.size(), "each plant arrives once")
	assert_false(late_heard.has(true), "nothing said on arrival")

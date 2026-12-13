extends GutTest
## los-finales over ENet on localhost (NetHarness), coop-networking "Run flags on every peer": a run
## flag the host sets or clears reaches the client, one message each and none for no change; a joiner
## gets the host's flags so far and loses any stale one of its own; a message not from the host, or
## not shaped like a flag, changes nothing, and a set past the cap is cut; both peers' ending cards,
## each read from its own copy of the flags, carry the same lines.

const TIMEOUT_S: float = 6.0
const CAR: StringName = &"almendron_a_bordo"
const GULL: StringName = &"galleguito_a_bordo"
const CAR_ES: String = "Del almendrón quedan la llave en el bolsillo y el olor a gasolina en la ropa."

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


func test_a_flag_the_host_sets_or_clears_reaches_the_client() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	var sent: int = host.run_flags_sent
	host.run_record.set_flag(CAR)
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(CAR), TIMEOUT_S), "the client hears the car came along")
	host.run_record.set_flag(CAR)
	host.run_record.clear_flag(CAR)
	assert_true(await wait_until(func() -> bool: return not client.run_record.has_flag(CAR), TIMEOUT_S), "and that it is cleared")
	assert_eq(host.run_flags_sent, sent + 2, "one message per change, none for a flag set twice")
	host.run_record.clear_flag(CAR)
	assert_eq(host.run_flags_sent, sent + 2, "clearing what is not set sends nothing")
	assert_eq(client.run_flags_sent, 0, "a client sends none")


func test_a_joiner_gets_the_flags_so_far_and_loses_stale_ones() -> void:
	var host := net.add_host()
	host.run_record.set_flag(CAR)
	host.run_record.set_flag(GULL)
	assert_eq(host.run_flags_sent, 0, "nobody to tell yet")
	var stale := func(session: CoopSession) -> void: session.run_record.set_flag(&"old_run_flag")
	var client := await net.join(stale)
	assert_not_null(client)
	if client == null:
		return
	var told := func() -> bool: return client.run_record.has_flag(CAR) and client.run_record.has_flag(GULL)
	assert_true(await wait_until(told, TIMEOUT_S), "the joiner has the host's flags")
	assert_false(client.run_record.has_flag(&"old_run_flag"), "and none the host does not")
	assert_eq(host.run_flags_sent, 1, "the whole set in one message")


func test_a_message_not_from_the_host_or_not_a_flag_changes_nothing() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	client.receive_run_flag(String(CAR), true)
	client.receive_run_flags(PackedStringArray([String(GULL)]))
	assert_false(client.run_record.has_flag(CAR) or client.run_record.has_flag(GULL), "a call not from the host changes nothing")
	var odd := PackedStringArray(["", "x".repeat(CoopSession.MAX_FLAG_LENGTH + 1), String(CAR)])
	host.receive_run_flags.rpc_id(net.peer_id(client), odd)
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(CAR), TIMEOUT_S))
	assert_eq(client.run_record.flags.size(), 1, "only the id shaped like a flag")
	host.receive_run_flag.rpc_id(net.peer_id(client), "", true)
	host.receive_run_flag.rpc_id(net.peer_id(client), String(GULL), true)
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(GULL), TIMEOUT_S))
	assert_eq(client.run_record.flags.size(), 2, "the empty name was dropped")
	var many := PackedStringArray()
	for index: int in CoopSession.MAX_RUN_FLAGS + 40:
		many.append("flag_%d" % index)
	host.receive_run_flags.rpc_id(net.peer_id(client), many)
	var cut := func() -> bool: return client.run_record.flags.size() == CoopSession.MAX_RUN_FLAGS
	assert_true(await wait_until(cut, TIMEOUT_S), "a set is cut at the cap")
	assert_false(client.run_record.has_flag(CAR), "and replaces the old one")


func test_both_peers_read_the_same_card() -> void:
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	host.run_record.set_flag(CAR)
	host.run_record.set_flag(GULL)
	assert_true(await wait_until(func() -> bool: return client.run_record.has_flag(GULL), TIMEOUT_S))
	var cards: Array[Array] = []
	for session: CoopSession in [host, client]:
		var made := RunSummary.new()
		made.landed = true
		for player_name: String in ["Yuni", "Lázaro"]:
			made.entries.append({"name": player_name, "dead": false, "cause": &"", "line": "", "line_id": &"", "peer": 0})
		made.flags = session.run_record.flags.duplicate()
		EndingScene.fill(made, false, GameState.content, "es")
		assert_eq(made.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS)
		var texts: Array[String] = []
		for page: Dictionary in made.ending_pages:
			texts.append(page["text"])
		cards.append(texts)
	assert_eq(cards[0], cards[1], "the same lines on both peers")
	assert_true((cards[1] as Array[String]).has(CAR_ES), "the client's card names the car too")

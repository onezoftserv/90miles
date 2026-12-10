extends GutTest
## la-chismosa, bengala and smouldering-scrub over ENet on localhost (NetHarness), a host and one
## client: the client sees the host's truth and makes none of its own. A lamp in the client
## player's hand is lit on both peers; a lamp set down is lit on both; a flare the client throws is
## thrown by the host and burns on both; the host's smoke stands on the client, flares there and
## goes when stamped; a client that calls the host's methods changes nothing; a late mark from a
## peer that is not the host is dropped.

const SPAWNS: Array[Vector2] = [Vector2(40.0, 56.0), Vector2(120.0, 56.0), Vector2(200.0, 56.0), Vector2(280.0, 56.0)]
const NIGHT := DataEnums.DayPhase.NIGHT
const TIMEOUT_S: float = 5.0

var net: NetHarness
var host: CoopSession
var client: CoopSession
var host_keeper: LightKeeper
var client_keeper: LightKeeper


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _join() -> bool:
	host = net.add_host(_setup)
	client = await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return false
	net.silence_input()
	host_keeper = LightKeeper.of(host)
	client_keeper = LightKeeper.of(client)
	host_keeper.phase_override = NIGHT
	client_keeper.phase_override = NIGHT
	return true


func _spots(session: CoopSession, source: LightSpot.Source) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(session):
		if spot.source == source:
			found.append(spot)
	return found


func _slot_of(body: PlayerBody, item_id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			return i
	return -1


func test_a_keeper_stands_in_every_session_under_one_name() -> void:
	if not await _join():
		return
	assert_eq(String(host_keeper.name), "LightKeeper")
	assert_eq(String(client_keeper.name), "LightKeeper")
	assert_true(host_keeper.is_host())
	assert_false(client_keeper.is_host())


func test_a_clients_lamp_is_lit_set_down_and_burning_on_both_peers() -> void:
	if not await _join():
		return
	var peer: int = net.peer_id(client)
	var holder := host.body(peer)
	var own := net.own_body(client)
	holder.inventory.add(&"chismosa", 1)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"chismosa") == 1, TIMEOUT_S), "the client has its lamp")
	client.hold_slot(_slot_of(own, &"chismosa"))
	assert_true(await wait_until(func() -> bool: return _spots(host, LightSpot.Source.CARRIED).size() == 1, TIMEOUT_S), "lit on the host")
	assert_eq(_spots(host, LightSpot.Source.CARRIED)[0].carrier, holder)
	assert_true(await wait_until(func() -> bool: return _spots(client, LightSpot.Source.CARRIED).size() == 1, TIMEOUT_S), "and on the client")
	assert_eq(_spots(client, LightSpot.Source.CARRIED)[0].carrier, own, "on the client's own body")
	# The client sets it down: the host lays it, both see it lit on the ground.
	assert_false(client_keeper.set_down(own, &"chismosa"), "a client sets nothing down itself")
	client.use_item(_slot_of(own, &"chismosa"), 0)
	assert_true(await wait_until(func() -> bool: return _spots(host, LightSpot.Source.GROUND).size() == 1 and _spots(host, LightSpot.Source.CARRIED).is_empty(), TIMEOUT_S), "set down on the host")
	assert_true(await wait_until(func() -> bool: return _spots(client, LightSpot.Source.GROUND).size() == 1 and _spots(client, LightSpot.Source.CARRIED).is_empty(), TIMEOUT_S), "and on the client")
	assert_eq(_spots(client, LightSpot.Source.GROUND)[0].global_position - client.global_position, _spots(host, LightSpot.Source.GROUND)[0].global_position - host.global_position, "in the same place")
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"chismosa") == 0, TIMEOUT_S), "out of the client's inventory")


func test_a_clients_flare_is_thrown_by_the_host_and_burns_on_both_peers() -> void:
	if not await _join():
		return
	var peer: int = net.peer_id(client)
	var thrower := host.body(peer)
	var own := net.own_body(client)
	thrower.inventory.add(&"flare", 1)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"flare") == 1, TIMEOUT_S))
	assert_eq(client_keeper.throw_flare(own, 7.0, 40.0), FlareThrow.NO_SPOT, "a client throws nothing itself")
	host_keeper.set_facing(thrower, Vector2.RIGHT)
	client.use_item(_slot_of(own, &"flare"), 0)
	assert_true(await wait_until(func() -> bool: return _spots(host, LightSpot.Source.FLARE).size() == 1, TIMEOUT_S), "burning on the host")
	var burning := _spots(host, LightSpot.Source.FLARE)[0]
	assert_true(burning.decoy)
	assert_eq(burning.position, thrower.position + Vector2(7.0 * 16.0, 0.0), "where the host worked out")
	assert_true(await wait_until(func() -> bool: return _spots(client, LightSpot.Source.FLARE).size() == 1, TIMEOUT_S), "and on the client")
	assert_eq(_spots(client, LightSpot.Source.FLARE)[0].position, burning.position)
	assert_true(await wait_until(func() -> bool: return own.inventory.count_id(&"flare") == 0, TIMEOUT_S), "one use")
	host_keeper.set_physics_process(false)
	host_keeper.step(41.0)
	assert_true(await wait_until(func() -> bool: return _spots(client, LightSpot.Source.FLARE).is_empty(), TIMEOUT_S), "burnt out on the client too")


func test_the_hosts_smoke_stands_flares_and_goes_on_the_client() -> void:
	if not await _join():
		return
	host_keeper.set_physics_process(false)
	assert_null(client_keeper.start_smoke(Vector2i(10, 3)), "a client starts no smoke")
	var patch := host_keeper.start_smoke(Vector2i(10, 3))
	host_keeper.step(0.1)
	assert_true(await wait_until(func() -> bool: return client_keeper.smoke != null, TIMEOUT_S), "the smoke reaches the client")
	var copy := client_keeper.smoke
	assert_eq(copy.position, patch.position)
	assert_false(copy.flared)
	assert_true(copy.interactable.usable_by(net.own_body(client)), "the client is offered the stamp")
	assert_eq(copy.interactable.hold_time_s, patch.interactable.hold_time_s)
	host_keeper.step(host_keeper.smoulder_tuning.window_s)
	assert_true(patch.flared)
	assert_true(await wait_until(func() -> bool: return copy.flared, TIMEOUT_S), "it flares on the client")
	assert_false(copy.is_in_group(PlayerBody.FIRE_GROUP), "only the host's patch is smoke for a patrol")
	copy.interactable.use(net.own_body(client))
	await wait_process_frames(5)
	assert_not_null(host_keeper.smoke, "a client's own stamp reaches no one")
	patch.interactable.use(host.body(net.peer_id(client)))
	host_keeper.step(0.1)
	assert_true(await wait_until(func() -> bool: return client_keeper.smoke == null or not is_instance_valid(client_keeper.smoke) or client_keeper.smoke.is_queued_for_deletion(), TIMEOUT_S), "stamped out by the host, gone on the client")


func test_malformed_marks_are_dropped() -> void:
	var raw: Array = [
		[LightKeeper.Mark.FLARE, 1, &"", Vector2(10.0, 10.0)],
		[LightKeeper.Mark.FLARE, 2, &"", Vector2(INF, 0.0)],
		[99, 1, &"", Vector2.ZERO],
		["x", 1, &"", Vector2.ZERO],
		[LightKeeper.Mark.CARRIED, 1, 5, Vector2.ZERO],
		[LightKeeper.Mark.SMOKE, 3, "flared", Vector2(4.0, 4.0)],
		"junk",
		[LightKeeper.Mark.FLARE, 1],
	]
	var kept := LightKeeper.checked_marks(raw)
	assert_eq(kept.size(), 2)
	assert_eq(kept[0], [LightKeeper.Mark.FLARE, 1, &"", Vector2(10.0, 10.0)])
	assert_eq(kept[1][2], &"flared")
	var many: Array = []
	for i: int in 100:
		many.append([LightKeeper.Mark.FLARE, i, &"", Vector2.ZERO])
	assert_eq(LightKeeper.checked_marks(many).size(), LightKeeper.MAX_MARKS)

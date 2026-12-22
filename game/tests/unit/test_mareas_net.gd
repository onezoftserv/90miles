extends GutTest
## mareas over ENet on localhost (NetHarness): every peer works out the same band, chamber and mark
## from the layout; the tide is each peer's reading of the clock the host owns; the chamber's cache
## is searched on the host only, opens on every client and is found open by a joiner; and the flood
## catches a client's player on the host.

const TIMEOUT_S: float = 6.0
const LOW_S: float = 100.0
const REEF_INDEX: int = 4

static var _layout: IslandLayoutData = null

var net: NetHarness
var tuning: TideTuning


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = TideTuning.standard()


func after_each() -> void:
	net.teardown()


# A generated reef whose cave has a chamber (island 4 of the journey: the first reef with the cave).
func _reef() -> IslandLayoutData:
	if _layout == null:
		for run_seed: int in range(1, 13):
			var layout: IslandLayoutData = IslandGenerator.generate(run_seed, REEF_INDEX, ReefSamples.chain()).layout
			if not TideBand.chamber(IslandLayout.build(layout), tuning, TideBand.layout_seed(layout, REEF_INDEX)).is_empty():
				_layout = layout
				break
	return _layout


# Every branch furnishes the same tide at the same path, as the island's furnish does, at low tide.
func _setup(session: CoopSession) -> void:
	var built := IslandLayout.build(_reef())
	session.terrain = built.terrain
	session.climate.time_of_day_s = LOW_S
	TideKeeper.furnish(session, built, _reef(), REEF_INDEX)


func _keeper(session: CoopSession) -> TideKeeper:
	return TideKeeper.of(session)


func _pickups(session: CoopSession) -> int:
	var count: int = 0
	for node: Node in session.pickups.get_children():
		if node is WorldItem and not node.is_queued_for_deletion():
			count += 1
	return count


func test_the_cache_opens_on_every_peer_and_for_a_joiner() -> void:
	assert_not_null(_reef())
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	assert_eq(_keeper(host).band, _keeper(client).band, "the same band on both")
	assert_eq(_keeper(host).chamber, _keeper(client).chamber, "the same chamber on both")
	assert_eq(_keeper(host).mark, _keeper(client).mark, "the same mark on both")
	assert_true(_keeper(host).low)
	assert_true(_keeper(client).low, "the client reads the tide off its copy of the clock")
	assert_eq(net.own_body(client).terrain, _keeper(client).live as TerrainQuery, "a client's player walks the live ground")
	var id: int = net.peer_id(client)
	assert_eq(host.body(id).terrain, _keeper(host).live as TerrainQuery, "and so does the host's copy of them")
	# A client cannot open it by saying so: only the host's interaction searches.
	_keeper(client).cache.interacted.emit(net.own_body(client))
	await wait_process_frames(5)
	assert_false(_keeper(client).cache_is_open())
	assert_false(_keeper(host).cache_is_open())
	# The client's player searches, on the host.
	_keeper(host).cache.interacted.emit(host.body(id))
	assert_true(_keeper(host).cache_is_open())
	assert_true(await wait_until(func() -> bool: return _keeper(client).cache_is_open(), TIMEOUT_S))
	assert_false(_keeper(client).cache.enabled)
	assert_eq(_pickups(host), tuning.cache_rolls)
	assert_true(await wait_until(func() -> bool: return _pickups(client) == tuning.cache_rolls, TIMEOUT_S), "its things lie on the client's rock too")
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await wait_until(func() -> bool: return _keeper(late).cache_is_open(), TIMEOUT_S), "a joiner finds it searched")


func test_the_flood_catches_a_clients_player_on_the_host() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var id: int = net.peer_id(client)
	var theirs := host.body(id)
	var keeper := _keeper(host)
	keeper.roll = func() -> float: return 0.99
	theirs.position = IslandLayout.cell_center(keeper.chamber[0])
	theirs.meters.energy = 80.0
	host.body(CoopSession.HOST_ID).meters.energy = 80.0
	watch_signals(keeper)
	var told: Array[StringName] = []
	_keeper(client).caught_me.connect(func(swept: StringName) -> void: told.append(swept))
	host.climate.time_of_day_s = tuning.turns_s[1] + 0.5
	client.climate.time_of_day_s = tuning.turns_s[1] + 0.5
	keeper.step()
	assert_signal_emit_count(keeper, "caught", 1)
	assert_signal_not_emitted(keeper, "caught_me", "it was not the host's player")
	assert_true(await wait_until(func() -> bool: return told == ([&""] as Array[StringName]), TIMEOUT_S), "la-cueva-avisa: the client hears that it was caught")
	assert_almost_eq(theirs.meters.energy, 80.0 + tuning.caught_meters[DataEnums.Meter.ENERGY], 0.5, "the one in the chamber pays")
	assert_almost_eq(host.body(CoopSession.HOST_ID).meters.energy, 80.0, 0.5, "the one on the shore does not")
	# The client's own keeper never charges anyone: it only redraws.
	var client_keeper := _keeper(client)
	watch_signals(client_keeper)
	client_keeper.step()
	assert_false(client_keeper.low)
	assert_signal_not_emitted(client_keeper, "caught")

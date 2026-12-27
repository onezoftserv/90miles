extends GutTest
## no-ha-pasado over the network (weather-daynight "A client's own count of the sky", ui-shell "Telling the
## hurricane"): a host and a client over ENet on localhost (NetHarness), each with a sky of its own, as two
## computers have (the shells of ShellHarness share one, so they never disagree). The client's clock runs
## ahead and the storm comes in on its screen first; the host's sky then arrives with the storm still to
## come. The client is never told that it passed, whether it was a moment ahead or many seconds, and is told
## once when it does.

const SYNC_S: float = 6.0
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const STORM: StringName = &"huracan"

var net: NetHarness
var host_sky: WorldSky


func before_each() -> void:
	net = NetHarness.new(self)
	host_sky = _sky()


func after_each() -> void:
	net.teardown()


static func _sky() -> WorldSky:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.weather.rolls_enabled = false
	sky.start_at(100.0)
	return sky


static func _advance(sky: WorldSky, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0:
		sky.advance(minf(left, 1.0))
		left -= 1.0


static func _keeper(session: CoopSession, storm: WeatherData) -> HurricaneKeeper:
	var keeper := HurricaneKeeper.new()
	keeper.name = HurricaneKeeper.NAME
	session.add_child(keeper)
	keeper.setup(session, storm, session.sky)
	return keeper


# The host's sky as it stands, taken by the client.
func _told(host: CoopSession, client: CoopSession) -> bool:
	var taken: Array[bool] = [false]
	var mark := func() -> void: taken[0] = true
	client.sky.changed.connect(mark)
	host.send_sky()
	var came: bool = await wait_until(func() -> bool: return taken[0], SYNC_S)
	client.sky.changed.disconnect(mark)
	return came


func test_nobody_is_told_that_it_passed_when_it_arrives() -> void:
	var storm := GameState.content.get_entry(&"weather", STORM) as WeatherData
	var host := net.add_host(func(session: CoopSession) -> void: session.sky = host_sky)
	var client := await net.join(func(session: CoopSession) -> void: session.sky = _sky())
	assert_not_null(client)
	if client == null:
		return
	_keeper(host, storm)
	assert_true(await _told(host, client))
	var own := _keeper(client, storm)
	var watch := HurricaneWatch.new()
	add_child_autofree(watch)
	watch.set_process(false)
	watch.bind(client, client.multiplayer.get_unique_id(), null)
	var ends: Array[int] = [0]
	own.passed.connect(func() -> void: ends[0] += 1)
	var broke: Array[int] = [0]
	own.came_in.connect(func() -> void: broke[0] += 1)
	# uno-pa-cada-uno: an untied raft, which goes when the storm breaks things on this screen.
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = String(RaftChip.RAFT_NAME)
	client.add_child(raft)
	own.came_in.connect(raft.free)
	var toll := StormToll.new()
	var me: int = client.multiplayer.get_unique_id()
	_advance(host_sky, host_sky.weather.pending_in_s - 20.0)
	assert_true(await _told(host, client))
	assert_true(own.is_warned())
	toll.step(0.1, client, me)
	# Twenty seconds ahead, which the host puts right.
	_advance(client.sky, 20.5)
	assert_true(own.came and own.is_blowing(), "it is here on the client's screen")
	watch.step()
	assert_true(await _told(host, client))
	assert_true(own.is_warned() and not own.is_blowing(), "the host says that it is still to come")
	assert_false(own.gone, "which is not its end")
	assert_eq(broke[0], 0, "and an untied raft still lies there: only the host's storm takes it")
	assert_true(own.ties_open(), "to be tied")
	watch.step()
	# A moment ahead, which stands.
	_advance(host_sky, 19.0)
	_advance(client.sky, 20.5)
	assert_true(await _told(host, client))
	assert_true(own.is_blowing(), "it stays")
	assert_false(own.gone)
	watch.step()
	assert_eq(ends[0], 0)
	assert_eq(watch.told, [HurricaneWatch.STARTED] as Array[StringName], "its player says that it is here, and only that")
	assert_eq(broke[0], 0, "ahead of the host, nothing is broken yet")
	toll.step(StormToll.SETTLE_S, client, me)
	assert_eq(toll.due.size(), 0, "and nothing is counted")
	_advance(host_sky, 2.0)
	assert_true(await _told(host, client))
	assert_eq(broke[0], 1, "the host's storm is in: now, and once")
	toll.step(StormToll.SETTLE_S, client, me)
	assert_eq(toll.due, [[StormToll.TOOK_KEY, 0]] as Array[Array], "and its player reads that the raft is gone")
	_advance(host_sky, storm.duration_s + 2.0)
	assert_true(await _told(host, client))
	# un-texto-a-la-vez: that it passed waits for what they are saying.
	AlbumRig.free_bubble_in(client)
	watch.step()
	assert_true(own.gone, "and hears the real end")
	assert_eq(ends[0], 1)
	assert_eq(watch.told, [HurricaneWatch.STARTED, HurricaneWatch.PASSED] as Array[StringName])

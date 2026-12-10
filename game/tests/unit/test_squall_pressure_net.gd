extends GutTest
## squall-pressure over the wire: the pressure stays on the host; a client learns of the forecast
## from the host's sky state, then of the warning and the squall, and never builds its own.

const TIMEOUT_S: float = 5.0

var net: NetHarness
var host_sky: WorldSky


func before_each() -> void:
	net = NetHarness.new(self)
	host_sky = WorldSky.from_catalog(GameState.content)


func after_each() -> void:
	net.teardown()


func _host(session: CoopSession) -> void:
	session.sky = host_sky


func _client(session: CoopSession) -> void:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.weather.rolls_enabled = false
	session.sky = sky


func test_a_client_feels_the_hosts_squall_coming() -> void:
	host_sky.start_at(0.0, 31)
	net.add_host(_host)
	var client := await net.join(_client)
	if client == null:
		fail_test("join failed")
		return
	assert_false(client.sky.weather.forecast)
	while not host_sky.weather.forecast:
		host_sky.advance(0.5)
	assert_null(host_sky.weather.pending)
	assert_true(await wait_until(func() -> bool: return client.sky.weather.forecast, TIMEOUT_S), "the forecast reaches the client")
	assert_null(client.sky.weather.pending, "before any horizon line")
	assert_eq(client.sky.weather.pressure.value, 0.0, "the client builds no pressure of its own")
	while host_sky.weather.pending == null:
		host_sky.advance(0.5)
	assert_true(await wait_until(func() -> bool: return client.sky.horizon_line_visible(), TIMEOUT_S), "then the horizon line")
	host_sky.advance(60.0)
	assert_true(await wait_until(func() -> bool: return client.sky.weather.current.id == &"squall", TIMEOUT_S), "then the squall")
	assert_true(await wait_until(func() -> bool: return not client.sky.weather.forecast, TIMEOUT_S), "and the forecast is over")


func test_a_joiner_arrives_into_a_forecast() -> void:
	host_sky.start_at(0.0, 31)
	while not host_sky.weather.forecast:
		host_sky.advance(0.5)
	net.add_host(_host)
	var client := await net.join(_client)
	if client == null:
		fail_test("join failed")
		return
	assert_true(await wait_until(func() -> bool: return client.sky.weather.forecast, TIMEOUT_S))

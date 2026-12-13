extends GutTest
## quemao over ENet on localhost (NetHarness): the host burns the client's player at the sunstroke mark
## in direct sun, and the client's own HUD shows "Quemao" with the host's time on its bar; the host's
## cure takes it off the client's HUD. The client never sets the burn or its time.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0
const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const SUNBURN := DataEnums.Status.SUNBURN

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func test_a_clients_hud_shows_the_hosts_burn_and_its_time() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var on_host := host.body(net.peer_id(client))
	var own := net.own_body(client)
	var hud := METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(own.meters)
	var row := hud.status_row(&"burnt")
	# The host burns the client's player: Calor at the mark in noon sun.
	var noon := MeterContext.new()
	noon.phase = DataEnums.DayPhase.DAY
	noon.midday = true
	on_host.meters.heat = 100.0
	on_host.meters.tick(0.5, noon)
	assert_true(on_host.meters.has_status(SUNBURN), "burnt on the host")
	var burnt := func() -> bool: return own.meters.has_status(SUNBURN) and own.meters.burn_left_s > 700.0
	assert_true(await wait_until(burnt, TIMEOUT_S), "the client holds the burn and its time")
	assert_eq(own.meters.status_time_left(SUNBURN), 0.0, "the count-down stays on the host")
	hud.step(0.1)
	assert_true(row.visible, "the client's HUD says Quemao")
	assert_gt(row.fill_ratio(), 0.95, "with the host's whole day on the bar")
	# Half a day out of the sun on the host: the client's bar follows.
	var shade := MeterContext.new()
	shade.phase = DataEnums.DayPhase.DAY
	shade.shaded = true
	for step: int in 720:
		on_host.meters.tick(0.5, shade)
	var halved := func() -> bool: return absf(own.meters.burn_left_s - 360.0) < 2.0
	assert_true(await wait_until(halved, TIMEOUT_S), "the client's time follows the host's")
	hud.step(0.1)
	assert_almost_eq(row.fill_ratio(), 0.5, 0.01)
	on_host.meters.set_status(SUNBURN, false)
	var cured := func() -> bool: return not own.meters.has_status(SUNBURN) and own.meters.burn_left_s == 0.0
	assert_true(await wait_until(cured, TIMEOUT_S), "the cure reaches the client")
	hud.step(0.1)
	assert_false(row.visible, "and its row goes")

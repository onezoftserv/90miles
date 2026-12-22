extends GutTest
## cuenta-regresiva over ENet on localhost (NetHarness): the host stings and poisons the client's player, and
## the client's own HUD shows "Picao" and "Envenenao" emptying with the host's times; the cure takes
## both off. The client never sets a status or its time.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0
const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const ST := DataEnums.Status

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func test_a_clients_hud_counts_down_the_hosts_sting_and_poison() -> void:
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
	var stung_row := hud.status_row(&"stung")
	var poisoned_row := hud.status_row(&"poisoned")
	var sting_s: float = on_host.meters.tuning.stung_s
	on_host.meters.set_status(ST.STUNG, true)
	on_host.meters.start_draining_status(ST.POISON, 40.0, 10.0)
	var arrived := func() -> bool:
		return own.meters.has_status(ST.STUNG) and own.meters.has_status(ST.POISON) and own.meters.stung_left_s > sting_s - 1.0 and own.meters.poison_span_s > 39.0
	assert_true(await wait_until(arrived, TIMEOUT_S), "the client holds both statuses and their times")
	assert_eq(own.meters.status_time_left(ST.STUNG), 0.0, "the count-down stays on the host")
	hud.step(0.1)
	assert_true(stung_row.visible, "the client's HUD says Picao")
	assert_true(poisoned_row.visible, "and Envenenao")
	assert_true(await wait_until(func() -> bool: return own.meters.health_owed == on_host.meters.health_owed and own.meters.health_owed > 9.0, TIMEOUT_S), "aviso-a-tiempo: and what the poison still takes")
	assert_gt(stung_row.fill_ratio(), 0.9)
	assert_gt(poisoned_row.fill_ratio(), 0.9)
	# 20 s on the host: the client's bars follow.
	var context := MeterContext.new()
	for step: int in 40:
		on_host.meters.tick(0.5, context)
	var moved := func() -> bool: return absf(own.meters.poison_left_s - 20.0) < 1.0
	assert_true(await wait_until(moved, TIMEOUT_S), "the client's poison time follows the host's")
	hud.step(0.1)
	assert_almost_eq(poisoned_row.fill_ratio(), 0.5, 0.03, "half the poison bar")
	assert_almost_eq(stung_row.fill_ratio(), (sting_s - 20.0) / sting_s, 0.05, "the sting's bar with it")
	on_host.meters.set_status(ST.STUNG, false)
	on_host.meters.set_status(ST.POISON, false)
	var cured := func() -> bool:
		return not own.meters.has_status(ST.STUNG) and not own.meters.has_status(ST.POISON) and own.meters.poison_span_s == 0.0
	assert_true(await wait_until(cured, TIMEOUT_S), "the cure reaches the client")
	hud.step(0.1)
	assert_false(stung_row.visible)
	assert_false(poisoned_row.visible)

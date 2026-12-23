extends GutTest
## empapao (survival-meters "Mojao") over ENet on localhost (NetHarness), closing the change's task
## 4.4: the host soaks the client's player and the client's own HUD shows "Mojao" with the host's
## wetness on its bar; as the host dries the player by a fire the client's bar follows down, and once
## dry the row goes. A client sees a teammate's drips from the synced bit, a late joiner sees an
## ongoing soak, and the client never soaks or dries itself: its own write is put back by the host's
## sync. The host's meters are ticked by hand with the contexts that soak and dry, as the solo tests
## do (test_empapao); its own frames go on ticking too, so values are compared with a margin.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0
const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const SOAKED := DataEnums.Status.SOAKED
## The host's own frames dry a body by up to `dry_per_s` a second while a test waits.
const MARGIN: float = 3.0

var net: NetHarness
var soak: SoakTuning = SoakTuning.standard()


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return []
	assert_true(await net.settle())
	net.silence_input()
	return [host, client]


# `seconds` of `context` on `meters`, in half-second steps.
func _tick(meters: SurvivalMeters, seconds: float, context: MeterContext) -> void:
	var left: float = seconds
	while left > 0.0001:
		var step: float = minf(left, 0.5)
		meters.tick(step, context)
		left -= step


func _swim() -> MeterContext:
	var context := MeterContext.new()
	context.phase = DataEnums.DayPhase.DUSK
	context.in_water = true
	context.swimming = true
	return context


func _night_fire() -> MeterContext:
	var context := MeterContext.new()
	context.phase = DataEnums.DayPhase.NIGHT
	context.drying_fire = true
	return context


func test_a_clients_mojao_bar_follows_the_hosts_wetness() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var on_host := host.body(net.peer_id(client))
	var own := net.own_body(client)
	var hud := METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(own.meters)
	var row: StatusRow = hud.status_row(&"soaked")
	assert_not_null(row)
	if row == null:
		return
	hud.step(0.1)
	assert_false(row.visible, "dry: no row on the client")
	# The host has the client's player swim for 3 s: soaked to the most.
	_tick(on_host.meters, 3.0, _swim())
	assert_true(on_host.meters.has_status(SOAKED), "soaked on the host")
	assert_eq(on_host.meters.wetness, soak.wet_max)
	var soaked := func() -> bool: return own.meters.has_status(SOAKED) and own.meters.wetness > soak.wet_max - MARGIN
	assert_true(await wait_until(soaked, TIMEOUT_S), "the client holds the status and the wetness")
	hud.step(0.1)
	assert_true(row.visible, "the client's HUD says it")
	# The second seat's usual look is a woman (mijo-y-mija).
	assert_eq(row.word.text, "Mojá")
	assert_gt(row.fill_ratio(), 0.95, "with a full bar")
	# Half dried by a fire at night on the host: the client's bar follows down.
	var half_s: float = (soak.wet_max / 2.0) / (soak.dry_per_s * soak.dry_night_factor + soak.dry_fire_per_s)
	_tick(on_host.meters, half_s, _night_fire())
	var host_half: float = on_host.meters.wetness
	assert_almost_eq(host_half, soak.wet_max / 2.0, MARGIN, "half dry on the host")
	var halved := func() -> bool: return absf(own.meters.wetness - on_host.meters.wetness) < 0.5 and own.meters.wetness < soak.wet_max * 0.55
	assert_true(await wait_until(halved, TIMEOUT_S), "the client's wetness follows the host's")
	assert_true(own.meters.has_status(SOAKED), "still soaked")
	hud.step(0.1)
	assert_almost_eq(row.fill_ratio(), own.meters.wetness_ratio(), 0.01, "the bar is the synced wetness")
	assert_lt(row.fill_ratio(), 0.55, "and has come down")
	# Dried the rest of the way: the status and the row go on the client.
	_tick(on_host.meters, half_s * 2.0, _night_fire())
	assert_false(on_host.meters.has_status(SOAKED), "dry on the host")
	assert_eq(on_host.meters.wetness, 0.0)
	var dry := func() -> bool: return not own.meters.has_status(SOAKED) and own.meters.wetness == 0.0
	assert_true(await wait_until(dry, TIMEOUT_S), "the client is dry too")
	hud.step(0.1)
	assert_false(row.visible, "and the Mojao row goes")


func test_a_client_sees_a_teammates_drips() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var yuni := host.body(CoopSession.HOST_ID)
	var seen := client.body(CoopSession.HOST_ID)
	var marks := BodyMarks.new()
	add_child_autofree(marks)
	marks.set_process(false)
	marks.bind(client)
	assert_false(marks.has_drips(seen), "dry: no drips")
	yuni.meters.set_wetness(soak.wet_max)
	var soaked := func() -> bool: return seen.meters.has_status(SOAKED)
	assert_true(await wait_until(soaked, TIMEOUT_S), "the client sees the host's player soaked")
	marks.tick()
	assert_true(marks.has_drips(seen), "and drips beside the figure")
	assert_eq(marks.drip_points(seen).size(), soak.drip_count)
	assert_false(marks.has_drips(net.own_body(client)), "the client's own player is dry")
	yuni.meters.set_wetness(0.0)
	var dried := func() -> bool: return not seen.meters.has_status(SOAKED)
	assert_true(await wait_until(dried, TIMEOUT_S), "the host dries them")
	marks.tick()
	assert_false(marks.has_drips(seen), "and the drips stop")


func test_a_late_joiner_sees_an_ongoing_soak() -> void:
	var host := net.add_host(_setup)
	var yuni := host.body(CoopSession.HOST_ID)
	yuni.meters.set_wetness(soak.wet_max)
	await wait_physics_frames(5)
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await net.settle())
	var seen := late.body(CoopSession.HOST_ID)
	var soaked := func() -> bool:
		return seen.meters.has_status(SOAKED) and absf(seen.meters.wetness - yuni.meters.wetness) < 0.5 and seen.meters.wetness > 0.0
	assert_true(await wait_until(soaked, TIMEOUT_S), "the joiner holds the host's soak and wetness")


func test_a_client_cannot_soak_or_dry_itself() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	var on_host := host.body(client_id)
	var own := net.own_body(client)
	# A dry client writes itself soaked: the host never takes it and puts its own state back.
	own.meters.set_wetness(soak.wet_max)
	assert_true(own.meters.has_status(SOAKED), "the client's copy took its own write")
	await wait_physics_frames(10)
	assert_eq(on_host.meters.wetness, 0.0, "the host's player stays dry")
	assert_false(on_host.meters.has_status(SOAKED))
	var put_back := func() -> bool: return own.meters.wetness == 0.0 and not own.meters.has_status(SOAKED)
	assert_true(await wait_until(put_back, TIMEOUT_S), "the host's sync puts dry back")
	# A soaked client writes itself dry: the host keeps it soaked and so does the client's copy.
	on_host.meters.set_wetness(soak.wet_max)
	var soaked := func() -> bool: return own.meters.has_status(SOAKED) and own.meters.wetness > 0.0
	assert_true(await wait_until(soaked, TIMEOUT_S))
	own.meters.set_wetness(0.0)
	assert_false(own.meters.has_status(SOAKED), "the client's copy took its own write")
	await wait_physics_frames(10)
	assert_true(on_host.meters.has_status(SOAKED), "the host's player stays soaked")
	assert_gt(on_host.meters.wetness, soak.wet_max - MARGIN)
	assert_true(await wait_until(soaked, TIMEOUT_S), "the host's sync puts the soak back")

extends GutTest
## la-cama over the network (coop-networking "Rest on every peer"; survival-meters "A day in the
## family's bed"; weather-daynight "The night goes faster while the party sleeps"): real shells for a
## host and a client over ENet on localhost (ShellHarness), on a line of the sandbar, the storm key and
## the final bar, after the hurricane has passed. Both peers stand the family's bed on the same cell.
## The client's player lies down through the host and reads "1 de 2 durmiendo" and the hour they get up
## until the host's player lies down too; then both are in the bed on both peers, the net let down on
## both screens, at the faster pace; after a whole day both get up restored, each reading the waking
## line, and the client holds the run's flag. A client back from a drop finds the host's player in the
## bed, with the mark over its body. The host's rest keeper is stepped by hand and its rate goes to a
## recorder. The 1-player cases are in test_la_cama_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const SOLO := preload("res://tests/unit/test_el_ciclon_solo.gd")
const S := RestKeeper.State
const N := RestKeeper.Note
const HOUSE: StringName = &"casa_de_la_familia"
const SLEPT_FLAG: StringName = &"cama_familia_dormida"

var shells: ShellHarness
var rates: Array[float] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	rates.clear()
	Journey.use(SOLO.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws.
	ChainVariants.pin(&"storm_family", &"")
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Engine.time_scale = 1.0
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _keeper(shell: GameShell) -> RestKeeper:
	return shell.session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


static func _bed(shell: GameShell) -> Bed:
	return shell.session.get_node_or_null(NodePath(Bed.NAME_PREFIX + String(HOUSE))) as Bed


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_key(shell) and HurricaneKeeper.of(shell.session) != null and _bed(shell) != null and _keeper(shell) != null


# The sky `seconds` on; the host sends it and the client's island reads it.
func _turn(host: GameShell, papo: GameShell, seconds: float) -> void:
	SOLO._turn(host, seconds)
	host.session.send_sky()
	var own := TideKeeper.of(papo.session)
	if own != null:
		own.step()


# Yuni hosting and Papo, both on the storm key after the hurricane, the sky's clock stopped and the
# host's rest keeper stepped by hand. [] on a timeout.
func _pair_after_the_storm() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return SOLO.RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_key(host) and _on_the_key(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the storm key")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	_turn(host, papo, SOLO.WARNING_S + SOLO.STORM_S + 1.0)
	assert_false(HurricaneKeeper.of(host.session).sea_closed(), "the hurricane passed")
	var keeper := _keeper(host)
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.set_physics_process(false)
	return [host, papo]


func test_a_client_and_the_host_sleep_a_day_in_the_bed_and_both_get_up_restored() -> void:
	var pair := await _pair_after_the_storm()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	var bed := _bed(host)
	assert_eq(_bed(papo).position, bed.position, "the same bed on both screens")
	var papo_body := host.session.body(peer)
	papo_body.meters.health = 50.0
	papo_body.meters.thirst = 20.0
	papo_body.global_position = bed.global_position
	# Papo's hold ends: the host lies his player down.
	bed.use(papo_body)
	assert_eq(hosts.state_of(peer), S.BED, "the host lies Papo's player in the bed")
	assert_true(await shells.wait(func() -> bool: return papos.local_state() == S.BED, SYNC_S), "and Papo hears it")
	assert_eq(papo.session.body(peer).rest_state, PlayerBody.REST_BED, "his own body lies still in its prediction")
	assert_true(await shells.wait(func() -> bool: return papos.count_text() == "1 de 2 durmiendo", SYNC_S), "Papo reads the count")
	assert_true(await shells.wait(func() -> bool: return papos.bed_until_s >= 0.0, SYNC_S), "and the hour he gets up")
	assert_almost_eq(papos.bed_until_s, host.session.climate.time_of_day_s, 0.01, "the same hour the next day")
	assert_true(await shells.wait(func() -> bool: return _bed(papo).look() == Bed.LOOK_SLEPT, SYNC_S), "the net down on his screen")
	assert_eq(bed.look(), Bed.LOOK_SLEPT, "and on Yuni's")
	hosts.step(0.1)
	assert_false(hosts.all_asleep(), "one of two asleep")
	assert_eq(rates, [] as Array[float], "one of two asleep: the day keeps its pace")
	# Yuni's hold: both in the bed, the faster pace.
	var me := host.session.body(1)
	me.global_position = bed.global_position
	bed.use(me)
	assert_eq(hosts.state_of(1), S.BED, "any number of players lie in it")
	hosts.step(0.1)
	assert_eq(rates, [hosts.tuning.sleep_rate] as Array[float], "both asleep: the faster pace")
	assert_true(await shells.wait(func() -> bool: return papos.count_text() == "2 de 2 durmiendo", SYNC_S))
	assert_true(await shells.wait(func() -> bool: return papo.session.body(1).rest_state == PlayerBody.REST_BED, SYNC_S), "Papo sees Yuni in the bed")
	# A whole day, counted by the host.
	for i: int in 72:
		hosts.step(10.0)
	assert_eq(hosts.state_of(1), S.AWAKE, "Yuni is up")
	assert_eq(hosts.state_of(peer), S.AWAKE, "and Papo")
	assert_eq(hosts.last_note, N.WOKE_BED, "Yuni reads the waking line")
	assert_almost_eq(papo_body.meters.health, papo_body.meters.health_max, 0.0001, "Papo's player restored on the host")
	assert_almost_eq(papo_body.meters.thirst, SurvivalMeters.MAX_VALUE, 0.0001)
	assert_true(host.session.run_record.has_flag(SLEPT_FLAG))
	assert_true(await shells.wait(func() -> bool: return papos.last_note == N.WOKE_BED, SYNC_S), "Papo reads it too")
	assert_true(await shells.wait(func() -> bool: return papos.local_state() == S.AWAKE and papos.bed_until_s < 0.0, SYNC_S), "up on his screen, no hour left")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(SLEPT_FLAG), SYNC_S), "Papo holds the run's flag")
	hosts.step(0.1)
	assert_eq(rates.back(), 1.0, "up: time runs as it did")


func test_a_client_back_from_a_drop_finds_the_host_in_the_bed() -> void:
	var pair := await _pair_after_the_storm()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var hosts := _keeper(host)
	var bed := _bed(host)
	var me := host.session.body(1)
	me.global_position = bed.global_position
	bed.use(me)
	assert_eq(hosts.state_of(1), S.BED, "Yuni lies in the bed")
	var old_id: int = shells.peer_id(papo)
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_id)), "Papo dropped")
	shells.rejoin(papo)
	var back := func() -> bool:
		if shells.peer_id(papo) == old_id or not _on_the_key(papo):
			return false
		var yuni := papo.session.body(1)
		return yuni != null and yuni.rest_state == PlayerBody.REST_BED
	assert_true(await shells.wait(back, LAND_S), "back on the key, Papo's copy has Yuni in the bed")
	if not back.call():
		return
	assert_eq(_keeper(papo).state_of(1), S.BED)
	assert_not_null(papo.session.body(1).get_node_or_null(NodePath(RestKeeper.MARK_NAME)), "the mark over Yuni's body")
	assert_true(await shells.wait(func() -> bool: return _bed(papo).look() == Bed.LOOK_SLEPT, SYNC_S), "and the net down")

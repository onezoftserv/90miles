extends GutTest
## lo-que-ya-llevaba (coop-networking "What a player did before a drop is still theirs") with two real
## shells over ENet (ShellHarness): Papo sleeps a full night's seconds and reads the diary, his
## connection drops, he comes back under a new peer id; the diary pays him nothing again and the dawn
## pays him the night. The host's rest keeper is stepped by hand. The 1-player cases are in
## test_lo_que_ya_llevaba_solo.gd.

const SYNC_S: float = 20.0
const DIARY: StringName = &"diario_periodo_especial"
const MORALE: DataEnums.Meter = DataEnums.Meter.MORALE

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 5.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Engine.time_scale = 1.0
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _rest(shell: GameShell) -> RestKeeper:
	return shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


func test_a_night_slept_and_a_diary_read_survive_a_drop() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	if papo == null:
		return
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	var old_peer: int = shells.peer_id(papo)
	var body := host.session.body(old_peer)
	var rest := _rest(host)
	rest.set_physics_process(false)
	host.session.climate.phase = DataEnums.DayPhase.NIGHT
	var fire := Node2D.new()
	add_child_autofree(fire)
	fire.global_position = body.global_position
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	assert_eq(rest.rest_for(old_peer), RestKeeper.Note.NONE, "Papo lies down by the fire")
	rest._step_peer(old_peer, rest.tuning.full_night_s)
	assert_eq(rest.slept_s(old_peer), rest.tuning.full_night_s)
	var diary := GameState.content.get_entry(&"items", DIARY) as TextData
	Lectura.of(host.session).read(body, diary)
	shells.go_home(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(old_peer), SYNC_S), "Papo drops")
	shells.rejoin(papo)
	papo.session.sky = null
	var back := func() -> bool: return papo.flow == GameShell.Flow.RUN and papo.session.body(shells.peer_id(papo)) != null and host.session.body(shells.peer_id(papo)) == body
	assert_true(await shells.wait(back, SYNC_S), "Papo is back in the same body")
	shells.silence_input()
	assert_ne(shells.peer_id(papo), old_peer, "under a new peer id")
	body.meters.set_value(MORALE, 40.0)
	assert_eq(Lectura.of(host.session).read(body, diary).size(), 1, "the diary's page opens")
	assert_almost_eq(body.meters.value(MORALE), 40.0, 0.1, "and pays no Ánimo again")
	body.meters.energy = 20.0
	rest._dawn()
	assert_almost_eq(body.meters.energy, 20.0 + body.meters.tuning.sleep_energy, 1.0, "the dawn pays the night he slept")

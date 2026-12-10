extends GutTest
## sabor with a host and a client over ENet on localhost (real shells, ShellHarness): a teammate's
## work near the Músico fills his meter at the teammate rate, the host alone holds the meter, the
## other peer hears the meter and the song, and the song's gifts reach the teammate in reach. The
## 1-player cases are in test_sabor.gd.

const BENCH: NodePath = ^"HutWorkbench"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func test_a_teammates_work_fills_the_meter_and_every_peer_hears_the_song() -> void:
	var tuning: SaborTuning = SaborTuning.standard()
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	host.settings.background_id = &"musico"
	papo.settings.background_id = &"mecanico"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var yuni: PlayerBody = host.session.body(1)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	var own: Sabor = Sabor.of(yuni)
	own.auto = false
	assert_true(own.is_musician())
	var bench := host.session.get_node(BENCH) as Workbench
	yuni.global_position = bench.global_position + Vector2(0.0, 10.0)
	papo_on_host.global_position = bench.global_position + Vector2(0.0, 10.0)
	var recipe := RecipeData.new()
	recipe.id = &"test_sabor_net_work"
	recipe.time_s = 500.0
	papo_on_host.crafter.register(recipe)
	assert_true(papo_on_host.crafter.start(recipe, bench), "the teammate works at the bench")
	own.step(10.0)
	assert_almost_eq(own.value, tuning.fill_per_s * 10.0, 0.001, "a teammate's work fills at the teammate rate")
	papo_on_host.global_position = bench.global_position + Vector2((tuning.work_radius_tiles + 2.0) * 16.0, 0.0)
	papo_on_host.crafter.register(recipe)
	var before: float = own.value
	own.step(10.0)
	assert_eq(own.value, before, "work out of reach fills nothing")
	papo_on_host.crafter.cancel()
	# The other peer hears the meter and the song, and cannot set either.
	var copy: Sabor = Sabor.of(papo.session.body(1))
	own.value = tuning.song(&"son").threshold + 4.0
	own.step(tuning.sync_s + 0.1)
	assert_true(await shells.wait(func() -> bool: return copy.value > 0.0), "the client hears the meter")
	papo_on_host.global_position = yuni.global_position + Vector2(16.0, 0.0)
	papo_on_host.meters.morale = 40.0
	assert_true(own.play())
	assert_true(await shells.wait(func() -> bool: return copy.song_id == &"son"), "and the song")
	assert_false(copy.play(), "a client's copy starts nothing")
	own.step(5.0)
	assert_almost_eq(papo_on_host.meters.morale, 40.0 + tuning.song(&"son").morale_per_s * 5.0, 0.2, "the teammate in reach gains the song's Ánimo")
	assert_false(papo.session.body(papo_id).has_node(NodePath(Sabor.MARK_NAME)), "no mark for a player who is no Músico")

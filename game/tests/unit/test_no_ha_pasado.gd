extends GutTest
## no-ha-pasado (weather-daynight "A client's own count of the sky"; ui-shell "Raft-site arrow", "When the
## raft-site arrow hides", "A teammate who is seeing things"): a client whose clock is a moment ahead of the
## host's keeps the storm, the calm or the dawn that already came to it, and obeys the host in anything
## else. With exactly 1 player, offline: while the goal is a roof against the hurricane the arrow leads to
## that roof, and to the raft again when it has passed; the arrow waits for what anybody is saying, and the
## dots over a friend's head are not drawn across words. The two-player storm is in test_no_ha_pasado_net.gd.

const SOLO := preload("res://tests/unit/test_el_ciclon_solo.gd")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_no_ha_pasado_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The host's sky with the hurricane warned and `left_s` to go, and a client's that took its state.
func _skies(left_s: float) -> Array[WorldSky]:
	var host := WorldSky.from_catalog(GameState.content)
	host.weather.rolls_enabled = false
	host.start_at(100.0)
	host.weather.warn_weather(&"huracan")
	host.advance(host.weather.pending_in_s - left_s)
	var own := WorldSky.from_catalog(GameState.content)
	own.weather.rolls_enabled = false
	assert_true(own.apply_state(host.to_state()))
	return [host, own]


func test_a_storm_that_came_in_here_first_stays() -> void:
	var skies := _skies(5.0)
	var heard: Array[StringName] = []
	skies[1].weather.weather_changed.connect(heard.append)
	skies[0].advance(4.0)
	skies[1].advance(5.5)
	assert_eq(skies[1].weather.current.id, &"huracan", "the client's own count gets there first")
	assert_true(skies[1].apply_state(skies[0].to_state()))
	assert_eq(skies[1].weather.current.id, &"huracan", "the host is a second behind: nothing goes back")
	assert_null(skies[1].weather.pending)
	var storm := GameState.content.get_entry(&"weather", &"huracan") as WeatherData
	assert_almost_eq(skies[1].weather.current_left_s, storm.duration_s + 1.0, 0.01, "and it ends when the host's does")
	skies[0].advance(1.0)
	assert_true(skies[1].apply_state(skies[0].to_state()))
	assert_eq(heard, [&"huracan"] as Array[StringName], "it came in once")


func test_a_storm_that_ended_here_first_stays_ended() -> void:
	var skies := _skies(1.0)
	var storm := GameState.content.get_entry(&"weather", &"huracan") as WeatherData
	for sky: WorldSky in skies:
		sky.advance(1.0)
		sky.advance(storm.duration_s - 2.0)
	var heard: Array[StringName] = []
	skies[1].weather.weather_changed.connect(heard.append)
	skies[1].advance(2.0)
	var after: StringName = skies[1].weather.current.id
	assert_ne(after, &"huracan")
	assert_eq(skies[0].weather.current.id, &"huracan", "the host's has two seconds left")
	assert_true(skies[1].apply_state(skies[0].to_state()))
	assert_eq(skies[1].weather.current.id, after)
	assert_eq(heard, [after] as Array[StringName], "it ended once")


func test_what_is_not_a_moments_lead_is_the_hosts_to_say() -> void:
	var skies := _skies(20.0)
	skies[1].advance(20.0)
	assert_eq(skies[1].weather.current.id, &"huracan")
	assert_true(skies[1].apply_state(skies[0].to_state()))
	assert_eq(skies[1].weather.current.id, WeatherCycle.DEFAULT_ID, "twenty seconds ahead: put right")
	assert_almost_eq(skies[1].weather.pending_in_s, 20.0, 0.01)
	skies[0].weather.call_off(&"huracan")
	skies[0].weather.start_weather(&"squall")
	assert_true(skies[1].apply_state(skies[0].to_state()))
	assert_eq(skies[1].weather.current.id, &"squall", "and any other weather comes as it always did")


func test_nobody_forecasts_the_rain_that_is_falling() -> void:
	var host := WorldSky.from_catalog(GameState.content)
	var own := WorldSky.from_catalog(GameState.content)
	for sky: WorldSky in [host, own] as Array[WorldSky]:
		sky.weather.rolls_enabled = false
		sky.start_at(100.0)
	host.weather.warn_weather(&"squall")
	host.advance(host.weather.pending_in_s - 2.0)
	host.weather.apply_forecast(true)
	assert_true(own.apply_state(host.to_state()))
	assert_true(own.weather.forecast)
	own.advance(3.0)
	assert_eq(own.weather.current.id, &"squall")
	assert_false(own.weather.forecast, "it is here")
	var told: Array[int] = [0]
	own.weather.weather_forecast.connect(func(_id: StringName) -> void: told[0] += 1)
	assert_true(own.apply_state(host.to_state()))
	assert_eq(own.weather.current.id, &"squall")
	assert_false(own.weather.forecast, "the host, a second behind, still forecasts it")
	assert_eq(told[0], 0)


func test_no_second_dawn() -> void:
	var host := WorldSky.from_catalog(GameState.content)
	var own := WorldSky.from_catalog(GameState.content)
	for sky: WorldSky in [host, own] as Array[WorldSky]:
		sky.weather.rolls_enabled = false
		sky.start_at(DayClock.DAY_S - 2.0)
	own.advance(2.5)
	assert_eq(own.clock.day, 2)
	var heard: Array[int] = []
	own.clock.phase_changed.connect(func(phase: DataEnums.DayPhase) -> void: heard.append(phase))
	host.advance(1.0)
	assert_true(own.apply_state(host.to_state()))
	assert_eq(own.clock.phase(), DataEnums.DayPhase.DAWN, "the host has a second of night left")
	assert_eq(own.clock.day, 2)
	assert_almost_eq(own.clock.time_of_day_s, 0.0, 0.01, "held at daybreak for the host to catch up")
	assert_eq(heard.size(), 0)
	host.start_at(300.0)
	assert_true(own.apply_state(host.to_state()))
	assert_almost_eq(own.clock.time_of_day_s, 300.0, 0.01, "any other hour is the host's")
	assert_eq(own.clock.day, 1)


func _on_the_key() -> GameShell:
	Journey.use(SOLO.storm_journey())
	ChainVariants.pin(SOLO.CHAIN, &"")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return SOLO.RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return SOLO.on_the_key(shell), LAND_S)
	if not SOLO.on_the_key(shell):
		return null
	WeatherManager.stop()
	shell.session.body(1).auto_advance = false
	return shell


func test_solo_the_arrow_leads_to_the_roof_while_the_goal_is_one() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var arrow: SiteArrow = shell.hud.site_arrow
	var text: HudText = HudText.load_default()
	var goal := func() -> Objective.Goal: return Objective.from(shell.session, 1, shell.island.layout, text, "es")
	shell.hud.refresh()
	assert_false(arrow.sheltering, "a hurricane two minutes and a half away: the raft first")
	SOLO._turn(shell, SOLO.WARNING_S - 30.0)
	var roofed: Vector2i = SOLO._roofed_cell(shell)
	body.global_position = shell.session.to_global(IslandLayout.cell_center(SOLO._open_scrub(shell)))
	var run: Objective.Goal = goal.call()
	assert_eq(run.step, Objective.Step.STORM_ROOF)
	assert_true(shell.session.terrain.is_sheltered(run.cell))
	shell.hud.refresh()
	assert_true(arrow.sheltering)
	assert_eq(arrow.shelter, shell.session.to_global(IslandLayout.cell_center(run.cell)))
	# The roof far to the east of the picture, whatever the island's own places are.
	arrow.avoid = func() -> Array[Rect2]: return []
	arrow.to_hud = func(_at: Vector2) -> Vector2: return Vector2(1200.0, 180.0)
	arrow.tick()
	assert_eq(arrow.direction(), Vector2i(1, 0), "it points at the roof")
	body.global_position = shell.session.to_global(IslandLayout.cell_center(roofed))
	shell.hud.refresh()
	assert_eq((goal.call() as Objective.Goal).step, Objective.Step.STORM_HOLD)
	assert_false(arrow.shown(), "under it, nothing calls the player out again")
	SOLO._turn(shell, SOLO.STORM_S + 40.0)
	shell.hud.refresh()
	assert_false(arrow.sheltering, "it passed: the raft again")


func test_the_arrows_wait_for_what_a_friend_says_too() -> void:
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	assert_eq(hud.bubble_rects().size(), 0, "nobody speaks")
	var friend := Node2D.new()
	session.add_child(friend)
	friend.global_position = session.body(1).global_position + Vector2(60.0, 0.0)
	session.show_bubble(friend, "El piso baila y yo ni oigo la música.")
	await wait_process_frames(2)
	assert_false(hud.local_bubble_rect().has_area(), "the player says nothing")
	var said: Array[Rect2] = hud.bubble_rects()
	assert_eq(said.size(), 1)
	assert_true(hud.arrow_avoid_rects().has(said[0]))
	assert_true(hud.pointer_avoid_rects().has(said[0]))
	var middle: Vector2 = said[0].get_center()
	assert_true(hud.aparecidos.is_said_over(middle), "the dots over a head behind the words are not drawn")
	assert_false(hud.aparecidos.is_said_over(Vector2(middle.x, said[0].end.y + 20.0)))


func test_solo_nothing_is_found_on_an_island_that_is_gone() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var routes := shell.session.get_node(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	SOLO._turn(shell, SOLO.WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing())
	routes.discover_check()
	assert_false(routes.is_discovered(&"tarp_sail"), "no sail in a hurricane: it waits for the weather to turn")
	var found: Array[StringName] = []
	routes.route_discovered.connect(found.append)
	shell.travel.travel(shell.travel.next_id())
	assert_false(is_instance_valid(routes) and routes.is_inside_tree(), "the storm key is gone")
	assert_eq(found, [] as Array[StringName], "and nothing was found on it as it went")

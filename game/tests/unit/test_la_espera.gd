extends GutTest
## la-espera (survival-meters "Waiting for the dark"), with exactly 1 player, offline: with the raft
## built and a boat that would see it launch, a lone player in shade lies down by day and time runs
## faster until the dark, the launch clearing, a threat, a hit, thirst or their own press. The keeper is
## stepped by hand and the rate goes to a recorder. The last tests run on the real first island, where
## the raft and the patrol boat are the game's own.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note
const STEP_S: float = 0.1
const SHADE: Vector2i = Vector2i(2, 2)
const SUN: Vector2i = Vector2i(8, 2)
const MORNING_S: float = 100.0

var tuning: RestTuning = RestTuning.standard()
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var rates: Array[float] = []
var waits: bool = true
var threat: bool = false
var storm: bool = false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	rates.clear()
	waits = true
	threat = false
	storm = false


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


func _bare() -> void:
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(SHADE, Vector2i.ONE))
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.threat_source = func() -> bool: return threat
	keeper.storm_source = func() -> bool: return storm
	keeper.wait_source = func() -> bool: return waits
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session)
	_clock(P.DAY, MORNING_S)
	_stand_on(SHADE)


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s


func _stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))


func _expect_up(note: int) -> void:
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, note)
	assert_eq(rates.back(), 1.0, "and time runs as it did")


func test_solo_the_day_goes_by_until_the_dark() -> void:
	await _bare()
	assert_eq(keeper.hint_text(), "[R] Esperar la noche")
	var energy: float = body.meters.energy
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT)
	assert_eq(rates, [tuning.sleep_rate] as Array[float], "one player is the whole party")
	assert_eq(keeper.count_text(), "", "and has no count")
	assert_lte(body.meters.energy, energy, "waiting gives nothing")
	_clock(P.DUSK, DayClock.DUSK_START_S)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT, "dusk is not dark yet: the boat still sees")
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	_expect_up(N.WOKE_NIGHT)


func test_only_while_the_raft_waits_for_the_dark() -> void:
	await _bare()
	waits = false
	assert_eq(keeper.rest_for(1), N.NOT_TIME, "nothing to wait for")
	assert_eq(keeper.hint_text(), "")
	waits = true
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	waits = false
	_expect_up(N.WOKE_CLEAR)


func test_it_needs_shade_and_water_in_the_body() -> void:
	await _bare()
	_stand_on(SUN)
	assert_eq(keeper.rest_for(1), N.WAIT_SUN)
	_stand_on(SHADE)
	body.meters.thirst = tuning.wait_thirst_min
	assert_eq(keeper.rest_for(1), N.THIRST)
	body.meters.thirst = tuning.wait_thirst_min + 1.0
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	body.meters.thirst = tuning.wait_thirst_min
	_expect_up(N.THIRST)
	assert_gt(body.meters.thirst, 0.0, "up before the thirst hurts")


func test_a_threat_a_storm_a_hit_and_a_press_end_it() -> void:
	await _bare()
	keeper.rest_for(1)
	keeper.step(STEP_S)
	threat = true
	_expect_up(N.WOKE_THREAT)
	assert_eq(keeper.rest_for(1), N.THREAT)
	threat = false
	keeper.rest_for(1)
	keeper.step(STEP_S)
	storm = true
	_expect_up(N.WAIT_WARNED)
	assert_eq(keeper.rest_for(1), N.WAIT_WARNED)
	storm = false
	keeper.rest_for(1)
	keeper.step(STEP_S)
	body.meters.harm(5.0, DeathCause.OTHER)
	_expect_up(N.WOKE_HIT)
	keeper.rest_for(1)
	keeper.step(STEP_S)
	keeper.ask_wake()
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(rates.back(), 1.0)


func test_the_siesta_rolls_into_the_wait() -> void:
	await _bare()
	_clock(P.DAY, tuning.siesta_start_s)
	keeper.rest_for(1)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.SIESTA, "the siesta's hours pay energy: it comes first")
	_clock(P.DAY, tuning.siesta_end_s)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT, "three o'clock, and the raft still waits: no need to get up")
	assert_eq(rates, [tuning.sleep_rate] as Array[float])


func test_eyes_closed_over_the_wait() -> void:
	await _bare()
	keeper.rest_for(1)
	keeper._process(0.016)
	assert_eq(keeper.overlay.title_shown(), "Esperando la noche a la sombra…")
	assert_eq(keeper.overlay.clock_shown(), RestKeeper.clock_text(MORNING_S), "the hour is seen going by")


# --- the real island -------------------------------------------------------------------------------

func test_solo_on_the_first_island_the_games_own_raft_and_boat() -> void:
	var settings_path: String = UserTmp.path("test_la_espera_settings.cfg")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	WeatherManager.stop()
	session = shell.session
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	keeper = session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.set_physics_process(false)
	_clock(P.DAY, MORNING_S)
	assert_false(Objective.raft_waits(session), "no raft: nothing waits")
	# la-otra-salida: with no raft and a launch ready to leave on, the same wait.
	assert_false(Objective.leaving_waits(session))
	var way := RouteSighting.new()
	way.route = GameState.content.get_entry(&"routes", &"wreck_repair") as RouteData
	way.freed = true
	way.fed = way.route.care_units()
	way.position = Objective.launch_point(session)
	add_child_autofree(way)
	var routes := session.get_node(Objective.ROUTES_NAME) as IslandRoutes
	routes.sightings[&"wreck_repair"] = way
	assert_true(way.ready_to_ride() and Objective.leaving_waits(session), "the boat sees that one leave too")
	_stand_on(shell.travel.island.built.shelter_cells[0])
	assert_eq(keeper.kind_for(body), S.WAIT)
	assert_eq(keeper.rest_for(1), N.NONE, "so one can lie down till dark")
	keeper.wake_for(1, N.NONE)
	routes.sightings.erase(&"wreck_repair")
	var site := session.get_node(Objective.RAFT_SITE_NAME) as BuildSite
	site.built = true
	assert_eq(Objective.raft_waits(session), Objective.launch_waits(session), "the goal row's own rule")
	assert_true(Objective.raft_waits(session), "a boat on watch sees the launch by day")
	_stand_on(shell.travel.island.built.shelter_cells[0])
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT)
	# Beside the raft in the sun, the hint says where to wait.
	keeper.wake_for(1, N.NONE)
	body.global_position = Objective.launch_point(session)
	if not body.terrain.is_shaded(body.cell()) and not TerrainQuery.is_water(body.terrain.terrain_at(body.cell())):
		assert_eq(keeper.hint_text(), "Pa' esperar la noche, [R] bajo techo")
	else:
		assert_true(TerrainQuery.is_water(body.terrain.terrain_at(body.cell())), "the raft lies in the water")
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## te-esperan: with exactly 1 player there is nobody to wait for: the hint, the count and the rows are
## the ones they were.
func test_alone_nobody_is_waited_for() -> void:
	await _bare()
	assert_eq(keeper.hint_text(), "[R] Esperar la noche")
	keeper.ask_rest()
	keeper.step(STEP_S)
	assert_eq(keeper.local_state(), S.WAIT)
	assert_eq(keeper.waiting_text(), "")
	assert_false(keeper.party_waits(true))
	# Every line a player on their feet may read names its button, whatever is missing (a hurricane too).
	for note: int in RestKeeper.PARTY_KEYS:
		var line: String = HudText.load_default().line(RestKeeper.PARTY_KEYS[note]) % [2, 3, "R"]
		assert_string_starts_with(line, "2 de 3 descansan. [R] ")
	assert_true(RestKeeper.PARTY_KEYS.has(N.WAIT_STORM), "out in the hurricane they are sent under a roof")

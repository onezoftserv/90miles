extends GutTest
## aguantar-el-ciclon (survival-meters "Waiting out the hurricane") with exactly 1 player, offline: four
## minutes under a roof with nothing to do go by at the night's pace. The lone player lies down under a
## roof or in a pit while the hurricane blows, by day or by night, gets nothing for it, and gets up when
## it passes, when the sea takes the shelter, at thirst, a hit or their own press; never out in the wind,
## never while it is only warned. The keeper is stepped by hand; the last test is the real storm cay.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note
const STEP_S: float = 0.1
const ROOF: Vector2i = Vector2i(2, 2)
const PIT: Vector2i = Vector2i(5, 2)
const OPEN: Vector2i = Vector2i(8, 2)
## Seconds since dawn: before the siesta, in it, and the night.
const MORNING_S: float = 100.0
const SIESTA_S: float = 200.0
const RUN_SEED: int = 1
const LAND_S: float = 20.0

var tuning: RestTuning = RestTuning.standard()
var session: CoopSession
var ground: GridTerrain
var keeper: RestKeeper
var body: PlayerBody
var rates: Array[float] = []
var warned: bool = false
var blowing: bool = true
var settings_path: String = UserTmp.path("test_aguantar_el_ciclon_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	rates.clear()
	warned = false
	blowing = true


func after_each() -> void:
	Engine.time_scale = 1.0
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _bare() -> void:
	ground = GridTerrain.new()
	ground.set_shaded(Rect2i(ROOF, Vector2i.ONE))
	ground.structure_shade[PIT] = true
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
	keeper.threat_source = func() -> bool: return false
	keeper.storm_source = func() -> bool: return warned or blowing
	keeper.blowing_source = func() -> bool: return blowing
	keeper.wait_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [ROOF] as Array[Vector2i])
	_clock(P.DAY, MORNING_S)
	_stand_on(ROOF)


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s


func _stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))


func test_solo_the_storm_goes_by_and_they_get_up_when_it_passes() -> void:
	await _bare()
	assert_eq(keeper.hint_text(), "[R] Echarte a aguantar")
	var energy: float = body.meters.energy
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT)
	assert_eq(rates, [tuning.sleep_rate] as Array[float], "one player is the whole party")
	assert_lte(body.meters.energy, energy, "it gives nothing")
	await wait_process_frames(2)
	assert_eq(keeper.overlay.title_shown(), "Aguantando el ciclón…")
	blowing = false
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "up as it passes")
	assert_eq(keeper.last_note, N.NONE, "their own voice says that it passed")
	assert_eq(rates.back(), 1.0, "and time runs as it did")


func test_a_pit_will_do_and_the_open_will_not() -> void:
	await _bare()
	_stand_on(OPEN)
	assert_eq(keeper.rest_for(1), N.WAIT_STORM)
	assert_eq(keeper.note_text(N.WAIT_STORM), "Aquí afuera el viento te lleva: busca un techo o un hueco.")
	_stand_on(PIT)
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT)
	# The sea reaches the pit.
	ground.cells[PIT] = DataEnums.Terrain.SHALLOWS
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "nobody sleeps through that")
	assert_eq(keeper.last_note, N.WAIT_STORM)
	assert_eq(keeper.rest_for(1), N.WAIT_STORM, "and whoever asks again there is told the same")


# aunque-entre-el-mar: the surge comes in under a roof that still shelters: they are wet, not out in the wind.
func test_the_sea_under_a_roof_wakes_them_and_sends_nobody_out() -> void:
	await _bare()
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT)
	ground.cells[ROOF] = DataEnums.Terrain.SHALLOWS
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WET)


# aunque-entre-el-mar: shade with no roof (the beached car) at any hour, and somebody asleep there as it comes in.
func test_nobody_lies_in_the_wind_in_the_shade_of_a_car() -> void:
	await _bare()
	ground.open_shade[ROOF] = true
	for hour: Array in [[P.DAY, MORNING_S], [P.DAY, SIESTA_S], [P.NIGHT, DayClock.NIGHT_START_S]]:
		_clock(hour[0], hour[1])
		assert_eq(keeper.rest_for(1), N.WAIT_STORM, "%s" % [hour])
		assert_eq(keeper.hint_text(), "", "%s: and nothing offers it" % [hour])
	blowing = false
	assert_eq(keeper.rest_for(1), N.NONE, "a night with no storm")
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.SLEEP)
	blowing = true
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "the wind gets them up")
	assert_eq(keeper.last_note, N.WAIT_STORM, "and says so")


func test_not_while_it_is_only_warned() -> void:
	await _bare()
	blowing = false
	warned = true
	assert_eq(keeper.hint_text(), "", "there is a raft to tie down")
	assert_eq(keeper.rest_for(1), N.NOT_TIME)


func test_the_siesta_and_the_night_come_first() -> void:
	await _bare()
	_clock(P.DAY, SIESTA_S)
	assert_eq(keeper.kind_for(body), S.SIESTA)
	assert_eq(keeper.rest_for(1), N.NONE)
	keeper.step(STEP_S)
	_clock(P.DAY, tuning.siesta_end_s + 1.0)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.WAIT, "three o'clock with the storm on top: they stay down")
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.SLEEP, "the night under a roof is slept")
	blowing = false
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.SLEEP, "and the storm's end does not cost it")
	keeper.wake_for(1, N.NONE)
	blowing = true
	_stand_on(PIT)
	assert_eq(keeper.kind_for(body), S.WAIT, "a pit has no fire to sleep by: they wait it out")
	assert_eq(keeper.rest_for(1), N.NONE)


func test_a_siesta_under_the_storm_ends_with_it() -> void:
	await _bare()
	_clock(P.DAY, SIESTA_S)
	keeper.rest_for(1)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.SIESTA)
	blowing = false
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "the good wind is for leaving")


func test_thirst_a_hit_and_a_press_end_it() -> void:
	await _bare()
	keeper.rest_for(1)
	keeper.step(STEP_S)
	body.meters.thirst = tuning.wait_thirst_min
	keeper.step(STEP_S)
	assert_eq(keeper.last_note, N.THIRST)
	assert_eq(keeper.rest_for(1), N.THIRST)
	body.meters.thirst = 80.0
	keeper.rest_for(1)
	keeper.step(STEP_S)
	body.meters.health -= 5.0
	keeper.step(STEP_S)
	assert_eq(keeper.last_note, N.WOKE_HIT)
	keeper.rest_for(1)
	keeper.step(STEP_S)
	keeper.ask_wake()
	assert_eq(keeper.state_of(1), S.AWAKE)


func test_the_real_storm_waited_out_under_the_familys_roof() -> void:
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(&"storm_family", &"")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	assert_true(CICLON_SOLO.on_the_key(shell), "the lone player lands on the storm cay")
	if not CICLON_SOLO.on_the_key(shell):
		return
	WeatherManager.stop()
	var rest := shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	rest.set_physics_process(false)
	rest.rate_sink = func(rate: float) -> void: rates.append(rate)
	var lone := shell.session.body(1)
	lone.player_input.enabled = false
	lone.set_physics_process(false)
	lone.auto_advance = false
	var terrain := shell.session.terrain
	var roof: Vector2i = CICLON_SOLO._find(shell, func(cell: Vector2i) -> bool: return terrain.is_roofed(cell) and not TerrainQuery.is_water(terrain.terrain_at(cell)))
	lone.global_position = shell.session.to_global(IslandLayout.cell_center(roof))
	assert_ne(rest.rest_for(1), N.NONE, "warned: there is still work to do")
	CICLON_SOLO._turn(shell, 151.0)
	assert_eq(rest.rest_for(1), N.NONE, "it blows: they lie down")
	var health: float = lone.meters.health
	for i: int in 230:
		CICLON_SOLO._turn(shell, 1.0)
		rest.step(1.0)
	assert_eq(rates, [tuning.sleep_rate] as Array[float], "the whole storm at the faster pace")
	assert_eq(lone.meters.health, health, "and the roof holds")
	CICLON_SOLO._turn(shell, 12.0)
	rest.step(1.0)
	assert_eq(rest.state_of(1), S.AWAKE)
	assert_eq(rates.back(), 1.0)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# la-cama-de-verdad: the hurricane's bar lies on the strip all the while, so the hint steps under it.
func test_solo_the_hint_shows_under_the_hurricane_s_own_bar() -> void:
	await _bare()
	await wait_process_frames(2)
	keeper.overlay._under_page = true
	keeper.overlay.hint("")
	keeper._hint_left_s = 0.0
	keeper._draw_local(0.1)
	assert_true(keeper.overlay._line_wanted(), "[R] Echarte a aguantar")
	blowing = false
	keeper.overlay.hint("[R] Echar una siesta")
	assert_false(keeper.overlay._line_wanted(), "any other hint waits for the window to leave")

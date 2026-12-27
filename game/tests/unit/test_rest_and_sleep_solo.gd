extends GutTest
## rest-and-sleep with exactly 1 player, offline (no hosting, no port, no second peer): a lone
## player takes a siesta in shade at midday (energy back, extra thirst, eyes closed), is got up by
## a press, a hit, the hour or an empty thirst, and is refused in the sun, in water and at the wrong
## hour; at night they sleep by a lit fire or under a roof, the host's time runs faster while they
## do (they are the whole party), a raid's warning or a dead fire wakes them, and dawn gets them up
## with the energy that came back second by second (test_el_sueno_cunde.gd). The keeper is stepped by hand in 0.1 s steps, and the rate goes to a recorder, never the engine,
## except in the one test that checks the engine's switch.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note
const STEP_S: float = 0.1
const SHADE: Vector2i = Vector2i(2, 2)
const SUN: Vector2i = Vector2i(8, 2)
const WATER: Vector2i = Vector2i(12, 2)
const ROOF: Vector2i = Vector2i(2, 8)
const NOON_S: float = 200.0

var tuning: RestTuning = RestTuning.standard()
var survival: SurvivalTuning = load("res://resources/survival_tuning.tres") as SurvivalTuning
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var fade: ScreenFade
var rates: Array[float] = []
var threat: bool = false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	rates.clear()
	threat = false
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(SHADE, Vector2i.ONE))
	ground.set_cell(WATER, DataEnums.Terrain.SHALLOWS)
	var holder := Node.new()
	add_child_autofree(holder)
	fade = FADE_SCENE.instantiate() as ScreenFade
	holder.add_child(fade)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	# The body's own first physics frame says so, and on a fast machine none has passed yet.
	body.meters.solo = true
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
	keeper.threat_source = func() -> bool: return threat
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [ROOF])
	_clock(P.DAY, NOON_S)
	_stand_on(SHADE)


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s
	session.climate.midday = time_s >= DayClock.MIDDAY_START_S and time_s < DayClock.MIDDAY_END_S


func _stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))


func _fire_at(cell: Vector2i) -> Node2D:
	var fire := Node2D.new()
	session.add_child(fire)
	fire.global_position = session.to_global(IslandLayout.cell_center(cell))
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	return fire


# The keeper and the meters for `seconds`, the body lying or standing still in what the clock says.
func _run(seconds: float, with_meters: bool = true) -> void:
	for i: int in roundi(seconds / STEP_S):
		if with_meters:
			body.meters.tick(STEP_S, body._meter_context())
		keeper.step(STEP_S)


func _night_by_a_fire() -> Node2D:
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	_stand_on(SUN)
	keeper.step(STEP_S)
	return _fire_at(SUN + Vector2i(3, 0))


# --- the numbers and the words (data) ---------------------------------------------------------------

func test_the_numbers_are_data() -> void:
	assert_eq(tuning.siesta_start_s, 180.0, "12:00")
	assert_eq(tuning.siesta_end_s, 270.0, "15:00")
	assert_true(tuning.is_siesta_time(180.0) and tuning.is_siesta_time(269.9))
	assert_false(tuning.is_siesta_time(179.9) or tuning.is_siesta_time(270.0))
	assert_eq(tuning.siesta_energy_per_s, 0.4)
	assert_eq(tuning.siesta_thirst_per_s, 0.1)
	assert_eq(tuning.sleep_fire_radius_tiles, 5.0)
	assert_eq(tuning.sleep_energy_per_s, 0.7, "21 an hour: five hours fill an empty bar")
	assert_eq(tuning.sleep_rate, 20.0)
	assert_eq(tuning.table_rate, 6.0)
	assert_eq(tuning.longest_step_s, 0.1)
	assert_eq(tuning.full_night_s, 150.0, "half the night")
	assert_lte(tuning.sleep_rate / tuning.longest_step_s / 60.0, 8.0, "no more physics steps a frame than the engine takes")
	assert_lt(tuning.close_eyes_s + 1.0, fade.tuning.safety_s, "asked again long before the fade's safety time")


func test_every_line_is_in_the_hud_text_in_both_languages() -> void:
	var text := HudText.load_default()
	var keys: Array[StringName] = RestKeeper.LINE_KEYS + RestKeeper.PARTY_LINE_KEYS
	for note: int in RestKeeper.NOTE_KEYS:
		keys.append(RestKeeper.NOTE_KEYS[note])
	assert_eq(RestKeeper.NOTE_KEYS.size(), RestKeeper.Note.size() - 1, "a line for every note but NONE")
	for key: StringName in keys:
		var pair: PackedStringArray = text.lines.get(key, PackedStringArray())
		assert_eq(pair.size(), 2, String(key))
		if pair.size() == 2:
			assert_false(pair[0].is_empty() or pair[1].is_empty(), String(key))
	assert_eq(text.line(&"rest_count") % [2, 3], "2 de 3 durmiendo")
	assert_true(InputMap.has_action(RestKeeper.ACTION), "the rest button is in the input map")


# --- la siesta ---------------------------------------------------------------------------------------

func test_a_siesta_in_shade_gives_energy_back_and_costs_extra_thirst() -> void:
	body.meters.energy = 20.0
	body.meters.thirst = 80.0
	assert_eq(keeper.rest_for(1), N.NONE)
	assert_eq(keeper.state_of(1), S.SIESTA)
	assert_eq(body.rest_state, S.SIESTA, "the body lies still")
	_run(30.0)
	assert_almost_eq(body.meters.energy, 20.0 + 30.0 * tuning.siesta_energy_per_s, 0.01)
	assert_almost_eq(body.meters.thirst, 80.0 - 30.0 * (survival.thirst_per_s * survival.thirst_lone_factor + tuning.siesta_thirst_per_s), 0.01, "the shade's drain and the siesta's on top")
	assert_eq(rates, [tuning.sleep_rate] as Array[float], "la-espera: the whole party rests, so time runs faster")
	assert_eq(keeper.state_of(1), S.SIESTA)


func test_a_resting_body_does_not_walk() -> void:
	keeper.rest_for(1)
	var before: Vector2 = body.global_position
	body.intent = MoveIntent.create(Vector2.RIGHT)
	body.advance(STEP_S)
	assert_eq(body.global_position, before, "lying still")
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "and the push got them up at once")
	assert_eq(body.rest_state, S.AWAKE)
	body.advance(STEP_S)
	assert_gt(body.global_position.x, before.x, "on their feet again")


func test_a_siesta_is_refused_in_the_sun_in_water_and_at_the_wrong_hour() -> void:
	_stand_on(SUN)
	assert_eq(keeper.rest_for(1), N.NO_SHADE)
	_stand_on(WATER)
	assert_eq(keeper.rest_for(1), N.WET)
	_stand_on(SHADE)
	_clock(P.DAY, tuning.siesta_start_s - 1.0)
	assert_eq(keeper.rest_for(1), N.NOT_TIME)
	_clock(P.DUSK, DayClock.DUSK_START_S)
	assert_eq(keeper.rest_for(1), N.NOT_TIME)
	_clock(P.DAY, NOON_S)
	body.meters.thirst = 0.0
	assert_eq(keeper.rest_for(1), N.THIRST)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(body.rest_state, S.AWAKE)


func test_a_refusal_is_told_to_the_player() -> void:
	_stand_on(SUN)
	keeper.ask_rest()
	assert_eq(keeper.last_note, N.NO_SHADE)
	assert_eq(keeper.overlay.line_shown(), "Al sol no hay siesta: busca un techo.")
	assert_eq(keeper.state_of(1), S.AWAKE)


func test_the_hint_shows_only_where_a_rest_is_possible() -> void:
	assert_eq(keeper.hint_text(), "[R] Echar una siesta")
	_stand_on(SUN)
	assert_eq(keeper.hint_text(), "")
	var fire := _night_by_a_fire()
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir")
	fire.remove_from_group(PlayerBody.FIRE_GROUP)
	assert_eq(keeper.hint_text(), "")


func test_a_hit_wakes_the_siesta_and_a_slow_drain_does_not() -> void:
	keeper.rest_for(1)
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	_run(5.0)
	assert_eq(keeper.state_of(1), S.SIESTA, "bleeding is no hit")
	body.meters.harm(5.0, DeathCause.OTHER)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WOKE_HIT)


func test_the_siesta_ends_at_three_and_when_thirst_runs_out() -> void:
	keeper.rest_for(1)
	_clock(P.DAY, tuning.siesta_end_s)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WOKE_SIESTA)
	_clock(P.DAY, NOON_S)
	body.meters.thirst = 1.0
	keeper.rest_for(1)
	for i: int in 100:
		if keeper.state_of(1) == S.AWAKE:
			break
		_run(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "an empty thirst gets them up before it costs health asleep")
	assert_eq(keeper.last_note, N.THIRST)
	assert_gt(body.meters.health, 99.0)


# una-vuelta-mas: the mark showed under the plate of what the sleeper was saying, cut in two.
func test_the_mark_gives_way_to_what_the_sleeper_says() -> void:
	body.meters.energy = 40.0
	keeper.rest_for(1)
	keeper._process(0.016)
	var mark := body.get_node(NodePath(RestKeeper.MARK_NAME)) as Label
	assert_true(mark.visible)
	var bubble: SpeechBubble = session.show_bubble(body, "Tengo un sueño...")
	keeper._process(0.016)
	assert_false(mark.visible, "one thing over their head at a time")
	body.remove_child(bubble)
	bubble.free()
	keeper._process(0.016)
	assert_true(mark.visible)


func test_the_tile_gives_way_to_what_the_player_says_at_the_table() -> void:
	body.rest_state = RestKeeper.State.DOMINO
	keeper._mark(body, true)
	var mark := body.get_node(NodePath(RestKeeper.MARK_NAME)) as Label
	assert_true((mark.get_node(NodePath(RestKeeper.TILE_NAME)) as Sprite2D).visible)
	var bubble: SpeechBubble = session.show_bubble(body, "¡Me pegué!")
	keeper._clear_mark(body)
	assert_false(mark.visible, "the tile goes with the mark it hangs from")
	body.remove_child(bubble)
	bubble.free()
	keeper._clear_mark(body)
	assert_true(mark.visible)


func test_eyes_closed_and_open_on_this_peer() -> void:
	body.meters.energy = 40.0
	keeper.rest_for(1)
	keeper._process(0.016)
	# las-letras-en-su-sitio: a frame for the prompt and the hint to go from the picture that darkens.
	assert_false(fade.is_busy())
	keeper._process(0.016)
	assert_true(fade.is_busy(), "the eyes close")
	assert_eq(fade.colour, tuning.siesta_color)
	for i: int in 10:
		fade.advance(0.1)
	assert_true(fade.is_opaque(), "blind: the picture and the HUD's prompts are covered")
	assert_eq(keeper.overlay.title_shown(), "Echando una siesta…")
	assert_eq(keeper.overlay.count_shown(), "", "one player: no count")
	assert_eq(keeper.overlay.line_shown(), "", "and no hint while resting")
	# Longer than the fade's safety time: a sleeper's eyes stay closed.
	for i: int in 80:
		keeper._process(0.1)
		fade.advance(0.1)
	assert_true(fade.is_opaque(), "still closed after %0.1f s" % fade.tuning.safety_s)
	assert_true(body.get_node_or_null(NodePath(RestKeeper.MARK_NAME)) != null, "the mark over the body")
	keeper.ask_wake()
	keeper._process(0.016)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_false(keeper.overlay.resting_shown())
	for i: int in 5:
		fade.advance(0.1)
	assert_false(fade.is_busy(), "the eyes open")
	assert_null(body.get_node_or_null(NodePath(RestKeeper.MARK_NAME)))


func test_any_press_gets_them_up_and_the_rest_button_lies_them_down() -> void:
	var press := InputEventAction.new()
	press.action = RestKeeper.ACTION
	press.pressed = true
	keeper._input(press)
	assert_eq(keeper.state_of(1), S.SIESTA, "the rest button")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	keeper._input(key)
	assert_eq(keeper.state_of(1), S.AWAKE, "any key")
	assert_eq(keeper.last_note, N.NONE, "their own press needs no line")


# --- the night ---------------------------------------------------------------------------------------

func test_no_sleep_without_a_fire_or_a_roof() -> void:
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	_stand_on(SUN)
	assert_eq(keeper.rest_for(1), N.NO_FIRE)
	_fire_at(SUN + Vector2i(6, 0))
	assert_eq(keeper.rest_for(1), N.NO_FIRE, "6 tiles is too far")
	_stand_on(ROOF)
	assert_eq(keeper.rest_for(1), N.NONE, "a roof needs no fire")
	assert_eq(keeper.state_of(1), S.SLEEP)


func test_solo_sleep_by_a_fire_runs_the_night_faster() -> void:
	_night_by_a_fire()
	assert_eq(keeper.rest_for(1), N.NONE)
	assert_eq(keeper.state_of(1), S.SLEEP)
	keeper.step(STEP_S)
	assert_true(keeper.all_asleep(), "one player is the whole party")
	assert_eq(rates, [tuning.sleep_rate] as Array[float])
	assert_eq(keeper.asleep, 1)
	assert_eq(keeper.needed, 1)
	keeper._process(0.016)
	keeper._process(0.016)
	assert_eq(fade.colour, tuning.sleep_color, "night blue behind the eyelids")
	assert_eq(keeper.overlay.title_shown(), "Durmiendo…")
	keeper.ask_wake()
	keeper.step(STEP_S)
	assert_eq(rates, [tuning.sleep_rate, 1.0] as Array[float], "up: time runs as it did")


func test_a_raid_warning_wakes_the_sleeper_and_nobody_lies_down_under_one() -> void:
	_night_by_a_fire()
	keeper.rest_for(1)
	_run(20.0)
	assert_eq(keeper.state_of(1), S.SLEEP)
	threat = true
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WOKE_THREAT)
	assert_eq(rates.back(), 1.0, "and the raid is met at the ordinary pace")
	assert_eq(keeper.rest_for(1), N.THREAT)
	threat = false
	assert_eq(keeper.rest_for(1), N.NONE, "once it is over they may sleep again")
	assert_almost_eq(keeper.slept_s(1), 20.0, 0.11, "the night's sleep so far is kept")


func test_the_fire_going_out_wakes_the_sleeper() -> void:
	var fire := _night_by_a_fire()
	keeper.rest_for(1)
	_run(5.0)
	fire.remove_from_group(PlayerBody.FIRE_GROUP)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WOKE_FIRE)


func test_dawn_after_a_whole_nights_sleep_pays_nothing_on_top() -> void:
	_night_by_a_fire()
	body.meters.energy = 10.0
	keeper.rest_for(1)
	_run(100.0, false)
	assert_almost_eq(body.meters.energy, 10.0 + 100.0 * tuning.sleep_energy_per_s, 0.01, "it came with every second")
	_run(tuning.full_night_s - 100.0, false)
	body.meters.energy = 40.0
	_clock(P.DAWN, 0.0)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.WOKE_RESTED)
	assert_eq(body.meters.energy, 40.0, "dawn only gets them up")
	assert_eq(rates.back(), 1.0)
	assert_eq(keeper.slept_s(1), 0.0)


func test_dawn_after_a_short_sleep_leaves_what_it_gave() -> void:
	_night_by_a_fire()
	body.meters.energy = 10.0
	keeper.rest_for(1)
	_run(tuning.full_night_s - 10.0, false)
	_clock(P.DAWN, 0.0)
	keeper.step(STEP_S)
	assert_eq(keeper.last_note, N.WOKE_DAWN)
	assert_almost_eq(body.meters.energy, minf(10.0 + (tuning.full_night_s - 10.0) * tuning.sleep_energy_per_s, 100.0), 0.01)


func test_a_downed_or_dead_player_does_not_rest() -> void:
	keeper.rest_for(1)
	body.meters.harm(200.0, DeathCause.OTHER)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE, "a last stand is no siesta")
	assert_eq(keeper.rest_for(1), N.NOT_TIME)
	assert_eq(keeper.hint_text(), "")


func test_the_keeper_leaving_wakes_everyone_and_restores_the_pace() -> void:
	_night_by_a_fire()
	keeper.rest_for(1)
	keeper.step(STEP_S)
	keeper._process(0.016)
	session.remove_child(keeper)
	assert_eq(rates.back(), 1.0)
	assert_eq(body.rest_state, S.AWAKE)
	assert_null(body.get_node_or_null(NodePath(RestKeeper.MARK_NAME)))
	keeper.free()


# --- the same clock ---------------------------------------------------------------------------------

func test_the_default_switch_is_the_engines_time_scale_so_the_one_clock_runs_faster() -> void:
	keeper.rate_sink = RestKeeper._set_engine_rate
	_night_by_a_fire()
	keeper.rest_for(1)
	keeper.step(STEP_S)
	assert_eq(Engine.time_scale, tuning.sleep_rate)
	# The game's one sky, run by WeatherManager's own frame time: nothing is set, it only runs.
	WeatherManager.start(DayClock.NIGHT_START_S)
	var clock: DayClock = WeatherManager.sky.clock
	var began_ms: int = Time.get_ticks_msec()
	await wait_process_frames(30)
	var real_s: float = (Time.get_ticks_msec() - began_ms) / 1000.0
	var ran_s: float = clock.time_of_day_s - DayClock.NIGHT_START_S
	assert_gt(ran_s, real_s * 3.0, "the clock ran several times faster than the wall (%0.3f s in %0.3f s)" % [ran_s, real_s])
	keeper.ask_wake()
	keeper.step(STEP_S)
	assert_eq(Engine.time_scale, 1.0)


# --- el-sueno-claro: what the closed eyes read --------------------------------------------------------

func test_the_lines_are_drawn_over_the_closed_eyes_and_under_the_menus() -> void:
	var pause := (load("res://scenes/ui/pause_menu.tscn") as PackedScene).instantiate() as CanvasLayer
	var lost := (load("res://scenes/ui/host_lost_screen.tscn") as PackedScene).instantiate() as CanvasLayer
	assert_gt(keeper.overlay.layer, fade.layer, "a layer of its own above the fade: never a black screen")
	assert_lt(keeper.overlay.layer, pause.layer, "the run menu still opens over a sleeper")
	assert_lt(pause.layer, lost.layer, "and the host-lost screen over everything")
	pause.free()
	lost.free()


func test_solo_sleep_shows_the_hour_going_by_and_the_z() -> void:
	_night_by_a_fire()
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	keeper.rest_for(1)
	keeper._process(0.016)
	assert_eq(keeper.overlay.clock_shown(), RestKeeper.clock_text(DayClock.NIGHT_START_S), "the hour over the title")
	assert_eq(keeper.overlay.zs_shown(), RestOverlay.Z_COUNT, "the z rise")
	_clock(P.NIGHT, DayClock.NIGHT_START_S + DayClock.HOUR_S)
	keeper._process(0.016)
	assert_eq(keeper.overlay.clock_shown(), RestKeeper.clock_text(DayClock.NIGHT_START_S + DayClock.HOUR_S), "an hour later, the hour moved")
	keeper.ask_wake()
	keeper._process(0.016)
	assert_eq(keeper.overlay.clock_shown(), "", "eyes open: no hour")
	assert_eq(keeper.overlay.zs_shown(), 0, "and no z")


func test_the_z_rise_and_fade() -> void:
	keeper.rest_for(1)
	keeper._process(0.016)
	var overlay := keeper.overlay
	var first: Array[Vector2] = []
	for z: Node in overlay.get_children():
		if z is Label and (z as Label).text == "z":
			first.append((z as Label).position)
	assert_eq(first.size(), RestOverlay.Z_COUNT)
	overlay._process(0.5)
	var moved: int = 0
	var i: int = 0
	for z: Node in overlay.get_children():
		if z is Label and (z as Label).text == "z":
			var label := z as Label
			assert_eq(label.position, label.position.floor(), "whole pixels")
			if label.position.y < first[i].y:
				moved += 1
			i += 1
	assert_gt(moved, 0, "they rise")

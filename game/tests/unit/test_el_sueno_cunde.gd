extends GutTest
## el-sueno-cunde with exactly 1 player, offline: whoever lies down gets energy back second by second, asleep
## at night, in a siesta, waiting for the dark or in the family's bed; getting up keeps it; the closed eyes
## show the bar; a night's sleep runs twenty times faster without longer steps of the world; and
## what waits on a person or a line meanwhile still counts real seconds.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const P := DataEnums.DayPhase
const S := RestKeeper.State
const N := RestKeeper.Note
const STEP_S: float = 0.1
const SPOT: Vector2i = Vector2i(8, 2)
const SHADE: Vector2i = Vector2i(2, 2)

var tuning: RestTuning = RestTuning.standard()
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var fade: ScreenFade
var waits: bool = false
var paces: Array[float] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	waits = false
	paces.clear()
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(SHADE, Vector2i.ONE))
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
	_stand_on(SPOT)
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	keeper.storm_source = func() -> bool: return false
	keeper.blowing_source = func() -> bool: return false
	keeper.wait_source = func() -> bool: return waits
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(session)
	_clock(P.NIGHT, DayClock.NIGHT_START_S)
	keeper.step(STEP_S)


func after_each() -> void:
	RestKeeper._set_engine_rate(1.0)
	WeatherManager.stop()
	NetManager.leave()


func _clock(phase: DataEnums.DayPhase, time_s: float) -> void:
	session.climate.phase = phase
	session.climate.time_of_day_s = time_s


func _stand_on(cell: Vector2i) -> void:
	body.global_position = session.to_global(IslandLayout.cell_center(cell))


# A small fire as it is built: lit, burning its recipe's seconds.
func _small_fire() -> Fire:
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position + Vector2(24.0, 0.0)
	fire.burn_s = (GameState.content.get_entry(&"recipes", SleepLines.FIRE_RECIPE) as RecipeData).burn_s
	fire._burn()
	return fire


# The clock, the fire, the meters and the keeper together, for `seconds` or until the player is up.
func _lie(seconds: float, fire: Fire = null) -> void:
	for i: int in roundi(seconds / STEP_S):
		if keeper.state_of(1) == S.AWAKE:
			return
		session.climate.time_of_day_s += STEP_S
		if fire != null:
			fire.advance(STEP_S)
		body.meters.tick(STEP_S, body._meter_context())
		keeper.step(STEP_S)


# --- energy -------------------------------------------------------------------------------------------

## The owner's own night (2026-12-22): worn out, a small fire lit at half past two, asleep until dawn.
func test_solo_worn_out_at_half_past_two_wakes_at_dawn_with_energy() -> void:
	_clock(P.NIGHT, 615.0)
	var fire := _small_fire()
	body.meters.energy = 0.0
	assert_eq(keeper.rest_for(1), N.NONE)
	_lie(DayClock.DAY_S - 615.0 - STEP_S, fire)
	assert_eq(keeper.state_of(1), S.SLEEP)
	_clock(P.DAWN, 0.0)
	keeper.step(STEP_S)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_almost_eq(body.meters.energy, 105.0 * tuning.sleep_energy_per_s, 0.5, "three hours and a half are paid as three hours and a half")
	assert_eq(keeper.last_note, N.WOKE_DAWN)


func test_solo_getting_up_early_keeps_what_was_slept() -> void:
	var fire := _small_fire()
	body.meters.energy = 20.0
	keeper.rest_for(1)
	_lie(30.0, fire)
	assert_almost_eq(body.meters.energy, 20.0 + 30.0 * tuning.sleep_energy_per_s, 0.1, "an hour of sleep, already in the bar")
	keeper.ask_wake()
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_almost_eq(body.meters.energy, 20.0 + 30.0 * tuning.sleep_energy_per_s, 0.1)


func test_solo_one_small_fire_is_enough_from_empty_to_full() -> void:
	var fire := _small_fire()
	body.meters.energy = 0.0
	fire.advance(3.0)
	keeper.rest_for(1)
	_lie(200.0, fire)
	assert_eq(keeper.last_note, N.WOKE_FIRE)
	assert_eq(body.meters.energy, SurvivalMeters.MAX_ENERGY, "lit, three seconds to lie down, and the energy is back")


func test_solo_an_empty_stomach_stops_it_half_way_and_the_screen_says_why() -> void:
	_small_fire()
	body.meters.energy = 45.0
	body.meters.hunger = 0.0
	keeper.rest_for(1)
	_lie(30.0)
	assert_eq(body.meters.energy, body.meters.tuning.starving_energy_cap)
	assert_eq(keeper._sleep_count_text(S.SLEEP, "es"), "El hambre te 'tá comiendo la Salud: levántate y come")


func test_solo_waiting_for_the_dark_rests_the_body_too() -> void:
	waits = true
	_clock(P.DAY, 100.0)
	_stand_on(SHADE)
	body.meters.energy = 10.0
	assert_eq(keeper.rest_for(1), N.NONE)
	assert_eq(keeper.state_of(1), S.WAIT)
	_lie(40.0)
	assert_almost_eq(body.meters.energy, 10.0 + 40.0 * tuning.siesta_energy_per_s, 0.1, "as much as a siesta")


func test_solo_a_while_in_the_familys_bed_counts() -> void:
	var bed := BedData.new()
	bed.day_s = 720.0
	body.meters.energy = 10.0
	assert_eq(keeper.lie_in_bed(1, bed), N.NONE)
	_lie(60.0)
	assert_almost_eq(body.meters.energy, 10.0 + 60.0 * tuning.sleep_energy_per_s, 0.1)


func test_solo_a_wink_before_dawn_is_not_counted_in_hours() -> void:
	_clock(P.NIGHT, DayClock.DAY_S - 20.0)
	var fire := _small_fire()
	keeper.rest_for(1)
	var heard: Array[String] = []
	keeper.woke.connect(func(_peer: int, _why: int) -> void: heard.append(keeper.note_text(N.WOKE_DAWN)))
	_lie(19.0, fire)
	_clock(P.DAWN, 0.0)
	keeper.step(STEP_S)
	assert_eq(heard, ["Amaneció, y casi no pegaste un ojo."] as Array[String])


# --- what the player sees -----------------------------------------------------------------------------

func test_solo_the_closed_eyes_show_the_energy_going_up() -> void:
	var fire := _small_fire()
	body.meters.energy = 20.0
	keeper.rest_for(1)
	keeper._process(0.016)
	assert_eq(keeper.overlay.energy_shown(), 20.0)
	_lie(60.0, fire)
	keeper._process(0.016)
	assert_almost_eq(keeper.overlay.energy_shown(), 62.0, 0.1)
	assert_eq(keeper.overlay.count_shown(), "", "the bar says it")
	_lie(60.0, fire)
	keeper._process(0.016)
	assert_eq(keeper.overlay.energy_shown(), 100.0)
	assert_eq(keeper.overlay.count_shown(), "Pilas cargadas: energía completa")
	keeper.ask_wake()
	keeper._process(0.016)
	assert_eq(keeper.overlay.energy_shown(), -1.0, "eyes open: the HUD's own bar")


func test_solo_the_hint_says_what_lying_down_gives() -> void:
	_small_fire()
	body.meters.energy = 40.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +60)")
	_clock(P.NIGHT, DayClock.DAY_S - 30.0)
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +21)", "an hour of night left")
	body.meters.energy = 100.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir")


func test_solo_the_hint_counts_only_the_fire_there_is() -> void:
	var fire := _small_fire()
	fire.advance(fire.burn_left_s - 30.0)
	body.meters.energy = 0.0
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir (Energía +21)", "half a minute of wood, a whole night ahead")
	assert_eq(keeper.rest_for(1), N.NONE)
	_lie(60.0, fire)
	assert_eq(keeper.state_of(1), S.AWAKE, "the fire went out")
	assert_almost_eq(body.meters.energy, 21.0, 0.5, "as it said")


func test_solo_the_bars_pulse_keeps_the_eyes_own_time() -> void:
	var meter := (load("res://scenes/ui/energy_bar.tscn") as PackedScene).instantiate() as MeterBar
	add_child_autofree(meter)
	meter.set_process(false)
	meter.show_value(5.0)
	assert_true(meter.pulsing)
	RestKeeper._set_engine_rate(tuning.sleep_rate)
	meter._process(tuning.sleep_rate / 60.0)
	assert_almost_eq(meter._pulse_s, 1.0 / 60.0, 0.0001, "one frame, not a third of a second")


func test_a_friends_words_last_what_they_last_while_all_sleep() -> void:
	var bubble := (load("res://scenes/ui/speech_bubble.tscn") as PackedScene).instantiate() as SpeechBubble
	add_child_autofree(bubble)
	bubble.set_process(false)
	bubble._left_s = 4.0
	RestKeeper._set_engine_rate(tuning.sleep_rate)
	bubble._process(tuning.sleep_rate * 1.0)
	assert_almost_eq(bubble._left_s, 3.0, 0.001)


# --- the pace -----------------------------------------------------------------------------------------

func test_the_whole_night_goes_by_in_fifteen_seconds() -> void:
	assert_lte((DayClock.DAY_S - DayClock.NIGHT_START_S) / tuning.sleep_rate, 15.0)


func test_the_faster_night_takes_no_longer_steps_of_the_world() -> void:
	var usual: int = Engine.physics_ticks_per_second
	RestKeeper._set_engine_rate(tuning.sleep_rate)
	assert_eq(Engine.time_scale, tuning.sleep_rate)
	assert_lte(Engine.time_scale / Engine.physics_ticks_per_second, tuning.longest_step_s + 0.0001, "more steps, not longer ones")
	RestKeeper._set_engine_rate(1.0)
	assert_eq(Engine.time_scale, 1.0)
	assert_eq(Engine.physics_ticks_per_second, usual, "and as it was on waking")


func test_the_eyes_close_in_the_players_own_time() -> void:
	RestKeeper._set_engine_rate(tuning.sleep_rate)
	fade.fade_out(tuning.sleep_color, tuning.close_eyes_s)
	fade._process(tuning.sleep_rate * 0.1)
	assert_almost_eq(fade.alpha, 0.1 / tuning.close_eyes_s, 0.01, "a tenth of a second closes a tenth of a second's worth")


func test_a_friends_line_is_not_taken_for_silent_while_all_sleep() -> void:
	session._line.hear(7)
	RestKeeper._set_engine_rate(tuning.sleep_rate)
	session._physics_process(tuning.sleep_rate * LineWatch.BEAT_S)
	assert_false(session._line.is_silent(7), "a quarter of a second between two words is a quarter of a second")


func test_someone_at_the_door_has_their_whole_time_to_come_in() -> void:
	session._awaiting[7] = CoopSession.JOIN_TIMEOUT_S
	RestKeeper._set_engine_rate(tuning.sleep_rate)
	session._physics_process(tuning.sleep_rate * 1.0)
	assert_almost_eq(float(session._awaiting.get(7, 0.0)), CoopSession.JOIN_TIMEOUT_S - 1.0, 0.01)
	session._awaiting.clear()


func test_whoever_dropped_has_their_whole_time_to_come_back() -> void:
	session._dropped[7] = CoopSession.DISCONNECT_DOWNED_S
	RestKeeper._set_engine_rate(tuning.sleep_rate)
	session._physics_process(tuning.sleep_rate * 1.0)
	assert_almost_eq(float(session._dropped.get(7, 0.0)), CoopSession.DISCONNECT_DOWNED_S - 1.0, 0.01)
	session._dropped.clear()


## Whoever rows steers with their own hands: the sleepers' night waits for them, and says so.
func test_a_friend_at_sea_keeps_the_worlds_own_pace() -> void:
	keeper.rate_sink = func(rate: float) -> void: paces.append(rate)
	_small_fire()
	keeper.rest_for(1)
	keeper.step(STEP_S)
	assert_eq(paces, [tuning.sleep_rate] as Array[float])
	session._add_player(2)
	var rower: PlayerBody = session.body(2)
	rower.set_physics_process(false)
	rower.left_island = true
	var crossing := Crossing.new()
	crossing.plan = CrossingPlan.new()
	crossing._peers = [2]
	crossing.set_process(false)
	crossing.set_physics_process(false)
	session.add_child(crossing)
	keeper.step(STEP_S)
	assert_eq(paces, [tuning.sleep_rate, 1.0] as Array[float])
	assert_eq(keeper.waiting_text(), "%s 'tá en la mar: el tiempo va a su paso" % session.player_name(2), "quien-fue: by name")
	crossing.finished = true
	keeper.step(STEP_S)
	assert_eq(paces, [tuning.sleep_rate, 1.0, tuning.sleep_rate] as Array[float], "ashore on the other side")
	assert_eq(keeper.waiting_text(), "")
	crossing.finished = false
	keeper.step(STEP_S)
	rower.meters.dead = true
	keeper.step(STEP_S)
	assert_eq(paces, [tuning.sleep_rate, 1.0, tuning.sleep_rate, 1.0, tuning.sleep_rate] as Array[float], "a raft that drifts on alone holds nobody up")
	assert_eq(keeper.waiting_text(), "")
	session.remove_child(crossing)
	crossing.free()

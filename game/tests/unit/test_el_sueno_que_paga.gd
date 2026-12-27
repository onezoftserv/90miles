extends GutTest
## el-sueno-que-paga with exactly 1 player, offline: a player out in the dark is told once a night how the
## night goes by, the refusal says what a small fire takes, and a sleeper with wood is woken before their
## only fire dies, in time to sleep on. What a sleep gives is test_el_sueno_cunde.gd's.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const S := RestKeeper.State
const N := RestKeeper.Note
const STEP_S: float = 0.1
const SPOT: Vector2i = Vector2i(8, 2)

var tuning: RestTuning = RestTuning.standard()
var session: CoopSession
var keeper: RestKeeper
var body: PlayerBody
var threat: bool = false
var storm: bool = false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	threat = false
	storm = false
	var holder := Node.new()
	add_child_autofree(holder)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.global_position = session.to_global(IslandLayout.cell_center(SPOT))
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return threat
	keeper.storm_source = func() -> bool: return storm
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.set_process(false)
	keeper.setup(session)
	_night(DayClock.NIGHT_START_S)
	keeper.step(STEP_S)


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()


func _night(time_s: float) -> void:
	session.climate.phase = DataEnums.DayPhase.NIGHT
	session.climate.time_of_day_s = time_s


# A small fire as it is built: lit, burning its recipe's seconds.
func _small_fire() -> Fire:
	var fire := FIRE_SCENE.instantiate() as Fire
	session.add_child(fire)
	fire.set_physics_process(false)
	fire.global_position = body.global_position + Vector2(24.0, 0.0)
	fire.burn_s = (GameState.content.get_entry(&"recipes", SleepLines.FIRE_RECIPE) as RecipeData).burn_s
	fire._burn()
	return fire


# The clock, the fire and the keeper together, for `seconds` or until the player is up.
func _sleep(fire: Fire, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		if keeper.state_of(1) != S.SLEEP:
			return
		session.climate.time_of_day_s += STEP_S
		fire.advance(STEP_S)
		keeper.step(STEP_S)


func _dawn() -> void:
	session.climate.phase = DataEnums.DayPhase.DAWN
	session.climate.time_of_day_s = 0.0
	keeper.step(STEP_S)


func test_solo_in_the_dark_is_told_once_how_the_night_goes_by() -> void:
	keeper._process(tuning.night_tip_after_s - 0.5)
	assert_eq(keeper.hint_text(), "", "not the moment the night falls")
	keeper._process(1.0)
	assert_eq(keeper.hint_text(), "Fogatica y [R] al lado: descansas y la noche vuela")
	threat = true
	assert_eq(keeper.hint_text(), "", "not while something comes")
	threat = false
	keeper._process(tuning.night_tip_s)
	assert_eq(keeper.hint_text(), "", "once, then the strip is free")
	session.climate.phase = DataEnums.DayPhase.DAY
	keeper._process(STEP_S)
	_night(DayClock.NIGHT_START_S)
	keeper._process(STEP_S)
	keeper._process(tuning.night_tip_after_s)
	assert_ne(keeper.hint_text(), "", "and again the next night")


# dicho-como-es: with a hurricane on its way the goal says to tie the raft and find a roof.
func test_no_tip_with_a_hurricane_on_its_way() -> void:
	storm = true
	keeper._process(tuning.night_tip_after_s + 0.5)
	assert_eq(keeper.hint_text(), "", "nobody is sent to sleep by a fire now")
	storm = false
	assert_eq(keeper.hint_text(), "Fogatica y [R] al lado: descansas y la noche vuela", "and without one they are")


func test_no_tip_when_the_night_is_nearly_over_or_by_a_fire() -> void:
	keeper._process(tuning.night_tip_after_s + 0.5)
	_night(DayClock.DAY_S - tuning.night_tip_left_s + 1.0)
	assert_eq(keeper.hint_text(), "")
	_night(DayClock.NIGHT_START_S)
	_small_fire()
	assert_eq(keeper.hint_text(), "[R] Acostarte a dormir", "by a fire the way to lie down takes the row")


func test_the_refusal_says_what_a_fire_takes() -> void:
	assert_eq(keeper.rest_for(1), N.NO_FIRE)
	var line: String = keeper.note_text(N.NO_FIRE)
	assert_string_starts_with(line, "Sin candela ni techo no se duerme. La fogatica lleva 2 ")
	assert_string_contains(line, "1 yesca")


func test_the_hours_never_round_in_the_players_favour() -> void:
	assert_eq(SleepLines.hours_slept(149.5), 4)
	assert_eq(SleepLines.hours_slept(tuning.full_night_s), 5)


func test_solo_with_wood_is_woken_to_feed_the_fire_and_sleeps_on() -> void:
	var fire := _small_fire()
	body.meters.energy = 10.0
	body.inventory.add(&"driftwood", 1)
	fire.advance(1.0)
	assert_eq(keeper.rest_for(1), N.NONE)
	_sleep(fire, 200.0)
	assert_eq(keeper.last_note, N.WOKE_LOW)
	assert_true(fire.lit, "while there is still a fire to feed")
	assert_eq(keeper.note_text(N.WOKE_LOW), "La candela se apaga. Échale leña y sigue durmiendo.")
	var so_far: float = body.meters.energy
	assert_gt(so_far, 10.0, "and what they slept is theirs")
	assert_true(fire.feed(body))
	assert_eq(keeper.rest_for(1), N.NONE)
	_sleep(fire, tuning.full_night_s - keeper.slept_s(1) + STEP_S)
	_dawn()
	assert_eq(keeper.last_note, N.WOKE_RESTED)
	assert_eq(body.meters.energy, SurvivalMeters.MAX_ENERGY)


func test_without_wood_the_sleeper_sleeps_until_the_fire_dies() -> void:
	var fire := _small_fire()
	fire.advance(1.0)
	keeper.rest_for(1)
	_sleep(fire, 260.0)
	assert_eq(keeper.last_note, N.WOKE_FIRE, "a small fire alone burns less than the night")
	assert_eq(keeper.note_text(N.WOKE_FIRE), "Se apagó la candela y te despertaste.")


func test_lying_down_again_without_feeding_it_sleeps_on() -> void:
	var fire := _small_fire()
	body.inventory.add(&"driftwood", 1)
	keeper.rest_for(1)
	_sleep(fire, 200.0)
	assert_eq(keeper.last_note, N.WOKE_LOW)
	keeper.rest_for(1)
	_sleep(fire, 10.0)
	assert_eq(keeper.state_of(1), S.SLEEP, "told once; the choice is theirs")


func test_dawn_says_how_short_the_sleep_was() -> void:
	var fire := _small_fire()
	keeper.rest_for(1)
	_sleep(fire, 70.0)
	assert_eq(keeper.night_slept_s(), keeper.slept_s(1))
	var heard: Array[String] = []
	keeper.woke.connect(func(_peer: int, _why: int) -> void: heard.append(keeper.note_text(N.WOKE_DAWN)))
	_dawn()
	assert_eq(keeper.last_note, N.WOKE_DAWN)
	assert_eq(heard, ["Amaneció. Dormiste 2 h: algo es algo."] as Array[String])

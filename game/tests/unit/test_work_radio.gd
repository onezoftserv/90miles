extends GutTest
## radio-de-faena (specs/audio "A work radio by day", "The radio is silent at night and under
## threat"), with exactly 1 player, offline (no hosting, no port, no second peer): by day a lone player's work near camp brings the radio up, fading with the listener's
## distance and for a while after the last tick; work away from camp brings none; it is silent at
## dusk and at night, while the danger state holds, while the patrol layer is heard and for a dead
## player; and it writes nothing to the run. The checks read what an AudioManager of the test's own
## was asked for, never an audio device.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const TILE: float = 16.0
const BENCH_AT: Vector2 = Vector2(320.0, 320.0)
const P := DataEnums.DayPhase

var session: CoopSession
var me: PlayerBody
var radio: WorkRadio
var recorder: Node
var tuning: WorkRadioTuning
var phase: DataEnums.DayPhase = P.DAY
var patrol: float = 0.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	phase = P.DAY
	patrol = 0.0
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	me.set_physics_process(false)
	var bench := Workbench.new()
	bench.position = BENCH_AT
	session.add_child(bench)
	me.position = BENCH_AT + Vector2(TILE, 0.0)
	recorder = MANAGER_SCRIPT.new()
	add_child_autofree(recorder)
	radio = WorkRadio.new()
	radio.audio = recorder
	radio.danger_state = DangerState.new()
	radio.patrol_source = func() -> float: return patrol
	radio.phase_source = func() -> DataEnums.DayPhase: return phase
	add_child_autofree(radio)
	radio.set_process(false)
	radio.bind(session, CoopSession.HOST_ID)
	tuning = radio.tuning


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _level() -> float:
	return recorder.loop_target(radio.programme())


func _run(seconds: float) -> void:
	for i: int in roundi(seconds * 10.0):
		radio.step(0.1)


# --- the data --------------------------------------------------------------------------------------

func test_the_numbers_are_sound_and_the_loop_is_in_the_bank() -> void:
	assert_eq(tuning.problems(), PackedStringArray())
	for id: StringName in tuning.programmes:
		var sound: SoundData = (load(SoundBank.STANDARD_PATH) as SoundBank).entry(id)
		assert_not_null(sound, "%s is in the bank" % id)
		assert_true(sound.loop)
		assert_eq(sound.bus, SoundData.Bus.MUSIC)
		assert_true(sound.generated, "made by the repo's own tool: no song, no station, no voice")
	assert_false(tuning.plays_in(P.NIGHT), "never at night")
	assert_false(tuning.plays_in(P.DUSK), "it is off by dusk")
	assert_true(tuning.plays_in(P.DAY))
	var broken := WorkRadioTuning.new()
	broken.phases = [P.NIGHT]
	assert_string_contains("\n".join(broken.problems()), "never plays at night")
	broken.programmes = []
	assert_string_contains("\n".join(broken.problems()), "programmes is empty")


func test_the_level_falls_with_the_listeners_distance() -> void:
	assert_eq(tuning.level_at(0.0), tuning.level)
	assert_eq(tuning.level_at(tuning.near_tiles), tuning.level)
	assert_between(tuning.level_at((tuning.near_tiles + tuning.far_tiles) / 2.0), 0.01, tuning.level - 0.01)
	assert_eq(tuning.level_at(tuning.far_tiles + 1.0), 0.0)


# --- solo ------------------------------------------------------------------------------------------

func test_solo_a_quiet_camp_has_no_radio() -> void:
	_run(2.0)
	assert_eq(_level(), 0.0, "nobody works")
	assert_false(recorder.loop_playing(radio.programme()))
	assert_eq(radio.camps(), [BENCH_AT] as Array[Vector2], "the bench is the camp")
	assert_eq(multiplayer.get_peers(), PackedInt32Array(), "no second peer")
	assert_true(session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline")


func test_solo_work_by_the_bench_by_day_brings_the_radio() -> void:
	radio.note_work(BENCH_AT + Vector2(2.0 * TILE, 0.0))
	_run(0.1)
	assert_eq(_level(), tuning.level, "one player's work is work")
	assert_true(recorder.loop_playing(radio.programme()))


## la-vitrola: nobody works a whole afternoon to one song.
func test_the_radio_goes_from_one_programme_to_the_next() -> void:
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	var heard: Array[StringName] = []
	for i: int in tuning.programmes.size() + 1:
		radio.note_work(BENCH_AT)
		_run(0.1)
		var now: StringName = radio.programme()
		heard.append(now)
		assert_eq(_level(), tuning.level)
		var length: float = bank.entry(now).stream.get_length()
		for k: int in ceili(length) + 1:
			if radio.programme() != now:
				break
			radio.note_work(BENCH_AT)
			radio.step(1.0)
		assert_eq(recorder.loop_target(now), 0.0, "%s once through" % now)
	assert_eq(heard.slice(0, tuning.programmes.size()), tuning.programmes, "each in its turn")
	assert_eq(heard[-1], heard[0], "and round again")
	var on_air: StringName = radio.programme()
	_run(tuning.linger_s + 1.0)
	assert_eq(_level(), 0.0, "the work stopped")
	radio.note_work(BENCH_AT)
	_run(0.1)
	assert_ne(radio.programme(), on_air, "back at work, another one is on")
	session.world_state["run_seed"] = 1
	var other := WorkRadio.new()
	other.audio = recorder
	other.phase_source = radio.phase_source
	add_child_autofree(other)
	other.set_process(false)
	other.bind(session, CoopSession.HOST_ID)
	other.note_work(BENCH_AT)
	other.step(0.1)
	assert_eq(other.programme(), tuning.programmes[1], "another run begins with another")


## la-vitrola: a tune of the island goes over the radio, which waits where it was.
func test_the_radio_waits_while_another_music_has_the_turn() -> void:
	radio.note_work(BENCH_AT)
	_run(0.1)
	var now: StringName = radio.programme()
	recorder.set_loop_level(&"tune_reef", 1.0)
	assert_true(recorder.turn_taken(now))
	for k: int in 200:
		radio.note_work(BENCH_AT)
		radio.step(1.0)
	assert_eq(radio.programme(), now, "its time does not run")
	recorder.set_loop_level(&"tune_reef", 0.0)
	assert_false(recorder.turn_taken(now))


func test_work_away_from_camp_brings_none() -> void:
	radio.note_work(BENCH_AT + Vector2((tuning.camp_tiles + 2.0) * TILE, 0.0))
	_run(0.5)
	assert_eq(_level(), 0.0)


func test_it_lingers_after_the_last_tick_and_then_stops() -> void:
	radio.note_work(BENCH_AT)
	_run(tuning.linger_s - 1.0)
	assert_gt(_level(), 0.0, "still on inside the linger")
	_run(2.0)
	assert_eq(_level(), 0.0, "off once the work has stopped for the linger")


func test_a_listener_far_from_camp_hears_less_and_then_nothing() -> void:
	radio.note_work(BENCH_AT)
	me.position = BENCH_AT + Vector2((tuning.near_tiles + tuning.far_tiles) / 2.0 * TILE, 0.0)
	_run(0.1)
	assert_between(_level(), 0.01, tuning.level - 0.01)
	me.position = BENCH_AT + Vector2((tuning.far_tiles + 2.0) * TILE, 0.0)
	_run(0.1)
	assert_eq(_level(), 0.0)


func test_there_is_no_radio_at_dusk_or_at_night() -> void:
	radio.note_work(BENCH_AT)
	_run(0.1)
	assert_gt(_level(), 0.0)
	phase = P.DUSK
	_run(0.1)
	assert_eq(_level(), 0.0, "off at dusk")
	phase = P.NIGHT
	radio.note_work(BENCH_AT)
	_run(0.1)
	assert_eq(_level(), 0.0, "night work has no radio: silence means be quiet")
	phase = P.DAWN
	_run(0.1)
	assert_gt(_level(), 0.0, "back with the light, while the work goes on")


func test_danger_silences_it_and_calm_brings_it_back() -> void:
	radio.note_work(BENCH_AT)
	_run(0.1)
	assert_gt(_level(), 0.0)
	radio.danger_state.danger = true
	_run(0.1)
	assert_eq(_level(), 0.0, "a threat engaged: the radio is off")
	radio.danger_state.danger = false
	_run(0.1)
	assert_gt(_level(), 0.0)


func test_the_patrol_layer_silences_it() -> void:
	radio.note_work(BENCH_AT)
	patrol = 0.25
	_run(0.1)
	assert_eq(_level(), 0.0)
	patrol = 0.0
	_run(0.1)
	assert_gt(_level(), 0.0)


func test_a_dead_player_hears_none() -> void:
	radio.note_work(BENCH_AT)
	me.meters.dead = true
	_run(0.1)
	assert_eq(_level(), 0.0)


func test_a_fire_a_site_and_a_raft_are_camp_too() -> void:
	var fire := session.spawn_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, BENCH_AT + Vector2(400.0, 0.0))
	fire.set_physics_process(false)
	assert_true(radio.camps().has(fire.global_position), "a fire is a camp thing")
	me.position = fire.global_position
	radio.note_work(fire.global_position + Vector2(TILE, 0.0))
	_run(0.1)
	assert_eq(_level(), tuning.level)


func test_the_work_tells_drive_it_end_to_end() -> void:
	var fx := WorkFx.new()
	fx.audio = recorder
	add_child_autofree(fx)
	fx.set_process(false)
	fx.bind(session, CoopSession.HOST_ID)
	fx.ticked.connect(radio.note_work)
	var catcher := session.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, BENCH_AT + Vector2(3.0 * TILE, 0.0)) as RainCatcher
	catcher.set_physics_process(false)
	me.position = catcher.position - Vector2(8.0, 0.0)
	me.intent = MoveIntent.create()
	me.advance(0.05)
	var before: Array = [me.meters.thirst, me.meters.energy, me.inventory.to_net(), me.position]
	for i: int in 10:
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(0.05)
		fx.step(0.05)
		radio.step(0.05)
	assert_gt(fx.tick_count, 0, "the take-down ticked")
	assert_eq(_level(), tuning.level, "and the radio came up")
	assert_eq([me.meters.thirst, me.meters.energy, me.inventory.to_net(), me.position], before, "nothing of the player was written")


func test_leaving_the_run_stops_it() -> void:
	radio.note_work(BENCH_AT)
	_run(0.1)
	remove_child(radio)
	assert_eq(_level(), 0.0)
	add_child(radio)

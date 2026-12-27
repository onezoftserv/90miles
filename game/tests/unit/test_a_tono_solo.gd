extends GutTest
## a-tono (audio "Short tunes are in the key of what plays", "What is heard all over a run fits its music as it is", "Prizes
## are counted out loud", "The losing tune comes first and then its theme", "A run's end is told in order", "Loops end with
## the run") with exactly 1 player at this machine, offline, a guest's run cut short among theirs; then friends in one
## session with no network, each by the score they hear. Over a network it is in test_a_tono_net.gd. Sound only.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const TUNING: MenuSoundTuning = preload("res://resources/menu_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const FRAME_S: float = 0.02
## Two times are the same within this.
const NEAR_S: float = 0.05
const KNIFE: StringName = &"cuchillo_abuelo"
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const PEPE: int = 12
## Each step of the prizes' scale, in semitones.
const SCALE: Array[float] = [0.0, 2.0, 4.0, 7.0, 9.0, 12.0]
const IN_C: Array[StringName] = [&"album_new", &"use_done", &"feat_done", &"recipe_new", &"skill_up", &"favour_done", &"party_join", &"party_gone",
		&"promise_made", &"promise_kept", &"look_out", &"all_better", &"roast_ready", &"prize", &"prize_big", &"morale_down", &"back_up", &"lost_them"]


## Stands in for the AudioManager before the menus' listener: what was asked for, when, and how high.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var clock: Callable = Callable()
	## Each one-shot: [id, seconds, pitch].
	var shots: Array[Array] = []

	func play_ui(id: StringName, pitch: float = 1.0) -> void:
		shots.append([id, clock.call(), pitch])


var settings_path: String = UserTmp.path("test_a_tono.cfg")
var bank: SoundBank
var out: Node
var ear: Ear
var shell: GameShell
var menus: MenuSounds
var screen: SummaryScreen
var now_s: float = 0.0
## What the service was asked for beside it: [loop, seconds] for each loop asked to be heard.
var themes: Array[Array] = []
# The news listeners of `_machine`, for `_look`.
var listeners: Array[AlarmSounds] = []
var _flashes: bool = false


func before_each() -> void:
	_flashes = HurtCues.reduce_flashes
	now_s = 0.0
	themes.clear()
	listeners.clear()
	NetManager.start_solo()
	AudioManager.stop_loops()
	bank = load(SoundBank.STANDARD_PATH) as SoundBank
	ear = Ear.new()
	ear.clock = func() -> float: return now_s
	add_child_autofree(ear)


func after_each() -> void:
	AudioBuses.set_share(AudioBuses.MUSIC, 1.0)
	AudioBuses.set_share(AudioBuses.SFX, 1.0)
	if AudioManager.loop_level_set.is_connected(_on_loop):
		AudioManager.loop_level_set.disconnect(_on_loop)
	if AudioManager.sfx_played.is_connected(_on_service):
		AudioManager.sfx_played.disconnect(_on_service)
	AudioManager.stop_loops()
	HurtCues.reduce_flashes = _flashes
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_loop(id: StringName, level: float) -> void:
	if level > 0.0:
		themes.append([id, now_s])


func _on_service(id: StringName) -> void:
	ear.shots.append([id, now_s, 1.0])


# An audio service of its own, with the game's bank and no repeat interval in the way.
func _service() -> Node:
	var made: Node = MANAGER_SCRIPT.new()
	made.clock = func() -> float: return now_s
	add_child_autofree(made)
	return made


# How high `id` is heard now, in semitones off its own pitch.
func _heard_at(service: Node, id: StringName) -> float:
	now_s += 10.0
	service.play_sfx_at(id)
	return 12.0 * log(service.last_voice().pitch_scale) / log(2.0)


func _settle(service: Node, seconds: float = 8.0) -> void:
	for i: int in roundi(seconds * 10.0):
		service.step_loops(0.1)


# --- the data -----------------------------------------------------------------------------------

func test_the_files_are_sound() -> void:
	assert_eq(bank.problems(), PackedStringArray())
	assert_eq(TUNING.problems(), PackedStringArray())
	var in_c: Array[StringName] = []
	for entry: SoundData in bank.entries:
		if entry.in_c:
			in_c.append(entry.id)
			assert_eq(entry.pitch_spread, 0.02 if entry.id == &"morale_down" else 0.0, "%s holds its note" % entry.id)
	in_c.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	var expected: Array[StringName] = IN_C.duplicate()
	expected.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(in_c, expected, "and no horn, bell or alarm among them")
	assert_gt(TUNING.strum_gap_s, bank.entry(TUNING.prize_id).min_interval_s, "a pluck is not swallowed by the one before")


func test_a_bad_bank_is_named() -> void:
	var loop: SoundData = bank.entry(&"music_danger").duplicate() as SoundData
	loop.in_c = true
	var shot: SoundData = bank.entry(&"prize").duplicate() as SoundData
	shot.key_step = 2
	var bad := SoundBank.new()
	bad.entries = [loop, shot]
	var said: String = "\n".join(bad.problems())
	assert_string_contains(said, "music_danger goes round, so it follows no key")
	assert_string_contains(said, "prize is no score, so it has no key")


func test_a_bad_scale_is_named() -> void:
	var bad := TUNING.duplicate() as MenuSoundTuning
	bad.prize_steps = [1.0, 1.0]
	bad.strum_gap_s = 0.0
	var said: String = "\n".join(bad.problems())
	assert_string_contains(said, "do not start at 0")
	assert_string_contains(said, "step 1 is not over step 0")
	assert_string_contains(said, "must not be below 0")


# --- the key of what plays ----------------------------------------------------------------------

func test_solo_a_tune_in_c_is_heard_in_the_key_of_the_score() -> void:
	out = _service()
	assert_eq(out.key_step(), 0, "no music, no key")
	assert_almost_eq(_heard_at(out, &"album_new"), 0.0, 0.001)
	for step: Array in [[&"music_danger", 3.0], [&"tune_reef", -2.0], [&"tune_final", 2.0], [&"music_patrol", 0.0]]:
		out.stop_loops()
		out.set_loop_level(step[0], 1.0)
		_settle(out)
		for id: StringName in IN_C:
			if id != &"morale_down":  # its own spread is a third of a semitone
				assert_almost_eq(_heard_at(out, id), step[1], 0.001, "%s over %s" % [id, step[0]])


func test_solo_what_is_a_sign_stays_where_it_is() -> void:
	out = _service()
	out.set_loop_level(&"music_danger", 1.0)
	_settle(out)
	assert_eq(out.key_step(), 3)
	for id: StringName in [&"died", &"boat_horn", &"fog_horn", &"cyclone_warn", &"landing_tune", &"lost_tune", &"arrival", &"night_near", &"sea_open", &"sea_shut", &"pickup"]:
		assert_false(bank.entry(id).in_c, "%s" % id)
		# A share down is further in semitones than the same share up.
		assert_almost_eq(_heard_at(out, id), 0.0, -12.0 * log(1.0 - bank.entry(id).pitch_spread) / log(2.0) + 0.01, "%s" % id)


## A test, and whatever writes a caption, reads the pitch that was asked for.
func test_the_service_reports_the_pitch_asked_for() -> void:
	out = _service()
	out.set_loop_level(&"music_danger", 1.0)
	_settle(out)
	watch_signals(out)
	out.play_ui(&"prize", 1.5)
	assert_signal_emitted_with_parameters(out, "sfx_placed", [&"prize", 0.0, 0.0, 1.5])
	assert_almost_eq(out.last_voice().pitch_scale, 1.5 * pow(2.0, 3.0 / 12.0), 0.001, "the climb and the key together")


func test_only_a_score_that_is_heard_has_a_say() -> void:
	out = _service()
	out.set_loop_level(&"music_danger", bank.key_level * 0.9)
	_settle(out)
	assert_eq(out.key_step(), 0, "too soft")
	out.stop_loops()
	out.set_loop_level(&"music_danger", 1.0)
	_settle(out, 0.1)
	assert_eq(out.key_step(), 0, "it has not come in yet")
	_settle(out)
	assert_eq(out.key_step(), 3)
	out.set_loop_level(&"sea", 1.0)
	_settle(out)
	assert_eq(out.key_step(), 3, "the sea is no score")
	AudioBuses.set_share(AudioBuses.MUSIC, 0.0)
	assert_eq(out.key_step(), 0, "the music is turned off")
	assert_almost_eq(_heard_at(out, &"album_new"), 0.0, 0.001)
	AudioBuses.set_share(AudioBuses.MUSIC, 0.4)
	assert_eq(out.key_step(), 3, "turned down is still heard")


func test_the_score_heard_most_has_the_say() -> void:
	out = _service()
	out.set_loop_level(&"tune_reef", 1.0)
	_settle(out)
	assert_eq(out.key_step(), -2)
	out.set_loop_level(&"music_danger", 1.0)
	_settle(out)
	assert_eq(out.key_step(), 3, "the tune waits its turn")
	out.set_loop_level(&"music_danger", 0.0)
	_settle(out)
	assert_eq(out.key_step(), -2, "and has the say again with it")


## A run's loops on their way out are nobody's: the summary is in its own key.
func test_a_score_that_goes_out_with_its_run_has_no_say() -> void:
	out = _service()
	out.set_loop_level(&"music_danger", 1.0)
	_settle(out)
	out.stop_run_loops()
	assert_eq(out.key_step(), 0)
	out.set_loop_level(&"ending_nino", 1.0)
	_settle(out)
	assert_almost_eq(_heard_at(out, &"prize"), 2.0, 0.001)


# --- a run, and friends in one ------------------------------------------------------------------

func _party(others: Array[int]) -> CoopSession:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.spawn_points = [Vector2(8.0, 8.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	for peer: int in others:
		session._add_player(peer)
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		body.player_input.enabled = false
		body.auto_advance = false
		body.set_physics_process(false)
	return session


# The listener of `peer`'s news on a machine of its own, with `score` playing there.
func _machine(session: CoopSession, peer: int, score: StringName) -> Node:
	var service: Node = _service()
	if not score.is_empty():
		service.set_loop_level(score, 1.0)
		_settle(service)
	var alarms := AlarmSounds.new()
	alarms.out.audio = service
	alarms.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	add_child_autofree(alarms)
	alarms.set_process(false)
	alarms.bind(session, peer)
	for i: int in roundi(ALARMS.settle_s * 10.0) + 1:
		alarms.step(0.1)
	listeners.append(alarms)
	watch_signals(service)
	return service


# que-la-musica-respire: a level is told on the listener's next look, and not in the frame it is reached.
func _look() -> void:
	for alarms: AlarmSounds in listeners:
		alarms.step(0.1)


func test_solo_the_news_of_a_run_is_in_the_key_of_its_music() -> void:
	var session: CoopSession = _party([])
	assert_eq(session.peer_ids().size(), 1)
	var service: Node = _machine(session, HOST, &"music_danger")
	var meters: SurvivalMeters = session.body(HOST).meters
	var before: Array[float] = [meters.health, meters.thirst, meters.hunger, meters.morale]
	now_s += 10.0
	session.tell_feat(&"kill_morena")
	Practica.of(session.body(HOST)).leveled.emit(DataEnums.Skill.FISHING, 2)
	_look()
	assert_signal_emitted_with_parameters(service, "sfx_placed", [&"skill_up", 0.0, 0.0, 1.0])
	assert_almost_eq(service.last_voice().pitch_scale, pow(2.0, 3.0 / 12.0), 0.001)
	assert_eq([meters.health, meters.thirst, meters.hunger, meters.morale] as Array[float], before, "listening changes nothing")


func test_three_friends_hear_the_same_news_each_in_their_own_music() -> void:
	var session: CoopSession = _party([TITA, PEPE])
	var hers: Node = _machine(session, TITA, &"music_danger")
	var his: Node = _machine(session, PEPE, &"tune_reef")
	var mine: Node = _machine(session, HOST, &"")
	now_s += 10.0
	Practica.of(session.body(TITA)).leveled.emit(DataEnums.Skill.FISHING, 2)
	_look()
	assert_signal_emitted_with_parameters(hers, "sfx_placed", [&"skill_up", 0.0, 0.0, 1.0])
	assert_signal_not_emitted(mine, "sfx_placed", "her skill is her news")
	assert_almost_eq(hers.last_voice().pitch_scale, pow(2.0, 3.0 / 12.0), 0.001)
	now_s += 10.0
	session.tell_feat(&"kill_morena")
	await wait_seconds(1.2)
	for each: Array in [[mine, 0.0], [his, -2.0], [hers, 3.0]]:
		assert_almost_eq(each[0].last_voice().pitch_scale, pow(2.0, each[1] / 12.0), 0.001, "%s" % each[1])


# --- the pick-up -------------------------------------------------------------------------------

func test_solo_the_pickups_scale_is_in_tune_from_run_to_run() -> void:
	assert_eq(bank.pickup_spread, 0.01, "a sixth of a semitone and no more")
	var furthest: float = 12.0 * log(1.0 + bank.pickup_spread) / log(2.0)
	assert_lt(furthest, 0.2)


# --- the prizes ---------------------------------------------------------------------------------

func _shell() -> void:
	AudioManager._last_played_s.clear()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.port = 0
	shell.clock = func() -> float: return now_s
	add_child_autofree(shell)
	menus = shell.menu_sounds
	menus.audio = ear
	menus.clock = func() -> float: return now_s
	menus.set_process(false)
	HurtCues.reduce_flashes = false


# A run lost with a keepsake for each of `won`, true for the last of its kind.
func _lost(won: Array[bool] = [], level: bool = false) -> RunSummary:
	var made := RunSummary.new()
	made.entries = [{"name": "Papo", "dead": true, "cause": DeathCause.THIRST, "cause_label": "", "line": "", "line_id": &"", "peer": HOST}] as Array[Dictionary]
	for big: bool in won:
		var prize := RunPrize.keepsake(Recuerdos.data(KNIFE), false)
		prize.completes = big
		made.prizes.append(prize)
	made.experiencia_before = 1
	made.experiencia_after = 2 if level else 1
	# The last death ended the run: the bells begin with the summary.
	made.bells_s = SummaryScreen.BELLS_S
	return made


func _landed(ending: int = DataEnums.Ending.SOLO) -> RunSummary:
	var made := _lost()
	made.entries[0]["dead"] = false
	made.bells_s = 0.0
	made.landed = true
	made.ending = true
	made.ending_id = ending
	return made


# The summary of `made` as the shell brings it up, stepped by hand, with Efectos at `effects` in Ajustes, and what the
# service is asked for.
func _show(made: RunSummary, effects: int = GameSettings.MAX_VOLUME) -> void:
	_shell()
	shell.settings.effects = effects
	shell.apply_volume()
	screen = shell._show(SUMMARY_SCENE, GameShell.Flow.SUMMARY) as SummaryScreen
	for node: Node in [screen, screen.strip, shell.fade]:
		node.set_process(false)
	screen.clock = func() -> float: return now_s
	now_s = 0.0
	ear.shots.clear()
	themes.clear()
	listeners.clear()
	if not AudioManager.loop_level_set.is_connected(_on_loop):
		AudioManager.loop_level_set.connect(_on_loop)
		AudioManager.sfx_played.connect(_on_service)
	screen.show_summary(made, "", HOST)
	if screen.ending != null:
		screen.ending.set_process(false)


func _live(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		now_s += FRAME_S
		AudioManager.step_loops(FRAME_S)
		menus.step()
		if is_instance_valid(screen):
			screen._process(FRAME_S)
			screen.strip._process(FRAME_S)
		shell.fade._process(FRAME_S)


# When `id` was heard, and how high: [[seconds, semitones], ...].
func _times(id: StringName) -> Array[Array]:
	var found: Array[Array] = []
	for shot: Array in ear.shots:
		if shot[0] == id:
			found.append([shot[1], 12.0 * log(float(shot[2])) / log(2.0)])
	return found


func test_solo_prizes_climb_the_scale_and_the_level_is_its_next_note() -> void:
	_show(_lost([false, false, false] as Array[bool], true))
	_live(12.0)
	var heard: Array[Array] = _times(&"prize")
	assert_eq(heard.size(), 4, "three things and a level")
	for i: int in heard.size():
		assert_almost_eq(float(heard[i][1]), SCALE[i], 0.001, "note %d" % i)


func test_solo_past_the_top_it_stays_there() -> void:
	var won: Array[bool] = []
	won.resize(8)
	won.fill(false)
	_show(_lost(won, true))
	_live(14.0)
	var heard: Array[Array] = _times(&"prize")
	assert_eq(heard.size(), 9)
	for i: int in heard.size():
		assert_almost_eq(float(heard[i][1]), SCALE[mini(i, 5)], 0.001, "note %d" % i)


func test_solo_six_at_once_are_one_strum_over_within_a_second() -> void:
	_show(_lost([false, false, false, false, false, false] as Array[bool]))
	_live(1.0)
	screen.show_all_prizes()
	_live(10.0)
	var heard: Array[Array] = _times(&"prize")
	assert_eq(heard.size(), 6, "how many there were")
	assert_almost_eq(float(heard[0][0]), SummaryScreen.BELLS_S, NEAR_S, "after the bells")
	assert_lt(float(heard[-1][0]) - float(heard[0][0]), 1.0)
	for i: int in range(1, 6):
		assert_almost_eq(float(heard[i][0]) - float(heard[i - 1][0]), TUNING.strum_gap_s, NEAR_S)
		assert_almost_eq(float(heard[i][1]), SCALE[i], 0.001)


func test_solo_two_big_ones_in_a_press_are_one_and_it_is_last() -> void:
	_show(_lost([true, false, true, false] as Array[bool]))
	_live(1.0)
	screen.show_all_prizes()
	_live(10.0)
	var order: Array[StringName] = []
	for shot: Array in ear.shots:
		if shot[0] != &"lost_tune":
			order.append(shot[0])
	assert_eq(order, [&"prize", &"prize", &"prize", &"prize_big"] as Array[StringName], "four things, four sounds")


func test_solo_a_big_one_over_anothers_chord_is_a_small_one() -> void:
	# One by one, 0.35 s apart: the sixth comes 1.75 s after the first, and the seventh 2.1 s.
	_show(_lost([true, true, false, false, false, false, true] as Array[bool]))
	_live(12.0)
	var big: Array[Array] = _times(&"prize_big")
	assert_eq(big.size(), 2)
	assert_gt(float(big[1][0]) - float(big[0][0]), TUNING.prize_big_s)
	var small: Array[Array] = _times(&"prize")
	assert_eq(small.size(), 5, "nothing is left out")
	assert_almost_eq(float(small[0][1]), 0.0, 0.001, "the second big one is the scale's first note")


func test_solo_the_rows_already_heard_are_not_strummed_again() -> void:
	_show(_lost([false, false, false, false] as Array[bool]))
	_live(SummaryScreen.BELLS_S + 0.5)
	assert_eq(_times(&"prize").size(), 2)
	screen.show_all_prizes()
	_live(6.0)
	var heard: Array[Array] = _times(&"prize")
	assert_eq(heard.size(), 4)
	assert_almost_eq(float(heard[2][1]), SCALE[2], 0.001, "it goes on from where it was")


# --- the losing tune and its theme ---------------------------------------------------------------

func test_solo_the_lost_theme_comes_as_the_tune_ends() -> void:
	_show(_lost([false] as Array[bool]))
	var long_s: float = bank.entry(&"lost_tune").stream.get_length()
	assert_between(long_s, 5.0, 8.0)
	_live(20.0)
	var fell: Array[Array] = _times(&"lost_tune")
	assert_eq(fell.size(), 1)
	assert_eq(themes.size(), 1, "asked for once")
	assert_eq(themes[0][0], bank.lost_music)
	assert_almost_eq(float(themes[0][1]) - float(fell[0][0]), long_s, NEAR_S, "one band after the other")


func test_solo_whoever_leaves_first_starts_no_theme() -> void:
	for after_the_tune: bool in [false, true]:
		_show(_lost())
		_live(5.0 if after_the_tune else 1.0)
		assert_eq(_times(&"lost_tune").size(), 1 if after_the_tune else 0)
		screen.queue_free()
		screen._process(20.0)
		assert_eq(themes, [] as Array[Array], "tune %s" % after_the_tune)
		await wait_process_frames(2)
		_live(12.0)
		assert_eq(themes, [] as Array[Array], "tune %s" % after_the_tune)
		assert_eq(_times(&"lost_tune").size(), 1 if after_the_tune else 0, "nor a tune over the next screen")
		shell.free()


## The voice of the real service that sounds `id`, or null.
func _voice_of(service: Node, id: StringName) -> AudioStreamPlayer:
	for voice: AudioStreamPlayer in service._voices + service._ui_voices:
		if voice.playing and voice.stream == bank.entry(id).stream:
			return voice
	return null


## "Otra vez" or "Volver al inicio" while the tune falls: what comes next has a music of its own.
func test_solo_whoever_leaves_takes_the_tune_along() -> void:
	for id: StringName in [&"lost_tune", &"landing_tune"]:
		var left := SUMMARY_SCENE.instantiate() as SummaryScreen
		add_child(left)
		AudioManager.reset_guard()
		AudioManager.play_ui(id)
		var voice: AudioStreamPlayer = _voice_of(AudioManager, id)
		assert_not_null(voice, String(id))
		var full: float = voice.volume_linear
		await wait_process_frames(2)
		var left_ms: int = Time.get_ticks_msec()
		left.free()
		assert_true(voice.playing, "%s is not cut" % id)
		await wait_until(func() -> bool: return not voice.playing, 5.0)
		assert_between((Time.get_ticks_msec() - left_ms) / 1000.0, bank.run_out_s - 0.2, bank.run_out_s + 1.0, "%s goes out" % id)
		assert_lt(voice.volume_linear, full * 0.2)
		assert_eq(AudioManager._hushing.size(), 0)


func test_a_voice_taken_by_another_sound_is_not_hushed() -> void:
	out = _service()
	out.play_ui(&"lost_tune")
	var voice: AudioStreamPlayer = _voice_of(out, &"lost_tune")
	out.play_sfx(&"lost_tune")
	out.let_go_sfx(&"lost_tune")
	out.let_go_sfx(&"lost_tune")
	assert_eq(out._hushing.size(), 1, "the repeat guard let one play, and it goes out once")
	# The menus have six voices: one of the next six takes this one.
	for taken: int in AudioBuses.UI_VOICES:
		out.reset_guard()
		out.play_ui(&"prize")
	assert_eq(out._hushing.size(), 0)
	assert_true(voice.playing)
	assert_almost_eq(voice.volume_db, bank.entry(&"prize").volume_db, 0.01, "as loud as it should be")
	await wait_seconds(0.2)
	assert_almost_eq(voice.volume_db, bank.entry(&"prize").volume_db, 0.01)
	out.let_go_sfx(&"sea")
	out.let_go_sfx(&"no_such_sound")
	assert_eq(out._hushing.size(), 0)


func test_solo_a_page_or_a_window_opened_before_the_tune_has_the_theme_at_once() -> void:
	for window: String in ["recuerdos", "oficio", "pinta"]:
		AudioManager.stop_loops()
		_show(_lost())
		screen.perfil = Perfil.load_from(Perfil.path_beside(settings_path))
		screen.settings = shell.settings
		_live(1.0)
		screen.call("open_" + window)
		assert_true(screen.recuerdos != null or screen.window != null, "%s is open" % window)
		assert_eq(themes.size(), 1, window)
		assert_almost_eq(float(themes[0][1]), 1.0, NEAR_S)
		if screen.recuerdos != null:
			screen._close_recuerdos()
		else:
			screen._close_window(screen.restart_button)
		_live(12.0)
		assert_eq(_times(&"lost_tune").size(), 0, "%s: no tune over a theme" % window)
		assert_eq(themes.size(), 1, window)
		shell.free()


func test_solo_a_page_opened_over_the_tune_waits_for_it() -> void:
	_show(_lost())
	screen.perfil = Perfil.load_from(Perfil.path_beside(settings_path))
	_live(5.0)
	assert_eq(_times(&"lost_tune").size(), 1)
	screen.open_recuerdos()
	assert_eq(themes, [] as Array[Array])
	_live(8.0)
	assert_eq(themes.size(), 1)
	assert_almost_eq(float(themes[0][1]) - float(_times(&"lost_tune")[0][0]), bank.entry(&"lost_tune").stream.get_length(), NEAR_S)


# A run whose player is sent back, which has a scene.
func _sent_back(won: Array[bool] = [], level: bool = false) -> RunSummary:
	var made := _lost(won, level)
	made.entries[0]["dead"] = false
	made.bells_s = 0.0
	made.ending_id = DataEnums.Ending.DEVUELTO
	made.ending_pages = [{"header": "", "text": "Devuelto"}] as Array[Dictionary]
	return made


func test_solo_sent_back_the_theme_follows_the_scenes_tune() -> void:
	_show(_sent_back())
	assert_not_null(screen.ending)
	_live(14.0)
	var fell: Array[Array] = _times(&"lost_tune")
	assert_eq(fell.size(), 1)
	assert_eq(themes.size(), 1)
	assert_eq(themes[0][0], &"ending_devuelto")
	assert_almost_eq(float(themes[0][1]) - float(fell[0][0]), bank.entry(&"lost_tune").stream.get_length(), NEAR_S)


## They know the scene and leave it before its tune: that closes the telling, as after any lost run.
func test_solo_a_scene_left_early_leaves_its_tune_for_the_end() -> void:
	_show(_sent_back([false, false] as Array[bool], true))
	_live(0.6)
	screen._on_ending_finished()
	_live(20.0)
	var order: Array[StringName] = []
	for shot: Array in ear.shots:
		order.append(shot[0])
	assert_eq(order, [&"prize", &"prize", &"prize", &"lost_tune"] as Array[StringName], "two things, a level and then the tune, once")
	assert_almost_eq(float(ear.shots[0][1]), 0.6 + SummaryScreen.PRIZE_FIRST_S, NEAR_S, "nobody died, so nothing is waited for")
	assert_eq(themes.size(), 1)
	assert_eq(themes[0][0], &"ending_devuelto")
	assert_almost_eq(float(themes[0][1]) - float(_times(&"lost_tune")[0][0]), bank.entry(&"lost_tune").stream.get_length(), NEAR_S)


func test_solo_a_page_opened_after_a_scene_left_early_has_the_theme_at_once() -> void:
	for window: String in ["recuerdos", "oficio", "pinta"]:
		AudioManager.stop_loops()
		_show(_sent_back([false, false] as Array[bool]))
		screen.perfil = Perfil.load_from(Perfil.path_beside(settings_path))
		screen.settings = shell.settings
		_live(0.6)
		screen._on_ending_finished()
		_live(SummaryScreen.ACCEPT_DELAY_S + 0.05)
		assert_eq(themes, [] as Array[Array])
		screen.call("open_" + window)
		assert_true(screen.recuerdos != null or screen.window != null, "%s is open before the tune" % window)
		assert_eq(themes.size(), 1, window)
		assert_eq(themes[0][0], &"ending_devuelto")
		_live(12.0)
		assert_eq(_times(&"lost_tune").size(), 0, "%s: no tune over the page" % window)
		assert_eq(themes.size(), 1, window)
		shell.free()


## The scene is over and its tune is not: what was won waits for it, and so does a record's cheer. A press waits for nobody.
func test_solo_what_was_won_waits_for_the_scenes_tune() -> void:
	var long_s: float = bank.entry(&"lost_tune").stream.get_length()
	for pressed: bool in [false, true]:
		AudioManager.stop_loops()
		var made := _sent_back([false, false] as Array[bool], true)
		made.mile = 80
		made.best_mile_before = 35
		_show(made)
		_live(4.0)
		screen._on_ending_finished()
		_live(1.0)
		assert_eq(screen.prizes_shown(), 0, "nothing over the tune")
		if pressed:
			screen.show_all_prizes()
			_live(1.0)
			assert_eq(_times(&"prize").size(), 2, "but for whoever asks for it")
		_live(20.0)
		var over_s: float = float(_times(&"lost_tune")[0][0]) + long_s
		assert_eq(_times(&"lost_tune").size(), 1)
		assert_almost_eq(float(_times(&"morale_up")[0][0]), over_s, NEAR_S)
		var heard: Array[Array] = _times(&"prize")
		assert_eq(heard.size(), 3)
		assert_gt(float(heard[2 if pressed else 0][0]), over_s, "the level at least")
		assert_almost_eq(float(themes[0][1]), over_s, NEAR_S)
		shell.free()


## Efectos at nothing: nobody hears the tune, so nobody waits for it in silence.
func test_solo_with_the_effects_at_nothing_the_theme_does_not_wait() -> void:
	for each: Array in [[_lost([false] as Array[bool]), bank.lost_music], [_sent_back(), &"ending_devuelto"]]:
		AudioManager.stop_loops()
		_show(each[0], 0)
		assert_eq(themes, [[each[1], 0.0]] as Array[Array], "%s" % each[1])
		_live(14.0)
		assert_eq(themes.size(), 1)
		assert_eq(_times(&"lost_tune").size(), 0)
		shell.free()
	AudioManager.stop_loops()
	_show(_lost(), 1)
	assert_eq(themes, [] as Array[Array], "turned down is still heard")


# The run of a guest who was dead and whose line dropped, or who left it so.
func _cut_dead() -> RunSummary:
	var made := _lost([false] as Array[bool])
	made.bells_s = 0.0
	made.cut = true
	return made


## The menus' music played behind the window that told of it: no band falls over another.
func test_a_dead_guests_tune_waits_for_the_titles_music_to_go() -> void:
	AudioManager.set_loop_level(bank.title_music, 1.0)
	_settle(AudioManager)
	_show(_cut_dead())
	assert_eq(AudioManager.loop_level(bank.title_music), 1.0, "it only begins to go")
	while _times(&"lost_tune").is_empty() and now_s < 10.0:
		_live(FRAME_S)
	assert_eq(_times(&"prize").size(), 1, "what was won waits for nothing")
	assert_almost_eq(AudioManager.loop_level(bank.title_music), 0.0, 0.001, "the tune is alone")
	assert_almost_eq(now_s, bank.entry(bank.title_music).fade_s, NEAR_S, "and no later than that")
	_live(8.0)
	assert_eq(themes.size(), 1)
	assert_eq(themes[0][0], bank.lost_music)


func test_the_tune_of_a_guest_who_leaves_dead_waits_for_the_runs_music_to_go() -> void:
	AudioManager.set_loop_level(&"music_danger", 1.0)
	AudioManager.set_loop_level(&"sea", 1.0)
	_settle(AudioManager)
	AudioManager.stop_run_loops()
	assert_true(AudioManager.music_goes_out())
	_show(_cut_dead())
	# The loops that leave do so in the engine's own time, and none has passed.
	_live(5.0)
	assert_eq(_times(&"prize").size(), 1)
	assert_eq(_times(&"lost_tune").size(), 0)
	await wait_seconds(bank.run_out_s + 0.2)
	assert_false(AudioManager.music_goes_out())
	_live(0.1)
	assert_eq(_times(&"lost_tune").size(), 1)


func test_only_music_holds_the_tune_and_only_while_it_can_be_heard() -> void:
	out = _service()
	out.set_loop_level(&"music_danger", 1.0)
	out.set_loop_level(&"sea", 1.0)
	_settle(out)
	assert_false(out.music_goes_out(), "it stays")
	out.set_loop_level(&"music_danger", 0.0)
	assert_true(out.music_goes_out())
	AudioBuses.set_share(AudioBuses.MUSIC, 0.0)
	assert_false(out.music_goes_out(), "the music is turned off")
	AudioBuses.set_share(AudioBuses.MUSIC, 1.0)
	_settle(out)
	assert_false(out.music_goes_out(), "it is gone")
	out.stop_run_loops()
	assert_gt(out._leaving.size(), 0)
	assert_false(out.music_goes_out(), "the sea is no band")


func test_solo_what_has_no_falling_tune_has_its_theme_at_once() -> void:
	var cut := _lost()
	cut.entries[0]["dead"] = false
	cut.cut = true
	var stayed := _landed(DataEnums.Ending.SE_QUEDARON)
	stayed.landed = false
	stayed.ending = false
	stayed.stayed = true
	for each: Array in [[_landed(), &"ending_solo"], [stayed, &"ending_quedaron"], [cut, bank.lost_music]]:
		AudioManager.stop_loops()
		_show(each[0])
		assert_eq(themes, [[each[1], 0.0]] as Array[Array], "%s" % each[1])
		_live(14.0)
		assert_eq(themes.size(), 1)
		assert_eq(_times(&"lost_tune").size(), 0)
		shell.free()


# --- a run's loops go out -----------------------------------------------------------------------

func test_a_runs_loops_go_out_and_are_nobodys_at_once() -> void:
	out = _service()
	out.set_loop_level(&"sea", 1.0)
	out.set_loop_level(&"ending_solo", 1.0)
	_settle(out)
	var sea: AudioStreamPlayer = out._loops[&"sea"]
	var full: float = sea.volume_linear
	# The first step of a fade is as long as the frame it begins in, and this one was long.
	await wait_process_frames(2)
	var went_ms: int = Time.get_ticks_msec()
	out.stop_run_loops()
	assert_eq(out.loop_target(&"sea"), 0.0)
	assert_false(out.loop_playing(&"sea"))
	assert_true(out.loop_playing(&"ending_solo"), "the shell's music goes on")
	assert_true(sea.playing, "the sea is still going out")
	out.set_loop_level(&"sea", 1.0)
	assert_ne(out._loops[&"sea"], sea, "a new run has a sea of its own")
	var went_s: float = 0.0
	var frame_s: float = 0.0
	var furthest_off: float = 0.0
	while is_instance_valid(sea) and went_s < 10.0:
		furthest_off = maxf(furthest_off, absf(sea.volume_linear / full - (1.0 - went_s / bank.run_out_s)) - frame_s / bank.run_out_s)
		await get_tree().process_frame
		frame_s = (Time.get_ticks_msec() - went_ms) / 1000.0 - went_s
		went_s += frame_s
	assert_lt(furthest_off, 0.1, "evenly")
	assert_almost_eq(went_s, bank.run_out_s, 0.1 + frame_s, "and the old one is gone")
	assert_true(out.loop_playing(&"sea"))
	assert_eq(out._leaving.size(), 0)


## A heart and a line that runs out are not a sea: they go as fast as they always do.
func test_a_loop_that_is_quick_to_go_is_quick_here_too() -> void:
	out = _service()
	var quick: Array[StringName] = [&"last_stand", &"eye_fill", &"squeeze", &"line_run"]
	for id: StringName in quick + ([&"sea"] as Array[StringName]):
		out.set_loop_level(id, 1.0)
	_settle(out)
	await wait_process_frames(2)
	out.stop_run_loops()
	assert_eq(out._leaving.size(), 5)
	await wait_until(func() -> bool: return out._leaving.size() < 5 and not out._leaving.values().has(&"last_stand"), 5.0)
	assert_eq(out._leaving.values(), [&"sea"], "only the sea takes its time")


func test_what_is_leaving_goes_at_once_with_everything_else() -> void:
	out = _service()
	out.set_loop_level(&"sea", 1.0)
	_settle(out)
	var sea: AudioStreamPlayer = out._loops[&"sea"]
	out.stop_run_loops()
	out.stop_loops()
	assert_false(is_instance_valid(sea))
	out.set_loop_level(&"night", 1.0)
	out.stop_run_loops()
	assert_eq(out._leaving.size(), 0, "one that was never heard has nothing to fade")


# --- the whole of it, in the engine's own frames ------------------------------------------------

func test_solo_in_a_real_run() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_until(func() -> bool: return AudioManager.loop_playing(&"sea"), 10.0)
	assert_eq(shell.session.peer_ids().size(), 1)
	assert_true(AudioManager.loop_playing(&"sea"), "a run has its sea")
	await wait_seconds(1.0)
	AudioManager.loop_level_set.connect(_on_loop)
	AudioManager.sfx_played.connect(_on_service)
	shell.session.body(HOST).meters.dead = true
	assert_not_null(shell.screen as SummaryScreen)
	# One frame: it ends with the HUD gone, and the next is long, for it has had to build all this.
	await get_tree().process_frame
	assert_eq(AudioManager.loop_target(&"sea"), 0.0)
	assert_gt(AudioManager._leaving.size(), 0, "the sea goes out behind the bells")
	await wait_seconds(bank.run_out_s + 0.3)
	assert_eq(AudioManager._leaving.size(), 0)
	await wait_until(func() -> bool: return _times(&"lost_tune").size() == 1, 15.0)
	assert_eq(themes, [] as Array[Array], "nothing plays under the tune")
	var fell_ms: int = Time.get_ticks_msec()
	await wait_until(func() -> bool: return not themes.is_empty(), 10.0)
	assert_eq(themes.size(), 1)
	assert_eq(AudioManager.loop_target(bank.lost_music), 1.0)
	# Never before the tune is over, and a loaded machine's long frames after it.
	var lasts_s: float = bank.entry(&"lost_tune").stream.get_length()
	assert_between((Time.get_ticks_msec() - fell_ms) / 1000.0, lasts_s - 0.5, lasts_s + 2.0)


## Nobody to help, and the time runs out: the heart stops with them, and does not beat on under the bells.
func test_solo_the_heart_of_the_last_stand_stops_with_the_death() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_seconds(ALARMS.settle_s + 1.0)
	assert_eq(shell.session.peer_ids().size(), 1)
	var meters: SurvivalMeters = shell.session.body(HOST).meters
	meters.downed_time_left_s = 1.5
	meters.last_stand = true
	await wait_until(func() -> bool: return AudioManager.loop_level(&"last_stand") >= 1.0, 1.0, "at full level")
	AudioManager.sfx_played.connect(_on_service)
	await wait_until(func() -> bool: return AudioManager._leaving.size() > 0, 5.0, "their time is up")
	assert_true(meters.dead)
	assert_eq(_times(&"died").size(), 1)
	assert_has(AudioManager._leaving.values(), &"last_stand")
	assert_eq(AudioManager.loop_target(&"last_stand"), 0.0)
	await wait_until(func() -> bool: return not AudioManager._leaving.values().has(&"last_stand"), 5.0, "`died` rings alone")
	assert_has(AudioManager._leaving.values(), &"sea", "but for the sea, that goes out after it")

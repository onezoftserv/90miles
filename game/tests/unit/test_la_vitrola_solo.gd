extends GutTest
## la-vitrola end to end with exactly 1 player, offline (specs/audio "A tune at a time, with quiet between",
## "The place chooses the tune", "Whose turn it is"): a solo run started from the shell, with the Vitrola the
## shell attaches. Each check reads what AudioManager was asked for, never an audio device.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const STEP_S: float = 0.5


class FakeCrossing:
	extends Crossing

	func peers() -> Array[int]:
		return [CoopSession.HOST_ID] as Array[int]

	func rider_state(_peer_id: int) -> Rider:
		return Rider.ABOARD


var settings_path: String = UserTmp.path("test_la_vitrola_solo.cfg")
var shell: GameShell
var vitrola: Vitrola
var tuning: VitrolaTuning
var body: PlayerBody
var phase: DataEnums.DayPhase = DataEnums.DayPhase.DAY
var weather: StringName = &"calm"
var family: int = DataEnums.ChainFamily.REEF


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	phase = DataEnums.DayPhase.DAY
	weather = &"calm"
	family = DataEnums.ChainFamily.REEF
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	await wait_physics_frames(2)
	for other: NodePath in [^"DangerMusic", ^"WorkRadio", ^"SaborMusic", ^"WorldSounds"]:
		shell.hud.get_node(other).set_process(false)
	vitrola = shell.hud.get_node_or_null(^"Vitrola") as Vitrola
	vitrola.set_process(false)
	tuning = vitrola.tuning
	vitrola.phase_source = func() -> DataEnums.DayPhase: return phase
	vitrola.weather_source = func() -> StringName: return weather
	vitrola.family_source = func() -> int: return family
	# 2026-12-23, change que-la-musica-respire: a tune waits for a boat that is about to come, and the sandbar's stands on
	# the horizon as a run begins. These are about the tunes alone; the boats are test_que_la_musica_respire_solo's.
	vitrola.boats_source = func() -> Array[Node]: return []
	vitrola.seed_dice(9)


func after_each() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# Steps on until `done` is true, and gives the seconds it took, or -1 past `most_s`.
func _until(done: Callable, most_s: float) -> float:
	var passed: float = 0.0
	while passed <= most_s:
		vitrola.step(STEP_S)
		passed += STEP_S
		if done.call():
			return passed
	return -1.0


func _playing() -> bool:
	return not vitrola.tune.is_empty()


func _resting() -> bool:
	return vitrola.tune.is_empty()


func test_the_shell_starts_it_on_the_first_island() -> void:
	vitrola.family_source = shell.travel.chain_family
	assert_eq(shell.travel.chain_family(), DataEnums.ChainFamily.SANDBAR)
	assert_gt(_until(_playing, tuning.first_rest_s + 1.0), 0.0)
	assert_eq(vitrola.tune, &"tune_sandbar")
	assert_eq(AudioManager.loop_target(&"tune_sandbar"), 1.0)
	assert_true(AudioManager.loop_playing(&"tune_sandbar"))


func test_a_tune_plays_once_through_and_rests_before_another() -> void:
	assert_gt(_until(_playing, tuning.first_rest_s + 1.0), 0.0)
	var before: StringName = &""
	var heard: Dictionary[StringName, bool] = {}
	for i: int in 12:
		var now: StringName = vitrola.tune
		assert_ne(now, before, "never the same one twice running")
		assert_true(tuning.island_pool(family).has(now))
		heard[now] = true
		var length: float = AudioManager.bank.entry(now).stream.get_length()
		assert_almost_eq(_until(_resting, 200.0), length, STEP_S * 1.5, "%s once through" % now)
		assert_eq(AudioManager.loop_target(now), 0.0)
		var rest: float = _until(_playing, 200.0)
		assert_between(rest, tuning.day_rest_s.x - STEP_S, tuning.day_rest_s.y + STEP_S * 2.0, "then quiet")
		before = now
	assert_eq(heard.size(), tuning.island_pool(family).size(), "every one of them comes round")


## el-sueno-no-corre-la-musica: resting runs the world six times faster and the tune at its own pace.
func test_a_tune_lasts_what_it_lasts_while_the_party_sleeps() -> void:
	assert_gt(_until(_playing, tuning.first_rest_s + 1.0), 0.0)
	var length: float = AudioManager.bank.entry(vitrola.tune).stream.get_length()
	Engine.time_scale = 6.0
	var listened: float = 0.0
	while _playing() and listened < 200.0:
		vitrola._process(STEP_S * 6.0)
		listened += STEP_S
	Engine.time_scale = 1.0
	assert_almost_eq(listened, length, STEP_S * 1.5, "once through, as long as awake")


func test_the_place_chooses_the_tune() -> void:
	var places: Array[Array] = [
		[DataEnums.DayPhase.DAY, &"calm", DataEnums.ChainFamily.REEF, &"tune_reef"],
		[DataEnums.DayPhase.DAWN, &"calm", DataEnums.ChainFamily.MANGROVE, &"tune_mangrove"],
		[DataEnums.DayPhase.DAY, &"squall", DataEnums.ChainFamily.MANGROVE, &"tune_storm"],
		[DataEnums.DayPhase.NIGHT, &"calm", DataEnums.ChainFamily.MANGROVE, &"music_night"],
	]
	var last: StringName = &""
	for place: Array in places:
		phase = place[0]
		weather = place[1]
		family = place[2]
		vitrola.step(STEP_S)
		assert_eq(vitrola.tune, &"", "the old tune goes at once")
		if not last.is_empty():
			assert_eq(AudioManager.loop_target(last), 0.0)
		assert_gt(_until(_playing, tuning.first_rest_s + 1.0), 0.0, "and the new one follows shortly")
		assert_eq(vitrola.tune, place[3])
		last = vitrola.tune


func test_a_crossing_has_its_own() -> void:
	var crossing := FakeCrossing.new()
	crossing.set_process(false)
	crossing.set_physics_process(false)
	body.left_island = true
	assert_eq(vitrola.place_now(), Vitrola.Place.NOWHERE, "off the island and on no crossing")
	shell.session.add_child(crossing)
	assert_gt(_until(_playing, tuning.first_rest_s + 1.0), 0.0)
	assert_eq(vitrola.tune, &"sea_day")
	# 2026-12-27, change con-otra-melodia: the sea had one tune by day and played it again. It has two, by turns.
	assert_gt(_until(_resting, 200.0), 0.0)
	assert_eq(vitrola.next_tune(), &"sea_day_punto", "a list goes on with the next of its tunes")
	weather = &"squall"
	assert_eq(vitrola.place_now(), Vitrola.Place.SEA_SQUALL)
	weather = &"calm"
	phase = DataEnums.DayPhase.NIGHT
	assert_eq(vitrola.place_now(), Vitrola.Place.SEA_NIGHT)
	crossing.finished = true
	assert_eq(vitrola.place_now(), Vitrola.Place.NOWHERE)
	crossing.free()


func test_it_stops_for_the_danger_and_comes_back_a_while_after() -> void:
	assert_gt(_until(_playing, tuning.first_rest_s + 1.0), 0.0)
	AudioManager.set_music_level(&"music_danger", 1.0)
	vitrola.step(STEP_S)
	assert_eq(vitrola.tune, &"", "the conga takes the turn")
	assert_eq(AudioManager.loop_target(&"tune_reef"), 0.0)
	assert_eq(_until(_playing, 300.0), -1.0, "however long it lasts")
	AudioManager.set_music_level(&"music_danger", 0.0)
	assert_between(_until(_playing, 300.0), tuning.after_other_s - STEP_S, tuning.after_other_s + STEP_S * 2.0, "then a breath first")


func test_the_dead_hear_none_and_it_writes_nothing() -> void:
	assert_gt(_until(_playing, tuning.first_rest_s + 1.0), 0.0)
	var before: Array = [body.global_position, body.meters.health, body.meters.morale, body.meters.energy, shell.session.entities.get_child_count()]
	_until(_resting, 200.0)
	_until(_playing, 200.0)
	assert_eq([body.global_position, body.meters.health, body.meters.morale, body.meters.energy, shell.session.entities.get_child_count()], before)
	body.meters.dead = true
	vitrola.step(STEP_S)
	assert_eq(vitrola.tune, &"")
	assert_eq(_until(_playing, 200.0), -1.0)


func test_it_goes_with_the_run() -> void:
	assert_gt(_until(_playing, tuning.first_rest_s + 1.0), 0.0)
	vitrola.free()
	assert_eq(AudioManager.loop_target(&"tune_reef"), 0.0)

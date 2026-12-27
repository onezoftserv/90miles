extends GutTest
## con-otra-melodia (audio "The sea and the night have tunes in turn", "The sea keeps its tune", "What was after them stays
## behind", "The cutter has the march and leaves a sigh", "The lobby has a tune of its own") with exactly 1 player, offline;
## then, in the same session with no network, with others. Each listener plays into an AudioManager of the test's own that is
## stepped by hand, on crossings advanced by hand. Who hears what over a network is test_con_otra_melodia_net.gd's.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const DANGER: DangerMusicTuning = preload("res://resources/danger_music_tuning.tres")
const TUNES: VitrolaTuning = preload("res://resources/vitrola_tuning.tres")
const GUARDS: GuardSoundTuning = preload("res://resources/guard_sounds.tres")
const K := CrossingBeat.Kind
const STEP_S: float = 0.1
const TILE: float = 16.0
const HOST: int = CoopSession.HOST_ID
const TITA: int = 2
const DAY := DataEnums.DayPhase.DAY
const NIGHT := DataEnums.DayPhase.NIGHT
## Where the test's cutter begins to look for them.
const SWEEP_AT_S: float = 30.0

var settings_path: String = UserTmp.path("test_con_otra_melodia.cfg")
var out: Node
var phase: DataEnums.DayPhase = DAY
var weather: StringName = &"calm"
var said: Array[StringName] = []


## A crossing this player rides, for whoever only asks whether they do.
class FakeCrossing extends Crossing:
	func peers() -> Array[int]:
		return [CoopSession.HOST_ID] as Array[int]

	func rider_state(_peer_id: int) -> Rider:
		return Rider.ABOARD


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(240.0)
	AudioManager.stop_loops()
	phase = DAY
	weather = &"calm"
	said.clear()
	out = _service()


func after_each() -> void:
	AudioManager.stop_loops()
	AudioManager.set_process(true)
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _service() -> Node:
	var service: Node = MANAGER_SCRIPT.new()
	add_child_autofree(service)
	service.set_process(false)
	return service


# A player alone on a session with no crossing, and its Vitrola in this install's run number `run`.
func _vitrola(session: CoopSession, run: int = 1, peer: int = HOST, service: Node = out) -> Vitrola:
	var made := Vitrola.new()
	made.audio = service
	made.phase_source = func() -> DataEnums.DayPhase: return phase
	made.weather_source = func() -> StringName: return weather
	made.boats_source = func() -> Array[Node]: return [] as Array[Node]
	made.run_source = func() -> int: return run
	made.family_source = func() -> int: return DataEnums.ChainFamily.REEF
	session.add_child(made)
	made.set_process(false)
	made.bind(session, peer)
	return made


func _danger(session: CoopSession, peer: int = HOST, service: Node = out) -> DangerMusic:
	var made := DangerMusic.new()
	made.audio = service
	session.add_child(made)
	made.set_process(false)
	made.bind(session, peer)
	made.begin_with(0)
	return made


# --- the data ----------------------------------------------------------------------------------------

func test_the_numbers_are_sound_and_bad_ones_are_named() -> void:
	assert_eq(TUNES.problems(out.bank) + DANGER.problems() + GUARDS.problems(), PackedStringArray())
	assert_eq(TUNES.sea_day, [&"sea_day", &"sea_day_punto"] as Array[StringName])
	assert_eq(TUNES.sea_night, [&"sea_night", &"sea_night_nengon"] as Array[StringName])
	assert_eq(TUNES.night, [&"music_night", &"music_night_criolla", &"music_night_trova"] as Array[StringName])
	assert_lt(TUNES.sea_least_s, TUNES.heard_after_s, "what is not brought back is an end and not a tune")
	var tunes := TUNES.duplicate() as VitrolaTuning
	tunes.sea_least_s = -1.0
	tunes.sea_day = [&"sea_day", &"sea_day_punto", &"sea_day"]
	var found: String = "\n".join(tunes.problems(out.bank))
	assert_string_contains(found, "sea_least_s")
	assert_string_contains(found, "sea_day is in one list twice")
	var danger := DANGER.duplicate() as DangerMusicTuning
	danger.sea_calm_after_s = 0.0
	assert_string_contains("\n".join(danger.problems()), "hold times")
	danger = DANGER.duplicate() as DangerMusicTuning
	danger.sea_next_fin_s = -1.0
	danger.water_states = [&"ESCORT_STRIKE"]
	found = "\n".join(danger.problems())
	assert_string_contains(found, "hold times")
	assert_string_contains(found, "ESCORT_STRIKE is not")


# --- the lists that go round -----------------------------------------------------------------------------

# The tunes begun on the crossings of one run, each of `heard_s` seconds of tune, at the hours of `hours`.
func _crossings(run: int, hours: Array[DataEnums.DayPhase], heard_s: float) -> Array[StringName]:
	var session := CrossingRig.make_session(self, 1)
	var vitrola := _vitrola(session, run)
	var opened: Array[StringName] = []
	for hour: DataEnums.DayPhase in hours:
		phase = hour
		var crossing := FakeCrossing.new()
		crossing.set_process(false)
		crossing.set_physics_process(false)
		session.add_child(crossing)
		for i: int in roundi((TUNES.first_rest_s + heard_s) / STEP_S):
			vitrola.step(STEP_S)
		opened.append(vitrola.tune)
		crossing.finished = true
		vitrola.step(STEP_S)
		assert_ne(vitrola.tune, opened.back(), "the landing ends it")
		crossing.free()
	vitrola.free()
	session.free()
	return opened


func test_solo_each_crossing_goes_on_with_the_next_tune_of_the_sea() -> void:
	var hours: Array[DataEnums.DayPhase] = [NIGHT, NIGHT, DAY, NIGHT, DAY, DAY]
	assert_eq(_crossings(1, hours, 40.0), [&"sea_night", &"sea_night_nengon", &"sea_day", &"sea_night", &"sea_day_punto", &"sea_day"] as Array[StringName])
	assert_eq(_crossings(2, hours, 40.0), [&"sea_night_nengon", &"sea_night", &"sea_day_punto", &"sea_night_nengon", &"sea_day", &"sea_day_punto"] as Array[StringName], "the next run begins with the other of each")


func test_solo_a_tune_cut_in_its_first_bars_is_still_the_next_one() -> void:
	assert_eq(_crossings(1, [DAY, DAY], TUNES.heard_after_s - 5.0), [&"sea_day", &"sea_day"] as Array[StringName])


## Whoever goes on with a run that was left for later has it with the number it has then: the one it had, but for the runs
## that were counted while it waited (test_otra_conga_solo.gd, "which run this is").
func test_solo_a_run_left_for_later_opens_its_lists_by_the_number_it_has_then() -> void:
	var perfil := Perfil.new()
	var kept: int = 7
	assert_eq(_crossings(perfil.run_number(kept), [NIGHT, DAY], 40.0), [&"sea_night", &"sea_day"] as Array[StringName], "as it began")
	assert_eq(_crossings(perfil.run_number(kept), [NIGHT, DAY], 40.0), [&"sea_night", &"sea_day"] as Array[StringName], "gone on with, and nothing counted meanwhile: from the first tune again")
	perfil.runs = 1
	perfil.run_key = 8
	perfil.log_run(3, 4, false, "")
	assert_eq(_crossings(perfil.run_number(kept), [NIGHT, DAY], 40.0), [&"sea_night_nengon", &"sea_day_punto"] as Array[StringName], "another run was counted while it waited")


## A tune whose file is not there has had its turn, or all the crossings of its hour would be silent.
func test_solo_a_tune_with_no_file_gives_way_to_the_next() -> void:
	var session := CrossingRig.make_session(self, 1)
	var vitrola := _vitrola(session)
	vitrola.tuning = TUNES.duplicate() as VitrolaTuning
	vitrola.tuning.sea_day = [&"no_such_tune", &"sea_day_punto"]
	var crossing := FakeCrossing.new()
	crossing.set_process(false)
	crossing.set_physics_process(false)
	session.add_child(crossing)
	vitrola.step(STEP_S)
	assert_eq([vitrola.place, vitrola.next_tune()], [Vitrola.Place.SEA, &"no_such_tune"])
	for i: int in roundi((TUNES.first_rest_s + 0.5) / STEP_S):
		vitrola.step(STEP_S)
	assert_eq(vitrola.tune, &"", "nothing to play")
	assert_between(vitrola.left_s, TUNES.sea_rest_s.x - 1.0, TUNES.sea_rest_s.y, "a rest, as after any tune")
	for i: int in roundi((TUNES.sea_rest_s.y + 0.5) / STEP_S):
		vitrola.step(STEP_S)
	assert_eq(vitrola.tune, &"sea_day_punto")


func test_solo_the_calm_night_has_three_and_never_the_same_twice_running() -> void:
	phase = NIGHT
	for run: int in [1, 2, 3, 4]:
		var vitrola := _vitrola(CrossingRig.make_session(self, 1), run)
		var heard: Array[StringName] = []
		for i: int in roundi(900.0 / STEP_S):
			var before: StringName = vitrola.tune
			vitrola.step(STEP_S)
			if not vitrola.tune.is_empty() and vitrola.tune != before:
				heard.append(vitrola.tune)
		assert_gt(heard.size(), 3)
		for i: int in heard.size():
			assert_eq(heard[i], TUNES.night[(run - 1 + i) % 3], "run %d, tune %d of its nights" % [run, i + 1])
		vitrola.free()


# --- the sea keeps its tune ---------------------------------------------------------------------------------

# One rider on a raft of `length_s`, with `beats` ahead, and both musics over it.
var _crossing: Crossing
var _music: DangerMusic
var _tunes: Vitrola


func _at_sea(length_s: float, beats: Array[RefCounted] = [], riders: int = 1) -> void:
	_crossing = CrossingRig.make(self, &"raft", riders, 100.0, length_s, beats)
	_music = _danger(_crossing.session())
	_tunes = _vitrola(_crossing.session())


func _sail(seconds: float, by_step: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		CrossingRig.run(_crossing, STEP_S)
		_music.step(STEP_S)
		_tunes.step(STEP_S)
		out.step_loops(STEP_S)
		if by_step.is_valid():
			by_step.call()


# Steps on until `done` is true, and gives the seconds it took, or -1 past `most_s`.
func _sail_until(done: Callable, most_s: float) -> float:
	var passed: float = 0.0
	while passed <= most_s:
		_sail(STEP_S)
		passed += STEP_S
		if done.call():
			return passed
	return -1.0


func test_solo_a_shark_at_second_thirty_and_the_tune_goes_on_where_it_was() -> void:
	# Its fin is warned at second 30, it strikes at 35, and it is a threat for a moment more.
	var lead_s: float = CrossingTuning.standard().shark_lead_s
	_at_sea(300.0, [CrossingBeat.create(30.0 + lead_s, K.SHARK_PASS)])
	_sail(29.5)
	assert_eq(_tunes.tune, &"sea_day")
	var player: AudioStreamPlayer = out.loop_player(&"sea_day")
	player.seek(24.0)
	await wait_physics_frames(2)
	var left_s: float = _tunes.left_s
	assert_gt(_sail_until(func() -> bool: return _music.in_danger(), 2.0), 0.0, "the conga")
	assert_true(out.turn_taken(&"sea_day"))
	var asked: Array[float] = []
	out.loop_level_set.connect(func(id: StringName, level: float) -> void: if id == &"sea_day": asked.append(level))
	assert_between(_sail_until(func() -> bool: return not _music.threat_now(), 20.0), 5.0, 8.0, "a pass of six seconds or so")
	assert_eq(_tunes.tune, &"sea_day", "still the tune of this crossing")
	assert_true(player.stream_paused, "and laid down, not dropped")
	var stood_s: float = player.get_playback_position()
	var back_s: float = _sail_until(func() -> bool: return not player.stream_paused and _tunes.tune == &"sea_day" and not out.turn_taken(&"sea_day"), 20.0)
	assert_between(back_s, 0.0, 4.0, "it goes on about three seconds after the shark")
	assert_same(out.loop_player(&"sea_day"), player, "the same playing and not another from the first bar")
	assert_almost_eq(player.get_playback_position(), stood_s, 1.0, "from where it was")
	assert_eq(asked, [] as Array[float], "nobody stopped it, and nobody asked for it again")
	# Its time is what was heard of it: what the conga played over does not count, but for the bar it went out on.
	var fade_s: float = out.bank.entry(&"sea_day").fade_s
	assert_between(left_s - _tunes.left_s, 0.0, fade_s + 1.0, "it has all the rest of it to play")
	var rest_of_it: float = _tunes.left_s
	assert_almost_eq(_sail_until(func() -> bool: return _tunes.tune.is_empty(), 200.0), rest_of_it, 1.0, "and then it is over")
	assert_eq(_tunes.next_tune(), &"sea_day_punto")


## Most fins are shooed, and the conga is short then: nothing holds it for a minimum.
func test_solo_a_fin_shooed_at_once_is_a_short_danger() -> void:
	var lead_s: float = CrossingTuning.standard().shark_lead_s
	_at_sea(300.0, [CrossingBeat.create(20.0 + lead_s, K.SHARK_PASS)])
	_sail(20.0 + DANGER.enter_after_s + 0.2)
	assert_true(_music.in_danger())
	_sail(1.4)
	assert_true(_crossing.shoo_shark(0))
	assert_false(_music.threat_now())
	assert_almost_eq(_sail_until(func() -> bool: return not _music.in_danger(), 20.0), DANGER.sea_calm_after_s, 0.2)
	assert_lt(2.0 + DANGER.sea_calm_after_s, DANGER.min_danger_s, "long before the least a danger lasts ashore")


# Each time the danger begins or ends from now on, as [on, the crossing's second].
func _turns_of_the_danger() -> Array[Array]:
	var turns: Array[Array] = []
	out.loop_level_set.connect(func(id: StringName, level: float) -> void:
		if id == DANGER.danger_id and (turns.is_empty() or turns.back()[0] != (level > 0.0)):
			turns.append([level > 0.0, _crossing.elapsed_s]))
	return turns


## Two fins a breath apart are one danger; the third is far off, and the tune is back meanwhile.
func test_solo_a_fin_right_behind_another_is_the_same_danger() -> void:
	_at_sea(300.0, [CrossingBeat.create(30.0, K.SHARK_PASS), CrossingBeat.create(37.5, K.SHARK_PASS), CrossingBeat.create(70.0, K.SHARK_PASS)])
	var lead_s: float = _crossing.tuning.shark_lead_s
	_sail(24.0)
	assert_eq(_tunes.tune, &"sea_day")
	assert_true(DangerMusic.fin_due(_crossing, DANGER), "the first is a second away")
	assert_false(_music.threat_now(), "and nobody is told before its fin is there")
	var turns: Array[Array] = _turns_of_the_danger()
	_sail(30.0 - lead_s + 2.0 - 24.0)
	assert_true(_crossing.shoo_shark(0))
	_sail(37.5 - lead_s - _crossing.elapsed_s - 0.5)
	assert_false(DangerMusic.shark_near(_crossing, DANGER), "between the two there is no fin")
	assert_true(_music.in_danger(), "and the conga goes on")
	_sail(65.0 - DANGER.sea_next_fin_s - _crossing.elapsed_s)
	assert_eq(turns.map(func(turn: Array) -> bool: return turn[0]), [true, false], "one conga for the two")
	assert_almost_eq(float(turns[1][1]), 37.5 + DANGER.shark_linger_s + DANGER.sea_calm_after_s, 0.3, "until the second has gone")
	assert_false(out.turn_taken(&"sea_day"), "and the tune is back until the third")
	_sail(10.0)
	assert_eq(turns.size(), 3, "the third is another")


# A hammerhead that follows the crossing as the game's own dice would have it, moved by hand.
func _hammerhead() -> Creature:
	_crossing.session().creature_catalog = GameState.content
	var data := (GameState.content.get_entry(&"creatures", &"cornuda") as CreatureData).duplicate() as CreatureData
	var rule := data.spawn_rules[0].duplicate() as CreatureSpawnRuleData
	rule.chance = 1.0
	data.spawn_rules = [rule]
	var riders := CrossingCreatures.attach(_crossing, DataEnums.ChainFamily.COAST, DataEnums.DistanceBand.FAR, [data] as Array[CreatureData])
	var shark: Creature = riders.creatures()[0]
	shark.set_physics_process(false)
	return shark


## It bites, swims off for a moment and comes back, for as long as somebody is in the water. That is one danger.
func test_solo_a_hammerhead_after_a_swimmer_is_one_danger_from_bite_to_bite() -> void:
	_at_sea(300.0)
	var shark := _hammerhead()
	var body := _crossing.body_of(HOST)
	var step := func() -> void:
		shark.advance(STEP_S)
		body.meters.health = 100.0
		body.meters.energy = 100.0
	_sail(12.0, step)
	assert_eq(_tunes.tune, &"sea_day")
	assert_eq(shark.state_name(), &"ESCORT")
	assert_false(_music.threat_now(), "it is no threat to whoever is aboard")
	var turns: Array[Array] = _turns_of_the_danger()
	_crossing.throw_in(HOST)
	CrossingRig.put_beside_deck(_crossing, body, 6.0)
	var brain := shark.brain as EscortStrike
	_sail_until(func() -> bool:
		step.call()
		return brain.strikes == 2 and shark.state_name() == &"RETREAT", 60.0)
	assert_eq(brain.strikes, 2, "it came back for a second bite")
	_sail(2.0, step)
	assert_eq(shark.state_name(), &"RETREAT")
	assert_eq(turns.map(func(turn: Array) -> bool: return turn[0]), [true], "one conga over the two")
	assert_true(_music.pursued(), "and never the hunt")
	_crossing.bring_aboard(HOST)
	assert_false(_music.threat_now(), "back aboard it is over")
	assert_almost_eq(_sail_until(func() -> bool:
		step.call()
		return not _music.in_danger(), 20.0), DANGER.sea_calm_after_s, 0.2)


func test_solo_the_landing_ends_a_tune_that_waits() -> void:
	_at_sea(300.0)
	_sail(30.0)
	assert_eq(_tunes.tune, &"sea_day")
	out.set_loop_level(DANGER.danger_id, 1.0)
	_tunes.step(STEP_S)
	assert_eq(out.loop_target(&"sea_day"), 1.0, "it waits")
	_crossing.finished = true
	_tunes.step(STEP_S)
	assert_eq(_tunes.tune, &"")
	assert_eq(out.loop_target(&"sea_day"), 0.0)


func test_solo_dusk_ends_a_tune_that_waits() -> void:
	_at_sea(300.0)
	_sail(30.0)
	out.set_loop_level(DANGER.danger_id, 1.0)
	_tunes.step(STEP_S)
	phase = NIGHT
	_tunes.step(STEP_S)
	assert_eq(out.loop_target(&"sea_day"), 0.0)
	assert_almost_eq(_tunes.left_s, TUNES.first_rest_s, STEP_S * 2.0, "the night's begins its own first rest")
	assert_eq(_tunes.tune, &"")
	out.set_loop_level(DANGER.danger_id, 0.0)
	_sail(TUNES.first_rest_s + 0.5)
	assert_eq(_tunes.tune, &"sea_night")


func test_solo_in_a_squall_too_the_tune_waits_and_one_that_breaks_ends_the_days() -> void:
	_at_sea(300.0)
	_sail(30.0)
	assert_eq(_tunes.tune, &"sea_day")
	out.set_loop_level(DANGER.danger_id, 1.0)
	_tunes.step(STEP_S)
	assert_eq(out.loop_target(&"sea_day"), 1.0, "it waits")
	weather = &"squall"
	_tunes.step(STEP_S)
	assert_eq(out.loop_target(&"sea_day"), 0.0, "the squall ends it at once")
	assert_eq([_tunes.place, _tunes.tune], [Vitrola.Place.SEA_SQUALL, &""])
	out.set_loop_level(DANGER.danger_id, 0.0)
	_sail(TUNES.first_rest_s + 25.0)
	assert_eq(_tunes.tune, &"sea_storm")
	var player: AudioStreamPlayer = out.loop_player(&"sea_storm")
	out.set_loop_level(DANGER.danger_id, 1.0)
	for i: int in 60:
		_tunes.step(STEP_S)
		out.step_loops(STEP_S)
	assert_eq(_tunes.tune, &"sea_storm", "and the storm's own waits as the others do")
	assert_eq(out.loop_target(&"sea_storm"), 1.0)
	assert_true(player.stream_paused)
	out.set_loop_level(DANGER.danger_id, 0.0)
	_sail(1.0)
	assert_same(out.loop_player(&"sea_storm"), player)
	assert_false(player.stream_paused, "from where it was, with no quiet before it")


func test_solo_a_rest_waits_too_and_a_last_bar_is_not_brought_back() -> void:
	_at_sea(300.0)
	_sail(3.0)
	assert_eq(_tunes.tune, &"")
	var left_s: float = _tunes.left_s
	out.set_loop_level(DANGER.danger_id, 1.0)
	for i: int in 200:
		_tunes.step(STEP_S)
	assert_eq(_tunes.left_s, left_s, "the quiet before it is still to come")
	out.set_loop_level(DANGER.danger_id, 0.0)
	_sail(left_s + 0.5)
	assert_eq(_tunes.tune, &"sea_day")
	_tunes.left_s = TUNES.sea_least_s - 1.0
	out.set_loop_level(DANGER.danger_id, 1.0)
	_tunes.step(STEP_S)
	assert_eq(_tunes.tune, &"", "it has as good as ended")
	assert_eq(out.loop_target(&"sea_day"), 0.0)
	assert_between(_tunes.left_s, TUNES.sea_rest_s.x, TUNES.sea_rest_s.y, "and its rest begins")


func test_solo_on_land_the_danger_still_ends_the_tune() -> void:
	var vitrola := _vitrola(CrossingRig.make_session(self, 1))
	for i: int in roundi((TUNES.first_rest_s + 30.0) / STEP_S):
		vitrola.step(STEP_S)
	assert_eq(vitrola.tune, &"tune_reef")
	out.set_loop_level(DANGER.danger_id, 1.0)
	vitrola.step(STEP_S)
	assert_eq(vitrola.tune, &"")
	assert_eq(vitrola.left_s, TUNES.after_other_s)


# --- what was after them stays behind -------------------------------------------------------------------------

# A soldier on the island who runs after this player, `tiles` away.
func _chased(session: CoopSession, tiles: float) -> Creature:
	var soldier := Creature.make(GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData)
	soldier.position = session.body(HOST).global_position + Vector2(tiles * TILE, 0.0)
	session.entities.add_child(soldier)
	soldier.set_physics_process(false)
	soldier.state_id = SearchCapture.State.CHASE
	return soldier


func test_solo_who_pushes_off_leaves_the_danger_ashore() -> void:
	var session := CrossingRig.make_session(self, 1)
	_chased(session, 4.0)
	_music = _danger(session)
	_tunes = _vitrola(session)
	for i: int in 100:
		_music.step(STEP_S)
		_tunes.step(STEP_S)
		out.step_loops(STEP_S)
	assert_true(_music.in_danger())
	assert_eq(out.music_target(DANGER.danger_id), DANGER.danger_level)
	_crossing = CrossingRig.launch_on(session, &"raft", [HOST] as Array[int], 100.0, 200.0)
	_sail(STEP_S)
	assert_false(_music.in_danger(), "the island's danger is over as they push off")
	assert_eq(out.music_target(DANGER.danger_id), 0.0)
	assert_eq(_tunes.place, Vitrola.Place.SEA)
	assert_almost_eq(_sail_until(func() -> bool: return _tunes.tune == &"sea_day", 20.0), TUNES.first_rest_s, 0.5, "and the first quiet leads into the sea's tune")


func test_solo_who_lands_leaves_the_shark_at_sea() -> void:
	_at_sea(60.0, [CrossingBeat.create(20.0, K.SHARK_PASS)])
	_sail(20.0 - CrossingTuning.standard().shark_lead_s + 1.0)
	assert_true(_music.in_danger())
	_crossing.finished = true
	_music.step(STEP_S)
	assert_false(_music.in_danger())
	assert_eq(out.music_target(DANGER.danger_id), 0.0)
	_chased(_crossing.session(), 4.0)
	assert_almost_eq(_sail_until(func() -> bool: return _music.in_danger(), 10.0), DANGER.enter_after_s, 0.2, "a soldier who waits for them there is met at once")


func test_solo_push_offs_and_landings_leave_the_turns_as_they_were() -> void:
	_at_sea(300.0)
	_music.begin_with(1)
	var turns: Array[StringName] = [_music.danger_turns.now(), _music.patrol_turns.now()]
	for i: int in 20:
		_crossing.finished = not _crossing.finished
		_music.step(STEP_S)
		assert_eq(_music._at_sea, not _crossing.finished)
		assert_eq([_music.danger_turns.now(), _music.patrol_turns.now()] as Array[StringName], turns)


func test_solo_whoever_joins_the_run_at_sea_starts_calm_and_ashore_a_chase_holds_as_long_as_ever() -> void:
	var state := DangerState.new()
	for i: int in 10:
		state.step(true, STEP_S, DANGER)
	assert_true(state.danger)
	var held_s: float = 0.0
	while state.danger and held_s < 60.0:
		state.step(false, STEP_S, DANGER)
		held_s += STEP_S
	assert_almost_eq(held_s, DANGER.calm_after_s, STEP_S * 2.0, "ashore")
	_at_sea(100.0, [CrossingBeat.create(20.0, K.SHARK_PASS)])
	assert_true(_music._at_sea, "already riding as it is bound")
	assert_eq(out.music_target(DANGER.danger_id), 0.0)


# --- the cutter -------------------------------------------------------------------------------------------------

func _cutter(side: int = CrossingBeat.Side.EAST, at_s: float = SWEEP_AT_S) -> Array[RefCounted]:
	return [CrossingBeat.create(at_s, K.CUTTER, 0, side)] as Array[RefCounted]


# RunSounds for `peer`, whose one-shots go to `into`; it settles as on the host, or for `settle_s`, as on a guest.
func _run_sounds(peer: int, into: Array[StringName], settle_s: float = -1.0) -> RunSounds:
	var service: Node = _service()
	service.clock = func() -> float: return _crossing.elapsed_s
	service.sfx_played.connect(func(id: StringName) -> void: into.append(id))
	var sounds := RunSounds.new()
	sounds.audio = service
	sounds.settle_s = settle_s
	add_child_autofree(sounds)
	sounds.set_process(false)
	sounds.bind(_crossing.session(), peer)
	return sounds


# The raft's paddle on the dark side, held by `body`.
func _paddle_away(body: PlayerBody) -> void:
	var deck := _crossing.deck_rect()
	body.global_position = Vector2(deck.position.x + 4.0, deck.get_center().y)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)


func _asked_march() -> float:
	return out.music_target(_music.patrol_turns.now())


func test_solo_the_march_comes_with_the_cutter_and_a_sigh_when_it_loses_them() -> void:
	_at_sea(300.0, _cutter())
	var sounds := _run_sounds(HOST, said)
	var tuning: CutterTuning = _crossing.cutter.tuning
	var called_at: float = SWEEP_AT_S - tuning.lead_s
	_sail(called_at - 0.5, func() -> void: sounds.step(STEP_S))
	assert_eq(_crossing.cutter.phase(_crossing), CrossingCutter.Phase.AWAY)
	assert_eq(_asked_march(), 0.0, "nothing before its call")
	assert_eq(_tunes.tune, &"sea_day")
	var player: AudioStreamPlayer = out.loop_player(&"sea_day")
	var levels: Array[float] = []
	var step := func() -> void:
		sounds.step(STEP_S)
		if levels.is_empty() or levels.back() != _asked_march():
			levels.append(_asked_march())
	_sail(tuning.lead_s + 0.6, step)
	assert_eq(levels, [0.0, 0.25, 0.5, 0.75, 1.0] as Array[float], "step by step through its call")
	assert_true(out.turn_taken(&"sea_day"), "it has the turn")
	assert_eq(out.music_target(DANGER.danger_id) + out.music_target(DANGER.hunt_id), 0.0, "a patrol is no conga")
	var spotted := func() -> bool: return _crossing.cutter.spotted_at_s >= 0.0
	for i: int in roundi(tuning.sweep_s / STEP_S):
		if spotted.call():
			break
		_sail(STEP_S, step)
	assert_true(spotted.call(), "its light finds them")
	_paddle_away(_crossing.body_of(HOST))
	_sail(tuning.chase_s - 0.5, step)
	assert_eq(_crossing.cutter.phase(_crossing), CrossingCutter.Phase.CHASE)
	assert_eq(_asked_march(), 1.0, "all of it while it chases them")
	assert_eq(said.count(GUARDS.lost_id), 0)
	_sail(1.0, step)
	assert_eq(_crossing.cutter.phase(_crossing), CrossingCutter.Phase.LOST)
	assert_eq(_asked_march(), 0.0, "and none of it the moment it has lost them")
	assert_eq(said.count(GUARDS.lost_id), 1, "one sigh")
	_sail(30.0, step)
	assert_eq(said.count(GUARDS.lost_id), 1, "and no more")
	assert_eq(_asked_march(), 0.0)
	assert_same(out.loop_player(&"sea_day"), player, "the sea's tune went on where it was")
	assert_false(player.stream_paused)


func test_solo_a_pass_that_sees_nobody_has_the_march_and_no_sigh() -> void:
	_at_sea(300.0, _cutter(CrossingBeat.Side.WEST))
	_crossing.tie(HOST)
	var sounds := _run_sounds(HOST, said)
	var most: Array[float] = [0.0]
	_sail(SWEEP_AT_S + _crossing.cutter.tuning.sweep_s + 20.0, func() -> void:
		sounds.step(STEP_S)
		most[0] = maxf(most[0], _asked_march()))
	assert_eq(_crossing.cutter.phase(_crossing), CrossingCutter.Phase.PASSED)
	assert_eq(most[0], 1.0)
	assert_eq(_asked_march(), 0.0)
	assert_eq(said.count(GUARDS.lost_id), 0)


func test_solo_the_ram_has_the_march_to_the_end_and_no_sigh() -> void:
	_at_sea(300.0, _cutter())
	var sounds := _run_sounds(HOST, said)
	var last: Array[float] = [0.0]
	_sail(SWEEP_AT_S + 20.0, func() -> void:
		sounds.step(STEP_S)
		if not _crossing.finished:
			last[0] = _asked_march())
	assert_eq(_crossing.cutter.outcome, CrossingCutter.Outcome.CAUGHT)
	assert_eq(last[0], 1.0)
	assert_eq(_asked_march(), 0.0, "off the raft the crossing's march is over; a patrol ashore has its own")
	assert_eq(said.count(GUARDS.lost_id), 0)


func test_solo_whoever_comes_in_after_it_was_lost_hears_no_sigh() -> void:
	_at_sea(300.0, _cutter())
	_crossing.elapsed_s = SWEEP_AT_S + 8.0
	_crossing.cutter.spotted_at_s = SWEEP_AT_S + 1.0
	_crossing.cutter.outcome = CrossingCutter.Outcome.LOST
	_crossing.cutter.outcome_at_s = SWEEP_AT_S + 6.0
	assert_eq(_crossing.cutter.phase(_crossing), CrossingCutter.Phase.LOST)
	var sounds := _run_sounds(HOST, said)
	_sail(10.0, func() -> void: sounds.step(STEP_S))
	assert_eq(said.count(GUARDS.lost_id), 0)
	assert_eq(_asked_march(), 0.0)


## A guest who comes in as the chase ends has the crossing first and its cutter a moment later: that is no news.
func test_solo_what_still_settles_is_no_sigh() -> void:
	for since_s: float in [0.5, 2.0]:
		_at_sea(300.0, _cutter())
		_crossing.elapsed_s = SWEEP_AT_S + 2.0
		_crossing.cutter.spotted_at_s = SWEEP_AT_S + 1.0
		assert_eq(_crossing.cutter.phase(_crossing), CrossingCutter.Phase.CHASE)
		said.clear()
		var sounds := _run_sounds(HOST, said, RunSounds.CLIENT_SETTLE_S)
		_sail(since_s, func() -> void: sounds.step(STEP_S))
		_crossing.cutter.outcome = CrossingCutter.Outcome.LOST
		_crossing.cutter.outcome_at_s = _crossing.elapsed_s
		_sail(5.0, func() -> void: sounds.step(STEP_S))
		assert_eq(said.count(GUARDS.lost_id), 1 if since_s > RunSounds.CLIENT_SETTLE_S else 0, "lost %.1f s after it was first seen" % since_s)


func test_solo_no_cutter_and_one_that_stayed_in_port_have_no_march() -> void:
	_at_sea(300.0, _cutter(CrossingBeat.CUTTER_IN_PORT, 10.0))
	_sail(20.0, func() -> void: assert_eq(_asked_march(), 0.0))
	assert_eq(DangerMusic.cutter_level(_crossing, DANGER), 0.0)
	_crossing.plan = null
	assert_eq(DangerMusic.cutter_level(_crossing, DANGER), 0.0, "a guest whose plan has not come yet")


## The American cutter (la-avioneta) has a motor and a siren of its own; the march is the same, by turns.
func test_solo_the_american_cutter_has_the_march_too() -> void:
	_at_sea(300.0, _cutter(CrossingBeat.CUTTER_AMERICAN + CrossingBeat.Side.EAST))
	_music.begin_with(1)
	_crossing.tie(HOST)
	_sail(SWEEP_AT_S + 2.0)
	assert_true(_crossing.cutter.tuning.american)
	assert_eq(out.music_target(DANGER.patrol_others[0]), 1.0, "whichever of the two has the turn")
	assert_eq(out.music_target(DANGER.patrol_id), 0.0)


## The cutter's window takes the other beats out of a plan, but for the end of a shark that came just before its call.
func test_solo_a_shark_has_the_conga_over_the_cutters_march() -> void:
	_at_sea(300.0, _cutter() + ([CrossingBeat.create(SWEEP_AT_S + 6.0, K.SHARK_PASS)] as Array[RefCounted]))
	_crossing.tie(HOST)
	_sail(SWEEP_AT_S + 3.0)
	assert_true(_music.in_danger())
	assert_eq(out.music_target(DANGER.danger_id), DANGER.danger_level)
	assert_eq(_asked_march(), 0.0)


# --- with friends in the same session, no network -----------------------------------------------------------------

func test_with_others_each_hears_the_crossing_they_ride() -> void:
	var session := CrossingRig.make_session(self, 3)
	_crossing = CrossingRig.launch_on(session, &"raft", [HOST, TITA] as Array[int], 100.0, 300.0, _cutter())
	var services: Dictionary[int, Node] = {}
	var marches: Dictionary[int, DangerMusic] = {}
	var tunes: Dictionary[int, Vitrola] = {}
	var words: Dictionary[int, Array] = {}
	var listeners: Array[RunSounds] = []
	for peer: int in [HOST, TITA, 3]:
		services[peer] = _service()
		marches[peer] = _danger(session, peer, services[peer])
		tunes[peer] = _vitrola(session, 1, peer, services[peer])
		var into: Array[StringName] = []
		words[peer] = into
		listeners.append(_run_sounds(peer, into))
	var tuning: CutterTuning = _crossing.cutter.tuning
	var loudest: Dictionary[int, float] = {HOST: 0.0, TITA: 0.0, 3: 0.0}
	for i: int in roundi((SWEEP_AT_S + tuning.sweep_s + tuning.chase_s + 10.0) / STEP_S):
		CrossingRig.run(_crossing, STEP_S)
		if _crossing.cutter.spotted_at_s >= 0.0 and _crossing.cutter.outcome == CrossingCutter.Outcome.NONE:
			_paddle_away(_crossing.body_of(HOST))
			_paddle_away(_crossing.body_of(TITA))
		for sounds: RunSounds in listeners:
			sounds.step(STEP_S)
		for peer: int in services:
			marches[peer].step(STEP_S)
			tunes[peer].step(STEP_S)
			services[peer].step_loops(STEP_S)
			loudest[peer] = maxf(loudest[peer], services[peer].music_target(DANGER.patrol_id))
	assert_eq(_crossing.cutter.outcome, CrossingCutter.Outcome.LOST)
	assert_eq(loudest, {HOST: 1.0, TITA: 1.0, 3: 0.0} as Dictionary[int, float], "the two aboard have the march")
	assert_eq([words[HOST].count(GUARDS.lost_id), words[TITA].count(GUARDS.lost_id), words[3].count(GUARDS.lost_id)], [1, 1, 0], "and the sigh")
	assert_eq([tunes[HOST].tune, tunes[TITA].tune], [&"sea_day", &"sea_day"])
	assert_eq(tunes[3].place, Vitrola.Place.ISLAND, "and whoever stayed ashore the island's own")
	# The one ashore watches Tita from now on, and hears with her ears: the sea, and no sigh for what was over before.
	session.watched = _crossing.body_of(TITA)
	for i: int in 30:
		marches[3].step(STEP_S)
		tunes[3].step(STEP_S)
		listeners[2].step(STEP_S)
	assert_eq(tunes[3].place, Vitrola.Place.SEA)
	assert_true(marches[3]._at_sea)
	assert_eq(words[3].count(GUARDS.lost_id), 0)
	session.watched = null


## A crab is ashore beside somebody who stayed, though its player had watched one who sailed (la-mar-con-lo-suyo).
func test_whoever_walks_as_a_crab_has_the_music_of_the_beach_and_nothing_of_a_friends_cutter() -> void:
	var session := CrossingRig.make_session(self, 3)
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	session.body(3).terrain = ground
	_crossing = CrossingRig.launch_on(session, &"raft", [TITA] as Array[int], 100.0, SWEEP_AT_S + 40.0, _cutter())
	session.body(HOST).meters.dead = true
	session.watched = session.body(TITA)
	_music = _danger(session)
	_tunes = _vitrola(session)
	var sounds := _run_sounds(HOST, said)
	assert_eq([_tunes.place, _music._at_sea, sounds.riding()], [Vitrola.Place.SEA, true, _crossing], "a ghost hears with the friend at sea")
	var crabs := Cangrejos.of(session)
	crabs.set_physics_process(false)
	assert_true(crabs.answer(HOST, Cangrejos.Ask.COME, 3))
	crabs.step(0.0)
	assert_true(crabs.has(HOST))
	assert_eq(session.watched, session.body(TITA))
	var most: Dictionary[StringName, float] = {&"march": 0.0, &"motor": 0.0}
	var at_sea_steps: int = 0
	for i: int in 2000:
		if _crossing.cutter.phase(_crossing) == CrossingCutter.Phase.CHASE:
			_paddle_away(_crossing.body_of(TITA))
		_sail(STEP_S)
		sounds.step(STEP_S)
		most[&"march"] = maxf(most[&"march"], _asked_march())
		most[&"motor"] = maxf(most[&"motor"], sounds.audio.loop_target(RunSounds.PATROL_MOTOR))
		if _crossing.finished:
			break
		if _tunes.place != Vitrola.Place.ISLAND or TUNES.sea_day.has(_tunes.tune):
			at_sea_steps += 1
	assert_eq(at_sea_steps, 0, "the beach's own tunes all the while")
	assert_eq([_crossing.finished, _crossing.cutter.outcome], [true, CrossingCutter.Outcome.LOST])
	assert_eq(most, {&"march": 0.0, &"motor": 0.0} as Dictionary[StringName, float], "no boat comes to that beach")
	assert_eq(said, [] as Array[StringName], "nobody calls, nobody sighs and nobody lands there")
	# A real one does have its march, by how far it is from the crab, and so has a chase beside it.
	var crab: Vector2 = EarSpot.at(session, HOST)
	assert_lt(crab.distance_to(session.body(3).global_position), 3.0 * TILE)
	var boat := session.spawn_creature(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData, crab + Vector2(4.0 * TILE, 0.0))
	boat.set_physics_process(false)
	boat.state_id = PatrolRoute.State.LAP
	_music.step(STEP_S)
	assert_eq(_asked_march(), 1.0)
	var soldier := _chased(session, 0.0)
	soldier.global_position = crab + Vector2(4.0 * TILE, 0.0)
	for i: int in 10:
		_music.step(STEP_S)
	assert_true(_music.in_danger())
	assert_eq([out.music_target(DANGER.danger_id), _asked_march()], [DANGER.danger_level, 0.0])
	session.watched = null


# --- the lobby ------------------------------------------------------------------------------------------------------

func _shell() -> GameShell:
	var made := SHELL_SCENE.instantiate() as GameShell
	made.settings_path = settings_path
	made.seed_source = func() -> int: return 7
	add_child_autofree(made)
	return made


func test_the_lobby_has_its_own_and_each_screen_the_one_it_should() -> void:
	var shell := _shell()
	var bank: SoundBank = AudioManager.bank
	assert_eq(bank.lobby_music, &"music_lobby_domino")
	assert_true(bank.shell_music().has(bank.lobby_music), "a run's end leaves it alone")
	assert_eq(bank.entry(bank.lobby_music).turn, 0, "and it takes no part in a run's turns")
	assert_eq(bank.entry(bank.lobby_music).fade_s, bank.entry(bank.title_music).fade_s, "the two cross")
	for flow: GameShell.Flow in GameShell.Flow.values():
		shell.play_shell_music(flow)
		var lobby: bool = flow == GameShell.Flow.LOBBY
		var run: bool = flow == GameShell.Flow.RUN or flow == GameShell.Flow.SUMMARY
		assert_eq(AudioManager.loop_target(bank.lobby_music), 1.0 if lobby else 0.0, "the lobby's in %s" % GameShell.Flow.find_key(flow))
		assert_eq(AudioManager.loop_target(bank.title_music), 0.0 if lobby or run else 1.0, "the title's in %s" % GameShell.Flow.find_key(flow))


func test_a_bank_with_no_lobby_tune_keeps_the_titles() -> void:
	var shell := _shell()
	var bank: SoundBank = AudioManager.bank
	var own: StringName = bank.lobby_music
	bank.lobby_music = &""
	shell.play_shell_music(GameShell.Flow.LOBBY)
	assert_eq(AudioManager.loop_target(bank.title_music), 1.0)
	bank.lobby_music = own


## In and out of the lobby one goes down as the other comes up: never both at once, and never a hole.
func test_the_two_cross() -> void:
	var shell := _shell()
	var bank: SoundBank = AudioManager.bank
	AudioManager.set_process(false)
	AudioManager.step_loops(5.0)
	assert_eq(AudioManager.loop_level(bank.title_music), 1.0)
	for flow: GameShell.Flow in [GameShell.Flow.LOBBY, GameShell.Flow.TITLE]:
		shell.play_shell_music(flow)
		for i: int in roundi(bank.entry(bank.title_music).fade_s / 0.05) + 2:
			AudioManager.step_loops(0.05)
			assert_almost_eq(AudioManager.loop_level(bank.title_music) + AudioManager.loop_level(bank.lobby_music), 1.0, 0.03)
	assert_null(AudioManager.loop_player(bank.lobby_music), "the one that went is let go")


## A run begun alone has no lobby: from the title to its first island and back nobody asks for the lobby's tune.
func test_solo_a_run_alone_never_asks_for_the_lobbys() -> void:
	var asked: Array[StringName] = []
	var note := func(id: StringName, level: float) -> void: if level > 0.0: asked.append(id)
	AudioManager.loop_level_set.connect(note)
	var shell := _shell()
	assert_eq(AudioManager.loop_target(&"music_title"), 1.0)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline")
	assert_eq(AudioManager.loop_target(&"music_title"), 0.0)
	await wait_physics_frames(5)
	shell.session.body(HOST).meters.dead = true
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 10.0)
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	shell.back_to_title()
	await wait_physics_frames(2)
	AudioManager.loop_level_set.disconnect(note)
	assert_eq(AudioManager.loop_target(&"music_title"), 1.0)
	assert_false(asked.has(&"music_lobby_domino"), "%s" % [asked])
	assert_true(asked.has(&"music_title"))


## The bank reads the lobby's tune while the title shows, right after the title's own: it is one press away.
func test_the_lobbys_is_read_before_it_is_asked_for() -> void:
	var bank := ResourceLoader.load(SoundBank.STANDARD_PATH, "", ResourceLoader.CACHE_MODE_IGNORE_DEEP) as SoundBank
	var order: PackedStringArray = SoundWarmer.new(bank).paths()
	assert_eq(order.slice(0, 2), PackedStringArray([bank.entry(bank.title_music).file, bank.entry(bank.lobby_music).file]))
	assert_eq(order.count(bank.entry(bank.lobby_music).file), 1)

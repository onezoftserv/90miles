extends GutTest
## que-la-musica-respire (audio "A landing says one thing at a time", "A tune at a time, with quiet between", "The march
## and the conga go on where they were", "A danger that is far eases", "The patrol layer follows the boat in steps",
## "Loudhailer") with exactly 1 player, offline, on the real sandbar with its patrol boat, whose state the test sets;
## then, in the same session with no network, with others. Sound only: nothing here is read by the simulation.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const GUARDS: GuardSoundTuning = preload("res://resources/guard_sounds.tres")
const DANGER: DangerMusicTuning = preload("res://resources/danger_music_tuning.tres")
const TUNES: VitrolaTuning = preload("res://resources/vitrola_tuning.tres")
const TILE: float = 16.0
const STEP_S: float = 0.1
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const NONE: Array[StringName] = []
## What the patrol's calls are told with; the surf, the thunder and the bag are other tests'.
const WORDS: Array[StringName] = [&"patrol_alert", &"patrol_calm", &"sea_open", &"sea_shut", &"rowed_off"]
## What a landing says; and what is listened for: the page it writes in the libreta too.
const LANDING: Array[StringName] = [&"arrival", &"act_change", &"skill_up"]
const LANDING_AND_PAGE: Array[StringName] = [&"arrival", &"act_change", &"skill_up", &"fresh_page"]
const FAR_TILES: float = 60.0


## A crossing this player rides, for whoever only asks whether they do.
class FakeCrossing extends Crossing:
	func peers() -> Array[int]:
		return [CoopSession.HOST_ID] as Array[int]

	func rider_state(_peer_id: int) -> Rider:
		return Rider.ABOARD


## Stands in for the AudioManager: what was asked for, and what the player was looking at when it was.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var only: Array[StringName] = []
	var shots: Array[StringName] = []
	## Beside each shot: whether the landing's screen hid the picture, and how long the act's name had been read.
	var dark: Array[bool] = []
	var act_s: Array[float] = []
	var shell: GameShell = null

	func play_sfx(id: StringName, _db: float = 0.0, _take: int = -1, _guard: StringName = &"") -> void:
		if not only.has(id):
			return
		shots.append(id)
		dark.append(shell != null and shell.fade.is_busy())
		act_s.append(shell.hud.journey_row.announced_s() if shell != null and is_instance_valid(shell.hud) else 0.0)

	func play_sfx_at(id: StringName, _db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		play_sfx(id)

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		pass


var settings_path: String = UserTmp.path("test_que_la_musica_respire.cfg")
var shell: GameShell
var session: CoopSession
var me: PlayerBody
var boat: Creature
var ear: Ear
## An AudioManager of the test's own, stepped by hand.
var out: Node
var by_hand: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.reset_guard()
	by_hand.clear()
	AudioManager.sfx_played.connect(_on_service)
	ear = Ear.new()
	add_child_autofree(ear)
	out = MANAGER_SCRIPT.new()
	add_child_autofree(out)
	out.set_process(false)


func after_each() -> void:
	AudioManager.sfx_played.disconnect(_on_service)
	AudioManager.stop_loops()
	Engine.time_scale = 1.0
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# What the shell's own screens asked of the service, beside the run's listeners.
func _on_service(id: StringName) -> void:
	by_hand.append(id)


func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	assert_true(session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline")
	me = _hold(HOST)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(240.0)
	await wait_physics_frames(3)
	me.set_physics_process(false)
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null:
			creature.set_physics_process(false)
			if creature.is_patrol():
				boat = creature
			else:
				creature.state_id = 0
	_put_boat(boat, PatrolRoute.State.AWAY, FAR_TILES)


func _hold(peer: int) -> PlayerBody:
	var body := session.body(peer)
	body.player_input.enabled = false
	body.auto_advance = false
	return body


func _put_boat(which: Creature, state: PatrolRoute.State, tiles: float) -> void:
	which.state_id = state
	which.squad_state = PatrolRoute.Squad.NONE
	which.position = me.global_position + Vector2(tiles * TILE, 0.0)


func _friend(peer: int, tiles: float) -> PlayerBody:
	session._add_player(peer)
	var body := _hold(peer)
	body.set_physics_process(false)
	body.position = me.position + Vector2(tiles * TILE, 0.0)
	return body


# One more creature of `id`, held, `tiles` east of the player.
func _add(id: StringName, tiles: float, state: int) -> Creature:
	var made := Creature.make(GameState.content.get_entry(&"creatures", id) as CreatureData)
	made.position = me.global_position + Vector2(tiles * TILE, 0.0)
	session.entities.add_child(made)
	made.set_physics_process(false)
	made.state_id = state
	return made


func _heard() -> Array[StringName]:
	var list: Array[StringName] = ear.shots.duplicate()
	ear.shots.clear()
	ear.dark.clear()
	ear.act_s.clear()
	return list


# --- the data -------------------------------------------------------------------------------------

func test_the_numbers_are_sound_and_bad_ones_are_named() -> void:
	assert_eq(ALARMS.problems() + DANGER.problems() + TUNES.problems(out.bank) + GUARDS.problems(), PackedStringArray())
	var alarms := ALARMS.duplicate() as AlarmSoundTuning
	alarms.skill_after_act_s = JourneyRow.ACT_SHOW_S
	assert_string_contains("\n".join(alarms.problems()), "a level is told while the name of the act is still up")
	var danger := DANGER.duplicate() as DangerMusicTuning
	danger.patrol_hold_s = -1.0
	danger.ease_beyond_tiles = danger.disengage_tiles - 1.0
	danger.ease_level = 0.0
	var found: String = "\n".join(danger.problems())
	for words: String in ["patrol_hold_s", "ease_beyond_tiles", "ease_level"]:
		assert_string_contains(found, words)
	var tunes := TUNES.duplicate() as VitrolaTuning
	tunes.heard_after_s = -1.0
	assert_string_contains("\n".join(tunes.problems(out.bank)), "heard_after_s")
	assert_eq(DANGER.patrol_first_s(20.0), 7.5, "how far into a warning the march begins")
	danger.patrol_horizon_level = danger.patrol_first_level()
	assert_eq(danger.patrol_first_s(20.0), INF, "one so soft that the warning is never heard")
	assert_gte(DANGER.danger_level * DANGER.ease_level, out.bank.turn_level, "a danger played softer still has the turn")


## The Vitrola counts how long a tune is, and a bed or a motor has no first bar to miss.
# 2026-12-23, change otra-conga: the danger and the march have a second tune each, and people who look one of their own.
# 2026-12-27: and the test has a name that says so.
func test_only_the_tunes_of_the_danger_and_of_the_patrol_keep_their_place() -> void:
	var kept: Array[StringName] = []
	for sound: SoundData in out.bank.entries:
		if sound.keeps_place_s > 0.0:
			kept.append(sound.id)
			assert_true(sound.loop, "%s goes round" % sound.id)
	assert_eq(kept, DANGER.danger_tunes() + ([DANGER.hunt_id] as Array[StringName]) + DANGER.patrol_tunes())


func test_the_loudhailer_does_not_say_the_same_twice() -> void:
	var now: Array[float] = [0.0]
	out.clock = func() -> float: return now[0]
	var seen: Array[AudioStream] = []
	# The cutter's five lines on one pass, three seconds apart.
	for i: int in 5:
		now[0] += 3.0
		out.play_sfx(&"loudhailer")
		var said: AudioStream = (out.last_voice() as AudioStreamPlayer).stream
		assert_true(seen.is_empty() or said != seen.back(), "not what it just said")
		seen.append(said)
	assert_eq(out.bank.entry(&"loudhailer").take_count(), 2)


# --- a score that keeps its place -------------------------------------------------------------------

func _step_loops(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		out.step_loops(STEP_S)


func test_solo_a_score_away_for_less_than_a_minute_goes_on_where_it_was() -> void:
	# 2026-12-23, change otra-conga: every one of them, now that there are five.
	for id: StringName in DANGER.patrol_tunes() + DANGER.danger_tunes() + ([DANGER.hunt_id] as Array[StringName]):
		var fade_s: float = out.bank.entry(id).fade_s
		out.set_loop_level(id, 1.0)
		_step_loops(5.0)
		var player: AudioStreamPlayer = out.loop_player(id)
		out.set_loop_level(id, 0.0)
		_step_loops(fade_s + 0.2)
		assert_false(out.loop_playing(id), "%s is not heard any more" % id)
		assert_false(out.playing_loops().has(id))
		assert_true(player.stream_paused, "and stands where it was")
		assert_false(out.turn_taken(&"tune_reef"), "nobody waits for it")
		_step_loops(40.0)
		out.set_loop_level(id, 0.5)
		_step_loops(1.0)
		assert_same(out.loop_player(id), player, "%s: the same playing, not another from the first bar" % id)
		assert_true(out.loop_playing(id))
		assert_false(player.stream_paused)
		assert_gt(out.loop_level(id), 0.0)
		out.set_loop_level(id, 0.0)
		_step_loops(fade_s + 90.0)
		assert_null(out.loop_player(id), "after a minute and a half it is another day")
		out.set_loop_level(id, 1.0)
		_step_loops(0.5)
		assert_not_null(out.loop_player(id))
		out.stop_loops()


func test_a_run_that_ends_keeps_nobodys_place() -> void:
	for stop: StringName in [&"stop_loops", &"stop_run_loops"]:
		out.set_loop_level(DANGER.patrol_id, 1.0)
		_step_loops(3.0)
		out.set_loop_level(DANGER.patrol_id, 0.0)
		_step_loops(5.0)
		assert_not_null(out.loop_player(DANGER.patrol_id))
		out.call(stop)
		assert_null(out.loop_player(DANGER.patrol_id), "%s drops it" % stop)
		assert_eq(out.get_children().filter(func(node: Node) -> bool: return node.name.begins_with("Loop_")).size(), 0)


func test_a_tune_that_stops_is_over() -> void:
	out.set_loop_level(&"tune_reef", 1.0)
	_step_loops(5.0)
	out.set_loop_level(&"tune_reef", 0.0)
	_step_loops(out.bank.entry(&"tune_reef").fade_s + 0.2)
	assert_null(out.loop_player(&"tune_reef"), "the next one starts from its first bar")


# --- the march and the conga ------------------------------------------------------------------------

func _listen_to_danger(peer: int = HOST) -> DangerMusic:
	var music := DangerMusic.new()
	music.audio = out if peer == HOST else MANAGER_SCRIPT.new()
	if peer != HOST:
		add_child_autofree(music.audio)
		music.audio.set_process(false)
	add_child_autofree(music)
	music.set_process(false)
	music.bind(session, peer)
	# 2026-12-23, change otra-conga: two tunes by turns, and the dice say which begins.
	music.begin_with(0)
	return music


# The level asked of the danger's tune, whichever of them it is by now (otra-conga).
func _danger(music: DangerMusic) -> float:
	return music.audio.music_target(music.danger_turns.now())


# `seconds` of the danger's music and of the service under it, on the boat's clock too.
func _march(music: DangerMusic, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		boat.route_t += STEP_S
		music.step(STEP_S)
		out.step_loops(STEP_S)


func test_solo_a_boat_that_comes_and_goes_is_one_march() -> void:
	await _start()
	var music := _listen_to_danger()
	var asked: Array[float] = []
	out.music_level_set.connect(func(id: StringName, level: float) -> void: if id == DANGER.patrol_id: asked.append(level))
	_put_boat(boat, PatrolRoute.State.LAP, 14.0)
	_march(music, 3.0)
	var player: AudioStreamPlayer = out.loop_player(DANGER.patrol_id)
	assert_gt(out.music_target(DANGER.patrol_id), 1.0 / DANGER.patrol_steps)
	# Its lap takes it out of reach and back in a few seconds.
	boat.route_t = _nearing_s()
	_put_boat(boat, PatrolRoute.State.LAP, FAR_TILES)
	_march(music, DANGER.patrol_hold_s - 2.0)
	assert_eq(out.music_target(DANGER.patrol_id), 1.0 / DANGER.patrol_steps, "out of reach for ten seconds, at its lowest")
	_put_boat(boat, PatrolRoute.State.LAP, 14.0)
	_march(music, 3.0)
	assert_same(out.loop_player(DANGER.patrol_id), player)
	assert_false(asked.has(0.0), "one entry: %s" % [asked])
	# One that does not come after all: it is not waited for longer than that.
	_put_boat(boat, PatrolRoute.State.LAP, FAR_TILES)
	_march(music, DANGER.patrol_hold_s + 0.5)
	assert_eq(out.music_target(DANGER.patrol_id), 0.0)


func test_solo_a_march_ends_with_the_boat_that_is_gone_for_a_while() -> void:
	await _start()
	var music := _listen_to_danger()
	_put_boat(boat, PatrolRoute.State.LAP, 14.0)
	_march(music, 10.0)
	var player: AudioStreamPlayer = out.loop_player(DANGER.patrol_id)
	boat.route_t = _far_s()
	_put_boat(boat, PatrolRoute.State.LAP, FAR_TILES)
	_march(music, STEP_S)
	assert_eq(out.music_target(DANGER.patrol_id), 0.0, "nothing holds it")
	# Back after forty seconds: from its place. After ninety: from the top.
	_march(music, 40.0)
	assert_false(out.loop_playing(DANGER.patrol_id))
	_put_boat(boat, PatrolRoute.State.LAP, 14.0)
	_march(music, 3.0)
	assert_same(out.loop_player(DANGER.patrol_id), player, "forty seconds later it goes on")
	boat.route_t = 60.0 + boat.data.patrol.horizon_warning_s
	_put_boat(boat, PatrolRoute.State.AWAY, FAR_TILES)
	_march(music, 55.0)
	assert_same(out.loop_player(DANGER.patrol_id), player)
	_march(music, 35.0)
	assert_null(out.loop_player(DANGER.patrol_id), "a minute and a half later it starts again")


## Two boats: the march of one goes on into the other's warning if that is heard within seconds, and not if it is later.
func test_solo_one_boat_takes_the_march_from_another() -> void:
	await _start()
	var other := _add(&"patrol_boat", FAR_TILES, PatrolRoute.State.AWAY)
	var patrol: PatrolData = other.data.patrol
	var rise_s: float = DANGER.patrol_first_s(patrol.horizon_warning_s)
	for case: Array in [
		[PatrolRoute.State.AWAY, patrol.route_period_s - (DANGER.patrol_hold_s - rise_s) + 1.0, true, "about to come up"],
		[PatrolRoute.State.AWAY, patrol.route_period_s - (DANGER.patrol_hold_s - rise_s) - 1.0, false, "heard a second too late"],
		[PatrolRoute.State.HORIZON, 0.5, true, "come up already"],
		[PatrolRoute.State.DOCKED, 0.5, false, "its clock stands"],
		[PatrolRoute.State.AWAY, 0.0, false, "kept in port: nobody knows for how long"],
		[PatrolRoute.State.AWAY, 50.0, false, "sent to port in the middle of its lap"],
	]:
		var music := _listen_to_danger()
		other.state_id = PatrolRoute.State.AWAY
		other.route_t = 100.0
		_put_boat(boat, PatrolRoute.State.LAP, 14.0)
		boat.route_t = _far_s()
		_march(music, 1.0)
		_put_boat(boat, PatrolRoute.State.LAP, FAR_TILES)
		other.state_id = case[0]
		other.route_t = case[1]
		_march(music, STEP_S)
		assert_eq(out.music_target(DANGER.patrol_id) > 0.0, case[2], case[3])
		music.free()


## A march held for a boat that comes back is held ashore only, for whoever lives.
func test_solo_whoever_leaves_or_dies_takes_no_march_along() -> void:
	await _start()
	var music := _listen_to_danger()
	var crossing := FakeCrossing.new()
	for goes: String in ["dies", "pushes off"]:
		_put_boat(boat, PatrolRoute.State.LAP, 6.0)
		_march(music, 1.0)
		assert_eq(out.music_target(DANGER.patrol_id), 1.0)
		boat.route_t = _nearing_s()
		_put_boat(boat, PatrolRoute.State.LAP, FAR_TILES)
		_march(music, 1.0)
		assert_eq(out.music_target(DANGER.patrol_id), 1.0 / DANGER.patrol_steps, "held for a boat that is back in seconds")
		if goes == "dies":
			me.meters.dead = true
		else:
			session.add_child(crossing)
		music.step(STEP_S)
		assert_eq(out.music_target(DANGER.patrol_id), 0.0, "whoever %s hears none, at once" % goes)
		me.meters.dead = false
	crossing.free()


func test_solo_the_conga_keeps_its_place_under_a_short_calm() -> void:
	await _start()
	var music := _listen_to_danger()
	_put_boat(boat, PatrolRoute.State.CHASE, 8.0)
	_march(music, 12.0)
	var player: AudioStreamPlayer = out.loop_player(DANGER.danger_id)
	_put_boat(boat, PatrolRoute.State.AWAY, FAR_TILES)
	_march(music, DANGER.calm_after_s + 30.0)
	assert_eq(out.music_target(DANGER.danger_id), 0.0)
	assert_false(out.loop_playing(DANGER.danger_id))
	_put_boat(boat, PatrolRoute.State.CHASE, 8.0)
	_march(music, 3.0)
	assert_same(out.loop_player(DANGER.danger_id), player, "the same chase goes on")


# 2026-12-23, change otra-conga: a raid in place of a soldier who looks for somebody, who is heard on tiptoe now and does
# not ease (test_otra_conga_solo.gd); and the danger's tune is whichever has the turn.
func test_solo_a_raid_far_off_eases_and_comes_back_when_it_is_near() -> void:
	await _start()
	var music := _listen_to_danger()
	var raider := _add(&"raid_crab", 30.0, NightRaid.State.MARCH)
	assert_eq(music.threat_kind(), DangerMusic.Threat.FAR)
	_march(music, DANGER.ease_after_s)
	assert_eq(_danger(music), DANGER.danger_level, "in full for as long as it may be news")
	_march(music, DANGER.ease_over_s * 0.5 + 0.5)
	assert_between(_danger(music), DANGER.danger_level * DANGER.ease_level + 0.01, DANGER.danger_level - 0.01, "down little by little")
	_march(music, 120.0)
	assert_almost_eq(_danger(music), DANGER.danger_level * DANGER.ease_level, 0.0001, "and no lower")
	assert_true(music.in_danger())
	assert_true(out.turn_taken(&"tune_reef"), "no calm tune over it")
	raider.position = me.global_position + Vector2((DANGER.ease_beyond_tiles - 1.0) * TILE, 0.0)
	music.step(STEP_S)
	assert_eq(music.threat_kind(), DangerMusic.Threat.NEAR)
	assert_eq(_danger(music), DANGER.danger_level, "at once")
	# Gone off again, it has to be far for as long once more.
	raider.position = me.global_position + Vector2(30.0 * TILE, 0.0)
	_march(music, DANGER.ease_after_s - 1.0)
	assert_eq(_danger(music), DANGER.danger_level)
	_march(music, DANGER.ease_over_s + 2.0)
	assert_almost_eq(_danger(music), DANGER.danger_level * DANGER.ease_level, 0.0001)
	# Whatever bites is near, and a new danger after a calm begins in full.
	var crab := _add(&"land_crab", 2.0, 0)
	crab.state_id = crab.brain.names().find(&"CHASE")
	music.step(STEP_S)
	assert_eq(_danger(music), DANGER.danger_level)
	crab.state_id = 0
	raider.state_id = NightRaid.State.RETREAT
	_march(music, DANGER.calm_after_s + DANGER.min_calm_s + 1.0)
	assert_eq(_danger(music), 0.0)
	raider.state_id = NightRaid.State.MARCH
	_march(music, 1.0)
	assert_eq(_danger(music), DANGER.danger_level)


## The same raider is beside one and far from the other: each hears their own danger.
# 2026-12-23, change otra-conga: a raider and not a soldier who looks, as above.
func test_with_a_friend_each_hears_how_near_it_is_to_them() -> void:
	await _start()
	var tita := _friend(TITA, 30.0)
	var mine := _listen_to_danger()
	var hers := _listen_to_danger(TITA)
	var raider := _add(&"raid_crab", 28.0, NightRaid.State.MARCH)
	assert_lt(raider.global_position.distance_to(tita.global_position), 5.0 * TILE)
	for i: int in roundi((DANGER.ease_after_s + DANGER.ease_over_s + 2.0) / STEP_S):
		mine.step(STEP_S)
		hers.step(STEP_S)
	assert_almost_eq(_danger(mine), DANGER.danger_level * DANGER.ease_level, 0.0001)
	assert_eq(_danger(hers), DANGER.danger_level, "whoever has it beside them hears it whole")


# --- the calm tune and the boats ----------------------------------------------------------------------

## What the boats and the tunes did, second by second.
class Evening:
	## Each tune: [id, begun at, seconds heard, whether it came to its end].
	var tunes: Array[Array] = []
	## When the march began.
	var marches: Array[float] = []


func _tunes(night: bool = false, weather: StringName = &"calm") -> Vitrola:
	var vitrola := Vitrola.new()
	vitrola.audio = out
	vitrola.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.NIGHT if night else DataEnums.DayPhase.DAY
	vitrola.weather_source = func() -> StringName: return weather
	vitrola.family_source = func() -> int: return DataEnums.ChainFamily.SANDBAR
	add_child_autofree(vitrola)
	vitrola.set_process(false)
	vitrola.bind(session, HOST)
	vitrola.seed_dice(9)
	return vitrola


# Where `lap_s` seconds of its lap leave the boat, in tiles from the player.
func _tiles_at(lap_s: float) -> float:
	return boat.view().loop.pose_px(lap_s).distance_to(me.global_position) / TILE


# The second of the lap, counted on the boat's clock, that `wanted` picks; -1 for none.
func _clock_when(wanted: Callable) -> float:
	for lap_s: int in roundi(boat.data.patrol.route_lap_s):
		if wanted.call(float(lap_s)):
			return boat.data.patrol.horizon_warning_s + lap_s
	return -1.0


# Seconds of the clock at which the boat is out of earshot and its lap brings it back within half of `heard_after_s`.
func _nearing_s() -> float:
	return _clock_when(func(lap_s: float) -> bool: return _tiles_at(lap_s) > DANGER.patrol_far_tiles + 1.0 and _tiles_at(lap_s + TUNES.heard_after_s * 0.5) < DANGER.patrol_first_tiles())


# And at which it is out of earshot for the next half a minute.
func _far_s() -> float:
	return _clock_when(func(lap_s: float) -> bool: return range(0, 30, 2).all(func(on: int) -> bool: return _tiles_at(lap_s + on) > DANGER.patrol_far_tiles))


# `seconds` of an island whose `boats` go round it, evenly spaced, the first on the horizon as it begins, at the
# vigilance they have.
func _evening(boats: Array[Creature], seconds: float, vitrola: Vitrola) -> Evening:
	var patrol: PatrolData = boat.data.patrol
	var period_s: float = patrol.vigil_period_s(boat.vigilance)
	var sail := func(now_s: float) -> void:
		for k: int in boats.size():
			var clock: float = fposmod(now_s - period_s * k / boats.size(), period_s)
			boats[k].vigilance = boat.vigilance
			boats[k].route_t = clock
			boats[k].position = boat.view().loop.pose_px(clampf(clock - patrol.horizon_warning_s, 0.0, patrol.route_lap_s))
			match PatrolLoop.phase_at(clock, period_s, patrol.horizon_warning_s, patrol.route_lap_s):
				PatrolLoop.Phase.HORIZON:
					boats[k].state_id = PatrolRoute.State.HORIZON
				PatrolLoop.Phase.LAP:
					boats[k].state_id = PatrolRoute.State.LAP
				PatrolLoop.Phase.AWAY:
					boats[k].state_id = PatrolRoute.State.AWAY
	return _listen(seconds, vitrola, sail)


# What is heard in `seconds`, with `sail` moving the boats.
func _listen(seconds: float, vitrola: Vitrola, sail: Callable) -> Evening:
	var evening := Evening.new()
	var music := _listen_to_danger()
	var marching: bool = false
	var playing: StringName = &""
	for i: int in roundi(seconds / STEP_S):
		var now_s: float = i * STEP_S
		sail.call(now_s)
		music.step(STEP_S)
		vitrola.step(STEP_S)
		out.step_loops(STEP_S)
		# 2026-12-23, change otra-conga: either march.
		var march: bool = DANGER.patrol_tunes().any(func(id: StringName) -> bool: return out.music_target(id) > 0.0)
		if march and not marching:
			evening.marches.append(now_s)
		marching = march
		if vitrola.tune != playing:
			if not playing.is_empty():
				evening.tunes.back()[2] = now_s - evening.tunes.back()[1]
				evening.tunes.back()[3] = not march
			playing = vitrola.tune
			if not playing.is_empty():
				evening.tunes.append([playing, now_s, 0.0, false])
	music.free()
	out.stop_loops()
	return evening


func test_solo_the_first_island_opens_with_the_march_and_then_its_own_tune_whole() -> void:
	await _start()
	assert_eq(PatrolForecast.boats_of(session).size(), 1, "the sandbar's one boat")
	me.global_position = Objective.launch_point(session)
	var evening: Evening = _evening([boat] as Array[Creature], 600.0, _tunes())
	assert_gt(evening.tunes.size(), 2)
	assert_gt(evening.tunes[0][1], evening.marches[0], "no tune before the first march")
	assert_eq(evening.tunes[0][0], &"tune_sandbar", "the island's own is the first one heard")
	assert_true(evening.tunes[0][3], "whole, by the raft")
	_all_worth_it(evening)


# Every tune came to its end or was long enough to be heard; the last one, still playing, does not count.
func _all_worth_it(evening: Evening) -> void:
	for tune: Array in evening.tunes:
		assert_true(tune[3] or tune[2] == 0.0 or tune[2] >= TUNES.heard_after_s, "%s was worth beginning: %.0f s" % [tune[0], tune[2]])


## Boats that come more often, because there are more of them or because the party has stayed for long, leave less room:
## what there is of it is used, and nothing is begun to be cut.
func test_solo_a_tune_comes_wherever_there_is_room_to_hear_it() -> void:
	await _start()
	var beach: Vector2 = me.global_position
	var raft: Vector2 = Objective.launch_point(session)
	var boats: Array[Creature] = [boat, _add(&"patrol_boat", FAR_TILES, PatrolRoute.State.AWAY), _add(&"patrol_boat", FAR_TILES, PatrolRoute.State.AWAY)]
	for case: Array in [
		[raft, 1, 1, 2, "beside the raft, after five minutes there"],
		[raft, 1, 2, 2, "beside the raft, after seven"],
		[beach, 1, 2, 2, "on the beach, after seven"],
		[beach, 2, 0, 2, "on the beach, with two boats"],
		[beach, 2, 1, 2, "the same after five minutes"],
		[raft, 2, 0, 0, "beside the raft two boats leave a quarter of a minute"],
		[beach, 3, 0, 0, "and three hardly any anywhere"],
	]:
		me.global_position = case[0]
		boat.vigilance = case[2]
		var here: Array[Creature] = boats.slice(0, case[1])
		for other: Creature in boats.slice(case[1]):
			other.state_id = PatrolRoute.State.DOCKED
			other.position = me.global_position + Vector2(FAR_TILES * TILE, 0.0)
		var vitrola := _tunes()
		var evening: Evening = _evening(here, 400.0, vitrola)
		if case[3] > 0:
			assert_gte(evening.tunes.size(), int(case[3]), "%s: %s" % [case[4], evening.tunes])
		else:
			assert_eq(evening.tunes, [] as Array[Array], case[4])
		_all_worth_it(evening)
		vitrola.free()
		# One frame for each: after one that lasted for seconds the engine takes many more over the next.
		await wait_process_frames(1)


func test_solo_a_night_that_falls_with_a_boat_on_the_horizon_sings_after_its_march() -> void:
	await _start()
	me.global_position = Objective.launch_point(session)
	var vitrola := _tunes()
	boat.state_id = PatrolRoute.State.DOCKED
	for i: int in roundi((TUNES.first_rest_s + 1.0) / STEP_S):
		vitrola.step(STEP_S)
	assert_eq(vitrola.tune, &"tune_sandbar", "the day's")
	vitrola.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.NIGHT
	var evening: Evening = _evening([boat] as Array[Creature], 170.0, vitrola)
	assert_eq(evening.tunes.size(), 1, "one song: %s" % [evening.tunes])
	assert_true(TUNES.night.has(evening.tunes[0][0]), "the night's")
	assert_gt(evening.tunes[0][1], evening.marches[0] + TUNES.after_other_s, "after the march and a breath")


## The boats' own clocks: out of a squall the second one waits in port for half a round, and nothing says for how long.
func test_solo_after_a_squall_it_waits_for_the_boat_still_in_port() -> void:
	await _start()
	me.global_position = Vector2(43.5, 57.5) * TILE
	var boats: Array[Creature] = [boat, _add(&"patrol_boat", FAR_TILES, PatrolRoute.State.AWAY)]
	var patrol: PatrolData = boat.data.patrol
	for k: int in 2:
		boats[k].world = boat.world
		(boats[k].brain as PatrolRoute).set_member(boats[k], k, 2)
		(boats[k].brain as PatrolRoute).set_clock(patrol.horizon_warning_s + 50.0)
		boats[k].advance(0.0)
		assert_eq(boats[k].state_id, PatrolRoute.State.LAP)
	boat.world.weather_override = GameState.content.get_entry(&"weather", &"squall") as WeatherData
	for each: Creature in boats:
		each.advance(STEP_S)
		assert_true(PatrolForecast.is_kept_in(each), "in port")
	boat.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	var vitrola := _tunes()
	# How long the second one was in port, and how much of that nothing else was in a tune's way.
	var waited: Array[float] = [0.0, 0.0]
	var evening: Evening = _listen(120.0, vitrola, func(_now_s: float) -> void:
		for each: Creature in boats:
			each.advance(STEP_S)
		if PatrolForecast.is_kept_in(boats[1]):
			waited[0] += STEP_S
			if vitrola.left_s <= STEP_S and not DangerMusic.march_due([boats[0]] as Array[Node], me.global_position, TUNES.heard_after_s, DANGER):
				waited[1] += STEP_S)
	boat.world.weather_override = null
	assert_almost_eq(waited[0], patrol.route_period_s / 2.0, 1.0, "it waits for its turn")
	assert_between(waited[1], 0.5, TUNES.heard_after_s, "only the boat in port held a tune back")
	assert_eq(evening.tunes, [] as Array[Array], "none is begun for it to cut")
	assert_gt(evening.marches.back(), waited[0], "until its own march comes")


func test_solo_it_waits_for_the_boat_that_is_coming_and_for_no_other() -> void:
	await _start()
	var vitrola := _tunes()
	var period: float = boat.data.patrol.route_period_s
	var far_s: float = _far_s()
	var nearing_s: float = _nearing_s()
	assert_true(far_s > 0.0 and nearing_s > 0.0, "the loop goes by, and goes away: %s %s" % [far_s, nearing_s])
	var begins := func(which: Vitrola) -> bool:
		which.place = Vitrola.Place.NOWHERE
		which.tune = &""
		for i: int in roundi((TUNES.first_rest_s + 1.0) / STEP_S):
			which.step(STEP_S)
		var begun: bool = not which.tune.is_empty()
		which._stop()
		return begun
	# How long before it comes over the horizon its march is worth waiting for.
	var before_s: float = TUNES.heard_after_s - DANGER.patrol_first_s(boat.data.patrol.horizon_warning_s)
	for case: Array in [
		[PatrolRoute.State.AWAY, period - before_s * 0.5 - TUNES.first_rest_s, false, "about to come"],
		[PatrolRoute.State.AWAY, 0.0, false, "kept in port by a squall: at any moment"],
		[PatrolRoute.State.AWAY, 45.0, false, "the same for a guest, whose clock of it runs on"],
		[PatrolRoute.State.HORIZON, 1.0, false, "on the horizon"],
		[PatrolRoute.State.LAP, period - before_s * 0.5 - TUNES.first_rest_s, false, "a long lap, and round again"],
		[PatrolRoute.State.LAP, far_s, true, "here already, far off, and it stays there"],
		[PatrolRoute.State.LAP, nearing_s, false, "out of earshot, and on its way here"],
		[PatrolRoute.State.AWAY, period - before_s - 1.0, true, "time to hear one"],
		[PatrolRoute.State.DOCKED, 1.0, true, "its clock stands"],
		[PatrolRoute.State.ANCHORED, period - 1.0, true, "at anchor"],
	]:
		boat.state_id = case[0]
		boat.route_t = case[1]
		assert_eq(begins.call(vitrola), case[2], case[3])
	boat.state_id = PatrolRoute.State.AWAY
	boat.route_t = period - before_s * 0.5
	assert_false(begins.call(_tunes(true)), "at night the same")
	assert_true(begins.call(_tunes(false, &"squall")), "a squall sends the boats to port")
	# A party that sleeps runs the boats six times as fast and hears the tunes at their own pace.
	boat.route_t = period - TUNES.heard_after_s * 2.5
	assert_true(begins.call(vitrola))
	Engine.time_scale = 6.0
	assert_false(begins.call(vitrola), "a night slept fast brings it sooner")
	Engine.time_scale = 1.0
	# The jet-ski keeps hours of its own, and no rounds to count on.
	assert_eq(PatrolForecast.seconds_to_horizon(_add(&"jet_ski", FAR_TILES, PatrolRoute.State.HORIZON)), PatrolForecast.NONE)
	assert_eq(PatrolForecast.seconds_to_horizon(me), PatrolForecast.NONE, "a player is no boat")
	boat.state_id = PatrolRoute.State.LAP
	boat.route_t = nearing_s
	var reach_s: float = PatrolForecast.seconds_to_reach(boat, me.global_position, DANGER.patrol_far_tiles, TUNES.heard_after_s)
	assert_between(reach_s, 1.0, TUNES.heard_after_s, "how long it takes to come")
	assert_eq(PatrolForecast.seconds_to_reach(boat, me.global_position, DANGER.patrol_far_tiles, reach_s - PatrolForecast.LOOK_EVERY_S), PatrolForecast.NONE, "nobody looks farther than asked")
	boat.route_t = nearing_s + reach_s
	assert_eq(PatrolForecast.seconds_to_reach(boat, me.global_position, DANGER.patrol_far_tiles, 0.0), 0.0, "there now")
	boat.state_id = PatrolRoute.State.AWAY
	assert_eq(PatrolForecast.seconds_to_reach(boat, me.global_position, DANGER.patrol_far_tiles, 60.0), PatrolForecast.NONE, "on no lap")


func test_solo_a_tune_cut_in_its_first_bars_comes_again() -> void:
	await _start()
	var vitrola := _tunes()
	boat.route_t = 1.0
	boat.state_id = PatrolRoute.State.DOCKED
	for case: Array in [[3.0, true], [TUNES.heard_after_s + 5.0, false]]:
		var before: StringName = vitrola.next_tune() if vitrola.tune.is_empty() else vitrola.tune
		for i: int in 3000:
			if not vitrola.tune.is_empty():
				break
			vitrola.step(STEP_S)
		var first: StringName = vitrola.tune
		assert_false(first.is_empty(), "one is playing, after %s" % before)
		for i: int in roundi(case[0] / STEP_S):
			vitrola.step(STEP_S)
		out.set_music_level(&"music_danger", 1.0)
		vitrola.step(STEP_S)
		assert_eq(vitrola.tune, &"", "the conga takes the turn")
		out.set_music_level(&"music_danger", 0.0)
		for i: int in roundi((TUNES.after_other_s + 1.0) / STEP_S):
			vitrola.step(STEP_S)
		assert_eq(vitrola.tune == first, case[1], "cut after %d s" % int(case[0]))
	assert_ne(vitrola.tune, &"")


## A place's first tune is the first until it is heard. Any other is drawn again, and never the one before it.
func test_solo_a_later_tune_cut_in_its_first_bars_is_drawn_again() -> void:
	await _start()
	var vitrola := _tunes()
	boat.route_t = 1.0
	boat.state_id = PatrolRoute.State.DOCKED
	var drawn: Dictionary[bool, bool] = {}
	for dice: int in 12:
		vitrola.seed_dice(dice)
		vitrola._last = &"tune_sandbar"
		vitrola._fresh = false
		vitrola._play(&"tune_sucu")
		vitrola.step(3.0)
		assert_eq(vitrola.tune, &"tune_sucu")
		out.set_music_level(&"music_danger", 1.0)
		vitrola.step(STEP_S)
		out.set_music_level(&"music_danger", 0.0)
		assert_eq(vitrola.tune, &"", "the conga takes the turn")
		var next: StringName = vitrola.next_tune()
		assert_ne(next, &"tune_sandbar", "not the last one heard")
		drawn[next == &"tune_sucu"] = true
	assert_eq(drawn.size(), 2, "the one that was cut or another")


# --- the guards' loudspeaker ----------------------------------------------------------------------------

func _listen_to_the_guard(peer: int = HOST) -> RunSounds:
	ear.only = WORDS
	var sounds := RunSounds.new()
	sounds.audio = ear
	sounds.settle_s = 0.0
	add_child_autofree(sounds)
	sounds.set_process(false)
	sounds.bind(session, peer)
	_step_guard(sounds, 0.3)
	ear.shots.clear()
	return sounds


func _step_guard(sounds: RunSounds, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		sounds.step(STEP_S)


# `which` calls out about its new state.
func _call(which: Creature, state: PatrolRoute.State) -> void:
	which.state_id = state
	which.alert_serial += 1


func test_solo_a_lone_all_clear_is_heard_a_moment_later() -> void:
	await _start()
	var sounds := _listen_to_the_guard()
	_call(boat, PatrolRoute.State.LAP)
	_step_guard(sounds, GUARDS.one_moment_s - STEP_S)
	assert_eq(_heard(), NONE, "not yet")
	_step_guard(sounds, STEP_S * 3.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName])
	_step_guard(sounds, 5.0)
	assert_eq(_heard(), NONE, "once")


func test_solo_no_all_clear_over_an_alarm() -> void:
	await _start()
	var other := _add(&"patrol_boat", FAR_TILES, PatrolRoute.State.LAP)
	var sounds := _listen_to_the_guard()
	_call(boat, PatrolRoute.State.LAP)
	_step_guard(sounds, 0.2)
	_call(boat, PatrolRoute.State.ALERT_LOCK)
	_step_guard(sounds, 3.0)
	assert_eq(_heard(), [&"patrol_alert"] as Array[StringName], "the same boat sees them after all")
	_call(boat, PatrolRoute.State.LAP)
	_step_guard(sounds, 0.2)
	_call(other, PatrolRoute.State.ALERT_SEARCH)
	_step_guard(sounds, 3.0)
	assert_eq(_heard(), [&"patrol_alert"] as Array[StringName], "another boat does")
	for hunt: PatrolRoute.State in [PatrolRoute.State.ALERT_LOCK, PatrolRoute.State.ALERT_SEARCH, PatrolRoute.State.CHASE]:
		other.state_id = hunt
		_call(boat, PatrolRoute.State.LAP)
		_step_guard(sounds, 3.0)
		assert_eq(_heard(), NONE, "nothing is clear while another hunts")
	other.state_id = PatrolRoute.State.LAP
	_call(boat, PatrolRoute.State.LAP)
	_step_guard(sounds, 3.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName], "now it is")


func test_solo_two_boats_that_give_up_together_say_it_once() -> void:
	await _start()
	var other := _add(&"patrol_boat", FAR_TILES, PatrolRoute.State.LAP)
	var sounds := _listen_to_the_guard()
	_call(boat, PatrolRoute.State.LAP)
	_step_guard(sounds, 0.2)
	_call(other, PatrolRoute.State.LAP)
	_step_guard(sounds, 3.0)
	assert_eq(_heard(), [&"patrol_calm"] as Array[StringName])


func test_solo_an_all_clear_on_its_way_gives_way_to_a_shout() -> void:
	await _start()
	var sounds := _listen_to_the_guard()
	_call(boat, PatrolRoute.State.LAP)
	_step_guard(sounds, 0.2)
	sounds.guard.told(GUARDS.spotted_line)
	_step_guard(sounds, 3.0)
	assert_eq(_heard(), NONE, "somebody was seen: nothing is clear")


# --- a landing --------------------------------------------------------------------------------------

# The sandbar and the coast cay, which opens another act or not, and is the last stop or not.
func _two_stops(new_act: bool, last: bool) -> void:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6])
	if not last:
		journey.islands.append(&"final_sandbar")
		journey.island_miles = PackedInt32Array([0, 6, 70])
	journey.act_starts = PackedInt32Array([1, 2] if new_act else [1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)


# The shell's own listeners, asked through the ear.
func _hear_the_shell() -> void:
	ear.only = LANDING_AND_PAGE
	# The page the run opened on has long been read.
	_card().clear()
	ear.shell = shell
	(shell.hud.get_node(^"RunSounds") as RunSounds).audio = ear
	(shell.hud.get_node(^"CornerSounds") as CornerSounds).out.audio = ear
	var alarms := shell.hud.get_node(^"AlarmSounds") as AlarmSounds
	alarms.out.audio = ear
	alarms.step(ALARMS.settle_s + STEP_S)
	assert_same(alarms.miles, shell.hud.journey_row, "it knows what the row says")


func _card() -> LibretaCard:
	return LibretaKeeper.of(session).card


# One crossing short of the next level of Navegación.
func _nearly_a_navigator() -> void:
	var practica := Practica.of(me)
	practica._xp[DataEnums.Skill.NAVIGATION] = practica.tuning.xp_for(practica.level(DataEnums.Skill.NAVIGATION) + 1) - 1


# Builds the raft and crosses on it, a quiet minute.
func _cross() -> void:
	var site := session.get_node_or_null(^"RaftSite") as BuildSite
	if session.get_node_or_null(^"Raft") == null:
		me.global_position = site.global_position
		for id: StringName in site.recipe.inputs:
			site.deposited[id] = site.recipe.inputs[id]
		for tag: int in site.recipe.input_tags:
			site.tags_deposited[tag] = site.recipe.input_tags[tag]
		site.work(1.0)
	me.global_position = (session.get_node(^"Raft") as Node2D).global_position
	# By night nobody sees a launch from so far off.
	WeatherManager.sky.start_at(450.0)
	await wait_process_frames(2)
	assert_true(session.start_route_for(HOST, &"raft"), "the raft leaves")
	assert_eq(shell.crossings.size(), 1)
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0, [])
	await wait_process_frames(2)
	while shell.fade.is_busy():
		await wait_process_frames(1)
	CrossingRig.run(crossing, 60.5)
	assert_true(crossing.finished)


func test_solo_a_landing_with_a_new_act_and_a_level_says_them_in_turn() -> void:
	_two_stops(true, false)
	await _start()
	_hear_the_shell()
	_nearly_a_navigator()
	await _cross()
	var row: JourneyRow = shell.hud.journey_row
	assert_eq(ear.shots, [&"arrival"] as Array[StringName], "first the landing")
	await wait_until(func() -> bool: return ear.shots.size() >= 3, 20.0)
	assert_eq(ear.shots, LANDING, "then the act, then the level")
	if ear.shots.size() < 3:
		return
	assert_eq(ear.dark, [true, false, false] as Array[bool], "the last two with the picture clear")
	assert_lt(ear.act_s[1], 0.5, "the act's tune as its name comes up, with all its time to be read")
	assert_between(ear.act_s[2], ALARMS.skill_after_act_s, JourneyRow.ACT_SHOW_S, "the level a while after")
	assert_true(await wait_until(func() -> bool: return not row.announcing(), 10.0))
	assert_eq(ear.shots, LANDING, "each once, and no pencil for the page, which was read under the dark")


func test_solo_a_landing_with_a_level_and_no_new_act_waits_for_the_picture_alone() -> void:
	_two_stops(false, false)
	await _start()
	_hear_the_shell()
	_nearly_a_navigator()
	await _cross()
	await wait_until(func() -> bool: return ear.shots.size() >= 2, 20.0)
	assert_eq(ear.shots, [&"arrival", &"skill_up"] as Array[StringName])
	assert_eq(ear.dark, [true, false] as Array[bool])


## The island's page is up from the first moment, under the dark, and its words are on that screen.
func test_solo_a_landing_that_brings_no_other_news_says_one_thing() -> void:
	_two_stops(false, false)
	await _start()
	_hear_the_shell()
	# Nothing more to learn at sea.
	var practica := Practica.of(me)
	practica._xp[DataEnums.Skill.NAVIGATION] = practica.tuning.xp_for(practica.cap(DataEnums.Skill.NAVIGATION))
	var pages: Array[bool] = []
	_card().page_shown.connect(func(_header: String, _body: String) -> void: pages.append(shell.fade.is_busy()))
	await _cross()
	await wait_until(func() -> bool: return pages.size() > 0 and not shell.fade.is_busy(), 20.0)
	await wait_seconds(1.5)
	assert_eq(pages, [true] as Array[bool], "one page, under the dark")
	assert_eq(ear.shots, [&"arrival"] as Array[StringName], "and it is not news again with the picture")


func test_solo_a_page_nobody_could_read_waits_for_the_picture() -> void:
	await _start()
	_hear_the_shell()
	ear.shell = null
	var alarms := shell.hud.get_node(^"AlarmSounds") as AlarmSounds
	alarms.set_process(false)
	shell.fade.set_process(false)
	for read: bool in [false, true]:
		alarms.step(AlarmSounds.PAGE_AFTER_NEWS_S + STEP_S)
		shell.fade.cover(Color.BLACK)
		_card().show_page("Día 2", "Se nos fue la luz.")
		if read:
			shell.fade.set_line("Día 2", "Se nos fue la luz.")
		alarms.step(STEP_S)
		assert_eq(_heard(), NONE, "nothing under the dark")
		while shell.fade.is_busy():
			shell.fade.advance(STEP_S)
		alarms.step(STEP_S)
		assert_eq(_heard(), NONE if read else [&"fresh_page"] as Array[StringName], "with the picture, unless it was read before")
		alarms.step(STEP_S)
		assert_eq(_heard(), NONE, "once")
		_card().clear()
	# A level that came under the same dark is told first, and one thing at a time.
	alarms.step(AlarmSounds.PAGE_AFTER_NEWS_S + STEP_S)
	shell.fade.cover(Color.BLACK)
	Practica.of(me).leveled.emit(DataEnums.Skill.BUILDING, 1)
	_card().show_page("Día 2", "Se nos fue la luz.")
	alarms.step(STEP_S)
	while shell.fade.is_busy():
		shell.fade.advance(STEP_S)
	alarms.step(STEP_S)
	assert_eq(_heard(), [&"skill_up"] as Array[StringName])


func test_solo_the_landing_that_wins_has_only_its_own_tune() -> void:
	_two_stops(true, true)
	await _start()
	await _cross()
	await wait_until(func() -> bool: return shell.travel.history.current_index() == 2 and not shell.fade.is_busy(), 20.0)
	assert_eq(shell.flow, GameShell.Flow.RUN, "one stop to go")
	await wait_physics_frames(3)
	me = _hold(HOST)
	_hear_the_shell()
	_nearly_a_navigator()
	by_hand.clear()
	await _cross()
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "home")
	await wait_seconds(0.5)
	assert_eq(ear.shots, NONE, "no arrival and no level under it")
	assert_eq(by_hand.count(&"landing_tune"), 1)
	for id: StringName in LANDING:
		assert_false(by_hand.has(id), "%s from nobody else" % id)


func test_solo_a_level_at_the_bench_is_heard_at_once() -> void:
	await _start()
	_hear_the_shell()
	var alarms := shell.hud.get_node(^"AlarmSounds") as AlarmSounds
	while shell.fade.is_busy():
		await wait_process_frames(1)
	Practica.of(me).leveled.emit(DataEnums.Skill.BUILDING, 1)
	alarms.step(STEP_S)
	assert_eq(_heard(), [&"skill_up"] as Array[StringName])
	alarms.step(STEP_S)
	assert_eq(_heard(), NONE, "once")
	# Whoever goes down before it is told has other things to hear.
	Practica.of(me).leveled.emit(DataEnums.Skill.BUILDING, 2)
	me.meters.downed = true
	alarms.step(STEP_S)
	me.meters.downed = false
	alarms.step(STEP_S)
	assert_eq(_heard(), NONE)


## The last crossing with somebody still on the sand: nothing ends yet, and whoever lands has landed.
func test_whoever_lands_first_on_the_last_shore_still_hears_it() -> void:
	await _start()
	_friend(TITA, 2.0)
	ear.only = LANDING
	var sounds := RunSounds.new()
	sounds.audio = ear
	add_child_autofree(sounds)
	sounds.set_process(false)
	sounds.bind(session, HOST)
	var landed := CrossingResult.new()
	landed.riders[HOST] = {"dead": false}
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_false(session.run_over)
	sounds._on_crossing_ended(landed, route)
	assert_eq(_heard(), [&"arrival"] as Array[StringName], "the run goes on without a tune of its own")
	session.run_over = true
	sounds._on_crossing_ended(landed, route)
	assert_eq(_heard(), NONE)
	# Tita lands last, watched by this player, whom the end of the run takes that view from before they hear of it.
	landed.riders = {TITA: {"dead": false}}
	for dead: bool in [false, true]:
		session.run_over = false
		me.meters.dead = dead
		session.watched = session.body(TITA)
		sounds.step(STEP_S)
		session.run_over = true
		session.watched = null
		sounds._on_crossing_ended(landed, route)
		if dead:
			assert_eq(_heard(), [&"arrival"] as Array[StringName], "whoever died has no tune for it, and hears her land")
		else:
			assert_eq(_heard(), NONE, "whoever lives and waits on that shore has a tune of their own")
	me.meters.dead = false
	session.run_over = false

extends GutTest
## otra-conga (audio "The danger has two tunes", "People who look are heard on tiptoe", "The patrol has two marches",
## "The first beach has two mornings") with exactly 1 player, offline, on the real sandbar with its patrol boat, whose
## state the test sets; then, in the same session with no network, with a friend. Sound only: nothing here is read by the
## simulation.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const DANGER: DangerMusicTuning = preload("res://resources/danger_music_tuning.tres")
const TUNES: VitrolaTuning = preload("res://resources/vitrola_tuning.tres")
const LIGHTS: LightTuning = preload("res://resources/light_tuning.tres")
const TILE: float = 16.0
const STEP_S: float = 0.1
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const FAR_TILES: float = 60.0
## A run of the danger's music with nothing in it for so long that the service keeps nobody's place.
const FORGOTTEN_S: float = 75.0

var settings_path: String = UserTmp.path("test_otra_conga.cfg")
## The seed of the next run: each has its own. Two with one seed inside a second are one to the kept run's file.
var next_seed: int = 7
var shell: GameShell
var session: CoopSession
var me: PlayerBody
var boat: Creature
## An AudioManager of the test's own, stepped by hand.
var out: Node


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_forget()
	next_seed = 7
	out = _service()


func after_each() -> void:
	if is_instance_valid(shell):
		shell._end_run()
	AudioManager.stop_loops()
	get_tree().paused = false
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		for end: String in [""] + SafeConfig.ALL_ENDS:
			if FileAccess.file_exists(path + end):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))


func _service() -> Node:
	var service: Node = MANAGER_SCRIPT.new()
	add_child_autofree(service)
	service.set_process(false)
	return service


func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = _deal_seed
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
	_put(boat, PatrolRoute.State.AWAY, FAR_TILES)


func _deal_seed() -> int:
	next_seed += 1
	return next_seed - 1


func _hold(peer: int) -> PlayerBody:
	var body := session.body(peer)
	body.player_input.enabled = false
	body.auto_advance = false
	return body


# `which` in `state`, `tiles` east of the player.
func _put(which: Creature, state: int, tiles: float) -> void:
	which.state_id = state
	which.position = me.global_position + Vector2(tiles * TILE, 0.0)


func _friend(peer: int, tiles: float) -> PlayerBody:
	session._add_player(peer)
	var body := _hold(peer)
	body.set_physics_process(false)
	body.position = me.position + Vector2(tiles * TILE, 0.0)
	return body


# One more creature of `id`, held.
func _add(id: StringName, tiles: float, state: int) -> Creature:
	var made := Creature.make(GameState.content.get_entry(&"creatures", id) as CreatureData)
	session.entities.add_child(made)
	made.set_physics_process(false)
	_put(made, state, tiles)
	return made


# The danger's music of `peer`, with a service of its own, beginning with the first tune of each kind.
func _listen(peer: int = HOST, first: int = 0) -> DangerMusic:
	var music := DangerMusic.new()
	music.audio = out if peer == HOST else _service()
	add_child_autofree(music)
	music.set_process(false)
	music.bind(session, peer)
	music.begin_with(first)
	return music


# `seconds` of that music and of the service under it; `each` is called after every step.
func _run(music: DangerMusic, seconds: float, each: Callable = Callable()) -> void:
	for i: int in roundi(seconds / STEP_S):
		music.step(STEP_S)
		music.audio.step_loops(STEP_S)
		if each.is_valid():
			each.call()


# What is asked for of all that DangerMusic has.
func _asked(music: DangerMusic) -> Array[StringName]:
	return (DANGER.danger_tunes() + DANGER.patrol_tunes() + ([DANGER.hunt_id, DANGER.boss_id] as Array[StringName])).filter(func(id: StringName) -> bool: return music.audio.music_target(id) > 0.0)


func _length(id: StringName) -> float:
	return out.bank.entry(id).stream.get_length()


# --- the data -------------------------------------------------------------------------------------------

func test_the_numbers_are_sound_and_bad_ones_are_named() -> void:
	assert_eq(DANGER.problems() + TUNES.problems(out.bank), PackedStringArray())
	assert_eq(DANGER.danger_tunes().size(), 2)
	assert_eq(DANGER.patrol_tunes().size(), 2)
	var bad := DANGER.duplicate() as DangerMusicTuning
	bad.danger_others = [bad.patrol_id] as Array[StringName]
	bad.patrol_others = [&""] as Array[StringName]
	bad.search_states = [&"NIGHT_THIEF.CHASE"] as Array[StringName]
	bad.sight_states = [&"SEARCH_CAPTURE.NAP"] as Array[StringName]
	bad.hunt_after_s = -1.0
	var found: String = "\n".join(bad.problems())
	for words: String in ["'%s'" % bad.patrol_id, "''", "NIGHT_THIEF.CHASE is no threat of the island's kind", "SEARCH_CAPTURE.NAP", "hunt_after_s"]:
		assert_string_contains(found, words)
	bad = DANGER.duplicate() as DangerMusicTuning
	bad.hunt_id = &""
	assert_eq(bad.problems(), PackedStringArray(), "a danger with no hunt is sound")


## Tunes that take turns answer to the same bus, the same turn and the same fade, or one would cut the other short.
func test_sisters_take_their_turns_as_equals() -> void:
	for sisters: Array[StringName] in [DANGER.danger_tunes() + ([DANGER.hunt_id] as Array[StringName]), DANGER.patrol_tunes(), TUNES.island_pool(DataEnums.ChainFamily.SANDBAR)] as Array[Array]:
		var first: SoundData = out.bank.entry(sisters[0])
		for id: StringName in sisters:
			var sound: SoundData = out.bank.entry(id)
			assert_not_null(sound, String(id))
			assert_true(sound.loop, "%s goes round" % id)
			assert_eq([sound.bus, sound.turn, sound.fade_s, sound.keeps_place_s], [first.bus, first.turn, first.fade_s, first.keeps_place_s], "%s as %s" % [id, sisters[0]])


## Whoever is chased from beyond `ease_beyond_tiles` is somebody else: no guard keeps anybody in sight from so far.
func test_no_guard_keeps_anybody_in_sight_from_as_far_as_a_friends_chase() -> void:
	var brightest: float = LIGHTS.raft_kind.seen_tiles
	for kind: LightKind in LIGHTS.kinds:
		brightest = maxf(brightest, kind.seen_tiles)
	var patrols: int = 0
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if data == null or data.patrol == null:
			continue
		patrols += 1
		var patrol: PatrolData = data.patrol
		var farthest: float = maxf(patrol.chase_break_tiles, maxf(patrol.soldier_day_sight_tiles, patrol.soldier_night_sight_tiles))
		for level: int in patrol.vigil_range_add_tiles.size() + 1:
			farthest = maxf(farthest, patrol.vigil_range_tiles(level))
		farthest = maxf(farthest, brightest * patrol.soldier_light_sight_factor)
		assert_lt(farthest, DANGER.ease_beyond_tiles, String(data.id))
	assert_gt(patrols, 1)


# --- whose turn it is ------------------------------------------------------------------------------------

func test_the_dice_are_its_own_and_say_which_begins() -> void:
	seed(5)
	var expected: int = randi()
	seed(5)
	var begun: Dictionary[StringName, int] = {}
	var turns := TuneTurns.new()
	for i: int in 60:
		turns.begin(DANGER.danger_tunes())
		begun[turns.now()] = begun.get(turns.now(), 0) + 1
	assert_eq(randi(), expected, "none of the game's own dice")
	assert_eq(begun.size(), 2, "each of them opens a run now and then: %s" % begun)
	turns.begin([] as Array[StringName])
	assert_eq(turns.now(), &"", "with none, none")
	turns.step(out, true, STEP_S)
	assert_eq(turns.now(), &"")


## And so it is in a run: whatever begins one binds its DangerMusic and names no tune.
func test_solo_a_run_begins_with_whichever_tune_and_march_the_dice_say() -> void:
	await _start()
	seed(5)
	var expected: int = randi()
	seed(5)
	var begun: Dictionary[StringName, int] = {}
	for i: int in 40:
		var music := DangerMusic.new()
		music.audio = out
		add_child(music)
		music.set_process(false)
		music.bind(session, HOST)
		for id: StringName in [music.danger_turns.now(), music.patrol_turns.now()] as Array[StringName]:
			begun[id] = begun.get(id, 0) + 1
		music.free()
	assert_eq(randi(), expected, "none of the game's own dice")
	assert_eq(begun.size(), 4, "each tune and each march opens a run now and then: %s" % begun)


func test_solo_the_same_danger_has_the_same_tune_and_another_one_the_other() -> void:
	await _start()
	for first: int in 2:
		var music := _listen(HOST, first)
		var mine: StringName = DANGER.danger_tunes()[first]
		var other: StringName = DANGER.danger_tunes()[1 - first]
		_put(boat, PatrolRoute.State.CHASE, 8.0)
		_run(music, 12.0)
		assert_eq(_asked(music), [mine] as Array[StringName])
		var player: AudioStreamPlayer = out.loop_player(mine)
		_put(boat, PatrolRoute.State.AWAY, FAR_TILES)
		_run(music, DANGER.calm_after_s + 30.0)
		assert_eq(_asked(music), [] as Array[StringName])
		_put(boat, PatrolRoute.State.CHASE, 8.0)
		_run(music, 5.0)
		assert_eq(_asked(music), [mine] as Array[StringName], "half a minute later it is the same chase")
		assert_same(out.loop_player(mine), player, "from where it was")
		_put(boat, PatrolRoute.State.AWAY, FAR_TILES)
		_run(music, DANGER.calm_after_s + FORGOTTEN_S)
		_put(boat, PatrolRoute.State.CHASE, 8.0)
		_run(music, 5.0)
		assert_eq(_asked(music), [other] as Array[StringName], "over a minute later it is another")
		_put(boat, PatrolRoute.State.AWAY, FAR_TILES)
		_run(music, DANGER.calm_after_s + FORGOTTEN_S)
		_put(boat, PatrolRoute.State.CHASE, 8.0)
		_run(music, 5.0)
		assert_eq(_asked(music), [mine] as Array[StringName], "and then it is this one's turn again")
		music.free()
		out.stop_loops()


## A long danger: each tune once round, and the other over its seam, with never both whole nor a hole between them.
func test_solo_in_a_long_danger_they_change_at_the_seam() -> void:
	await _start()
	var music := _listen()
	_put(boat, PatrolRoute.State.CHASE, 8.0)
	_run(music, DANGER.enter_after_s + 3.0)
	var changes: Array[Array] = []
	var most: Array[float] = [0.0]
	var least: Array[float] = [1.0]
	var now: Array[StringName] = _asked(music)
	assert_eq(now, [DANGER.danger_id] as Array[StringName])
	var since: Array[float] = [3.0]
	_run(music, 320.0, func() -> void:
		var asked: Array[StringName] = _asked(music)
		assert_eq(asked.size(), 1)
		since[0] += STEP_S
		if asked != now:
			changes.append([now[0], since[0]])
			now.assign(asked)
			since[0] = 0.0
		var whole: float = out.loop_level(DANGER.danger_tunes()[0]) + out.loop_level(DANGER.danger_tunes()[1])
		most[0] = maxf(most[0], whole)
		least[0] = minf(least[0], whole))
	assert_gt(changes.size(), 3, "%s" % [changes])
	for change: Array in changes:
		assert_almost_eq(float(change[1]), _length(change[0]), 2.5, "%s once round" % change[0])
	assert_almost_eq(most[0], 1.0, 0.001, "never both in full")
	assert_almost_eq(least[0], 1.0, 0.001, "and never a hole")


# A boss beside the player (its bar shows) or gone off, and what is heard a moment later.
func _boss(bar: BossBar, near: bool) -> void:
	(bar.get_parent() as Creature).position = me.global_position + Vector2((5.0 if near else 40.0) * TILE, 0.0)
	bar.step()
	assert_eq(bar.shown, near)


## Under a boss nobody asks for the danger's tune. It keeps its place for a minute, as after any danger, and does not grow
## old meanwhile; after a longer fight it is the other's turn, and the hunt starts from the top.
func test_solo_under_a_boss_the_tune_keeps_its_place_for_a_minute() -> void:
	await _start()
	var bar := _add(&"el_tigre", 40.0, 0).get_node(NodePath(String(BossBar.NODE_NAME))) as BossBar
	me.player_input.enabled = true
	var conga: StringName = DANGER.danger_id
	var other: StringName = DANGER.danger_others[0]
	assert_eq(out.bank.entry(conga).keeps_place_s, 60.0)
	for fight_s: float in [40.0, 180.0]:
		var music := _listen()
		_put(boat, PatrolRoute.State.CHASE, 8.0)
		_boss(bar, false)
		_run(music, 20.0)
		assert_eq(_asked(music), [conga] as Array[StringName])
		var player: int = out.loop_player(conga).get_instance_id()
		_boss(bar, true)
		_run(music, fight_s)
		assert_eq(_asked(music), [DANGER.boss_id] as Array[StringName], "the boss alone")
		_boss(bar, false)
		_run(music, 1.0)
		if fight_s < 60.0:
			assert_eq(_asked(music), [conga] as Array[StringName], "the one that stood")
			assert_eq(out.loop_player(conga).get_instance_id(), player, "from where it was")
			_run(music, _length(conga) - 27.0)
			assert_eq(_asked(music), [conga] as Array[StringName], "to its end: a fight that nobody heard it in is no part of it")
			_run(music, 8.0)
			assert_eq(_asked(music), [other] as Array[StringName])
		else:
			assert_eq(_asked(music), [other] as Array[StringName], "after three minutes the other")
			assert_null(out.loop_player(conga), "whose place is lost")
		music.free()
		out.stop_loops()
	# People who look, and a fight in the middle of it.
	var music := _listen()
	_put(boat, PatrolRoute.State.ALERT_SEARCH, 8.0)
	_run(music, 20.0)
	for fight_s: float in [40.0, 180.0]:
		var tiptoe: int = out.loop_player(DANGER.hunt_id).get_instance_id()
		_boss(bar, true)
		_run(music, fight_s)
		_boss(bar, false)
		_run(music, 1.0)
		assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName])
		assert_eq(out.loop_player(DANGER.hunt_id).get_instance_id() == tiptoe, fight_s < 60.0, "%d s of it" % int(fight_s))
	me.player_input.enabled = false


## A tune that is asked for and stands under another's turn does not grow old either. No number of today's asks for that; one
## that let the march be asked for under the danger would.
func test_solo_a_march_that_stands_under_the_danger_does_not_grow_old() -> void:
	await _start()
	var music := _listen()
	music.tuning = DANGER.duplicate() as DangerMusicTuning
	music.tuning.patrol_level_in_danger = 0.5
	_put(boat, PatrolRoute.State.LAP, 6.0)
	_run(music, 20.0)
	var player: AudioStreamPlayer = out.loop_player(DANGER.patrol_id)
	boat.state_id = PatrolRoute.State.CHASE
	_run(music, 100.0)
	assert_eq(out.music_target(DANGER.patrol_id), 0.5, "asked for")
	assert_true(player.stream_paused, "and not heard")
	boat.state_id = PatrolRoute.State.LAP
	_run(music, DANGER.calm_after_s + 5.0)
	assert_eq(_asked(music), [DANGER.patrol_id] as Array[StringName], "it goes on to its end")
	assert_same(out.loop_player(DANGER.patrol_id), player)
	_run(music, _length(DANGER.patrol_id) - 20.0)
	assert_eq(_asked(music), [DANGER.patrol_others[0]] as Array[StringName])


func test_solo_a_boss_replaces_them_all() -> void:
	await _start()
	var music := _listen()
	var tiger := _add(&"el_tigre", 5.0, 0)
	var bar := tiger.get_node(NodePath(String(BossBar.NODE_NAME))) as BossBar
	me.player_input.enabled = true
	for case: Array in [[PatrolRoute.State.CHASE, DANGER.danger_id], [PatrolRoute.State.ALERT_SEARCH, DANGER.hunt_id]]:
		tiger.position = me.global_position + Vector2(40.0 * TILE, 0.0)
		bar.step()
		_put(boat, case[0], 8.0)
		_run(music, DANGER.hunt_after_s + 2.0)
		assert_eq(_asked(music), [case[1]] as Array[StringName])
		tiger.position = me.global_position + Vector2(5.0 * TILE, 0.0)
		bar.step()
		music.step(STEP_S)
		assert_eq(_asked(music), [DANGER.boss_id] as Array[StringName], "over %s" % case[1])
	me.player_input.enabled = false


func test_solo_they_all_go_with_the_hud() -> void:
	await _start()
	for case: Array in [[PatrolRoute.State.CHASE, 8.0], [PatrolRoute.State.ALERT_SEARCH, 8.0], [PatrolRoute.State.LAP, 8.0]]:
		for first: int in 2:
			var music := _listen(HOST, first)
			_put(boat, case[0], case[1])
			_run(music, 2.0)
			assert_eq(_asked(music).size(), 1)
			var service: Node = music.audio
			music.free()
			for id: StringName in DANGER.danger_tunes() + DANGER.patrol_tunes() + ([DANGER.hunt_id] as Array[StringName]):
				assert_eq(service.music_target(id), 0.0, String(id))


# --- people who look -------------------------------------------------------------------------------------

## Each state of the island's threats, beside the player and far off: what is heard once it has lasted.
func test_solo_what_each_threat_is_heard_as() -> void:
	await _start()
	var hunt: StringName = DANGER.hunt_id
	var conga: StringName = DANGER.danger_id
	for case: Array in [
		[&"patrol_boat", PatrolRoute.State.ALERT_SEARCH, hunt, hunt],
		[&"patrol_boat", PatrolRoute.State.ALERT_LOCK, conga, hunt],
		[&"patrol_boat", PatrolRoute.State.CHASE, conga, hunt],
		[&"shore_soldier", SearchCapture.State.SEARCH, hunt, hunt],
		[&"shore_soldier", SearchCapture.State.POINT_SEARCH, hunt, hunt],
		[&"shore_soldier", SearchCapture.State.WALK, hunt, hunt],
		[&"shore_soldier", SearchCapture.State.CHASE, conga, hunt],
		[&"shore_soldier", SearchCapture.State.ESCORT, conga, conga],
		[&"raid_crab", NightRaid.State.MARCH, conga, conga],
	]:
		for near: bool in [true, false]:
			var music := _listen()
			var threat := _add(case[0], 5.0 if near else 30.0, case[1])
			assert_eq(music.pursued(), case[2 if near else 3] == conga)
			_run(music, DANGER.enter_after_s + 0.2)
			assert_eq(_asked(music), [case[2 if near else 3]] as Array[StringName], "%s %s, %s" % [case[0], DangerMusic.key_of(threat), "near" if near else "far"])
			threat.free()
			music.free()
			out.stop_loops()


func test_solo_from_the_search_to_the_chase_at_once_and_back_when_nobody_runs() -> void:
	await _start()
	var music := _listen()
	var soldier := _add(&"shore_soldier", 9.0, SearchCapture.State.SEARCH)
	_run(music, 20.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName])
	var tiptoe: AudioStreamPlayer = out.loop_player(DANGER.hunt_id)
	soldier.state_id = SearchCapture.State.CHASE
	music.step(STEP_S)
	assert_eq(_asked(music), [DANGER.danger_id] as Array[StringName], "at once")
	assert_eq(out.music_target(DANGER.danger_id), DANGER.danger_level)
	var whole: Array[float] = [1.0, 1.0]
	_run(music, 3.0, func() -> void:
		var sum: float = out.loop_level(DANGER.hunt_id) + out.loop_level(DANGER.danger_id)
		whole.assign([minf(whole[0], sum), maxf(whole[1], sum)]))
	assert_almost_eq(whole[0], 1.0, 0.11, "no hole on the way over")
	assert_almost_eq(whole[1], 1.0, 0.11, "and not both in full")
	soldier.state_id = SearchCapture.State.SEARCH
	_run(music, DANGER.hunt_after_s - 0.5)
	assert_eq(_asked(music), [DANGER.danger_id] as Array[StringName], "he may have you again in a moment")
	_run(music, 1.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName])
	assert_same(out.loop_player(DANGER.hunt_id), tiptoe, "on from where it was")
	assert_true(music.in_danger(), "one danger all along")


func test_solo_a_soldier_who_keeps_losing_you_is_one_chase() -> void:
	await _start()
	var music := _listen()
	var soldier := _add(&"shore_soldier", 6.0, SearchCapture.State.SEARCH)
	_run(music, 10.0)
	var changes: Array[int] = [0]
	var now: Array[StringName] = _asked(music)
	for i: int in 6:
		soldier.state_id = SearchCapture.State.CHASE if i % 2 == 0 else SearchCapture.State.SEARCH
		_run(music, 1.0 if i % 2 == 0 else 7.0, func() -> void:
			if _asked(music) != now:
				changes[0] += 1
				now.assign(_asked(music)))
	assert_eq(changes[0], 1, "a second in sight and seven out, three times: one change")


## A crab that bites while they look for you is a danger of its own; and once there is nothing left the last tune goes on
## to the end of the danger, with no change on the way out.
func test_solo_a_beast_is_no_search_and_the_danger_ends_as_it_was() -> void:
	await _start()
	var music := _listen()
	var soldier := _add(&"shore_soldier", 12.0, SearchCapture.State.SEARCH)
	var crab := _add(&"land_crab", 2.0, 0)
	_run(music, 5.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName])
	crab.state_id = crab.brain.names().find(&"CHASE")
	_run(music, 2.0)
	assert_eq(_asked(music), [DANGER.danger_id] as Array[StringName])
	crab.state_id = 0
	var heard: Array[StringName] = []
	var listen := func() -> void:
		for id: StringName in _asked(music):
			if not heard.has(id):
				heard.append(id)
	# He looks about for half of `hunt_after_s` more and goes: the hunt would come in halfway through the last wait.
	_run(music, DANGER.hunt_after_s * 0.5, listen)
	soldier.state_id = SearchCapture.State.RETURN
	_run(music, DANGER.calm_after_s - 1.0, listen)
	assert_true(music.in_danger())
	assert_eq(heard, [DANGER.danger_id] as Array[StringName], "no tiptoe only to stop")
	_run(music, 6.0, listen)
	assert_eq(heard, [DANGER.danger_id] as Array[StringName], "the conga to its end")
	assert_false(music.in_danger())
	# The next one is a search alone from its first bar, if nobody was chased a moment ago.
	soldier.state_id = SearchCapture.State.SEARCH
	_run(music, 1.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName])


func test_solo_the_hunt_does_not_ease_and_the_march_waits_under_it() -> void:
	await _start()
	var music := _listen()
	_add(&"shore_soldier", 30.0, SearchCapture.State.SEARCH)
	_put(boat, PatrolRoute.State.LAP, 6.0)
	_run(music, DANGER.ease_after_s + DANGER.ease_over_s + 20.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName], "one score at a time")
	assert_eq(out.music_target(DANGER.hunt_id), DANGER.hunt_level, "soft as it is, it stays")
	assert_true(out.turn_taken(&"tune_sandbar"), "no calm tune over it")
	# A chase that comes near is in full, however long they had looked far off.
	_put(boat, PatrolRoute.State.CHASE, 8.0)
	music.step(STEP_S)
	assert_eq(out.music_target(DANGER.danger_id), DANGER.danger_level)


## The seconds of the hunt do not count towards that easing: a raid that marches far off after two minutes of search is news.
func test_solo_a_raid_after_a_long_search_is_whole() -> void:
	await _start()
	var music := _listen()
	var soldier := _add(&"shore_soldier", 30.0, SearchCapture.State.SEARCH)
	_run(music, DANGER.ease_after_s + DANGER.ease_over_s + 35.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName])
	var raider := _add(&"raid_crab", 30.0, NightRaid.State.MARCH)
	music.step(STEP_S)
	assert_eq(music.threat_kind(), DangerMusic.Threat.FAR)
	assert_eq(out.music_target(DANGER.danger_id), DANGER.danger_level, "in full, far as it is")
	_run(music, DANGER.ease_after_s - 1.0)
	assert_eq(out.music_target(music.danger_turns.now()), DANGER.danger_level)
	_run(music, DANGER.ease_over_s + 2.0)
	assert_almost_eq(out.music_target(music.danger_turns.now()), DANGER.danger_level * DANGER.ease_level, 0.0001, "and then its own minute has gone by")
	raider.free()
	soldier.free()


# --- a light on you ----------------------------------------------------------------------------------------

# The boat's light, turned `off_deg` away from the player.
func _aim(off_deg: float) -> void:
	boat.light_on = true
	boat.beam = rad_to_deg((me.position - boat.position).angle()) + off_deg


## A boat with its squad ashore holds its light on whoever it sees, and its state says only that it is docked.
func test_solo_the_light_of_a_docked_boat_is_no_search() -> void:
	await _start()
	var music := _listen()
	_add(&"shore_soldier", 30.0, SearchCapture.State.SEARCH)
	_put(boat, PatrolRoute.State.DOCKED, 8.0)
	_run(music, 5.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName], "by day it has no light")
	assert_eq(music.threat_kind(), DangerMusic.Threat.FAR)
	_aim(5.0)
	music.step(STEP_S)
	assert_eq(_asked(music), [DANGER.danger_id] as Array[StringName], "in the light, at once")
	assert_eq(music.threat_kind(), DangerMusic.Threat.NEAR)
	_run(music, DANGER.ease_after_s + DANGER.ease_over_s + 5.0, func() -> void:
		assert_eq([_asked(music).size(), out.music_target(music.danger_turns.now())], [1, DANGER.danger_level], "for as long as it is on you, and whole"))
	# Out of it, or in a bush, they only look for you.
	for how: String in ["it turns away", "in a bush", "too far", "put out"]:
		_put(boat, PatrolRoute.State.DOCKED, 30.0 if how == "too far" else 8.0)
		_aim(90.0 if how == "it turns away" else 0.0)
		boat.light_on = how != "put out"
		me.stealth_state = MovementStep.Stealth.HIDDEN if how == "in a bush" else MovementStep.Stealth.VISIBLE
		_run(music, DANGER.hunt_after_s + 1.0)
		assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName], how)
		me.stealth_state = MovementStep.Stealth.VISIBLE
		_put(boat, PatrolRoute.State.DOCKED, 8.0)
		_aim(0.0)
		music.step(STEP_S)
		assert_does_not_have(_asked(music), DANGER.hunt_id)


## Whatever the boat is at, a light on you is a light on you. By itself it is no danger: nobody has seen you yet.
func test_solo_a_boat_that_searches_and_lights_you_up_is_no_search() -> void:
	await _start()
	var music := _listen()
	_put(boat, PatrolRoute.State.ALERT_SEARCH, 8.0)
	_aim(90.0)
	_run(music, 5.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName])
	_aim(0.0)
	music.step(STEP_S)
	assert_eq(_asked(music), [DANGER.danger_id] as Array[StringName])
	music.free()
	out.stop_loops()
	music = _listen()
	boat.state_id = PatrolRoute.State.LAP
	_run(music, 5.0)
	assert_eq(_asked(music), [DANGER.patrol_id] as Array[StringName], "on its lap it has its march")


## The real boat, at night: what it publishes for every peer has whoever it is locked on in its light, step by step.
func test_solo_the_boats_own_light_follows_whoever_it_sees() -> void:
	await _start()
	WeatherManager.sky.start_at(450.0)
	var brain := boat.brain as PatrolRoute
	brain.set_clock(boat.data.patrol.horizon_warning_s + 5.0)
	boat.advance(0.0)
	assert_eq(boat.state_id, PatrolRoute.State.LAP)
	boat.world.phase = DataEnums.DayPhase.NIGHT
	boat.world.island_age_s = boat.data.patrol.landing_squad_grace_s + 1.0
	boat.position = me.position + Vector2(6.0 * TILE, 0.0)
	brain.spot(me, &"sight")
	assert_eq(boat.state_id, PatrolRoute.State.DOCKED, "it lands its squad")
	assert_eq(brain.locked, me)
	var music := _listen()
	_add(&"shore_soldier", 30.0, SearchCapture.State.SEARCH)
	for i: int in 30:
		me.position += Vector2(0.0, 1.5)
		boat.advance(STEP_S)
		assert_true(DangerMusic.in_light(boat, me), "step %d" % i)
		_run(music, STEP_S)
	assert_eq(brain.locked, me, "still on them")
	assert_eq(_asked(music), [DANGER.danger_id] as Array[StringName])


func test_solo_with_no_hunt_in_the_data_a_search_is_the_danger() -> void:
	await _start()
	var music := _listen()
	music.tuning = DANGER.duplicate() as DangerMusicTuning
	music.tuning.hunt_id = &""
	_add(&"shore_soldier", 9.0, SearchCapture.State.SEARCH)
	_run(music, 10.0)
	assert_eq(_asked(music), [DANGER.danger_id] as Array[StringName])


## Whoever sits in the boat that hauled them out is looked for by nobody.
func test_solo_whoever_is_caught_hears_no_search() -> void:
	await _start()
	var music := _listen()
	_put(boat, PatrolRoute.State.CHASE, 4.0)
	_run(music, 5.0)
	me.set_captive(true, boat, true)
	boat.state_id = PatrolRoute.State.ALERT_SEARCH
	var heard: Array[StringName] = []
	_run(music, DANGER.hunt_after_s * 2.0, func() -> void:
		for id: StringName in _asked(music):
			if not heard.has(id):
				heard.append(id))
	assert_eq(heard, [DANGER.danger_id] as Array[StringName])
	me.set_captive(false)
	_run(music, DANGER.hunt_after_s + 1.0)
	assert_eq(_asked(music), [DANGER.hunt_id] as Array[StringName], "let go, it is one again")


# --- the marches -----------------------------------------------------------------------------------------

func test_solo_the_boat_that_comes_back_later_has_the_other_march() -> void:
	await _start()
	var music := _listen()
	var marches: Array[StringName] = DANGER.patrol_tunes()
	boat.set_physics_process(false)
	for turn: int in 4:
		_put(boat, PatrolRoute.State.LAP, 6.0)
		_run(music, 10.0)
		assert_eq(_asked(music), [marches[turn % 2]] as Array[StringName], "round %d" % turn)
		var player: AudioStreamPlayer = out.loop_player(marches[turn % 2])
		# Behind the point for half a minute, on no lap that brings it back: the same march, where it was.
		boat.route_t = 60.0
		_put(boat, PatrolRoute.State.AWAY, FAR_TILES)
		_run(music, 30.0)
		assert_eq(_asked(music), [] as Array[StringName])
		_put(boat, PatrolRoute.State.LAP, 6.0)
		_run(music, 5.0)
		assert_eq(_asked(music), [marches[turn % 2]] as Array[StringName])
		assert_same(out.loop_player(marches[turn % 2]), player)
		_put(boat, PatrolRoute.State.AWAY, FAR_TILES)
		_run(music, FORGOTTEN_S)


## Two boats: the nearest leads, and the march is one. A boat that stays has both, each once round.
func test_solo_two_boats_are_one_march() -> void:
	await _start()
	var music := _listen()
	var other := _add(&"patrol_boat", 14.0, PatrolRoute.State.LAP)
	_put(boat, PatrolRoute.State.LAP, 6.0)
	var changes: Array[Array] = []
	var now: Array[StringName] = [DANGER.patrol_id] as Array[StringName]
	var clock: Array[float] = [0.0]
	_run(music, 150.0, func() -> void:
		clock[0] += STEP_S
		# They swap places every seven seconds.
		var swap: bool = int(clock[0] / 7.0) % 2 == 1
		boat.position = me.global_position + Vector2((14.0 if swap else 6.0) * TILE, 0.0)
		other.position = me.global_position + Vector2((6.0 if swap else 14.0) * TILE, 0.0)
		var asked: Array[StringName] = _asked(music)
		assert_eq(asked.size(), 1)
		if asked != now:
			changes.append([now[0], clock[0]])
			now.assign(asked))
	assert_eq(changes.size(), 2, "%s" % [changes])
	assert_almost_eq(float(changes[0][1]), _length(changes[0][0]), 1.0, "the first, once round")
	assert_almost_eq(float(changes[1][1]) - float(changes[0][1]), _length(changes[1][0]), 1.0, "and the second")


# --- the first beach -------------------------------------------------------------------------------------

func test_the_pools_go_by_turns() -> void:
	var own: Array[StringName] = [&"tune_sandbar", &"tune_sandbar_tres"]
	assert_eq(TUNES.island_pool(DataEnums.ChainFamily.SANDBAR), own + TUNES.anywhere)
	assert_eq(TUNES.island_pool(DataEnums.ChainFamily.SANDBAR, 1), ([own[1], own[0]] as Array[StringName]) + TUNES.anywhere)
	assert_eq(TUNES.island_pool(DataEnums.ChainFamily.SANDBAR, 2), own + TUNES.anywhere)
	assert_eq(TUNES.island_pool(DataEnums.ChainFamily.REEF, 1), TUNES.island_pool(DataEnums.ChainFamily.REEF), "a place with one tune of its own always has that one")
	assert_eq(VitrolaTuning.by_turn([] as Array[StringName], 3), [] as Array[StringName])


func test_solo_which_run_this_is() -> void:
	var perfil := Perfil.new()
	assert_eq(perfil.run_number(7), 1, "the first")
	perfil.runs = 1
	perfil.run_key = 7
	perfil.log_run(3, 4, false, "", {Perfil.LOG_CUT: true})
	assert_eq(perfil.run_number(7), 1, "counted as it stood, and played on")
	assert_eq(perfil.run_number(8), 2, "another")
	assert_eq(perfil.run_number(0), 2, "one that nobody names is a new one")
	perfil.runs = 2
	perfil.run_key = 8
	perfil.log_run(1, 1, false, "")
	assert_eq(perfil.run_number(7), 1)
	assert_eq(perfil.run_number(8), 3, "one that ended is over: the same seed again is another run")
	assert_eq(perfil.run_number(6), 3, "one that has waited since before those two moves up with every run that is counted")
	perfil.run_key = 7
	assert_false(perfil.recount_cut_run().is_empty())
	assert_eq(perfil.run_number(9), 2, "one that is counted anew left its place")


# The tune the run's Vitrola opens the day with, on a beach with no boat near, on a service of its own.
func _opener(cut_after_s: float = 0.0) -> Array[StringName]:
	var service: Node = _service()
	var vitrola := shell.hud.get_node(^"Vitrola") as Vitrola
	vitrola.set_process(false)
	vitrola._stop()
	vitrola.audio = service
	vitrola.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	vitrola.weather_source = func() -> StringName: return &"calm"
	vitrola.boats_source = func() -> Array[Node]: return [] as Array[Node]
	vitrola.place = Vitrola.Place.NOWHERE
	assert_eq(int(vitrola.family_source.call()), DataEnums.ChainFamily.SANDBAR, "the first beach")
	var heard: Array[StringName] = []
	for i: int in 9000:
		vitrola.step(STEP_S)
		if cut_after_s > 0.0 and not vitrola.tune.is_empty() and vitrola._length_s - vitrola.left_s >= cut_after_s:
			cut_after_s = 0.0
			service.set_music_level(DANGER.danger_id, 1.0)
			vitrola.step(STEP_S)
			service.set_music_level(DANGER.danger_id, 0.0)
			assert_eq(vitrola.tune, &"", "cut")
			heard.append(&"")
		if not vitrola.tune.is_empty() and (heard.is_empty() or heard.back() != vitrola.tune):
			heard.append(vitrola.tune)
	vitrola._stop()
	return heard


func _another_run() -> void:
	shell.start_solo()
	WeatherManager.stop()
	session = shell.session
	_hold(HOST).set_physics_process(false)
	await wait_process_frames(2)


# This run's player dies, and the run is over and counted.
func _lose() -> void:
	var before: int = Perfil.load_from(Perfil.path_beside(settings_path)).runs
	session.body(HOST).meters.dead = true
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 5.0)
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).runs, before + 1, "one more run")


func test_solo_each_run_opens_with_the_other_morning() -> void:
	await _start()
	for turn: int in 3:
		if turn > 0:
			await _another_run()
		assert_eq(_opener()[0], [&"tune_sandbar", &"tune_sandbar_tres"][turn % 2], "run %d" % (turn + 1))
		var vitrola := shell.hud.get_node(^"Vitrola") as Vitrola
		assert_has(vitrola._pool, [&"tune_sandbar_tres", &"tune_sandbar"][turn % 2], "the other is among those that follow")
		await _lose()


func test_solo_an_opener_cut_in_its_first_bars_is_the_opener_still() -> void:
	await _start()
	await _lose()
	await _another_run()
	var heard: Array[StringName] = _opener(5.0)
	assert_eq(heard.slice(0, 3), [&"tune_sandbar_tres", &"", &"tune_sandbar_tres"] as Array[StringName], "five seconds of it are none")
	await _lose()
	await _another_run()
	heard = _opener(TUNES.heard_after_s + 2.0)
	assert_eq(heard.slice(0, 2), [&"tune_sandbar", &""] as Array[StringName])
	assert_ne(heard[2], &"tune_sandbar", "twenty were heard")


func test_solo_a_run_gone_on_with_opens_as_it_did() -> void:
	RunSave.enabled = true
	await _start()
	await _lose()
	await _another_run()
	assert_eq(_opener()[0], &"tune_sandbar_tres")
	assert_true(RunSaveKeeper.of(session).leave(), "left for later")
	shell.back_to_title()
	assert_true(shell.go_on_solo(), "and gone on with")
	WeatherManager.stop()
	session = shell.session
	_hold(HOST).set_physics_process(false)
	assert_eq(_opener()[0], &"tune_sandbar_tres", "its own morning")
	await _lose()
	await _another_run()
	assert_eq(_opener()[0], &"tune_sandbar", "and the next run has the other")


## The turn is the number of the run in the player's own log. A run that never gets into it does not turn it: one given up
## on the first island, and one left for later whose place another takes.
func test_solo_a_run_that_is_not_counted_does_not_turn_the_morning() -> void:
	RunSave.enabled = true
	await _start()
	assert_eq(_opener()[0], &"tune_sandbar")
	shell._abandon()
	await wait_until(func() -> bool: return shell.flow == GameShell.Flow.TITLE, 5.0)
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).runs, 0, "a run hardly begun")
	await _another_run()
	assert_eq(_opener()[0], &"tune_sandbar", "the same morning")
	await _lose()
	await _another_run()
	assert_eq(_opener()[0], &"tune_sandbar_tres")
	assert_true(RunSaveKeeper.of(session).leave(), "left for later")
	shell.back_to_title()
	await _another_run()
	assert_eq(_opener()[0], &"tune_sandbar_tres", "and never gone on with: a new one took its place")


# --- it only listens -------------------------------------------------------------------------------------

func test_solo_it_writes_nothing_to_anybody() -> void:
	await _start()
	var music := _listen()
	var soldier := _add(&"shore_soldier", 6.0, SearchCapture.State.SEARCH)
	var read := func() -> Array:
		return [boat.position, boat.route_t, boat.alert_serial, boat.squad_state, soldier.position, me.global_position, me.meters.health, me.meters.morale, me.meters.energy, session.entities.get_child_count(), session.world_state.duplicate(true)]
	var before: Array = read.call()
	seed(11)
	var dice: int = randi()
	seed(11)
	for state: int in [SearchCapture.State.SEARCH, SearchCapture.State.CHASE, SearchCapture.State.ESCORT, SearchCapture.State.RETURN]:
		soldier.state_id = state
		_run(music, 80.0)
		assert_eq(soldier.state_id, state)
	assert_eq(read.call(), before)
	assert_eq(randi(), dice, "and rolls none of the game's dice")


# --- with a friend, in one session with no network ---------------------------------------------------------

## A soldier who has her, thirty tiles from here: she hears the conga and I hear that they are about.
func test_with_a_friend_her_chase_is_my_search() -> void:
	await _start()
	var tita := _friend(TITA, 30.0)
	var mine := _listen()
	var hers := _listen(TITA, 1)
	var soldier := _add(&"shore_soldier", 27.0, SearchCapture.State.SEARCH)
	var both := func(seconds: float) -> void:
		_run(mine, seconds)
		_run(hers, seconds)
	both.call(8.0)
	assert_eq([_asked(mine), _asked(hers)], [[DANGER.hunt_id], [DANGER.hunt_id]] as Array)
	soldier.state_id = SearchCapture.State.CHASE
	both.call(1.0)
	assert_eq(_asked(mine), [DANGER.hunt_id] as Array[StringName], "he is after her, not me")
	assert_eq(_asked(hers), [DANGER.danger_others[0]] as Array[StringName], "with the tune her own dice gave her")
	# She runs to me with him behind her.
	tita.position = me.global_position + Vector2(5.0 * TILE, 0.0)
	soldier.position = me.global_position + Vector2(9.0 * TILE, 0.0)
	both.call(1.0)
	assert_eq(_asked(mine), [DANGER.danger_id] as Array[StringName], "now it is mine too")
	# He has her, and takes her off: that calls for a hurry, however far.
	soldier.state_id = SearchCapture.State.ESCORT
	soldier.position = me.global_position + Vector2(30.0 * TILE, 0.0)
	both.call(DANGER.hunt_after_s + 2.0)
	assert_eq(_asked(mine), [DANGER.danger_id] as Array[StringName], "she needs you")


## He has sat her in the dinghy and looks for me. She can still be freed, so it is no time to keep still; and she is their
## prisoner, whom nobody looks for. Once nobody can free her it is the search for me again.
func test_with_a_friend_who_sits_in_the_dinghy_it_is_no_search() -> void:
	await _start()
	var tita := _friend(TITA, 30.0)
	var mine := _listen()
	var hers := _listen(TITA)
	var soldier := _add(&"shore_soldier", 28.0, SearchCapture.State.SEARCH)
	var both := func(seconds: float) -> void:
		_run(mine, seconds)
		_run(hers, seconds)
	both.call(5.0)
	assert_eq([_asked(mine), _asked(hers)], [[DANGER.hunt_id], [DANGER.hunt_id]] as Array)
	tita.set_captive(true, soldier)
	soldier.state_id = SearchCapture.State.ESCORT
	both.call(5.0)
	assert_eq([_asked(mine), _asked(hers)], [[DANGER.danger_id], [DANGER.danger_id]] as Array)
	tita.seat_captive(tita.position)
	soldier.state_id = SearchCapture.State.SEARCH
	both.call(DANGER.hunt_after_s + 2.0)
	assert_eq(_asked(mine), [DANGER.danger_id] as Array[StringName], "she can still be freed")
	assert_eq(_asked(hers), [DANGER.danger_id] as Array[StringName], "and nobody looks for her")
	for why: String in ["hauled aboard", "her player is gone", "dead", "free"]:
		tita.set_captive(why != "free", soldier, why == "hauled aboard")
		tita.meters.dead = why == "dead"
		if why == "her player is gone":
			session._dropped[TITA] = 0.0
		_run(mine, DANGER.hunt_after_s + 1.0)
		assert_eq(_asked(mine), [DANGER.hunt_id] as Array[StringName], why)
		session._dropped.erase(TITA)
		tita.meters.dead = false
		tita.set_captive(true, soldier)
		mine.step(STEP_S)
		assert_does_not_have(_asked(mine), DANGER.hunt_id)
	tita.set_captive(false)


func test_with_a_friend_a_dead_one_hears_none_of_it() -> void:
	await _start()
	var tita := _friend(TITA, 6.0)
	var mine := _listen()
	var hers := _listen(TITA)
	_add(&"shore_soldier", 5.0, SearchCapture.State.CHASE)
	_run(mine, 2.0)
	_run(hers, 2.0)
	assert_eq(_asked(hers).size(), 1)
	tita.meters.dead = true
	assert_false(hers.pursued())
	_run(hers, DANGER.min_danger_s + DANGER.calm_after_s + 1.0)
	assert_eq(_asked(hers), [] as Array[StringName], "with her own ears she hears none")
	assert_true(mine.pursued())
	# Whoever watches a friend hears with them (EarSpot).
	session.watched = me
	_run(hers, 2.0)
	assert_eq(_asked(hers), [DANGER.danger_id] as Array[StringName], "and with mine, my danger")
	session.watched = null

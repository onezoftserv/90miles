extends GutTest
## que-la-musica-respire (audio "A landing says one thing at a time", "A danger that is far eases", "A tune at a time,
## with quiet between", "Loudhailer") over ENet on localhost, a host and a guest: who hears what depends on the peer,
## and each works it out from what it holds already. The lone player's cases are in
## test_que_la_musica_respire_solo.gd. Sound only.

const LAYOUT: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const DANGER: DangerMusicTuning = preload("res://resources/danger_music_tuning.tres")
const GUARDS: GuardSoundTuning = preload("res://resources/guard_sounds.tres")
const TIMEOUT_S: float = 8.0
const LAND_S: float = 20.0
const NIGHT_S: float = 450.0
const TILE: float = 16.0
const HOST: int = CoopSession.HOST_ID
const NONE: Array[StringName] = []
const LANDING: Array[StringName] = [&"arrival", &"act_change", &"skill_up"]
const LANDING_AND_PAGE: Array[StringName] = [&"arrival", &"act_change", &"skill_up", &"fresh_page"]
const WORDS: Array[StringName] = [&"patrol_alert", &"patrol_calm"]


## Stands in for the AudioManager: what one peer asked for, and whether its landing's screen was up.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var only: Array[StringName] = []
	var ids: Array[StringName] = []
	var dark: Array[bool] = []
	var shell: GameShell = null

	func play_sfx(id: StringName, _db: float = 0.0, _take: int = -1, _guard: StringName = &"") -> void:
		if only.has(id):
			ids.append(id)
			dark.append(shell != null and shell.fade.is_busy())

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


var net: NetHarness = null
var shells: ShellHarness = null
var listeners: Array[Node] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(NIGHT_S)
	listeners.clear()


func after_each() -> void:
	listeners.reverse()
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	listeners.clear()
	if net != null:
		net.teardown()
		net = null
	if shells != null:
		shells.teardown()
		shells = null
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func _soon(what: Callable, why: String, within_s: float = TIMEOUT_S) -> bool:
	var ok: bool = await wait_until(what, within_s)
	assert_true(ok, why)
	return ok


# --- a landing, in two real shells --------------------------------------------------------------------

# Two stops, the second in another act.
func _two_stops() -> void:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6])
	journey.act_starts = PackedInt32Array([1, 2])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)


func _pair_in_run() -> Array[GameShell]:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	return [host, papo]


# What `shell`'s own listeners say of a landing, from now on.
func _hear(shell: GameShell) -> Ear:
	var ear := Ear.new()
	ear.only = LANDING_AND_PAGE
	ear.shell = shell
	add_child(ear)
	listeners.append(ear)
	(shell.hud.get_node(^"RunSounds") as RunSounds).audio = ear
	(shell.hud.get_node(^"CornerSounds") as CornerSounds).out.audio = ear
	var alarms := shell.hud.get_node(^"AlarmSounds") as AlarmSounds
	alarms.out.audio = ear
	alarms._now_s = maxf(alarms._now_s, ALARMS.settle_s + 0.1)
	# The page the run opened on has long been read.
	LibretaKeeper.of(shell.session).card.clear()
	return ear


# The raft built on the host, enough for two, and `who` beside it; whoever else stays where the raft is not.
func _launch(host: GameShell, papo: GameShell, who: Array[int]) -> bool:
	var raft := host.session.get_node_or_null(^"Raft") as Raft
	if raft == null:
		var site := host.session.get_node(^"RaftSite") as BuildSite
		for id: StringName in site.recipe.inputs:
			site.deposited[id] = site.recipe.inputs[id] + 4
		for tag: int in site.recipe.input_tags:
			site.tags_deposited[tag] = site.recipe.input_tags[tag]
		host.session.body(HOST).global_position = site.global_position
		site.work(1.0)
		raft = host.session.get_node_or_null(^"Raft") as Raft
	if raft == null or not await _soon(func() -> bool: return papo.session.get_node_or_null(^"Raft") != null, "the raft on both"):
		return false
	for id: int in host.session.peer_ids():
		host.session.body(id).global_position = raft.global_position + (Vector2.ZERO if who.has(id) else Vector2(0.0, -30.0 * TILE))
	WeatherManager.sky.start_at(NIGHT_S)
	await wait_physics_frames(3)
	# 2026-12-27, change uno-se-apura: the first press of a launch that leaves a living friend ashore only warns.
	if host.session.peer_ids().any(func(id: int) -> bool: return not who.has(id) and not host.session.body(id).meters.dead):
		assert_false(host.session.start_route_for(who[0], &"raft"), "a friend would stay ashore")
	assert_true(host.session.start_route_for(who[0], &"raft"), "the raft leaves")
	var at_sea := func() -> bool: return not host.crossings.is_empty() and not papo.crossings.is_empty() and (papo.crossings[0] as Crossing).plan != null
	if not await _soon(at_sea, "at sea on both"):
		return false
	assert_eq((host.crossings[0] as Crossing).peers().size(), who.size(), "the riders")
	for shell: GameShell in [host, papo]:
		(shell.crossings[0] as Crossing).plan = CrossingPlan.create(40.0, [])
	# The launch has a screen of its own.
	return await _soon(func() -> bool: return not host.fade.is_busy() and not papo.fade.is_busy(), "out on the water")


func test_each_peers_landing_says_its_own_things_in_turn_and_the_last_none() -> void:
	_two_stops()
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_id: int = shells.peer_id(papo)
	if not await _launch(host, papo, [HOST, papo_id] as Array[int]):
		return
	var ears: Array[Ear] = [_hear(host), _hear(papo)]
	# This crossing makes a navigator of the guest, and not of the host.
	var practica := Practica.of(host.session.body(papo_id))
	practica._xp[DataEnums.Skill.NAVIGATION] = practica.tuning.xp_for(practica.level(DataEnums.Skill.NAVIGATION) + 1) - 1
	(host.crossings[0] as Crossing).elapsed_s = 39.5
	await _soon(func() -> bool: return ears[1].ids.size() >= 3 and ears[0].ids.size() >= 2, "both have landed", LAND_S)
	assert_eq(ears[1].ids, LANDING, "the guest: the landing, the act, the level")
	assert_eq(ears[1].dark, [true, false, false] as Array[bool], "the last two with the picture clear")
	assert_eq(ears[0].ids, [&"arrival", &"act_change"] as Array[StringName], "the host learnt nothing new")
	assert_eq(ears[0].dark, [true, false] as Array[bool])
	# On the last stop the guest leaves first: they land, and the host is still on the sand.
	await wait_physics_frames(5)
	shells.silence_input()
	for ear: Ear in ears:
		ear.ids.clear()
	if not await _launch(host, papo, [papo_id] as Array[int]):
		return
	(host.crossings[0] as Crossing).elapsed_s = 39.5
	await _soon(func() -> bool: return ears[1].ids.has(&"arrival"), "the guest is over there")
	assert_false(papo.session.run_over or host.session.run_over, "and the run goes on")
	await wait_seconds(0.5)
	assert_eq(ears[1].ids, [&"arrival"] as Array[StringName])
	assert_eq(ears[0].ids, NONE, "the host has not gone anywhere")


func test_the_landing_that_ends_the_run_is_silent_on_both_peers_but_for_its_tune() -> void:
	ShortJourney.use()
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_id: int = shells.peer_id(papo)
	host.travel.travel(&"coast_cay")
	if not await _soon(func() -> bool: return papo.travel.history.current_index() == 2 and host.travel.history.current_index() == 2, "the last stop", LAND_S):
		return
	await wait_physics_frames(5)
	shells.silence_input()
	if not await _launch(host, papo, [HOST, papo_id] as Array[int]):
		return
	var ears: Array[Ear] = [_hear(host), _hear(papo)]
	for id: int in [HOST, papo_id]:
		var practica := Practica.of(host.session.body(id))
		practica._xp[DataEnums.Skill.NAVIGATION] = practica.tuning.xp_for(practica.level(DataEnums.Skill.NAVIGATION) + 1) - 1
	var told: Array[StringName] = []
	var note := func(id: StringName) -> void: told.append(id)
	AudioManager.sfx_played.connect(note)
	(host.crossings[0] as Crossing).elapsed_s = 39.5
	await _soon(func() -> bool: return host.flow == GameShell.Flow.SUMMARY and papo.flow == GameShell.Flow.SUMMARY, "home", LAND_S)
	await wait_seconds(0.5)
	AudioManager.sfx_played.disconnect(note)
	for ear: Ear in ears:
		assert_eq(ear.ids, NONE, "no arrival, no level")
	assert_true(told.has(&"landing_tune"), "its own tune")
	for id: StringName in LANDING:
		assert_false(told.has(id), String(id))


## Whoever died before it has no tune for that landing: they watch their friend come ashore, and hear it.
func test_a_dead_guest_hears_the_friend_they_watch_land_last() -> void:
	ShortJourney.use()
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_id: int = shells.peer_id(papo)
	host.travel.travel(&"coast_cay")
	if not await _soon(func() -> bool: return papo.travel.history.current_index() == 2 and host.travel.history.current_index() == 2, "the last stop", LAND_S):
		return
	await wait_physics_frames(5)
	shells.silence_input()
	host.session.body(papo_id).meters.dead = true
	await _soon(func() -> bool: return papo.session.watched == papo.session.body(HOST), "the guest watches the host")
	if not await _launch(host, papo, [HOST] as Array[int]):
		return
	var ears: Array[Ear] = [_hear(host), _hear(papo)]
	var told: Array[StringName] = []
	var note := func(id: StringName) -> void: told.append(id)
	AudioManager.sfx_played.connect(note)
	(host.crossings[0] as Crossing).elapsed_s = 39.5
	await _soon(func() -> bool: return host.flow == GameShell.Flow.SUMMARY and papo.flow == GameShell.Flow.SUMMARY, "home", LAND_S)
	await wait_seconds(0.5)
	AudioManager.sfx_played.disconnect(note)
	assert_eq(ears[0].ids, NONE, "the host has the landing's tune")
	assert_eq(told.count(&"landing_tune"), 1, "and nobody else has")
	assert_eq(ears[1].ids, [&"arrival"] as Array[StringName], "the guest hears them land")


# --- in two bare sessions -----------------------------------------------------------------------------

func _on_land(session: CoopSession) -> void:
	session.terrain = IslandLayout.build(LAYOUT).terrain


func _pair() -> CoopSession:
	net = NetHarness.new(self)
	net.add_host(_on_land)
	var guest := await net.join(_on_land)
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	return guest


# A creature of the host's that nothing moves, and its copy on the guest's screen.
func _spawn(guest: CoopSession, id: StringName, at: Vector2, state: int) -> Array[Creature]:
	var host: CoopSession = net.sessions[0]
	var made: Creature = host.spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, at)
	made.set_physics_process(false)
	made.state_id = state
	await _soon(func() -> bool:
		var theirs := guest.entities.get_node_or_null(NodePath(made.name)) as Creature
		return theirs != null and theirs.state_id == state and theirs.global_position.distance_to(at) < 1.0, "%s on both" % id)
	return [made, guest.entities.get_node_or_null(NodePath(made.name)) as Creature]


func _music(session: CoopSession) -> DangerMusic:
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child(recorder)
	recorder.set_process(false)
	listeners.append(recorder)
	var music := DangerMusic.new()
	music.audio = recorder
	add_child(music)
	music.set_process(false)
	listeners.append(music)
	music.bind(session, session.multiplayer.get_unique_id())
	# 2026-12-23, change otra-conga: two tunes by turns, and the dice say which begins.
	music.begin_with(0)
	return music


# The level asked of the danger's tune, whichever of them it is by now (otra-conga).
func _danger(music: DangerMusic) -> float:
	return music.audio.music_target(music.danger_turns.now())


# 2026-12-23, change otra-conga: a raider in place of a soldier who looks for somebody, who is heard on tiptoe now (test_otra_conga_net.gd).
func test_the_raider_beside_the_guest_is_loud_for_the_guest_and_far_for_the_host() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var here: Vector2 = host.body(HOST).global_position
	var there: Vector2 = here + Vector2(40.0 * TILE, 0.0)
	host.body(net.peer_id(guest)).global_position = there
	await _soon(func() -> bool: return net.own_body(guest).global_position.distance_to(there) < 1.0, "the guest stands far off")
	var pair: Array[Creature] = await _spawn(guest, &"raid_crab", there + Vector2(3.0 * TILE, 0.0), NightRaid.State.MARCH)
	var on_host := _music(host)
	var on_guest := _music(guest)
	assert_eq([on_host.threat_kind(), on_guest.threat_kind()], [DangerMusic.Threat.FAR, DangerMusic.Threat.NEAR])
	for i: int in roundi((DANGER.ease_after_s + DANGER.ease_over_s + 1.0) / 0.5):
		on_host.step(0.5)
		on_guest.step(0.5)
	assert_almost_eq(_danger(on_host), DANGER.danger_level * DANGER.ease_level, 0.0001, "eased")
	assert_eq(_danger(on_guest), DANGER.danger_level, "whole")
	# It walks to the host.
	pair[0].global_position = here + Vector2(4.0 * TILE, 0.0)
	await _soon(func() -> bool: return pair[1].global_position.distance_to(pair[0].global_position) < 1.0, "the guest sees it there")
	on_host.step(0.1)
	on_guest.step(0.1)
	assert_eq(_danger(on_host), DANGER.danger_level, "at once")
	assert_eq(on_guest.threat_kind(), DangerMusic.Threat.FAR)


func test_the_guest_waits_for_the_same_boat_as_the_host() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var pair: Array[Creature] = await _spawn(guest, &"patrol_boat", Vector2(900.0, 40.0), PatrolRoute.State.LAP)
	if pair[1] == null:
		return
	var period: float = pair[0].data.patrol.route_period_s
	for case: Array in [[PatrolRoute.State.AWAY, period - 12.0, 12.0], [PatrolRoute.State.LAP, 100.0, period - 100.0], [PatrolRoute.State.HORIZON, 3.0, 0.0], [PatrolRoute.State.AWAY, 0.0, PatrolForecast.NONE]]:
		pair[0].state_id = case[0]
		pair[0].route_t = case[1]
		await _soon(func() -> bool: return pair[1].state_id == case[0] and is_equal_approx(pair[1].route_t, case[1]), "its clock on the guest's screen")
		for each: Creature in pair:
			assert_almost_eq(PatrolForecast.seconds_to_horizon(each), float(case[2]), 0.01)
			assert_eq(PatrolForecast.is_kept_in(each), case[2] == PatrolForecast.NONE, "in port, on both")


func test_the_guest_hears_no_all_clear_over_another_boats_alarm() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var boat: Array[Creature] = await _spawn(guest, &"patrol_boat", Vector2(900.0, 40.0), PatrolRoute.State.LAP)
	var other: Array[Creature] = await _spawn(guest, &"patrol_boat", Vector2(40.0, 900.0), PatrolRoute.State.LAP)
	var ears: Array[Ear] = []
	for session: CoopSession in [host, guest]:
		var ear := Ear.new()
		ear.only = WORDS
		add_child(ear)
		listeners.append(ear)
		var sounds := RunSounds.new()
		sounds.audio = ear
		add_child(sounds)
		listeners.append(sounds)
		sounds.bind(session, session.multiplayer.get_unique_id())
		ears.append(ear)
	await wait_seconds(RunSounds.CLIENT_SETTLE_S + 0.3)
	# One gives up, and the other sees somebody in the same breath.
	boat[0].alert_serial += 1
	await wait_seconds(0.1)
	other[0].state_id = PatrolRoute.State.ALERT_LOCK
	other[0].alert_serial += 1
	await _soon(func() -> bool: return ears.all(func(ear: Ear) -> bool: return ear.ids.has(&"patrol_alert")), "the alarm on both")
	await wait_seconds(GUARDS.one_moment_s + 0.5)
	for ear: Ear in ears:
		assert_eq(ear.ids, [&"patrol_alert"] as Array[StringName], "and nothing else")
		ear.ids.clear()
	# Now that one gives up too.
	other[0].state_id = PatrolRoute.State.LAP
	other[0].alert_serial += 1
	await _soon(func() -> bool: return ears.all(func(ear: Ear) -> bool: return ear.ids.has(&"patrol_calm")), "the all-clear on both")
	await wait_seconds(0.5)
	for ear: Ear in ears:
		assert_eq(ear.ids, [&"patrol_calm"] as Array[StringName], "once")

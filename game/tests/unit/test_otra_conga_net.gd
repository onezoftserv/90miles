extends GutTest
## otra-conga (audio "People who look are heard on tiptoe", "The danger has two tunes", "The patrol has two marches",
## "The first beach has two mornings") over ENet on localhost, a host and a guest: who hears what depends on the peer, and
## each works it out from what it holds already and from its own profile. The lone player's cases are in
## test_otra_conga_solo.gd. Sound only.

const LAYOUT: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const DANGER: DangerMusicTuning = preload("res://resources/danger_music_tuning.tres")
const TUNES: VitrolaTuning = preload("res://resources/vitrola_tuning.tres")
const TIMEOUT_S: float = 8.0
const SYNC_S: float = 20.0
const TILE: float = 16.0
const HOST: int = CoopSession.HOST_ID

var net: NetHarness = null
var shells: ShellHarness = null
var listeners: Array[Node] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(240.0)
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
		var save := shells.shells[0].group_save()
		shells.teardown()
		save.forget()
		shells = null
	RunSave.enabled = false
	get_tree().paused = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func _soon(what: Callable, why: String, within_s: float = TIMEOUT_S) -> bool:
	var ok: bool = await wait_until(what, within_s)
	assert_true(ok, why)
	return ok


# --- in two bare sessions --------------------------------------------------------------------------------

func _on_land(session: CoopSession) -> void:
	session.terrain = IslandLayout.build(LAYOUT).terrain


# A host and a guest forty tiles apart.
func _pair() -> CoopSession:
	net = NetHarness.new(self)
	var host: CoopSession = net.add_host(_on_land)
	var guest := await net.join(_on_land)
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	var there: Vector2 = host.body(HOST).global_position + Vector2(40.0 * TILE, 0.0)
	host.body(net.peer_id(guest)).global_position = there
	await _soon(func() -> bool: return net.own_body(guest).global_position.distance_to(there) < 1.0, "the guest stands far off")
	return guest


# A creature of the host's that nothing moves, and its copy on the guest's screen.
func _spawn(guest: CoopSession, id: StringName, at: Vector2, state: int) -> Array[Creature]:
	var made: Creature = net.sessions[0].spawn_creature(GameState.content.get_entry(&"creatures", id) as CreatureData, at)
	made.set_physics_process(false)
	made.state_id = state
	await _seen(guest, made)
	return [made, _copy(guest, made)]


func _copy(guest: CoopSession, made: Creature) -> Creature:
	return guest.entities.get_node_or_null(NodePath(made.name)) as Creature


func _seen(guest: CoopSession, made: Creature) -> void:
	await _soon(func() -> bool:
		var theirs := _copy(guest, made)
		return theirs != null and theirs.state_id == made.state_id and theirs.global_position.distance_to(made.global_position) < 1.0, "%s on both" % made.data.id)


func _music(session: CoopSession, first: int) -> DangerMusic:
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
	music.begin_with(first)
	return music


func _run(musics: Array[DangerMusic], seconds: float) -> void:
	for i: int in roundi(seconds / 0.1):
		for music: DangerMusic in musics:
			music.step(0.1)
			music.audio.step_loops(0.1)


func _asked(music: DangerMusic) -> Array[StringName]:
	return (DANGER.danger_tunes() + DANGER.patrol_tunes() + ([DANGER.hunt_id, DANGER.boss_id] as Array[StringName])).filter(func(id: StringName) -> bool: return music.audio.music_target(id) > 0.0)


func test_whoever_he_runs_after_hears_the_conga_and_the_other_the_search() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var here: Vector2 = host.body(HOST).global_position
	var there: Vector2 = here + Vector2(40.0 * TILE, 0.0)
	var pair: Array[Creature] = await _spawn(guest, &"shore_soldier", there + Vector2(6.0 * TILE, 0.0), SearchCapture.State.SEARCH)
	var soldier: Creature = pair[0]
	# Each peer's own dice: here the host's danger begins with one tune and the guest's with the other.
	var on_host := _music(host, 0)
	var on_guest := _music(guest, 1)
	var both: Array[DangerMusic] = [on_host, on_guest]
	_run(both, 8.0)
	assert_eq([_asked(on_host), _asked(on_guest)], [[DANGER.hunt_id], [DANGER.hunt_id]] as Array, "he looks for somebody, and both are on tiptoe")
	soldier.state_id = SearchCapture.State.CHASE
	await _seen(guest, soldier)
	_run(both, 1.0)
	assert_eq(_asked(on_host), [DANGER.hunt_id] as Array[StringName], "he is after the guest")
	assert_eq(_asked(on_guest), [DANGER.danger_others[0]] as Array[StringName], "who hears it at once")
	# He turns up beside the host instead.
	soldier.global_position = here + Vector2(5.0 * TILE, 0.0)
	await _seen(guest, soldier)
	_run(both, 1.0)
	assert_eq(_asked(on_host), [DANGER.danger_id] as Array[StringName])
	assert_eq(_asked(on_guest), [DANGER.danger_others[0]] as Array[StringName], "for a few seconds more")
	_run(both, DANGER.hunt_after_s)
	assert_eq(_asked(on_host), [DANGER.danger_id] as Array[StringName])
	assert_eq(_asked(on_guest), [DANGER.hunt_id] as Array[StringName], "and then the guest has only the search")
	# He has the host, and takes them to the boat.
	soldier.state_id = SearchCapture.State.ESCORT
	await _seen(guest, soldier)
	_run(both, 1.0)
	assert_eq(_asked(on_guest), [DANGER.danger_others[0]] as Array[StringName], "a friend who is taken away is everybody's hurry")


## The soldier has sat the host in the dinghy and looks for the guest, forty tiles off. The host is his prisoner and the
## guest can still free them: each knows it from the capture that every peer is told of.
func test_a_friend_who_sits_in_the_dinghy_is_no_search_for_either() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var caught: PlayerBody = host.body(HOST)
	var pair: Array[Creature] = await _spawn(guest, &"shore_soldier", caught.global_position + Vector2(4.0 * TILE, 0.0), SearchCapture.State.ESCORT)
	var soldier: Creature = pair[0]
	caught.set_captive(true, soldier)
	var both: Array[DangerMusic] = [_music(host, 0), _music(guest, 1)]
	var conga: Array = [[DANGER.danger_id], [DANGER.danger_others[0]]]
	_run(both, 2.0)
	assert_eq(both.map(_asked), conga, "led away")
	caught.seat_captive(caught.global_position)
	soldier.state_id = SearchCapture.State.SEARCH
	await _seen(guest, soldier)
	await _soon(func() -> bool: return guest.body(HOST).can_be_freed(), "the guest knows that they are held")
	_run(both, DANGER.hunt_after_s + 2.0)
	assert_eq(both.map(_asked), conga, "and sat down there")
	caught.set_captive(false)
	await _soon(func() -> bool: return not guest.body(HOST).captive, "the guest knows that they are free")
	_run(both, DANGER.hunt_after_s + 1.0)
	assert_eq(both.map(_asked), [[DANGER.hunt_id], [DANGER.hunt_id]] as Array, "free again, both are looked for")


## A docked boat has its light on the guest, and its squad looks for people elsewhere. Whom the light follows is the host's
## alone to know; that it is on the guest, the guest sees.
func test_the_light_of_a_docked_boat_is_a_search_only_for_whoever_is_out_of_it() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var there: Vector2 = host.body(HOST).global_position + Vector2(40.0 * TILE, 0.0)
	await _spawn(guest, &"shore_soldier", there + Vector2(0.0, 40.0 * TILE), SearchCapture.State.SEARCH)
	var pair: Array[Creature] = await _spawn(guest, &"patrol_boat", there + Vector2(6.0 * TILE, 0.0), PatrolRoute.State.DOCKED)
	var boat: Creature = pair[0]
	boat.beam = 180.0
	boat.light_on = true
	await _soon(func() -> bool: return pair[1].light_on and is_equal_approx(pair[1].beam, 180.0), "the light on both")
	var both: Array[DangerMusic] = [_music(host, 0), _music(guest, 1)]
	_run(both, DANGER.hunt_after_s + 2.0)
	assert_eq(both.map(_asked), [[DANGER.hunt_id], [DANGER.danger_others[0]]] as Array, "it is on the guest")
	boat.beam = 0.0
	await _soon(func() -> bool: return is_zero_approx(pair[1].beam), "the light turns away on both")
	_run(both, DANGER.hunt_after_s + 1.0)
	assert_eq(both.map(_asked), [[DANGER.hunt_id], [DANGER.hunt_id]] as Array, "and has gone on")


func test_a_boat_far_from_one_and_near_the_other() -> void:
	var guest: CoopSession = await _pair()
	var host: CoopSession = net.sessions[0]
	var there: Vector2 = host.body(HOST).global_position + Vector2(40.0 * TILE, 0.0)
	var pair: Array[Creature] = await _spawn(guest, &"patrol_boat", there + Vector2(6.0 * TILE, 0.0), PatrolRoute.State.LAP)
	var on_host := _music(host, 0)
	var on_guest := _music(guest, 1)
	var both: Array[DangerMusic] = [on_host, on_guest]
	_run(both, 3.0)
	assert_eq(_asked(on_host), [] as Array[StringName], "out of earshot")
	assert_eq(_asked(on_guest), [DANGER.patrol_others[0]] as Array[StringName], "a march, the guest's own")
	pair[0].state_id = PatrolRoute.State.ALERT_LOCK
	await _seen(guest, pair[0])
	_run(both, 1.0)
	assert_eq(_asked(on_host), [DANGER.hunt_id] as Array[StringName], "its light is on a friend")
	assert_eq(_asked(on_guest), [DANGER.danger_others[0]] as Array[StringName], "its light is on the guest")
	pair[0].state_id = PatrolRoute.State.ALERT_SEARCH
	await _seen(guest, pair[0])
	_run(both, DANGER.hunt_after_s + 0.5)
	assert_eq([_asked(on_host), _asked(on_guest)], [[DANGER.hunt_id], [DANGER.hunt_id]] as Array, "it has lost them")


# --- in two real shells ------------------------------------------------------------------------------------

func _perfil(shell: GameShell) -> Perfil:
	return Perfil.load_from(Perfil.path_beside(shell.settings_path))


func _vitrola(shell: GameShell) -> Vitrola:
	return shell.hud.get_node(^"Vitrola") as Vitrola


func _in_run(guests_runs: int) -> Array[GameShell]:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	var known := _perfil(papo)
	known.runs = guests_runs
	assert_true(known.save())
	assert_true(await shells.begin_run(), "both in the run")
	return [host, papo]


## Whoever has played more runs is on another morning: the turns are each install's own, and nobody is asked for them.
func test_each_opens_with_their_own_morning() -> void:
	var pair := await _in_run(1)
	if pair.is_empty():
		return
	var openers: Array[StringName] = []
	for shell: GameShell in pair:
		var vitrola := _vitrola(shell)
		vitrola.set_process(false)
		assert_eq(int(vitrola.family_source.call()), DataEnums.ChainFamily.SANDBAR)
		vitrola.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
		vitrola.weather_source = func() -> StringName: return &"calm"
		vitrola.boats_source = func() -> Array[Node]: return [] as Array[Node]
		var service: Node = MANAGER_SCRIPT.new()
		add_child(service)
		service.set_process(false)
		listeners.append(service)
		vitrola._stop()
		vitrola.audio = service
		for i: int in roundi((TUNES.first_rest_s + 1.0) / 0.1):
			vitrola.step(0.1)
		openers.append(vitrola.tune)
	assert_eq(openers, [&"tune_sandbar", &"tune_sandbar_tres"] as Array[StringName], "the host's first run, and the guest's second")


## A guest whose host is gone has the run counted as it stood. Back in it, it is the same run still, with the same turn.
func test_a_guest_who_comes_back_is_in_the_same_run() -> void:
	RunSave.enabled = true
	var pair := await _in_run(1)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_eq(int(_vitrola(papo).run_source.call()), 2)
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	host.travel.travel(host.travel.next_id())
	await _soon(func() -> bool: return papo.travel.history.current_index() == 2, "the second island", SYNC_S)
	await wait_seconds(0.5)
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	shells.go_home(host)
	await _soon(func() -> bool: return papo.host_lost_screen != null, "Papo sees the host go", SYNC_S)
	await wait_physics_frames(2)
	assert_eq(_perfil(papo).runs, 2, "counted as it stood")
	papo._leave_host_lost()
	shells.go_home(papo)
	shells.go_on_group()
	shells.rejoin(papo)
	await _soon(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), "in the lobby again", SYNC_S)
	WeatherManager.sky.start_at(450.0)
	assert_true(await shells.begin_run(), "and in the run")
	await _soon(func() -> bool: return papo.travel.history.current_index() == 2, "where it was", SYNC_S)
	var vitrola := _vitrola(papo)
	assert_eq(int(vitrola.run_source.call()), 2, "the same run, not a third")
	vitrola.set_process(false)
	vitrola.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.NIGHT
	vitrola.weather_source = func() -> StringName: return &"calm"
	vitrola.step(0.1)
	assert_eq(vitrola._pool, VitrolaTuning.by_turn(TUNES.night, 1), "the night of its second run")

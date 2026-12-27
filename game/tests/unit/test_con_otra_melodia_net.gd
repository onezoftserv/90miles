extends GutTest
## con-otra-melodia (audio "The lobby has a tune of its own", "The cutter has the march and leaves a sigh", "The sea keeps
## its tune") over ENet on localhost, a host and a guest: each works out what it hears from what it holds already, and
## nothing more is sent. The lone player's cases are in test_con_otra_melodia_solo.gd. Sound only.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const DANGER: DangerMusicTuning = preload("res://resources/danger_music_tuning.tres")
const GUARDS: GuardSoundTuning = preload("res://resources/guard_sounds.tres")
const K := CrossingBeat.Kind
const LOBBY: StringName = &"music_lobby_domino"
const TITLE: StringName = &"music_title"
const TIMEOUT_S: float = 8.0
const SYNC_S: float = 20.0
const HOST: int = CoopSession.HOST_ID
## The cutter looks for them this long after its plan is set, so its call comes after a guest has settled.
const SWEEP_IN_S: float = 10.0

var net: NetHarness = null
var shells: ShellHarness = null
var islands: Array[SandbarIsland] = []
var listeners: Array[Node] = []
var rng := RandomNumberGenerator.new()
var asked: Array[StringName] = []
var tunes: Array[Vitrola] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(240.0)
	AudioManager.stop_loops()
	listeners.clear()
	tunes.clear()
	asked.clear()
	AudioManager.loop_level_set.connect(_on_asked)


func after_each() -> void:
	AudioManager.loop_level_set.disconnect(_on_asked)
	listeners.reverse()
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	listeners.clear()
	if net != null:
		net.teardown()
		net = null
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	if shells != null:
		shells.teardown()
		shells = null
	AudioManager.stop_loops()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func _on_asked(id: StringName, level: float) -> void:
	if level > 0.0 and (id == LOBBY or id == TITLE):
		asked.append(id)


func _soon(what: Callable, why: String, within_s: float = TIMEOUT_S) -> bool:
	var ok: bool = await wait_until(what, within_s)
	assert_true(ok, why)
	return ok


# --- the lobby, in two real shells -----------------------------------------------------------------------

# Both shells of the test ask the one service of the process: what each asks for is what is asked while it is the one to move.
func _asked_since() -> Array[StringName]:
	var list: Array[StringName] = asked.duplicate()
	asked.clear()
	return list


func test_the_host_and_the_guest_each_have_it_and_whoever_leaves_has_the_titles() -> void:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	assert_eq(host.flow, GameShell.Flow.LOBBY)
	assert_eq(_asked_since(), [TITLE, LOBBY] as Array[StringName], "the host's title, and then the lobby it opened")
	assert_eq([AudioManager.loop_target(LOBBY), AudioManager.loop_target(TITLE)], [1.0, 0.0])
	# With nothing asked for, all there is from now on is the guest's.
	AudioManager.stop_loops()
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_eq(_asked_since(), [TITLE, LOBBY] as Array[StringName], "the guest's title, which stays while it joins, and the lobby's as it is in")
	assert_eq([AudioManager.loop_target(LOBBY), AudioManager.loop_target(TITLE)], [1.0, 0.0])
	shells.go_home(papo)
	assert_eq(papo.flow, GameShell.Flow.TITLE)
	assert_eq(_asked_since(), [TITLE] as Array[StringName], "who leaves has the title's again")
	assert_eq(AudioManager.loop_target(LOBBY), 0.0)


func test_a_run_that_begins_stops_it_on_both_and_a_rematch_has_it_again() -> void:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_eq(AudioManager.loop_target(LOBBY), 1.0)
	assert_true(await shells.begin_run(), "both in the run")
	assert_eq([AudioManager.loop_target(LOBBY), AudioManager.loop_target(TITLE)], [0.0, 0.0])
	_asked_since()
	assert_true(await shells.end_run(), "both on the summary")
	assert_eq(_asked_since(), [] as Array[StringName], "the summary has a theme of its own")
	(host.screen as SummaryScreen).restart_requested.emit()
	assert_eq(host.flow, GameShell.Flow.LOBBY)
	assert_eq(_asked_since(), [LOBBY] as Array[StringName], "the host's lobby at once")
	# The guest's own summary, with its theme, is up until it goes to the boat.
	await _soon(func() -> bool:
		var summary := papo.screen as SummaryScreen
		if summary != null and summary.restart_button.visible:
			summary.shown_at_s -= SummaryScreen.ACCEPT_DELAY_S
			summary.restart_button.pressed.emit()
		return papo.flow == GameShell.Flow.LOBBY, "in the lobby for another", SYNC_S)
	assert_eq([AudioManager.loop_target(LOBBY), AudioManager.loop_target(TITLE)], [1.0, 0.0])
	assert_eq(AudioManager.loop_target(AudioManager.bank.lost_music), 0.0)


func test_a_guest_whose_host_goes_has_the_titles() -> void:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	shells.go_home(host)
	AudioManager.stop_loops()
	_asked_since()
	await _soon(func() -> bool: return papo.flow != GameShell.Flow.LOBBY, "Papo is told", SYNC_S)
	assert_eq(AudioManager.loop_target(LOBBY), 0.0)
	assert_eq(AudioManager.loop_target(TITLE), 1.0, "sent out of it, with the title's tune: %s" % GameShell.Flow.find_key(papo.flow))


# --- the cutter, in two bare sessions ----------------------------------------------------------------------

func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.with_creatures = false
	island.furnish(session)
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		Crossing.launch(session, route, peers, float(route.vessel_integrity), DataEnums.DistanceBand.COAST, rng))


# Host and guest on one raft whose plan has a cutter and nothing more. Empty when it could not be.
func _aboard() -> Array[Crossing]:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	var guest := await net.join(_setup)
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(HOST)
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.start_route_for(HOST, &"raft"), "the raft leaves with both")
	var path := NodePath(Crossing.node_name_for(0))
	await _soon(func() -> bool:
		var found := guest.get_node_or_null(path) as Crossing
		return found != null and found.plan != null, "the guest has the crossing")
	var ours := host.get_node_or_null(path) as Crossing
	var theirs := guest.get_node_or_null(path) as Crossing
	if ours == null or theirs == null:
		return []
	var sweep_at: float = ours.elapsed_s + SWEEP_IN_S
	for crossing: Crossing in [ours, theirs]:
		crossing.plan = CrossingPlan.create(600.0, [CrossingBeat.create(sweep_at, K.CUTTER, 0, CrossingBeat.Side.EAST)] as Array[RefCounted])
	return [ours, theirs]


# What `session`'s peer hears: its musics and its RunSounds on a service of its own, in real time.
func _listen(session: CoopSession, into: Array[StringName]) -> DangerMusic:
	var peer: int = net.peer_id(session)
	var service: Node = MANAGER_SCRIPT.new()
	add_child(service)
	listeners.append(service)
	service.sfx_played.connect(func(id: StringName) -> void: into.append(id))
	var music := DangerMusic.new()
	music.audio = service
	var vitrola := Vitrola.new()
	vitrola.audio = service
	vitrola.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	vitrola.weather_source = func() -> StringName: return &"calm"
	tunes.append(vitrola)
	var sounds := RunSounds.new()
	sounds.audio = service
	for listener: Node in [music, vitrola, sounds]:
		add_child(listener)
		listeners.append(listener)
		listener.call(&"bind", session, peer)
	return music


func _march(music: DangerMusic) -> float:
	return music.audio.music_target(music.patrol_turns.now())


func test_both_aboard_have_the_march_and_one_sigh() -> void:
	var pair: Array[Crossing] = await _aboard()
	if pair.is_empty():
		fail_test("no crossing")
		return
	var heard: Array[Array] = []
	var musics: Array[DangerMusic] = []
	for crossing: Crossing in pair:
		var into: Array[StringName] = []
		heard.append(into)
		musics.append(_listen(crossing.session(), into))
	assert_eq([_march(musics[0]), _march(musics[1])], [0.0, 0.0], "its call is still ahead")
	await _soon(func() -> bool: return _march(musics[0]) >= 1.0 and _march(musics[1]) >= 1.0, "the march on both, all of it by the time it looks for them", SWEEP_IN_S + 5.0)
	for crossing: Crossing in pair:
		assert_true(crossing.cutter.phase(crossing) in [CrossingCutter.Phase.CALLED, CrossingCutter.Phase.SWEEP, CrossingCutter.Phase.CHASE])
	# The host's cutter loses them. Its word reaches the guest as every outcome does.
	var ours: Crossing = pair[0]
	await _soon(func() -> bool: return ours.cutter.spotted_at_s >= 0.0, "it sees them", 15.0)
	await _soon(func() -> bool:
		# Held in the dark, where the paddles would take them.
		if ours.cutter.outcome == CrossingCutter.Outcome.NONE:
			ours.steer.position = ours.cutter.dark_lane(ours) - 2.0
		return pair.all(func(crossing: Crossing) -> bool: return crossing.cutter.phase(crossing) == CrossingCutter.Phase.LOST), "lost, on both", 15.0)
	await _soon(func() -> bool: return _march(musics[0]) == 0.0 and _march(musics[1]) == 0.0, "and the march is over on both")
	await wait_seconds(1.5)
	# The call came in the first quiet of the crossing, which waited under the march and goes on after it.
	await _soon(func() -> bool: return tunes.all(func(vitrola: Vitrola) -> bool: return vitrola.tune == &"sea_day"), "the sea's tune on both")
	for list: Array in heard:
		assert_eq(list.count(GUARDS.lost_id), 1, "one sigh each")
		assert_eq(list.count(&"cutter_siren"), 1)

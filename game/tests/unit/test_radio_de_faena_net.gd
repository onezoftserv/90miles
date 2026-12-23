extends GutTest
## radio-de-faena over ENet on localhost (NetHarness), a host and one client, closing the change's
## task 4.1: each peer reads only its own work tells and its own danger state. Each peer has the
## shell's wiring of its own (a WorkFx whose ticks feed a WorkRadio, and a DangerMusic whose state
## and patrol layer quiet it), playing into an AudioManager instance of its own as a recorder, so
## what each peer asked for can be told apart in one process. Each peer has a bench at the same
## path; by day:
## - the host works a fire site, whose synced progress both peers' WorkFx see: each radio plays at
##   the level of its own player's distance from the site, as the host's state puts that player;
## - a chase beside the client's player turns the client's danger state and silences the client's
##   radio only; the host's radio plays on;
## - the host player's take-down by the bench is work on both (faena-ajena: a client lands a teammate's
##   hold too), and both radios come up; one let go before its first tick is work on neither.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const TILE: float = 16.0
const TIMEOUT_S: float = 5.0
const BENCH_NAME: StringName = &"HutWorkbench"
const BENCH_CELL: Vector2i = Vector2i(6, 6)
## Inside the cell south of the bench, within its reach (as test_build_site_net.gd).
const AT_BENCH: Vector2 = Vector2(0.0, 10.0)
## A small share of the fire's build each frame: pushed to the client every few frames, far from done.
const WORK_PER_FRAME: float = 0.0015
const DAY := DataEnums.DayPhase.DAY

var net: NetHarness
var host: CoopSession
var client: CoopSession
var client_id: int = 0
## Each peer's radio, music, work tells and recorder, by peer id.
var radios: Dictionary[int, WorkRadio] = {}
var musics: Dictionary[int, DangerMusic] = {}
var tells: Dictionary[int, WorkFx] = {}
var recorders: Dictionary[int, Node] = {}
## The host's site being worked each frame, while set.
var worked: BuildSite = null
# Freed before the sessions they read, newest first.
var listeners: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	radios.clear()
	musics.clear()
	tells.clear()
	recorders.clear()
	listeners.clear()
	worked = null
	get_tree().process_frame.connect(_work_frame)


func after_each() -> void:
	get_tree().process_frame.disconnect(_work_frame)
	worked = null
	listeners.reverse()
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	listeners.clear()
	net.teardown()
	WeatherManager.stop()


func _work_frame() -> void:
	if is_instance_valid(worked) and not worked.is_queued_for_deletion():
		worked.work(WORK_PER_FRAME)


# Every peer: the spawn points by the bench and the bench at the same path.
func _setup(session: CoopSession) -> void:
	var bench_at: Vector2 = IslandLayout.cell_center(BENCH_CELL)
	session.spawn_points = [bench_at + AT_BENCH, bench_at + Vector2(-2.0 * TILE, 0.0), bench_at + Vector2(0.0, -2.0 * TILE), bench_at + Vector2(2.0 * TILE, 0.0)] as Array[Vector2]
	var bench := Workbench.new()
	bench.name = BENCH_NAME
	bench.position = bench_at
	session.add_child(bench)


func _pair() -> bool:
	host = net.add_host(_setup)
	client = await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return false
	assert_true(await net.settle())
	net.silence_input()
	client_id = net.peer_id(client)
	_listen(host)
	_listen(client)
	return true


# This peer's work tells, music and radio, wired as GameShell wires them, into a recorder of its own.
func _listen(session: CoopSession) -> void:
	var peer: int = net.peer_id(session)
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child(recorder)
	listeners.append(recorder)
	var music := DangerMusic.new()
	music.audio = recorder
	add_child(music)
	listeners.append(music)
	music.bind(session, peer)
	var fx := WorkFx.new()
	fx.audio = recorder
	add_child(fx)
	listeners.append(fx)
	fx.bind(session, peer)
	var radio := WorkRadio.new()
	radio.audio = recorder
	radio.danger_state = music.state
	radio.patrol_source = music.patrol_level
	radio.phase_source = func() -> DataEnums.DayPhase: return DAY
	add_child(radio)
	listeners.append(radio)
	radio.bind(session, peer)
	fx.ticked.connect(radio.note_work)
	recorders[peer] = recorder
	musics[peer] = music
	tells[peer] = fx
	radios[peer] = radio


func _level(peer: int) -> float:
	return recorders[peer].loop_target(radios[peer].programme())


# Puts each player where `spots` says on the host and waits until the client has them there.
func _place(spots: Dictionary[int, Vector2]) -> bool:
	for peer: int in spots:
		host.body(peer).global_position = spots[peer]
	var placed := func() -> bool:
		for peer: int in spots:
			if client.body(peer).global_position.distance_to(spots[peer]) > 1.0:
				return false
		return true
	return await wait_until(placed, TIMEOUT_S)


# The host's player places a fire site at the bench with every input in; the host's site and the
# client's copy.
func _fire_site() -> Array[BuildSite]:
	var builder := host.body(CoopSession.HOST_ID)
	var bench := host.get_node(NodePath(BENCH_NAME)) as Workbench
	builder.global_position = bench.global_position + AT_BENCH
	assert_true(host.craft_for(CoopSession.HOST_ID, &"fire", host.get_path_to(bench)), "the host places a fire site")
	var site: BuildSite = null
	for node: Node in host.entities.get_children():
		if node is BuildSite:
			site = node as BuildSite
	assert_not_null(site)
	if site == null:
		return []
	builder.inventory.add(&"driftwood", 3)
	builder.inventory.add(&"dry_grass", 1)
	site.deposit(builder)
	assert_true(site.inputs_complete())
	var copied := func() -> bool: return client.entities.get_node_or_null(NodePath(site.name)) is BuildSite
	assert_true(await wait_until(copied, TIMEOUT_S), "the site reaches the client")
	var theirs := client.entities.get_node_or_null(NodePath(site.name)) as BuildSite
	if theirs == null:
		return []
	return [site, theirs]


func test_each_radio_follows_its_own_players_distance_from_the_shared_build() -> void:
	if not await _pair():
		return
	var sites := await _fire_site()
	if sites.is_empty():
		return
	var site: BuildSite = sites[0]
	var tuning: WorkRadioTuning = radios[CoopSession.HOST_ID].tuning
	var mid_tiles: float = (tuning.near_tiles + tuning.far_tiles) / 2.0
	var spots: Dictionary[int, Vector2] = {CoopSession.HOST_ID: site.global_position + Vector2(TILE, 0.0), client_id: site.global_position + Vector2(0.0, mid_tiles * TILE)}
	assert_true(await _place(spots), "the host beside the site, the client farther out")
	assert_eq(_level(CoopSession.HOST_ID), 0.0, "no work yet: no radio")
	assert_eq(_level(client_id), 0.0)
	worked = site
	var both := func() -> bool: return _level(CoopSession.HOST_ID) > 0.0 and _level(client_id) > 0.0
	assert_true(await wait_until(both, TIMEOUT_S), "the build's synced progress is work on both peers")
	assert_gt(tells[client_id].tick_count, 0, "the client's own work tells landed")
	assert_eq(_level(CoopSession.HOST_ID), tuning.level, "full beside the camp")
	var expected: float = tuning.level_at(host.body(client_id).global_position.distance_to(site.global_position) / TILE)
	assert_between(expected, 0.01, tuning.level - 0.01, "the client's player stands in the fade")
	assert_almost_eq(_level(client_id), expected, 0.02, "the client's level is what the host's state of its player implies")
	spots[client_id] = site.global_position + Vector2(0.0, (tuning.far_tiles + 4.0) * TILE)
	assert_true(await _place(spots))
	var out := func() -> bool: return _level(client_id) == 0.0
	assert_true(await wait_until(out, TIMEOUT_S), "out of earshot on the client")
	assert_eq(_level(CoopSession.HOST_ID), tuning.level, "the host's radio follows the host's player only")


func test_the_clients_danger_silences_the_clients_radio_only() -> void:
	if not await _pair():
		return
	var sites := await _fire_site()
	if sites.is_empty():
		return
	var site: BuildSite = sites[0]
	var tuning: WorkRadioTuning = radios[CoopSession.HOST_ID].tuning
	var engage: float = musics[client_id].tuning.engage_tiles
	var host_at: Vector2 = site.global_position + Vector2(3.0 * TILE, 0.0)
	var client_at: Vector2 = site.global_position + Vector2(-3.0 * TILE, 0.0)
	assert_true(await _place({CoopSession.HOST_ID: host_at, client_id: client_at} as Dictionary[int, Vector2]))
	worked = site
	var both := func() -> bool: return _level(CoopSession.HOST_ID) == tuning.level and _level(client_id) == tuning.level
	assert_true(await wait_until(both, TIMEOUT_S), "both players beside the camp hear the radio in full")
	# Within reach of the client's player, out of reach of the host's.
	var crab_at: Vector2 = client_at + Vector2(-(engage - 3.0) * TILE, 0.0)
	assert_gt(crab_at.distance_to(host_at), (engage + 2.0) * TILE)
	var crab: Creature = host.spawn_creature(GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData, crab_at)
	crab.state_id = crab.brain.names().find(&"CHASE")
	var quiet := func() -> bool: return musics[client_id].in_danger() and _level(client_id) == 0.0
	assert_true(await wait_until(quiet, TIMEOUT_S), "the client's own danger state turns its radio off")
	assert_false(musics[CoopSession.HOST_ID].in_danger(), "the host's player is out of the chase")
	assert_eq(_level(CoopSession.HOST_ID), tuning.level, "the host's radio plays on")


# faena-ajena: a teammate's hold lands on every peer, from the host's row of it, so both hear the radio.
func test_a_teammates_take_down_is_work_on_both_sides() -> void:
	if not await _pair():
		return
	var bench := host.get_node(NodePath(BENCH_NAME)) as Workbench
	var catcher := host.spawn_structure(GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData, bench.global_position + Vector2(3.0 * TILE, 0.0))
	assert_not_null(catcher)
	if catcher == null:
		return
	catcher.set_physics_process(false)
	var copied := func() -> bool: return client.entities.get_node_or_null(NodePath(catcher.name)) != null
	assert_true(await wait_until(copied, TIMEOUT_S), "the catcher reaches the client")
	var at_catcher: Vector2 = catcher.global_position - Vector2(8.0, 0.0)
	assert_true(await _place({CoopSession.HOST_ID: at_catcher, client_id: bench.global_position + Vector2(0.0, TILE)} as Dictionary[int, Vector2]))
	var tuning: WorkRadioTuning = radios[CoopSession.HOST_ID].tuning
	var taker := host.body(CoopSession.HOST_ID)
	var both := func() -> bool: return _level(CoopSession.HOST_ID) == tuning.level and _level(client_id) == tuning.level
	# Let go before the first tick of it: no work on either side.
	taker.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var begun := func() -> bool: return client.body(CoopSession.HOST_ID).work_shown.active()
	assert_true(await wait_until(begun, TIMEOUT_S), "the client sees the host's player begin")
	taker.intent = MoveIntent.create()
	await wait_seconds(tells[client_id].tuning.tick_every_s)
	assert_eq(tells[CoopSession.HOST_ID].tick_count, 0, "a hold let go at once is no work on the host")
	assert_eq(tells[client_id].tick_count, 0, "nor on the client")
	assert_eq(_level(client_id), 0.0, "and no radio plays")
	taker.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(await wait_until(both, TIMEOUT_S), "the host's player takes the catcher down by the bench: both radios")
	taker.intent = MoveIntent.create()
	assert_gt(tells[CoopSession.HOST_ID].tick_count, 0)
	assert_gt(tells[client_id].tick_count, 0, "the client lands the teammate's work too")

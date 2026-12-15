extends GutTest
## work-wobble over ENet on localhost (NetHarness), closing the change's task 4.2: a build's ticks on
## a client come from the progress the host pushes, across a real connection. A client's WorkFx
## lands ticks in wood (chips fly, the tick is heard, the worker's body takes the beat) while the
## host's player works a fire site, and stops once the work stops; a second client sees the first
## client's build, worked through its intents on the host, as that client does; and a late joiner
## sees no old work land from the progress it is sent on joining, even when its view runs before
## that progress arrives (obra-vieja). Short holds that are not builds (task 4.1) are not shown to a
## client and are not tested here. Each WorkFx runs on its own frames,
## as the shell's does, with an AudioManager of the test's own per peer, never an audio device.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const BENCH_NAME: StringName = &"HutWorkbench"
const BENCH_CELL: Vector2i = Vector2i(6, 6)
## Inside the cell south of the bench, within its reach.
const AT_BENCH: Vector2 = Vector2(0.0, 10.0)
const TIMEOUT_S: float = 5.0

var net: NetHarness
## One record per WorkFx made by `_view`, freed before the sessions.
var views: Array[WorkFx] = []
var recorders: Array[Node] = []


class ViewLog extends RefCounted:
	var ticks: Array[StringName] = []
	var chips: Array[int] = []
	var workers: Array[Array] = []
	var sounds: Array[StringName] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	HurtCues.reduce_flashes = false


func after_each() -> void:
	for view: WorkFx in views:
		if is_instance_valid(view):
			view.free()
	views.clear()
	for recorder: Node in recorders:
		if is_instance_valid(recorder):
			recorder.free()
	recorders.clear()
	net.teardown()


# Every peer: the spawn points and the bench at the same path.
func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var bench := Workbench.new()
	bench.name = BENCH_NAME
	bench.position = IslandLayout.cell_center(BENCH_CELL)
	session.add_child(bench)


# A WorkFx for `session` as `peer`'s player, running on its own frames, and what it logs.
func _view(session: CoopSession, peer: int) -> ViewLog:
	var log := ViewLog.new()
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child(recorder)
	recorders.append(recorder)
	recorder.sfx_placed.connect(func(id: StringName, _db: float, _pan: float, _pitch: float) -> void: log.sounds.append(id))
	var fx := WorkFx.new()
	fx.audio = recorder
	add_child(fx)
	views.append(fx)
	fx.bind(session, peer)
	fx.ticked.connect(func(_at: Vector2, material: StringName) -> void:
		log.ticks.append(material)
		log.chips.append(fx.chip_count())
		var near: Array[Node2D] = fx.worked_now()
		log.workers.append(fx.workers_of(near[0]) if near.size() == 1 else []))
	return log


# Host: the host's player places a fire site at the bench and fills it; the host's site.
func _host_places_fire(host: CoopSession) -> BuildSite:
	var builder := host.body(CoopSession.HOST_ID)
	builder.global_position = host.get_node(NodePath(BENCH_NAME)).global_position + AT_BENCH
	assert_true(host.craft_for(CoopSession.HOST_ID, &"fire", host.get_path_to(host.get_node(NodePath(BENCH_NAME)))), "the host places a fire site")
	var site := _site(host)
	assert_not_null(site)
	if site == null:
		return null
	builder.inventory.add(&"driftwood", 3)
	builder.inventory.add(&"dry_grass", 1)
	site.deposit(builder)
	assert_true(site.inputs_complete(), "every input is in")
	return site


# `session`'s unbuilt fire site, or null.
func _site(session: CoopSession) -> BuildSite:
	for node: Node in session.entities.get_children():
		if node is BuildSite and not node.is_queued_for_deletion() and (node as BuildSite).recipe.id == &"fire":
			return node as BuildSite
	return null


# `peer`'s player stands on `at` on the host and on `client`'s copy.
func _stand(host: CoopSession, client: CoopSession, peer: int, at: Vector2) -> void:
	host.body(peer).global_position = at
	client.body(peer).global_position = at


func test_a_client_sees_ticks_on_the_hosts_players_build_until_it_stops() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var site := _host_places_fire(host)
	if site == null:
		return
	var copy_of := func() -> bool: return _site(client) != null
	assert_true(await wait_until(copy_of, TIMEOUT_S), "the client holds the site")
	var copy := _site(client)
	var log := _view(client, net.peer_id(client))
	await wait_process_frames(5)
	assert_eq(log.ticks.size(), 0, "nothing is worked yet")
	# The host's player works the site; the host's frames advance it and push its progress.
	var builder := host.body(CoopSession.HOST_ID)
	builder.global_position = site.global_position
	assert_true(builder.crafter.start_work(site), "the host's player works the site")
	var ticked := func() -> bool: return log.ticks.size() >= 2
	assert_true(await wait_until(ticked, TIMEOUT_S), "the client lands ticks on the build")
	assert_gt(copy.progress(), 0.0, "from the progress the host pushed")
	assert_true(site.progress() >= copy.progress(), "the client's progress never leads the host's")
	assert_eq(log.ticks[0], &"wood", "in wood")
	assert_between(log.chips[0], 2, 3, "with two or three chips")
	assert_true(log.sounds.has(&"work_wood"), "the tick is heard on the client")
	var seen_builder := client.body(CoopSession.HOST_ID)
	assert_true(log.workers[0].has(seen_builder), "the teammate beside it is the worker")
	assert_false(log.workers[0].has(net.own_body(client)), "the client's own player is not")
	# The host's player walks off: the work stops and so do the client's ticks.
	builder.global_position = Vector2(SPAWNS[0])
	var stopped := func() -> bool: return not builder.crafter.is_crafting()
	assert_true(await wait_until(stopped, TIMEOUT_S), "out of reach, the work ends")
	var synced := func() -> bool: return absf(copy.progress() - site.progress()) < 0.000001
	assert_true(await wait_until(synced, TIMEOUT_S), "the client holds where it stopped")
	var quiet := func() -> bool: return views[0].worked_now().is_empty()
	assert_true(await wait_until(quiet, TIMEOUT_S), "the client sees nothing worked")
	var so_far: int = log.ticks.size()
	await wait_physics_frames(45)
	assert_eq(log.ticks.size(), so_far, "and lands no more ticks")
	assert_eq(views[0].chip_count(), 0, "its chips are gone")


func test_a_second_client_sees_the_first_clients_build() -> void:
	var host := net.add_host(_setup)
	var first := await net.join(_setup)
	assert_not_null(first)
	if first == null:
		return
	var second := await net.join(_setup)
	assert_not_null(second)
	if second == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var site := _host_places_fire(host)
	if site == null:
		return
	host.body(CoopSession.HOST_ID).global_position = Vector2(SPAWNS[0])
	var copies := func() -> bool: return _site(first) != null and _site(second) != null
	assert_true(await wait_until(copies, TIMEOUT_S), "both clients hold the site")
	var worker_id: int = net.peer_id(first)
	var own_log := _view(first, worker_id)
	var team_log := _view(second, net.peer_id(second))
	# The first client's player walks up and presses interact: its intent reaches the host.
	_stand(host, first, worker_id, site.global_position)
	var there := func() -> bool: return host.body(worker_id).global_position.distance_to(site.global_position) < 4.0
	assert_true(await wait_until(there, TIMEOUT_S))
	var own := net.own_body(first)
	own.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var working := func() -> bool: return host.body(worker_id).crafter.is_crafting()
	assert_true(await wait_until(working, TIMEOUT_S), "the host starts the first client's work on the site")
	own.intent = MoveIntent.create()
	var both := func() -> bool: return own_log.ticks.size() >= 2 and team_log.ticks.size() >= 2
	assert_true(await wait_until(both, TIMEOUT_S), "the worker and its teammate both land ticks")
	assert_eq(team_log.ticks[0], &"wood")
	assert_between(team_log.chips[0], 2, 3)
	assert_true(team_log.workers[0].has(second.body(worker_id)), "the teammate's view beats the worker's body")
	assert_false(team_log.workers[0].has(net.own_body(second)), "not its own")
	assert_true(own_log.workers[0].has(own), "the worker's own view beats its own body")
	assert_gt(_site(second).progress(), 0.0, "from the host's pushed progress")


func test_a_late_joiner_sees_new_work_land_and_none_while_idle() -> void:
	var host := net.add_host(_setup)
	var site := _host_places_fire(host)
	if site == null:
		return
	site.work(0.5)
	site.sync_now()
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	assert_true(await net.settle())
	var arrived := func() -> bool: return _site(late) != null and _site(late).progress() >= 0.5 - 0.0001
	assert_true(await wait_until(arrived, TIMEOUT_S), "the joiner holds the site's progress")
	var log := _view(late, net.peer_id(late))
	await wait_physics_frames(30)
	assert_eq(log.ticks.size(), 0, "a site at rest lands no tick")
	# New work on the host lands ticks on the joiner.
	var builder := host.body(CoopSession.HOST_ID)
	builder.global_position = site.global_position
	assert_true(builder.crafter.start_work(site))
	var ticked := func() -> bool: return log.ticks.size() >= 1
	assert_true(await wait_until(ticked, TIMEOUT_S), "new work does")
	assert_eq(log.ticks[0], &"wood")


# A joiner's view that runs before a synced site's state reaches it (the shell builds its WorkFx when
# the lobby message lands, a round trip before the site's reply) sees the site spawn at progress 0.
# It must not seed that: the host's reply would read as a rise and land a tick for work done before
# the joiner came (obra-vieja). The site's first state seeds, and only new work lands.
func test_a_late_joiners_view_lands_no_old_work() -> void:
	var host := net.add_host(_setup)
	var site := _host_places_fire(host)
	if site == null:
		return
	site.work(0.5)
	site.sync_now()
	var early: Array[ViewLog] = []
	var watched := func(session: CoopSession) -> void:
		_setup(session)
		early.append(_view(session, 0))
	var late := await net.join(watched)
	assert_not_null(late)
	if late == null:
		return
	assert_eq(early.size(), 1)
	var log: ViewLog = early[0]
	var arrived := func() -> bool: return _site(late) != null and _site(late).progress() >= 0.5 - 0.0001
	assert_true(await wait_until(arrived, TIMEOUT_S), "the joiner holds the site's progress")
	assert_true(_site(late).holds_state(), "and knows it is the host's")
	await wait_physics_frames(30)
	assert_eq(log.ticks.size(), 0, "the old progress lands no tick")
	assert_eq(log.sounds.size(), 0, "and is not heard")
	# New work on the host still lands on the joiner's view.
	var builder := host.body(CoopSession.HOST_ID)
	builder.global_position = site.global_position
	assert_true(builder.crafter.start_work(site))
	var ticked := func() -> bool: return log.ticks.size() >= 1
	assert_true(await wait_until(ticked, TIMEOUT_S), "new work does")
	assert_eq(log.ticks[0], &"wood")

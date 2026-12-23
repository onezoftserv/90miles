extends GutTest
## la-lancha-de-las-seis over the network (guardacostas-stealth "The six o'clock launch"; crossing "The
## radio brings the cutter"): real shells for a host and a client over ENet on localhost (ShellHarness),
## on a journey whose second stop is the lighthouse key, with the island's creatures on. The host's
## launch is stepped by hand from landing (its own ticks off, the sky stopped, the weather pinned calm).
## Papo sees it on the horizon and on its lap where the host has it, hears its one radio report and reads
## the report's line; the raft the pair launches after it meets the cutter on Papo's plan as on the
## host's, and the report is spent on both. The 1-player cases are in test_la_lancha_de_las_seis_solo.gd.

const FARO := preload("res://tests/unit/test_el_faro_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"lighthouse_caridad"
const LANCHA: StringName = &"lancha_de_las_seis"
const FLAG: StringName = &"lancha_seis_aviso"
const STEP_S: float = 0.1
const LAP := PatrolRoute.State.LAP
const HORIZON := PatrolRoute.State.HORIZON

var shells: ShellHarness
# The sky's time the host's launch is stepped at (seconds after six).
var _now_s: float = 0.0


func before_all() -> void:
	ChainVariants.pin(CHAIN, &"")


func after_all() -> void:
	ChainVariants.unpin_all()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(FARO._faro_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_lighthouse(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN)


# The launch `shell` has on its island (on a client, the copy the host's sync made), or null.
static func _lancha(shell: GameShell) -> Creature:
	for node: Node in shell.session.entities.get_children():
		var creature := node as Creature
		if creature != null and not creature.is_queued_for_deletion() and creature.data != null and creature.data.id == LANCHA:
			return creature
	return null


func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(String(SandbarIsland.CREATURES_NAME))) as CreatureSpawner


static func _line() -> String:
	return HudText.load_default().flag_line(FLAG, "es")


# Yuni hosting and Papo, both on the lighthouse key at night with its launch, which the host steps by
# hand from here. [] on a timeout.
func _pair_on_the_lighthouse() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = true
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool:
		return _on_lighthouse(host) and _on_lighthouse(papo) and papo.session.body(shells.peer_id(papo)) != null \
			and _lancha(host) != null and _lancha(papo) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the lighthouse key, its launch there")
	if not landed.call():
		return []
	shells.silence_input()
	# One process holds both peers' sky. The host sends the sky whenever it changes, and the client's copy
	# of a snapshot changes that same sky, so here the host's snapshots would bounce between the two for
	# the rest of the run, each setting the clock back. The host stops sending on a change (its timed
	# resync still runs), the snapshots in flight land, and the launch's ticks put the test's own clock on
	# the sky each time (`_put_clock`), whatever a late snapshot left there.
	if host.session.sky.changed.is_connected(host.session.send_sky):
		host.session.sky.changed.disconnect(host.session.send_sky)
	WeatherManager.stop()
	await wait_seconds(0.5)
	_lancha(host).set_physics_process(false)
	_spawner(host).world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	return [host, papo]


# The test's clock (seconds after six) on the sky, and the host's island in its phase.
func _put_clock(host: GameShell) -> void:
	WeatherManager.sky.clock.set_time(_now_s, WeatherManager.sky.clock.day)
	_spawner(host).world.phase = DayClock.phase_at(_now_s)


# The test's clock at `at_s`, the host's launch settled there.
func _clock_to(host: GameShell, at_s: float) -> void:
	_now_s = at_s
	_put_clock(host)
	_lancha(host).advance(0.0)


# The test's clock, the host's launch and its spot meters on together for `seconds`; `each` runs
# before each tick.
func _step(host: GameShell, seconds: float, each: Callable = Callable()) -> void:
	var lancha := _lancha(host)
	var watch: PatrolWatch = _spawner(host).watch
	for i: int in roundi(seconds / STEP_S):
		if each.is_valid():
			each.call(lancha)
		_now_s = fposmod(_now_s + STEP_S, DayClock.DAY_S)
		_put_clock(host)
		lancha.advance(STEP_S)
		watch.step(STEP_S)


# The client's copy shows the host's launch in `state` and where the host has it. The test holds the host's
# launch still and Papo's goes on along its loop from each state of the host's, so on its lap it is a
# frame's way ahead at best.
func _seen_alike(host: GameShell, papo: GameShell, state: int) -> bool:
	var mine := _lancha(host)
	var theirs := _lancha(papo)
	if mine == null or theirs == null or theirs.state_id != state:
		return false
	var apart: float = 1.0
	if state == LAP:
		apart += mine.view().loop.speed_tiles_s() * CreatureNav.TILE / Engine.physics_ticks_per_second
	return theirs.position.distance_to(mine.position) <= apart


# Reports Yuni: each tick before the report, the host's body stands on the open cell its light covers
# nearest the launch. True once the host holds the flag.
func _report_yuni(host: GameShell) -> bool:
	var body := host.session.body(1)
	_step(host, 40.0, func(boat: Creature) -> void:
		if not host.session.run_record.has_flag(FLAG):
			var cell: Vector2i = _lit_open_cell(host, boat)
			if cell.x >= 0:
				body.global_position = IslandLayout.cell_center(cell))
	return host.session.run_record.has_flag(FLAG)


func _lit_open_cell(shell: GameShell, lancha: Creature) -> Vector2i:
	var built: IslandLayout = shell.island.built
	var brain := lancha.brain as PatrolRoute
	var best := Vector2i(-1, -1)
	var best_d: float = INF
	for y: int in built.size.y:
		for x: int in built.size.x:
			var cell := Vector2i(x, y)
			var terrain: DataEnums.Terrain = built.terrain.terrain_at(cell)
			if not IslandLayout.WALKABLE.has(terrain) or TerrainQuery.is_water(terrain) or TerrainQuery.is_brush(terrain) or built.terrain.is_roofed(cell):
				continue
			var at: Vector2 = IslandLayout.cell_center(cell)
			var d: float = at.distance_to(lancha.position)
			if d < best_d and brain.lights(at):
				best_d = d
				best = cell
	return best


func test_papo_sees_the_pass_and_hears_and_reads_the_report_once() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_true(await shells.wait(func() -> bool: return _seen_alike(host, papo, PatrolRoute.State.AWAY), SYNC_S), "away on Papo's screen too")
	_clock_to(host, 5.0)
	assert_eq(_lancha(host).state_id, HORIZON)
	assert_true(await shells.wait(func() -> bool: return _seen_alike(host, papo, HORIZON), SYNC_S), "Papo sees it on the horizon")
	_step(host, 10.5)
	assert_eq(_lancha(host).state_id, LAP)
	assert_true(await shells.wait(func() -> bool: return _seen_alike(host, papo, LAP) and _lancha(papo).light_on, SYNC_S), "and on its lap where the host has it, its light on")
	assert_true(_report_yuni(host), "the host's launch reports Yuni")
	assert_eq(_lancha(host).state_id, LAP, "and goes on")
	var look := _lancha(papo).get_node(^"PatrolLook") as PatrolLook
	assert_true(await shells.wait(func() -> bool: return look.lines_shown == 1, SYNC_S), "Papo hears its loudhailer once")
	assert_true(_lancha(papo).data.patrol.give_up_lines_es.has(look.last_line), "its radio report")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(FLAG), SYNC_S), "Papo holds the report")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == _line(), SYNC_S), "and reads its line")
	assert_eq(host.hud.note_label.shown_text(), _line(), "so does Yuni")
	_step(host, 30.0)
	assert_true(await shells.wait(func() -> bool: return _seen_alike(host, papo, PatrolRoute.State.AWAY), SYNC_S), "gone on both screens")
	await wait_physics_frames(10)
	assert_eq(look.lines_shown, 1, "one report, one call")


func test_papo_meets_the_radioed_cutter_and_the_report_is_spent_on_both() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	_clock_to(host, 5.0)
	_step(host, 10.5)
	assert_true(_report_yuni(host), "reported at dawn")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(FLAG), SYNC_S), "Papo holds the report")
	_step(host, 30.0)
	assert_eq(host.travel.closes_act(), -1, "the lighthouse closes no act: only the radio brings the cutter")
	var site := host.session.get_node("RaftSite") as BuildSite
	for peer: int in host.session.peer_ids():
		host.session.body(peer).global_position = site.global_position
	var builder := host.session.body(1)
	for id: StringName in site.recipe.inputs:
		builder.inventory.add(id, site.recipe.inputs[id])
	site.deposit(builder)
	site.work(1.0)
	assert_true(host.session.start_route_for(1, &"raft"), "the raft leaves with both")
	assert_true(await shells.wait(func() -> bool: return Crossing.ridden_by(host.session, 1) != null, SYNC_S), "Yuni rides the crossing")
	assert_true(await shells.wait(func() -> bool: return Crossing.ridden_by(papo.session, papo_peer) != null, SYNC_S), "and so does Papo")
	var mine := Crossing.ridden_by(host.session, 1)
	var theirs := Crossing.ridden_by(papo.session, papo_peer)
	if mine == null or theirs == null:
		return
	assert_not_null(CutterPass.beat_of(mine.plan), "the host's plan meets the radioed cutter")
	assert_not_null(CutterPass.beat_of(theirs.plan), "so does Papo's")
	assert_eq(theirs.plan.to_array(), mine.plan.to_array(), "the host's plan, whole")
	assert_false(host.session.run_record.has_flag(FLAG), "the launch spent the report")
	assert_true(await shells.wait(func() -> bool: return not papo.session.run_record.has_flag(FLAG), SYNC_S), "on Papo's record too")

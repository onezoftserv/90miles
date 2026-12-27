extends GutTest
## lo-ya-dicho (crossing "Crossing play state on every peer"): a rider who drops and comes back
## mid-crossing hears nothing old as new. Two shells over ENet (ShellHarness) on the raft; Papo fishes
## the bottle out and hauls the castaway aboard, reads both, drops and comes back: his bottle's note
## does not open again and neither line shows again, while the crossing still knows both were taken.
## a-bordo-con-nombre: nor is he told of a rock that went by before, in the lane the raft has now.

const SYNC_S: float = 20.0
const PAPER: NodePath = ^"Travel/Botella/BottleNote"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()


func _crossing(shell: GameShell) -> Crossing:
	if shell.session == null:
		return null
	return shell.session.get_node_or_null(NodePath(Crossing.node_name_for(0))) as Crossing


func test_a_rider_who_comes_back_is_not_told_twice() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	for shell: GameShell in [host, papo]:
		shell.island.beach_raft(100.0)
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	routes.force_out()
	var sailing := func() -> bool: return _crossing(papo) != null and _crossing(papo).plan != null
	assert_true(await shells.wait(sailing, SYNC_S), "both sail")
	var crossing := _crossing(host)
	var pieces: Array[StringName] = crossing.tuning.flotsam_items
	var beats: Array[RefCounted] = [CrossingBeat.create(0.01, CrossingBeat.Kind.ROCK, 0), CrossingBeat.create(60.0, CrossingBeat.Kind.FLOTSAM, 1, pieces.find(BottleTuning.PIECE_ID)), CrossingBeat.create(62.0, CrossingBeat.Kind.FLOTSAM, 1, pieces.find(&"naufrago"))]
	for shell: GameShell in [host, papo]:
		_crossing(shell).plan = CrossingPlan.create(600.0, beats)
	var papo_peer: int = shells.peer_id(papo)
	assert_true(crossing.take_flotsam(1, papo_peer), "Papo fishes the bottle out")
	assert_true(crossing.take_flotsam(2, papo_peer), "and hauls the castaway aboard")
	assert_true(await shells.wait(func() -> bool: return papo.session.has_node(PAPER), SYNC_S), "Papo reads the note")
	assert_ne(_crossing(papo).bottle.line_for(_crossing(papo), "es"), "", "and the riders' line")
	assert_ne(_crossing(papo).encounter_line("es"), "", "and the castaway's")
	var said_s: float = maxf(crossing.bottle.tuning.line_s, crossing.encounter_of(&"naufrago").tuning.line_s)
	var over_s: float = crossing.elapsed_s + said_s
	assert_true(await shells.wait(func() -> bool: return crossing.elapsed_s > over_s, SYNC_S), "both lines are over")
	shells.go_home(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.multiplayer.get_peers().is_empty(), SYNC_S), "Papo drops")
	shells.rejoin(papo)
	papo.session.sky = null
	var struck: Array[String] = []
	var back := func() -> bool:
		if sailing.call():
			var row := _crossing(papo).get_node(^"Hud") as CrossingHud
			if CrossingText.standard().rock_struck.has(row.shown_line):
				struck.append(row.shown_line)
		return sailing.call() and _crossing(papo).bottle.taker != 0 and _crossing(papo).encounter_of(&"naufrago").state != 0
	assert_true(await shells.wait(back, SYNC_S), "Papo is back aboard and knows both were taken")
	assert_eq(_crossing(papo).bottle.taker, shells.peer_id(papo), "by him, under his new peer")
	assert_false(papo.session.has_node(PAPER), "the note does not open again")
	assert_eq(_crossing(papo).bottle.line_for(_crossing(papo), "es"), "", "nor its line")
	assert_eq(_crossing(papo).encounter_line("es"), "", "nor the castaway's")
	var hud := _crossing(papo).get_node(^"Hud") as CrossingHud
	assert_true(await shells.wait(func() -> bool: return back.call() and hud._seen_s >= crossing.elapsed_s - 1.0, SYNC_S), "his row has caught up")
	assert_true(CrossingCourse.hits(_crossing(papo), _crossing(papo).plan.beat_at(0)), "the rock's lane is the raft's")
	assert_eq(hud._times_struck, 0, "and he is told of no rock that went by before: %s" % [struck])
	assert_eq(struck, [] as Array[String])

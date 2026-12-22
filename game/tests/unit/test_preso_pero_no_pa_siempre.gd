extends GutTest
## preso-pero-no-pa-siempre: capture and crossing bugs. A ram with a teammate still free takes the
## riders instead of leaving them captives, and no landing leaves a captive.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COMPASS: StringName = &"brujula_rota"

var settings_path: String = UserTmp.path("test_preso_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()


func _shell(players: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	for id: int in range(2, players + 1):
		var body := CoopSession.PLAYER_SCENE.instantiate() as PlayerBody
		body.name = str(id)
		shell.session.players.add_child(body)
		body.player_input.enabled = false
		shell.session._bodies[id] = body
	return shell


func _follow(shell: GameShell, crossing: Crossing) -> void:
	crossing.ended.connect(shell._on_crossing_ended.bind(crossing))
	shell.crossings.append(crossing)


func _lying(shell: GameShell, id: StringName) -> int:
	var count: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == id:
			count += item.count
	return count


func test_a_rider_rammed_with_a_teammate_ashore_is_taken_and_lands_free() -> void:
	var shell := _shell(2)
	var session := shell.session
	var two := session.body(2)
	two.inventory.add(&"rope", 2)
	two.inventory.add(COMPASS, 1)
	var first: SandbarIsland = shell.island
	var rammed := CrossingRig.launch_on(session, &"raft", [2] as Array[int], 100.0, 60.0)
	_follow(shell, rammed)
	rammed.catch_all()
	await wait_process_frames(3)
	assert_false(CaptureScene.of(session).playing, "peer 1 is free: no whole-party capture")
	assert_true(two.taken, "taken")
	assert_true(session.run_record.has_flag(RunRecord.CAUGHT_FLAG), "lo-vivido-cuenta: the run remembers it")
	assert_false(two.captive, "no captive is left at sea")
	assert_eq(two.inventory.count_id(&"rope"), 0, "the items go")
	assert_eq(_lying(shell, COMPASS), 1, "the secret item lies on the landing beach")
	var safe := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 5.0)
	_follow(shell, safe)
	CrossingRig.run(safe, 6.0)
	await wait_process_frames(5)
	assert_true(shell.island != first, "the party landed on the next island")
	assert_false(two.left_island, "peer 2 landed too")
	assert_false(two.taken)
	assert_false(two.captive, "and is free")


func test_no_landing_leaves_a_captive() -> void:
	var shell := _shell(1)
	var one := shell.session.body(1)
	one.set_captive(true, null, true)
	IslandArrival.land(one, one.global_position, one.terrain)
	assert_false(one.captive)
	assert_false(one.captive_aboard)


# A host's player by the raft and a captive sitting in the dinghy 3 tiles off.
func _captive_by_the_raft(shell: GameShell) -> Vector2:
	var session := shell.session
	shell.island.beach_raft(90.0)
	var at: Vector2 = (session.get_node(^"Raft") as Node2D).global_position
	session.body(1).global_position = at + Vector2(8.0, 0.0)
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	CaptureRules.capture(session.body(2), session.body(1), patrol)
	session.body(2).seat_captive(at + Vector2(48.0, 0.0))
	return at


func test_a_captive_does_not_board_a_teammates_launch() -> void:
	var shell := _shell(2)
	var session := shell.session
	var at: Vector2 = _captive_by_the_raft(shell)
	var routes := session.get_node(^"Routes") as IslandRoutes
	assert_true(routes.start_for(1, &"raft"))
	await wait_process_frames(2)
	assert_false(routes.has_left(2), "the captive stays in the dinghy")
	assert_null(Crossing.ridden_by(session, 2))
	CaptureScene.of(session).on_rowed_out([session.body(2)] as Array[PlayerBody], at)
	assert_true(session.body(2).taken, "and the squad takes them as any captive")
	assert_false(session.body(2).captive)


func test_the_last_tide_does_not_board_a_captive() -> void:
	var shell := _shell(2)
	_captive_by_the_raft(shell)
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	assert_eq(routes.force_out(), &"raft")
	await wait_process_frames(2)
	assert_false(routes.has_left(2), "the captive stays in the dinghy")


func test_a_rider_on_the_tube_keeps_it_after_a_rejoin() -> void:
	var rock: Array[RefCounted] = [CrossingBeat.create(1.0, CrossingBeat.Kind.ROCK, 0)]
	var crossing := CrossingRig.make(self, &"raft", 2, 30.0, 60.0, rock)
	CrossingRig.run(crossing, 1.5)
	assert_true(crossing.clinging(2), "on the tube before the drop")
	(crossing.get_parent() as CoopSession)._rebind_body(2, 9)
	assert_true(crossing.clinging(9), "on the tube after the rejoin")
	assert_false(crossing.clinging(2), "and the old peer holds none")


func test_the_secret_cay_gets_no_second_wreck() -> void:
	var shell := _shell(1)
	var keeper := BotellaKeeper.of(shell.session)
	keeper.found(1)
	shell.travel.travel(&"reef_traps")
	await wait_process_frames(3)
	var at: Vector2 = IslandLayout.cell_center(keeper.wreck_cell)
	assert_not_null(keeper.marker(), "the wreck lies on the reef")
	shell.travel.travel(&"cayo_sin_norte")
	await wait_process_frames(3)
	var loot: Array[StringName] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.global_position.distance_to(at) <= 32.0:
			loot.append(item.item_id)
	assert_null(keeper.marker(), "the cay shares the reef's index, not its wreck")
	assert_eq(HeavyLoads.of(shell.session).loads_near(at, keeper.tuning.wreck_heavy_id, 32.0).size(), 0)
	assert_eq(loot, [] as Array[StringName], "no loot is laid twice")


func test_an_island_capture_after_a_ram_is_staged_on_the_island() -> void:
	var shell := _shell(2)
	var session := shell.session
	var rammed := CrossingRig.launch_on(session, &"raft", [2] as Array[int], 100.0, 60.0)
	_follow(shell, rammed)
	rammed.catch_all()
	await wait_process_frames(3)
	var one := session.body(1)
	var patrol := (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	CaptureRules.capture(one, session.body(2), patrol)
	CaptureScene.of(session).on_captured(one, null)
	await wait_process_frames(3)
	var scene := CaptureScene.of(session)
	assert_true(scene.playing, "nobody is left free")
	assert_eq(scene.backdrop, CaptureScene.Backdrop.ISLAND, "the island's own capture")

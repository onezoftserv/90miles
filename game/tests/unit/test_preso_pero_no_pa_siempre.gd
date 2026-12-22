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

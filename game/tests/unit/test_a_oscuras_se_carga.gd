extends GutTest
## a-oscuras-se-carga with exactly 1 player, offline: in the game itself (`covers_loads`) a run is loaded behind a
## line and the next island is built once the screen is dark; a stuck fade holds nobody longer than a second.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_a_oscuras_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	RunSave.new(Perfil.path_beside(settings_path)).forget()
	RunSave.enabled = false
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	return shell


# A solo run in which every load is covered.
func _run() -> GameShell:
	var shell := _shell()
	shell.start_solo()
	shell.covers_loads = true
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func _result() -> CrossingResult:
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.integrity = 70.0
	result.riders[1] = {"health": 90.0, "energy": 60.0, "aboard": true, "dead": false}
	return result


# How dark the screen was as the party landed, or -1 while it has not.
func _darkness(shell: GameShell) -> Array[float]:
	var seen: Array[float] = [-1.0]
	shell.travel.landing_due.connect(func(_landing: Dictionary) -> void: seen[0] = shell.fade.alpha)
	return seen


func test_a_new_run_is_loaded_behind_a_line() -> void:
	var shell := _shell()
	assert_false(shell.covers_loads, "off for a shell that is not the game")
	shell.covers_loads = true
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_true(shell.load_wait.is_up(), "the press is answered at once")
	assert_true(await wait_until(func() -> bool: return shell.flow == GameShell.Flow.RUN, 10.0))
	assert_true(await wait_until(func() -> bool: return not shell.load_wait.visible, 5.0), "and the line goes")


func test_the_next_island_is_built_in_the_dark() -> void:
	var shell := _run()
	var dark := _darkness(shell)
	var body := shell.session.body(1)
	shell._on_crossing_ended(_result(), Crossing.new())
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 1, "not in the middle of the movement")
	assert_true(body.left_island, "the rider waits out of play, as for the rest of the party")
	assert_true(await wait_until(func() -> bool: return dark[0] >= 0.0, 5.0), "it lands")
	assert_eq(dark[0], 1.0, "once the screen is covered")
	assert_eq(shell.travel.history.current_index(), 2)
	assert_false(body.left_island)
	assert_false(shell.fade.line_shown().is_empty(), "the island's line is read on the same fade")
	assert_true(await wait_until(func() -> bool: return not shell.fade.is_busy(), 6.0), "which clears")
	assert_eq(shell.travel.history.current_index(), 2, "one landing")


func test_a_host_who_did_not_ride_gets_the_dark_too() -> void:
	var shell := _run()
	var dark := _darkness(shell)
	IslandArrival.hold(shell.session.body(1))
	assert_false(shell.fade.is_busy())
	shell.travel.check()
	assert_true(await wait_until(func() -> bool: return dark[0] >= 0.0, 5.0))
	assert_eq(dark[0], 1.0)


func test_a_stuck_fade_holds_nobody() -> void:
	var shell := _run()
	var dark := _darkness(shell)
	shell.fade.set_process(false)
	shell._on_crossing_ended(_result(), Crossing.new())
	assert_true(await wait_until(func() -> bool: return dark[0] >= 0.0, IslandTravel.DARK_MS / 1000.0 + 5.0))
	assert_eq(dark[0], 0.0, "it went on without the dark")
	assert_eq(shell.travel.history.current_index(), 2)


func test_a_run_left_while_it_gets_dark_lands_nowhere() -> void:
	var shell := _run()
	var dark := _darkness(shell)
	shell._on_crossing_ended(_result(), Crossing.new())
	await wait_process_frames(1)
	shell.back_to_title()
	await wait_seconds(0.8)
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_eq(dark[0], -1.0)


func test_closing_the_window_as_it_gets_dark_keeps_the_crossing() -> void:
	RunSave.enabled = true
	var shell := _run()
	var stack := InventorySlot.new()
	stack.item_id = &"rope"
	stack.count = 2
	shell.travel.stow_cargo(&"raft", [stack] as Array[InventorySlot])
	var result := _result()
	result.fittings.append(&"raft_cajon")
	shell._on_crossing_ended(result, Crossing.new())
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 1, "still getting dark")
	RunSaveKeeper.of(shell.session).notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_eq(shell.travel.history.current_index(), 2, "it lands before the game goes")
	await wait_process_frames(3)
	assert_eq(shell.travel.history.current_index(), 2, "once")
	shell.back_to_title()
	await wait_process_frames(2)
	shell.covers_loads = false
	assert_true(shell.go_on_solo())
	assert_eq(shell.travel.history.current_index(), 2)
	var raft := shell.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)) as Raft
	assert_not_null(raft)
	assert_gt(raft.integrity, 0.0, "with the raft")
	var ropes: int = 0
	for locker: Node in shell.session.find_children("*", "Node", true, false):
		if locker is RaftLocker:
			ropes += (locker as RaftLocker).contents.count_id(&"rope")
	assert_eq(ropes, 2, "and what it carried")
	await wait_process_frames(4)


# mientras-duerme: the second landing waits for the dark as the first did.
func test_every_landing_waits_for_the_dark() -> void:
	var shell := _run()
	var dark := _darkness(shell)
	for index: int in [2, 3]:
		dark[0] = -1.0
		shell._on_crossing_ended(_result(), Crossing.new())
		assert_true(await wait_until(func() -> bool: return dark[0] >= 0.0, 30.0), "island %d" % index)
		assert_eq(dark[0], 1.0, "island %d is built once the screen is covered" % index)
		assert_eq(shell.travel.history.current_index(), index)
		assert_true(await wait_until(func() -> bool: return not shell.fade.is_busy(), 6.0), "and it clears")

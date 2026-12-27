extends GutTest
## en-un-dos-por-tres with exactly 1 player, offline: the island of a kept run is made while the title or the lobby
## shows, "Seguir" waits behind a line for what is left of it, and nothing else ever waits for it.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ISLAND: StringName = &"mangrove_maze"
const NUMBER: int = 4
const RUN_SEED: int = 7
const LONGEST_S: float = 40.0

# What the first test that needs them left behind, written again for the others.
static var _kept: Dictionary = {}
static var _kept_group: Dictionary = {}

var _path: String
var _shell: GameShell
# While true, the thread of `_slow_island` goes on.
var _slow: bool = false


func before_each() -> void:
	RunSave.enabled = true
	_path = UserTmp.path("test_en_un_dos_por_tres.cfg")
	_forget()


func after_each() -> void:
	_slow = false
	if is_instance_valid(_shell):
		_shell._end_run()
	NetManager.leave()
	WeatherManager.stop()
	Habla.set_locale("es")
	IslandSource.clear_cache()
	_forget()
	RunSave.enabled = false


func after_all() -> void:
	_kept = {}
	_kept_group = {}


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	PartySave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


func _open() -> void:
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.port = 0
	_shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(_shell)
	_shell.settings.name_asked = true
	_shell.settings.save()


# The game opened again with a run left on the mangrove, none of its islands made yet.
func _open_with(group: bool, slow: bool = false) -> void:
	if (_kept_group if group else _kept).is_empty():
		await _leave_one(group)
	IslandSource.clear_cache()
	if group:
		PartySave.new(Perfil.path_beside(_path)).write(_kept_group["arrival"], _kept_group["now"], false)
	else:
		RunSave.new(Perfil.path_beside(_path)).write(_kept["arrival"], _kept["now"], false)
	if slow:
		_slow_island()
	_open()


func _leave_one(group: bool) -> void:
	_open()
	if group:
		_shell.start_host()
		assert_true(_shell.session.begin_run())
	else:
		_shell.start_solo()
	await wait_process_frames(2)
	_shell.travel._relocate(ISLAND, NUMBER)
	assert_true(await wait_until(func() -> bool: return RunSaveKeeper.of(_shell.session)._arrival.get("island") == NUMBER, LONGEST_S))
	_shell._leave_for_later()
	if group:
		_kept_group = _shell.group_save().read()
	else:
		_kept = _shell.run_save().read()
	_shell.free()
	# Until the picture is over, a new node that gets the address of a freed one hears no key: Godot takes it for the
	# one that left. The next shell's LoadWait would let the press through, now and then, on Windows.
	await wait_process_frames(1)


func _being_made() -> bool:
	return IslandSource.is_preparing(ISLAND, NUMBER, RUN_SEED)


# The kept run's island takes as long as the test wants (20 s at most), as on a slow computer.
func _slow_island() -> void:
	IslandSource.prepare(KeptIsland.FIRST, 1, RUN_SEED)
	IslandSource.settle()
	_slow = true
	var chain := GameState.content.get_entry(&"chains", ISLAND) as ChainData
	IslandSource._tasks[IslandSource._key(chain, NUMBER, RUN_SEED)] = WorkerThreadPool.add_task(func() -> void:
		var until: int = Time.get_ticks_msec() + 20000
		while _slow and Time.get_ticks_msec() < until:
			OS.delay_msec(10))


func _title() -> TitleScreen:
	return _shell.screen as TitleScreen


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		get_viewport().push_input(event)


func _in_the_run() -> bool:
	return await wait_until(func() -> bool: return _shell.flow == GameShell.Flow.RUN, LONGEST_S)


func test_seguir_before_the_island_is_ready_waits_behind_a_line() -> void:
	await _open_with(false)
	assert_true(_title().go_on.visible)
	assert_eq(KeptIsland.of(_kept["arrival"]), [[&"sandbar", 1, RUN_SEED], [ISLAND, NUMBER, RUN_SEED]] as Array[Array])
	assert_true(_being_made(), "from the moment the title shows")
	_title().go_on_requested.emit()
	assert_eq(_shell.flow, GameShell.Flow.TITLE)
	assert_true(_shell.load_wait.visible)
	assert_true(_shell.load_wait.is_up())
	var line: String = _shell.load_wait._line.text
	assert_true(LoadWait.LINES.any(func(pair: Array) -> bool: return line.begins_with(pair[0])), line)
	_title().get_node(^"%More/Settings").grab_focus()
	_press(&"ui_accept")
	assert_eq(_shell.flow, GameShell.Flow.TITLE, "nothing pressed under the line does anything")
	var pictures: int = Engine.get_process_frames()
	assert_true(await _in_the_run())
	assert_gt(Engine.get_process_frames() - pictures, 10, "the game went on drawing")
	assert_eq(_shell.travel.history.current_id(), ISLAND)
	assert_eq(_shell.travel.history.current_index(), NUMBER)
	assert_true(await wait_until(func() -> bool: return not _shell.load_wait.visible, 5.0), "and the line goes")
	assert_false(_shell.load_wait.is_up())


func test_seguir_with_the_island_ready_waits_for_nothing() -> void:
	await _open_with(false)
	IslandSource.settle()
	_title().go_on_requested.emit()
	assert_eq(_shell.flow, GameShell.Flow.RUN, "in the same call, as ever")
	assert_eq(_shell.travel.history.current_id(), ISLAND)
	assert_false(_shell.load_wait.visible)
	await wait_process_frames(2)


func test_a_new_run_instead_waits_for_nothing() -> void:
	await _open_with(false, true)
	_shell.start_solo()
	assert_eq(_shell.flow, GameShell.Flow.RUN, "in the same call")
	assert_false(_shell.load_wait.visible)
	assert_eq(_shell.travel.history.current_index(), 1)
	assert_true(_being_made(), "with the other one still under way")
	await wait_process_frames(4)
	_slow = false


func test_leaving_a_run_waits_for_nothing_either() -> void:
	_open()
	_shell.start_solo()
	await wait_process_frames(2)
	_slow_island()
	_shell.travel._asked.append(IslandSource.prepare(ISLAND, NUMBER, RUN_SEED))
	_shell.back_to_title()
	assert_eq(_shell.flow, GameShell.Flow.TITLE)
	assert_true(_being_made(), "sin-esperar-al-salir: the island it had asked for is still under way")
	_shell.start_solo()
	assert_eq(_shell.flow, GameShell.Flow.RUN, "and a new run begins in the same call")
	assert_true(_being_made())
	_slow = false
	IslandSource.settle()
	await wait_process_frames(4)


func test_a_run_that_ends_waits_for_its_own_islands_alone() -> void:
	var own: String = IslandSource.prepare(&"sandbar", 1, RUN_SEED)
	assert_false(own.is_empty())
	assert_eq(IslandSource.prepare(&"sandbar", 1, RUN_SEED), own, "the same one, still under way")
	assert_false(IslandSource.prepare(&"reef_traps", 6, RUN_SEED).is_empty())
	IslandSource.settle_these([own])
	assert_eq(IslandSource.prepare(&"sandbar", 1, RUN_SEED), "", "made: nothing to wait for")
	assert_true(IslandSource.is_preparing(&"reef_traps", 6, RUN_SEED), "the kept run's goes on")
	IslandSource.give_up()


func test_a_co_op_run_kept_for_later_waits_in_its_lobby() -> void:
	await _open_with(true, true)
	assert_false(_title()._group_line.is_empty(), "offered")
	assert_true(_shell.go_on_group())
	_shell.back_to_title()
	assert_eq(_shell.flow, GameShell.Flow.TITLE)
	assert_true(_being_made(), "leaving the lobby waits for nothing")
	assert_true(_shell.go_on_group())
	assert_eq(KeptIsland.of(_shell.session.kept_run["arrival"])[1], [ISLAND, NUMBER, RUN_SEED] as Array)
	(_shell.screen as LobbyScreen).start_requested.emit()
	assert_eq(_shell.flow, GameShell.Flow.LOBBY)
	assert_true(_shell.load_wait.is_up())
	_slow = false
	assert_true(await _in_the_run())
	assert_eq(_shell.travel.history.current_id(), ISLAND)
	assert_eq(_shell.travel.history.current_index(), NUMBER)
	await wait_process_frames(4)


func test_another_screen_meanwhile_calls_it_off() -> void:
	await _open_with(false, true)
	_title().go_on_requested.emit()
	_shell.show_join()
	assert_true(await wait_until(func() -> bool: return not _shell.load_wait.visible, 5.0), "the line goes at once")
	assert_true(_being_made(), "without waiting for the island")
	_slow = false
	IslandSource.settle()
	await wait_process_frames(4)
	assert_eq(_shell.flow, GameShell.Flow.JOIN)


func test_the_game_closed_meanwhile_leaves_no_thread_behind() -> void:
	await _open_with(false)
	assert_true(_being_made())
	_shell.free()
	assert_false(_being_made())
	assert_false(IslandGenerator.given_up)
	var chain := GameState.content.get_entry(&"chains", ISLAND) as ChainData
	assert_false(IslandSource._cache.has(IslandSource._key(chain, NUMBER, RUN_SEED)), "nothing half made is kept")


func test_every_line_fits_and_has_its_english() -> void:
	for pair: Array in LoadWait.LINES:
		assert_eq(pair.size(), 2)
		for line: String in pair:
			assert_lt(HudStyle.text_px(line + LoadWait.DOTS, Letra.MENU_FONT, Letra.LARGE_FONT_PX), 620.0, line)
	_open()
	Habla.set_locale("en")
	await _shell.load_wait.cover(func() -> bool: return false)
	var said: String = _shell.load_wait._line.text
	assert_true(LoadWait.LINES.any(func(pair: Array) -> bool: return said.begins_with(pair[1])), said)

extends GutTest
## como-un-extrano: the keys with which the rehearsal of a release (tools/build/stranger.py) goes through the
## menus still lead where it says, in the real shell with real key events. The rehearsal is run by hand on the
## day of a release; this is what tells whoever changes a menu before that day. When it fails because a button
## was added or moved on purpose, change the keys in tools/build/stranger_keys.json. Exactly 1 player, offline:
## the host and the friend are looked at each on their own, up to the press that would connect them.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CODES: Dictionary[String, Key] = {"tab": KEY_TAB, "enter": KEY_ENTER, "up": KEY_UP, "down": KEY_DOWN, "esc": KEY_ESCAPE}
const LONGEST_S: float = 40.0

var _path: String
var _way: Dictionary = {}
var _shell: GameShell
var _seed: int = 2


func before_all() -> void:
	var file: String = ProjectSettings.globalize_path("res://").path_join("../tools/build/stranger_keys.json").simplify_path()
	_way = JSON.parse_string(FileAccess.get_file_as_string(file))


func before_each() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	_path = UserTmp.path("test_el_camino_del_ensayo.cfg")
	_forget()


func after_each() -> void:
	_close()
	NetManager.leave()
	WeatherManager.stop()
	Habla.set_locale("es")
	IslandSource.clear_cache()
	_forget()
	RunSave.enabled = false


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
	# Another one each time, so that a run gone on with is not taken for a new one.
	_shell.seed_source = func() -> int:
		_seed += 1
		return _seed
	add_child(_shell)
	await wait_process_frames(2)


func _close() -> void:
	if is_instance_valid(_shell):
		_shell._end_run()
		_shell.free()


func _press(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await wait_process_frames(2)


func _go(where: String) -> void:
	for key: String in _way[where]:
		await _press(CODES[key])


func _focused() -> Control:
	return get_viewport().gui_get_focus_owner()


func test_a_first_evening_alone_and_hosting_the_day_after() -> void:
	await _open()
	await _go("english")
	assert_eq(_shell.settings.language, "en", "one press gives English")
	var prompt := (_shell.screen as TitleScreen).name_prompt
	assert_eq(_focused(), prompt.field, "and the name can be written")
	prompt.field.text = "Yúnior"
	await _press(KEY_ENTER)
	assert_eq(_shell.settings.player_name, "Yúnior")
	await _go("alone")
	assert_eq(_shell.flow, GameShell.Flow.RUN, "a run starts")
	if _shell.flow != GameShell.Flow.RUN:
		return
	assert_true(await wait_until(func() -> bool: return RunSaveKeeper.of(_shell.session)._arrival.has("island"), LONGEST_S))
	var trip: int = _shell.travel.run_seed()
	await _go("leave for later")
	assert_eq(_shell.flow, GameShell.Flow.TITLE, "saved for another day")
	_close()

	await _open()
	assert_eq(_focused(), (_shell.screen as TitleScreen).go_on, "the day after it offers to go on")
	await _go("go on")
	assert_eq(_shell.flow, GameShell.Flow.RUN, "and goes on")
	if _shell.flow != GameShell.Flow.RUN:
		return
	assert_eq(_shell.travel.run_seed(), trip, "with that same run")
	assert_true(await wait_until(func() -> bool: return RunSaveKeeper.of(_shell.session)._arrival.has("island"), LONGEST_S))
	await _go("leave for later")
	assert_eq(_focused(), (_shell.screen as TitleScreen).go_on, "saved again, back on the title")
	await _go("host")
	assert_eq(_shell.flow, GameShell.Flow.LOBBY, "it hosts")
	var lobby := _shell.screen as LobbyScreen
	if lobby == null:
		return
	# The rows a computer with a network shows; this one may have none.
	lobby.set_addresses(PackedStringArray(["192.168.1.20"]), 7777)
	assert_eq(_focused(), lobby.start_button, "where the keys begin to count")
	await _go("copy the invitation")
	assert_eq(_focused(), lobby.copy_button)
	assert_eq(lobby.copy_button.text, LobbyScreen.COPIED_TEXT, "the invitation is copied")
	await _go("start together")
	assert_eq(_shell.flow, GameShell.Flow.RUN, "the trip starts")


func test_a_friend_pastes_the_invitation() -> void:
	await _open()
	(_shell.screen as TitleScreen).name_prompt.field.text = "Dayana"
	await _press(KEY_ENTER)
	await _go("join")
	assert_eq(_shell.flow, GameShell.Flow.JOIN)
	var screen := _shell.screen as JoinScreen
	if screen == null:
		return
	screen.clipboard = func() -> String: return NetPeers.invitation("192.168.1.20:7777")
	await _go("paste")
	assert_string_contains(screen.address_field.text, "192.168.1.20")
	assert_eq(_focused(), screen.connect_button, "one press away")
	assert_eq(_way["connect"], ["enter"])

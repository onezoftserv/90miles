extends Node
## toc-toc: one end of a try at getting into a friend's house, for tools/net/two_homes.py, which builds the
## houses. Both ends go through the game's own windows, press by press: the host opens "Desde otra casa" and sends
## what it copies; the friend pastes it in "Unirse" and, where nobody answers, goes on with "Toc, toc", which the
## host pastes back. Once in, somebody pulls the friend's cable (the tool, when asked by a file) and they come back: once
## too soon, and once with the cable in again. A file stands for the chat they write in.
## Each end tells what it saw in a file of its own in --dir. Manual, never in CI.
##   --role=host|friend --dir=<folder> --public=<what a page says this house's address is> --press=<0|1> whether
##   each asks its router

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const INVITATION: String = "invitation.txt"
const KNOCK: String = "knock.txt"
## The friend's end asks for its cable to be pulled, and the tool says when it is in again.
const PULL: String = "pull.txt"
const MENDED: String = "mended.txt"
## How long a friend waits once their message is sent. A router that answers strangers takes a whole turn of the
## calls (HostCalls.TURN_S): --wait=190.
const PASTED_WAIT_S: float = 15.0

var _shell: GameShell
var _said: Dictionary = {}
var _role: String = "host"
var _dir: String = ""
var _started_ms: int = 0


func _ready() -> void:
	_role = _value("role", "host")
	_dir = _value("dir", OS.get_user_data_dir())
	_started_ms = Time.get_ticks_msec()
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = _dir.path_join("%s_settings.cfg" % _role)
	add_child(_shell)
	await get_tree().process_frame
	(_shell.screen as TitleScreen).name_prompt.skip()
	if _role == "host":
		await _host()
	else:
		await _join()


func _value(key: String, otherwise: String) -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--%s=" % key):
			return arg.get_slice("=", 1)
	return otherwise


func _host() -> void:
	_shell.start_host()
	var lobby := _shell.screen as LobbyScreen
	lobby.ask_invite()
	var invite: InviteScreen = lobby.invite_screen
	invite.copy = func(text: String) -> void: _write(INVITATION, text)
	if _value("press", "1") == "1":
		var asked_ms: int = Time.get_ticks_msec()
		invite.router_button.pressed.emit()
		while invite.router_button.disabled:
			await get_tree().process_frame
		_note("router_s", _since(asked_ms))
		_note("router", RouterPort.State.find_key(NetManager.backend.router_port().state))
		_note("window", invite.router_line.text)
	if invite.field.text.is_empty():
		invite.field.text = _value("public", "")
	invite.copy_button.pressed.emit()
	_note("after_copying", invite.status.text)
	var message: String = await _message(KNOCK)
	invite.clipboard = func() -> String: return message
	invite.knock_button.pressed.emit()
	_note("pasted", true)
	while true:
		_note("after_pasting", invite.status.text)
		await get_tree().create_timer(0.5).timeout


func _join() -> void:
	var message: String = await _message(INVITATION)
	_shell.show_join()
	var join := _shell.screen as JoinScreen
	join.clipboard = func() -> String: return message
	join.paste_button.pressed.emit()
	_note("tries", join.address_field.text)
	var asked_ms: int = Time.get_ticks_msec()
	join.connect_button.pressed.emit()
	while not _is_in() and not join.knock_button.visible:
		await get_tree().process_frame
	_note("in", _is_in())
	_note("join_s", _since(asked_ms))
	if not _is_in():
		_note("reason", NetFailure.Reason.find_key(NetManager.last_failure))
		await _knock(join)
	if _is_in():
		await _come_back()
	_note("ended", true)
	get_tree().quit()


func _knock(join: JoinScreen) -> void:
	join.knock_button.pressed.emit()
	var knock: TocTocScreen = join.knock_screen
	knock.copy = func(text: String) -> void: _write(KNOCK, text)
	if _value("press", "1") == "1":
		knock.router_button.pressed.emit()
		while knock.copy_button.disabled:
			await get_tree().process_frame
		_note("router", RouterPort.State.find_key(NetManager.backend.router_port().state))
	if knock.field.text.is_empty():
		knock.field.text = _value("public", "")
	knock.copy_button.pressed.emit()
	var asked_ms: int = Time.get_ticks_msec()
	while not _is_in() and _since(asked_ms) < _value("wait", str(PASTED_WAIT_S)).to_float():
		await get_tree().process_frame
	_note("knocked_in", _is_in())
	_note("knock_s", _since(asked_ms))


# The cable goes, with no goodbye to anybody. "Volver a entrar" is pressed too soon, and "Conectar" once it is in
# again: nobody sends anything.
func _come_back() -> void:
	await get_tree().create_timer(1.0).timeout
	var asked_ms: int = Time.get_ticks_msec()
	_write(PULL, "")
	while _is_in():
		await get_tree().process_frame
	_note("noticed_s", _since(asked_ms))
	_shell.join_again()
	var join := _shell.screen as JoinScreen
	while join.connect_button.disabled:
		await get_tree().process_frame
	_note("too_soon", join.status.text)
	while not FileAccess.file_exists(_dir.path_join(MENDED)):
		await get_tree().process_frame
	asked_ms = Time.get_ticks_msec()
	join.connect_button.pressed.emit()
	while not _is_in() and _since(asked_ms) < PASTED_WAIT_S:
		await get_tree().process_frame
	_note("back_s", _since(asked_ms))
	# Not only through the door: still there a while later.
	await get_tree().create_timer(5.0).timeout
	_note("back_in", _is_in())


func _is_in() -> bool:
	return _shell.screen is LobbyScreen


# What the other end sent, once it is there.
func _message(file: String) -> String:
	var path: String = _dir.path_join(file)
	while not FileAccess.file_exists(path):
		await get_tree().create_timer(0.1).timeout
	return "[21:04] El otro: " + FileAccess.get_file_as_string(path)


func _since(ms: int) -> float:
	return snappedf((Time.get_ticks_msec() - ms) / 1000.0, 0.1)


func _note(key: String, value: Variant) -> void:
	_said[key] = value
	_said["at_s"] = _since(_started_ms)
	_write("%s.json" % _role, JSON.stringify(_said))


# Whole or not at all: the other end reads it while this one writes.
func _write(file: String, text: String) -> void:
	var out: FileAccess = FileAccess.open(_dir.path_join(file + ".new"), FileAccess.WRITE)
	out.store_string(text)
	out.close()
	DirAccess.rename_absolute(_dir.path_join(file + ".new"), _dir.path_join(file))

extends Node
## el-paquete: plays an exported copy of the game from outside, for tools/build/check.py. The release
## build carries no test code, so check.py writes an `override.cfg` beside a copy of the program that
## loads this file as one more autoload. After `--`:
##   --do=first    names the player, starts a solo run with the keyboard, walks, changes the settings, leaves
##   --do=second   another launch: the name and the settings are the ones left
##   --tests=ZIP --scene=RES   mounts the repository's test scripts and shows one of their scenes
##   --shot=PNG    saves the window after the walk
## Prints "BUILD PASS|FAIL <what>" and quits with 1 when anything failed.

const NAME: String = "Yuni"
const STEP_LIMIT_S: float = 40.0

var _fails: int = 0
var _options: Dictionary[String, String] = {}


func _ready() -> void:
	# A solo run pauses behind its menu; this goes on.
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--") and arg.contains("="):
			_options[arg.get_slice("=", 0).trim_prefix("--")] = arg.substr(arg.find("=") + 1)
	print("BUILD version ", ProjectSettings.get_setting("application/config/version", ""))
	if _options.has("tests"):
		_say(ProjectSettings.load_resource_pack(_options["tests"]), "the test scripts mount")
	if _options.has("scene"):
		_show.call_deferred(_options["scene"])
	elif _options.has("do"):
		_play.call_deferred(_options["do"])


func _show(scene: String) -> void:
	if get_tree().change_scene_to_file(scene) != OK:
		_say(false, "%s opens" % scene)
		get_tree().quit(1)


func _play(what: String) -> void:
	await _seconds(1.0)
	var shell := get_tree().current_scene as GameShell
	_say(shell != null and shell.flow == GameShell.Flow.TITLE, "the title shows")
	_say(not OS.has_feature("editor") and not ResourceLoader.exists("res://tests/smoke.gd"), "no test code in the program")
	if shell != null and what == "first":
		await _first(shell)
	elif shell != null:
		_second(shell)
	print("BUILD done %s fails=%d" % [what, _fails])
	get_tree().quit(1 if _fails > 0 else 0)


func _first(shell: GameShell) -> void:
	var title := shell.screen as TitleScreen
	_say(title.version.text == "v%s" % ProjectSettings.get_setting("application/config/version", ""), "the title names the version (%s)" % title.version.text)
	_say(title.name_prompt != null, "a first launch asks the name")
	for letter: String in NAME:
		await _key(KEY_NONE, letter.unicode_at(0))
	await _key(KEY_ENTER)
	_say(shell.settings.player_name == NAME, "the name is kept (%s)" % shell.settings.player_name)
	# "Jugar solo", then the oficio that has the focus.
	await _key(KEY_ENTER)
	_say(title.oficio_screen != null, "Jugar solo asks the oficio")
	await _key(KEY_ENTER)
	var in_run: Callable = func() -> bool: return shell.flow == GameShell.Flow.RUN and shell.session != null and shell.session.body(shell.session.multiplayer.get_unique_id()) != null
	if not await _until(in_run):
		_say(false, "the solo run starts")
		return
	_say(true, "the solo run starts")
	await _seconds(3.0)
	var body: Node2D = shell.session.body(shell.session.multiplayer.get_unique_id())
	var from: Vector2 = body.global_position
	var walked: float = 0.0
	for way: Key in [KEY_D, KEY_A, KEY_S, KEY_W]:
		_press(way, true)
		await _seconds(1.0)
		_press(way, false)
		walked = maxf(walked, body.global_position.distance_to(from))
	_say(walked > 8.0, "the keys walk the player (%.0f px)" % walked)
	await _shoot()
	await _key(KEY_ESCAPE)
	_say(shell.hud.pause_menu.visible and get_tree().paused, "Esc opens the menu and stops a solo run")
	shell.settings.volume = 3
	shell.settings.language = "en"
	shell.settings.text_size = Letra.Size.LARGE
	_say(shell.settings.save() == OK, "the settings are written")
	shell.hud.pause_menu.abandon_confirmed.emit()
	_say(await _until(func() -> bool: return shell.flow == GameShell.Flow.TITLE), "leaving goes to the title")


func _second(shell: GameShell) -> void:
	var kept: GameSettings = shell.settings
	_say(kept.player_name == NAME, "the name is still %s" % kept.player_name)
	_say(kept.volume == 3 and kept.language == "en" and kept.text_size == Letra.Size.LARGE, "the settings are the ones left")
	_say((shell.screen as TitleScreen).name_prompt == null, "the name is asked once")
	_say(tr("Jugar solo") != "Jugar solo", "the English is in the program (%s)" % tr("Jugar solo"))


# A picture of the window, when there is one.
func _shoot() -> void:
	if not _options.has("shot") or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var picture: Image = get_viewport().get_texture().get_image()
	var colours: Dictionary[Color, bool] = {}
	for x: int in range(0, picture.get_width(), 8):
		for y: int in range(0, picture.get_height(), 8):
			colours[picture.get_pixel(x, y)] = true
	_say(colours.size() > 20, "the window shows the run (%d colours, %s)" % [colours.size(), RenderingServer.get_video_adapter_name()])
	picture.save_png(_options["shot"])


func _say(ok: bool, what: String) -> void:
	_fails += 0 if ok else 1
	print("BUILD %s %s" % ["PASS" if ok else "FAIL", what])


func _key(code: Key, letter: int = 0) -> void:
	_press(code, true, letter)
	await _seconds(0.1)
	_press(code, false, letter)
	await _seconds(0.3)


func _press(code: Key, down: bool, letter: int = 0) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.unicode = letter
	event.pressed = down
	Input.parse_input_event(event)


func _until(done: Callable) -> bool:
	var waited: float = 0.0
	while not done.call():
		if waited > STEP_LIMIT_S:
			return false
		await _seconds(0.2)
		waited += 0.2
	return true


func _seconds(count: float) -> void:
	await get_tree().create_timer(count, true, false, true).timeout

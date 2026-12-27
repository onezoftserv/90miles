extends Node
## el-paquete: plays an exported copy of the game from outside, for tools/build/check.py. The release
## build carries no test code, so check.py writes an `override.cfg` beside a copy of the program that
## loads this file as one more autoload. After `--`:
##   --do=first    names the player, starts a solo run with the keyboard, walks, changes the settings, leaves
##   --do=second   another launch: the name and the settings are the ones left
##   --do=cut      begins a solo run, or goes on with the one kept, and is hurt until the program is killed
##   --do=leave    reads what "Contar un fallo" says of the launch that was killed, goes on with the kept
##                 run, leaves it for later, goes on again and gives it up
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
	var opened: bool = get_tree().change_scene_to_file(scene) == OK
	await _seconds(0.5)
	# A test that names something this copy does not have (one older than the test) opens and does nothing for ever.
	var script: Script = get_tree().current_scene.get_script() if opened and get_tree().current_scene != null else null
	if script == null or not script.can_instantiate():
		_say(false, "%s opens and its script runs" % scene)
		get_tree().quit(1)


func _play(what: String) -> void:
	await _seconds(1.0)
	var shell := get_tree().current_scene as GameShell
	_say(shell != null and shell.flow == GameShell.Flow.TITLE, "the title shows")
	_say(not OS.has_feature("editor") and not ResourceLoader.exists("res://tests/smoke.gd"), "no test code in the program")
	_tell_profile()
	if shell != null and what == "first":
		await _first(shell)
	elif shell != null and what == "second":
		_second(shell)
	elif shell != null and what == "cut":
		await _cut(shell)
	elif shell != null:
		await _leave(shell)
	print("BUILD done %s fails=%d" % [what, _fails])
	get_tree().quit(1 if _fails > 0 else 0)


# el-remiendo: what this copy reads in the profile it found, a line for each thing it keeps, so check.py can see
# that a newer copy reads the same.
func _tell_profile() -> void:
	var profile := Perfil.load_from()
	for field: StringName in Perfil.FIELDS:
		var kept: String = var_to_str(profile.get(field))
		print("BUILD profile %s %s" % [field, kept if kept.length() < 12 and not kept.contains(" ") else kept.sha256_text().left(12)])


func _first(shell: GameShell) -> void:
	var title := shell.screen as TitleScreen
	_say(title.version.text == "v%s" % ProjectSettings.get_setting("application/config/version", ""), "the title names the version (%s)" % title.version.text)
	_say(title.name_prompt != null, "a first launch asks the name")
	for letter: String in NAME:
		await _key(KEY_NONE, letter.unicode_at(0))
	await _key(KEY_ENTER)
	_say(shell.settings.player_name == NAME, "the name is kept (%s)" % shell.settings.player_name)
	# "Jugar a solas", then the oficio that has the focus.
	await _key(KEY_ENTER)
	_say(title.oficio_screen != null, "Jugar a solas asks the oficio")
	await _key(KEY_ENTER)
	var in_run: Callable = func() -> bool: return shell.flow == GameShell.Flow.RUN and shell.session != null and shell.session.body(shell.session.multiplayer.get_unique_id()) != null
	if not await _until(in_run):
		_say(false, "the solo run starts")
		return
	_say(true, "the solo run starts")
	await _seconds(3.0)
	var body: Node2D = shell.session.body(shell.session.multiplayer.get_unique_id())
	var walked: float = await _walk(body)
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
	_say(tr("Jugar a solas") != "Jugar a solas", "the English is in the program (%s)" % tr("Jugar a solas"))


# Never comes back while the run goes on: check.py kills the program in the middle of a save. Each
# "BUILD kept" is what the file says by then.
func _cut(shell: GameShell) -> void:
	var title := shell.screen as TitleScreen
	# Held here: a resource nobody holds is read anew by the next one to ask.
	var tuning := RunSaveTuning.standard()
	tuning.every_s = 0.0
	if shell.run_save().read().is_empty():
		await _key(KEY_ENTER)
		await _key(KEY_ENTER)
	elif not await _go_on(shell, title):
		return
	if not await _until(_plays.bind(shell)):
		_say(false, "the run to cut starts")
		return
	while _plays(shell):
		await _seconds(0.05)
		_body(shell).meters.health -= 0.2
		var kept: Dictionary = shell.run_save().read()
		if kept.is_empty():
			_say(false, "the run being played is in its file")
			return
		print("BUILD kept seed=%d health=%.2f" % [kept["arrival"]["seed"], kept["now"]["meters"][&"health"]])
	_say(false, "the run goes on until it is cut (%.1f)" % tuning.every_s)


# contar-un-fallo: the launch before this one was killed in a run, so the title says it and the text has it.
func _report(shell: GameShell) -> void:
	var title := shell.screen as TitleScreen
	_say(title.status.visible and title.status.text == TitleScreen.CRASHED, "the title says the game closed suddenly")
	shell.show_settings()
	var ajustes := shell.screen as SettingsScreen
	ajustes.open_report()
	var told: String = ajustes.report_screen.text.text
	var stood := RegEx.create_from_string("run: solo, seed (\\d+), island 1 ").search(told)
	_say(stood != null, "the report tells the run that was cut")
	print("BUILD told ", stood.get_string(1) if stood != null else "nothing")
	var user: String = OS.get_environment("USERNAME" if OS.has_feature("windows") else "USER")
	_say(not told.contains(NAME) and (user.length() < 3 or not told.contains("/%s/" % user) and not told.contains("\\%s\\" % user)), "nobody's name is in the report")
	ajustes.report_screen.show_file = func(_path: String) -> void: pass
	_say(ajustes.report_screen.keep(), "the report is saved as a file (%s)" % ajustes.report_screen.status.text)
	shell.back_to_title()
	_say(not (shell.screen as TitleScreen).status.visible, "the title says it once")


func _leave(shell: GameShell) -> void:
	_report(shell)
	if not await _go_on(shell, shell.screen as TitleScreen):
		return
	var walked: float = await _walk(_body(shell))
	_say(walked > 8.0, "the run gone on with is played (%.0f px)" % walked)
	await _answer(shell, shell.hud.pause_menu.leave_button)
	if not await _until(func() -> bool: return shell.flow == GameShell.Flow.TITLE):
		_say(false, "leaving for later goes to the title (%s)" % shell.hud.pause_menu.line.text)
		return
	_say(not shell.run_save().read().is_empty(), "the run left for later is kept")
	if not await _go_on(shell, shell.screen as TitleScreen):
		return
	await _answer(shell, shell.hud.pause_menu.abandon_button)
	_say(await _until(func() -> bool: return shell.flow == GameShell.Flow.TITLE), "giving up goes to the title")
	await _seconds(1.0)
	_say(shell.run_save().read().is_empty() and not (shell.screen as TitleScreen).go_on.visible, "a run given up is gone")


# "Seguir el viaje", which has the focus once the title offers the run: after a crash, some seconds later. Pressed
# once it can be seen, as a person would: the game takes no press in the dark between two screens.
func _go_on(shell: GameShell, title: TitleScreen) -> bool:
	var offered: bool = await _until(func() -> bool: return title.go_on.visible and title.go_on.has_focus() and not shell.fade.is_dark())
	_say(offered, "the title offers the kept run")
	if not offered:
		return false
	await _key(KEY_ENTER)
	var plays: bool = await _until(_plays.bind(shell))
	_say(plays, "the kept run goes on")
	if plays:
		print("BUILD on seed=%d health=%.2f" % [shell.travel.run_seed(), _body(shell).meters.health])
	return plays


# Esc, one of the menu's buttons, and yes to its question.
func _answer(shell: GameShell, button: Button) -> void:
	await _key(KEY_ESCAPE)
	button.grab_focus()
	await _key(KEY_ENTER)
	var box := shell.hud.pause_menu.view as ConfirmBox
	_say(box != null, "%s asks first" % button.name)
	if box != null:
		box.confirm_button.grab_focus()
		await _key(KEY_ENTER)


# Every way for a second each; how far from the start it ever got.
func _walk(body: Node2D) -> float:
	var from: Vector2 = body.global_position
	var walked: float = 0.0
	for way: Key in [KEY_D, KEY_A, KEY_S, KEY_W]:
		_press(way, true)
		await _seconds(1.0)
		_press(way, false)
		walked = maxf(walked, body.global_position.distance_to(from))
	return walked


func _plays(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.session != null and _body(shell) != null


func _body(shell: GameShell) -> PlayerBody:
	return shell.session.body(shell.session.multiplayer.get_unique_id())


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

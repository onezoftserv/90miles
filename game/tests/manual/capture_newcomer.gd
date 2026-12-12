extends Node
## A first-time player's look at a solo run, for a playthrough review. Run windowed (headless draws
## nothing):
##   xvfb-run -a godot --path game --rendering-driver opengl3 res://tests/manual/capture_newcomer.tscn -- --out=<dir> [--seed=<n>] [--s=<seconds>]
## Starts the real shell on a first launch, shoots the title, starts a solo run and plays it as a
## newcomer would: wander with the arrows, press interact on whatever is near, open the craft list.
## Every few seconds it writes a 640x360 shot (x2) and appends every visible line of HUD text to
## <dir>/newcomer_text.log, so what the screen tells a new player can be read back.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const BASE: Vector2i = Vector2i(640, 360)
const SHOT_EVERY_S: float = 6.0
## Arrow walks: direction action, seconds.
const WANDER: Array = [
	["move_left", 2.0], ["move_up", 0.6], ["move_right", 4.0], ["move_down", 1.2], ["move_left", 4.0],
	["move_up", 0.6], ["move_right", 2.0], ["move_down", 1.0], ["move_left", 3.0], ["move_up", 1.0],
]

var out_dir: String = "/tmp/newcomer"
var length_s: float = 180.0
var shell: GameShell
var log_file: FileAccess
var _seen: Dictionary[String, bool] = {}


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--s="):
			length_s = float(arg.trim_prefix("--s="))
	DirAccess.make_dir_recursive_absolute(out_dir)
	log_file = FileAccess.open(out_dir.path_join("newcomer_text.log"), FileAccess.WRITE)
	get_tree().create_timer(length_s + 120.0).timeout.connect(func() -> void: get_tree().quit(2))
	var settings_path: String = "user://capture_newcomer.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))
	var config := ConfigFile.new()
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 1)
	config.save(settings_path)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	await _frames(30)
	await _shot("00_title", 0.0)
	shell.start_solo()
	while shell.flow != GameShell.Flow.RUN or shell.hud == null:
		await _frames(1)
	var start: int = Time.get_ticks_msec()
	await _frames(10)
	await _shot("01_run_start", 0.0)
	var next_shot: float = SHOT_EVERY_S
	var step: int = 0
	var step_left: float = 0.0
	var action: String = ""
	var interact_left: float = 0.0
	var crafted: bool = false
	while true:
		var t: float = (Time.get_ticks_msec() - start) / 1000.0
		if t >= length_s or shell.flow != GameShell.Flow.RUN:
			break
		var dt: float = get_process_delta_time()
		step_left -= dt
		if step_left <= 0.0:
			if action != "":
				Input.action_release(action)
			var entry: Array = WANDER[step % WANDER.size()]
			action = entry[0]
			step_left = entry[1]
			step += 1
			Input.action_press(action)
		interact_left -= dt
		if interact_left <= 0.0:
			Input.action_press("interact")
			await _frames(2)
			Input.action_release("interact")
			interact_left = 1.5
		if not crafted and t > 40.0 and InputMap.has_action("craft"):
			crafted = true
			Input.action_press("craft")
			await _frames(2)
			Input.action_release("craft")
		if t >= next_shot:
			next_shot += SHOT_EVERY_S
			await _shot("%03d_t%03d" % [int(next_shot / SHOT_EVERY_S), int(t)], t)
		await _frames(1)
	if action != "":
		Input.action_release(action)
	await _shot("99_end", length_s)
	log_file.store_line("flow at end: %s" % GameShell.Flow.keys()[shell.flow])
	log_file.close()
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _texts(node: Node, into: PackedStringArray) -> void:
	if node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
		return
	var text: String = ""
	if node is Label:
		text = (node as Label).text
	elif node is RichTextLabel:
		text = (node as RichTextLabel).get_parsed_text()
	elif node is Button:
		text = (node as Button).text
	if text.strip_edges() != "":
		into.append("%s: %s" % [node.name, text.strip_edges().replace("\n", " / ")])
	for child: Node in node.get_children():
		_texts(child, into)


func _shot(file: String, t: float) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	if image.get_size() != BASE:
		image.resize(BASE.x, BASE.y, Image.INTERPOLATE_NEAREST)
	image.resize(BASE.x * 2, BASE.y * 2, Image.INTERPOLATE_NEAREST)
	image.save_png(out_dir.path_join(file + ".png"))
	var lines := PackedStringArray()
	_texts(shell, lines)
	log_file.store_line("== %s (t=%.0f s)" % [file, t])
	for line: String in lines:
		var fresh: String = "" if _seen.has(line) else "NEW "
		_seen[line] = true
		log_file.store_line("  %s%s" % [fresh, line])
	log_file.flush()

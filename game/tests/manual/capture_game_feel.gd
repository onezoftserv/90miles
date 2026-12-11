extends Node
## Manual capture for the game-feel pass (letra-clara, el-rebote, el-pop, el-polvo, el-globo), run
## windowed under Xvfb (never headless, never in CI):
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 640x360 res://tests/manual/capture_game_feel.tscn -- --out=<dir> [--scale=3]
## It starts a solo sandbar run at 09:00 with the weather held calm and saves:
##   prompt.png   a piece of wood at the player's feet: the prompt over the head, the chevron on the wood
##   speech.png   the player says a line: the plate with its tail over the head
##   hit.png      a crab's pinch: the squash on the frame after the hit (and the hurt blink)
##   build.png    a rain catcher finished beside the player: the dust ring and the landing squash
## and a 3x zoom of the middle of each (`*_zoom.png`).
## With --reel it instead saves every other frame of a scripted reel as reel/0000.png... (the zoomed
## middle with the strip under it): the idle breath, a pinch, a drink, a take with the slot's hop, a
## finished build and a spoken line. Join them with
##   ffmpeg -framerate 30 -i <dir>/reel/%04d.png -vf scale=iw:ih:flags=neighbor <out>.mp4

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SITE_SCENE: PackedScene = preload("res://scenes/structures/build_site.tscn")
const SETTINGS_PATH: String = "user://capture_game_feel.cfg"
const MORNING_S: float = 90.0
const SETTLE_FRAMES: int = 30
const ZOOM: Rect2i = Rect2i(240, 110, 160, 120)

var _out_dir: String = ""
var _scale: int = 1
var _shell: GameShell
var _body: PlayerBody
var _reel: bool = false
var _reel_frame: int = 0
var _tick: int = 0


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--scale="):
			_scale = arg.trim_prefix("--scale=").to_int()
		elif arg == "--reel":
			_reel = true
	if _out_dir.is_empty() or DisplayServer.get_name() == "headless" or _scale < 1 or _scale > 4:
		push_error("capture_game_feel: run windowed and pass --out=<dir> and optionally --scale=1..4")
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", _scale)
	config.set_value("display", "pixel_filter", 0)
	config.save(SETTINGS_PATH)
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = SETTINGS_PATH
	add_child(_shell)
	await _frames(5)
	_shell.start_solo()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(MORNING_S)
	_body = _shell.session.body(CoopSession.HOST_ID)
	_body.player_input.enabled = false
	_body.global_position = IslandLayout.cell_center(_shell.island.built.solo_spawn) + Vector2(0.0, 40.0)
	_body.camera.reset_smoothing()
	await _frames(SETTLE_FRAMES)
	_clear_paper()
	var spot: Vector2 = _body.global_position
	if _reel:
		await _play_reel(spot)
		_shell.back_to_title()
		get_tree().quit()
		return
	_shell.session.spawn_pickup(&"driftwood", 1, _shell.session.to_local(spot + Vector2(5.0, 3.0)))
	await _frames(SETTLE_FRAMES)
	await _save_pair("prompt")
	_shell.session.show_bubble(_body, "¡Asere, qué calor!")
	await _frames(12)
	await _save_pair("speech")
	await _frames(240)
	_body.meters.harm(5.0, &"land_crab")
	await _frames(2)
	await _save_pair("hit")
	await _frames(60)
	var site := SITE_SCENE.instantiate() as BuildSite
	site.recipe = load("res://resources/recipes/rain_catcher.tres") as RecipeData
	site.position = _shell.session.to_local(spot + Vector2(32.0, 0.0))
	_shell.session.add_child(site)
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	for tag: DataEnums.ItemTag in site.recipe.input_tags:
		site.tags_deposited[tag] = site.recipe.input_tags[tag]
	site.work(1.0)
	await _frames(6)
	await _save_pair("build")
	await _frames(60)
	# la-polvareda: a run to the left, with the dust trailing at the heels.
	var run := MoveIntent.new()
	run.direction = Vector2.LEFT
	run.run = true
	for i: int in 30:
		_body.intent = run
		await _frames(1)
	await _save_pair("run")
	_body.intent = MoveIntent.new()
	await _frames(40)
	# el-bote: a thrown coconut at the top of its landing hop.
	var at: Vector2 = _shell.session.to_local(_body.global_position + Vector2(18.0, 6.0))
	_shell.session.spawn_pickup(&"coco", 1, at, 0.0, at + Vector2(-14.0, -4.0))
	await _frames(int((WorldItem.FLY_S + WorldItem.BOUNCE_S / 2.0) * 60.0))
	await _save_pair("loot")
	# el-chispazo: a crab beside the body takes a blow.
	var crab_data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := _shell.session.spawn_creature(crab_data, _shell.session.to_local(_body.global_position + Vector2(-20.0, 4.0)))
	await _frames(20)
	if crab != null:
		crab.hit_serial += 1
		await _frames(2)
		await _save_pair("spark")
	_shell.back_to_title()
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _save_pair(stem: String) -> void:
	await RenderingServer.frame_post_draw
	var window_size := DisplayFit.window_size(_scale)
	var image := get_viewport().get_texture().get_image()
	if image.get_size() != window_size:
		image.resize(window_size.x, window_size.y, Image.INTERPOLATE_NEAREST)
	var path := _out_dir.path_join("%s.png" % stem)
	print("capture_game_feel: %s (%s)" % [path, error_string(image.save_png(path))])
	var zoom := image.get_region(Rect2i(ZOOM.position * _scale, ZOOM.size * _scale))
	zoom.resize(zoom.get_width() * 3, zoom.get_height() * 3, Image.INTERPOLATE_NEAREST)
	var zoom_path := _out_dir.path_join("%s_zoom.png" % stem)
	print("capture_game_feel: %s (%s)" % [zoom_path, error_string(zoom.save_png(zoom_path))])


func _clear_paper() -> void:
	for child: Node in _shell.hud.get_children():
		if child.has_method(&"clear") and child.has_method(&"card_rect"):
			child.call(&"clear")


# --- the reel ---------------------------------------------------------------------------------------

func _play_reel(spot: Vector2) -> void:
	DirAccess.make_dir_recursive_absolute(_out_dir.path_join("reel"))
	await _record(70)
	_body.meters.harm(5.0, &"land_crab")
	await _record(30)
	_body.meters.thirst = 60.0
	await _record(4)
	_body.meters.thirst = 75.0
	await _record(30)
	var from: Vector2 = spot + Vector2(-14.0, 6.0)
	_shell.session.draw_take(&"coco", from, CoopSession.HOST_ID)
	await _record(int(TakeFly.LIFE_S * 60.0))
	_body.inventory.add(&"coco", 1)
	await _record(40)
	var site := SITE_SCENE.instantiate() as BuildSite
	site.recipe = load("res://resources/recipes/rain_catcher.tres") as RecipeData
	site.position = _shell.session.to_local(spot + Vector2(32.0, 0.0))
	_shell.session.add_child(site)
	await _record(20)
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	for tag: DataEnums.ItemTag in site.recipe.input_tags:
		site.tags_deposited[tag] = site.recipe.input_tags[tag]
	site.work(1.0)
	await _record(50)
	_shell.session.show_bubble(_body, "¡Asere, qué calor!")
	await _record(150)
	# la-polvareda and el-bote: a short run, then loot thrown out beside the body.
	var run := MoveIntent.new()
	run.direction = Vector2.LEFT
	run.run = true
	for i: int in 30:
		_body.intent = run
		await _record(1)
	_body.intent = MoveIntent.new()
	await _record(40)
	var at: Vector2 = _shell.session.to_local(_body.global_position + Vector2(18.0, 6.0))
	_shell.session.spawn_pickup(&"coco", 1, at, 0.0, at + Vector2(-14.0, -4.0))
	await _record(60)


# Runs `count` frames, saving every other one.
func _record(count: int) -> void:
	for i: int in count:
		await RenderingServer.frame_post_draw
		_tick += 1
		if _tick % 2 == 0:
			_save_reel_frame()
		await get_tree().process_frame


func _save_reel_frame() -> void:
	var window_size := DisplayFit.window_size(_scale)
	var image := get_viewport().get_texture().get_image()
	if image.get_size() != window_size:
		image.resize(window_size.x, window_size.y, Image.INTERPOLATE_NEAREST)
	var middle := image.get_region(Rect2i(ZOOM.position * _scale, ZOOM.size * _scale))
	var strip := image.get_region(Rect2i(Vector2i(152, 328) * _scale, Vector2i(336, 32) * _scale))
	var frame := Image.create(maxi(middle.get_width(), strip.get_width()), middle.get_height() + strip.get_height(), false, middle.get_format())
	frame.fill(Color(0.13, 0.125, 0.2))
	frame.blit_rect(middle, Rect2i(Vector2i.ZERO, middle.get_size()), Vector2i((frame.get_width() - middle.get_width()) / 2, 0))
	frame.blit_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), Vector2i(0, middle.get_height()))
	frame.save_png(_out_dir.path_join("reel/%04d.png" % _reel_frame))
	_reel_frame += 1

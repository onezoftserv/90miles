extends Node
## Manual capture of the game as a lone player sees it on the first island at high and at low tide
## (mareas: the uncovered band is the island's own beach art, not shapes laid over the water). Run
## windowed or under xvfb (it needs a real renderer, so never headless and never in CI):
##   godot --path game res://tests/manual/capture_shore.tscn -- --out=<dir>
## A spoken line shows over the player in both. Writes <dir>/shore_high.png and <dir>/shore_low.png.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTLE_FRAMES: int = 40
## Seconds of the day at which the shipped tide is high, then low.
const TIMES: Dictionary[String, float] = {"high": 20.0, "low": 150.0}

var _out_dir: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
	if _out_dir.is_empty():
		push_error("capture_shore: pass --out=<dir>")
		get_tree().quit(1)
		return
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = "user://capture_shore_settings.cfg"
	add_child(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.island.with_creatures = false
	await _frames(SETTLE_FRAMES)
	# Stand by the east shore, where the band is widest.
	var body := shell.session.body(1)
	var built: IslandLayout = shell.island.built
	body.global_position = Vector2(built.raft_site) * IslandLayout.TILE
	for key: String in TIMES:
		WeatherManager.stop()
		WeatherManager.sky.start_at(TIMES[key])
		# A spoken line over the player, so the bubble's plate is in the picture too.
		shell.session.show_bubble(body, "Asere, esta sed me va a matar.", null, 30.0)
		await _frames(SETTLE_FRAMES)
		var path := _out_dir.path_join("shore_%s.png" % key)
		print("capture_shore: %s -> %s (%s)" % [key, path, error_string(get_viewport().get_texture().get_image().save_png(path))])
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame

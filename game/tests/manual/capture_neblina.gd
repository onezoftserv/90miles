extends Node
## Manual capture of the fog (la-neblina) as a lone player sees it: a reef at dawn in the calm, in the
## fog coming in and in the fog; the same beach at night beside a fire's light; and a raft at sea. Run
## windowed or under xvfb (it needs a real renderer, so never headless and never in CI):
##   godot --path game res://tests/manual/capture_neblina.tscn -- --out=<dir>
## Writes <dir>/neblina_<what>.png.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTLE_FRAMES: int = 40
const FOG: StringName = &"neblina"
const DAWN_S: float = 50.0
const NIGHT_S: float = 480.0

var _out_dir: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
	if _out_dir.is_empty():
		push_error("capture_neblina: pass --out=<dir>")
		get_tree().quit(1)
		return
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = "user://capture_neblina_settings.cfg"
	add_child(shell)
	shell.seed_source = func() -> int: return 1
	(shell.screen as TitleScreen).solo_requested.emit()
	await _frames(SETTLE_FRAMES)
	shell.travel.call(&"_relocate", &"reef_traps", 3)
	await _frames(SETTLE_FRAMES * 4)
	var cycle: WeatherCycle = WeatherManager.sky.weather
	_at(DAWN_S)
	await _frames(SETTLE_FRAMES)
	await _shot("calm")
	cycle.warn_weather(FOG)
	cycle.pending_in_s = cycle.pending.warning_lead_s * 0.4
	await _shot("coming")
	cycle.start_weather(FOG)
	await _shot("dawn")
	_at(NIGHT_S)
	cycle.start_weather(FOG)
	await _shot("night")
	_at(DAWN_S)
	shell.call(&"_on_route_started", &"raft", shell.session.peer_ids())
	await _frames(SETTLE_FRAMES * 4)
	cycle.start_weather(FOG)
	await _shot("sea")
	get_tree().quit()


func _at(seconds: float) -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(seconds)


func _shot(what: String) -> void:
	await _frames(SETTLE_FRAMES)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/neblina_%s.png" % [_out_dir, what])


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame

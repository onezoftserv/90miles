extends Node
## run-bot-movie: one bot run drawn on screen, for Godot's movie writer. The bot steps the game by
## hand (tests/helpers/run_bot.gd); this scene asks it to draw one frame every `--every` game
## seconds, so at the movie's fixed fps the video plays `fps * every` times faster than the game:
##   xvfb-run -s "-screen 0 1280x720x24" godot --path game --rendering-driver opengl3 \
##       --resolution 1280x720 --fixed-fps 30 --write-movie /tmp/run.avi \
##       res://tests/manual/run_bot_movie.tscn -- --seed=2 --policy=attentive --party=1 --every=0.2
## Prints "RUNBOT run ..." (the table's line) when the run ends, then quits.
##
## The bot draws its frames with the tree paused, so nothing simulates twice. What only draws (a
## script with `_process` and no `_physics_process`, and the engine's sprite animations, particles
## and cameras) is switched to PROCESS_MODE_ALWAYS here as it enters the tree, and the engine's time
## scale makes one drawn frame as long as the game time between two frames. The few `_process`
## scripts that change the game are left paused (KEEP_PAUSED), and every other node that would
## inherit a drawing parent's mode is set to pause, so the simulation only moves in the bot's steps.

## `_process` scripts that change what the bot plays (the tide, notes that become perks, the clock,
## rest, the net, a hidden item's reveal) or that hold the whole run (the shell), left paused.
const KEEP_PAUSED: PackedStringArray = [
	"tide_keeper.gd", "apuntes_keeper.gd", "weather_manager.gd", "rest_keeper.gd", "player_net.gd",
	"net_manager.gd", "game_shell.gd", "world_item.gd",
]
const MOVIE_FPS: float = 30.0

var run_seed: int = 2
var policy_name: String = "attentive"
var party: int = 1
var every_s: float = 0.2
var hold_s: float = 4.0
var language: String = "es"
var look: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			run_seed = int(arg.trim_prefix("--seed="))
		elif arg.begins_with("--policy="):
			policy_name = arg.trim_prefix("--policy=")
		elif arg.begins_with("--party="):
			party = int(arg.trim_prefix("--party="))
		elif arg.begins_with("--every="):
			every_s = float(arg.trim_prefix("--every="))
		elif arg.begins_with("--hold="):
			hold_s = float(arg.trim_prefix("--hold="))
		elif arg.begins_with("--lang="):
			language = arg.trim_prefix("--lang=")
		elif arg.begins_with("--look="):
			look = arg.trim_prefix("--look=")
	Engine.time_scale = every_s * MOVIE_FPS
	get_tree().node_added.connect(_on_node_added)
	_main.call_deferred()


func _on_node_added(node: Node) -> void:
	if _draws(node):
		node.process_mode = Node.PROCESS_MODE_ALWAYS
	elif node.process_mode == Node.PROCESS_MODE_INHERIT:
		# A drawing parent is ALWAYS now: what inherits from it must still pause with the game.
		node.process_mode = Node.PROCESS_MODE_PAUSABLE


func _draws(node: Node) -> bool:
	if node is AnimatedSprite2D or node is AnimationPlayer or node is Camera2D \
			or node is CPUParticles2D or node is GPUParticles2D:
		return true
	var script: Script = node.get_script() as Script
	if script == null or script.resource_path.get_file() in KEEP_PAUSED:
		return false
	var draws: bool = false
	for method: Dictionary in script.get_script_method_list():
		if method["name"] == "_physics_process":
			return false
		if method["name"] == "_process":
			draws = true
	return draws


func _main() -> void:
	var bot := RunBot.new()
	bot.log_events = OS.get_cmdline_user_args().has("--events")
	bot.frame_every_s = every_s
	bot.language = language
	bot.large_letters = OS.get_cmdline_user_args().has("--large")
	bot.look = look
	# The movie is written at --fixed-fps 30.
	bot.hold_end_frames = maxi(int(hold_s * MOVIE_FPS), 1)
	var report: Dictionary = await bot.play(self, run_seed, RunBot.policy_of(policy_name), party)
	Engine.time_scale = 1.0
	print(RunBotTable.run_line(report))
	for line: String in report["events"]:
		print("RUNBOT event ", line)
	AudioManager.stop_loops()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(0)

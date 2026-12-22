extends Node
## One whole run in the hands of a gamepad, with the comfort options on (tests/helpers/pad_bot.gd): from a
## first launch to the summary, `--speed` times as fast as a player's game, every frame the game's own.
##   godot --headless --path game res://tests/manual/pad_run.tscn -- --seed=2 [--policy=idle] [--speed=4] [--safe]
## Prints "PADRUN ..." lines as it plays, each "PADRUN problem" being a button that did not do what the
## prompt or the window promised, then the run's line and the counts. Manual, never CI.

var run_seed: int = 2
var policy_name: String = "idle"
var bot: PadBot = PadBot.new()


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			run_seed = int(arg.trim_prefix("--seed="))
		elif arg.begins_with("--policy="):
			policy_name = arg.trim_prefix("--policy=")
		elif arg.begins_with("--speed="):
			bot.speed = float(arg.trim_prefix("--speed="))
		elif arg == "--safe":
			bot.safe = true
	_main.call_deferred()


func _main() -> void:
	bot.water = 0
	bot.fish = 0
	var report: Dictionary = await bot.play(self, run_seed, RunBot.policy_of(policy_name), 1)
	print(RunBotTable.run_line(report))
	print("PADRUN presses %s" % [bot.presses])
	print("PADRUN windows %s" % [bot.windows])
	print("PADRUN kept alive %d times; %d problems" % [bot.saved, bot.problems.size()])
	for line: String in bot.problems:
		print("PADRUN problem at the end: ", line)
	AudioManager.stop_loops()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(0)

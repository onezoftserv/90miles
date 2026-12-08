extends Node
## run-bot: the measured table. Plays whole runs with RunBot (tests/helpers/run_bot.gd) over a range
## of seeds, policies and party sizes and prints one line per run and one row per (policy, party):
##   godot --headless --path game res://tests/manual/run_bot_table.tscn -- --seeds=20 --from=1 \
##       --policies=attentive,rusher,idle --party=1,4 [--verbose] [--events] [--trace]
## A scene, not a `-s` script, because the bot names the project's classes and autoloads.
## "RUNBOT run ..." lines are one run each; "RUNBOT row ..." lines are medians with ranges.

var seeds: int = 5
var from: int = 1
var policies: PackedStringArray = ["attentive", "rusher", "idle"]
var parties: PackedInt32Array = [1, 4]
var verbose: bool = false
var events: bool = false
var trace: bool = false


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--seeds="):
			seeds = int(arg.trim_prefix("--seeds="))
		elif arg.begins_with("--from="):
			from = int(arg.trim_prefix("--from="))
		elif arg.begins_with("--policies="):
			policies = arg.trim_prefix("--policies=").split(",")
		elif arg.begins_with("--party="):
			parties = PackedInt32Array()
			for part: String in arg.trim_prefix("--party=").split(","):
				parties.append(int(part))
		elif arg == "--verbose":
			verbose = true
		elif arg == "--events":
			events = true
		elif arg == "--trace":
			events = true
			trace = true
	_main.call_deferred()


func _main() -> void:
	for party: int in parties:
		for policy_name: String in policies:
			var runs: Array[Dictionary] = []
			for run_seed: int in range(from, from + seeds):
				var bot := RunBot.new()
				bot.log_events = events
				bot.trace = trace
				bot.profile = OS.get_cmdline_user_args().has("--profile")
				var started: int = Time.get_ticks_msec()
				var report: Dictionary = await bot.play(self, run_seed, RunBot.policy_of(policy_name), party)
				report["wall_ms"] = Time.get_ticks_msec() - started
				runs.append(report)
				print(RunBotTable.run_line(report))
				if report.has("profile"):
					print("RUNBOT profile steps=%d %s" % [report["steps"], report["profile"]])
				if verbose:
					for stop: Dictionary in report["stops"]:
						print(RunBotTable.stop_line(stop))
				for line: String in report["events"]:
					print("RUNBOT event ", line)
			print(RunBotTable.row_line(policy_name, party, runs))
	get_tree().quit(0)

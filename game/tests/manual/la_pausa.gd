extends Node
## la-pausa-larga: one solo run by the bot, kept in a file as the game keeps it, for killing the program in
## the middle of. Launched again with the same --name it goes on with the run, as "Seguir el viaje" does.
##   godot --headless --path game res://tests/manual/la_pausa.tscn -- --name=uno [--seed=1] [--policy=attentive]
## Each save prints "PAUSA kept ..." and a launch that finds a run "PAUSA on ...": nothing the player had
## may be more in the second than in the last of the first. "PAUSA over" is the run's end; its file must
## be gone, and the exit code is 1 when it is not.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var shell: GameShell
var _path: String = "user://pausa.cfg"
var _seed: int = 1
var _policy: String = "attentive"
var _said: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--name="):
			_path = "user://pausa_%s.cfg" % arg.trim_prefix("--name=")
		elif arg.begins_with("--seed="):
			_seed = int(arg.trim_prefix("--seed="))
		elif arg.begins_with("--policy="):
			_policy = arg.trim_prefix("--policy=")
	_main.call_deferred()


func _main() -> void:
	RunSave.enabled = true
	var tuning := RunSaveTuning.standard()
	tuning.every_s = 0.0
	# The one before was killed, so nobody is playing it.
	tuning.silent_after_s = 0.0
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = _path
	# The bot holds the tree paused between its steps: only this node goes on, to tell what was kept.
	shell.process_mode = Node.PROCESS_MODE_PAUSABLE
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(shell)
	var bot := RunBot.new()
	bot.lent_shell = shell
	if (shell.screen as TitleScreen).go_on.visible:
		(func() -> void: _say("on")).call_deferred()
	var report: Dictionary = await bot.play(self, _seed, RunBot.policy_of(_policy))
	set_process(false)
	# aunque-se-vaya-la-luz: the file of a run that ended goes as its summary is left.
	shell._end_run()
	var left: bool = not shell.run_save().read().is_empty()
	print("PAUSA over cause=%s islands=%d left=%s" % [report["cause"], report["islands"], left])
	shell.queue_free()
	await get_tree().process_frame
	get_tree().quit(1 if left or report["stalled"] else 0)


func _process(_delta: float) -> void:
	_say("kept")


func _say(what: String) -> void:
	if shell == null or shell.session == null or shell.travel == null or shell.session.body(1) == null:
		return
	var body := shell.session.body(1)
	var line: String = "island=%d day=%d time=%.0f health=%.0f thirst=%.0f hunger=%.0f sea=%s entries=%d" % [shell.travel.history.current_index(), WeatherManager.sky.clock.day,
			WeatherManager.sky.clock.time_of_day_s, body.meters.health, body.meters.thirst, body.meters.hunger, body.meters.at_sea, shell.travel.history.entries.size()]
	if line != _said:
		_said = line
		print("PAUSA %s %s" % [what, line])

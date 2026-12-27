extends Node
## a-dos-pantallas: a whole run of two friends in two real games, the host's and the one that joined, each in its own
## language, with every text of both screens written down in the order it shows (ScreenRecorder), so somebody can read
## what each friend is told, side by side. The run bot plays both players on the host, as the engine runs the game
## (RunBot.live); each player also does what a person does and a bot does not, in turns ashore: talks to whoever stands
## there, chats with the companions, reads signs and papers, opens the set piece. The two games keep to the same frame
## (InStep), as fast as the computer goes.
##   python3 -I tools/text/two_screens.py --seed=1 --out=/tmp/two        # starts both, and writes the page
##   godot --headless --path game --fixed-fps 20 res://tests/manual/two_screens.tscn -- --as=host --seed=1 --lang=es --out=/tmp/two
##   godot --headless --path game --fixed-fps 20 res://tests/manual/two_screens.tscn -- --as=guest --lang=en --out=/tmp/two
## `--join-at=3`: the friend comes in when the host stands on the third island. `--leave-at=3`: the friend's game goes
## back to its title a minute after the party lands there, and joins again `--back-after=60` seconds later.

const NAMES: Dictionary[String, String] = {"host": "Yuni", "guest": "Maikel"}
const LOOKS: Dictionary[String, String] = {"host": "body_woman:1:hair_6", "guest": ""}
const MATES: int = 2
const MEET_S: float = 25.0
## A person reads this many letters a second, and looks a moment before they choose.
const READ_CHARS_PER_S: float = 15.0
const HOST_PEER: int = 1
const WAIT_LIMIT_S: float = 120.0
const LEAVE_AFTER_S: float = 60.0
## The screens are read every so many frames: nobody reads a text shorter than that.
const LOOK_EVERY: int = 3

var side: String = "host"
var port: int = 24680
var run_seed: int = 1
var policy_name: String = "attentive"
var language: String = "es"
var out_dir: String = "user://"
var run_name: String = "two"
var social_every_s: float = 40.0
var join_at: int = 0
var leave_at: int = 0
var back_after_s: float = 60.0
var islands: int = 0
var fresh: bool = true

var shell: GameShell
var bot: RunBot
var recorder: ScreenRecorder = ScreenRecorder.new()
var in_step: InStep

var _played_s: float = 0.0
var _done: bool = false
var _asked_in: bool = false
var _asked_out: bool = false
# This screen's own reader: what is open now, how long it has been, how long it takes.
var _open_now: Object = null
var _open_s: float = 0.0
var _read_s: float = 0.0
# Host: by peer, what they did already, when they do the next thing, where the bot had them and until when they stand.
var _deeds: Dictionary[int, Dictionary] = {}
var _next_deed_s: Dictionary[int, float] = {}
var _back_to: Dictionary[int, Vector2] = {}
var _stand_until_s: Dictionary[int, float] = {}
var _island: Node = null
var _landed_s: float = 0.0


func _ready() -> void:
	# Before the players' network step (-5), which takes the friend's intents.
	process_physics_priority = -100
	process_priority = -100
	for arg: String in OS.get_cmdline_user_args():
		var key: String = arg.get_slice("=", 0)
		var value: String = arg.get_slice("=", 1)
		match key:
			"--as":
				side = value
			"--port":
				port = int(value)
			"--seed":
				run_seed = int(value)
			"--policy":
				policy_name = value
			"--lang":
				language = value
			"--out":
				out_dir = value
			"--name":
				run_name = value
			"--social":
				social_every_s = float(value)
			"--join-at":
				join_at = int(value)
			"--leave-at":
				leave_at = int(value)
			"--back-after":
				back_after_s = float(value)
			"--islands":
				islands = int(value)
			"--keep":
				fresh = false
	get_tree().node_added.connect(_on_node_added)
	in_step = InStep.hosted(port + 1000) if side == "host" else InStep.joined(port + 1000)
	recorder.clock = _run_s
	recorder.island = _island_now
	_main.call_deferred()


func _on_node_added(node: Node) -> void:
	if node is PlayerNet:
		(node as PlayerNet).clock = _clock_s
	elif node is CoopSession:
		(node as CoopSession).clock = _clock_s


## This game's own seconds: its steps, however fast the computer makes them.
func _clock_s() -> float:
	return _played_s


## The run's seconds: the host's, on both screens.
func _run_s() -> float:
	if side == "host":
		return bot.game_s if bot != null else 0.0
	return float(in_step.heard.get("s", 0.0))


func _main() -> void:
	var settings_path: String = "user://two_%s_%s.cfg" % [run_name, side]
	if fresh:
		for file: String in [settings_path, Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
		var settings := GameSettings.new(settings_path)
		settings.player_name = NAMES[side]
		settings.name_asked = true
		settings.fullscreen = false
		settings.language = language
		settings.save()
		if not LOOKS[side].is_empty():
			var config := ConfigFile.new()
			config.load(settings_path)
			config.set_value("player", "pinta", LOOKS[side])
			config.save(settings_path)
	shell = RunBot.SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	shell.clock = _clock_s
	await _frames_of(5)
	if side == "host":
		await _host()
	else:
		await _guest()
	_done = true
	_write()
	AudioManager.stop_loops()
	in_step.hang_up()
	shell.back_to_title()
	await _frames_of(3)
	get_tree().quit(0)


func _write() -> void:
	var path: String = out_dir.path_join("%s_%d_%s_%s.tsv" % [run_name, run_seed, side, language])
	var count: int = recorder.write(path)
	if _done:
		print("SCREEN %s: %d texts" % [path, count])


func _host() -> void:
	var fixed: int = run_seed
	shell.seed_source = func() -> int: return fixed
	shell.port = port
	shell.start_host()
	if shell.session == null:
		push_error("two_screens: no game opened on port %d" % port)
		return
	if join_at <= 1:
		in_step.say({"do": "join"})
		_asked_in = true
		if not await _until(func() -> bool: return shell.session != null and shell.session.roster.size() >= 2):
			return
	await _frames_of(30)
	shell.session.begin_run()
	var wanted: int = 1 if join_at > 1 else 2
	if not await _until(func() -> bool: return shell.flow == GameShell.Flow.RUN and shell.session.peer_ids().size() >= wanted and shell.island != null):
		return
	await _frames_of(30)
	bot = RunBot.new()
	bot.lent_shell = shell
	bot.live = true
	bot.language = language
	bot.islands_limit = islands
	bot.stands_still = _stands_still
	var report: Dictionary = await bot.play(self, run_seed, RunBot.policy_of(policy_name), wanted)
	print(RunBotTable.run_line(report))
	await _read_the_end()


func _guest() -> void:
	if not await _until(func() -> bool: return _told_to(&"join"), 100000.0):
		return
	while true:
		shell.call(&"_join", "127.0.0.1", port)
		if not await _until(func() -> bool: return shell.flow == GameShell.Flow.RUN and shell.session != null and shell.session.body(_me()) != null):
			return
		await _until(func() -> bool: return shell.flow != GameShell.Flow.RUN or not in_step.together() or _is_told_to(&"leave"), 100000.0)
		if not _told_to(&"leave"):
			break
		var left_s: float = _run_s()
		shell.back_to_title()
		await _until(func() -> bool: return _run_s() - left_s >= back_after_s or not in_step.together(), 100000.0)
	await _read_the_end()


# The ending's pages and the summary, as they are read.
func _read_the_end() -> void:
	await _until(func() -> bool: return shell.screen is SummaryScreen, 20.0)
	var summary := shell.screen as SummaryScreen
	if summary == null:
		return
	await _until(func() -> bool: return summary.ending == null, 600.0)
	await _frames_of(150)


func _frames_of(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


# Waits for `ready` within `limit_s` of this game's seconds.
func _until(ready: Callable, limit_s: float = WAIT_LIMIT_S) -> bool:
	var from_s: float = _played_s
	while not ready.call():
		if _played_s - from_s > limit_s:
			push_error("two_screens %s: waited %d s in vain (flow %d)" % [side, int(limit_s), shell.flow])
			return false
		await get_tree().process_frame
	return true


func _me() -> int:
	return shell.session.multiplayer.get_unique_id() if is_instance_valid(shell.session) and shell.session.is_inside_tree() else 0


func _is_told_to(what: StringName) -> bool:
	return in_step.inbox.any(func(message: Dictionary) -> bool: return message.get("do", "") == String(what))


func _told_to(what: StringName) -> bool:
	for message: Dictionary in in_step.inbox:
		if message.get("do", "") == String(what):
			in_step.inbox.erase(message)
			return true
	return false


func _physics_process(delta: float) -> void:
	_played_s += delta
	if side != "host" or bot == null or not is_instance_valid(bot.session):
		return
	# The friend's steps come from their own game, with nobody at its keys: they carry what the bot wants of them.
	for agent: RunBot.Agent in bot.agents:
		if agent.peer == HOST_PEER or not is_instance_valid(agent.body):
			continue
		var net := agent.body.get_node_or_null(^"PlayerNet") as PlayerNet
		if net == null:
			continue
		for pending: PendingIntent in net.get(&"_queue"):
			pending.intent = agent.body.intent


func _process(delta: float) -> void:
	if _done:
		return
	in_step.step({"busy": _is_reading(), "s": _run_s(), "flow": shell.flow if shell != null else -1})
	if shell == null:
		return
	if side == "guest":
		_do_as_told()
	elif bot != null and is_instance_valid(bot.session) and shell.flow == GameShell.Flow.RUN:
		_be_sociable()
	_read_what_is_open(delta)
	if is_instance_valid(shell.session):
		recorder.listen(shell.session)
	if in_step.frame % LOOK_EVERY == 0:
		recorder.look(shell)
	if in_step.frame % 600 == 0:
		print("PACE %s frame %d at %d s real: process %.1f ms, steps %.1f ms, waited %.1f ms a frame, %d nodes" % [side, in_step.frame, Time.get_ticks_msec() / 1000, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, in_step.waited_ms / 600.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
		in_step.waited_ms = 0.0
		_write()


# The island this screen shows; 0 at sea and on the screens between.
func _island_now() -> int:
	if shell == null or shell.travel == null or not is_instance_valid(shell.travel) or not shell.crossings.is_empty() or shell.flow != GameShell.Flow.RUN:
		return 0
	return shell.travel.history.current_index()


# --- what is open on this screen ------------------------------------------------------------------------------------

func _is_reading() -> bool:
	return _on_top() != null


# The window, paper or talk that is open here, or null.
func _on_top() -> Object:
	if shell == null or shell.flow != GameShell.Flow.RUN or not is_instance_valid(shell.session):
		return null
	var hud: RunHud = shell.hud
	if hud == null or not is_instance_valid(hud):
		return null
	var keeper := NpcKeeper.of(shell.session)
	if keeper != null and not keeper.is_queued_for_deletion():
		if keeper.panel != null and is_instance_valid(keeper.panel) and keeper.panel.is_open():
			return keeper.panel
		if keeper.choices != null and is_instance_valid(keeper.choices.panel) and keeper.choices.panel.is_open():
			return keeper.choices.panel
	if hud.set_piece_panel.is_open():
		return hud.set_piece_panel
	return hud.sign_note if hud.sign_note.is_open() else null


# A person reads what opened, then shuts it or picks something.
func _read_what_is_open(delta: float) -> void:
	var top: Object = _on_top()
	if top != _open_now:
		_open_now = top
		_open_s = 0.0
		_read_s = _time_to_read(top)
	if top == null:
		return
	_open_s += delta
	if _open_s < _read_s:
		return
	if top is SignNote:
		(top as SignNote).close()
	elif top is ChoicePanel:
		_choose(top as ChoicePanel)
	elif top is SetPiecePanel:
		var panel := top as SetPiecePanel
		var open_ones: Array[int] = []
		for i: int in panel.choice_count():
			if not panel.is_dimmed(i):
				open_ones.append(i)
		if not open_ones.is_empty():
			panel.choose(open_ones[run_seed % open_ones.size()])
		panel.close()


func _time_to_read(top: Object) -> float:
	if top is SignNote:
		return 1.0 + float((top as SignNote).text_shown().length()) / READ_CHARS_PER_S
	if top is SetPiecePanel:
		return 10.0
	return 4.0


# "Come with me" while there is room for one more; else the first thing on the list.
func _choose(panel: ChoicePanel) -> void:
	var keeper := NpcKeeper.of(shell.session)
	var pick: int = 0
	for i: int in panel.shown.size():
		if panel.shown[i].id == &"come":
			pick = i if keeper.companions != null and keeper.companions.members.size() < MATES else (i + 1) % panel.shown.size()
	panel.choose(pick)
	panel.close()


# Guest: what a player does alone on their own screen (a sign is read where one stands): the host's bot says when.
func _do_as_told() -> void:
	for message: Dictionary in in_step.inbox.duplicate():
		var what: String = message.get("do", "")
		if what != "sign" and what != "piece":
			continue
		in_step.inbox.erase(message)
		if not is_instance_valid(shell.session) or not is_instance_valid(shell.island):
			continue
		_open_there(what, Vector2(float(message["x"]), float(message["y"])))


# Opens the sign or the set piece that stands at `at` on this screen.
func _open_there(what: String, at: Vector2) -> void:
	if what == "sign":
		for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
			var there := node as IslandSign
			if there != null and there.global_position.distance_to(at) < 1.0:
				shell.hud.sign_note.open(there)
				return
	else:
		for node: Node in shell.session.find_children("*", "", true, false) + shell.island.find_children("*", "", true, false):
			var site := node as SetPieceSite
			if site != null and site.global_position.distance_to(at) < 1.0:
				shell.hud.set_piece_panel.show_for(site)
				return


# --- host: what a person does ashore, for both ------------------------------------------------------------------------

func _stands_still(peer: int) -> bool:
	if bot.game_s < _stand_until_s.get(peer, -1.0) or bot.session.is_dropped(peer):
		return true
	return _is_reading() if peer == HOST_PEER else bool(in_step.heard.get("busy", false))


func _be_sociable() -> void:
	var level: Node = shell.island
	if not shell.crossings.is_empty() or not is_instance_valid(level):
		return
	if join_at > 1 and not _asked_in and shell.travel.history.current_index() >= join_at:
		_asked_in = true
		in_step.say({"do": "join"})
	if level != _island:
		_island = level
		_landed_s = bot.game_s
		print("LAND %.0f island %d %s" % [bot.game_s, shell.travel.history.current_index(), shell.travel.history.current_id()])
		_back_to.clear()
		var turn: int = 0
		for agent: RunBot.Agent in bot.agents:
			_next_deed_s[agent.peer] = bot.game_s + MEET_S + turn * social_every_s * 0.5
			turn += 1
		return
	if leave_at > 0 and not _asked_out and shell.travel.history.current_index() >= leave_at and bot.game_s - _landed_s >= LEAVE_AFTER_S:
		_asked_out = true
		in_step.say({"do": "leave"})
	if bot.session.capture != null and bot.session.capture.playing:
		return
	for agent: RunBot.Agent in bot.agents:
		var peer: int = agent.peer
		if _stands_still(peer) or not is_instance_valid(agent.body):
			continue
		if _back_to.has(peer):
			agent.body.global_position = _back_to[peer]
			_back_to.erase(peer)
		if bot.call(&"_acting", agent) != true or agent.body.rest_state != 0 or bot.game_s < _next_deed_s.get(peer, bot.game_s + MEET_S):
			if not _next_deed_s.has(peer):
				_next_deed_s[peer] = bot.game_s + MEET_S
			continue
		_do_something(agent)


func _do_something(agent: RunBot.Agent) -> void:
	var peer: int = agent.peer
	var done: Dictionary = _deeds.get_or_add(peer, {})
	var best: Array = []
	var nearest: float = INF
	for option: Array in _options(agent):
		var times: int = int(done.get(option[0], 0))
		var weight: float = agent.body.global_position.distance_to(option[1]) + 100000.0 * times
		if times < int(option[3]) and weight < nearest:
			nearest = weight
			best = option
	if best.is_empty():
		_next_deed_s[peer] = bot.game_s + 10.0
		return
	done[best[0]] = int(done.get(best[0], 0)) + 1
	_next_deed_s[peer] = bot.game_s + social_every_s
	_back_to[peer] = agent.body.global_position
	_stand_until_s[peer] = bot.game_s + 1.5
	agent.body.global_position = (best[1] as Vector2) + Vector2(8.0, 0.0)
	print("DEED %.0f %s: %s" % [bot.game_s, bot.session.player_name(peer), best[0]])
	(best[2] as Callable).call()


# What there is for `agent` to do on this island: [key, where, what, how many times].
func _options(agent: RunBot.Agent) -> Array[Array]:
	var found: Array[Array] = []
	var index: int = shell.travel.history.current_index()
	var keeper := NpcKeeper.of(bot.session)
	var body: PlayerBody = agent.body
	if keeper != null and not keeper.is_queued_for_deletion():
		for id: StringName in keeper.cells_placed():
			var standing := keeper.body_of(id)
			if standing != null:
				found.append(["npc %d %s" % [index, id], standing.global_position, func() -> void: standing.interactable.use(body), 2])
		if keeper.companions != null:
			for id: StringName in keeper.companions.members:
				var member: CompanionKeeper.Member = keeper.companions.members[id]
				if member.where == CompanionKeeper.Where.ISLAND and member.state.alive and is_instance_valid(member.body):
					found.append(["mate %d %s" % [index, id], member.body.global_position, func() -> void: keeper.companions.used(member.body, body), 2])
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var there := node as IslandSign
		if there != null and there.enabled and not String(there.name).begins_with("ReadingPaper"):
			found.append(["sign %d %s" % [index, there.name], there.global_position, _ask_to_open.bind(agent.peer, "sign", there.global_position), 1])
	for node: Node in bot.session.find_children("*", "", true, false) + shell.island.find_children("*", "", true, false):
		var site := node as SetPieceSite
		if site != null and site.is_open():
			found.append(["piece %d %s" % [index, site.name], site.global_position, _ask_to_open.bind(agent.peer, "piece", site.global_position), 1])
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and body.inventory.item_for(item.item_id) is TextData:
			found.append(["paper %s" % item.item_id, item.global_position, func() -> void: bot.session.text_read.emit(body, item.item_id), 1])
	return found


func _ask_to_open(peer: int, what: String, at: Vector2) -> void:
	if peer == HOST_PEER:
		_open_there(what, at)
	else:
		in_step.say({"do": what, "x": at.x, "y": at.y})

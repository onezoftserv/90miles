extends "res://tests/manual/run_bot_movie.gd"
## de-corrido: whole runs in a row on ONE profile, with every text the screen shows written down in the order
## it shows, so somebody can read a run as a player does. The run bot plays; besides, at most once every
## `--social` game seconds ashore, its player does what a person does and a bot does not: talks to whoever
## stands there (and says yes to the first two who ask to come along), chats with the companions, reads the
## signs, opens the island's set piece and picks something, reads the papers lying about. The game waits while a talk or a
## sign is open.
##   godot --headless --path game --fixed-fps 30 res://tests/manual/screen_diary.tscn -- \
##     --name=uno --from=1 --runs=3 --policy=attentive --every=0.5 --lang=es --out=/tmp/diary
## Writes <out>/<name>_<run>_<lang>.tsv, one row a text: island (0 at sea and on the screens between), seconds
## of the run, seconds it stayed, where, text. Numbers of the bars, the clock and the bag are left out.

## Boxes whose texts are numbers or keys, by a piece of their path.
const LEFT_OUT: PackedStringArray = ["/Bars/", "Clock/Left", "/Weight", "JourneyRow", "CardHint", "/Prompt", "TeammateBlock", "/Floats/", "CraftList", "NameTag", "/Strip/ItemLine", "Clock/Words/Day", "PauseMenu", "SiteArrow", "SignNote/Close", "/Integrity", "TitleScreen/", "/Buttons/", "LoadWait", "/Name", "LengthTotal"]
## A text that comes back in the same place this soon is the same text still (a notice cut by an order).
const SAME_S: float = 6.0
const SEEN_ALPHA: float = 0.2
const MATES: int = 2
const MEET_S: float = 25.0

var profile_name: String = "uno"
var runs: int = 1
var out_dir: String = "user://"
var social_every_s: float = 40.0
var bot: RunBot
var rows: Array[Dictionary] = []

# Path of a label -> the row it is on now.
var _on: Dictionary[String, Dictionary] = {}
var _done: Dictionary[String, int] = {}
var _next_social_s: float = 0.0
var _island: Node = null
var _back_to: Vector2 = Vector2.INF
var _read_left_s: float = 0.0
var _piece_pick: int = -1
var _run: int = 0
var _waits: int = 0
# What was shouted lately, as words alone -> whoever shouted it.
var _shouted: Dictionary[String, String] = {}
var _heard_session: CoopSession = null
var _policies: PackedStringArray = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--name="):
			profile_name = arg.trim_prefix("--name=")
		elif arg.begins_with("--from="):
			run_seed = int(arg.trim_prefix("--from="))
		elif arg.begins_with("--runs="):
			runs = int(arg.trim_prefix("--runs="))
		elif arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--social="):
			social_every_s = float(arg.trim_prefix("--social="))
		elif arg.begins_with("--policies="):
			_policies = arg.trim_prefix("--policies=").split(",")
	super()


func _main() -> void:
	var first: int = int(run_seed)
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--from="):
			first = int(arg.trim_prefix("--from="))
	var settings_path: String = "user://diary_%s_%s.cfg" % [profile_name, language]
	for file: String in [settings_path, Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	var settings := GameSettings.new(settings_path)
	settings.player_name = "Yuni"
	settings.name_asked = true
	settings.fullscreen = false
	settings.language = language
	settings.save()
	var shell := RunBot.SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	await _frames_of(5)
	for run: int in runs:
		_run = run + 1
		rows = []
		_on = {}
		_done = {}
		_next_social_s = 0.0
		bot = RunBot.new()
		bot.lent_shell = shell
		bot.language = language
		bot.frame_every_s = every_s
		bot.reading = _is_reading
		bot.with_everybody = true
		var report: Dictionary = await bot.play(self, first + run, RunBot.policy_of(_policies[mini(run, _policies.size() - 1)] if not _policies.is_empty() else policy_name), party)
		print(RunBotTable.run_line(report))
		await _after_run(shell)
		_write()
		if not (shell.screen is SummaryScreen) and not (shell.screen is TitleScreen):
			# Two hours are up: whoever gives a run up keeps what they read in it.
			shell.call(&"_abandon")
			await _frames_of(5)
	Engine.time_scale = 1.0
	AudioManager.stop_loops()
	shell.back_to_title()
	await _frames_of(3)
	get_tree().quit(0)


# The ending's pages and the summary, as they are read.
func _after_run(shell: GameShell) -> void:
	get_tree().paused = false
	await _frames_of(4)
	var summary := shell.screen as SummaryScreen
	if summary == null:
		return
	var guard: int = 0
	while summary.ending != null and guard < 3000:
		guard += 1
		await _frames_of(1)
	await _frames_of(60)


func _frames_of(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _process(delta: float) -> void:
	if bot == null:
		return
	if is_instance_valid(bot.session) and bot.session != _heard_session:
		_heard_session = bot.session
		_heard_session.call_shown.connect(_on_shout)
	if _read_left_s > 0.0:
		_read_left_s -= delta
		if _read_left_s <= 0.0:
			_shut_what_is_read()
	elif bot.session != null and is_instance_valid(bot.session) and get_tree().paused and not _is_reading():
		_put_back()
		_be_sociable()
	_hurry_bubbles(delta)
	var now: Dictionary[String, bool] = {}
	_look(get_tree().root, 1.0, now)
	for path: String in _on.keys():
		if not now.has(path):
			_on.erase(path)


# A bubble counts the player's own seconds, and here each frame is half a second of theirs.
func _hurry_bubbles(delta: float) -> void:
	for node: Node in get_tree().get_nodes_in_group(SpeechBubble.GROUP):
		var bubble := node as SpeechBubble
		if bubble != null:
			bubble.set(&"_left_s", float(bubble.get(&"_left_s")) - (delta - EarClock.s(delta)))


func _look(from: Node, alpha: float, now: Dictionary[String, bool]) -> void:
	if from is CanvasItem:
		if not (from as CanvasItem).visible:
			return
		alpha *= (from as CanvasItem).modulate.a
		if alpha < SEEN_ALPHA:
			return
	if from is CanvasLayer and not (from as CanvasLayer).visible:
		return
	var text: String = LanguageWatch.shown_text(from)
	if not text.strip_edges().is_empty():
		_keep(from, text, now)
	for child: Node in from.get_children(true):
		_look(child, alpha, now)


func _keep(from: Node, text: String, now: Dictionary[String, bool]) -> void:
	var path: String = String(from.get_path())
	for part: String in LEFT_OUT:
		if path.contains(part):
			return
	var who: String = ""
	var card: Node = from.get_parent()
	if card is NpcTalkPanel or card is ScenePanel:
		# The card's name and key are no texts of their own.
		if text != String(card.call(&"shown_text")):
			return
		who = card.call(&"shown_name")
	now[path] = true
	var plain: String = _without_numbers(text)
	var row: Dictionary = _on.get(path, {})
	if not row.is_empty() and row["plain"] == plain:
		row["stays"] = bot.game_s - float(row["at"]) + every_s * float(_waits - int(row["waits"]))
		return
	var place: String = "/".join(path.split("/").slice(-3))
	var travel: IslandTravel = bot.shell.travel if is_instance_valid(bot.shell) else null
	var ashore: bool = travel != null and bot.shell.crossings.is_empty() and bot.shell.flow == GameShell.Flow.RUN
	for i: int in range(rows.size() - 1, maxi(rows.size() - 12, -1), -1):
		if rows[i]["place"] == place and rows[i]["plain"] == plain and bot.game_s - float(rows[i]["at"]) - float(rows[i]["stays"]) < SAME_S:
			_on[path] = rows[i]
			return
	if who.is_empty():
		who = _who_says(from, text)
	row = {"at": bot.game_s, "waits": _waits, "stays": 0.0, "place": place, "text": text, "plain": plain,
		"island": travel.history.current_index() if ashore else 0, "who": who}
	_on[path] = row
	rows.append(row)


# Whose words a bubble or a call window shows, when it can be told.
func _who_says(from: Node, text: String) -> String:
	if String(from.get_path()).contains("CallWindows"):
		return _shouted.get(_words(text), "")
	var at: Node = from
	while at != null:
		if at is SpeechBubble:
			return String(at.get_parent().name)
		at = at.get_parent()
	return ""


func _on_shout(by: Node2D, text: String) -> void:
	if is_instance_valid(by):
		_shouted[_words(text)] = String(by.name)


static func _words(text: String) -> String:
	return " ".join(text.replace("\n", " ").split(" ", false))


static func _without_numbers(text: String) -> String:
	var kept: String = ""
	for i: int in text.length():
		var letter: String = text[i]
		if not (letter >= "0" and letter <= "9"):
			kept += letter
	return kept


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	var path: String = out_dir.path_join("%s_%d_%s.tsv" % [profile_name, _run, language])
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("screen_diary: cannot write %s" % path)
		return
	for row: Dictionary in rows:
		file.store_line("%d\t%.1f\t%.1f\t%s\t%s\t%s" % [row["island"], row["at"], row["stays"], row["place"], row["who"], String(row["text"]).replace("\n", " / ").replace("\t", " ")])
	file.close()
	print("DIARY %s: %d texts" % [path, rows.size()])


# --- what a person does ashore ---------------------------------------------------------------------

# Whether the game waits: something is open and being read.
func _is_reading() -> bool:
	if not is_instance_valid(bot.session) or bot.shell.flow != GameShell.Flow.RUN:
		return false
	var hud: RunHud = bot.shell.hud
	var keeper := NpcKeeper.of(bot.session)
	var open: bool = _read_left_s > 0.0
	if keeper != null and not keeper.is_queued_for_deletion() and keeper.panel != null and is_instance_valid(keeper.panel):
		open = open or keeper.panel.is_open()
	if hud != null and is_instance_valid(hud) and hud.sign_note.is_open():
		open = true
		if _read_left_s <= 0.0:
			# A paper the game opened by itself (a bottle out of the sea).
			_read_left_s = 1.0 + float(hud.sign_note.text_shown().length()) / 15.0
	if open:
		_waits += 1
	return open


func _put_back() -> void:
	if _back_to == Vector2.INF:
		return
	var body := bot.session.body(1)
	if is_instance_valid(body):
		body.global_position = _back_to
	_back_to = Vector2.INF


func _shut_what_is_read() -> void:
	var hud: RunHud = bot.shell.hud
	if hud == null or not is_instance_valid(hud):
		return
	hud.sign_note.close()
	if _piece_pick >= 0:
		hud.set_piece_panel.choose(_piece_pick)
		hud.set_piece_panel.close()
		_piece_pick = -1


func _be_sociable() -> void:
	var body := bot.session.body(1)
	var level: Node = bot.shell.island
	if not is_instance_valid(body) or body.meters.dead or not bot.shell.crossings.is_empty() or level == null \
			or bot.agents.is_empty() or bot.call(&"_acting", bot.agents[0]) != true \
			or (bot.session.capture != null and bot.session.capture.playing):
		return
	if level != _island:
		_island = level
		_next_social_s = bot.game_s + MEET_S
		return
	if bot.game_s < _next_social_s:
		return
	var index: int = bot.shell.travel.history.current_index()
	var best: Callable = Callable()
	var best_key: String = ""
	var nearest: float = INF
	for option: Array in _options(index):
		var key: String = option[0]
		var spot: Vector2 = option[1]
		var weight: float = body.global_position.distance_to(spot) + 100000.0 * float(_done.get(key, 0))
		if int(_done.get(key, 0)) < int(option[3]) and weight < nearest:
			nearest = weight
			best = option[2]
			best_key = key
	if best_key.is_empty():
		_next_social_s = bot.game_s + 10.0
		return
	_done[best_key] = int(_done.get(best_key, 0)) + 1
	_next_social_s = bot.game_s + social_every_s
	_back_to = body.global_position
	best.call()


# What there is to do on island `index`: [key, where, what, how many times].
func _options(index: int) -> Array[Array]:
	var found: Array[Array] = []
	var keeper := NpcKeeper.of(bot.session)
	var body := bot.session.body(1)
	if keeper != null and not keeper.is_queued_for_deletion():
		for id: StringName in keeper.cells_placed():
			var standing := keeper.body_of(id)
			if standing != null:
				found.append(["npc %d %s" % [index, id], standing.global_position, _talk.bind(keeper, id), 2])
		if keeper.companions != null:
			for id: StringName in keeper.companions.members:
				var member: CompanionKeeper.Member = keeper.companions.members[id]
				if member.where == CompanionKeeper.Where.ISLAND and member.state.alive and is_instance_valid(member.body):
					found.append(["mate %d %s" % [index, id], member.body.global_position, _chat.bind(keeper, id), 2])
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var sign_there := node as IslandSign
		if sign_there != null and sign_there.enabled and not String(sign_there.name).begins_with("ReadingPaper"):
			found.append(["sign %d %s" % [index, sign_there.get_path()], sign_there.global_position, _read_sign.bind(sign_there), 1])
	for node: Node in bot.session.find_children("*", "", true, false) + bot.shell.island.find_children("*", "", true, false):
		var site := node as SetPieceSite
		if site != null and site.is_open():
			found.append(["piece %d %s" % [index, site.get_path()], site.global_position, _open_piece.bind(site), 1])
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and body.inventory.item_for(item.item_id) is TextData:
			found.append(["paper %s" % item.item_id, item.global_position, _read_paper.bind(item), 1])
	return found


func _stand_by(there: Node2D) -> PlayerBody:
	var body := bot.session.body(1)
	body.global_position = there.global_position + Vector2(8.0, 0.0)
	return body


# The bot draws its frames with the tree paused, and a paused HUD shuts what is open: these are told not to ask.
func _keep_open(keeper: NpcKeeper) -> void:
	keeper.panel.hud = null


func _talk(keeper: NpcKeeper, id: StringName) -> void:
	var standing := keeper.body_of(id)
	_keep_open(keeper)
	standing.interactable.use(_stand_by(standing))
	if standing.data.companion == null or keeper.companions == null or keeper.companions.members.size() >= MATES:
		return
	var line: StringName = keeper.choices.offer_of(1).get("line", &"")
	if not line.is_empty() and not keeper.panel.finished.is_connected(_come_along):
		keeper.panel.finished.connect(_come_along.bind(keeper, id, line), CONNECT_ONE_SHOT)


func _come_along(keeper: NpcKeeper, id: StringName, line: StringName) -> void:
	if keeper.choices.decide(1, id, line, &"come") and bot.companions.is_empty():
		# The bot looks after whoever travels with it once it knows there is somebody.
		bot.companions.append(String(id))


func _chat(keeper: NpcKeeper, id: StringName) -> void:
	var member: CompanionKeeper.Member = keeper.companions.members[id]
	_keep_open(keeper)
	keeper.companions.used(member.body, _stand_by(member.body))


func _read_sign(there: IslandSign) -> void:
	_stand_by(there)
	bot.shell.hud.sign_note.input_open = func() -> bool: return true
	bot.shell.hud.sign_note.open(there)
	_read_left_s = 1.0 + float(there.line(language).length()) / 15.0


func _read_paper(item: WorldItem) -> void:
	bot.shell.hud.sign_note.input_open = func() -> bool: return true
	bot.session.text_read.emit(_stand_by(item), item.item_id)
	_read_left_s = 14.0


func _open_piece(site: SetPieceSite) -> void:
	var panel: SetPiecePanel = bot.shell.hud.set_piece_panel
	_stand_by(site)
	if not panel.show_for(site):
		return
	_piece_pick = 0
	panel.hud = null
	var free: Array[int] = []
	for i: int in panel.choice_count():
		if not panel.is_dimmed(i):
			free.append(i)
	if not free.is_empty():
		_piece_pick = free[(run_seed + _run) % free.size()]
	_read_left_s = 12.0

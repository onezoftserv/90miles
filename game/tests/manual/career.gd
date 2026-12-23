extends Node
## A player's first runs in a row, played whole by the run bot on ONE profile, with what the game says
## between them: the summary (its words and, with a renderer, its pictures), the Recuerdos page and the
## profile. For judging whether a run that just ended gives a reason to start another.
##   godot --headless --path game res://tests/manual/career.tscn -- --name=nov --from=1 --runs=10 \
##       --policies=novice [--party=1] [--spend] [--locale=en]
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1280x720 res://tests/manual/career.tscn \
##       -- --out=/tmp/shots ... (saves run_<n>_*.png)
## --policies takes one policy a run, the last one repeating (novice,novice,attentive: a player who learns).
## --spend buys every boost the points pay and brings the newest keepsakes, as a player who reads the page.
## Prints "CAREER ..." lines.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var _args: Dictionary[String, String] = {"name": "one", "from": "1", "runs": "8", "policies": "novice", "party": "1"}
var _settings_path: String = ""
var _shots: int = 0


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		var parts: PackedStringArray = arg.trim_prefix("--").split("=")
		_args[parts[0]] = parts[1] if parts.size() > 1 else "1"
	_main.call_deferred()


func _main() -> void:
	_settings_path = "user://career_%s.cfg" % _args["name"]
	var profile_path: String = Perfil.path_beside(_settings_path)
	for file: String in [_settings_path, profile_path, profile_path + ".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	var settings := GameSettings.new(_settings_path)
	settings.player_name = "Yuni"
	settings.name_asked = true
	settings.fullscreen = false
	settings.language = _args.get("locale", settings.language)
	settings.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = _settings_path
	add_child(shell)
	await _frames(5)
	var policies: PackedStringArray = _args["policies"].split(",")
	for run: int in int(_args["runs"]):
		var bot := RunBot.new()
		bot.lent_shell = shell
		var policy: String = policies[mini(run, policies.size() - 1)]
		var report: Dictionary = await bot.play(self, int(_args["from"]) + run, RunBot.policy_of(policy), int(_args["party"]))
		print("CAREER run %d policy=%s won=%s cause=%s islands=%d game_s=%d" % [run + 1, policy, report["won"], report["cause"], report["islands"], roundi(report["game_s"])])
		shell.clock = func() -> float: return Time.get_ticks_usec() / 1000000.0
		get_tree().paused = false
		var summary := shell.screen as SummaryScreen
		if summary == null:
			print("CAREER run %d never ended" % (run + 1))
			shell.back_to_title()
			await _frames(5)
			continue
		summary.clock = shell.clock
		summary.shown_at_s = -10.0
		_say_deeds(run + 1, shell.session)
		await _read_summary(run + 1, summary)
		_say_profile(run + 1, Perfil.load_from(profile_path))
	AudioManager.stop_loops()
	shell.back_to_title()
	await _frames(3)
	get_tree().quit()


func _read_summary(run: int, summary: SummaryScreen) -> void:
	await _frames(60 if _args.has("out") else 2)
	if summary.ending != null:
		_say(run, "card", summary.ending)
		_shoot("run_%02d_card" % run)
		var guard: int = 0
		while summary.ending != null and guard < 200:
			summary.ending.advance(30.0)
			guard += 1
			await _frames(1)
		await _frames(20)
	summary.shown_at_s = -10.0
	_say(run, "summary", summary.panel)
	await _frames(5)
	_shoot("run_%02d_summary" % run)
	var at: int = -1
	var page: int = 1
	while _args.has("out") and summary.scroll.scroll_vertical != at and page < 6:
		at = summary.scroll.scroll_vertical
		summary.scroll.scroll_vertical += 180
		await _frames(3)
		if summary.scroll.scroll_vertical != at:
			page += 1
			_shoot("run_%02d_summary_%d" % [run, page])
	summary.open_recuerdos()
	await _frames(5)
	var page_screen: RecuerdosScreen = summary.recuerdos
	if page_screen == null:
		return
	if _args.has("spend"):
		_spend(run, page_screen)
		await _frames(3)
	_say(run, "recuerdos", page_screen)
	_shoot("run_%02d_recuerdos" % run)
	page_screen.turn_page(true)
	await _frames(3)
	_shoot("run_%02d_finales" % run)
	page_screen.back_requested.emit()
	await _frames(3)


# A player who reads the page: the cheapest boost first, and the two keepsakes opened last.
func _spend(run: int, page: RecuerdosScreen) -> void:
	for boost: StringName in Puntos.tuning().boosts:
		while page.buy_boost(boost):
			print("CAREER run %d buys %s" % [run, boost])
	var wanted: PackedStringArray = page.perfil.keepsakes.slice(-Recuerdos.MAX_CHOSEN)
	for id: StringName in page.perfil.chosen():
		if not wanted.has(String(id)):
			page.toggle(id)
	for id: String in wanted:
		if not page.perfil.chosen().has(StringName(id)):
			page.toggle(StringName(id))
			print("CAREER run %d brings %s" % [run, id])


# los-nombretes: how many of each deed the player did, for the marks in nombretes.tres.
func _say_deeds(run: int, session: CoopSession) -> void:
	var kept := Fechorias.of(session.body(CoopSession.HOST_ID) if session != null else null)
	if kept == null:
		return
	var said := PackedStringArray()
	for deed: String in Fechorias.Deed:
		if kept.count(Fechorias.Deed[deed]) > 0:
			said.append("%s=%d" % [deed, kept.count(Fechorias.Deed[deed])])
	print("CAREER run %d deeds %s" % [run, " ".join(said)])


func _say_profile(run: int, perfil: Perfil) -> void:
	print("CAREER run %d profile level=%d runs=%d landings=%d best=%d puntos=%d boosts=%s keepsakes=%s chosen=%s xp=%s recipes=%s plants=%d album=%d/%d killed=%d looks=%s endings=%s counts=%s" % [
		run, perfil.experiencia_level, perfil.runs, perfil.landings, perfil.best_island, perfil.puntos, perfil.boost_ranks, perfil.keepsakes,
		perfil.chosen_keepsakes, perfil.carried_xp, perfil.taught_recipes, perfil.plants.size(), perfil.album_seen.size(), AlbumKeeper.total_kinds(),
		perfil.album_killed.size(), perfil.looks, perfil.endings, perfil.counts])


# Every visible label's words under `root`, as the player reads them.
func _say(run: int, what: String, root: Node) -> void:
	for node: Node in root.find_children("*", "", true, false):
		var text: String = ""
		if node is Label and (node as Label).is_visible_in_tree():
			text = (node as Label).text
		elif node is Button and (node as Button).is_visible_in_tree():
			text = "[%s]" % (node as Button).text
		if not text.strip_edges().is_empty():
			print("CAREER run %d %s | %s" % [run, what, tr(text).replace("\n", " / ")])


func _shoot(file: String) -> void:
	if not _args.has("out"):
		return
	_shots += 1
	get_viewport().get_texture().get_image().save_png(_args["out"].path_join(file + ".png"))


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame

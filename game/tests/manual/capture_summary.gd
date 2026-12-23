extends Node
## Manual capture for the run's end (en-que-paro): the summary of five made-up runs over a still sea. Needs a
## real renderer (never headless, never in CI):
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 640x360 res://tests/manual/capture_summary.tscn -- --out=<dir>
## Saves first (a first run lost on the second island), record (a lone player who beat their best, with
## prizes), record_down (the same list scrolled to its end), four (a party of four, two of them dead),
## landed (a win) and near (six miles from land); then the landing card before the summary: scene_0 to
## scene_5 (each ending's scene on its picture) and readback_0 to readback_5 (the libreta read back).
## `--locale=en` for the English, `--large` for the large letters.

const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const SETTINGS_PATH: String = "user://capture_summary_settings.cfg"
const SEA: Color = Color(0.12156863, 0.39215687, 0.6117647)

var _out_dir: String = "user://"
var _screen: SummaryScreen = null
var _perfil: Perfil = null
var _settings: GameSettings = null


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--locale="):
			Habla.set_locale(arg.trim_prefix("--locale="))
		elif arg == "--large":
			Letra.size = Letra.Size.LARGE
	RenderingServer.set_default_clear_color(SEA)
	_settings = GameSettings.new(SETTINGS_PATH)
	_perfil = Perfil.load_from(Perfil.path_beside(SETTINGS_PATH))
	_perfil.keepsakes = PackedStringArray(["foto_familia", "medalla_caridad", "cuchillo_abuelo"])
	_perfil.chosen_keepsakes = PackedStringArray(["foto_familia", "medalla_caridad"])
	await _show("first", _first(), false)
	# algo-que-querer: two landings as Pescador, so the page names another oficio.
	_settings.background_id = "pescador"
	_perfil.runs = 11
	_perfil.landings = 2
	_perfil.counts[Perfil.LANDED_AS_COUNT % "pescador"] = 2
	await _show("record", _record(), true)
	_screen.scroll.scroll_vertical = 4000
	await _frames(4)
	_save("record_down")
	await _show("four", _four(), false)
	await _show("landed", _landed(), true)
	await _show("near", _near(), true)
	for seed_of: int in 3:
		await _show("owed_%d" % seed_of, _owed(seed_of), true)
	await _show("returned", _returned(), true)
	for id: int in EndingScene.IDS:
		await _show_card(id)
	get_tree().quit()


func _show(file: String, made: RunSummary, solo: bool) -> void:
	if _screen != null:
		_screen.queue_free()
		await _frames(2)
	_screen = SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child(_screen)
	_screen.perfil = _perfil
	if solo:
		_screen.settings = _settings
	_screen.show_summary(made, Habla.t("Otra vez"), 1)
	if _screen.ending != null:
		_screen._on_ending_finished()
	# The raft first: a record is cheered before the prizes come out.
	_screen.strip.step(30.0)
	_screen.step_prizes(30.0)
	await _frames(12)
	_save(file)


# The landing card of ending `id`, once its scene is written and then (once) with the libreta read back.
func _show_card(id: int) -> void:
	if _screen != null:
		_screen.queue_free()
		await _frames(2)
	var made: RunSummary = _landed()
	made.ending_id = id
	made.ending_pages = EndingScene.pages(id, GameState.content, Habla.locale)
	made.libreta.clear()
	made.landing.clear()
	_read_back(made)
	_screen = SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child(_screen)
	_screen.perfil = _perfil
	_screen.show_summary(made, Habla.t("Otra vez"), 1)
	var card: LibretaEnding = _screen.ending
	if card == null:
		return
	card.set_process(false)
	while card.shown_count() < card.scene_count:
		card.advance(0.5)
	await _frames(30)
	_save("scene_%d" % id)
	while card.shown_count() < made.ending_pages.size() + made.libreta.size() + made.landing.size():
		card.advance(0.5)
	card.advance(1.0)
	await _frames(12)
	_save("readback_%d" % id)


# Five stops, the landing and the promise's answer, as the libreta of a whole run reads them back.
func _read_back(made: RunSummary) -> void:
	var libreta: Libreta = Libreta.open(7, 0)
	var entries: Array[Dictionary] = []
	for index: int in range(2, 7):
		entries.append(libreta.write_arrival(index, index))
	for entry: Dictionary in entries:
		if not entry.is_empty():
			made.libreta.append({"header": Libreta.header(entry), "text": Libreta.text(entry)})
	var last: Dictionary = libreta.write_landing(7)
	made.landing.append({"header": Libreta.header(last), "text": Libreta.text(last)})
	made.landing.append({"header": "", "text": DeathLines.text(libreta.promise_kept(), Habla.locale)})


func _run(mile: int, best: int, islands: int, days: int, length_s: float) -> RunSummary:
	var made := RunSummary.new()
	made.mile = mile
	made.best_mile_before = best
	made.islands_reached = islands
	made.days = days
	made.length_s = length_s
	made.experiencia_before = 1
	made.experiencia_after = 2
	made.album_seen = 14
	made.album_new = 3
	made.album_total = 41
	made.closest = Habla.t(Recuerdos.CLOSEST) % [Habla.field(Recuerdos.data(&"casete_son"), "name"), Habla.field(Recuerdos.data(&"casete_son"), "unlock_hint")]
	for slot: int in 4:
		made.looks[slot + 1] = {"slot": slot, "pinta": ""}
	return made


func _dead(made: RunSummary, who: String, peer: int, cause: StringName) -> void:
	made._add_dead(who, peer, cause, 3, DeathLines.from_catalog(GameState.content), GameState.content, Habla.locale)


func _alive(made: RunSummary, who: String, peer: int, route: StringName) -> void:
	made.add_survivor(who, peer, route, 3, DeathLines.from_catalog(GameState.content, &"survivor_one_liners"), GameState.content, Habla.locale)


func _pages(made: RunSummary, count: int) -> void:
	for index: int in count:
		made.libreta.append({
			"header": Habla.t("Día %d · Milla %d") % [index + 1, Journey.mile_at(index + 1)],
			"text": "Aquí hay coco, sombra y un cangrejo que me mira como si yo le debiera dinero.",
		})


func _first() -> RunSummary:
	var made: RunSummary = _run(6, 0, 2, 1, 412.0)
	made.album_seen = 4
	made.album_new = 4
	made.points_earned = 1
	made.points_banked = 1
	made.experiencia_before = 0
	made.experiencia_after = 1
	_dead(made, "Yuni", 1, &"thirst")
	_pages(made, 2)
	return made


func _record() -> RunSummary:
	var made: RunSummary = _run(52, 35, 5, 4, 2471.0)
	made.texts_found = 6
	made.points_earned = 3
	made.points_banked = 5
	made.carried = "Pesca 1, Construcción 2"
	made.closest = Habla.t(Recuerdos.UNREAD_ENDING) % Finales.hint(&"ending_se_quedaron")
	_dead(made, "Yuni", 1, &"reef_shark")
	made.prizes.append(RunPrize.keepsake(Recuerdos.data(&"cuchillo_abuelo"), false))
	made.prizes.append(RunPrize.plants(PackedStringArray(["noni", "aloe"])))
	made.prizes.append(RunPrize.sights([LoVisto.isles()[4]] as Array[Sight], Vector2i(4, 18)))
	made.prizes.append(RunPrize.people([&"ramon", &"caridad"] as Array[StringName], Vector2i(7, 25)))
	_pages(made, 5)
	return made


func _four() -> RunSummary:
	var made: RunSummary = _run(35, 52, 4, 3, 1980.0)
	made.companions_saved = 1
	made.companions_lost = 1
	made.texts_found = 2
	_dead(made, "Yuni", 1, &"thirst")
	_dead(made, "Dayana", 2, &"reef_shark")
	_dead(made, "Papo", 3, &"thirst")
	_dead(made, "El Chino", 0, DeathCause.REMOVED)
	return made


func _landed() -> RunSummary:
	var made: RunSummary = _run(90, 70, 6, 7, 4283.0)
	made.landed = true
	made.ending = true
	made.ending_name = "Solo"
	made.ending_new = true
	made.endings_seen = 1
	made.endings_total = 6
	made.companions_saved = 1
	made.points_earned = 6
	made.points_banked = 11
	made.experiencia_before = 3
	made.experiencia_after = 1
	_alive(made, "Yuni", 1, &"raft")
	made.prizes.append(RunPrize.ending(&"ending_solo", "Solo", 1, 6))
	_pages(made, 6)
	return made


func _near() -> RunSummary:
	var made: RunSummary = _run(84, 70, 6, 6, 3911.0)
	# cada-cosa-su-nombre: every boost bought and no room in the bank.
	made.points_earned = 4
	made.points_banked = 12
	made.points_full = true
	made.points_open_raft = true
	made.points_raft_name = LaBalsa.wares().names[1].name_es
	_dead(made, "Yuni", 1, &"cold")
	return made


# lo-prometido-es-deuda: a loss as the shell tells it: what is still owed first, then the pages of the trip, one
# of them of an arrest.
func _owed(seed_of: int) -> RunSummary:
	var made: RunSummary = _run(24, 52, 3, 2, 1312.0)
	_dead(made, "Yuni", 1, &"drowning")
	var libreta: Libreta = Libreta.open(seed_of, 0)
	made.libreta.append(libreta.promise_owed())
	for index: int in [2, 3]:
		var entry: Dictionary = libreta.write_arrival(index, index)
		if not entry.is_empty():
			made.libreta.append({"header": Libreta.header(entry), "text": Libreta.text(entry)})
	made.libreta.append({"header": Habla.t("Día %d · Milla %d") % [3, 35], "text": DeathLines.text(libreta.lines.pool(Libreta.CAPTURED)[seed_of], Habla.locale)})
	return made


# lo-prometido-es-deuda: taken home from the last crossing, the second time in a row.
func _returned() -> RunSummary:
	var made: RunSummary = _run(84, 84, 6, 6, 3911.0)
	made.ending_name = Habla.t("Devuelto")
	_alive(made, "Yuni", 1, &"")
	made.speak_anew(1, [], DeathLines.RETURNED, GameState.content, Habla.locale, true)
	return made


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _save(file: String) -> void:
	get_viewport().get_texture().get_image().save_png(_out_dir.path_join(file + ".png"))

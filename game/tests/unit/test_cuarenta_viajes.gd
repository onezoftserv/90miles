extends GutTest
## cuarenta-viajes: what three careers of forty runs wore out. Advice read before is owned up to, the medal's rescue
## is told, a landing that lowers the sea's help has its own words, the landing's lines do not come round together,
## the night and the raft wait their turn, and what the page sends a player after is one thing and any way off. With
## exactly one player, offline, unless a test says otherwise.

const LINES_PATH: String = "res://resources/dialogue/libreta_lines.tres"
const LEAD_NEW: String = "Otra vez la misma piedra. A ver si con esto: "
const LEAD_TOLD: String = "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var perfil_path: String = UserTmp.path("test_cuarenta_viajes.cfg")
var settings_path: String = UserTmp.path("test_cuarenta_viajes_settings.cfg")


func before_each() -> void:
	_forget()
	Habla.set_locale("es")
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Habla.set_locale("es")
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [perfil_path, settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _dead(cause: StringName) -> Dictionary:
	return {"name": "Yuni", "dead": true, "cause": cause, "cause_label": DeathCause.label(cause, GameState.content), "line": "", "line_id": &"", "peer": 1, "tip": "Lo que dice la ficha."}


# The row of a player who died of `cause` again, having read `read`.
func _again(cause: StringName, read: PackedStringArray, own: bool = true) -> SummaryRow:
	var made := RunSummary.new()
	made.entries = [_dead(cause)] as Array[Dictionary]
	made.speak_anew(1, read, made.entries[0]["cause_label"], GameState.content)
	return _row(made.entries[0], own)


func _row(entry: Dictionary, own: bool = true) -> SummaryRow:
	var row := SummaryRow.new()
	add_child_autofree(row)
	row.show_entry(entry, {}, own)
	return row


# --- advice --------------------------------------------------------------------------------------------

func test_advice_read_before_is_owned_up_to() -> void:
	var read := PackedStringArray()
	for tip: DialogueLineData in DeathLines.tips_of(&"thirst", GameState.content):
		assert_string_starts_with(_again(&"thirst", read).tip.text, LEAD_NEW)
		read.append(String(tip.id))
	assert_string_starts_with(_again(&"thirst", read).tip.text, LEAD_TOLD)
	Habla.set_locale("en")
	assert_string_starts_with(_again(&"thirst", read).tip.text, "Tripped on the same stone again. I've told you before and I'm telling you again: ")


func test_a_creature_with_one_thing_to_say_says_it_twice_and_knows_it() -> void:
	assert_eq(DeathLines.tips_of(&"raya", GameState.content).size(), 0)
	assert_eq(_again(&"raya", PackedStringArray(["hint_raya"])).tip.text, LEAD_TOLD + "Lo que dice la ficha.")
	assert_string_starts_with(_again(&"raya", PackedStringArray()).tip.text, LEAD_NEW, "the summary of the run before never showed")


func test_what_happened_to_a_friend_is_said_as_before() -> void:
	assert_string_starts_with(_again(&"raya", PackedStringArray(), false).tip.text, "Pa' que no te pase a ti: ")


# --- the medal -----------------------------------------------------------------------------------------

# One run through the whole shell, with the medal in the bag or not, ended by thirst: its summary's own row.
func _run(medal: bool) -> SummaryRow:
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.meters.solo = true
	if medal:
		Recuerdos.equip(body, [&"medalla_caridad"] as Array[StringName])
	for again: int in 3:
		if not body.meters.dead:
			body.meters.harm(body.meters.health + 1.0, &"thirst")
			body.meters.tick(120.0, MeterContext.new())
	await wait_process_frames(2)
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	var rows: Array[Node] = shell.screen.find_children("*", "SummaryRow", true, false)
	return rows[0] as SummaryRow if not rows.is_empty() else null


func test_the_medal_says_it_already_got_you_up() -> void:
	var row: SummaryRow = await _run(true)
	assert_not_null(row)
	assert_true(row.raised.visible)
	assert_eq(row.raised.text, "La Caridad ya te había levantado una vez en este viaje. Los milagros también van por la libreta: uno por cabeza.")


func test_with_no_medal_nobody_says_it() -> void:
	var row: SummaryRow = await _run(false)
	assert_not_null(row)
	assert_false(row.raised.visible)


func test_a_friends_medal_is_their_own_business() -> void:
	var entry: Dictionary = _dead(&"thirst")
	entry["raised"] = true
	assert_true(_row(entry).raised.visible)
	assert_false(_row(entry, false).raised.visible)


# --- landing -------------------------------------------------------------------------------------------

func _landing(nth: int, before: int, after: int) -> String:
	var made := RunSummary.new()
	made.nth_landing = nth
	made.has_landed = true
	made.experiencia_before = before
	made.experiencia_after = after
	return SummaryScreen.experiencia_text(made)


func test_each_landing_that_lowers_the_help_has_its_words() -> void:
	var tuning := Experiencia.tuning()
	assert_eq(tuning.win_lines_es.size(), tuning.win_lines_en.size())
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		var said: Array[String] = []
		for nth: int in range(1, tuning.win_lines_es.size() + 1):
			var line: String = _landing(nth, 1, 0)
			assert_string_contains(line, "Llegaste, y el mar" if language == "es" else "You made it, and the sea")
			assert_does_not_have(said, line, "landing %d" % nth)
			said.append(line)
			# The next run may be on somebody else's boat, with their help.
			assert_false("próxima" in line or "next time" in line, line)
		assert_eq(_landing(tuning.win_lines_es.size() + 1, 1, 0), said[0])


# A player who lands four times of five goes from 1 to 0 over and over: by the level, every one said the same.
func test_a_loss_and_a_landing_again_and_again_say_something_else() -> void:
	var perfil := Perfil.load_from(perfil_path)
	var said: Array[String] = []
	for round: int in 5:
		perfil.keep_run(false, 3)
		perfil.log_run(3, 2, false, "sed")
		var before: int = perfil.experiencia_level
		var after: int = perfil.keep_run(true, 6)
		perfil.log_run(6, 4, true, "")
		var line: String = _landing(perfil.landings_seen(), before, after)
		assert_does_not_have(said, line)
		said.append(line)


func test_without_you_the_landing_is_your_peoples() -> void:
	var made := RunSummary.new()
	made.experiencia_before = 4
	made.experiencia_after = 2
	assert_string_contains(SummaryScreen.experiencia_text(made, true), "Tu gente llegó")


func _divisor(a: int, b: int) -> int:
	return a if b == 0 else _divisor(b, a % b)


# The raft's joke, the line on land and the line of landing again came round together every eight landings.
func test_the_lines_of_a_landing_do_not_come_round_together() -> void:
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	var sizes: Array[int] = [
		DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID).count(&"raft"),
		lines.count(Libreta.LANDING), lines.count(Libreta.LANDED_OFTEN)]
	for one: int in sizes.size():
		for other: int in one:
			assert_eq(_divisor(sizes[one], sizes[other]), 1, "%s" % [sizes])


func test_landing_often_does_not_always_open_the_same() -> void:
	var lines := DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	var opens: Array[String] = []
	for line: DialogueLineData in lines.pool(Libreta.LANDED_OFTEN):
		var open: String = " ".join(line.text_es.split(" ").slice(0, 3))
		assert_does_not_have(opens, open)
		opens.append(open)


# --- the libreta's arrivals ----------------------------------------------------------------------------

func _ids(lines: DeathLines, state: StringName) -> PackedStringArray:
	var found := PackedStringArray()
	for line: DialogueLineData in lines.pool(state):
		found.append(String(line.id))
	return found


func _arrive(lines: DeathLines, read: PackedStringArray, facts: Dictionary) -> String:
	var book := Libreta.open(7, 0, lines)
	book.read_before = read
	return String(book.write_arrival(2, 1, facts)["id"])


func test_the_night_and_the_raft_wait_for_what_was_never_read() -> void:
	var lines := DeathLines.from_dialogue(load(LINES_PATH) as DialogueData)
	var night: PackedStringArray = _ids(lines, Libreta.NIGHT)
	var worn: PackedStringArray = _ids(lines, Libreta.WORN)
	var stop: PackedStringArray = _ids(lines, &"stop_2")
	assert_string_starts_with(_arrive(lines, night.slice(1), {"night": true}), "libreta_night_", "one of them unread")
	assert_string_starts_with(_arrive(lines, night, {"night": true}), "libreta_stop_2_")
	assert_string_starts_with(_arrive(lines, worn, {"worn": true}), "libreta_stop_2_")
	assert_string_starts_with(_arrive(lines, worn, {"worn": true, "night": true}), "libreta_night_", "the raft's said, the night's not")
	assert_eq(_arrive(lines, night + stop, {"night": true}), night[0], "all read: the one read longest ago")
	assert_eq(_arrive(lines, stop + night, {"night": true}), stop[0])


# --- what the page sends a player after ------------------------------------------------------------------

# A player who has been everywhere, by raft, and landed once.
func _landed() -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 9
	perfil.landings = 1
	perfil.best_island = 6
	perfil.add_count(Perfil.ROUTE_COUNT % "raft")
	for isle: Sight in LoVisto.isles():
		perfil.add_count(isle.keys[0])
	return perfil


func test_the_oficio_named_is_the_one_the_goal_asks_for() -> void:
	var perfil := _landed()
	perfil.add_count(Perfil.LANDED_AS_COUNT % "pescador")
	perfil.endings = PackedStringArray(Finales.ids().map(func(id: StringName) -> String: return String(id)))
	for keepsake: KeepsakeData in Recuerdos.all():
		if keepsake.id != &"casete_son":
			perfil.keepsakes.append(String(keepsake.id))
	for way: Sight in LoVisto.ways():
		if not LoVisto.seen(way, perfil):
			perfil.add_count(way.keys[0])
	assert_eq(Recuerdos.closest(perfil).id, &"casete_son")
	for run: int in 12:
		perfil.runs = 9 + run
		assert_eq(Recuerdos.other_oficio(perfil, &"pescador").id, &"musico", "run %d" % perfil.runs)
	perfil.keepsakes.append("casete_son")
	var named: Dictionary[StringName, bool] = {}
	for run: int in 12:
		perfil.runs = 9 + run
		named[Recuerdos.other_oficio(perfil, &"pescador").id] = true
	assert_gt(named.size(), 2, "with nothing asked for, another one each run")


func test_every_way_off_is_named_some_day_where_it_is() -> void:
	var perfil := _landed()
	perfil.keepsakes = PackedStringArray(Recuerdos.all().map(func(keepsake: KeepsakeData) -> String: return String(keepsake.id)))
	perfil.endings = PackedStringArray(Finales.ids().map(func(id: StringName) -> String: return String(id)))
	var hints: Dictionary[String, Sight] = {}
	for way: Sight in LoVisto.ways():
		# The guard's own boat waits on no cay.
		if not way.hint.is_empty() and not way.from.is_empty():
			hints[way.hint] = way
	assert_gt(hints.size(), 10)
	var named: Dictionary[String, int] = {}
	for run: int in 400:
		perfil.runs = 10 + run
		perfil.run_key = perfil.runs
		Recuerdos.turn_goal(perfil)
		var said: String = Recuerdos.closest(perfil).full
		for hint: String in hints:
			if not said.ends_with(hint):
				continue
			named[hint] = named.get(hint, 0) + 1
			var sure: bool = not "hay veces que aparece" in said
			var at: Array[Sight] = hints[hint].always_from if sure else hints[hint].from
			assert_true(at.any(func(isle: Sight) -> bool: return "en %s hay" % LoVisto.mid_sentence(isle.name) in said), said)
	assert_eq(named.size(), hints.size(), "never named: %s" % [hints.keys().filter(func(hint: String) -> bool: return not named.has(hint))])


# With few left the goals come round every run, and what they name must not stand still.
func test_two_runs_in_a_row_never_name_the_same_way_off() -> void:
	for left: int in [2, 3, 5]:
		var perfil := _landed()
		perfil.keepsakes = PackedStringArray(Recuerdos.all().map(func(keepsake: KeepsakeData) -> String: return String(keepsake.id)))
		perfil.endings = PackedStringArray(Finales.ids().map(func(id: StringName) -> String: return String(id)))
		var unused: int = 0
		for way: Sight in LoVisto.ways():
			if not way.always_from.is_empty() and not way.hint.is_empty() and unused < left:
				unused += 1
			elif not LoVisto.seen(way, perfil):
				perfil.add_count(way.keys[0])
		var before: String = ""
		var named: Dictionary[String, bool] = {}
		for run: int in 20:
			perfil.runs = 10 + run
			perfil.run_key = perfil.runs
			Recuerdos.turn_goal(perfil)
			var said: String = Recuerdos.closest(perfil).full
			var hint: String = said.substr(said.find(". ") + 2)
			assert_ne(hint, before, "%d left, run %d" % [left, perfil.runs])
			Recuerdos.turn_goal(perfil)
			assert_eq(Recuerdos.closest(perfil).full, said, "the same run closed twice")
			before = hint
			named[hint] = true
		assert_eq(named.size(), left)


# The libreta reads it all through the next run: leaving a cay some other way must not change what it asks for.
func test_another_way_off_used_leaves_the_one_that_was_named() -> void:
	var perfil := _landed()
	perfil.keepsakes = PackedStringArray(Recuerdos.all().map(func(keepsake: KeepsakeData) -> String: return String(keepsake.id)))
	perfil.endings = PackedStringArray(Finales.ids().map(func(id: StringName) -> String: return String(id)))
	for run: int in 20:
		perfil.runs = 10 + run
		perfil.run_key = perfil.runs
		Recuerdos.turn_goal(perfil)
		var named: String = Recuerdos.closest(perfil).full
		var read: PackedStringArray = Recuerdos.goal_lines(perfil)
		for way: Sight in LoVisto.ways():
			if not way.hint.is_empty() and not named.ends_with(way.hint):
				assert_eq(Recuerdos.goal_lines(perfil, {way.keys[0]: 1}), read, "%d, %s" % [perfil.runs, way.name])


func test_what_is_won_has_its_word() -> void:
	var perfil := _landed()
	perfil.endings = PackedStringArray(Finales.ids().map(func(id: StringName) -> String: return String(id)))
	for way: Sight in LoVisto.ways():
		perfil.add_count(way.keys[0])
	assert_string_starts_with(Recuerdos.closest_text(perfil), "Pa' la próxima, un recuerdo: ")
	Habla.set_locale("en")
	assert_string_starts_with(Recuerdos.closest_text(perfil), "For next time, a keepsake: ")


# --- the logbook -----------------------------------------------------------------------------------------

func test_two_landings_are_two_rows() -> void:
	var perfil := Perfil.load_from(perfil_path)
	for seconds: int in [900, 2731, 1696, 0]:
		perfil.runs += 1
		var landed: bool = perfil.runs > 1
		perfil.log_run(6, 4, landed, "" if landed else "sed", {"seconds": seconds})
		if landed:
			perfil.keep_ending("ending_solo")
	perfil.runs += 1
	perfil.log_run(6, 5, true, "sed", {"seconds": 1700})
	var rows: PackedStringArray = RecuerdosScreen.log_text(perfil).split("\n").slice(1)
	assert_eq(rows[0], "5 · Tu gente llegó, día 5", "a landing they did not see")
	assert_eq(rows[1], "4 · Solo, día 4", "from before the times were kept")
	assert_eq(rows[2], "3 · Solo, día 4 · 28:16")
	assert_eq(rows[3], "2 · Solo, día 4 · 45:31")
	assert_eq(rows[4].count(":"), 0, "a run lost has none")


# The longest title there is, from the hundredth run on: the time would push it to a second row, and runs out. A
# short one keeps it.
func test_a_run_more_is_worth_more_than_its_time() -> void:
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		var perfil := Perfil.load_from(perfil_path)
		perfil.runs = 100
		for n: int in 8:
			perfil.runs += 1
			perfil.log_run(6, 5, true, "", {"seconds": 2888})
			perfil.keep_ending("ending_los_que_llegamos" if n < 7 else "ending_solo")
		var page := (load("res://scenes/shell/recuerdos_screen.tscn") as PackedScene).instantiate() as RecuerdosScreen
		add_child(page)
		page.show_profile(perfil)
		assert_eq(page.log_label.text.count("\n"), RecuerdosScreen.LOG_SHOWN, language)
		assert_eq(page.log_label.text.count("48:08"), 1, language)
		assert_string_ends_with(page.log_label.text.split("\n")[1], "48:08", language)
		assert_string_contains(page.endings_log.text, "48:08", "where there is room")
		page.free()
		_forget()

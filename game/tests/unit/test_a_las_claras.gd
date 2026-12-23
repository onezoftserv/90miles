extends GutTest
## a-las-claras: what is read between two runs is true and says what it is about: the sea's help that did not move,
## the goal with its mile, its prize or its hint, the answer to a promise under its name, and no joke three runs in a
## row. With exactly 1 player, offline.

const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const TITLE_SCENE: PackedScene = preload("res://scenes/shell/title_screen.tscn")

var perfil_path: String = UserTmp.path("test_a_las_claras.cfg")


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	_forget()


func _forget() -> void:
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


# A player who has been everywhere and landed once.
func _landed() -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 9
	perfil.landings = 1
	perfil.best_island = 6
	return perfil


func _page() -> SummaryScreen:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	return screen


# --- the sea's help ------------------------------------------------------------------------------------

func test_solo_a_help_that_did_not_move_is_not_called_new() -> void:
	var made := RunSummary.new()
	made.experiencia_before = 0
	made.experiencia_after = 1
	assert_string_contains(SummaryScreen.experiencia_text(made), "La próxima viene más suave: ")
	for level: int in [1, Experiencia.tuning().max_level]:
		made.experiencia_before = level
		made.experiencia_after = level
		var said: String = SummaryScreen.experiencia_text(made)
		assert_string_contains(said, "La próxima viene igual de suave: ")
		assert_false("más suave" in said, "a run given up, a landing that stayed, the last level")
	Habla.set_locale("en")
	assert_string_contains(SummaryScreen.experiencia_text(made), "just as easy on you")


# --- the goal ------------------------------------------------------------------------------------------

func test_solo_a_goal_that_names_a_cay_says_its_mile() -> void:
	var stops: Dictionary[StringName, PackedInt32Array] = {}
	for isle: Sight in LoVisto.isles():
		stops[isle.isle] = isle.stops
	var asks: Dictionary[StringName, Array] = {
		&"storm_family": [Recuerdos.data(&"pedazo_mapa").unlock_hint_es, Recuerdos.data(&"pedazo_mapa").unlock_hint_en, Finales.hint(&"ending_se_quedaron")],
		&"rock_colony": [Recuerdos.data(&"pelota_firmada").unlock_hint_es, Recuerdos.data(&"pelota_firmada").unlock_hint_en],
	}
	for isle: StringName in asks:
		assert_true(stops.has(isle), "%s: %s" % [isle, stops.keys()])
		for words: String in asks[isle]:
			for stop: int in stops[isle]:
				assert_string_contains(words, str(Journey.mile_at(stop)))


func test_solo_a_way_off_not_tried_is_named_by_its_hint() -> void:
	var perfil := _landed()
	perfil.keepsakes = PackedStringArray(Recuerdos.all().map(func(keepsake: KeepsakeData) -> String: return String(keepsake.id)))
	perfil.endings = PackedStringArray(Finales.ids().map(func(id: StringName) -> String: return String(id)))
	perfil.add_count(LoVisto.isles()[0].keys[0])
	var hints: Array = LoVisto.ways().filter(func(way: Sight) -> bool: return way.from.any(func(isle: Sight) -> bool:
		return isle.name == LoVisto.isles()[0].name)).map(func(way: Sight) -> String: return way.hint)
	var next: Recuerdos.Goal = Recuerdos.closest(perfil)
	assert_string_contains(next.line, "y no la has probao")
	assert_true(hints.any(func(hint: String) -> bool: return not hint.is_empty() and next.full.ends_with(". " + hint)), next.full)
	assert_false("y no la has probao" in next.full, "one or the other")


func test_solo_a_keepsake_says_what_it_is_good_for() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		for keepsake: KeepsakeData in Recuerdos.all():
			var next: Recuerdos.Goal = Recuerdos._keepsake_goal(keepsake, _landed(), null, {}, false)
			assert_eq(next.full, next.line + " " + Habla.field(keepsake, "effect"))
			var screen := _page()
			screen._show_goal(next.line, next.full)
			assert_eq(screen.goal.text, next.full, "there is room for it")
			screen.free()


## Whatever does not fit in two rows is said the short way, over the summary's buttons and on the title.
func test_solo_the_longer_words_are_shown_only_where_they_fit() -> void:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	add_child_autofree(title)
	var screen := _page()
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var whole: int = 0
		var all: int = 0
		for way: Sight in LoVisto.ways():
			for isle: Sight in way.from:
				if way.hint.is_empty():
					continue
				var brief: String = Habla.t(Recuerdos.UNSURE_WAY) % LoVisto.mid_sentence(isle.name)
				var full: String = Habla.t(Recuerdos.UNSURE_WAY_HINT) % [LoVisto.mid_sentence(isle.name), way.hint]
				title.say_goal(brief, full)
				screen._show_goal(brief, full)
				await wait_process_frames(1)
				for label: Label in [title.goal, screen.goal]:
					all += 1
					whole += int(label.text == full)
					assert_true(label.text in [brief, full])
					assert_lte(label.get_line_count(), 2, label.text)
		gut.p("%s: %d of %d whole" % [locale, whole, all])
		assert_gt(whole, all * 3 / 4, "nearly always there is room")
	var long: String = "Una palabra tras otra. ".repeat(20).strip_edges()
	title.say_goal("Corto.", long)
	screen._show_goal("Corto.", long)
	assert_eq([title.goal.text, screen.goal.text], ["Corto.", "Corto."])
	screen._show_goal("", "")
	assert_false(screen.goal_plate.visible)


## A friend's run is counted when its host goes, and again at its end: what it named and has won since is not the
## reason to name the next thing twice.
func test_solo_what_is_named_twice_running_is_never_the_same() -> void:
	var perfil := _landed()
	perfil.run_key = 10
	Recuerdos.turn_goal(perfil)
	var named: Recuerdos.Goal = Recuerdos.closest(perfil)
	Recuerdos.turn_goal(perfil)
	assert_eq(Recuerdos.closest(perfil).id, named.id, "the same run turns it once")
	if String(named.id).begins_with("ending_"):
		perfil.endings.append(String(named.id))
	else:
		perfil.keepsakes.append(String(named.id))
	Recuerdos.turn_goal(perfil)
	var after: Recuerdos.Goal = Recuerdos.closest(perfil)
	assert_ne(after.id, named.id)
	perfil.run_key = 11
	Recuerdos.turn_goal(perfil)
	assert_ne(Recuerdos.closest(perfil).id, after.id, "the next run names another")


# --- the words ----------------------------------------------------------------------------------------

## A third of the cays takes several runs to see.
func test_solo_the_count_of_cays_does_not_repeat_its_joke() -> void:
	var one: Array[Sight] = [LoVisto.isles()[0]]
	var last := PackedStringArray()
	for seen: int in range(6, 18):
		var use: String = RunPrize.sights(one, Vector2i(seen, 18)).use
		var words: String = use.get_slice(". ", 1)
		assert_false(last.has(words), "%d: %s" % [seen, use])
		last.append(words)
		if last.size() > 2:
			last.remove_at(0)
	assert_eq(RunPrize.sights(one, Vector2i(18, 18)).use, RunPrize.SIGHTS_ALL)


func test_solo_in_english_the_name_for_the_raft_says_what_it_means() -> void:
	var perfil := _landed()
	for boost: StringName in Puntos.tuning().boosts:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	perfil.puntos = 12
	var made := RunSummary.new()
	made.points_earned = 2
	made.count_points(perfil)
	assert_eq(made.points_raft_name, RaftShop.name_in_reach(perfil))
	assert_false(made.points_raft_gloss.is_empty())
	assert_string_ends_with(SummaryScreen.points_line(made), "a la balsa «%s», en Recuerdos." % made.points_raft_name)
	Habla.set_locale("en")
	assert_string_ends_with(SummaryScreen.points_line(made), "\"%s\" (%s), in Recuerdos." % [made.points_raft_name, made.points_raft_gloss])


## Whoever the answer is about is named: the promise was read hours ago.
func test_solo_the_answer_to_a_promise_stands_under_its_name() -> void:
	var rig := PeopleRig.new(self, "test_a_las_claras")
	rig.before()
	ShortJourney.use()
	var shell: GameShell = rig.shell(7)
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	var answer: String = DeathLines.text(LibretaKeeper.of(shell.session).book().promise_kept(), "es")
	shell.travel.landed = true
	shell.travel.end_off_the_chain()
	assert_true(await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, 5.0))
	var pages: Array[Dictionary] = (shell.screen as SummaryScreen).summary.landing
	assert_true(pages.any(func(page: Dictionary) -> bool: return page["header"] == Libreta.KEPT_ES and page["text"] == answer), str(pages))
	ShortJourney.restore()
	rig.after()


## A run given up is over: what it left promised is read as after a death. One that may go on has none.
func test_solo_a_run_given_up_owes_its_promise() -> void:
	var rig := PeopleRig.new(self, "test_a_las_claras")
	rig.before()
	var shell: GameShell = rig.shell(7)
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	var owed: Dictionary = LibretaKeeper.of(shell.session).book().promise_owed()
	shell._abandon()
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	assert_eq((shell.screen as SummaryScreen).summary.libreta[0], owed)
	assert_eq(owed["header"], "Pendiente")
	rig.after()

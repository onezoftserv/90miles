extends GutTest
## lo-que-te-falta: how much is left to see is said where it helps: the three totals under "Lo visto", what to look for
## beside every way off, how many people there are to know, and at a fork which cay still has another face. With
## exactly 1 player, offline.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FAITHFUL: StringName = &"lighthouse_caridad"
const ROCKS: StringName = &"rock_colony"
const COAST: StringName = &"coast_cay"
const SECRET: StringName = &"cayo_sin_norte"
## A page of the notice row: long enough for one, too short for two.
const PAGE_STEP_S: float = NoticePages.PAGE_S + 0.1
## The words that say what a way off is, wherever its name has them.
const GIVEAWAYS: PackedStringArray = ["vieja", "familia", "family", "almendr", "esquife", "skiff", "tabla", "surfboard", "delfin", "dolphin", "lancha", "launch",
	"chalupa", "remos", "rowboat", "esperanza", "vela", "golfo", "gulf", "prism", "binoc", "pesca"]

var settings_path: String = UserTmp.path("test_lo_que_te_falta.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)


func before_each() -> void:
	_forget()
	WeatherManager.stop()


func after_each() -> void:
	Habla.set_locale("es")
	Journey.use(null)
	NetManager.leave()
	WeatherManager.stop()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, perfil_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _perfil(keys: Array[String] = []) -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	perfil.runs = 4
	for key: String in keys:
		perfil.add_count(key)
	perfil.save()
	return perfil


func _met(id: String) -> String:
	return Conocidos.COUNT_KEY % id


# --- the totals ---------------------------------------------------------------------------------------------

func test_the_people_counted_are_the_ones_a_run_may_meet() -> void:
	var perfil := _perfil()
	var keys: Array = LoVisto.people(perfil).map(func(sight: Sight) -> String: return sight.keys[0])
	for id: String in ["marisol", "ramon", "senora_del_cayo", "caridad"]:
		assert_has(keys, _met(id))
	for id: String in ["rodriguez", "el_ahogado", "lancheros"]:
		assert_does_not_have(keys, _met(id), "nobody is sent to be caught, nor after who remembers nothing")
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if not npc.spawn_rules.is_empty() and npc.spawn_rules.all(func(rule: NpcSpawnRuleData) -> bool: return rule.layout_ids.size() == 1 and rule.layout_ids[0] == SECRET):
			assert_does_not_have(keys, _met(String(id)), "the secret cay is in no total")
	perfil.add_count(_met("rodriguez"))
	assert_eq(LoVisto.count(LoVisto.people(perfil), perfil), Vector2i(1, keys.size() + 1), "once met, he counts like anybody")


func test_the_page_says_the_three_totals_whole() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var page := PAGE_SCENE.instantiate() as RecuerdosScreen
		add_child_autofree(page)
		page.show_profile(_perfil([Perfil.ISLE_COUNT % "sandbar", Perfil.ROUTE_COUNT % "raft", _met("ramon")]))
		page.show_side(RecuerdosScreen.PageSide.SEEN)
		await wait_process_frames(3)
		for total: int in [LoVisto.isles().size(), LoVisto.ways().size(), LoVisto.people(null).size()]:
			assert_string_contains(page.note.text, str(total))
		assert_eq(page.note.get_line_count(), 1, "on one line: %s" % page.note.text)
		_forget()


func test_solo_the_first_time_with_somebody_says_how_many_there_are() -> void:
	_perfil([_met("ramon")])
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	RecuerdosKeeper.of(shell.session).met(&"marisol")
	var made := RunSummary.new()
	LibretaKeeper.of(shell.session).close_run(made)
	var told: Array = made.prizes.filter(func(prize: RunPrize) -> bool: return prize.kind == RunPrize.Kind.PEOPLE)
	assert_eq(told.size(), 1)
	assert_eq((told[0] as RunPrize).use, RunPrize.PEOPLE_KEPT % [2, LoVisto.people(null).size()])
	assert_false((told[0] as RunPrize).completes, "there is more to meet")


func test_solo_the_last_of_everybody_is_the_big_prize() -> void:
	var one: Array[StringName] = [&"marisol"]
	assert_false(RunPrize.people(one, Vector2i(24, 25)).completes)
	var last: RunPrize = RunPrize.people(one, Vector2i(25, 25))
	assert_true(last.completes, "as the last cay and the last way off")
	assert_eq(last.use, RunPrize.PEOPLE_ALL)


func test_the_count_has_other_words_every_third_of_the_way() -> void:
	var lines: Array[String] = [RunPrize.SIGHTS_KEPT, RunPrize.SIGHTS_MANY, RunPrize.SIGHTS_MOST, RunPrize.SIGHTS_ALL]
	for seen: int in 19:
		var expected: String = lines[0] if seen < 6 else (lines[1] if seen < 12 else lines[2])
		assert_eq(RunPrize.how_many(Vector2i(seen, 18), lines), expected % [seen, 18] if seen < 18 else lines[3])


# --- the ways off --------------------------------------------------------------------------------------------

func test_every_way_off_but_the_raft_says_what_to_look_for() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var hints: Array[String] = []
		for way: Sight in LoVisto.ways():
			if way.known_from_start and way.keys.size() == 1:
				continue
			assert_false(way.hint.is_empty(), "%s (%s)" % [way.name, locale])
			assert_false(way.name.to_lower() in way.hint.to_lower(), "it never gives the name away")
			for word: String in GIVEAWAYS:
				assert_false(word in way.name.to_lower() and word in way.hint.to_lower(), "nor the word that says it: %s" % way.name)
			assert_false(hints.has(way.hint), "each its own")
			assert_lte(way.hint.length(), 110)
			hints.append(way.hint)
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		for other: StringName in GameState.content.list_ids(&"routes"):
			var twin := GameState.content.get_entry(&"routes", other) as RouteData
			if twin.name_es == route.name_es:
				assert_eq(twin.untried_hint_es, route.untried_hint_es, "%s and %s are one way off" % [id, other])


func test_solo_the_cay_comes_first_and_then_the_hint() -> void:
	var perfil := _perfil([Perfil.ISLE_COUNT % "reef_traps"])
	var isles: Array[Sight] = LoVisto.isles()
	for way: Sight in LoVisto.ways():
		if way.keys[0] == Perfil.ROUTE_COUNT % "turtle":
			var said: String = LoVisto.words(way, perfil, isles)
			assert_true(said.begins_with("En el cayo del arrecife hay"), said)
			assert_true(said.ends_with(" " + way.hint), said)
			return
	fail_test("the turtle is a way off")


# --- the fork ------------------------------------------------------------------------------------------------

func test_another_face_is_of_a_cay_the_player_knows() -> void:
	var isles: Array[Sight] = LoVisto.isles()
	assert_false(LoVisto.has_other_face(FAITHFUL, _perfil(), isles), "a cay never seen is new by itself")
	var perfil := _perfil([Perfil.ISLE_COUNT % "lighthouse_caridad"])
	assert_true(LoVisto.has_other_face(FAITHFUL, perfil, isles))
	assert_false(LoVisto.has_other_face(FAITHFUL, perfil, isles, {Perfil.ISLE_COUNT % "lighthouse_caridad.apagado": 1} as Dictionary[String, int]), "seen in this very run")
	perfil.add_count(Perfil.ISLE_COUNT % "lighthouse_caridad.apagado")
	assert_false(LoVisto.has_other_face(FAITHFUL, perfil, isles), "both seen")
	assert_false(LoVisto.has_other_face(SECRET, perfil, isles), "the secret cay is never spoken of")


# Landed on the coast cay, with the lighthouse and the rocky cay offered next.
func _on_a_fork(keys: Array[String]) -> GameShell:
	_perfil(keys)
	var journey: JourneyData = ForkJourney.make([FAITHFUL, ROCKS] as Array[StringName], &"", 3)
	journey.islands[1] = COAST
	journey.stops[1].options = [COAST] as Array[StringName]
	Journey.use(journey)
	NetManager.start_solo()
	WeatherManager.sky.start_at(0.0)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	assert_true(shell.travel.fork_ahead(), "landed before a fork")
	return shell


# Every page the notice row shows from the arrival on.
func _pages_read(shell: GameShell) -> PackedStringArray:
	var words: RumboWords = shell.hud.rumbo_words
	var read := PackedStringArray()
	# The landing's black is over: a line waits for the picture (a-oscuras-no-se-lee).
	shell.hud.notice.covered = func() -> bool: return false
	words.step(RumboWords.ARRIVAL_DELAY_S + 0.1)
	read.append(shell.hud.notice.shown_text())
	while words.pages_left() > 0 and read.size() < 12:
		_wait_on_row(shell, PAGE_STEP_S)
		read.append(shell.hud.notice.shown_text())
	return read


# `seconds` of the notice row, in tenths as the frames give them: what is on show has its time, then the next page.
func _wait_on_row(shell: GameShell, seconds: float) -> void:
	var notice: HudNotice = shell.hud.notice
	for _tenth: int in roundi(seconds * 10.0):
		notice._process(0.1)
		shell.hud.route_words.step()
		notice.pages.step(0.1)


func test_solo_the_fork_says_which_cay_has_another_face() -> void:
	var shell := await _on_a_fork([Perfil.ISLE_COUNT % "lighthouse_caridad"] as Array[String])
	var read: String = " ".join(_pages_read(shell))
	assert_true(read.begins_with("Más pa'lante el rumbo se parte"), read)
	assert_true(read.ends_with("En el cayo del faro hay veces que encuentras otra cosa, y no la has visto."), read)
	var words: RumboWords = shell.hud.rumbo_words
	assert_eq(words.faces_line([FAITHFUL] as Array[StringName], "en"), "Sometimes you'll find something different at the lighthouse cay, and you haven't seen it yet.")


func test_solo_turning_the_arrow_says_it_again_for_that_cay() -> void:
	var shell := await _on_a_fork([Perfil.ISLE_COUNT % "lighthouse_caridad", Perfil.ISLE_COUNT % "rock_colony", Perfil.ISLE_COUNT % "rock_colony.cantera"] as Array[String])
	_pages_read(shell)
	var words: RumboWords = shell.hud.rumbo_words
	for turn: int in 2:
		assert_true(shell.travel.turn_heading(1))
		var heading: StringName = shell.travel.heading_for(3)
		assert_true(shell.hud.notice.shown_text().begins_with("Rumbo: "), shell.hud.notice.shown_text())
		var left: int = words.pages_left()
		assert_eq(left > 0, heading == FAITHFUL, "only the cay with something left: %s" % heading)
		_wait_on_row(shell, RumboWords.LINE_S + 0.2)
		if heading == FAITHFUL:
			assert_string_contains(shell.hud.notice.shown_text(), "En el cayo del faro hay veces")


func test_solo_a_newcomer_reads_nothing_more_at_the_fork() -> void:
	var shell := await _on_a_fork([] as Array[String])
	assert_false("otra cosa" in " ".join(_pages_read(shell)))
	assert_eq(shell.hud.rumbo_words.faces_line([FAITHFUL, ROCKS] as Array[StringName], "es"), "")


func test_two_cays_are_said_in_one_line() -> void:
	var shell := await _on_a_fork([Perfil.ISLE_COUNT % "lighthouse_caridad", Perfil.ISLE_COUNT % "rock_colony"] as Array[String])
	var line: String = shell.hud.rumbo_words.faces_line([FAITHFUL, ROCKS] as Array[StringName], "es")
	assert_eq(line, "En el cayo del faro y en %s hay veces que encuentras otra cosa, y no la has visto." % RumboWords.mid_sentence(Journey.island_name(ROCKS)))


func test_solo_whoever_left_the_island_reads_no_more_of_its_fork() -> void:
	var shell := await _on_a_fork([Perfil.ISLE_COUNT % "lighthouse_caridad", Perfil.ISLE_COUNT % "rock_colony"] as Array[String])
	_pages_read(shell)
	var words: RumboWords = shell.hud.rumbo_words
	assert_true(shell.travel.turn_heading(1))
	assert_gt(words.pages_left(), 0, "a page is due after the turn")
	(shell.session.get_node(^"Routes") as IslandRoutes)._depart(&"raft", [1] as Array[int])
	_wait_on_row(shell, RumboWords.LINE_S + 0.2)
	assert_eq(words.pages_left(), 0)
	assert_false("hay veces" in shell.hud.notice.shown_text(), "at sea the heading can't change: %s" % shell.hud.notice.shown_text())

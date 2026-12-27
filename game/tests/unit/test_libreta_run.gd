extends GutTest
## la-travesia "The story: la libreta", through the shell with exactly 1 player, offline: the run
## opens on the promise card and nothing pauses; each island reached writes one line, shows it and
## keeps it, and an island restarted after a capture writes nothing more; a death shows the libreta
## so far in the summary and leaves its last line for the next run's sandbar; a landing plays the
## landing card and then the summary under a win's heading. The profile is a scratch file beside
## the scratch settings, never the real one.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const COAST: StringName = &"coast_cay"

var settings_path: String = UserTmp.path("test_libreta_run_settings.cfg")
var now_s: float = 0.0


func before_each() -> void:
	now_s = 0.0
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell(seed_value: int = 0) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.clock = func() -> float: return now_s
	shell.seed_source = func() -> int: return seed_value
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _go(shell: GameShell, id: StringName) -> void:
	shell.travel.travel(id)
	await wait_process_frames(2)


# Thirst 0 and 2 health: dead of thirst (as test_run_summary kills).
func _kill(body: PlayerBody) -> void:
	body.meters.solo = true
	body.meters.thirst = 0.0
	body.meters.health = 2.0
	body.meters.tick(1.0, MeterContext.new())
	body.meters.tick(12.0, MeterContext.new())


func test_the_run_opens_on_the_promise_and_nothing_pauses() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	assert_not_null(keeper, "the run has its libreta")
	var promise: Dictionary = Libreta.open(3, shell.session.body(1).look_slot).promise_entry()
	assert_true(keeper.card.is_showing(), "the promise card is up")
	assert_eq(keeper.card.text_shown(), promise["es"], "the promise of seed 3 for this player's slot")
	assert_eq(keeper.card.header_shown(), "Día 1 · Milla 0")
	assert_almost_eq(keeper.card.time_left(), Libreta.reading_time(promise["es"]), 0.5, "it leaves by itself")
	assert_false(get_tree().paused, "the run goes on under it")
	assert_true(shell.hud.input_open(), "and the HUD takes input")
	assert_true(keeper.book().entries.is_empty(), "the promise is not a line of an island")
	keeper.card.dismiss()
	# primera-vez: a first run's next page is how to play.
	assert_eq(keeper.card.header_shown(), "Cómo se juega")
	keeper.card.dismiss()
	assert_false(keeper.card.is_showing())


# libreta-page design D6: the opening promise no longer covers the miles and the goal.
func test_the_promise_card_leaves_the_rows_in_view() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	await wait_process_frames(2)
	assert_true(keeper.card.is_showing())
	var rect: Rect2 = keeper.card.card_rect()
	assert_eq(rect.position.y, LibretaCard.UNDER_ROWS.y)
	assert_eq(rect.get_center().x, 320.0, "in the middle of the view")
	assert_false(shell.hud.paper_over_rows(), "the card covers no row")
	assert_true(shell.hud.journey_row.is_visible_in_tree(), "the miles show at the run's first second")
	assert_true(shell.hud.objective_row.is_visible_in_tree(), "and the goal")
	assert_false(shell.hud.objective_row.label.text.is_empty())
	assert_false(rect.intersects(shell.hud.journey_row.get_global_rect()))
	assert_false(rect.intersects(shell.hud.objective_row.get_global_rect()))
	assert_false(rect.intersects(shell.hud.meters.panel_rect()), "clear of the meters window")
	assert_true(Rect2(0.0, 0.0, 640.0, 360.0).encloses(rect))
	assert_true(shell.hud.panel_rects().has(rect), "the interact prompt keeps clear of the card")
	keeper.card.dismiss()
	keeper.card.dismiss() # primera-vez: a first run's how-to-play page comes next
	assert_false(shell.hud.panel_rects().has(rect))
	# A real sign still takes the rows' place, as before.
	var note := keeper.left_note()
	assert_not_null(note)
	shell.session.body(1).global_position = note.global_position + Vector2(0.0, 8.0)
	shell.hud.sign_note.open(note)
	shell.hud.refresh()
	assert_eq(shell.hud.sign_note.card_rect().position.y, SignNote.POSITION.y, "the sign note has not moved")
	assert_false(shell.hud.journey_row.is_visible_in_tree(), "the rows yield to a sign note")
	assert_false(shell.hud.objective_row.is_visible_in_tree())


func test_two_runs_with_the_same_seed_open_on_the_same_promise() -> void:
	var first := _shell(11)
	var text: String = LibretaKeeper.of(first.session).card.text_shown()
	first.back_to_title()
	(first.screen as TitleScreen).solo_requested.emit()
	assert_eq(LibretaKeeper.of(first.session).card.text_shown(), text)


func test_reaching_an_island_writes_one_line_and_shows_it() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	keeper.card.clear()
	watch_signals(keeper)
	await _go(shell, COAST)
	assert_eq(keeper.book().entries.size(), 1, "island 2 wrote its line")
	var entry: Dictionary = keeper.book().entries[0]
	assert_eq(entry["index"], 2)
	assert_eq(entry["mile"], Journey.mile_at(2))
	assert_signal_emit_count(keeper, "line_written", 1)
	assert_eq(keeper.card.text_shown(), entry["es"], "shown on arrival")
	assert_eq(keeper.card.header_shown(), "Día 1 · Milla %d" % Journey.mile_at(2))
	assert_false(get_tree().paused)


# letra-fresca: landing there again is a note beside the island's own line, which stays one.
func test_an_island_restarted_after_a_capture_has_one_line_of_its_own() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	await _go(shell, COAST)
	var first_id: StringName = keeper.book().entries[0]["id"]
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 1, "back on the sandbar")
	assert_eq(keeper.book().entries.size(), 1, "island 1 writes nothing")
	await _go(shell, COAST)
	assert_eq(keeper.book().entries.size(), 2, "island 2 already has its line: the second landing is a note")
	assert_eq(keeper.book().entries[0]["id"], first_id)
	assert_eq(keeper.book().entries[1].get("note"), &"de_vuelta_2_2")
	assert_true(keeper.arrive().is_empty(), "asked again directly: still nothing")


func test_a_death_shows_the_libreta_so_far_and_leaves_its_last_line() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	await _go(shell, COAST)
	var line: Dictionary = keeper.book().entries[0]
	_kill(shell.session.body(1))
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	var summary := shell.screen as SummaryScreen
	assert_null(summary.ending, "no landing card for a death")
	assert_true(summary.panel.visible)
	assert_eq(summary.heading.text, SummaryScreen.ENDED_HEADING)
	assert_eq(summary.libreta_lines(), [keeper.book().promise_owed("es")["text"], line["es"]] as Array[String], "what was promised, then the libreta, unfinished")
	assert_eq(summary.rows().size(), 1, "and the player's row as before")
	assert_false(summary.summary.landed)
	var kept := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_eq(kept.last_line_es, line["es"], "its last line is kept for the next run")
	assert_eq(kept.last_line_en, line["en"])
	assert_false(FileAccess.file_exists(Perfil.DEFAULT_PATH) and Perfil.path_beside(settings_path) == Perfil.DEFAULT_PATH, "never the real profile")


func test_a_death_on_the_sandbar_shows_only_what_was_promised() -> void:
	var shell := _shell(3)
	var owed: Dictionary = LibretaKeeper.of(shell.session).book().promise_owed("es")
	_kill(shell.session.body(1))
	var summary := shell.screen as SummaryScreen
	assert_eq(summary.libreta_lines(), [owed["text"]] as Array[String])
	assert_false(Perfil.load_from(Perfil.path_beside(settings_path)).has_line(), "and leaves no line")


func test_the_next_run_finds_the_last_runs_line_on_the_sandbar() -> void:
	var shell := _shell(3)
	var first_note := LibretaKeeper.of(shell.session).left_note()
	assert_not_null(first_note, "a first run has a note too")
	var default_line: String = DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID).line_for(Libreta.LEFT_DEFAULT, 0, 0).text_es
	assert_string_contains(first_note.line(), default_line, "with the default line")
	await _go(shell, COAST)
	assert_null(LibretaKeeper.of(shell.session).left_note(), "the note stays on the sandbar")
	var line: Dictionary = LibretaKeeper.of(shell.session).book().entries[0]
	_kill(shell.session.body(1))
	(shell.screen as SummaryScreen).restart_requested.emit()
	var note := LibretaKeeper.of(shell.session).left_note()
	assert_not_null(note)
	assert_string_contains(note.line(), "todavía mojá")
	assert_string_contains(note.line(), line["es"])
	assert_string_contains(note.line("en"), line["en"])
	assert_lte(SignNote.wrap_count(note.line()), SignNote.MAX_LINES)


func test_the_note_stands_two_cells_east_of_the_hut_note_within_reach() -> void:
	var shell := _shell()
	var note := LibretaKeeper.of(shell.session).left_note()
	var hut := shell.session.get_node(SandbarIsland.SIGN_NAME % 0) as IslandSign
	assert_eq(note.position - hut.position, IslandLayout.cell_center(LibretaKeeper.NOTE_OFFSET) - IslandLayout.cell_center(Vector2i.ZERO))
	var built: IslandLayout = shell.island.built
	var cell: Vector2i = built.signs[0]["cell"] + LibretaKeeper.NOTE_OFFSET
	assert_true(built.reachable_from(built.solo_spawn).has(cell), "reachable from the solo spawn")
	# Reading it opens the sign note, as any sign does.
	shell.hud.sign_note.open(note)
	assert_true(shell.hud.sign_note.is_open())
	# la-primera-pagina: the card waits under it instead of throwing its pages away.
	var card: LibretaCard = LibretaKeeper.of(shell.session).card
	card._process(0.1)
	assert_false(card.visible, "one paper note at a time")
	shell.hud.sign_note.close()
	card._process(0.1)
	assert_true(card.visible, "and the card comes back")


func test_a_landing_fills_the_summary_and_keeps_the_line_written_on_land() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	await _go(shell, COAST)
	var land: Dictionary = keeper.land()
	assert_false(land.is_empty(), "the line on land")
	assert_eq(keeper.land()["id"], land["id"], "written once")
	var made := RunSummary.new()
	keeper.close_run(made)
	assert_true(made.landed)
	assert_true(made.ending, "the landing card plays for a living player")
	assert_eq(made.libreta.size(), 1)
	assert_eq(made.landing.size(), 2, "the line on land and the promise's answer")
	assert_eq(made.landing[0]["text"], land["es"])
	assert_eq(made.landing[0]["header"], "Día 1 · Milla %d" % Journey.total_miles())
	assert_eq(made.landing[1]["text"], keeper.book().promise_kept().text_es)
	assert_eq(Perfil.load_from(Perfil.path_beside(settings_path)).last_line_es, land["es"])


func test_the_landing_card_plays_before_the_summary() -> void:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	screen.clock = func() -> float: return now_s
	add_child_autofree(screen)
	var made := RunSummary.new()
	made.entries = [{"name": "Balsero", "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": 1, "route": "Balsa"}]
	made.landed = true
	made.ending = true
	made.libreta = [{"header": "Día 1 · Milla 6", "text": "uno"}, {"header": "Día 2 · Milla 20", "text": "dos"}]
	made.landing = [{"header": "Día 3 · Milla 90", "text": "tierra"}, {"header": "", "text": "promesa"}]
	screen.show_summary(made, "Otra vez")
	assert_not_null(screen.ending, "the landing card is up")
	screen.ending.set_process(false)
	assert_false(screen.panel.visible, "the summary waits under it")
	now_s = 5.0
	assert_false(screen.accepts_presses(), "no button takes a press meanwhile")
	assert_eq(screen.ending.texts(), ["uno"] as Array[String])
	screen.ending.advance(60.0)
	assert_null(screen.ending, "the card ended")
	assert_true(screen.panel.visible, "then the summary shows")
	assert_eq(screen.heading.text, SummaryScreen.LANDED_HEADING, "under a win's heading")
	assert_eq(screen.libreta_lines(), ["uno", "dos", "tierra", "promesa"] as Array[String])
	assert_false(screen.accepts_presses(), "the 0.8 s gate starts when the summary shows")
	now_s = 6.0
	assert_true(screen.accepts_presses())


# The whole way through the shell: the last island's crossing lands the party (IslandTravel's
# `landed` and `journey_landed`, slice A's), the card plays, then the summary.
func test_landing_at_the_last_island_ends_the_run_on_the_card() -> void:
	var shell := _shell(3)
	if not shell.travel.has_signal(LibretaKeeper.LANDED_SIGNAL):
		pending("IslandTravel has no journey_landed yet")
		return
	for index: int in range(2, Journey.island_count() + 1):
		await _go(shell, Journey.island_id(index))
	var keeper := LibretaKeeper.of(shell.session)
	assert_eq(shell.travel.history.current_index(), Journey.island_count())
	assert_eq(keeper.book().entries.size(), Journey.island_count() - 1, "a line per island reached")
	IslandArrival.hold(shell.session.body(1))
	shell._check_run_over()
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "leaving the last island ends the run")
	assert_true(shell.travel.get(LibretaKeeper.LANDED_FLAG), "landed")
	var summary := shell.screen as SummaryScreen
	assert_not_null(summary.ending, "the landing card plays first")
	assert_false(summary.panel.visible)
	summary.ending.set_process(false)
	summary.ending.advance(600.0)
	assert_true(summary.panel.visible)
	assert_eq(summary.heading.text, SummaryScreen.LANDED_HEADING)
	assert_eq(summary.libreta_lines().size(), Journey.island_count() - 1 + 2)


# The one case that needs a teammate; a lone player never mourns (the test above reads stop lines).
func test_a_teammates_death_is_the_next_line_and_a_lone_player_never_mourns() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	assert_eq(keeper._facts()["deaths"], 0, "alone: nobody to mourn")
	shell.session._add_player(7)
	shell.session.body(7).player_input.enabled = false
	# el-que-vuelve: dead for good, or the landing would bring them back and nobody would be mourned.
	shell.session.body(7).meters.came_back = true
	shell.session.body(7).meters.dead = true
	assert_eq(keeper._facts()["deaths"], 1)
	await _go(shell, COAST)
	assert_true(String(keeper.book().entries[0]["id"]).begins_with("libreta_mourning_"))


func test_a_dead_players_libreta_writes_no_more() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	shell.session._add_player(7)
	shell.session.body(7).player_input.enabled = false
	shell.session.body(1).meters.came_back = true
	shell.session.body(1).meters.dead = true
	await _go(shell, COAST)
	assert_true(keeper.book().entries.is_empty())
	assert_true(keeper.land().is_empty(), "and no line on land")


## The HUD as the libreta asks it: how much of the viewer's crossing has gone by.
class SeaHud extends Control:
	var share: float = -1.0

	func journey_progress() -> float:
		return share


# A bottle fished out half way to island 3 went into the libreta under island 2's mile.
func test_solo_what_happens_at_sea_is_written_under_the_miles_sailed() -> void:
	var shell := _shell(3)
	var keeper := LibretaKeeper.of(shell.session)
	await _go(shell, COAST)
	var line := DialogueLineData.new()
	line.text_es = "Una botella con un papel dentro."
	assert_eq(keeper.note(&"ashore", line)["mile"], Journey.mile_at(2), "ashore, the island's mile")
	var hud := SeaHud.new()
	add_child_autofree(hud)
	keeper.card.reparent(hud)
	hud.share = 0.5
	var entry: Dictionary = keeper.note(&"at_sea", line)
	assert_eq(entry["mile"], Journey.mile_between(2, 0.5))
	assert_gt(int(entry["mile"]), Journey.mile_at(2))
	assert_true(Libreta.header(entry).ends_with("Milla %d" % Journey.mile_between(2, 0.5)), "the same mile as the HUD")


# On the twin bars a scene's own sign came first in the map, so the last run's note was laid by it or nowhere.
func test_solo_the_note_is_by_the_hut_on_dressed_twin_bars_too() -> void:
	ChainVariants.pin(&"sandbar", &"gemelos")
	for run_seed: int in [961, 964, 971]:
		var shell := _shell(run_seed)
		var built: IslandLayout = shell.island.built
		assert_gt(built.signs.size(), 2, "run %d: dressed" % run_seed)
		var note := LibretaKeeper.of(shell.session).left_note()
		assert_not_null(note, "run %d: the note is there" % run_seed)
		if note == null:
			continue
		var cell: Vector2i = CreatureNav.cell_of(note.position)
		var hut: Array = built.signs.filter(func(entry: Dictionary) -> bool: return (entry["sign"] as IslandSignData).text_es.begins_with("Pa' quien venga detrás"))
		assert_eq(cell - (hut[0]["cell"] as Vector2i), LibretaKeeper.NOTE_OFFSET, "two cells east of the hut's own")
		assert_true(built.reachable_from(built.solo_spawn).has(cell))
		shell.back_to_title()
	ChainVariants.pin(&"sandbar", &"")

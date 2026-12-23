extends GutTest
## lo-prometido-es-deuda: a run that went badly still says something: what became of the promise it opened on, how not
## to be taken home from the last crossing, and that the guard caught you. Exactly one player, offline.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const LEAD: String = "Pa' que no te pase otra vez: "
const LEAD_AGAIN: String = "Otra vez la misma piedra. A ver si con esto: "
const LEAD_TOLD: String = "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "
const COAST: StringName = &"coast_cay"

var settings_path: String = UserTmp.path("test_lo_prometido_es_deuda_settings.cfg")
var _lines: DeathLines


func before_each() -> void:
	_forget()
	_lines = DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ShortJourney.restore()
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _die(body: PlayerBody) -> void:
	body.meters.solo = true
	# A keepsake the runs before won may stand them up, or keep them lying longer.
	for again: int in 4:
		if not body.meters.dead:
			body.meters.thirst = 0.0
			body.meters.health = 2.0
			body.meters.tick(1.0, MeterContext.new())
			body.meters.tick(60.0, MeterContext.new())
	assert_true(body.meters.dead)


# Until the summary is up: a run ended by a cutter, or one that landed, plays its ending first.
func _over(shell: GameShell) -> SummaryScreen:
	for frame: int in 12:
		await wait_process_frames(1)
		if shell.flow == GameShell.Flow.SUMMARY:
			break
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	return shell.screen as SummaryScreen


# The guard catches the party on the island and lets it go. Returns what the card says of it.
func _caught(shell: GameShell) -> String:
	var card := LibretaKeeper.of(shell.session).card
	card.clear()
	var scene := shell.session.get_node(NodePath(CaptureScene.NODE_NAME)) as CaptureScene
	scene.begin_scene(CaptureScene.Backdrop.ISLAND)
	assert_eq(card.text_shown(), "", "not over the scene")
	scene.end_scene()
	return card.text_shown()


func test_every_promise_is_owed_in_its_own_words() -> void:
	assert_eq(_lines.count(Libreta.PROMISE_OWED), _lines.count(Libreta.PROMISE))
	for run_seed: int in _lines.count(Libreta.PROMISE):
		var book := Libreta.open(run_seed, 0, _lines)
		var owed := _lines.pool(Libreta.PROMISE_OWED)[_lines.pool(Libreta.PROMISE).find(book.promise())]
		assert_eq(String(owed.id), String(book.promise().id).replace("promise_", "promise_owed_"))
		assert_eq(book.promise_owed("es")["text"], owed.text_es)
		assert_eq(book.promise_owed("en"), {"header": Libreta.OWED_EN, "text": owed.text_en})
		assert_lte(owed.text_es.length(), 125, String(owed.id))
		assert_false(owed.text_en.is_empty(), String(owed.id))


func test_whoever_dies_reads_first_what_they_left_promised() -> void:
	var shell := _shell()
	var book := LibretaKeeper.of(shell.session).book()
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	_die(shell.session.body(1))
	var made: RunSummary = (await _over(shell)).summary
	assert_eq(made.libreta[0], book.promise_owed())
	assert_eq(made.libreta.size(), 2, "and then the cay")
	assert_eq((shell.screen as SummaryScreen).libreta_lines()[0], book.promise_owed()["text"])
	assert_ne(Perfil.load_from(Perfil.path_beside(settings_path)).last_line_es, String(book.promise_owed()["text"]), "it is not what the sea gives back")
	shell.free()


func test_a_landing_owes_nothing() -> void:
	ShortJourney.use()
	var shell := _shell()
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.travel.landed = true
	shell.travel.end_off_the_chain()
	var made: RunSummary = (await _over(shell)).summary
	assert_true(made.landed)
	for page: Dictionary in made.libreta + made.landing:
		assert_ne(page["header"], Libreta.OWED_ES)
	shell.free()


func test_being_taken_home_teaches_something_new_each_time() -> void:
	var tips: Array[String] = []
	ShortJourney.use()
	for run: int in 3:
		var shell := _shell()
		shell.travel.travel(COAST)
		await wait_process_frames(2)
		shell.travel.end_devuelto()
		var screen: SummaryScreen = await _over(shell)
		assert_false(screen.summary.entries[0]["dead"])
		assert_eq(screen.summary.entries[0]["line"], "", "and no line about arriving")
		tips.append(screen.tips()[0])
		shell.back_to_title()
		shell.free()
	var told: Array[DialogueLineData] = DeathLines.tips_of(DeathLines.RETURNED, GameState.content)
	assert_eq(tips, [LEAD + told[0].text_es, LEAD_AGAIN + told[1].text_es, LEAD_TOLD + told[0].text_es] as Array[String])


func test_whoever_arrives_gets_no_tip() -> void:
	var made := RunSummary.new()
	made.entries = [{"name": "Balsero", "dead": false, "cause": &"", "cause_label": "", "line": "", "line_id": &"", "peer": 1}] as Array[Dictionary]
	made.speak_anew(1, [], "", GameState.content)
	assert_false(made.entries[0].has("tip"))
	# A friend on the reader's screen: the tip is the reader's own.
	made.speak_anew(2, [], "", GameState.content, "es", true)
	assert_false(made.entries[0].has("tip"))


func test_each_time_the_guard_lets_you_go_is_written_down_once() -> void:
	var shell := _shell()
	var keeper := LibretaKeeper.of(shell.session)
	var told: Array[DialogueLineData] = _lines.pool(Libreta.CAPTURED)
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	assert_eq(_caught(shell), told[0].text_es)
	# Taken back to the same cay, which has its line already.
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(keeper.card.text_shown(), told[0].text_es, "still on the card there")
	assert_eq(_caught(shell), told[1].text_es, "in other words")
	assert_eq(keeper.book().entries.map(func(entry: Dictionary) -> StringName: return entry.get("note", &"")), [&"", &"captured_1", &"captured_2"])
	_die(shell.session.body(1))
	var screen: SummaryScreen = await _over(shell)
	assert_has(screen.libreta_lines(), told[1].text_es)
	shell.free()


func test_the_next_run_goes_on_with_other_words() -> void:
	var said: PackedStringArray = []
	for run: int in 2:
		var shell := _shell()
		said.append(_caught(shell))
		_die(shell.session.body(1))
		await _over(shell)
		shell.back_to_title()
		shell.free()
	assert_ne(said[0], said[1])


func test_let_go_onto_a_new_cay_the_cays_line_comes_after() -> void:
	var shell := _shell()
	var keeper := LibretaKeeper.of(shell.session)
	_caught(shell)
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	assert_eq(keeper.card.waiting(), 1)
	keeper.card.dismiss()
	assert_eq(keeper.card.text_shown(), Libreta.text(keeper.book().entries[-1]))
	assert_eq(keeper.book().entries[-1]["index"], 2)
	shell.free()

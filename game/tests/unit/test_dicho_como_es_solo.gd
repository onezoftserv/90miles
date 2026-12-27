extends GutTest
## dicho-como-es with exactly 1 player, offline (survival-meters "A day in the family's bed", ui-shell "Telling
## the hurricane", inventory-hud "Pages wait their turn"): what was said a little off, seen in two
## windows and in whole runs. The bed said "you get up at 22:30" with the clock at 22:57; whoever was already under
## the family's roof told themselves to get inside; a newcomer read that their people were "somewhere on this
## island" with a friend standing beside them; and a long page left before the row's own count said it was read.

const CICLON: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const CHAIN: StringName = &"storm_family"
const LAND_S: float = 20.0
const TEN_PM_S: float = 480.0
const MIDNIGHT_S: float = 540.0
const HALF_PAST_FIVE_S: float = 705.0
const STEP_S: float = 0.1
## What sends somebody to a roof or a pit, in either language.
const GO_IN: Array[String] = ["pa' dentro", "techo o", "hueco", "inside", "into the pit", "a roof or"]
var settings_path: String = UserTmp.path("test_dicho_como_es_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON.storm_journey())
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 1
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), LAND_S)
	if not CICLON.on_the_key(shell):
		return null
	WeatherManager.stop()
	shell.session.body(1).player_input.enabled = false
	shell.session.body(1).auto_advance = false
	return shell


func test_solo_the_bed_says_tomorrow_until_midnight() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var keeper := shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	var climate: ClimateState = shell.session.climate
	keeper.bed_until_s = TEN_PM_S
	for now: float in [TEN_PM_S, TEN_PM_S + 30.0, MIDNIGHT_S - 0.5]:
		climate.time_of_day_s = now
		assert_eq(keeper.bed_text("es"), "Te levantas mañana a las 22:00", "at %s" % RestKeeper.clock_text(now))
		assert_eq(keeper.bed_text("en"), "You get up tomorrow at 22:00")
	for now: float in [MIDNIGHT_S, DayClock.DAY_S - 1.0, 0.0, TEN_PM_S - 60.0]:
		climate.time_of_day_s = now
		assert_eq(keeper.bed_text("es"), "Te levantas a las 22:00", "today, at %s" % RestKeeper.clock_text(now))
		assert_eq(keeper.bed_text("en"), "You get up at 22:00")

	# To bed before dawn: the game's own day turns half an hour later, and the hour is still tomorrow's.
	keeper.bed_until_s = HALF_PAST_FIVE_S
	for now: float in [HALF_PAST_FIVE_S, DayClock.DAY_S - 1.0, 2.5, MIDNIGHT_S - 0.5]:
		climate.time_of_day_s = now
		assert_eq(keeper.bed_text("es"), "Te levantas mañana a las 05:30", "at %s" % RestKeeper.clock_text(now))
	climate.time_of_day_s = MIDNIGHT_S
	assert_eq(keeper.bed_text("es"), "Te levantas a las 05:30")

func test_solo_under_the_roof_nobody_is_sent_inside() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var watch := shell.hud.hurricane_watch
	watch.set_process(false)
	var roof: Vector2i = CICLON._roofed_cell(shell)
	assert_gte(roof.x, 0, "a roofed cell")
	body.global_position = IslandLayout.cell_center(roof)
	watch.step()
	CICLON._turn(shell, CICLON.WARNING_S + 1.0)
	watch.step()
	assert_eq(watch.told.back(), HurricaneWatch.STARTED, "it came in")
	assert_eq(watch.last_line, HurricaneTuning.standard().line(HurricaneWatch.COVERED, "es"))
	for way: String in GO_IN:
		assert_false(watch.last_line.to_lower().contains(way), "they are inside: %s" % watch.last_line)


func test_solo_in_the_open_they_still_are() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var watch := shell.hud.hurricane_watch
	watch.set_process(false)
	assert_false(body.terrain.is_sheltered(body.cell()), "in the open")
	watch.step()
	CICLON._turn(shell, CICLON.WARNING_S + 1.0)
	watch.step()
	assert_eq(watch.last_line, HurricaneTuning.standard().line(HurricaneWatch.STARTED, "es"))


func test_every_way_of_saying_it_under_cover_sends_nobody_anywhere() -> void:
	var lines: Array[DialogueLineData] = OtrosOjos.ways().pool(&"ciclon_covered")
	assert_eq(lines.size(), 2, "two other ways")
	var said: PackedStringArray = [HurricaneTuning.standard().line(HurricaneWatch.COVERED, "es"), HurricaneTuning.standard().line(HurricaneWatch.COVERED, "en")]
	for line: DialogueLineData in lines:
		said.append_array([line.text_es, line.text_en])
	for text: String in said:
		assert_false(text.is_empty())
		for way: String in GO_IN:
			assert_false(text.to_lower().contains(way), text)


func test_a_newcomer_reads_that_their_people_are_near() -> void:
	var words := load("res://resources/llegadas_tuning.tres") as LlegadasTuning
	assert_eq(words.own_ashore, PackedStringArray(["Llegaste. Los tuyos andan por aquí.", "You made it. Your people are around here."]), "true with a friend beside them, and with the friend at the other end")


# The raft's own window hangs right under the word: "broken raft" over "Raft 93/100" was read as one's own.
func test_the_wrecked_raft_of_others_is_not_called_yours() -> void:
	var aura: AnimoAura = AnimoAuraTable.standard().aura(&"balsa_rota")
	assert_false(aura.why("es").contains("balsa"), aura.why("es"))
	assert_false(aura.why("en").contains("raft"), aura.why("en"))
	var piece := load("res://resources/set_pieces/balsa_rota.tres") as SetPieceData
	assert_string_contains(piece.description_es, aura.why("es"), "it names what lies there")


# What a player was just refused is on the row, news waits behind it, and a hint has a page to say: the page used
# to take the news' place in the line, and the news was never read.
func test_a_page_does_not_push_off_news_that_waits() -> void:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	notice.show_line("El machete no corta agua.", 3.0, HudNotice.Priority.REFUSAL)
	notice.show_line("El mar trajo otra vez lo de Papo.", 4.0, HudNotice.Priority.NEWS)
	assert_eq(notice.waiting_text(), "El mar trajo otra vez lo de Papo.", "it waits its turn")
	assert_true(notice.shows_news(), "news has the row, on show or waiting for it")
	notice.pages.add("Una pista larga.", &"prueba")
	for i: int in 400:
		notice._process(STEP_S)
		notice.pages.step(STEP_S)
		if notice.shown_text() == "El mar trajo otra vez lo de Papo.":
			break
	assert_eq(notice.shown_text(), "El mar trajo otra vez lo de Papo.", "it is read after the refusal")
	assert_eq(notice.pages.left(), 1, "and the hint waits for it")


# The mangrove's way off, as the row says it: two pages, both longer than PAGE_S by the row's own count.
func test_solo_a_long_page_stays_until_it_can_be_read() -> void:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	notice.pages.set_process(false)
	var hint: String = ""
	for entry: ChainRouteEntryData in (load("res://resources/chains/mangrove_maze.tres") as ChainData).routes:
		hint = entry.hint_es if entry.hint_es.length() > hint.length() else hint
	var pages: PackedStringArray = RouteWords.pages_of(hint)
	assert_gt(HudNotice.read_s(pages[1]), NoticePages.PAGE_S, "a long one")
	notice.pages.add(hint, &"route")
	for page: String in pages:
		var shown_s: float = 0.0
		assert_eq(notice.shown_text(), page)
		while notice.shown_text() == page and shown_s < 20.0:
			notice._process(STEP_S)
			notice.pages.step(STEP_S)
			shown_s += STEP_S
		assert_almost_eq(shown_s, HudNotice.read_s(page), 0.25, "%s: as long as it takes" % page)

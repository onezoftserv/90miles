extends GutTest
## en-que-paro: the run summary's look. The painted Strait and its stops, each player's head and what they
## died of, a picture beside every total and line, and a window that stays on the screen. With exactly 1
## player, offline, but for the page of four.

const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const ART: SummaryArt = preload(SummaryArt.STANDARD_PATH)
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)


func after_each() -> void:
	HurtCues.reduce_flashes = false


func _run(mile: int, best: int = 0) -> RunSummary:
	var made := RunSummary.new()
	made.mile = mile
	made.best_mile_before = best
	made.experiencia_before = 0
	made.experiencia_after = 1
	made.looks[1] = {"slot": 0, "pinta": ""}
	return made


func _dead(made: RunSummary, who: String, peer: int, cause: StringName) -> void:
	made._add_dead(who, peer, cause, 0, DeathLines.from_catalog(GameState.content), GameState.content, "es")


func _screen(made: RunSummary) -> SummaryScreen:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(made, "Otra vez", 1)
	return screen


func test_every_picture_is_there() -> void:
	assert_eq(ART.problems(), PackedStringArray())
	var pictures: Array[Image] = []
	for mark: StringName in SummaryArt.MARKS:
		var image: Image = ART.marks[mark].get_image()
		assert_eq(image.get_size(), Vector2i(11, 11), mark)
		for other: Image in pictures:
			assert_ne(image.get_data(), other.get_data(), "%s looks like no other" % mark)
		pictures.append(image)


## Everything that can take a player's health has something to show at the end of their row.
func test_every_end_has_its_picture() -> void:
	for cause: StringName in DeathCause.FIXED:
		assert_eq(ART.end_of(cause, GameState.content), ART.ends[cause], cause)
	var most: Vector2 = SummaryArt.BEAST_MOST
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var figure: Texture2D = ART.end_of(id, GameState.content)
		assert_ne(figure, ART.ends[DeathCause.OTHER], "%s is known" % id)
		var size: Vector2 = figure.get_size()
		assert_true(size.x >= 8.0 and size.y >= 8.0, "%s can be made out: %s" % [id, size])
		assert_true(size.x <= most.x and size.y <= most.y, "%s leaves room for the words: %s" % [id, size])
	assert_eq(ART.end_of(&"nobody_knows", GameState.content), ART.ends[DeathCause.OTHER])


func test_solo_the_head_and_the_shark_stand_by_the_words() -> void:
	var made := _run(52, 35)
	_dead(made, "Yuni", 1, &"reef_shark")
	var screen := _screen(made)
	await wait_process_frames(2)
	var row: SummaryRow = screen.row(0)
	assert_eq(row.well.theme_type_variation, &"HudSlotEmpty", "dark")
	assert_false(row.figure.is_playing(), "and still")
	assert_eq(row.figure.sprite_frames, LobbyCrew.figure_frames(0, ""), "in the look they played with")
	assert_true(row.end.visible)
	assert_true(row.well.get_global_rect().end.x <= row.fate.get_global_rect().position.x)
	assert_true(row.end.get_global_rect().position.x >= row.fate.get_global_rect().end.x)
	assert_true(screen.scroll.get_global_rect().encloses(row.end.get_global_rect()))


func test_solo_who_made_it_breathes_and_who_was_removed_is_a_shadow() -> void:
	var made := _run(90)
	made.add_survivor("Yuni", 1, &"raft", 0, DeathLines.from_catalog(GameState.content, &"survivor_one_liners"), GameState.content, "es")
	_dead(made, "Papo", 0, DeathCause.REMOVED)
	var screen := _screen(made)
	assert_eq(screen.row(0).well.theme_type_variation, &"HudSlotSelected")
	assert_true(screen.row(0).figure.is_playing())
	assert_eq(screen.row(0).figure.modulate, Color.WHITE)
	assert_eq(screen.row(0).end.texture, ART.raft, "the raft they came on")
	assert_eq(screen.row(1).figure.modulate, Color.BLACK)
	assert_eq(screen.row(1).end.texture, ART.ends[DeathCause.REMOVED])


func test_a_stop_is_a_far_shape_until_the_raft_gets_there() -> void:
	for index: int in range(1, Journey.island_count() + 1):
		var whole: Vector2 = JourneyStrip.isle_cell(index, true)
		var far: Vector2 = JourneyStrip.isle_cell(index, false)
		assert_eq(far - whole, Vector2(0.0, SummaryArt.ISLE.y))
		assert_true(Rect2(Vector2.ZERO, ART.isles.get_size()).encloses(Rect2(far, SummaryArt.ISLE)), "island %d" % index)
	var made := _run(52)
	_dead(made, "Yuni", 1, &"thirst")
	var screen := _screen(made)
	await wait_process_frames(2)
	assert_eq(screen.strip.strip.size, ART.strait.get_size(), "the picture is never stretched")
	assert_true(screen.panel.get_global_rect().encloses(screen.strip.strip.get_global_rect()))
	assert_eq(screen.strip.mile_x(0.0), JourneyStrip.SHORE_PX)
	assert_eq(screen.strip.mile_x(90.0), JourneyStrip.STRIP_PX.x - JourneyStrip.SHORE_PX)


func test_each_line_about_the_next_run_has_its_mark() -> void:
	var made := _run(20)
	made.unsaved = true
	made.points_earned = 2
	made.points_banked = 4
	made.carried = "Pesca 1"
	var marks: Array[StringName] = []
	for line: String in SummaryScreen.won_lines(made):
		marks.append(SummaryScreen.mark_of(line, made))
	assert_eq(marks, [&"unsaved", &"points", &"learned", &"sea"] as Array[StringName])
	for full: bool in [true, false]:
		made.points_full = full
		made.points_spent = not full
		assert_eq(SummaryScreen.mark_of(SummaryScreen.won_lines(made)[1], made), &"points")
	made.points_open_raft = true
	assert_eq(SummaryScreen.mark_of(SummaryScreen.won_lines(made)[1], made), &"points", "what they buy for the raft too")
	var screen := _screen(made)
	assert_eq(screen.experiencia_lines(), SummaryScreen.won_lines(made), "every line is said, in order")


func test_a_total_that_counts_nothing_takes_its_picture_away() -> void:
	var made := _run(20)
	made.texts_found = 2
	var screen := _screen(made)
	assert_true((screen.texts.get_parent() as Control).visible)
	assert_false((screen.companions.get_parent() as Control).visible)
	assert_false((screen.album.get_parent() as Control).visible)
	assert_true(screen.extras.visible)


func test_the_libretas_lines_start_at_one_column() -> void:
	var made := _run(20)
	for day: int in [1, 12]:
		made.libreta.append({"header": "Día %d · Milla 6" % day, "text": "Una línea."})
	made.landing.append({"header": "", "text": "Y la respuesta."})
	var screen := _screen(made)
	await wait_process_frames(2)
	assert_eq(screen.libreta_lines(), ["Una línea.", "Una línea.", "Y la respuesta."] as Array[String])
	var starts: Dictionary[float, bool] = {}
	for label: Label in screen._said(SummaryScreen.LIBRETA_BOX, &"libreta_text"):
		starts[label.get_global_rect().position.x] = true
	assert_eq(starts.size(), 1, str(starts))


## Four dead, companions, texts, an album and prizes: the whole window is on the screen, in both languages.
func test_the_window_never_leaves_the_screen() -> void:
	var before: String = Habla.locale
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var made := _run(35, 52)
		made.companions_saved = 1
		made.companions_lost = 2
		made.texts_found = 12
		made.album_seen = 14
		made.album_new = 3
		made.album_total = 41
		for peer: int in range(1, 5):
			made.looks[peer] = {"slot": peer - 1, "pinta": ""}
			_dead(made, "Un nombre de doce", peer, &"reef_shark")
		made.prizes.append(RunPrize.keepsake(Recuerdos.data(&"cuchillo_abuelo"), false))
		var screen := _screen(made)
		screen.show_waiting_for_host()
		await wait_process_frames(4)
		var window: Rect2 = screen.panel.get_global_rect()
		assert_true(VIEW.grow_individual(0.0, -SummaryScreen.EDGE_PX, 0.0, -SummaryScreen.EDGE_PX).encloses(window), "%s: %s" % [locale, window])
		assert_true(window.encloses(screen.home_button.get_global_rect()), locale)
		assert_true(window.encloses(screen.extras.get_global_rect()), locale)
		assert_gt(screen.scroll.size.y, 100.0, "and there is a list to read")
	Habla.set_locale(before)


func test_an_ending_shows_its_mark_among_the_prizes() -> void:
	var ending := PrizeRow.new(RunPrize.ending(&"solo", "Solo", 1, 6))
	autofree(ending)
	assert_eq(ending.icon.texture, ART.marks[&"ending"], "one with no stamp of its own")
	assert_eq(ending.icon.stretch_mode, TextureRect.STRETCH_KEEP_CENTERED, "at its own size")


# On a phone the list moves under a finger wherever it lands.
func test_nothing_in_the_list_stops_a_finger() -> void:
	var made := _run(40)
	_dead(made, "Tito", 1, DeathCause.OTHER)
	var screen := _screen(made)
	for part: Node in (screen.get_node(^"%Scroll") as ScrollContainer).find_children("*", "Control", true, false):
		if not part is BaseButton and not part is ScrollBar:
			assert_ne((part as Control).mouse_filter, Control.MOUSE_FILTER_STOP, "%s" % part.get_path())

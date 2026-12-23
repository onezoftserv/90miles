extends GutTest
## con-el-dedo-al-final with exactly 1 player, offline: on a phone the end of a run (its scene, the libreta and the
## summary) is read and used with a finger, and on a computer both are the ones their scenes draw.

const FRAME_SCENE: PackedScene = preload("res://scenes/phone/phone_frame.tscn")
const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const ENDING_SCENE: PackedScene = preload("res://scenes/shell/libreta_ending.tscn")
const WIDE_PHONE: Vector2i = Vector2i(2400, 1080)
const PHONE_WITH_NO_BARS: Vector2i = Vector2i(1920, 1080)
const PICTURE: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)

var settings_path: String = UserTmp.path("test_con_el_dedo_al_final.cfg")
var window_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	window_size = get_window().size
	FingerChecks.clear_glass(get_tree(), true)
	NetManager.start_solo()


func after_each() -> void:
	FingerChecks.clear_glass(get_tree(), false)
	TouchNames.on = false
	PlayerInput.one_press = false
	Letra.size = Letra.Size.NORMAL
	Input.emulate_touch_from_mouse = false
	get_window().size = window_size
	NetManager.leave()
	Habla.set_locale("es")
	for path: String in [settings_path, settings_path + ".bak", Perfil.path_beside(settings_path), Perfil.path_beside(settings_path) + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _frame(screen: Vector2i = WIDE_PHONE) -> PhoneFrame:
	get_window().size = screen
	var frame := FRAME_SCENE.instantiate() as PhoneFrame
	frame.settings_path = settings_path
	add_child_autofree(frame)
	var title := frame.shell.screen as TitleScreen
	if title.name_prompt != null:
		title.name_prompt.skip()
	# A headless screen counts as one a finger drags only with this.
	Input.emulate_touch_from_mouse = true
	return frame


func _touch(frame: PhoneFrame, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = frame.picture.position + at * frame.fit.scale
	event.pressed = down
	get_window().push_input(event, true)


func _tap_on(frame: PhoneFrame, button: Button) -> void:
	for down: bool in [true, false]:
		_touch(frame, button.get_global_rect().get_center(), down)
		await _frames(1)


# A lone player's summary, past the moment in which it takes no press. siempre-a-la-vista: with every prize out, or
# with them still `coming`.
func _ended(frame: PhoneFrame, shown: RunSummary, coming: bool = false) -> SummaryScreen:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	var now: Array[float] = [0.0]
	screen.clock = func() -> float: return now[0]
	frame.shell.screen.add_child(screen)
	screen.perfil = Perfil.new(Perfil.path_beside(settings_path))
	screen.settings = frame.shell.settings
	screen.show_summary(shown, "Otra vez")
	now[0] = SummaryScreen.ACCEPT_DELAY_S + 0.1
	if not coming:
		screen.show_all_prizes()
		now[0] += SummaryScreen.ACCEPT_DELAY_S + 0.1
	return screen


# --- the summary --------------------------------------------------------------------------------------

func test_the_fullest_summary_fits_a_finger() -> void:
	for glass: Vector2i in [WIDE_PHONE, PHONE_WITH_NO_BARS]:
		for language: String in ["es", "en"]:
			var frame := _frame(glass)
			Habla.set_locale(language)
			for players: int in [1, 4]:
				var screen := _ended(frame, FullSummary.make(true, players))
				await _frames(4)
				assert_eq(FingerChecks.slips(screen), PackedStringArray(), "%d players, %s" % [players, language])
				var list: Rect2 = screen.scroll.get_global_rect()
				assert_gt(list.size.y, 178.0, "the list has the room there is")
				var goal: Rect2 = screen.goal_plate.get_global_rect()
				assert_true(screen.goal_plate.is_visible_in_tree() and PICTURE.encloses(goal), "what to win next, too")
				assert_false(goal.intersects(list) or goal.intersects(screen.restart_button.get_global_rect()))
				for button: Button in [screen.restart_button, screen.home_button, screen.recuerdos_button, screen.oficio_button, screen.pinta_button]:
					assert_true(PICTURE.encloses(button.get_global_rect()), "%s is in sight without scrolling" % button.name)
					assert_false(list.intersects(button.get_global_rect()))
				screen.scroll.scroll_vertical = 100000
				await _frames(2)
				var last := screen.get_node(^"%Rows").get_child(-1) as Control
				assert_almost_eq(last.get_global_rect().end.y, list.end.y, 4.0, "and it goes to the end")
				screen.free()
			frame.free()


# siempre-a-la-vista: whatever the goal, it is whole at the foot, and the list keeps most of its room.
func test_the_longest_goals_fit_the_foot() -> void:
	var frame := _frame()
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		var goals: Array[String] = []
		for id: StringName in Finales.ids():
			goals.append(Habla.t(Recuerdos.UNREAD_ENDING) % Finales.hint(id))
		for keepsake: KeepsakeData in Recuerdos.all():
			goals.append(Habla.t(Recuerdos.CLOSEST) % [Habla.field(keepsake, "name"), Recuerdos.hint_text(keepsake, null)])
		var screen := _ended(frame, FullSummary.make(true, 1))
		for words: String in goals:
			screen._show_goal(words)
			await _frames(2)
			assert_lte(screen.goal.get_line_count(), 3, words)
			assert_true(PICTURE.encloses(screen.goal_plate.get_global_rect()), words)
			assert_true(PICTURE.encloses(screen.home_button.get_global_rect()), words)
			assert_gt(screen.scroll.size.y, 160.0, words)
		screen.free()


# A guest has no doors to open: the list has that room, and only the way home is under it.
func test_a_guest_waits_with_the_whole_width() -> void:
	var frame := _frame()
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	frame.shell.screen.add_child(screen)
	screen.show_summary(FullSummary.make(false, 2))
	screen.show_waiting_for_host()
	await _frames(4)
	assert_eq(FingerChecks.slips(screen), PackedStringArray())
	assert_gt(screen.scroll.size.x, 590.0)
	# a-las-claras: the longest notes take two rows.
	var dead: String = HostLostScreen.dead_line(SummaryScreen.SAVED_NOTE_DEAD, true)
	for line: String in [SummaryScreen.HOST_LEFT_NOTE, SummaryScreen.CUT_NOTE, SummaryScreen.SAVED_NOTE, dead]:
		screen.show_host_left(line)
		await _frames(2)
		assert_eq(FingerChecks.slips(screen), PackedStringArray(), line)
		assert_lte(screen.panel.size.x, FingerMenus.PAGE.size.x, line)


# al-bote: the host opened another run while a friend still reads.
func test_a_friend_who_still_reads_has_the_way_to_the_boat_under_a_finger() -> void:
	for language: String in ["es", "en"]:
		var frame := _frame(PHONE_WITH_NO_BARS)
		Habla.set_locale(language)
		var screen := _ended(frame, FullSummary.make(true, 4))
		screen.show_boat_ready()
		await _frames(4)
		assert_eq(FingerChecks.slips(screen), PackedStringArray(), language)
		assert_eq(screen.restart_button.text, SummaryScreen.BOAT_TEXT)
		assert_false(screen.note.get_global_rect().intersects(screen.scroll.get_global_rect()), language)
		# Not with watch_signals: GUT may never end once it has watched two things that are gone.
		var asked: Array[int] = [0]
		screen.restart_requested.connect(func() -> void: asked[0] += 1)
		await _tap_on(frame, screen.restart_button)
		assert_eq(asked[0], 1, language)
		frame.free()


# From the middle of the list, 80 pixels up.
func _drag(frame: PhoneFrame, screen: SummaryScreen) -> void:
	var from: Vector2 = screen.scroll.get_global_rect().get_center()
	_touch(frame, from, true)
	for step: int in 10:
		var drag := InputEventScreenDrag.new()
		drag.position = frame.picture.position + (from - Vector2(0.0, 8.0 * (step + 1))) * frame.fit.scale
		get_window().push_input(drag, true)
		await _frames(1)
	_touch(frame, from - Vector2(0.0, 80.0), false)
	await _frames(2)


# siempre-a-la-vista: a finger on the list moves it with prizes still to come, and brings them all out.
func test_a_finger_drags_the_list_while_the_prizes_come() -> void:
	var frame := _frame()
	var screen := _ended(frame, FullSummary.make(true, 1), true)
	watch_signals(screen)
	await _frames(4)
	assert_lt(screen.prizes_shown(), screen._prizes.size())
	await _drag(frame, screen)
	assert_gt(screen.scroll.scroll_vertical, 60)
	assert_eq(screen.prizes_shown(), screen._prizes.size())
	await _tap_on(frame, screen.restart_button)
	assert_signal_not_emitted(screen, "restart_requested", "and the buttons wait again")


func test_a_finger_drags_the_list_and_taps_the_doors() -> void:
	var frame := _frame()
	var screen := _ended(frame, FullSummary.make(true, 1))
	watch_signals(screen)
	await _frames(4)
	assert_eq(screen.scroll.scroll_deadzone, FingerMenus.DEADZONE)
	await _drag(frame, screen)
	assert_gt(screen.scroll.scroll_vertical, 60)
	await _tap_on(frame, screen.oficio_button)
	assert_true(screen.window is OficioScreen)
	(screen.window as OficioScreen).close()
	await _frames(3)
	await _tap_on(frame, screen.recuerdos_button)
	assert_not_null(screen.recuerdos)
	screen.recuerdos.back_requested.emit()
	await _frames(3)
	assert_signal_not_emitted(screen, "restart_requested")
	await _tap_on(frame, screen.restart_button)
	assert_signal_emitted(screen, "restart_requested")


# --- the scene and the libreta before it --------------------------------------------------------------

func test_the_scene_and_the_longest_libreta_are_read_to_the_end() -> void:
	for language: String in ["es", "en"]:
		var frame := _frame(PHONE_WITH_NO_BARS)
		Habla.set_locale(language)
		var screen := _ended(frame, FullSummary.landed())
		var card: LibretaEnding = screen.ending
		assert_not_null(card)
		card.set_process(false)
		card.advance(LibretaEnding.ACCEPT_DELAY_S)
		var hint := card.get_node(^"%Hint") as Label
		for page: int in card._pages.size():
			await _frames(4)
			var paper: Control = card.caption if card.in_scene() else card.card
			assert_true(PICTURE.encloses(paper.get_global_rect()), "page %d, %s: %s" % [page, language, paper.get_global_rect()])
			assert_false(paper.get_global_rect().intersects(hint.get_global_rect()), "clear of what says to press")
			if not card.in_scene():
				# The leaves turn by themselves: everything on them is in sight.
				var written: Array[Node] = card.get_node(^"%LeftLines").get_children() + card.get_node(^"%RightLines").get_children()
				assert_false(written.is_empty())
				for entry: Control in written:
					assert_true(paper.get_global_rect().grow(1.0).encloses(entry.get_global_rect()), "page %d, %s: %s" % [page, language, entry.get_global_rect()])
				assert_eq(card.card_texts().back(), card.texts().back(), "what was written last is there")
			card.skip()
		assert_eq(card.shown_count(), card._pages.size())
		frame.free()


func test_every_scene_has_room_on_the_picture() -> void:
	var frame := _frame(PHONE_WITH_NO_BARS)
	for language: String in ["es", "en"]:
		Habla.set_locale(language)
		for ending: int in EndingScene.IDS:
			var card := ENDING_SCENE.instantiate() as LibretaEnding
			frame.shell.screen.add_child(card)
			card.set_process(false)
			var pages: Array[Dictionary] = EndingScene.pages(ending, GameState.content, language)
			var shown := RunSummary.new()
			shown.ending_id = ending
			shown.ending_pages = pages
			card.play(pages, pages.size(), SummaryScreen.picture_for(shown))
			card.advance(LibretaEnding.ACCEPT_DELAY_S)
			for page: int in pages.size():
				await _frames(2)
				var paper: Control = card.caption if card.in_scene() else card.card
				assert_true(PICTURE.encloses(paper.get_global_rect()), "ending %d page %d, %s" % [ending, page, language])
				if page < pages.size() - 1:
					card.skip()
			card.free()


# --- a computer -----------------------------------------------------------------------------------------

func test_on_a_computer_both_are_the_ones_their_scenes_draw() -> void:
	assert_false(TouchNames.on)
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	assert_true(FingerMenus.knows(screen))
	add_child_autofree(screen)
	screen.show_summary(FullSummary.make(), "Otra vez")
	await _frames(3)
	assert_null(screen.theme)
	assert_eq(screen.panel.size.x, 576.0)
	assert_eq(screen.inset_cap_px, SummaryScreen.INSET_CAP_PX)
	assert_eq(screen.inset.get_parent(), screen.panel.get_child(0))
	assert_eq(screen.pinta_button.get_parent(), screen.home_button.get_parent(), "five buttons in one row")
	var card := ENDING_SCENE.instantiate() as LibretaEnding
	assert_true(FingerMenus.knows(card))
	add_child_autofree(card)
	assert_null(card.theme)
	assert_eq(card.card.get_parent().name, &"Book")

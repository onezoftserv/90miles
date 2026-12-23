extends GutTest
## siempre-a-la-vista: what is closest to win stands over the summary's buttons whatever the list holds, the list
## says nothing that did not change, and a button with something new behind it has the badge. With exactly 1
## player, offline, but for the page of four.

const SUMMARY_SCENE: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const GOAL: String = "Pa' la próxima, un recuerdo: Nudo del pescador. Cruza tres veces en balsa. (2 de 3)"

var perfil_path: String = UserTmp.path("test_siempre_a_la_vista.cfg")
var settings_path: String = UserTmp.path("test_siempre_a_la_vista_settings.cfg")


func before_each() -> void:
	_forget()


func after_each() -> void:
	Habla.set_locale("es")
	_forget()


func _forget() -> void:
	for path: String in [perfil_path, settings_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A run with everything to tell: prizes, points, skills, a full libreta.
func _full() -> RunSummary:
	var made := RunSummary.new()
	made.mile = 52
	made.best_mile_before = 35
	made.islands_reached = 5
	made.days = 4
	made.length_s = 2471.0
	made.experiencia_before = 1
	made.experiencia_after = 2
	made.points_earned = 3
	made.points_banked = 5
	made.carried = "Pesca 1, Construcción 2"
	made.album_seen = 14
	made.album_new = 3
	made.album_total = 41
	made.entries = [_dead("Yuni", 1)] as Array[Dictionary]
	for i: int in 8:
		made.prizes.append(RunPrize.keepsake(Recuerdos.all()[i], false))
	for day: int in 6:
		made.libreta.append({"header": "Día %d · Milla 6" % day, "text": "Aquí hay coco, sombra y un cangrejo que me mira."})
	made.closest = GOAL
	return made


func _dead(who: String, peer: int) -> Dictionary:
	return {"name": who, "dead": true, "cause": &"thirst", "cause_label": "sed", "line": "Una sed más larga que el Período Especial.", "line_id": &"", "peer": peer, "tip": "Cuando avisen que viene agua, ten armao el recogedor."}


func _show(made: RunSummary, solo: bool = true) -> SummaryScreen:
	var screen := SUMMARY_SCENE.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.perfil = Perfil.load_from(perfil_path)
	if solo:
		screen.settings = GameSettings.new(settings_path)
	screen.show_summary(made, "Otra vez", 1)
	return screen


func _assert_in_view(screen: SummaryScreen, about: String) -> void:
	var plate: Rect2 = screen.goal_plate.get_global_rect()
	assert_true(screen.goal_plate.is_visible_in_tree(), about)
	assert_true(VIEW.encloses(screen.panel.get_global_rect()), "%s: the window is whole %s" % [about, screen.panel.get_global_rect()])
	assert_true(screen.panel.get_global_rect().encloses(plate), about)
	assert_true(plate.position.y >= screen.scroll.get_global_rect().end.y, "%s: under the list" % about)
	assert_true(plate.end.y <= screen.restart_button.get_global_rect().position.y, "%s: over the buttons" % about)
	assert_eq(screen.goal.get_visible_line_count(), screen.goal.get_line_count(), "%s: whole" % about)
	assert_gt(screen.scroll.size.y, 90.0, "%s: and the list keeps room" % about)


func test_solo_the_goal_is_in_view_whatever_was_won() -> void:
	var screen := _show(_full())
	await wait_process_frames(4)
	_assert_in_view(screen, "a full page")
	assert_eq(screen.goal.text, GOAL)
	assert_does_not_have(screen.experiencia_lines(), GOAL, "said once")
	screen.scroll.scroll_vertical = 4000
	await wait_process_frames(2)
	_assert_in_view(screen, "and scrolled")


## Every goal the game can name, in both languages, fits in two rows.
func test_every_goal_fits_in_two_rows() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.landings = 1
	perfil.best_island = 6
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var goals: Array[String] = []
		for keepsake: KeepsakeData in Recuerdos.all():
			goals.append(Habla.t(Recuerdos.CLOSEST) % [Habla.field(keepsake, "name"), Recuerdos.hint_text(keepsake, perfil)])
		for id: StringName in Finales.ids():
			goals.append(Habla.t(Recuerdos.UNREAD_ENDING) % Finales.hint(id))
		for isle: Sight in LoVisto.isles():
			goals.append(Habla.t(Recuerdos.UNTRIED_WAY) % LoVisto.mid_sentence(isle.name))
			goals.append(Habla.t(Recuerdos.UNSURE_WAY) % LoVisto.mid_sentence(isle.name))
		var made := _full()
		var screen := _show(made)
		for words: String in goals:
			screen._show_goal(words)
			await wait_process_frames(1)
			assert_lte(screen.goal.get_line_count(), 2, words)
			assert_lte(screen.goal_plate.size.x, screen.scroll.size.x, words)
		screen._show_goal(goals.reduce(func(a: String, b: String) -> String: return a if a.length() > b.length() else b))
		await wait_process_frames(3)
		_assert_in_view(screen, "the longest, %s" % locale)
		screen.queue_free()


func test_four_players_and_a_guests_note_leave_it_in_view() -> void:
	var made := _full()
	made.companions_saved = 2
	made.texts_found = 7
	for peer: int in [2, 3, 4]:
		made.entries.append(_dead("Dayana", peer))
	var screen := _show(made, false)
	screen.show_waiting_for_host()
	await wait_process_frames(4)
	_assert_in_view(screen, "a guest's page")


func test_nothing_left_to_win_no_plate() -> void:
	var made := _full()
	made.closest = ""
	var screen := _show(made)
	await wait_process_frames(2)
	assert_false(screen.goal_plate.visible)


## What did not change is not said again: an ending read before, and a level that was 0 and is 0.
func test_solo_the_list_says_only_what_is_worth_reading() -> void:
	var made := _full()
	made.ending_name = "Solo"
	made.endings_seen = 1
	made.endings_total = 6
	made.experiencia_before = 0
	made.experiencia_after = 0
	made.has_landed = true
	var said: String = "\n".join(SummaryScreen.won_lines(made))
	assert_false("Solo" in said)
	assert_false("Ayuda del mar" in said, said)
	assert_eq(SummaryScreen.won_lines(made).size(), 2, "the points and the skills")
	made.experiencia_before = 3
	made.experiencia_after = 3
	assert_true("Ayuda del mar: 3" in "\n".join(SummaryScreen.won_lines(made)), "a level that helps is said")
	made.experiencia_before = 2
	made.experiencia_after = 0
	assert_true("Ayuda del mar: 0 (antes 2)" in "\n".join(SummaryScreen.won_lines(made)), "and one that was lost")


func test_with_nothing_to_say_the_heading_goes_too() -> void:
	var made := RunSummary.new()
	made.entries = [_dead("Yuni", 1)] as Array[Dictionary]
	made.experiencia_before = 0
	made.experiencia_after = 0
	made.points_useful = false
	var screen := _show(made, false)
	assert_eq(screen.experiencia_lines(), [] as Array[String])
	assert_false((screen._rows.get_node(NodePath(SummaryScreen.EXPERIENCIA_BOX)) as Control).visible)
	screen.settings = GameSettings.new(settings_path)
	assert_true((screen._rows.get_node(NodePath(SummaryScreen.EXPERIENCIA_BOX)) as Control).visible, "with an oficio to say it is back")


func test_solo_recuerdos_has_the_badge_until_it_has_been_looked_at() -> void:
	var perfil := Perfil.load_from(perfil_path)
	var screen := _show(_full())
	assert_false(NewBadge.is_on(screen.recuerdos_button), "nothing new")
	perfil = screen.perfil
	perfil.keepsakes.append("foto_familia")
	perfil.mark_unseen("foto_familia")
	screen.show_summary(_full(), "Otra vez", 1)
	assert_true(NewBadge.is_on(screen.recuerdos_button), "a keepsake not looked at")
	screen.show_all_prizes()
	screen.clock = func() -> float: return 1000000.0
	screen.open_recuerdos()
	screen.recuerdos.back_requested.emit()
	assert_false(NewBadge.is_on(screen.recuerdos_button), "looked at")


func test_solo_points_that_buy_something_are_something_new() -> void:
	var perfil := Perfil.load_from(perfil_path)
	assert_false(Puntos.can_spend(perfil))
	perfil.puntos = 12
	assert_true(Puntos.can_spend(perfil))
	for boost: StringName in Puntos.tuning().boosts:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	assert_true(Puntos.can_spend(perfil), "the raft's page has just opened")
	perfil.raft_wares.append("bolsa")
	assert_false(Puntos.can_spend(perfil), "and what it sells calls nobody back every run")


func test_solo_an_oficio_and_a_look_won_have_the_badge_until_their_window_opens() -> void:
	var made := _full()
	made.prizes = [RunPrize.look(LookPart.new())] as Array[RunPrize]
	var oficio := RunPrize.new()
	oficio.kind = RunPrize.Kind.OFICIO
	oficio.id = &"el_recomendado"
	made.prizes.append(oficio)
	var screen := _show(made)
	assert_true(NewBadge.is_on(screen.oficio_button))
	assert_true(NewBadge.is_on(screen.pinta_button))
	screen.show_all_prizes()
	screen.clock = func() -> float: return 1000000.0
	screen.open_oficio()
	(screen.window as OficioScreen).closed.emit()
	assert_false(NewBadge.is_on(screen.oficio_button))
	assert_true(NewBadge.is_on(screen.pinta_button))
	screen.open_pinta()
	(screen.window as PintaScreen).closed.emit()
	assert_false(NewBadge.is_on(screen.pinta_button))

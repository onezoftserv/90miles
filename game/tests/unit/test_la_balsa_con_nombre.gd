extends GutTest
## la-balsa-con-nombre: the names and the things to fly that points buy for the raft once every boost is bought,
## the page that sells them, and what the run says of a raft with a name. Everything here is exactly one player,
## offline; host and guest are in test_la_balsa_con_nombre_net.gd.

const PAGE_SCENE: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/shell/lobby_screen.tscn")

var settings_path: String = UserTmp.path("test_la_balsa_con_nombre.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	Habla.set_locale("es")
	TouchNames.on = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	get_tree().paused = false


# A profile with every boost bought and `points` in the bank.
func _veteran(points: int) -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	for boost: StringName in Puntos.tuning().boosts:
		perfil.boost_ranks[String(boost)] = Puntos.tuning().max_rank[boost]
	perfil.puntos = points
	perfil.save()
	return perfil


func _name(at: int = 0) -> RaftWare:
	return LaBalsa.wares().names[at]


func _flag(at: int = 0) -> RaftWare:
	return LaBalsa.wares().flags[at]


func _page(perfil: Perfil) -> RecuerdosScreen:
	var page := PAGE_SCENE.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	return page


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	return shell


func _solo_run() -> GameShell:
	var shell := _shell()
	(shell.screen as TitleScreen).solo_requested.emit()
	return shell


# --- the list ----------------------------------------------------------------------------------------

func test_the_list_is_whole_and_short_enough() -> void:
	assert_eq(LaBalsa.wares().problems(), PackedStringArray())
	assert_gte(LaBalsa.wares().names.size(), 12)
	assert_gte(LaBalsa.wares().flags.size(), 6)
	for ware: RaftWare in LaBalsa.wares().names:
		assert_lte(ware.name_es.length(), LaBalsa.MAX_NAME, ware.name_es)
		assert_eq(ware.name_en, ware.name_es, "a name is painted once, in Spanish")
	for ware: RaftWare in LaBalsa.wares().flags:
		assert_true(RaftFlagsLook.art().has_animation(ware.look), "%s is drawn" % ware.look)
	var drawn: PackedStringArray = RaftFlagsLook.art().get_animation_names()
	assert_eq(Array(drawn).filter(func(look: String) -> bool: return look != "default").size(), LaBalsa.wares().flags.size(), "and nothing is drawn that is not sold")


func test_the_longest_raft_is_past_the_last_number() -> void:
	var record := RunRecord.new()
	LaBalsa.call_raft(record, String(_name().id))
	for i: int in 20:
		LaBalsa.count_built(record)
	assert_eq(LaBalsa.name_in(record), _name().name_es + " X", "it stops counting, and says something")


# --- what points buy ---------------------------------------------------------------------------------

func test_solo_the_boosts_come_first() -> void:
	var perfil := _veteran(12)
	perfil.boost_ranks.erase(String(Puntos.tuning().boosts[0]))
	assert_false(RaftShop.is_open(perfil))
	assert_false(RaftShop.press(perfil, _name().id), "a point never has to choose between a joke and a rope")
	assert_eq(perfil.puntos, 12)
	assert_true(perfil.raft_wares.is_empty())
	assert_false(RaftShop.can_start(perfil))
	assert_false(RaftShop.is_open(null))
	assert_false(RaftShop.press(null, _name().id))


func test_solo_buying_putting_on_and_taking_off() -> void:
	var perfil := _veteran(_name().cost + _name(1).cost)
	assert_true(RaftShop.can_start(perfil))
	assert_true(RaftShop.press(perfil, _name().id))
	assert_eq(perfil.puntos, _name(1).cost)
	assert_true(RaftShop.is_on(perfil, _name().id), "bought is on")
	assert_false(RaftShop.can_start(perfil), "the page is no longer news")
	assert_true(RaftShop.press(perfil, _name(1).id))
	assert_eq(RaftShop.painted_by(perfil), String(_name(1).id), "one name at a time")
	assert_true(RaftShop.owns(perfil, _name().id), "the first is kept")
	assert_true(RaftShop.press(perfil, _name().id), "and goes back on for nothing")
	assert_eq(perfil.puntos, 0)
	assert_true(RaftShop.press(perfil, _name().id))
	assert_eq(RaftShop.painted_by(perfil), "", "pressed again, it comes off")
	assert_false(RaftShop.press(perfil, _flag().id), "nothing left to pay with")
	assert_false(RaftShop.press(perfil, &"no_such_thing"))
	var kept := Perfil.load_from(perfil_path)
	assert_eq(kept.raft_wares, perfil.raft_wares, "saved at once")
	assert_eq(kept.raft_name, "")
	assert_eq(kept.puntos, 0)


func test_solo_the_page_stays_open_when_a_boost_is_given_back() -> void:
	var perfil := _veteran(_name().cost)
	RaftShop.press(perfil, _name().id)
	assert_true(Puntos.refund(perfil, Puntos.tuning().boosts[0]))
	assert_true(RaftShop.is_open(perfil))
	assert_eq(RaftShop.painted_by(perfil), String(_name().id))


func test_solo_a_boost_given_back_pays_for_the_first_name() -> void:
	var perfil := _veteran(0)
	while perfil.puntos < _name().cost:
		assert_true(Puntos.refund(perfil, Puntos.tuning().boosts.filter(func(boost: StringName) -> bool: return Puntos.rank(perfil, boost) > 0)[0]))
	assert_true(RaftShop.is_open(Perfil.load_from(perfil_path)), "a page once open stays open")
	assert_true(RaftShop.press(perfil, _name().id))
	var newcomer := Perfil.new()
	newcomer.path = perfil_path + "_new"
	newcomer.boost_ranks[String(Puntos.tuning().boosts[0])] = 1
	RaftShop.stay_open(newcomer)
	assert_false(RaftShop.is_open(newcomer), "one that was shut stays shut")


func test_two_windows_add_up_what_they_bought() -> void:
	var perfil := _veteran(_name().cost + _flag().cost)
	var other := Perfil.load_from(perfil_path)
	assert_true(RaftShop.press(perfil, _name().id))
	assert_true(RaftShop.press(other, _flag().id))
	var kept := Perfil.load_from(perfil_path)
	assert_true(RaftShop.owns(kept, _name().id) and RaftShop.owns(kept, _flag().id))
	assert_eq(kept.puntos, 0, "each was paid once")
	assert_eq(RaftShop.painted_by(kept), String(_name().id), "the second window did not take the name off")
	assert_eq(RaftShop.flown_by(kept), String(_flag().id))


func test_a_hand_edited_profile_paints_nothing_it_does_not_own() -> void:
	var perfil := _veteran(0)
	perfil.raft_wares = PackedStringArray([String(_flag().id), "x"])
	perfil.raft_name = String(_name().id)
	perfil.raft_flag = "x"
	assert_eq(RaftShop.painted_by(perfil), "")
	assert_eq(RaftShop.flown_by(perfil), "")
	assert_true(RaftShop.press(perfil, _flag().id))
	assert_eq(RaftShop.flown_by(perfil), String(_flag().id))


# --- the look string ---------------------------------------------------------------------------------

func test_what_flies_goes_with_the_look() -> void:
	var flag: String = String(_flag().id)
	var look: String = Pinta.make(&"body_woman", 1, &"hair_3")
	var both: String = Pinta.with_flag(look, flag)
	assert_eq(both, look + ":" + flag)
	assert_eq(Pinta.checked(both), both)
	assert_eq(Pinta.look_of(both), look)
	assert_eq(Pinta.flag_of(both), flag)
	assert_eq(Pinta.body_of(both), &"body_woman")
	assert_eq(Pinta.hair_of(both), &"hair_3")
	assert_eq(Pinta.with_flag(both, ""), look, "taken off")
	assert_eq(Pinta.checked(look + ":nothing_sold"), look, "what is not on the list is dropped, the look stays")
	var alone: String = Pinta.with_flag("", flag)
	assert_eq(alone, ":::" + flag)
	assert_eq(Pinta.checked(alone), alone)
	assert_eq(Pinta.look_of(alone), "", "the slot's own look")
	assert_eq(Pinta.flag_of(alone), flag)
	assert_eq(Pinta.checked("a:b:c:d:e"), "")
	assert_eq(Pinta.checked("x".repeat(500)), "")
	for ware: RaftWare in LaBalsa.wares().flags:
		for hair: StringName in Pinta.HAIRS:
			assert_lte(Pinta.with_flag(Pinta.make(&"body_woman", 2, hair), String(ware.id)).length(), Pinta.MAX_LENGTH)


func test_a_look_with_a_flag_is_the_same_figure() -> void:
	var base: PlayerLookData = BodyArt.standard().look_for_slot(1)
	var look: String = Pinta.make(&"body_woman", 1, &"hair_3")
	assert_eq(Pinta.apply(base, Pinta.with_flag(look, String(_flag().id))).id, Pinta.apply(base, look).id, "one set of frames for both")
	assert_same(Pinta.apply(base, Pinta.with_flag("", String(_flag().id))), base, "no look picked, the slot's own")


# --- the page ----------------------------------------------------------------------------------------

func test_solo_the_page_sells_and_shows_the_raft() -> void:
	var perfil := _veteran(_name().cost + 1)
	var page := _page(perfil)
	assert_true(NewBadge.is_on(page.raft_button), "it has just opened")
	assert_string_contains(page.points.text, "balsa")
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	await wait_process_frames(2)
	assert_false(NewBadge.is_on(page.raft_button))
	assert_true(page.raft_page.visible)
	assert_false(page.seen_page.visible)
	assert_eq(page.heading.text, RecuerdosScreen.RAFT_HEADING)
	var rows: Array[Button] = page.raft_page.buttons()
	assert_eq(rows.size(), LaBalsa.wares().all().size())
	assert_true(rows[0].has_focus())
	assert_eq(page.raft_page.preview.raft_name, _name().name_es, "the row in focus is on the raft")
	assert_eq(page.raft_page.words.text, _name().line_es)
	assert_eq(page.raft_page.hint.text, BalsaPage.COST % _name().cost)
	rows[0].pressed.emit()
	assert_true(RaftShop.is_on(perfil, _name().id))
	assert_eq(page.raft_page.hint.text, BalsaPage.ON)
	assert_not_null(rows[0].icon, "a check box now")
	assert_string_contains(page.raft_page.points.text, "1")
	rows[LaBalsa.wares().names.size()].grab_focus()
	assert_eq(page.raft_page.preview.raft_name, _name().name_es, "the name on the raft stays beside what is looked at")
	assert_eq(page.raft_page.preview.flown(), _flag().look)
	assert_eq(page.raft_page.hint.text, BalsaPage.COST_SHORT % [_flag().cost, _flag().cost - 1])
	rows[LaBalsa.wares().names.size()].pressed.emit()
	assert_false(RaftShop.owns(perfil, _flag().id))
	page.show_side(RecuerdosScreen.PageSide.KEEPSAKES)
	assert_false(NewBadge.is_on(page.raft_button), "something was bought: no longer news")
	assert_false(page.raft_page.visible)


func test_solo_before_the_boosts_the_page_is_only_for_reading() -> void:
	var perfil := Perfil.load_from(perfil_path)
	perfil.puntos = 12
	var page := _page(perfil)
	assert_false(NewBadge.is_on(page.raft_button))
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	await wait_process_frames(2)
	assert_eq(page.note.text, BalsaPage.NOTE_CLOSED)
	for row: Button in page.raft_page.buttons():
		assert_eq(row.theme_type_variation, RecuerdosScreen.LOCKED_LOOK)
	page.raft_page.buttons()[0].pressed.emit()
	assert_eq(perfil.puntos, 12)
	assert_eq(page.raft_page.hint.text, BalsaPage.COST_CLOSED % _name().cost)


func test_solo_with_everything_bought() -> void:
	var perfil := _veteran(5)
	for ware: RaftWare in LaBalsa.wares().all():
		perfil.raft_wares.append(String(ware.id))
	var page := _page(perfil)
	assert_eq(page.points.text, RecuerdosScreen.POINTS_DONE % 5)
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	assert_eq(page.note.text, BalsaPage.NOTE_ALL)


func test_solo_the_last_thing_bought_is_told_at_once() -> void:
	var perfil := _veteran(_flag().cost)
	for ware: RaftWare in LaBalsa.wares().all():
		if ware != _flag():
			perfil.raft_wares.append(String(ware.id))
	var page := _page(perfil)
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	await wait_process_frames(2)
	assert_eq(page.note.text, BalsaPage.NOTE)
	watch_signals(page)
	page.raft_page.buttons()[LaBalsa.wares().names.size()].pressed.emit()
	assert_eq(page.note.text, BalsaPage.NOTE_ALL)
	assert_signal_emit_count(page, "raft_changed", 1)


func test_the_page_opens_on_what_the_raft_has_however_far_down() -> void:
	for on: RaftWare in [LaBalsa.wares().names[-1], LaBalsa.wares().flags[-1]] as Array[RaftWare]:
		var perfil := _veteran(on.cost)
		perfil.raft_wares.clear()
		perfil.raft_name = ""
		perfil.save()
		assert_true(RaftShop.press(perfil, on.id))
		var page := _page(perfil)
		page.raft_button.grab_focus()
		await wait_process_frames(2)
		# As a player presses it: before the frame's own signal, and on a screen faster than the physics.
		var ticks: int = Engine.physics_ticks_per_second
		Engine.physics_ticks_per_second = 2
		for down: bool in [true, false]:
			var press := InputEventAction.new()
			press.action = &"ui_accept"
			press.pressed = down
			Input.parse_input_event(press)
		await wait_process_frames(6)
		Engine.physics_ticks_per_second = ticks
		var row: Button = page.raft_page.buttons()[page.raft_page.wares.find(on)]
		assert_true(row.has_focus(), on.name_es)
		assert_true(page.raft_page.scroll.get_global_rect().encloses(row.get_global_rect()), "%s at %s" % [on.name_es, row.get_global_rect()])


func test_solo_on_a_phone_the_first_tap_reads_and_the_second_buys() -> void:
	TouchNames.on = true
	var perfil := _veteran(_name().cost + _name(1).cost)
	var page := _page(perfil)
	page.show_side(RecuerdosScreen.PageSide.RAFT)
	await wait_process_frames(2)
	var rows: Array[Button] = page.raft_page.buttons()
	rows[0].pressed.emit()
	assert_false(RaftShop.owns(perfil, _name().id))
	assert_eq(page.raft_page.hint.text, BalsaPage.COST_AGAIN % _name().cost)
	rows[1].pressed.emit()
	assert_false(RaftShop.owns(perfil, _name(1).id), "a tap on another row reads that one")
	rows[0].pressed.emit()
	assert_false(RaftShop.owns(perfil, _name().id), "and starts again")
	rows[0].pressed.emit()
	assert_true(RaftShop.is_on(perfil, _name().id))
	rows[0].pressed.emit()
	assert_false(RaftShop.is_on(perfil, _name().id), "what is bought comes off with one")
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		page.raft_page.show_profile(perfil)
		await wait_process_frames(1)
		page.raft_page.buttons()[1].pressed.emit()
		await wait_process_frames(1)
		assert_false(RaftShop.owns(perfil, _name(1).id))
		assert_string_contains(page.raft_page.hint.text, str(_name(1).cost))
		assert_lte(page.raft_page.hint.get_global_rect().end.y, page.note.get_global_rect().position.y + 1.0, locale)


func test_every_row_and_word_fits_in_both_languages() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var page := _page(_veteran(12))
		page.show_side(RecuerdosScreen.PageSide.RAFT)
		await wait_process_frames(2)
		var screen := Rect2(Vector2.ZERO, page.get_viewport_rect().size)
		for i: int in page.raft_page.buttons().size():
			var row: Button = page.raft_page.buttons()[i]
			var room: float = row.size.x - row.get_theme_stylebox(&"normal").get_minimum_size().x - 20.0
			assert_lte(row.get_theme_font(&"font").get_string_size(row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, row.get_theme_font_size(&"font_size")).x, room, "%s: %s with its check box" % [locale, row.text])
			row.grab_focus()
			await wait_process_frames(1)
			for part: Control in [page.raft_page.title, page.raft_page.words, page.raft_page.hint, page.note, page.back_button]:
				assert_true(screen.encloses(part.get_global_rect()), "%s: %s at %s" % [locale, row.text, part.get_global_rect()])
			assert_lte(page.raft_page.hint.get_global_rect().end.y, page.note.get_global_rect().position.y + 1.0, "%s: %s" % [locale, row.text])
	Habla.set_locale("es")


# --- the run -----------------------------------------------------------------------------------------

func test_solo_the_raft_has_its_name_from_the_beach_to_the_summary() -> void:
	var perfil := _veteran(_name().cost + _flag().cost)
	RaftShop.press(perfil, _name().id)
	RaftShop.press(perfil, _flag().id)
	var shell := _solo_run()
	var session: CoopSession = shell.session
	var called: String = _name().name_es
	assert_eq(LaBalsa.name_in(session.run_record), called)
	assert_eq(Pinta.flag_of(session.body(1).pinta), String(_flag().id))
	assert_false(session.run_record.flags.has(StringName(LaBalsa.BUILT_FLAG % 1)), "nothing built yet")
	assert_eq(RunSummary.collect(session, 1, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines).raft_name, "", "a run with no raft built has none to tell of")
	LaBalsa.count_built(session.run_record)
	assert_eq(LaBalsa.name_in(session.run_record), called, "the first needs no number")
	LaBalsa.count_built(session.run_record)
	assert_eq(LaBalsa.name_in(session.run_record), called + " II")
	assert_eq(LaBalsa.name_in(session.run_record, 1), called, "the one left behind")
	var made := RunSummary.collect(session, 2, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.raft_name, called + " II")
	made.mile = 30
	assert_string_starts_with(JourneyStrip.words_for(made), called + " II")


func test_solo_with_no_name_everything_reads_as_before() -> void:
	_veteran(3)
	var shell := _solo_run()
	assert_eq(LaBalsa.name_in(shell.session.run_record), "")
	assert_eq(shell.session.body(1).pinta, "", "no look picked and nothing flies")
	assert_eq(LaBalsa.built_line(shell.session.run_record, "es"), "")
	var made := RunSummary.collect(shell.session, 1, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.raft_name, "")
	assert_eq(LaBalsa.name_in(null), "")


func test_solo_the_summary_says_what_the_points_are_for_now() -> void:
	var perfil := _veteran(4)
	var made := RunSummary.new()
	made.points_banked = 4
	made.count_points_left(perfil)
	assert_true(made.points_open_raft)
	assert_true(made.points_useful)
	RaftShop.press(perfil, _name().id)
	made.count_points_left(perfil)
	assert_false(made.points_open_raft, "bought: said once is enough")
	assert_true(made.points_spent)
	for ware: RaftWare in LaBalsa.wares().all():
		if not RaftShop.owns(perfil, ware.id):
			perfil.raft_wares.append(String(ware.id))
	assert_false(Puntos.anything_left(perfil))


# --- the words ---------------------------------------------------------------------------------------

func test_every_line_with_a_name_fits_its_row() -> void:
	var words := HudText.load_default()
	var crossing := load("res://resources/crossing_text.tres") as CrossingText
	for ware: RaftWare in LaBalsa.wares().names:
		var called: String = ware.name_es + " VIII"
		for locale: String in ["es", "en"]:
			assert_lte(HudStyle.text_px(HudText.pick(crossing.broke_named, locale) % [called, 2]), EffectLine.MAX_PX, "%s breaks, %s" % [called, locale])
			assert_lte(HudStyle.text_px(HudText.pick(crossing.broke_named_no_wood, locale) % [called, 2]), EffectLine.MAX_PX, "%s breaks with no wood, %s" % [called, locale])
			assert_lte(HudStyle.text_px(HudText.pick(crossing.refloated_named, locale) % called), EffectLine.MAX_PX, "%s floats, %s" % [called, locale])
			assert_lte(HudStyle.text_px(words.line(LaBalsa.BUILT_LINE, locale) % called), EffectLine.MAX_PX, "%s is built, %s" % [called, locale])


func test_solo_at_sea_a_raft_keeps_the_number_it_left_with() -> void:
	var perfil := _veteran(_name().cost)
	RaftShop.press(perfil, _name().id)
	var shell := _solo_run()
	var record: RunRecord = shell.session.run_record
	var raft: Raft = _built(shell)
	# At night, with the patrol boats sent away: one in sight refuses the launch.
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for boat: Creature in LaunchSight.boats_of(shell.session):
		boat.set_physics_process(false)
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
		boat.state_id = PatrolRoute.State.AWAY
	shell.session.body(1).global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	if shell.crossings.is_empty():
		return
	var crossing: Crossing = shell.crossings[0]
	var hud := crossing.get_node(^"Hud") as CrossingHud
	# Changed 2026-12-23 (a-bordo-no): alone and with no wood, the line says that it is missing.
	var broke: String = HudText.pick(hud.text.broke_named_no_wood, "es") % [_name().name_es, crossing.tuning.refloat_count]
	hud._broke_line_until_s = crossing.elapsed_s + 5.0
	assert_eq(hud.current_line("es"), broke)
	LaBalsa.count_built(record)
	assert_eq(hud.current_line("es"), broke, "those ashore built the second")
	hud._broke_line_until_s = 0.0
	hud._refloated_line_until_s = crossing.elapsed_s + 5.0
	assert_eq(hud.current_line("en"), HudText.pick(hud.text.refloated_named, "en") % _name().name_es)


func test_the_lobby_heading_names_the_raft() -> void:
	var lobby := LOBBY_SCENE.instantiate() as LobbyScreen
	add_child_autofree(lobby)
	lobby.show_roster({1: "Yuni", 2: "Papo", 3: "Cachita", 4: "El Primo"} as Dictionary[int, String], 1)
	await wait_process_frames(2)
	for ware: RaftWare in LaBalsa.wares().names:
		lobby.raft_name = ware.name_es + " III"
		await wait_process_frames(1)
		assert_string_contains(lobby.heading.text, ware.name_es + " III (4/4)")
		assert_true(Rect2(Vector2.ZERO, lobby.get_viewport_rect().size).encloses(lobby.heading.get_global_rect()), ware.name_es)
	lobby.raft_name = ""
	assert_eq(lobby.heading.text, LobbyScreen.HEADING_COUNT % [4, 4])


func test_each_figure_in_the_lobby_has_what_it_flies() -> void:
	var crew := LobbyCrew.new()
	add_child_autofree(crew)
	var flag: String = String(_flag().id)
	crew.show_crew([[0, Pinta.with_flag("", flag)], [1, ""], [], []] as Array[Array])
	assert_eq(crew.figures().size(), 2)
	assert_eq(crew.poles().size(), 1)
	assert_eq(crew.poles()[0].animation, _flag().look)
	crew.show_crew([[0, ""], [1, ""], [], []] as Array[Array])
	assert_eq(crew.poles().size(), 0)


# --- on the raft -------------------------------------------------------------------------------------

# The sandbar's raft built at once, as if the player had built it.
func _built(shell: GameShell) -> Raft:
	var site := shell.session.get_node(^"RaftSite") as BuildSite
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	site.work(1.0)
	return shell.session.get_node_or_null(^"Raft") as Raft


func test_solo_the_built_raft_says_its_name_and_flies_the_thing() -> void:
	var perfil := _veteran(_name().cost + _flag().cost)
	RaftShop.press(perfil, _name().id)
	RaftShop.press(perfil, _flag().id)
	var shell := _solo_run()
	var raft: Raft = _built(shell)
	assert_not_null(raft)
	if raft == null:
		return
	assert_eq(LaBalsa.number(shell.session.run_record), 1, "the first raft of the run")
	assert_string_contains(raft.interactable.prompt_target(shell.session.body(1), "es"), _name().name_es)
	assert_string_contains(raft.work_point.prompt_target(shell.session.body(1), "es"), _name().name_es)
	var look := raft.get_node(NodePath(RaftFittingsLook.NODE_NAME)) as RaftFittingsLook
	var flags := look.get_node(NodePath(RaftFlagsLook.NODE_NAME)) as RaftFlagsLook
	flags.step()
	assert_eq(flags.shown()[0], _flag().look, "on the corner of the first look slot")
	assert_eq(flags.get_child_count(), 1, "nobody else, no other pole")
	raft.fittings.append(&"raft_toldo")
	look.step()
	for piece: Node in look.get_children():
		assert_lte(piece.get_index(), flags.get_index(), "the poles are in front of the tarp")


func test_every_pole_stands_on_the_deck_and_clear_of_the_others() -> void:
	var frames: SpriteFrames = StructureArtData.standard().raft
	for i: int in RaftFlagsLook.SPOTS.size():
		var foot: Vector2 = RaftFlagsLook.SPOTS[i]
		# Whole, worn and about to break: it flies until the raft goes down.
		for state: StringName in [&"whole", &"worn", &"breaking"] as Array[StringName]:
			var picture: Image = frames.get_frame_texture(state, 0).get_image()
			for beside: float in [0.0, 1.0]:
				var at := Vector2i(foot + Vector2(beside, 0.0) + Vector2(picture.get_size()) / 2.0)
				assert_true(Rect2i(Vector2i.ZERO, picture.get_size()).has_point(at) and picture.get_pixelv(at).a > 0.0, "%s: pole %d has something under it" % [state, i])
		for other: Vector2 in RaftFlagsLook.SPOTS.slice(i + 1):
			assert_gte(foot.distance_to(other), 12.0)
		assert_gte(foot.distance_to(Vector2(14.0, -10.0)), 8.0, "room for what v2 lashes at the bow")


func test_four_players_have_a_corner_each() -> void:
	var look := RaftFlagsLook.create()
	add_child_autofree(look)
	look.held = true
	look.fly([&"jabita", &"", &"media", &"no_such_look"] as Array[StringName])
	assert_eq(look.get_child_count(), 2, "nothing flies where nobody has anything")
	assert_eq((look.get_child(0) as Node2D).position, RaftFlagsLook.SPOTS[0])
	assert_eq((look.get_child(1) as Node2D).position, RaftFlagsLook.SPOTS[2])
	look.fly([] as Array[StringName])
	assert_eq(look.get_child_count(), 0)

extends GutTest
## con-ojos-frescos with exactly 1 player, offline (no hosting, no port, no second peer), through the real shell:
## no word of the HUD is clipped, what a paper or an open list would cut in two goes whole and comes back, the
## windows of the menus stand alone, and nothing of the friends' signs is there. One case seats a friend beside
## the player: their name gives way to the prompt.

const DAYANA: int = 5

var rig: PeopleRig = PeopleRig.new(self, "test_con_ojos_frescos_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _run() -> GameShell:
	var shell := rig.shell()
	await wait_process_frames(3)
	LibretaKeeper.of(shell.session).card.clear()
	await wait_process_frames(2)
	return shell


func test_solo_no_word_of_the_hud_is_clipped() -> void:
	var shell := await _run()
	for node: Node in shell.hud.find_children("*", "Label", true, false):
		assert_false((node as Label).clip_text, String(shell.hud.get_path_to(node)))


func test_solo_the_night_sky_cuts_nothing_of_the_top() -> void:
	var shell := await _run()
	shell.session.body(1).inventory.add(&"brujula_rota", 1)
	await wait_process_frames(2)
	var hud := shell.hud
	var tide := hud.get_node(NodePath(TideMark.NAME)) as TideMark
	assert_true(tide.visible and hud.needle.visible and hud.journey_row.visible, "all three on show")
	var sky := SkyPanel.new()
	hud.add_child(sky)
	sky.show_sky(PolarisSky.make(LeccionTuning.standard(), 4242, 17), 210.0, LeccionTuning.SkyMode.CHARTS, shell.session.body(1), 48.0)
	await wait_process_frames(3)
	assert_true(sky.is_showing())
	for piece: Control in [tide, hud.needle, hud.journey_row]:
		assert_false(piece.is_visible_in_tree() and piece.get_global_rect().intersects(sky.card_rect()), "%s is not cut by the sky" % piece.name)
	assert_false(hud.journey_row.visible)
	sky.close()
	await wait_process_frames(3)
	assert_true(tide.visible and hud.needle.visible and hud.journey_row.visible, "and all three back")
	sky.queue_free()


func test_solo_a_note_that_reaches_the_compass_hides_it_and_it_turns_on() -> void:
	var shell := await _run()
	shell.session.body(1).inventory.add(&"brujula_rota", 1)
	var needle := shell.hud.needle
	await wait_process_frames(2)
	assert_true(needle.visible)
	needle.covered = func(_rect: Rect2) -> bool: return true
	needle.step(0.1)
	assert_false(needle.visible)
	var before: float = needle.angle_rad
	needle.spinning = true
	needle.step(0.1)
	if needle.spinning:
		assert_ne(needle.angle_rad, before, "it goes on turning under the paper")
	needle.covered = shell.hud.under_paper
	needle.step(0.0)
	assert_true(needle.visible)


func test_solo_an_open_list_cuts_neither_the_raft_nor_a_badge() -> void:
	var shell := await _run()
	var hud := shell.hud
	hud.raft_chip.position = CraftList.window().position
	hud.raft_chip.size = Vector2(132.0, 22.0)
	var row := CompanionBadge.new()
	hud.companion_badges.add_child(row)
	hud.companion_badges._badges.append(row)
	row.position = CraftList.window().position + Vector2(0.0, 24.0)
	row.size = Vector2(132.0, 24.0)
	hud.companion_badges.hide_under([CraftList.window()] as Array[Rect2])
	assert_eq(row.modulate.a, 0.0)
	assert_eq(row.position, CraftList.window().position + Vector2(0.0, 24.0), "its place stays")
	hud.companion_badges.hide_under([] as Array[Rect2])
	assert_eq(row.modulate.a, 1.0, "back when the list closes")


func test_solo_the_raft_is_hidden_with_the_rest_while_a_scene_is_staged() -> void:
	var shell := await _run()
	var hud := shell.hud
	hud.refresh_raft("es")
	assert_eq(hud.raft_chip.modulate.a, 1.0)
	hud.set_staged(true)
	hud.refresh_raft("es")
	assert_true(hud.is_staged_hidden(hud.raft_chip), "a frame later it is hidden still")
	hud.set_staged(false)
	hud.refresh_raft("es")
	assert_eq(hud.raft_chip.modulate.a, 1.0)


func test_solo_the_signs_keep_clear_of_the_dominoes_window() -> void:
	var shell := await _run()
	var overlay := RestOverlay.new()
	overlay.session = shell.session
	shell.add_child(overlay)
	overlay._table.position = Vector2(200.0, 60.0)
	overlay._table.size = Vector2(240.0, 50.0)
	overlay._table.visible = false
	assert_false(shell.hud.panel_rects().has(overlay.table_rect()))
	overlay._table.visible = true
	assert_true(shell.hud.panel_rects().has(overlay.table_rect()))
	overlay.queue_free()


func test_solo_no_half_row_at_the_head_or_the_foot_of_the_libreta() -> void:
	var shell := await _run()
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		var page := (load("res://scenes/shell/libreta_page.tscn") as PackedScene).instantiate() as LibretaPage
		add_child(page)
		page.bind(shell.session, shell.hud)
		await wait_process_frames(3)
		for i: int in 40:
			page._lines.add_child(page._label("Página %d: qué güira, ¡ay, Ñico!" % i, true))
		await wait_process_frames(3)
		assert_true(page.more_below())
		var shared: float = 0.0 if Letra.is_large() else LibretaPage.TAIL_PX
		var cut: int = 0
		for at: int in [0, 7, 13, 20, 26, 41]:
			page.scroll.scroll_vertical = at
			await wait_process_frames(3)
			var view: Rect2 = page.scroll.get_global_rect()
			for row: Rect2 in page._rows_written():
				if row.position.y < view.position.y and row.end.y - shared > view.position.y and at > 0:
					cut += 1
					assert_true(page.head_cover.visible and page.head_cover.get_global_rect().end.y >= row.end.y - shared, "%d: the head's row is covered" % at)
				elif row.position.y + shared < view.end.y and row.end.y > view.end.y:
					cut += 1
					assert_true(page.cut_cover.visible and page.cut_cover.global_position.y <= row.position.y + shared, "%d: the foot's row is covered" % at)
				elif row.position.y >= view.position.y and row.end.y <= view.end.y:
					assert_false(page.head_cover.visible and page.head_cover.get_global_rect().end.y > row.position.y + LibretaPage.ACCENT_PX, "%d: a whole row is not" % at)
					assert_false(page.cut_cover.visible and page.cut_cover.global_position.y < row.end.y - shared, "%d: nor its tails" % at)
		assert_gt(cut, 3, "rows were cut at these places")
		page.queue_free()
	Letra.size = Letra.Size.NORMAL


func test_solo_what_stands_under_the_goal_keeps_a_clear_pixel() -> void:
	var shell := await _run()
	var goal := shell.hud.objective_row as Control
	assert_true(goal.is_visible_in_tree())
	var kept: Array[Rect2] = shell.hud.panel_rects().filter(func(rect: Rect2) -> bool: return rect.position == goal.get_global_rect().position)
	assert_eq(kept.size(), 1)
	assert_eq(kept[0].end.y, goal.get_global_rect().end.y + 2.0, "the row drawn under its rect, and a pixel")


func test_solo_the_windows_of_the_settings_stand_alone() -> void:
	var screen := (load("res://scenes/shell/settings_screen.tscn") as PackedScene).instantiate() as SettingsScreen
	add_child_autofree(screen)
	screen.bind(GameSettings.new())
	screen.open_pinta()
	assert_false(screen.panel.is_visible_in_tree(), "nothing of the settings round the window")
	screen._on_pinta_closed()
	assert_true(screen.panel.is_visible_in_tree())
	assert_true(screen.pinta_button.has_focus(), "with the focus where it was")


func test_solo_the_oficio_window_has_the_sea_to_itself() -> void:
	var shell := (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = rig.settings_path
	add_child_autofree(shell)
	var title := shell.screen as TitleScreen
	if title.name_prompt == null:
		title.ask_name(GameSettings.new(rig.settings_path))
	assert_false(title.buttons()[0].is_visible_in_tree(), "nor round the window that asks the name")
	assert_true(title.logo.is_visible_in_tree(), "the game's name stays over a small one")
	title.name_prompt.skip()
	assert_true(title.buttons()[0].is_visible_in_tree())
	title._open_question(&"Solo")
	assert_false(title.buttons()[0].is_visible_in_tree(), "nor round a question")
	title._close_question(&"Solo")
	assert_true(title.buttons()[0].is_visible_in_tree())
	title.ask_solo()
	await wait_process_frames(2)
	assert_false(title.buttons()[0].is_visible_in_tree(), "no stub of a button at its side")
	assert_false(title.version.is_visible_in_tree())
	title.oficio_screen.closed.emit()
	await wait_process_frames(2)
	assert_true(title.buttons()[0].is_visible_in_tree())


func test_the_question_that_closes_the_lobby_stands_alone() -> void:
	var lobby := (load("res://scenes/shell/lobby_screen.tscn") as PackedScene).instantiate() as LobbyScreen
	add_child_autofree(lobby)
	lobby.ask_close()
	assert_false(lobby.panel.is_visible_in_tree())
	lobby.confirm.cancelled.emit()
	assert_true(lobby.panel.is_visible_in_tree())
	assert_true(lobby.leave_button.has_focus(), "with the focus where it was")


func test_solo_there_are_no_signs_of_friends() -> void:
	var shell := await _run()
	assert_null(shell.hud.party_marks)
	assert_eq(shell.hud.prompt.plates.call(), [] as Array[Rect2])
	assert_eq(shell.hud.teammate_pointers.pointers().size(), 0)


func test_a_friends_name_gives_way_to_the_prompt() -> void:
	var shell := await _run()
	var session := shell.session
	session._add_player(DAYANA)
	session.roster[DAYANA] = "Dayana"
	var mate := session.body(DAYANA)
	mate.player_input.enabled = false
	mate.global_position = session.body(1).global_position + Vector2(-90.0, 60.0)
	mate.meters.health = 40.0
	await wait_process_frames(2)
	var tag := mate.get_node(NodePath("NameTag")) as NameTag
	tag.refresh()
	assert_true(tag.label.visible and tag.strip.visible)
	var words: Rect2 = tag.name_rect(tag.raised_px())
	var at: Vector2 = shell.hud.world_to_hud(tag.get_global_transform_with_canvas() * (words.position - tag.global_position))
	shell.hud.prompt.plates = func() -> Array[Rect2]: return [Rect2(at - Vector2(4.0, 1.0), Vector2(60.0, 13.0))] as Array[Rect2]
	tag.refresh()
	assert_false(tag.label.visible or tag.strip.visible, "name and strip go together")
	shell.hud.prompt.plates = func() -> Array[Rect2]: return [Rect2(at - Vector2(4.0, 11.0), Vector2(60.0, 13.0))] as Array[Rect2]
	tag.refresh()
	assert_true(tag.label.visible and tag.strip.visible, "a sign that only touches it takes nothing")
	# el-letrero-vacio: one that has just been made has no size yet: it covers nothing, and says nothing in the log.
	for empty: Vector2 in [Vector2.ZERO, Vector2(60.0, 0.0), Vector2(3.0, 13.0)]:
		shell.hud.prompt.plates = func() -> Array[Rect2]: return [Rect2(at, empty)] as Array[Rect2]
		tag.refresh()
		assert_true(tag.label.visible and tag.strip.visible, "%s" % empty)

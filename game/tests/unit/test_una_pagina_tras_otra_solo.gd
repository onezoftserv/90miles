extends GutTest
## una-pagina-tras-otra (inventory-hud "Pages wait their turn", escape-routes "A found route's hint") with
## exactly 1 player, offline: on an island that has both a way off to tell of and a fork ahead, the player
## reads all of the first and then all of the second; a danger still goes over a hint, and the hint that
## nobody could read is said again.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const RUN_SEED: int = 7
const P := HudNotice.Priority
const HINT: String = "Detrás de la playa hay un almendrón varao. Flotar, no flota... todavía. Las piezas, debajo del chasis y regás por el cayo."
const FORK: String = "Más pa'lante el rumbo se parte: el cayo del manglar o el cayo del arrecife."
const DANGER: String = "¡Cangrejos, y vienen en brigada!"
const STEP_S: float = 0.1
var settings_path: String = UserTmp.path("test_una_pagina_tras_otra_settings.cfg")


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _row() -> HudNotice:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	_by_hand(notice)
	return notice


static func _by_hand(notice: HudNotice) -> void:
	notice.set_process(false)
	notice.pages.set_process(false)


# `seconds` of the row: each line it shows, in order, and how long it is on show.
static func _read(notice: HudNotice, seconds: float, each_step: Callable = Callable()) -> Array[Array]:
	var read: Array[Array] = []
	for _turn: int in roundi(seconds / STEP_S):
		if each_step.is_valid():
			each_step.call()
		notice._process(STEP_S)
		notice.pages.step(STEP_S)
		var now: String = notice.shown_text()
		if now.is_empty():
			continue
		if read.is_empty() or read[-1][0] != now:
			read.append([now, 0.0])
		read[-1][1] += STEP_S
	return read


func test_solo_two_that_speak_at_once_are_both_read() -> void:
	var notice := _row()
	notice.pages.add(HINT, &"route")
	notice.pages.add(FORK, &"rumbo")
	var said: PackedStringArray = RouteWords.pages_of(HINT) + RouteWords.pages_of(FORK)
	var read: Array[Array] = _read(notice, NoticePages.PAGE_S * (said.size() + 1))
	assert_eq(PackedStringArray(read.map(func(line: Array) -> String: return line[0])), said, "one after the other")
	for line: Array in read:
		assert_almost_eq(float(line[1]), NoticePages.page_s(line[0]), 0.25, "whole: %s" % line[0])


func test_solo_a_danger_goes_first_and_the_hint_comes_back_once() -> void:
	var notice := _row()
	notice.pages.add(FORK, &"rumbo")
	_read(notice, 1.0)
	notice.show_line(DANGER, 2.0, P.ALERT)
	assert_eq(notice.shown_text(), DANGER, "a danger never waits")
	var read: Array[Array] = _read(notice, 5.0)
	assert_eq(read[-1][0], FORK, "nobody had read it")
	notice.show_line(DANGER, 2.0, P.ALERT)
	assert_eq(_read(notice, 8.0).size(), 1, "but it is not said a third time")
	notice.pages.add(HINT, &"route")
	_read(notice, NoticePages.READ_S + 0.5)
	notice.show_line(DANGER, 2.0, P.ALERT)
	assert_eq(_read(notice, 8.0).size(), 1, "nor one that was read")


func test_solo_a_warning_that_stands_goes_before_the_next_page() -> void:
	var notice := _row()
	notice.pages.add(HINT, &"route")
	notice.pages.add(FORK, &"rumbo")
	var first: String = notice.shown_text()
	# As RaidWarning does: said again whenever the row has no alert.
	var stands := func() -> void:
		if notice.shown_priority() < P.ALERT:
			notice.show_line(DANGER, 2.0, P.ALERT)
	var read: Array[Array] = []
	for _turn: int in 100:
		notice._process(STEP_S)
		stands.call()
		notice.pages.step(STEP_S)
		if read.is_empty() or read[-1] != [notice.shown_text()]:
			read.append([notice.shown_text()])
	assert_eq(read, [[first], [DANGER]] as Array[Array])
	assert_gt(notice.pages.left(), 0, "the rest waits for it to pass")


func test_solo_landing_with_a_way_off_and_a_fork_ahead() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	assert_true(shell.travel.fork_ahead(), "a fork lies ahead of the second island")
	var notice: HudNotice = shell.hud.notice
	_by_hand(notice)
	notice.covered = func() -> bool: return false
	notice.pages.clear()
	notice.clear()
	var hud: RunHud = shell.hud
	hud.route_words.set_process(false)
	hud.rumbo_words.set_process(false)
	var routes := shell.session.get_node(RouteWords.ROUTES_PATH) as IslandRoutes
	var hint: String = routes.hint_of(_route_with_hint(routes), "es")
	assert_ne(hint, "", "the island tells of a way off")
	shell.session.route_found.emit(_route_with_hint(routes))
	hud.rumbo_words.step(RumboWords.ARRIVAL_DELAY_S + 0.1)
	var said: PackedStringArray = RouteWords.pages_of(hint) + RouteWords.pages_of(hud.rumbo_words.last_line)
	var shown: Array = _read(notice, NoticePages.PAGE_S * said.size()).map(func(line: Array) -> String: return line[0])
	assert_eq(PackedStringArray(shown), said, "the way off, and then the fork")
	# Turning the heading leaves nothing more to say of the fork, and the way off is still told.
	# (la-ultima-lectura: a hint read whole is told once a run, so what was read of it is forgotten here.)
	hud.route_words._told.clear()
	RecuerdosKeeper.of(shell.session)._heard.clear()
	hud.route_words._on_found(_route_with_hint(routes))
	hud.rumbo_words._tell_fork()
	hud.rumbo_words._on_heading_changed(2, shell.travel.next_offers()[0], 1)
	assert_eq(hud.rumbo_words.pages_left(), 0)
	assert_eq(notice.shown_text(), hud.rumbo_words.last_line, "the turn is answered at once")
	assert_eq(hud.route_words.pages_left(), RouteWords.pages_of(hint).size(), "all of it again: nobody had read it")
	# Away from the island nobody reads more about it.
	shell.session.body(1).left_island = true
	hud.route_words.step()
	assert_eq(hud.route_words.pages_left(), 0)


static func _route_with_hint(routes: IslandRoutes) -> StringName:
	for route_id: StringName in GameState.content.list_ids(&"routes"):
		if not routes.hint_of(route_id, "es").is_empty():
			return route_id
	return &""

extends GutTest
## a-oscuras-no-se-lee (inventory-hud "A notice waits for the picture") with exactly 1 player, offline: a line of
## the notice row keeps all its time while the screen is black, and when two gulls rob the player at once the
## tip about gulls is still there to be read.

const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const P := HudNotice.Priority
const NEWS: String = "Le vas cogiendo la vuelta: Navegación 1."
const FORK: String = "Más pa'lante el rumbo se parte."
const HINT: String = "Detrás de la playa hay un almendrón varao. Flotar, no flota... todavía. Las piezas, debajo del chasis y regás por el cayo. Y lo que falte, en la popa del barco que encalló al otro lao, si nadie está mirando pa'llá."


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func test_a_line_said_in_the_black_is_read_after_it() -> void:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	var black: Array[bool] = [true]
	notice.covered = func() -> bool: return black[0]
	notice.show_line(NEWS, 4.0, P.NEWS)
	notice.show_line(FORK, 5.0, P.ALERT)
	for _turn: int in 200:
		notice._process(0.1)
	assert_eq(notice.shown_text(), FORK, "its time has not run")
	assert_eq(notice.waiting_text(), NEWS, "nor has the wait of the one behind")
	black[0] = false
	for _turn: int in 48:
		notice._process(0.1)
	assert_eq(notice.shown_text(), FORK, "its whole time in the light")
	for _turn: int in 5:
		notice._process(0.1)
	assert_eq(notice.shown_text(), NEWS)


func test_solo_two_gulls_at_once_leave_the_tip() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	assert_eq(hud.notice.covered, Callable(hud.screen_covered), "the run's notices wait for the picture")
	var gull := GameState.content.get_entry(&"creatures", &"seagull") as CreatureData
	var locale: String = CoopSession.locale_of(session)
	var tip: String = gull.theft_tip_en if locale.begins_with("en") else gull.theft_tip_es
	session.body(1).robbed.emit(&"coco", &"seagull")
	assert_string_contains(hud.notice.shown_text(), tip)
	session.body(1).robbed.emit(&"sea_grapes", &"seagull")
	assert_string_contains(hud.notice.shown_text(), tip, "nobody has read it yet")
	hud.notice.clear()
	session.body(1).robbed.emit(&"coco", &"seagull")
	assert_false(hud.notice.shown_text().contains(tip), "once read it is not said again")
	assert_ne(hud.notice.shown_text(), "")


func test_solo_a_line_of_two_pages_does_not_turn_its_page_in_the_black() -> void:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	notice.pages.set_process(false)
	var black: Array[bool] = [true]
	notice.covered = func() -> bool: return black[0]
	var pages: PackedStringArray = RouteWords.pages_of(HINT)
	assert_eq(pages.size(), 2, "a hint of two pages")
	notice.pages.add(HINT, &"route")
	for _turn: int in 200:
		notice._process(0.1)
		notice.pages.step(0.1)
	assert_eq(notice.shown_text(), pages[0], "whoever wakes reads it from the beginning")
	black[0] = false
	for _turn: int in roundi(NoticePages.page_s(pages[0]) / 0.1) - 3:
		notice._process(0.1)
		notice.pages.step(0.1)
	assert_eq(notice.shown_text(), pages[0], "with all its time")
	for _turn: int in 6:
		notice._process(0.1)
		notice.pages.step(0.1)
	assert_eq(notice.shown_text(), pages[1])

extends GutTest
## la-noticia-entre-paginas (inventory-hud "News is read between two pages", ui-shell "A raft mended first needs
## no telling") with exactly 1 player, offline: whoever lands on an island with a way off to tell of and a fork
## ahead also reads the level they gained at sea and what the landing cost the raft. Both used to come up for one
## frame between two pages, and were gone.

const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const TEXT: HudText = preload("res://resources/hud_text.tres")
const CICLON: CreatureData = preload("res://resources/creatures/el_ciclon.tres")
const STORM: HurricaneTuning = preload("res://resources/hurricane_tuning.tres")
const P := HudNotice.Priority
const HINT: String = "El barco de pesca pasa de noche, temprano y de madrugada, por la playa de piedras."
const FORK: String = "Más pa'lante el rumbo se parte: el cayo del manglar o el cayo del arrecife."
const LEVEL: String = "Le vas cogiendo la vuelta: Navegación 2."
const DANGER: String = "¡Ahí vienen los cangrejos!"
const NEWS_S: float = 4.0
const STEP_S: float = 0.1

var notice: HudNotice


func before_each() -> void:
	notice = NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	notice.pages.set_process(false)


# `seconds` of the row in the order of a frame of the HUD: the row, whoever `speaks`, the pages. Each line it shows
# and how long.
func _read(seconds: float, speaks: Callable = Callable()) -> Array[Array]:
	var read: Array[Array] = []
	for _turn: int in roundi(seconds / STEP_S):
		notice._process(STEP_S)
		if speaks.is_valid():
			speaks.call()
		notice.pages.step(STEP_S)
		var now: String = notice.shown_text()
		if now.is_empty():
			continue
		if read.is_empty() or read[-1][0] != now:
			read.append([now, 0.0])
		read[-1][1] += STEP_S
	return read


static func _lines(read: Array[Array]) -> Array:
	return read.map(func(line: Array) -> String: return line[0])


func _readout(value: float) -> RaftReadout:
	return RaftReadout.of_vessel("", value, 100.0, [] as Array[StringName], true)


# A raft that sailed with `at_sea` points and has stood on the beach with `ashore` for long enough to be counted.
func _landed(at_sea: float, ashore: float) -> LandingWear:
	var wear := LandingWear.new()
	wear.step(STEP_S, _readout(at_sea), true)
	wear.step(LandingWear.SETTLE_S + STEP_S, _readout(ashore), false)
	return wear


func test_solo_a_level_gained_at_sea_is_read_before_the_pages() -> void:
	notice.show_line(LEVEL, NEWS_S, P.NEWS)
	notice.pages.add(HINT, &"route")
	assert_eq(notice.shown_text(), LEVEL, "a hint does not go over it")
	var read: Array[Array] = _read(NEWS_S + NoticePages.PAGE_S)
	assert_eq(_lines(read), [LEVEL, HINT])
	assert_almost_eq(float(read[0][1]), NEWS_S, 0.25, "whole")


func test_solo_news_in_the_middle_of_a_page_has_its_time_before_the_next() -> void:
	notice.pages.add(HINT, &"route")
	notice.pages.add(FORK, &"rumbo")
	_read(1.0)
	notice.show_line(LEVEL, NEWS_S, P.NEWS)
	var read: Array[Array] = _read(NoticePages.PAGE_S * 2.0 + NEWS_S)
	assert_eq(_lines(read), [HINT, LEVEL, FORK])
	assert_almost_eq(float(read[1][1]), NEWS_S, 0.25, "whole")
	assert_almost_eq(float(read[2][1]), NoticePages.PAGE_S, 0.25, "and so is the page after it")


func test_solo_what_the_landing_cost_is_read_between_two_pages() -> void:
	var wear: LandingWear = _landed(100.0, 65.0)
	notice.show_line(LEVEL, NEWS_S, P.NEWS)
	notice.pages.add(HINT, &"route")
	notice.pages.add(FORK, &"rumbo")
	var cost: String = TEXT.line(LandingWear.KEY, "es") % 35
	var read: Array[Array] = _read(NoticePages.PAGE_S * 2.0 + NEWS_S * 2.0 + 2.0, func() -> void: wear.say(notice, TEXT, "es"))
	assert_eq(_lines(read), [LEVEL, cost, HINT, FORK], "each once, none cut by another")
	assert_almost_eq(float(read[1][1]), HudNotice.read_s(cost), 0.25, "whole")


func test_solo_a_danger_still_goes_over_news() -> void:
	notice.show_line(LEVEL, NEWS_S, P.NEWS)
	notice.pages.add(HINT, &"route")
	_read(1.0)
	notice.show_line(DANGER, 2.0, P.ALERT)
	assert_eq(notice.shown_text(), DANGER)
	assert_eq(_lines(_read(12.0)), [DANGER, LEVEL, HINT])


func test_solo_a_raft_mended_first_is_not_told_of() -> void:
	var wear: LandingWear = _landed(100.0, 70.0)
	assert_eq(wear.lost, 30)
	wear.step(STEP_S, _readout(70.0), false)
	assert_eq(wear.lost, 30, "it waits for its turn")
	wear.step(STEP_S, _readout(100.0), false)
	assert_false(wear.say(notice, TEXT, "es"), "the player has mended it: they know")
	wear.step(STEP_S, _readout(100.0), true)
	wear.step(LandingWear.SETTLE_S + STEP_S, _readout(60.0), false)
	assert_true(wear.say(notice, TEXT, "es"), "the next landing is told")
	assert_string_contains(notice.shown_text(), "40")


# The player says the storm has come in, and right after it, the first time ever, what they see.
func test_solo_the_hurricane_is_not_announced_twice() -> void:
	for said: PackedStringArray in [PackedStringArray([STORM.started_es, CICLON.sight_line_es]), PackedStringArray([STORM.started_en, CICLON.sight_line_en])]:
		var first: PackedStringArray = _words(said[0])
		var second: String = " %s " % " ".join(_words(said[1]))
		for from: int in first.size() - 1:
			var pair: String = " %s %s " % [first[from], first[from + 1]]
			assert_false(second.contains(pair), "\"%s\" is said in both:%s" % [said[1], pair])


static func _words(line: String) -> PackedStringArray:
	var bare: String = line.to_lower()
	for mark: String in [".", ",", "!", "¡"]:
		bare = bare.replace(mark, "")
	return bare.split(" ", false)

extends GutTest
## la-travesia, ui-shell "Journey row", with exactly 1 player, offline: the row is the top window's
## second line (el-tablero), at (210,17)-(430,27), and reads "Milla 0 de 90" on island 1, "Milla 20 de 90" on island 3 and
## "Milla 70 de 90" on island 6 (las-noventa-millas: the final bar), with a pip per stop (reached, current, ahead) at its mile and a land
## mark; mid-crossing the miles advance with the crossing's progress; arriving on an island that
## starts a new act shows the act's name for about 4 s; a sign note and a screen hide it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const S := JourneyRow.Stop
const ROW_RECT: Rect2 = Rect2(210.0, 17.0, 220.0, 10.0)
const TOP_WINDOW: Rect2 = Rect2(206.0, 4.0, 228.0, 26.0)
const OBJECTIVE_BAND: Rect2 = Rect2(206.0, 32.0, 228.0, 10.0)

var session: CoopSession
var hud: RunHud
var travel: FakeTravel


## The island keeper as the HUD reads it: a node named Travel with the run's history.
class FakeTravel extends Node:
	var history: IslandHistory = IslandHistory.new()
	## The island the party stands on (any object) and the island it leads to, as IslandTravel says.
	var island: Node = null
	var next: StringName = &""

	func next_id() -> StringName:
		return next


## A crossing HUD as the run HUD asks it: shown to the viewer, at `share` of the way.
class FakeSea extends Node:
	var share: float = 0.0
	var shown: bool = true

	func shown_to_viewer() -> bool:
		return shown

	func progress() -> float:
		return share

	func vessel_readout(_locale: String = "es") -> RaftReadout:
		return null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(200.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	session.climate = WeatherManager.sky.climate
	session.body(1).player_input.enabled = false
	travel = FakeTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.history.arrive(&"sandbar", 1, false)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	hud.journey_row.set_process(false)


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()


func _arrive(index: int) -> void:
	travel.history.arrive(Journey.island_id(index), index, false)
	hud.refresh()


func _sea(share: float) -> FakeSea:
	var sea := FakeSea.new()
	sea.share = share
	sea.add_to_group(RunHud.CROSSING_HUD_GROUP)
	session.add_child(sea)
	return sea


func test_island_one_reads_mile_zero() -> void:
	await wait_process_frames(2)
	var row := hud.journey_row
	assert_true(row.is_visible_in_tree())
	assert_eq(row.words(), "Milla 0 de 90")
	assert_eq(row.stops(), [S.CURRENT, S.AHEAD, S.AHEAD, S.AHEAD, S.AHEAD, S.AHEAD] as Array[JourneyRow.Stop])
	assert_eq(row.stops().size(), Journey.island_count(), "a pip per stop")
	assert_false(row.announcing(), "a run's first island announces nothing")


func test_the_row_is_the_top_windows_second_line() -> void:
	await wait_process_frames(2)
	var row := hud.journey_row
	assert_eq(row.get_global_rect(), ROW_RECT)
	var window := hud.top_window.get_global_rect()
	assert_eq(window, TOP_WINDOW, "one window for the day and the way")
	assert_true(window.grow(-3.0).encloses(ROW_RECT), "inside its 3 px frame")
	var clock := hud.clock.get_global_rect()
	assert_lte(clock.end.y, ROW_RECT.position.y, "under the clock's line")
	assert_eq(hud.clock.strip.get_global_rect().position.x, row.track_rect().position.x, "the way starts under the day's strip")
	assert_false(ROW_RECT.intersects(OBJECTIVE_BAND), "above the objective row")
	assert_true(ROW_RECT.encloses(row.track_rect()), "the track inside the row: %s" % row.track_rect())
	assert_true(hud.panel_rects().has(window), "the interact prompt keeps clear of them both")
	assert_lte(HudStyle.text_px("Milla 90 de 90"), JourneyRow.WORDS_WIDTH_PX, "the longest words fit their column")


func test_island_three_reads_mile_twenty() -> void:
	_arrive(2)
	_arrive(3)
	var row := hud.journey_row
	row.step(JourneyRow.ACT_SHOW_S + 0.1)
	assert_eq(row.words(), "Milla 20 de 90")
	assert_eq(row.stops(), [S.REACHED, S.REACHED, S.CURRENT, S.AHEAD, S.AHEAD, S.AHEAD] as Array[JourneyRow.Stop])


func test_island_six_reads_mile_seventy() -> void:
	for index: int in range(2, 7):
		_arrive(index)
	var row := hud.journey_row
	row.step(JourneyRow.ACT_SHOW_S + 0.1)
	assert_eq(row.words(), "Milla 70 de 90")
	assert_eq(row.stops(), [S.REACHED, S.REACHED, S.REACHED, S.REACHED, S.REACHED, S.CURRENT] as Array[JourneyRow.Stop])


func test_english() -> void:
	session.locale = "en"
	_arrive(2)
	assert_eq(hud.journey_row.words(), "Mile 6 of 90")


func test_the_pips_stand_at_their_miles() -> void:
	await wait_process_frames(2)
	var row := hud.journey_row
	var last: float = -INF
	for index: int in range(1, Journey.island_count() + 1):
		var x: float = row.mile_x(float(Journey.mile_at(index)))
		assert_gt(x, last + JourneyRow.PIP_SIZE.x, "stop %d clear of the one before" % index)
		last = x
	var land: float = row.mile_x(float(Journey.total_miles()))
	assert_gt(land, last, "land past the last stop")
	assert_lte(land + JourneyRow.LAND_WIDTH_PX + 1.0, row.track_rect().size.x, "and its mark inside the track")
	# To scale: island 4 (mile 35) is 35/90 of the way along.
	var from: float = row.mile_x(0.0)
	assert_almost_eq((row.mile_x(35.0) - from) / (land - from), 35.0 / 90.0, 0.02)


func test_mid_crossing_the_miles_advance() -> void:
	_arrive(2)
	_arrive(3)
	var row := hud.journey_row
	row.step(JourneyRow.ACT_SHOW_S + 0.1)
	var sea := _sea(0.0)
	hud.refresh()
	assert_true(row.at_sea())
	assert_eq(row.words(), "Milla 20 de 90", "leaving island 3")
	assert_eq(row.stops()[2], S.REACHED, "the island left is behind")
	assert_false(row.stops().has(S.CURRENT), "nobody stands on a stop at sea")
	sea.share = 0.5
	hud.refresh()
	await wait_process_frames(2)
	assert_eq(row.mile(), Journey.mile_between(3, 0.5))
	assert_eq(row.words(), "Milla 28 de 90", "halfway from 20 to 35")
	var marker: float = row.mile_x(float(row.mile()))
	assert_gt(marker, row.mile_x(20.0), "the marker between the two pips")
	assert_lt(marker, row.mile_x(35.0))
	sea.share = 1.0
	hud.refresh()
	assert_eq(row.words(), "Milla 35 de 90")
	sea.shown = false
	hud.refresh()
	assert_false(row.at_sea(), "ashore again once the crossing's HUD goes")


func test_the_last_crossing_runs_to_ninety() -> void:
	for index: int in range(2, 7):
		_arrive(index)
	hud.journey_row.step(JourneyRow.ACT_SHOW_S + 0.1)
	_sea(1.0)
	hud.refresh()
	assert_eq(hud.journey_row.words(), "Milla 90 de 90")


func test_a_new_act_names_itself_for_four_seconds() -> void:
	var row := hud.journey_row
	_arrive(2)
	assert_false(row.announcing(), "island 2 is still La costa")
	assert_eq(row.words(), "Milla 6 de 90")
	_arrive(3)
	assert_true(row.announcing())
	assert_eq(row.words(), "Los cayos")
	assert_eq(row.words_color(), HudStyle.SUN, "in the sun yellow")
	row.step(JourneyRow.ACT_SHOW_S - 0.5)
	hud.refresh()
	assert_eq(row.words(), "Los cayos", "still there at 3.5 s")
	row.step(0.6)
	assert_false(row.announcing())
	assert_eq(row.words(), "Milla 20 de 90", "then the miles")
	assert_eq(row.words_color(), HudStyle.CREAM)
	_arrive(4)
	assert_false(row.announcing(), "island 4 is the same act")
	_arrive(5)
	_arrive(6)
	assert_eq(row.words(), "La corriente")


# la-travesia tasks 1.7: the secret cay is no stop of the journey, so a crossing to it or from it
# sails no miles. Exactly 1 player, offline.
const CAY: StringName = &"cayo_sin_norte"


func _stand_on(next: StringName) -> void:
	travel.island = Node.new()
	travel.add_child(travel.island)
	travel.next = next


func test_a_crossing_to_the_secret_cay_sails_no_miles() -> void:
	_arrive(2)
	_arrive(3)
	var row := hud.journey_row
	row.step(JourneyRow.ACT_SHOW_S + 0.1)
	_stand_on(CAY)
	assert_true((GameState.content.get_entry(&"islands", CAY) as IslandLayoutData).off_graph, "the cay is off the graph")
	assert_true(hud.crossing_off_journey(), "the island this one leads to is off the graph")
	var sea := _sea(0.0)
	for share: float in [0.0, 0.5, 1.0]:
		sea.share = share
		hud.refresh()
		assert_true(row.at_sea())
		assert_eq(row.words(), "Milla 20 de 90", "the mile of the island left at %.1f" % share)
		assert_eq(row.progress, 0.0, "the marker rests on the island's pip")
	assert_eq(row.stops(), [S.REACHED, S.REACHED, S.REACHED, S.AHEAD, S.AHEAD, S.AHEAD] as Array[JourneyRow.Stop])


func test_a_crossing_from_the_secret_cay_sails_no_miles() -> void:
	_arrive(2)
	travel.history.arrive(CAY, travel.history.next_index(true), true)
	_stand_on(Journey.next_island(2))
	hud.refresh()
	var row := hud.journey_row
	assert_eq(hud.journey_index(), 2, "the cay keeps the index of the island it was reached from")
	assert_eq(row.words(), "Milla 6 de 90", "ashore on the cay")
	assert_true(hud.crossing_off_journey(), "the party stands off the graph")
	var sea := _sea(0.6)
	hud.refresh()
	assert_eq(row.words(), "Milla 6 de 90", "still the mile of the island left")
	assert_eq(row.progress, 0.0)
	sea.shown = false
	_arrive(3)
	assert_eq(row.words(), "Los cayos", "back on the journey at the next stop")
	row.step(JourneyRow.ACT_SHOW_S + 0.1)
	assert_eq(row.words(), "Milla 20 de 90")


func test_a_crossing_to_the_next_stop_still_sails() -> void:
	_arrive(2)
	_stand_on(Journey.next_island(2))
	assert_false(hud.crossing_off_journey())
	_sea(0.5)
	hud.refresh()
	assert_eq(hud.journey_row.words(), "Milla 13 de 90", "half of the 14 miles from 6 to 20")
	assert_almost_eq(hud.journey_progress(), 0.5, 0.001)


func test_the_act_name_in_english() -> void:
	session.locale = "en"
	_arrive(2)
	_arrive(3)
	assert_eq(hud.journey_row.words(), "The cays")


func test_another_journey_is_a_data_edit() -> void:
	var short := JourneyData.new()
	short.total_miles = 40
	short.islands = [&"sandbar", &"coast_cay", &"reef_traps"] as Array[StringName]
	short.island_miles = PackedInt32Array([0, 10, 25])
	short.act_starts = PackedInt32Array([1, 3])
	short.act_names_es = PackedStringArray(["La costa", "El arrecife"])
	short.act_names_en = PackedStringArray(["The coast", "The reef"])
	Journey.use(short)
	_arrive(2)
	assert_eq(hud.journey_row.words(), "Milla 10 de 40")
	assert_eq(hud.journey_row.stops().size(), 3)


func test_a_sign_note_and_a_screen_hide_the_row() -> void:
	await wait_process_frames(2)
	var sign := IslandSign.new()
	sign.line_es = "Pa'l que venga detrás."
	session.add_child(sign)
	sign.global_position = session.body(1).global_position + Vector2(0.0, -8.0)
	hud.sign_note.open(sign)
	hud.refresh()
	assert_false(hud.journey_row.is_visible_in_tree(), "the note takes its place")
	await wait_process_frames(2)
	assert_eq(hud.top_window.get_global_rect(), Rect2(206.0, 4.0, 228.0, 16.0), "and the window closes up to the clock's line")
	hud.sign_note.close()
	hud.refresh()
	assert_true(hud.journey_row.is_visible_in_tree())
	hud.set_screen_shown(true)
	hud.refresh()
	assert_false(hud.journey_row.is_visible_in_tree(), "under the run summary")
	hud.set_screen_shown(false)
	hud.refresh()
	assert_true(hud.journey_row.is_visible_in_tree())


func test_without_an_island_keeper_it_is_island_one() -> void:
	session.remove_child(travel)
	travel.queue_free()
	hud.refresh()
	assert_eq(hud.journey_index(), 1)
	assert_eq(hud.journey_row.words(), "Milla 0 de 90")


## A paper card another piece puts on the HUD in the sign note's place (the libreta's), as the HUD
## asks it.
class FakePaper extends Control:
	var showing: bool = true

	func is_showing() -> bool:
		return showing

	func card_rect() -> Rect2:
		return Rect2(200.0, 22.0, 240.0, 68.0)


func test_a_paper_card_covers_the_rows_and_the_act_name_waits_for_it() -> void:
	var paper := FakePaper.new()
	hud.add_child(paper)
	_arrive(2)
	_arrive(3)
	var row := hud.journey_row
	assert_true(hud.paper_over_rows())
	assert_false(row.is_visible_in_tree(), "the card takes the rows' place")
	assert_false(hud.objective_row.is_visible_in_tree(), "the objective row with it")
	row.step(JourneyRow.ACT_SHOW_S + 1.0)
	assert_true(row.announcing(), "the name's time does not run under the card")
	paper.showing = false
	hud.refresh()
	assert_true(row.is_visible_in_tree())
	assert_eq(row.words(), "Los cayos", "the name shows once the card leaves")
	row.step(JourneyRow.ACT_SHOW_S + 0.1)
	assert_eq(row.words(), "Milla 20 de 90")

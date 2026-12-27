extends GutTest
## la-travesia, ui-shell "Trend marks on the meters" and "Rows that rest hide", with exactly 1
## player's meters, offline: the Calor row hides at 0 and returns the moment heat rises; the Ánimo row
## hides at 80 or more and returns when it falls or drops under 80; Salud, Sed, Hambre and Energía
## always show; the window shrinks to its rows and keeps its 132 px; each bar shows its trend mark in
## the value column's hundreds place, static, and a value reading 100 shows none.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const M := DataEnums.Meter
const MARK := MeterTrend.Mark
const FRAME_S: float = 1.0 / 30.0
const ALWAYS: Array[DataEnums.Meter] = [M.HEALTH, M.THIRST, M.HUNGER, M.ENERGY]
const WINDOW_BUDGET: Rect2 = Rect2(4.0, 4.0, 132.0, 86.0)

var hud: MetersHud
var meters: SurvivalMeters


func before_each() -> void:
	hud = HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	meters = SurvivalMeters.new()
	add_child_autofree(meters)
	hud.bind(meters)


# Moves `meter` at `per_s` for `seconds`, stepping the HUD each frame.
func _run(meter: DataEnums.Meter, per_s: float, seconds: float) -> void:
	for i: int in int(seconds / FRAME_S):
		meters.set_value(meter, meters.value(meter) + per_s * FRAME_S)
		hud.step(FRAME_S)


func _shown() -> Array[DataEnums.Meter]:
	var rows: Array[DataEnums.Meter] = []
	for bar: MeterBar in hud.shown_bars():
		rows.append(bar.meter)
	return rows


func test_a_rested_player_reads_four_rows() -> void:
	assert_eq(_shown(), ALWAYS, "Salud, Sed, Hambre, Energía")
	assert_false(hud.bar_for(M.HEAT).visible, "Calor at 0 hides")
	assert_false(hud.bar_for(M.MORALE).visible, "Ánimo at 100 hides")
	assert_eq(hud.bars().size(), 6, "the six rows still exist")


func test_the_window_shrinks_to_its_rows() -> void:
	await wait_process_frames(2)
	var rested: Rect2 = hud.panel_rect()
	assert_eq(rested.size, Vector2(132.0, 46.0), "four 10 px rows in the 132 px window")
	meters.heat = 30.0
	meters.morale = 40.0
	await wait_process_frames(2)
	var full: Rect2 = hud.panel_rect()
	assert_eq(full.size, Vector2(132.0, 66.0), "six rows")
	assert_true(WINDOW_BUDGET.encloses(full))
	meters.heat = 0.0
	meters.morale = 100.0
	# las-letras-en-su-sitio: a row that came stays a while.
	hud.step(MetersHud.ROW_STAY_S)
	hud.step(FRAME_S)
	await wait_process_frames(2)
	assert_eq(hud.panel_rect().size, rested.size, "and back to four")


func test_calor_returns_the_moment_it_rises() -> void:
	meters.heat = 0.4
	assert_true(hud.bar_for(M.HEAT).visible, "at once, on the value's own signal")
	assert_eq(_shown(), [M.HEALTH, M.THIRST, M.HUNGER, M.ENERGY, M.HEAT] as Array[DataEnums.Meter], "last, the thermometer")
	_run(M.HEAT, meters.tuning.heat_rise_per_s, 4.0)
	assert_eq(hud.bar_for(M.HEAT).trend(), MARK.UP)
	assert_eq(hud.bar_for(M.HEAT).trend_mark.color_of(MARK.UP), HudStyle.ORANGE, "heat going up is the bad way")
	_run(M.HEAT, -meters.tuning.heat_fall_per_s * 4.0, 4.0)
	assert_eq(meters.heat, 0.0)
	hud.step(MeterTrend.WINDOW_S + 1.0)
	hud.step(FRAME_S)
	assert_false(hud.bar_for(M.HEAT).visible, "back at 0 and not rising: hidden again")


func test_animo_hides_at_rest_and_returns_when_it_falls() -> void:
	meters.morale = 90.0
	hud.step(FRAME_S)
	assert_false(hud.bar_for(M.MORALE).visible, "90 and steady: at rest")
	_run(M.MORALE, -meters.tuning.morale_alone_night_per_s, 2.0)
	assert_gt(meters.morale, MetersHud.MORALE_REST)
	assert_true(hud.bar_for(M.MORALE).visible, "falling, though still above 80")
	meters.morale = 79.0
	hud.step(MeterTrend.WINDOW_S + 1.0)
	hud.step(FRAME_S)
	assert_true(hud.bar_for(M.MORALE).visible, "under 80 it stays")
	meters.morale = 95.0
	hud.step(MeterTrend.WINDOW_S + 1.0)
	hud.step(FRAME_S)
	assert_true(hud.bar_for(M.MORALE).visible, "climbing back, it stays a while")
	for i: int in 4:
		hud.step(MeterTrend.WINDOW_S + 1.0)
	assert_false(hud.bar_for(M.MORALE).visible, "rested again")


func test_the_four_always_show() -> void:
	for meter: DataEnums.Meter in ALWAYS:
		meters.set_value(meter, 100.0)
	hud.step(MeterTrend.WINDOW_S + 1.0)
	for meter: DataEnums.Meter in ALWAYS:
		assert_true(hud.bar_for(meter).visible, "%d at 100" % meter)


func test_status_rows_keep_working_under_fewer_bars() -> void:
	meters.set_status(DataEnums.Status.BLEEDING, true)
	hud.step(FRAME_S)
	assert_true(hud.status_row(&"bleeding").visible, "Sangrando under four bars")
	assert_gt(hud.status_row(&"bleeding").get_index(), hud.bar_for(M.ENERGY).get_index())
	meters.heat = meters.tuning.sunstroke_at
	meters.sunstroke = true
	meters.morale = 40.0
	hud.step(FRAME_S)
	assert_eq(hud.shown_bars().size(), 6, "the worst case: six rows")
	assert_true(hud.status_row(&"bleeding").visible)
	assert_true(hud.status_row(&"sunstroke").visible)
	await wait_process_frames(2)
	assert_true(WINDOW_BUDGET.encloses(hud.panel_rect()), "every row and both statuses inside (4,4)-(136,90): %s" % hud.panel_rect())


func test_sed_shows_one_arrow_resting_and_two_in_the_sun() -> void:
	meters.thirst = 70.0
	_run(M.THIRST, -meters.tuning.thirst_per_s, 4.0)
	var bar := hud.bar_for(M.THIRST)
	assert_eq(bar.trend_mark.mark, MARK.DOWN)
	assert_eq(bar.trend_mark.chevrons(), 1)
	assert_eq(bar.trend_mark.color_of(bar.trend_mark.mark), HudStyle.CREAM)
	_run(M.THIRST, -meters.tuning.thirst_per_s * meters.tuning.thirst_sun_factor, 4.0)
	assert_eq(bar.trend_mark.mark, MARK.DOWN_FAST)
	assert_eq(bar.trend_mark.chevrons(), 2)
	assert_eq(bar.trend_mark.color_of(bar.trend_mark.mark), HudStyle.ORANGE)
	meters.thirst += 30.0
	hud.step(FRAME_S)
	assert_eq(bar.trend_mark.mark, MARK.UP, "a drink")
	assert_eq(bar.trend_mark.color_of(MARK.UP), HudStyle.GREEN)


func test_the_mark_sits_in_the_hundreds_place_and_yields_to_100() -> void:
	meters.thirst = 70.0
	_run(M.THIRST, -meters.tuning.thirst_per_s, 4.0)
	var bar := hud.bar_for(M.THIRST)
	await wait_process_frames(2)
	var cell: Rect2 = bar.trend_mark.get_global_rect()
	var value: Rect2 = bar.value_label.get_global_rect()
	assert_eq(cell.size, TrendMark.CELL)
	assert_eq(cell.position, value.position, "the value column's left edge")
	assert_lte(cell.end.x, value.end.x - HudStyle.text_px("88"), "left of a two-digit value")
	assert_true(hud.panel_rect().encloses(cell), "inside the window")
	# Full again and still draining: three digits, no room, no mark.
	meters.thirst = 100.0
	_run(M.THIRST, -meters.tuning.thirst_per_s, 4.0)
	assert_eq(bar.value_label.text, "100")
	assert_eq(bar.trend(), MARK.DOWN, "the trend is known")
	assert_eq(bar.trend_mark.mark, MARK.NONE, "but a value reading 100 shows none")


func test_the_marks_never_animate() -> void:
	# "Reducir destellos": a mark is drawn once and stands still, with the setting on or off.
	for reduce: bool in [false, true]:
		HurtCues.reduce_flashes = reduce
		meters.thirst = 70.0
		_run(M.THIRST, -meters.tuning.thirst_per_s * 3.0, 4.0)
		var mark := hud.bar_for(M.THIRST).trend_mark
		assert_eq(mark.mark, MARK.DOWN_FAST)
		assert_false(mark.is_processing(), "no per-frame step")
		assert_eq(mark.modulate, Color.WHITE)
	HurtCues.reduce_flashes = false


func test_a_rebind_and_a_death_forget_the_trend() -> void:
	meters.thirst = 70.0
	_run(M.THIRST, -meters.tuning.thirst_per_s * 3.0, 4.0)
	var other := SurvivalMeters.new()
	add_child_autofree(other)
	other.thirst = 50.0
	hud.bind(other)
	hud.step(FRAME_S)
	assert_eq(hud.bar_for(M.THIRST).trend_mark.mark, MARK.NONE, "another body starts over")
	hud.bind(null)
	assert_eq(hud.bar_for(M.THIRST).trend_mark.mark, MARK.NONE)

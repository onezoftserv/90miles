extends GutTest
## tambien-en-grande, with exactly 1 player, offline: with "Grande" the crossing's line, what somebody calls
## over their head and the libreta's line on the dark screen between two islands are drawn in the large
## letters too, whole, inside the view and clear of the meters; with "Normal" they read as before.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const LINES: DialogueData = preload("res://resources/dialogue/libreta_lines.tres")
const K := CrossingBeat.Kind
const VIEW := Rect2(0.0, 0.0, 640.0, 360.0)
const LONG_CALL: String = "¡Atención! Se observa humo en la costa. Se procede a verificar."

var crossing: Crossing
var hud: RunHud


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL


# A lone rider at sea with the run's HUD over them, the crossing's line calling the squall.
func _at_sea() -> CrossingHud:
	crossing = CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(70.0, K.SQUALL)])
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(crossing.session(), 1, true)
	var strip := crossing.get_node(^"Hud") as CrossingHud
	strip.local_peer = 1
	CrossingRig.run(crossing, 60.0)
	await wait_process_frames(2)
	assert_eq(strip.current_line(), "¡Amárrate, que ahí viene!")
	return strip


func test_solo_the_crossing_line_is_read_in_large_letters() -> void:
	var strip: CrossingHud = await _at_sea()
	var line := strip.get_node(^"Line") as Label
	var panel := strip.get_node(^"LinePanel") as Control
	assert_eq(line.get_theme_font_size(&"font_size"), HudStyle.FONT_PX, "small as ever with Normal")
	assert_eq(panel.size.y, HudStyle.ROW_PX)
	Letra.size = Letra.Size.LARGE
	await wait_process_frames(2)
	assert_eq(line.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
	assert_eq(line.get_line_count(), 1)
	assert_gte(panel.size.x, Letra.width_px(line.text), "its window holds the words")
	assert_gte(panel.size.y, Letra.row_px())
	assert_false(panel.get_global_rect().intersects((strip.get_node(^"Strip") as Control).get_global_rect()), "under the bar")
	Letra.size = Letra.Size.NORMAL
	await wait_process_frames(2)
	assert_eq(line.get_theme_font_size(&"font_size"), HudStyle.FONT_PX, "and back")
	assert_eq(panel.size.y, HudStyle.ROW_PX)


func test_solo_the_widest_line_at_sea_is_clear_of_the_meters() -> void:
	var strip: CrossingHud = await _at_sea()
	Letra.size = Letra.Size.LARGE
	var wide := Rect2(320.0 - CrossingHud.LARGE_LINE_PX / 2.0, CrossingHud.LINE_RECT.position.y, CrossingHud.LARGE_LINE_PX, Letra.row_px() * CrossingHud.LARGE_LINE_ROWS)
	await wait_process_frames(2)
	for rect: Rect2 in hud.top_window_rects():
		assert_false(rect.intersects(wide), "%s" % rect)
	assert_lte(wide.end.y + CrossingHud.DRIFT_GROW_PX, 141.0, "over the vessel, which rides in the middle of the view")
	assert_not_null(strip)


func test_solo_a_call_over_a_head_is_read_in_large_letters() -> void:
	var windows := CallWindows.new()
	add_child_autofree(windows)
	var speaker := Node2D.new()
	speaker.position = Vector2(320.0, 200.0)
	add_child_autofree(speaker)
	Letra.size = Letra.Size.LARGE
	windows.show_call(speaker, LONG_CALL)
	var label := windows.panel_of(0).get_child(0) as Label
	assert_eq(label.get_theme_font_size(&"font_size"), Letra.LARGE_FONT_PX)
	assert_eq(label.text.replace("\n", " "), LONG_CALL, "no word is lost")
	assert_gte(windows.rect_of(0).size.x, Letra.widest_px(CallWindows.rows(LONG_CALL)), "the window holds its words")
	assert_true(VIEW.encloses(windows.rect_of(0)))
	Letra.size = Letra.Size.NORMAL
	windows.show_call(speaker, LONG_CALL)
	assert_eq(label.get_theme_font_size(&"font_size"), HudStyle.FONT_PX, "and back")


func test_solo_the_line_between_two_islands_is_read_in_large_letters() -> void:
	var fade := FADE_SCENE.instantiate() as ScreenFade
	add_child_autofree(fade)
	fade.set_process(false)
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		Letra.size = size
		for said: String in _longest_lines():
			fade.fade_out(Color.BLACK, 0.0)
			fade.fade_in(0.0)
			fade.cover(Color.BLACK)
			fade.set_line("Día 2 · Milla 20", said)
			var text: Label = fade.text_label
			assert_eq(text.get_theme_font_size(&"font_size"), Letra.font_px())
			assert_eq(fade.header_label.get_theme_font_size(&"font_size"), Letra.font_px())
			assert_almost_eq(text.position.x + text.size.x / 2.0, 320.0, 1.0, "in the middle")
			assert_lte(text.position.y + text.get_line_count() * Letra.row_px(), VIEW.end.y - Letra.row_px(), "on the screen: %s" % said)
			assert_gte(text.position.y, fade.header_label.position.y + Letra.row_px(), "under its header")


# The three longest lines the libreta writes, in each language.
func _longest_lines() -> Array[String]:
	var found: Array[String] = []
	for english: bool in [false, true]:
		var said: Array[String] = []
		for state: DialogueStateData in LINES.states:
			for line: DialogueLineData in state.lines:
				said.append(line.text_en if english else line.text_es)
		said.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
		found.append_array(said.slice(0, 3))
	return found

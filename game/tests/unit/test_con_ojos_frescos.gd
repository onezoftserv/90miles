extends GutTest
## con-ojos-frescos: every window and sign looked at once more. Rows that end well, the ring whole in a scrolled
## list, what the dark look of a run draws, what steps aside on the map, a key that is never broken, a name cut at
## a word, and whom a plate keeps off. Nothing here needs a run (test_con_ojos_frescos_solo does).

const WIDE: float = 120.0
const SAID: String = "El vecino te consiguió las cámaras y no quiso cobrarte, que un día de estos se va él también con toda su gente"
const LOCALES: Array[String] = ["es", "en"]
const HUD_SCENES: Array[String] = ["res://scenes/ui/run_hud.tscn", "res://scenes/ui/inventory_strip.tscn", "res://scenes/ui/teammate_block.tscn", "res://scenes/ui/meter_bar.tscn", "res://scenes/ui/status_row.tscn", "res://scenes/ui/hud_notice.tscn", "res://scenes/shell/pad_keyboard.tscn"]

var _locale: String = Habla.locale


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	Habla.set_locale(_locale)
	InputLabels.picked_pad = -1


func _label(words: String, wide: float = WIDE) -> Label:
	var label := Label.new()
	label.theme = load("res://scenes/ui/theme/game_theme.tres") as Theme
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.size = Vector2(wide, 60.0)
	label.text = words
	add_child_autofree(label)
	return label


# How wide each row of `label` is drawn.
func _rows(label: Label) -> Array[float]:
	var wide: Array[float] = []
	for row: String in HudStyle.wrap(label.text, label.size.x - label.get_theme_stylebox(&"normal").get_minimum_size().x - HudStyle._space_px(label)):
		wide.append(HudStyle.text_px(row))
	return wide


# The first words of SAID, and a width, that leave one short word on a third row or a later one.
func _orphan() -> Array:
	var words: PackedStringArray = SAID.split(" ")
	for wide: float in range(int(WIDE), int(WIDE) + 60):
		for count: int in range(6, words.size()):
			var said: String = " ".join(words.slice(0, count))
			var rows: PackedStringArray = HudStyle.wrap(said, wide - 6.0)
			if rows.size() > 2 and rows.size() == HudStyle.wrap(said, wide).size() and HudStyle.text_px(rows[-1]) < wide * HudStyle.LAST_ROW_LEAST - 10.0:
				return [said, wide]
	return []


func test_a_short_word_is_not_left_alone_on_the_last_row() -> void:
	var found: Array = _orphan()
	assert_eq(found.size(), 2, "one short word is left over")
	if found.is_empty():
		return
	var orphan: String = found[0]
	var before: Array[float] = _rows(_label(orphan, found[1]))
	var label := _label(orphan, found[1])
	HudStyle.keep_rows(label)
	label.queue_redraw()
	await wait_process_frames(3)
	var after: Array[float] = _rows(label)
	assert_eq(after.size(), before.size(), "no row more")
	assert_gte(after[-1], before[-1] + 10.0, "the last row has company")
	assert_eq(label.get_line_count(), before.size())
	assert_eq(label.text, orphan, "the words are as they were")
	label.text = "Una sola fila"
	await wait_process_frames(3)
	assert_eq(label.get_theme_stylebox(&"normal").get_minimum_size().x, 0.0, "and with other words it has all its room again")


func test_rows_that_end_well_stay_where_they_were() -> void:
	var words: String = "Una brújula vieja que no mira al norte. Mira pa'l cayo que no sale en ningún mapa."
	assert_gte(_rows(_label(words))[-1], WIDE * HudStyle.LAST_ROW_LEAST)
	var label := _label(words)
	HudStyle.keep_rows(label)
	label.queue_redraw()
	await wait_process_frames(3)
	assert_false(label.has_theme_stylebox_override(&"normal"))


func test_words_as_wide_as_their_label_stay_on_their_row() -> void:
	var words: String = "Ese número no sirve pa' esto"
	for more: float in [0.0, 1.0, 5.0]:
		var label := _label(words, HudStyle.text_px(words) + more)
		assert_eq(label.get_line_count(), 1, "it fits")
		HudStyle.keep_rows(label)
		label.queue_redraw()
		await wait_process_frames(3)
		assert_eq(label.get_line_count(), 1, "and it still does, with %d px over" % more)


func test_no_word_of_the_hud_is_clipped_at_its_accents() -> void:
	for path: String in HUD_SCENES:
		var scene := (load(path) as PackedScene).instantiate()
		autofree(scene)
		for node: Node in scene.find_children("*", "Label", true, false):
			assert_false((node as Label).clip_text, "%s: %s" % [path, node.name])


func test_the_ring_of_the_last_row_is_whole() -> void:
	var scroll := ScrollContainer.new()
	scroll.size = Vector2(80.0, 50.0)
	scroll.follow_focus = true
	# The lists of the menus have this pixel round them, or the last row's ring has nowhere to be drawn.
	var pad := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_top", &"margin_right", &"margin_bottom"]:
		pad.add_theme_constant_override(side, 1)
	scroll.add_child(pad)
	var list := VBoxContainer.new()
	pad.add_child(list)
	var rows: Array[Button] = []
	for i: int in 8:
		var row := Button.new()
		row.text = str(i)
		row.custom_minimum_size.y = 16.0
		list.add_child(row)
		rows.append(row)
		MenuLook.follow_ring(scroll, row)
	add_child_autofree(scroll)
	await wait_process_frames(2)
	for row: Button in [rows[7], rows[3], rows[0]]:
		row.grab_focus()
		await wait_process_frames(2)
		var ring: Rect2 = row.get_global_rect().grow_individual(0.0, 1.0, 0.0, 1.0)
		assert_gte(ring.position.y, scroll.global_position.y, row.text)
		assert_lte(ring.end.y, scroll.get_global_rect().end.y, row.text)


func test_the_page_of_the_keys_opens_at_its_top() -> void:
	var screen := (load("res://scenes/shell/keys_screen.tscn") as PackedScene).instantiate() as KeysScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new())
	await wait_process_frames(4)
	assert_eq(screen.scroll.scroll_vertical, 0, "the first key and its ring are whole")
	assert_true(screen.key_buttons[KeyBinds.KEY_ACTIONS[0]].has_focus())


func test_a_list_held_by_a_finger_does_not_move() -> void:
	var scroll := ScrollContainer.new()
	scroll.size = Vector2(80.0, 50.0)
	var list := VBoxContainer.new()
	scroll.add_child(list)
	var rows: Array[Button] = []
	for i: int in 8:
		var row := Button.new()
		row.custom_minimum_size.y = 16.0
		list.add_child(row)
		rows.append(row)
		MenuLook.follow_ring(scroll, row)
	add_child_autofree(scroll)
	await wait_process_frames(2)
	scroll.follow_focus = false
	rows[3].grab_focus()
	await wait_process_frames(2)
	assert_eq(scroll.scroll_vertical, 0, "the finger holds it (PhoneFrame)")


func test_a_window_over_a_menu_stands_alone() -> void:
	var panel := PanelContainer.new()
	add_child_autofree(panel)
	MenuLook.hold_behind(panel, true)
	assert_false(panel.visible)
	MenuLook.hold_behind(panel, false)
	assert_true(panel.visible)


func test_an_empty_box_is_empty_in_a_run_too() -> void:
	var theme := load("res://scenes/ui/theme/game_theme.tres") as Theme
	for pair: Array in [[&"unchecked", "check_off_dark"], [&"checked", "check_on_dark"]]:
		var icon := theme.get_icon(pair[0], &"HudCheckBox") as Texture2D
		assert_string_contains(icon.resource_path, pair[1])
	var off: Image = theme.get_icon(&"unchecked", &"HudCheckBox").get_image()
	var middle: Color = off.get_pixel(off.get_width() / 2, off.get_height() / 2)
	var edge: float = 0.0
	for x: int in off.get_width():
		edge = maxf(edge, off.get_pixel(x, off.get_height() / 2).get_luminance() * off.get_pixel(x, off.get_height() / 2).a)
	assert_lt(middle.get_luminance() * middle.a, 0.3, "dark inside")
	assert_gt(edge, 0.6, "with a pale edge")


func test_a_bench_steps_out_from_under_the_hut() -> void:
	var hut := Rect2(100.0, 100.0, 11.0, 10.0)
	var raft := Rect2(112.0, 100.0, 12.0, 9.0)
	var bench := Rect2(103.0, 102.0, 9.0, 7.0)
	assert_eq(MapPage.beside(bench, []), bench, "alone it stays")
	var alone: Rect2 = MapPage.beside(bench, [hut])
	assert_false(alone.intersects(hut))
	assert_eq(alone.position, Vector2(112.0, 102.0), "a pixel clear, on the nearer side")
	var between: Rect2 = MapPage.beside(bench, [hut, raft])
	assert_false(between.intersects(hut) or between.intersects(raft))
	assert_eq(between.position.y, bench.position.y)


func test_a_count_stays_with_its_thing() -> void:
	assert_eq(LibretaPage._counts_kept("Te falta: 0/2 Cámara, 0/3 Soga."), "Te falta: 0/2\u00a0Cámara, 0/3\u00a0Soga.")
	assert_eq(LibretaPage._counts_kept("Día 3"), "Día 3")


func test_a_name_is_cut_at_a_word() -> void:
	for pair: Array in [["Ñico de la Loma1", "Ñico"], ["Papo", "Papo"], ["Dayana", "Dayana"], ["Maximiliano", "Maximili"], ["Ana Luisa Pérez", "Ana"], ["Juan Paz y Fe", "Juan Paz"], ["  Yuni ", "Yuni"], ["El Loco del Faro", "El Loco"]]:
		assert_eq(TeammatePointers.start_of(pair[0], 8), pair[1])


func test_the_page_with_the_keys_draws_them_and_breaks_none() -> void:
	var text := HudText.load_default()
	assert_string_starts_with(LibretaKeeper.how_to_play_text(text, "es", InputLabels.Device.KEYBOARD), "[W][A][S][D]: caminar.")
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for locale: String in LOCALES:
			Habla.set_locale(locale)
			for pad: int in [-1] + InputLabels.Pad.values():
				InputLabels.picked_pad = pad
				var device: InputLabels.Device = InputLabels.Device.KEYBOARD if pad < 0 else InputLabels.Device.GAMEPAD
				var line: String = LibretaKeeper.how_to_play_text(text, locale, device)
				for row: String in Letra.wrap(line, SignNote.snug_width(line, "")):
					assert_eq(row.count("["), row.count("]"), row)


func test_a_plate_keeps_off_names_while_there_is_a_side_for_it() -> void:
	var marks := PartyMarks.new()
	add_child_autofree(marks)
	var at := Vector2(320.0, 180.0)
	var size := Vector2(60.0, PartyMarks.PLATE_HEIGHT)
	var over: Rect2 = marks._beside(at, size, [])
	assert_lt(over.end.y, at.y, "over the spot")
	marks.spare = func() -> Array[Rect2]: return [over]
	var under: Rect2 = marks._beside(at, size, [])
	assert_gt(under.position.y, at.y, "under it, where a name stands over it")
	var all: Array[Rect2] = [Rect2(0.0, 0.0, 640.0, 360.0)]
	marks.spare = func() -> Array[Rect2]: return all
	assert_eq(marks._beside(at, size, [over]), under, "no side without names: the first without a window")
	assert_eq(marks._beside(at, size, all), over, "and over it when every side is taken")


func test_a_sleeper_under_a_palm_sees_its_crown() -> void:
	var overlay := RestOverlay.new()
	add_child_autofree(overlay)
	overlay.show_resting("Echando una siesta...", "", "Cualquier tecla pa' levantarte", "13:09")
	var who: Array[Dictionary] = [{"slot": 0, "pinta": ""}]
	overlay.show_sleepers(who, RestPicture.By.FIRE, 0.0)
	var fire: float = overlay.picture().position.y
	assert_eq(fire, RestOverlay.PICTURE_Y)
	overlay.show_sleepers(who, RestPicture.By.PALM, 0.0)
	assert_eq(overlay.picture().position.y, fire + RestOverlay.PALM_DOWN_PX)
	overlay.show_sleepers(who, RestPicture.By.BED, 0.0)
	assert_eq(overlay.picture().position.y, fire)


func test_a_mark_that_does_not_move_is_never_covered() -> void:
	var water := Rect2(112.0, 100.0, 6.0, 8.0)
	var bench := Rect2(108.0, 102.0, 9.0, 7.0)
	assert_eq(MapPage.beside(bench, [water]).position, Vector2(102.0, 102.0))


func test_the_page_with_the_keys_keeps_its_rows_when_it_moves() -> void:
	var foot := Foot.new()
	var card := (load("res://scenes/ui/libreta_card.tscn") as PackedScene).instantiate() as LibretaCard
	foot.add_child(card)
	add_child_autofree(foot)
	var text := HudText.load_default()
	for locale: String in LOCALES:
		for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
			Letra.size = size
			var page: String = LibretaKeeper.how_to_play_text(text, locale, InputLabels.Device.KEYBOARD)
			foot.at_y = 330.0
			card.show_page(text.line(&"controls_header", locale), page, 30.0, true)
			var rows: int = card.line_count()
			assert_eq(card.text_shown(), page, "the words as they came")
			for y: float in [296.0, 330.0]:
				var before: float = card.card_rect().end.y
				foot.at_y = y
				card._process(0.01)
				assert_ne(card.card_rect().end.y, before, "it moved")
				assert_eq(card.line_count(), rows, "with the rows it had")
			card.clear()


func test_a_line_of_a_talk_takes_no_row_more() -> void:
	var space: float = Letra.width_px(" ")
	var full: int = 0
	for words: String in ["Fiar, no le fío ni al sol, y mira que ese trabaja conmigo. Enséñame lo que traes.", SAID, "Dale."]:
		for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
			Letra.size = size
			space = Letra.width_px(" ")
			var rows: int = Letra.wrap(words, NpcTalkPanel.TEXT_WIDTH).size()
			var wide: float = NpcTalkPanel.text_px(words, rows)
			assert_lte(wide, NpcTalkPanel.TEXT_WIDTH)
			full += int(wide == NpcTalkPanel.TEXT_WIDTH)
			assert_lte(Letra.wrap(words, wide if wide == NpcTalkPanel.TEXT_WIDTH else wide - space).size(), rows, words)
	# One word wider than the row less a space keeps the whole width.
	Letra.size = Letra.Size.NORMAL
	var tight: String = "a"
	while Letra.width_px(tight) < NpcTalkPanel.TEXT_WIDTH - Letra.width_px(" "):
		tight += " a" if tight.length() % 3 == 0 else "a"
	assert_eq(NpcTalkPanel.text_px(tight, 1), NpcTalkPanel.TEXT_WIDTH)


func test_the_game_that_is_downloaded_breaks_its_rows_as_this_one() -> void:
	assert_eq(ProjectFile.value("internationalization/locale/include_text_server_data"), true, "without it the export knows no no-break space and breaks at other places")


# A HUD whose foot moves, as under a notice of two rows.
class Foot:
	extends Control

	var at_y: float = 330.0

	func foot_y() -> float:
		return at_y

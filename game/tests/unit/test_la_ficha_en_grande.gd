extends GutTest
## la-ficha-en-grande (ui-shell "Large text"): with "Grande" the item card, the item line, the crafting
## list and the trade, choice and set-piece panels are read in large letters too: every row of every
## item, recipe and set piece fits whole in both languages, no window covers another, and "Normal" puts
## each back. Exactly 1 player, offline.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const LOCALES: Array[String] = ["es", "en"]

var tuning: ItemCardTuning
var words: HudText
var session: CoopSession
var body: PlayerBody
var _locale_before: String = ""


func before_each() -> void:
	NetManager.start_solo()
	_locale_before = Habla.locale
	Letra.size = Letra.Size.LARGE
	tuning = load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
	words = HudText.load_default()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	Habla.locale = _locale_before
	Input.action_release(InventoryStrip.CARD_ACTION)
	NetManager.leave()


func _hud() -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	return hud


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


func _card(id: StringName, locale: String) -> ItemCardText:
	var held := InventorySlot.new()
	held.item_id = id
	held.count = 2
	held.uses_left = _item(id).durability
	return ItemCardText.build(_item(id), held, body, tuning, words, locale)


# How far the words of a row reach past `room` pixels, as a line for the message, or "".
func _over(what: String, row: String, room: float) -> String:
	return "" if Letra.width_px(row) <= room else "%s: \"%s\" is %d of %d px" % [what, row, int(Letra.width_px(row)), int(room)]


func test_every_card_fits_whole_in_large_letters() -> void:
	var room: float = tuning.rect(1, VIEW.size.x).size.x - 2.0 * tuning.pad_px
	var wrong := PackedStringArray()
	for id: StringName in GameState.content.list_ids(&"items"):
		for locale: String in LOCALES:
			var card: ItemCardText = _card(id, locale)
			if card.size() > tuning.max_rows or card.text().contains(ItemCardText.ELLIPSIS):
				wrong.append("%s (%s): cut" % [id, locale])
			for row: String in card.lines:
				var over: String = _over("%s (%s)" % [id, locale], row, room)
				if not over.is_empty():
					wrong.append(over)
	assert_eq(wrong, PackedStringArray())


func test_the_item_line_holds_every_name_with_its_key() -> void:
	var strip: InventoryStrip = _hud().strip
	var wrong := PackedStringArray()
	for locale: String in LOCALES:
		Habla.locale = locale
		for id: StringName in GameState.content.list_ids(&"items"):
			body.inventory.slots[0] = InventorySlot.new()
			body.inventory.slots[0].item_id = id
			body.inventory.slots[0].count = 1
			body.inventory.slots[0].uses_left = _item(id).durability
			strip.select(0)
			strip.refresh()
			var over: String = _over("%s (%s)" % [id, locale], strip.item_line.text, InventoryStrip.LINE_WIDTH_PX)
			if not over.is_empty() or strip.item_line.text.is_empty():
				wrong.append("%s (%s): %s" % [id, locale, over])
	assert_eq(wrong, PackedStringArray())


func test_no_window_covers_another_and_normal_puts_them_back() -> void:
	var hud := _hud()
	var strip: InventoryStrip = hud.strip
	for id: StringName in [&"coco", &"machete", &"fish_raw"]:
		body.inventory.add(id, 1)
	Input.action_press(InventoryStrip.CARD_ACTION)
	strip.select(1)
	strip.refresh()
	strip._process(0.016)
	strip.notice.show_line("No hay na' que hacer aquí")
	assert_true(strip.card_shown())
	var line: Rect2 = strip.item_line_panel.get_global_rect()
	assert_eq(line.size.y, Letra.row_px())
	assert_false(line.intersects(strip.strip_rect()), "the line is clear of the slots")
	var notice: Rect2 = strip.notice.panel.get_global_rect()
	assert_false(notice.intersects(line), "the notice %s is clear of the line %s" % [notice, line])
	var windows: Dictionary[String, Rect2] = {
		"the card": strip.card.get_global_rect(),
		"the tallest card": ItemCard.card_rect(tuning.max_rows, tuning),
		"the crafting list": CraftList.window(),
		"the panels": HudHoldPanel.tallest(),
	}
	for what: String in windows:
		assert_true(VIEW.encloses(windows[what]), "%s is inside the view" % what)
		assert_false(windows[what].intersects(notice), "%s %s is clear of the notice row %s" % [what, windows[what], notice])
		assert_false(windows[what].intersects(line), "%s is clear of the item line" % what)
		assert_false(windows[what].intersects(hud.meters.panel_rect()), "%s %s is clear of the meters %s" % [what, windows[what], hud.meters.panel_rect()])
		assert_false(windows[what].intersects((hud.get_node(^"PhasePanel") as Control).get_global_rect()), "%s is clear of the clock" % what)
	assert_gt(strip.card.z_index, 0, "the card reads over the libreta's, which it may reach")
	assert_gt(hud.craft_list.z_index, 0, "and so does the crafting list")
	Letra.size = Letra.Size.NORMAL
	strip.refresh()
	strip._process(0.016)
	assert_eq(strip.item_line_panel.get_global_rect().size.y, InventoryStrip.LINE_HEIGHT)
	assert_eq(strip.card.get_global_rect().size.x, tuning.width_px)
	assert_false(strip.item_line.has_theme_font_override(&"font"))
	assert_eq(CraftList.window(), CraftList.RECT)
	assert_true(HudHoldPanel.RECT.encloses(HudHoldPanel.tallest()))


func test_the_crafting_list_names_every_recipe_whole() -> void:
	var room: float = CraftList.names_px()
	var wrong := PackedStringArray()
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		for locale: String in LOCALES:
			var over: String = _over("%s (%s)" % [id, locale], recipe.get_display_name(locale), room)
			if not over.is_empty():
				wrong.append(over)
	assert_eq(wrong, PackedStringArray())


func test_every_set_piece_fits_the_panel_in_large_letters() -> void:
	var panel: Rect2 = HudHoldPanel.tallest()
	var room: float = panel.size.x - 2.0 * HudHoldPanel.PADDING.x
	var wrong := PackedStringArray()
	var pieces: int = 0
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		var piece := GameState.content.get_entry(&"set_pieces", id) as SetPieceData
		pieces += 1
		for locale: String in LOCALES:
			for row: String in SetPieceRows.rows_for(piece, piece.choices, locale):
				var over: String = _over("%s (%s)" % [id, locale], row, room)
				if not over.is_empty():
					wrong.append(over)
	assert_gt(pieces, 5)
	assert_eq(wrong, PackedStringArray())


func test_an_open_panel_takes_the_size_picked() -> void:
	var panel := HudHoldPanel.new()
	add_child_autofree(panel)
	# con-su-dibujo: the window is as tall as its rows, so it is filled first.
	for index: int in HudHoldPanel.PANEL_LINES:
		panel._set_row(index, "Fila %d" % index)
	panel._lay_out()
	var row: Label = panel._rows[HudHoldPanel.FOOT_ROW]
	assert_true(row.has_theme_font_override(&"font"), "large when made with Grande")
	assert_true(panel.panel_rect().encloses(Rect2(row.position, row.size)), "the last row is inside")
	assert_eq(row.position.y - panel._rows[HudHoldPanel.FOOT_ROW - 1].position.y, Letra.LIST_ROW_PX[Letra.Size.LARGE] + HudHoldPanel.GAP_PX[Letra.Size.LARGE])
	Letra.size = Letra.Size.NORMAL
	panel._lay_out()
	assert_false(row.has_theme_font_override(&"font"))
	assert_eq(panel._panel.size, HudHoldPanel.RECT.size, "every row, the normal size")
	assert_true(HudHoldPanel.RECT.encloses(Rect2(row.position, row.size)))

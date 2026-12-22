extends GutTest
## inventory-hud "Inventory strip", "Slot contents", "The selected item's line" and "Strip follows
## the host", with exactly 1 player except where a teammate is the point: 12 slots of 26×26 px in
## the bottom band, the item line, the refusal line and the weight on HUD panels, and a strip that
## redraws on the frame the inventory changes.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const STRIP_SCENE: PackedScene = preload("res://scenes/ui/inventory_strip.tscn")
## The kit's sun yellow (#fbf236), the selected slot's outer ring (hud-window-kit design D2, D6).
const SUN_YELLOW: Color = Color(0.98431373, 0.94901961, 0.21176471, 1.0)
const SELECTED_PIECE: String = "res://assets/art/ui/slot_selected.png"
const HERE: Vector2 = Vector2(100.0, 100.0)


func before_each() -> void:
	NetManager.start_solo()


func _session(extra: Array[int] = []) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	for peer_id: int in extra:
		session._add_player(peer_id)
		session.roster[peer_id] = "Papo"
	for peer_id: int in session.peer_ids():
		session.body(peer_id).player_input.enabled = false
	session.body(CoopSession.HOST_ID).global_position = HERE
	return session


func _hud(session: CoopSession, local_peer: int = 1) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, local_peer, session.peer_ids().size() == 1)
	return hud


func _joypad_button() -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_Y
	event.pressed = true
	return event


func _key_press(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = true
	return event


# --- layout ----------------------------------------------------------------------------------

func test_twelve_slots_of_26_px_across_the_bottom_band() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	assert_eq(strip.slot_count(), 12)
	assert_eq(strip.slot_view(0).get_global_rect(), Rect2(153.0, 330.0, 26.0, 26.0))
	assert_eq(strip.slot_view(1).get_global_rect().position, Vector2(181.0, 330.0), "2 px apart")
	assert_eq(strip.slot_view(11).get_global_rect().end, Vector2(487.0, 356.0))
	assert_eq(strip.strip_rect(), Rect2(153.0, 330.0, 334.0, 26.0))


func test_thirteen_slots_with_the_experiencia_slot() -> void:
	var session := _session()
	session.body(1).inventory.slots.append(InventorySlot.new())
	var hud := _hud(session)
	assert_eq(hud.strip.slot_count(), 13)
	assert_eq(hud.strip.strip_rect(), Rect2(139.0, 330.0, 362.0, 26.0))
	assert_eq(hud.strip.weight_panel.get_global_rect().position, Vector2(505.0, 339.0))
	assert_eq(hud.strip.slot_view(12).key_label.text, "", "no number key for the 13th slot")


func test_the_strip_and_its_lines_sit_on_hud_panels() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	strip.body.inventory.add(&"coco", 1)
	strip.refresh()
	var panels: Dictionary[String, PanelContainer] = {
		"strip": strip.panel,
		"item line": strip.item_line_panel,
		"refusal line": hud.notice.panel,
		"weight": strip.weight_panel,
	}
	for piece: String in panels:
		var expected: StringName = &"HudStripBack" if piece == "strip" else &"HudPanelThin"
		assert_eq(panels[piece].theme_type_variation, expected, piece)
		assert_eq(panels[piece].mouse_filter, Control.MOUSE_FILTER_IGNORE, piece)
	assert_eq(strip.panel.get_global_rect(), strip.strip_rect())
	# el-tablero: the lines beside the strip are as wide as their words.
	assert_eq(strip.item_line_panel.get_global_rect().position.y, 318.0)
	assert_almost_eq(strip.item_line_panel.get_global_rect().get_center().x, 320.0, 1.0, "over the strip's middle")
	assert_almost_eq(strip.item_line_panel.size.x, HudStyle.text_px(strip.item_line.text) + 2.0 * InventoryStrip.WORDS_PAD, 1.0)
	assert_eq(hud.notice.panel.get_global_rect().position.y, 306.0)
	assert_almost_eq(hud.notice.panel.get_global_rect().get_center().x, 320.0, 1.0, "in the middle of the view")
	assert_eq(strip.weight_panel.get_global_rect().position, Vector2(491.0, 339.0))
	assert_almost_eq(strip.weight_panel.size.x, HudStyle.text_px(strip.weight_label.text) + 2.0 * InventoryStrip.WORDS_PAD, 1.0)
	assert_eq(strip.item_line.get_global_rect(), strip.item_line_panel.get_global_rect())
	assert_eq(strip.weight_label.get_global_rect().position, Vector2(491.0 + InventoryStrip.WORDS_PAD, 339.0))


func test_the_band_overlaps_no_other_panel() -> void:
	var hud := _hud(_session([7] as Array[int]))
	hud.refresh()
	var others: Array[Rect2] = [
		hud.meters.panel_rect(),
		(hud.get_node(^"PhasePanel") as Control).get_global_rect(),
		hud.teammates_panel.get_global_rect(),
	]
	var band: Array[Rect2] = [
		hud.strip.strip_rect(),
		hud.strip.item_line_panel.get_global_rect(),
		hud.notice.panel.get_global_rect(),
		hud.strip.weight_panel.get_global_rect(),
	]
	var view := Rect2(0.0, 0.0, 640.0, 360.0)
	for piece: Rect2 in band:
		assert_true(view.encloses(piece), "inside the view: %s" % piece)
		assert_true(piece.position.y >= 306.0, "in the bottom band: %s" % piece)
		for other: Rect2 in others:
			assert_false(piece.intersects(other), "%s clear of %s" % [piece, other])


# --- slot contents ---------------------------------------------------------------------------

func test_a_stack_a_tool_and_an_empty_slot() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	var inventory := strip.body.inventory
	inventory.add(&"coco", 3)
	inventory.add(&"knife", 1, 39)
	var coco := strip.slot_view(0)
	assert_true(coco.selected, "screen slot 1 is selected")
	assert_eq(StripIcon.item_shown(coco), "coco")
	assert_eq(coco.name_label.text, "", "no letters under an icon")
	assert_eq(coco.count_label.text, "3")
	assert_eq(coco.count_digits.text, "3", "drawn in the small digits")
	assert_eq(coco.key_label.text, "1", "the selected slot's key")
	assert_eq(coco.key_digits.text, "1")
	assert_eq(coco.icon.position, Vector2(5.0, 4.0), "the icon at (5,4)")
	var knife := strip.slot_view(1)
	assert_eq(StripIcon.item_shown(knife), "knife")
	assert_eq(knife.count_label.text, "39", "uses left")
	assert_eq(knife.key_label.text, "", "no key on a slot that is not selected")
	assert_eq(knife.key_digits.text, "")
	var empty := strip.slot_view(2)
	assert_eq(StripIcon.item_shown(empty), "")
	assert_eq(empty.name_label.text, "")
	assert_eq(empty.count_label.text, "")
	assert_false(empty.icon.visible)
	assert_eq(empty.key_label.text, "", "an empty slot shows only its well")
	assert_eq(empty.theme_type_variation, &"HudSlotEmpty", "its dark hollow, no lit well")
	assert_eq(strip.weight_label.text, "Peso 2,5/30")


# hud-window-kit design D6: the key follows the selection, on the keyboard only.
func test_the_key_follows_the_selection() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	get_viewport().push_input(_key_press(KEY_4))
	await wait_process_frames(1)
	assert_eq(strip.selected, 3, "4 selects screen slot 4")
	for i: int in strip.slot_count():
		var expected: String = "4" if i == 3 else ""
		assert_eq(strip.slot_view(i).key_label.text, expected, "slot %d's key" % (i + 1))
	strip.select(10)
	assert_eq(strip.slot_view(10).key_digits.text, "-", "slot 11's key is -")
	strip.select(11)
	assert_eq(strip.slot_view(11).key_digits.text, "=", "slot 12's key is =")
	assert_eq(strip.slot_view(10).key_digits.text, "", "and slot 11's is gone")


# inventory-hud "Slot contents": no digit pixel inside the icon's 16x16 square.
func test_no_digit_pixel_inside_the_icon() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	var inventory := strip.body.inventory
	inventory.add(&"coco", 7)
	inventory.add(&"driftwood", 40)
	inventory.add(&"knife", 1, 39)
	for count: String in ["7", "40", "100"]:
		var slot := strip.slot_view(0)
		slot.count_digits.show_text(count)
		for glyph: Rect2 in slot.count_digits.glyph_rects():
			assert_false(glyph.intersects(StripSlot.ICON_RECT), "%s: %s clear of the icon" % [count, glyph])
			assert_true(Rect2(Vector2(2.0, 2.0), Vector2(22.0, 23.0)).encloses(glyph), "%s: %s inside the well" % [count, glyph])
		assert_eq(slot.count_digits.glyph_rects().back().end.x, 24.0, "%s: the last glyph ends at x 23" % count)
	for key: String in ["1", "0", "-", "="]:
		var slot := strip.slot_view(0)
		slot.key_digits.show_text(key)
		for glyph: Rect2 in slot.key_digits.glyph_rects():
			assert_false(glyph.intersects(StripSlot.ICON_RECT), "key %s: clear of the icon" % key)


# inventory-hud "Slot contents": black icon rims read on the well.
func test_black_rims_read_on_the_well() -> void:
	var fill: Color = HudContrast.centre_color("res://assets/art/ui/slot_well.png")
	assert_gte(HudContrast.ratio(Color.BLACK, fill), 5.0, "black on the well's fill")
	var selected_fill: Color = HudContrast.centre_color("res://assets/art/ui/slot_selected.png")
	assert_gte(HudContrast.ratio(Color.BLACK, selected_fill), 5.0, "and on the selected slot's")


# Solo, offline, one player: a strip with seven items draws keys, counts and icons as the spec says.
func test_solo_strip_with_seven_items() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	var inventory := strip.body.inventory
	for id: StringName in [&"knife", &"coco", &"driftwood", &"rope", &"dry_grass", &"rain_cup", &"tarp"]:
		inventory.add(id, 1)
	strip.select(1)
	var keyed: int = 0
	for i: int in strip.slot_count():
		if not strip.slot_view(i).key_label.text.is_empty():
			keyed += 1
	assert_eq(keyed, 1, "one key, on the selected slot")
	assert_eq(strip.slot_view(1).key_digits.text, "2")
	assert_eq(strip.slot_view(1).theme_type_variation, &"HudSlotSelected")


func test_an_item_without_an_icon_shows_its_first_three_letters() -> void:
	var hud := _hud(_session())
	var inventory := hud.strip.body.inventory
	var plain := ItemData.new()
	plain.id = &"sin_icono"
	plain.name_es = "Sin icono"
	plain.name_en = "No icon"
	inventory.register(plain)
	inventory.add(&"sin_icono", 1)
	var slot := hud.strip.slot_view(0)
	assert_eq(slot.name_label.text, "Sin", "the three-letter fallback")
	assert_false(slot.icon.visible)
	assert_eq(StripIcon.item_shown(slot), "")


func test_a_single_item_shows_no_count() -> void:
	var hud := _hud(_session())
	hud.strip.body.inventory.add(&"driftwood", 1)
	assert_eq(StripIcon.item_shown(hud.strip.slot_view(0)), "driftwood")
	assert_eq(hud.strip.slot_view(0).count_label.text, "")


func test_no_slot_keys_after_a_gamepad_button() -> void:
	var hud := _hud(_session())
	hud.strip.body.inventory.add(&"coco", 1)
	get_viewport().push_input(_joypad_button())
	for i: int in hud.strip.slot_count():
		assert_eq(hud.strip.slot_view(i).key_label.text, "", "slot %d" % (i + 1))
	get_viewport().push_input(_key_press(KEY_W))
	assert_eq(hud.strip.slot_view(0).key_label.text, "1", "back on the keyboard")


func test_the_selected_slot_has_the_sun_yellow_frame() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	strip.body.inventory.add(&"coco", 1)
	strip.body.inventory.add(&"knife", 1, 39)
	assert_eq(strip.selected, 0, "screen slot 1 starts selected")
	strip.select(1)
	assert_true(strip.slot_view(1).selected)
	assert_false(strip.slot_view(0).selected)
	assert_eq(strip.slot_view(1).theme_type_variation, &"HudSlotSelected")
	assert_eq(strip.slot_view(0).theme_type_variation, &"HudSlot")
	var frame := strip.slot_view(1).get_theme_stylebox(&"panel") as StyleBoxTexture
	assert_not_null(frame)
	if frame != null:
		assert_eq(frame.texture.resource_path, SELECTED_PIECE)
	var piece: Image = ArtChecks.read_png(SELECTED_PIECE)
	assert_not_null(piece)
	if piece != null:
		assert_true(piece.get_pixel(3, 0).is_equal_approx(SUN_YELLOW), "the ring's outer row is the sun yellow")
		assert_true(HudStyle.SUN.is_equal_approx(SUN_YELLOW), "HudStyle.SUN is the same yellow")


# el-tablero, one player offline: what the player carries is lit, what is free is dark, and the ring
# of the selected slot stays on both.
func test_a_filled_slot_is_lit_and_an_empty_one_is_dark() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	var inventory := strip.body.inventory
	assert_eq(strip.slot_view(0).theme_type_variation, &"HudSlotSelectedEmpty", "empty-handed, the first slot is ringed")
	assert_eq(strip.slot_view(1).theme_type_variation, &"HudSlotEmpty")
	inventory.add(&"coco", 1)
	inventory.add(&"driftwood", 1)
	strip.refresh()
	assert_eq(strip.slot_view(0).theme_type_variation, &"HudSlotSelected")
	assert_eq(strip.slot_view(1).theme_type_variation, &"HudSlot")
	assert_eq(strip.slot_view(2).theme_type_variation, &"HudSlotEmpty", "the next free one")
	inventory.remove_id(&"driftwood")
	strip.refresh()
	assert_eq(strip.slot_view(1).theme_type_variation, &"HudSlotEmpty", "spent, dark again")
	var ring: Image = ArtChecks.read_png("res://assets/art/ui/slot_selected_empty.png")
	assert_true(ring.get_pixel(3, 0).is_equal_approx(SUN_YELLOW), "the same ring")
	var lit: float = HudContrast.centre_color("res://assets/art/ui/slot_well.png").get_luminance()
	var dark: float = HudContrast.centre_color("res://assets/art/ui/slot_empty.png").get_luminance()
	assert_gt(lit, dark + 0.2, "told apart by how light they are, not by hue alone")


func test_slots_never_take_focus() -> void:
	var hud := _hud(_session())
	for i: int in hud.strip.slot_count():
		assert_eq(hud.strip.slot_view(i).focus_mode, Control.FOCUS_NONE)
		assert_eq(hud.strip.slot_view(i).mouse_filter, Control.MOUSE_FILTER_STOP, "a slot takes clicks")


# --- the selected item's line ------------------------------------------------------------------

func test_name_key_and_verb() -> void:
	var hud := _hud(_session())
	var strip := hud.strip
	strip.body.inventory.add(&"coco", 1)
	strip.body.inventory.add(&"driftwood", 1)
	strip.select(0)
	strip.refresh()
	assert_eq(strip.item_line.text, "Coco · [F] Beber · [G] Soltar")
	strip.select(1)
	strip.refresh()
	assert_eq(strip.item_line.text, "Madera de la costa · [G] Soltar")
	strip.select(2)
	strip.refresh()
	assert_eq(strip.item_line.text, "")
	assert_false(strip.item_line_panel.visible, "no line for an empty slot")


func test_the_line_on_a_gamepad_shows_x() -> void:
	var hud := _hud(_session())
	hud.strip.body.inventory.add(&"coco", 1)
	get_viewport().push_input(_joypad_button())
	hud.strip.refresh()
	assert_eq(hud.strip.item_line.text, "Coco · [X] Beber · [Y] Soltar")


func test_the_longest_line_cuts_the_teammates_name() -> void:
	var session := _session([7] as Array[int])
	session.roster[7] = "Mamá Nilda Gómez"
	assert_eq(session.roster[7].length(), 16)
	var papo := session.body(7)
	papo.global_position = HERE + Vector2(8.0, 0.0)
	papo.meters.downed = true
	var hud := _hud(session)
	var strip := hud.strip
	strip.body.inventory.add(&"rain_cup", 1)
	strip.refresh()
	assert_string_starts_with(strip.item_line.text, "Vaso de agua de lluvia · [F] Beber: Mamá Nilda Gómez", "the longest name, whole")
	assert_lte(HudStyle.text_px(strip.item_line.text), InventoryStrip.LINE_WIDTH_PX)
	var line := InventoryStrip.item_line_text("Un vaso plástico con agua de lluvia de anoche", "F", "Beber", "Mamá Nilda Gómez")
	assert_lte(HudStyle.text_px(line), InventoryStrip.LINE_WIDTH_PX)
	assert_true(line.begins_with("Un vaso plástico con agua de lluvia de anoche · [F] Beber: Mam"), line)
	assert_true(line.ends_with("…"), line)
	assert_eq(strip.item_line.get_line_count(), 1, "one line")
	assert_eq(strip.item_line.autowrap_mode, TextServer.AUTOWRAP_OFF, "never wraps onto the strip")


func test_a_short_teammate_name_is_kept_whole() -> void:
	assert_eq(InventoryStrip.item_line_text("Vaso de agua de lluvia", "F", "Beber", "Papo"), "Vaso de agua de lluvia · [F] Beber: Papo")


func test_a_long_item_name_is_cut_after_the_teammate() -> void:
	var line := InventoryStrip.item_line_text("Un nombre de cosa larguísimo de verdad, de los que no caben", "F", "Beber", "Papo")
	assert_lte(HudStyle.text_px(line), InventoryStrip.LINE_WIDTH_PX)
	assert_true(line.ends_with(" · [F] Beber: …"), line)
	var alone := InventoryStrip.item_line_text("Un nombre de cosa larguísimo de verdad, sí señor, de los que no caben en ningún lao", "", "", "")
	assert_true(alone.begins_with("Un nombre de cosa larguísimo de verdad, sí señor") and alone.ends_with("…"), alone)
	assert_lte(HudStyle.text_px(alone), InventoryStrip.LINE_WIDTH_PX)


func test_the_weight_uses_a_decimal_comma() -> void:
	var text := HudText.load_default()
	assert_eq(InventoryStrip.weight_text(2.5, 30.0, text, "es"), "Peso 2,5/30")
	assert_eq(InventoryStrip.weight_text(4.5, 30.0, text, "es"), "Peso 4,5/30")
	assert_eq(InventoryStrip.weight_text(0.0, 30.0, text, "es"), "Peso 0/30")
	assert_eq(InventoryStrip.weight_text(12.0, 30.0, text, "en"), "Load 12/30")


# --- following the inventory ---------------------------------------------------------------

func test_a_solo_pick_up_shows_on_the_same_frame() -> void:
	var session := _session()
	var hud := _hud(session)
	var me := session.body(1)
	var coconut := session.spawn_pickup(&"coco", 1, me.position + Vector2(4.0, 0.0))
	assert_eq(StripIcon.item_shown(hud.strip.slot_view(0)), "")
	(coconut.get_node(^"Interactable") as Interactable).use(me)
	assert_eq(me.inventory.slots[0].item_id, &"coco", "inventory slot 0 holds it")
	assert_eq(StripIcon.item_shown(hud.strip.slot_view(0)), "coco", "screen slot 1 shows it at once")
	assert_eq(hud.strip.weight_label.text, "Peso 0,5/30")


func test_a_gull_taking_the_only_coconut_empties_its_slot_at_once() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	var body := rig.player(Vector2i(4, 9))
	body.inventory.add(&"coco", 1)
	var strip := STRIP_SCENE.instantiate() as InventoryStrip
	add_child_autofree(strip)
	strip.bind(body)
	strip.select(0)
	assert_eq(StripIcon.item_shown(strip.slot_view(0)), "coco")
	rig.creature(&"seagull", Vector2i(4, 5))
	var left_s: float = 10.0
	while body.inventory.count_id(&"coco") > 0 and left_s > 0.0:
		rig.run(CreatureRig.STEP_S)
		left_s -= CreatureRig.STEP_S
	assert_eq(body.inventory.count_id(&"coco"), 0, "the gull took it")
	assert_eq(StripIcon.item_shown(strip.slot_view(0)), "", "the slot is empty on the same step")
	assert_eq(strip.selected, 0, "and stays selected")
	assert_true(strip.slot_view(0).selected)


func test_a_reclaimed_body_fills_the_strip() -> void:
	var session := _session([7] as Array[int])
	var reclaimed := session.body(7)
	reclaimed.inventory.add(&"driftwood", 2)
	var hud := _hud(session, 9)
	assert_null(hud.strip.body, "no body of its own yet")
	session._rebind_body(7, 9)
	assert_same(hud.strip.body, reclaimed)
	assert_eq(StripIcon.item_shown(hud.strip.slot_view(0)), "driftwood")
	assert_eq(hud.strip.slot_view(0).count_label.text, "2")


func test_the_old_body_no_longer_redraws_the_strip() -> void:
	var session := _session([7] as Array[int])
	var hud := _hud(session)
	var other := session.body(7)
	hud.strip.bind(other, session)
	session.body(1).inventory.add(&"coco", 1)
	assert_eq(StripIcon.item_shown(hud.strip.slot_view(0)), "", "the first body is unbound")


func test_hidden_once_the_player_has_left_the_island() -> void:
	var session := _session()
	var hud := _hud(session)
	session.body(1).inventory.add(&"coco", 1)
	hud.strip._process(0.0)
	assert_true(hud.strip.visible)
	session.body(1).left_island = true
	hud.strip._process(0.0)
	assert_false(hud.strip.visible, "no strip and no lines")
	assert_false(hud.strip.is_visible_in_tree())
	assert_false(hud.notice.is_visible_in_tree())


func test_hidden_once_the_body_is_gone() -> void:
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(4, 9))
	var strip := STRIP_SCENE.instantiate() as InventoryStrip
	add_child_autofree(strip)
	strip.bind(body)
	body.free()
	strip._process(0.0)
	assert_false(strip.visible)
	strip.refresh()
	assert_false(strip.visible, "reads no freed body")

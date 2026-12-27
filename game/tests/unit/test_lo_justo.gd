extends GutTest
## lo-justo, with exactly 1 player, offline: what the HUD says stands in a window as wide as its words, in even
## rows; a page of the libreta waits for the window the player opened; the rest hint waits for a window on its strip.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const CARD_SCENE: PackedScene = preload("res://scenes/ui/libreta_card.tscn")
const LONG_ES: String = "¡Los cangrejos, caballero! Pa'l agua o pa' la candela, que vienen del mangle y no preguntan."
const LONG_EN: String = "The crabs, everybody! Into the water or to the fire, they come from the mangrove and they don't ask."
const MIDDLE: float = 320.0

# Freed before the session it reads.
var hud: RunHud = null
var session: CoopSession = null
var keeper: RestKeeper = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	if is_instance_valid(hud):
		hud.free()
	hud = null
	WeatherManager.stop()
	NetManager.leave()


## A solo run's HUD over a session with its rest keeper.
func _run() -> void:
	session = (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	keeper = RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [])
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, true)


func _page(body: String) -> LibretaCard:
	var card := CARD_SCENE.instantiate() as LibretaCard
	hud.add_child(card)
	card.set_process(false)
	card.show_page("Día 1 · Milla 0", body, 5.0)
	return card


# --- the width ---------------------------------------------------------------------------------

func test_a_row_is_as_wide_as_its_words() -> void:
	assert_eq(HudStyle.snug_px("Eso no se come.", 400.0), HudStyle.text_px("Eso no se come."))
	assert_eq(HudStyle.snug_px("", 400.0), 0.0)
	assert_eq(HudStyle.balance("Eso no se come.", 400.0), PackedStringArray(["Eso no se come."]))


func test_a_long_text_breaks_into_even_rows_and_keeps_every_word() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for text: String in [LONG_ES, LONG_EN]:
			for width: float in [160.0, 226.0, 330.0]:
				var wrapped: PackedStringArray = Letra.wrap(text, width)
				var rows: PackedStringArray = Letra.balance(text, width)
				assert_eq(rows.size(), wrapped.size(), "no taller: %s" % rows)
				assert_eq(" ".join(rows), text, "no word lost")
				assert_lte(Letra.widest_px(rows), width)
				assert_lte(Letra.widest_px(rows), Letra.widest_px(wrapped), "never wider than it was")
				assert_gt(Letra.width_px(rows[-1]), Letra.widest_px(rows) * 0.45, "no row with one word: %s" % rows)


func test_a_line_break_in_the_text_stays_one() -> void:
	var rows: float = HudStyle.snug_px("Uno.\nDos y tres.", 200.0)
	assert_eq(rows, HudStyle.text_px("Dos y tres."), "the widest of the two")


# A Label counts the space after a row's last word, so it needs that much more to break as `balance` does.
func test_a_label_breaks_its_rows_as_they_were_measured() -> void:
	for text: String in [LONG_ES, LONG_EN]:
		var label := Label.new()
		label.add_theme_font_override(&"font", HudStyle.FONT)
		label.add_theme_font_size_override(&"font_size", HudStyle.FONT_PX)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child_autofree(label)
		label.size = Vector2(Letra.label_px(text, 226.0), 10.0)
		label.text = text
		assert_eq(label.get_line_count(), Letra.balance(text, 226.0).size(), text)


# --- the windows -------------------------------------------------------------------------------

func test_solo_a_short_notice_and_a_long_one() -> void:
	_run()
	hud.notice.show_line("Eso no se come.", 5.0)
	await wait_process_frames(2)
	var short: Rect2 = hud.notice.panel.get_global_rect()
	assert_eq(short.size.x, HudStyle.text_px("Eso no se come.") + 2.0 * HudStyle.WORDS_PAD)
	assert_almost_eq(short.get_center().x, MIDDLE, 1.0)
	hud.notice.show_line(LONG_ES, 5.0)
	await wait_process_frames(2)
	var rows: PackedStringArray = hud.notice.line.text.split("\n")
	assert_eq(rows.size(), 2)
	assert_eq(" ".join(rows), LONG_ES)
	assert_gte(minf(HudStyle.text_px(rows[0]), HudStyle.text_px(rows[1])), HudStyle.widest_px(rows) * 0.5, "even rows: %s" % rows)
	assert_almost_eq(hud.notice.panel.get_global_rect().get_center().x, MIDDLE, 1.0)


func test_solo_a_short_sign_is_a_small_card_with_its_words_whole() -> void:
	_run()
	var board := IslandSign.new()
	board.line_es = "Dos palos cruzados. Ni nombre, ni fecha."
	board.line_en = "Two crossed sticks. No name, no date."
	add_child_autofree(board)
	session.body(CoopSession.HOST_ID).global_position = board.global_position
	hud.sign_note.open(board)
	var rect: Rect2 = hud.sign_note.card_rect()
	assert_lt(rect.size.x, SignNote.WIDTH)
	assert_almost_eq(rect.get_center().x, MIDDLE, 1.0)
	assert_eq(hud.sign_note.text_shown(), board.line_es)


# --- nothing covered ----------------------------------------------------------------------------

func test_a_card_of_any_width_has_its_middle_where_the_widest_one_has_it() -> void:
	for words: String in ["Ya.", "El vecino te consiguió las cámaras", "El vecino te consiguió las cámaras."]:
		var wide: float = SignNote.snug_width(words, "")
		assert_eq(SignNote.left_of(wide) + wide / 2.0, SignNote.left() + SignNote.text_width() / 2.0, words)


func test_solo_a_page_waits_for_the_crafting_list() -> void:
	_run()
	var card := _page("Son noventa millas.")
	assert_true(card.visible)
	var left: float = card.time_left()
	# The list as it opens: over the middle of the view, the page's place included.
	hud.craft_list.visible = true
	hud.craft_list.panel.visible = true
	hud.craft_list.panel.position = card.card_rect().position
	hud.craft_list.panel.size = Vector2(200.0, 120.0)
	assert_true(hud.opened_over(card.card_rect()))
	card._process(1.0)
	assert_false(card.visible, "no page over the list")
	assert_eq(card.time_left(), left, "its reading time stands still")
	hud.craft_list.panel.visible = false
	card._process(0.1)
	assert_true(card.visible, "and it shows once the list is closed")
	assert_almost_eq(card.time_left(), left - 0.1, 0.001)


func test_solo_the_rest_hint_waits_for_the_page_and_a_told_line_steps_under_it() -> void:
	_run()
	var overlay: RestOverlay = keeper.overlay
	overlay.hint("[R] Echar una siesta")
	overlay._process(0.0)
	assert_true(overlay._line_panel.visible, "on its strip")
	var card := _page("Son noventa millas.\nY nadie las cuenta dos veces.")
	await wait_process_frames(2)
	overlay._process(0.0)
	assert_false(overlay._line_panel.visible, "the hint stands as long as the place does: it waits")
	overlay.note("No se puede acostar aquí.", 5.0)
	overlay._process(0.0)
	assert_true(overlay._line_panel.visible, "a line told once does not")
	assert_gt(overlay.line_rect().position.y, card.card_rect().end.y, "it stands under the page")
	card.clear()
	overlay._process(6.0)
	overlay.hint("[R] Echar una siesta")
	overlay._process(0.0)
	assert_true(overlay._line_panel.visible, "the hint is back")
	assert_eq(overlay.line_rect().position.y, RestOverlay.LINE_RECT.position.y)


func test_solo_a_page_at_the_foot_stands_over_a_notice_of_two_rows() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		_run()
		var card := CARD_SCENE.instantiate() as LibretaCard
		hud.add_child(card)
		card.set_process(false)
		card.show_page("Día 1 · Milla 0", "Son noventa millas.", 5.0, true)
		card._process(0.1)
		assert_eq(card.card_rect().end.y, LibretaCard.SEA_BOTTOM_Y)
		hud.notice.show_line(LONG_ES, 5.0)
		await wait_seconds(0.2)
		card._process(0.1)
		assert_eq(hud.notice.rows(), 2)
		assert_false(card.card_rect().intersects(hud.notice.panel.get_global_rect()), "%s over %s" % [card.card_rect(), hud.notice.panel.get_global_rect()])
		hud.free()
		hud = null
		session.free()


func test_solo_a_note_under_the_clock_waits_behind_a_sign() -> void:
	_run()
	hud.note_label.show_text("Una brújula vieja que no mira al norte.")
	var board := IslandSign.new()
	board.line_es = "Dos palos cruzados. Ni nombre, ni fecha."
	add_child_autofree(board)
	session.body(CoopSession.HOST_ID).global_position = board.global_position
	hud.sign_note.open(board)
	await wait_process_frames(3)
	assert_eq(hud.note_label.self_modulate.a, 0.0, "not drawn behind the sign")
	var left: float = hud.note_label.time_left_s
	hud.note_label.step(1.0)
	assert_eq(hud.note_label.time_left_s, left, "and its time stands still")
	hud.sign_note.close()
	await wait_process_frames(3)
	assert_eq(hud.note_label.self_modulate.a, 1.0, "read once the sign is closed")


# lo-chiquito: an aside in brackets stays whole, and no row starts with the dot between two things.
func test_a_row_breaks_where_a_thing_ends() -> void:
	assert_eq(HudStyle.words_of("Sed +15 (cabían 2) · Hambre +5"), PackedStringArray(["Sed", "+15", "(cabían 2) ·", "Hambre", "+5"]))
	assert_eq(HudStyle.words_of("Dale (con las dos manos) duro"), PackedStringArray(["Dale", "(con", "las", "dos", "manos)", "duro"]), "a long one may break")
	assert_eq(HudStyle.words_of("Pulsa [Cruz ↑] (o +)"), PackedStringArray(["Pulsa", "[Cruz ↑]", "(o +)"]))
	var line: String = "Sed +15 (cabían 2) · Hambre +5 (cabían 0) · Energía +10 (cabían 0) · Calor -20"
	for wide: int in range(70, 320, 10):
		var rows: PackedStringArray = HudStyle.wrap(line, wide)
		assert_eq(" ".join(rows), line, "nothing is lost at %d" % wide)
		for row: String in rows:
			assert_false(row.begins_with("·"), "%d: %s" % [wide, row])
			assert_eq(row.count("("), row.count(")"), "%d: %s" % [wide, row])

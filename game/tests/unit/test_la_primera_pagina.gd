extends GutTest
## la-primera-pagina: the words, in both languages, at both letter sizes and with every gamepad's names:
## the page with the keys fits its card, the windows chosen in with the arrows say so at their foot, a
## trader's answer ends before the pictures, a weapon's line keeps the key that hits, and at sea a call says
## where to go on one row, with the same words as the paddles.

const LOCALES: Array[String] = ["es", "en"]
const SIZES: Array[Letra.Size] = [Letra.Size.NORMAL, Letra.Size.LARGE]

var text: HudText = HudText.load_default()


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	InputLabels.picked_pad = -1
	Habla.set_locale("es")


## The devices a foot is read with: the keyboard, then each maker's gamepad.
func _each_device(check: Callable) -> void:
	check.call(InputLabels.Device.KEYBOARD, "keyboard")
	for pad: int in InputLabels.Pad.values():
		InputLabels.picked_pad = pad
		check.call(InputLabels.Device.GAMEPAD, String(InputLabels.Pad.keys()[pad]))
	InputLabels.picked_pad = -1


func test_the_page_with_the_keys_fits_its_card_and_names_the_one_that_hits() -> void:
	for said: Array in [["es", "[W][A][S][D]: caminar. [Mayús]: correr.", "[Espacio]: pegar. [R]: dormir. El agua cansa."], ["en", "[W][A][S][D]: walk. [Shift]: run.", "[Space]: hit. [R]: sleep. Moving in water tires you."]]:
		Habla.set_locale(said[0])
		var page: String = LibretaKeeper.how_to_play_text(text, said[0], InputLabels.Device.KEYBOARD)
		assert_string_starts_with(page, said[1])
		assert_string_ends_with(page, said[2])
	for size: Letra.Size in SIZES:
		Letra.size = size
		for locale: String in LOCALES:
			Habla.set_locale(locale)
			_each_device(func(device: InputLabels.Device, named: String) -> void:
				var line: String = LibretaKeeper.how_to_play_text(text, locale, device)
				assert_false(line.contains("%s"), line)
				var rows: int = Letra.wrap(line, SignNote.snug_width(line, text.line(&"controls_header", locale))).size()
				assert_lte(rows, LibretaCard.MAX_LINES, "%s, %s: %s" % [locale, named, line]))


func test_a_key_has_one_name_on_the_page_and_on_the_controls_card() -> void:
	for locale: String in LOCALES:
		Habla.set_locale(locale)
		for action: StringName in [&"run", &"attack", &"interact", &"pause"]:
			var key := InputMap.action_get_events(action)[0] as InputEventKey
			assert_eq(InputLabels.label_for(action, InputLabels.Device.KEYBOARD), ControlsCard.key_word(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode), "%s, %s" % [action, locale])


func test_every_window_of_rows_says_the_arrows_that_move_it() -> void:
	for size: Letra.Size in SIZES:
		Letra.size = size
		for locale: String in LOCALES:
			_each_device(func(device: InputLabels.Device, named: String) -> void:
				var keys: Array[String] = [InputLabels.arrow_label(&"list_up", device, text, locale), InputLabels.arrow_label(&"list_down", device, text, locale)]
				assert_eq(keys, ["↑", "↓"] as Array[String], "%s's arrows alone" % named)
				var turn: String = text.line(&"domino_turn", locale) % keys
				assert_lte(Letra.width_px(turn), DominoDialPanel.WIDE_PX[size] - 2.0 * HudHoldPanel.PADDING.x, turn)
				keys.append_array([InputLabels.label_for(&"interact", device, text, locale), InputLabels.close_label(device, text, locale)])
				for id: StringName in [&"choice_foot", &"trade_foot", &"set_piece_foot", &"cajon_foot"]:
					var foot: String = text.line(id, locale) % keys
					assert_string_starts_with(foot, "[↑/↓] Mover  " if locale == "es" else "[↑/↓] Move  ")
					assert_lte(Letra.width_px(foot), HudHoldPanel.row_width(), "%s, %s: %s" % [id, named, foot]))


func test_the_wary_line_is_right_for_one_and_for_many() -> void:
	assert_eq(text.line(&"trade_wary", "es") % "Los balseros", "Los balseros: poca confianza, to' más caro")
	for size: Letra.Size in SIZES:
		Letra.size = size
		for locale: String in LOCALES:
			for id: StringName in GameState.content.list_ids(&"npcs"):
				var npc := GameState.content.get_entry(&"npcs", id) as NpcData
				if TraderData.of(id) != null:
					var said: String = text.line(&"trade_wary", locale) % npc.get_display_name(locale)
					assert_lte(Letra.width_px(said), HudHoldPanel.row_width(), said)


func test_every_answer_of_a_trader_ends_before_the_pictures() -> void:
	var seen: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		if TraderData.of(id) == null:
			continue
		var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content)
		var states: Array = TradeRules.ANSWER_STATES.values() + [TradeRules.KNOWN_STATE]
		for state: StringName in states:
			for line_id: StringName in talk.state_lines(state, 0):
				for locale: String in LOCALES:
					var said: String = DeathLines.text(talk.line(line_id), locale)
					for size: Letra.Size in SIZES:
						Letra.size = size
						var rows: PackedStringArray = TradePanel.wrapped(said)
						seen += 1
						assert_lte(rows.size(), TradePanel.ANSWER_LINES, "%s, %s: %s" % [line_id, "grande" if Letra.is_large() else "normal", said])
						for row: String in rows:
							assert_lte(Letra.width_px(row), TradePanel.list_px(), row)
	assert_gt(seen, 50, "the answers were found")


func test_a_weapons_line_keeps_the_key_that_hits() -> void:
	var weapons: int = 0
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item.weapon_damage <= 0.0:
			continue
		weapons += 1
		for locale: String in LOCALES:
			Habla.set_locale(locale)
			_each_device(func(device: InputLabels.Device, named: String) -> void:
				var hit: String = InputLabels.label_for(InventoryStrip.HIT_ACTION, device, text, locale)
				var line: String = InventoryStrip.with_give(InventoryStrip.item_line_text(item.get_display_name(locale), "F", "", ""), hit, text.line(&"hit", locale), "")
				assert_string_ends_with(line, "[%s] %s" % [hit, "Pegar" if locale == "es" else "Hit"])
				assert_lte(Letra.width_px(line), InventoryStrip.LINE_WIDTH_PX, "%s: %s" % [named, line]))
	assert_gt(weapons, 3)


func test_at_sea_a_call_says_where_to_go_in_the_paddles_words() -> void:
	assert_eq(text.prompt_label(&"paddle_east", "es"), "a la derecha")
	assert_eq(text.prompt_label(&"paddle_west", "es"), "a la izquierda")
	assert_eq(text.prompt_label(&"paddle_east", "en"), "right")
	assert_eq(text.prompt_label(&"paddle_west", "en"), "left")
	var calls := CrossingText.standard()
	for named: Array in [["east", "derecha", "right"], ["west", "izquierda", "left"]]:
		for kind: String in ["rock_go", "debris_go", "fin", "boss"]:
			var words: PackedStringArray = calls.get("%s_%s" % [kind, named[0]])
			assert_string_contains(words[0], named[1])
			assert_string_contains(words[1], named[2])
			for line: String in words:
				assert_lte(HudStyle.text_px(line), CrossingHud.line_width(), "one row: %s" % line)
			if kind.ends_with("_go"):
				assert_string_contains(words[0], "¡Vete pa' la %s y rema!" % named[1])
				assert_string_contains(words[1], "Go to the %s side and paddle!" % named[2])
			else:
				assert_string_contains(words[0], "¡Ve pa'llá y mantén pa' espantarla!")
				assert_string_contains(words[1], "Go there and hold to shoo")


func test_saving_at_sea_says_that_on_land_you_can() -> void:
	assert_string_ends_with(RunSaveKeeper.AT_SEA, "En tierra sí.")
	assert_string_ends_with(_english(RunSaveKeeper.AT_SEA), "On land you can.")
	assert_eq(_english("Ficha del objeto"), "Item info", "the controls page and the chip say the same")
	assert_eq((load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning).word(&"hint", "en"), "[%s] Info")


func _english(words: String) -> String:
	var before: String = Habla.locale
	Habla.set_locale("en")
	var said: String = Habla.t(words)
	Habla.set_locale(before)
	return said

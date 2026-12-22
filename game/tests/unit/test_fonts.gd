extends GutTest
## docs/ASSETS.md and letra-propia (ui-shell "Letters of the game's own", "Keys drawn as keys"): the
## game's own fonts draw every letter the game writes, every key and button name the game shows in
## brackets is one key cap, and a line is measured in pixels. Exactly 1 player, offline.

const SMALL: String = "res://assets/fonts/NoventaChica.ttf"
const BIG: String = "res://assets/fonts/NoventaGrande.ttf"
const FALLBACK: String = "res://assets/fonts/PressStart2P-Regular.ttf"
const SPANISH: String = "ñÑáéíóúüÁÉÍÓÚÜ¿¡«»…·—–“”‘’°ºª"
const PLAIN: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,;:!?'\"()[]{}<>/\\|+-=_*#%&@$^~`"


# Whether the font at `path` itself draws `letter`, its fallbacks left out.
func _draws(path: String, letter: String) -> bool:
	var font := load(path) as FontFile
	return TextServerManager.get_primary_interface().font_has_char(font.get_rids()[0], letter.unicode_at(0))


func _glyphs(path: String, text: String) -> int:
	var font := load(path) as Font
	var shaper: TextServer = TextServerManager.get_primary_interface()
	var line: RID = shaper.create_shaped_text()
	shaper.shaped_text_add_string(line, text, font.get_rids(), 8, font.get_opentype_features())
	shaper.shaped_text_shape(line)
	var count: int = 0
	for glyph: Dictionary in shaper.shaped_text_get_glyphs(line):
		if float(glyph.get("advance", 0.0)) > 0.0:
			count += 1
	shaper.free_rid(line)
	return count


func _texts_under(folder: String, into: Dictionary[String, String]) -> void:
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension() in ["tres", "tscn", "po"]:
			into[folder.path_join(file)] = FileAccess.get_file_as_string(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		_texts_under(folder.path_join(sub), into)


func test_every_font_draws_spanish_and_plain_text() -> void:
	for path: String in [SMALL, BIG]:
		assert_not_null(load(path) as FontFile, "%s loads as a font" % path)
		var missing: String = ""
		for letter: String in SPANISH + PLAIN:
			if not _draws(path, letter):
				missing += letter
		assert_eq(missing, "", "%s draws them itself" % path.get_file())
	for letter: String in "ñÑáéíóúüÁÉÍÓÚÜ¿¡":
		assert_true((load(FALLBACK) as Font).has_char(letter.unicode_at(0)), "the fallback draws %s" % letter)


## Every sentence of the content, the scenes and the English is drawn by the game's own letters: no
## letter of another font turns up in the middle of a word.
func test_every_text_of_the_game_is_in_the_games_own_letters() -> void:
	var texts: Dictionary[String, String] = {}
	for folder: String in ["res://resources", "res://scenes", "res://locale"]:
		_texts_under(folder, texts)
	assert_gt(texts.size(), 300, "the texts were found")
	var seen: Dictionary[String, String] = {}
	for file: String in texts:
		for letter: String in texts[file]:
			if letter.unicode_at(0) > 126 and not seen.has(letter):
				seen[letter] = file
	assert_gt(seen.size(), 20, "with letters past plain ones")
	var missing := PackedStringArray()
	for letter: String in seen:
		for path: String in [SMALL, BIG]:
			if not _draws(path, letter):
				missing.append("%s (U+%04X) of %s in %s" % [letter, letter.unicode_at(0), seen[letter].get_file(), path.get_file()])
	assert_eq(missing, PackedStringArray())


## The names of the inputs bound today, for the keyboard and the three gamepads, in both languages.
func test_every_key_the_game_names_is_drawn_as_one_key() -> void:
	var text := HudText.load_default()
	var names: Dictionary[String, bool] = {}
	var picked: int = InputLabels.picked_pad
	for action: StringName in InputMap.get_actions():
		if String(action).begins_with("ui_"):
			continue
		for locale: String in ["es", "en"]:
			names[InputLabels.label_for(action, InputLabels.Device.KEYBOARD, text, locale)] = true
			for pad: int in InputLabels.Pad.values():
				InputLabels.picked_pad = pad
				for label: String in InputLabels.pad_labels(action, text, locale):
					names[label] = true
	InputLabels.picked_pad = picked
	names.erase("")
	assert_gt(names.size(), 25, "the names were found: %s" % ", ".join(names.keys()))
	var loose := PackedStringArray()
	for key: String in names:
		for path: String in [SMALL, BIG]:
			if _glyphs(path, "[%s]" % key) != 1:
				loose.append("[%s] in %s" % [key, path.get_file()])
	assert_eq(loose, PackedStringArray(), "each is one key cap")


## A key nobody foresaw is still read: its name between brackets.
func test_a_key_without_a_cap_keeps_its_brackets() -> void:
	assert_eq(_glyphs(SMALL, "[Hyper]"), 7)


func test_letters_have_their_own_widths_and_stay_apart() -> void:
	assert_lt(HudStyle.text_px("i"), HudStyle.text_px("m"), "an i takes less room than an m")
	assert_lt(HudStyle.text_px("Milla de la costa"), 90.0, "narrower than a font of 8 px letters (136)")
	assert_eq(_glyphs(BIG, "fi fl ff"), 8, "no two letters in one shape")
	for digit: int in 10:
		assert_eq(HudStyle.text_px(str(digit)), HudStyle.text_px("0"), "%d is as wide as a 0, so a counter does not dance" % digit)


func test_rows_break_at_words_and_never_inside_a_key() -> void:
	var said: String = "Mantén [Cruz ↑] para empatar la soga con calma"
	for width: float in [60.0, 80.0, 120.0, 400.0]:
		var rows: PackedStringArray = HudStyle.wrap(said, width)
		assert_eq(" ".join(rows), said, "no word is lost at %d px" % int(width))
		for row: String in rows:
			assert_lte(HudStyle.text_px(row), width, row)
			assert_eq(row.count("["), row.count("]"), "the key is whole: %s" % row)
	assert_eq(HudStyle.wrap("", 100.0).size(), 0)
	assert_eq("".join(HudStyle.wrap("x".repeat(60), 100.0)), "x".repeat(60), "a word too long goes on under itself")


func test_a_cut_ends_in_dots_and_fits() -> void:
	assert_eq(HudStyle.cut("Coco", 100.0), "Coco", "what fits is left alone")
	var cut: String = HudStyle.cut("Vaso de agua de lluvia", 60.0)
	assert_true(cut.ends_with("…") and cut.begins_with("Vaso"), cut)
	assert_false(cut.contains(" …"), "no space before the dots")
	assert_lte(HudStyle.text_px(cut), 60.0)
	assert_eq(HudStyle.cut("Coco", 1.0), "", "nothing fits in nothing")

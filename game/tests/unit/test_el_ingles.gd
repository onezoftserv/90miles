extends GutTest
## el-ingles (specs/ui-shell "Idioma"): the language setting, the menu catalog (game/locale/en.po)
## and the data picker. Every Spanish menu string the shell's scenes show has an English entry that
## keeps its placeholders.

const SHELL_SCENES: String = "res://scenes/shell"
const HUD_METERS: String = "res://scenes/ui/meters_hud.tscn"
const MENU_SCENES: PackedStringArray = ["res://scenes/ui/pause_menu.tscn", "res://scenes/ui/host_lost_screen.tscn"]
## Shown as written in both languages: names, and texts the screen replaces before it shows.
const KEPT: PackedStringArray = ["90 Millas", "Balsero", "Tu oficio: Pescador", "Oficio: Pescador", "Solo", "Recuerdos", "Libreta", "-", "+"]

var settings_path: String = UserTmp.path("test_el_ingles.cfg")
var field := RegEx.new()
var placeholder := RegEx.new()


func before_all() -> void:
	field.compile("(?m)^(?:text|placeholder_text|tooltip_text) = \"((?:[^\"\\\\]|\\\\.)+)\"")
	placeholder.compile("%[-0-9.]*[sdf%]")


func after_each() -> void:
	Habla.set_locale("es")
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func _scene_texts() -> PackedStringArray:
	var paths := PackedStringArray()
	for file: String in DirAccess.get_files_at(SHELL_SCENES):
		if file.ends_with(".tscn"):
			paths.append(SHELL_SCENES.path_join(file))
	paths.append_array(MENU_SCENES)
	var texts := PackedStringArray()
	for path: String in paths:
		for found: RegExMatch in field.search_all(FileAccess.get_file_as_string(path)):
			var text: String = found.get_string(1).c_unescape()
			var words := RegEx.create_from_string("[a-záéíóúñ]{2,}")
			if not texts.has(text) and not KEPT.has(text) and words.search(text) != null:
				texts.append(text)
	return texts


## ingles-que-falta: the menu words that live in scripts and in the HUD's scene, which the scan of
## the shell's scenes never sees.
func _script_texts() -> PackedStringArray:
	var texts := PackedStringArray()
	texts.append_array(PackedStringArray(TitleScreen.DESCRIPTIONS))
	texts.append_array(PackedStringArray(PauseMenu.ABANDON_LINES.values() + PauseMenu.COUNTED_LINES.values()))
	texts.append_array(PackedStringArray(RunPrize.SIGHTS_MANY + RunPrize.SIGHTS_MOST))
	texts.append_array(PackedStringArray([
		PauseMenu.ABANDON_QUESTION, PauseMenu.ABANDON_ACTION, GameShell.HOST_FAILED, LobbyScreen.MISSING_LINE, LobbyScreen.MISSING_ONE, LobbyScreen.CLOSE_LINE, HostLostScreen.PUT_AWAY_NEXT, HostLostScreen.PUT_AWAY_NEXT_DEAD, HostLostScreen.DEAD_NEXT, HostLostScreen.RETURNS_NEXT,
		SummaryScreen.LANDED_HEADING, SummaryScreen.LIBRETA_HEADING, SummaryScreen.EXPERIENCIA_HEADING,
		SummaryScreen.EXPERIENCIA_UP, SummaryScreen.EXPERIENCIA_SAME, SummaryScreen.NOT_COUNTED, PauseMenu.ABANDON_LINE_UNCOUNTED, SummaryRow.RAISED, JourneyStrip.LANDED_LONGER, Recuerdos.CLOSEST,
		SummaryScreen.EXPERIENCIA_DOWN_WITHOUT, SummaryScreen.EXPERIENCIA_GUEST, RecuerdosScreen.EASING_SHORT, RecuerdosScreen.EASING_SAME, RecuerdosScreen.LEVEL_OF_HOST, RecuerdosScreen.POINTS_DONE,
		RecuerdosScreen.COST_SHORT, RecuerdosScreen.COST_SHORT_ONE, RecuerdosScreen.COST_OWNED, RecuerdosScreen.LOG_LANDED_WITHOUT, Recuerdos.FIRST_ENDING,
		Recuerdos.UNREAD_ENDING, Recuerdos.GOAL_FIRST_ENDING, Recuerdos.GOAL_UNREAD_ENDING, Recuerdos.GOAL_DONE,
		SummaryScreen.CARRIED, SummaryScreen.POINTS, SummaryScreen.POINTS_UP_FULL, SummaryScreen.POINTS_FULL, SummaryScreen.POINTS_HAVE,
		SummaryScreen.POINTS_LEFT, SummaryScreen.POINTS_SPEND, SummaryScreen.POINTS_SAVE, SummaryScreen.POINTS_RAFT_NAME, SummaryScreen.POINTS_RAFT_NAME_GLOSS, SummaryScreen.POINTS_RAFT,
		RecuerdosScreen.LEVEL_LINE, RecuerdosScreen.LEVEL_STEPS, RecuerdosScreen.POINTS_LINE_FULL, RecuerdosScreen.POINTS_RAFT_FULL, RecuerdosScreen.POINTS_RAFT_SAVE, SummaryScreen.PRIZES_HEADING,
		RunPrize.ENDING, RunPrize.ENDINGS_READ, RunPrize.OFICIO, RunPrize.OFICIO_WHERE, RunPrize.KEEPSAKE, RunPrize.KEEPSAKE_COMES,
		RunPrize.KEEPSAKE_WAITS, RunPrize.LOOK, RunPrize.LOOK_WHERE, RunPrize.PLANTS, RunPrize.PLANTS_KEPT, RunPrize.RECIPE,
		RunPrize.RECIPE_KEPT, RunPrize.SIGHTS, RunPrize.SIGHTS_KEPT, RunPrize.PEOPLE, RunPrize.PEOPLE_KEPT, RunPrize.PEOPLE_MANY, RunPrize.PEOPLE_MOST, RunPrize.PEOPLE_ALL, RunPrize.SIGHTS_ALL, RunPrize.WAYS,
		RunPrize.WAYS_KEPT, RunPrize.WAYS_MANY, RunPrize.WAYS_MOST, RunPrize.WAYS_ALL, Recuerdos.UNTRIED_WAY, Recuerdos.GOAL_UNTRIED_WAY, Recuerdos.UNSURE_WAY, Recuerdos.GOAL_UNSURE_WAY, Recuerdos.UNTRIED_WAY_HINT, Recuerdos.UNSURE_WAY_HINT, RecuerdosScreen.SEEN_HEADING, LoVistoPage.ISLES_HEADING,
		LoVistoPage.WAYS_HEADING, LoVistoPage.PEOPLE_HEADING, LoVistoPage.UNSEEN_AT, LoVistoPage.NOTE, LoVistoPage.NOTE_ALL, LoVisto.NOT_SEEN_AT, LoVisto.NOT_SEEN_FORK,
		LoVisto.OTHER_FACE, LoVisto.WAY_FROM, LoVisto.WAY_FROM_SOMETIMES, LoVisto.WAY_FROM_UNSEEN, LoVisto.OR, LoVisto.ISLE_TIMES, LoVisto.ISLE_ONCE, LoVisto.WAY_TIMES,
		LoVisto.WAY_ONCE, LoVisto.PERSON_AT, LoVisto.PERSON_UNSEEN, LoVisto.MET_TIMES, LoVisto.MET_ONCE, LoVisto.LANDED_TIMES, LoVisto.LANDED_ONCE, SummaryScreen.BOAT_NOTE, SummaryScreen.BOAT_TEXT, LobbyScreen.READING_TAG,
		JourneyStrip.LANDED_WITH_PEOPLE, JourneyStrip.LANDED_SHORTEST, JourneyStrip.LANDED_LONGER, LobbyScreen.PARTY_LANDED_TIMES,
		RunPrize.LANDED_AS, RunPrize.LANDED_AS_WITHOUT, RunPrize.LANDED_LEFT, RunPrize.LANDED_LEFT_ONE, RunPrize.LANDED_LEFT_NONE,
		SummaryScreen.CUT_NOTE, SummaryScreen.SAVED_NOTE, SummaryScreen.SAVED_NOTE_DEAD, SummaryScreen.CUT_NOTE_DEAD, SummaryScreen.LEFT_NOTE, SummaryScreen.CUT_HEADING, RecuerdosKeeper.CUT_CAUSE, HostLostScreen.RUN_WAITS, HostLostScreen.NEXT_STEP_IN_RUN,
		SummaryScreen.LEFT_HEADING, SummaryScreen.GIVEN_UP_HEADING, RecuerdosKeeper.LEFT_CAUSE, RecuerdosKeeper.SAVED_CAUSE, PauseMenu.ABANDON_LINE_DEAD, PauseMenu.ABANDON_LINE_HELD, PauseMenu.ABANDON_LINE_LAST, PauseMenu.ABANDON_LINE_END,
		PauseMenu.TAKE_LINE, PauseMenu.SAVE_INSTEAD, SummaryScreen.LEFT_LAST_NOTE, SummaryScreen.CALLED_OFF_HEADING, SummaryScreen.CALLED_OFF_NOTE, RecuerdosKeeper.CALLED_OFF_CAUSE,
		HostLostScreen.CALLED_OFF_TITLE, HostLostScreen.CALLED_OFF, HostLostScreen.CALLED_OFF_NEXT, JoinScreen.NOT_OPEN_YET, JoinScreen.PORT_AGAIN, JoinScreen.SAME_NET, LibretaEnding.HINT, LibretaEnding.HINT_KNOWN, LibretaEnding.PHONE_BACK,
		SummaryScreen.SETS_OUT_AS, SummaryScreen.NEVER_LANDED, SummaryScreen.SETS_OUT_WITH, OficioScreen.LANDED_ONCE, OficioScreen.LANDED_TIMES, OficioScreen.NEVER_LANDED,
		OficioScreen.CLAVE_TEXT, OficioScreen.DROP_TEXT, OficioScreen.CLAVE_LINE, ClaveScreen.HEADING, ClaveScreen.PASTE_TEXT, ClaveScreen.USE_TEXT, ClaveScreen.BACK_TEXT,
		ClaveScreen.NOT_COUNTED, ClaveScreen.HINT, ClaveScreen.WHOLE, ClaveScreen.OTHER_SERIES, ClaveScreen.PHRASE, ClaveScreen.SLIP_GUESS, ClaveScreen.SLIP, ClaveScreen.NOTHING_COPIED,
		LobbyScreen.TRIP_LINE, PauseMenu.CLAVE_LINE, PauseMenu.COPY_CLAVE_TEXT, PauseMenu.COPIED_CLAVE_TEXT, SummaryScreen.CLAVE_LINE,
	]))
	var word := RegEx.create_from_string("(?m)^(?:label|word)_text = \"([^\"]+)\"")
	for found: RegExMatch in word.search_all(FileAccess.get_file_as_string(HUD_METERS)):
		texts.append(found.get_string(1))
	return texts


func _catalog() -> Translation:
	return load("res://locale/en.po") as Translation


func test_the_game_starts_in_spanish_whatever_the_system_says() -> void:
	assert_eq(Habla.locale, "es")
	assert_eq(TranslationServer.get_locale(), "es")
	assert_eq(Habla.t("Ajustes"), "Ajustes")


func test_every_menu_text_of_the_shell_has_english() -> void:
	Habla.set_locale("en")
	var missing := PackedStringArray()
	for text: String in _scene_texts():
		if Habla.t(text) == text:
			missing.append(text)
	assert_eq(missing.size(), 0, "no English for: " + " | ".join(missing))


func test_the_texts_in_scripts_and_the_meters_have_english() -> void:
	Habla.set_locale("en")
	var texts := _script_texts()
	assert_gt(texts.size(), 25, "the scan reads the title, the pause, the summary and the meters")
	var missing := PackedStringArray()
	for text: String in texts:
		if text != "Solo" and Habla.t(text) == text:
			missing.append(text)
	assert_eq(missing.size(), 0, "no English for: " + " | ".join(missing))


## Solo first: one player, offline, reads their own end of the run in English.
func test_one_players_summary_row_reads_in_english() -> void:
	Habla.set_locale("en")
	var row := SummaryRow.new()
	add_child_autofree(row)
	row.show_entry({"name": "Yuni", "dead": true, "cause_label": "thirst"})
	assert_eq(row.fate.text, "Yuni: Died (thirst)")
	row.show_entry({"name": "Yuni", "dead": false, "route": "Raft"})
	assert_eq(row.fate.text, "Yuni: Survived (way out: Raft)")


func test_every_entry_keeps_its_placeholders() -> void:
	var catalog := _catalog()
	assert_not_null(catalog, "en.po loads")
	assert_gt(catalog.get_message_count(), 100)
	for spanish: String in catalog.get_message_list():
		if spanish.is_empty():
			continue
		var english: String = String(catalog.get_message(spanish))
		assert_false(english.is_empty(), spanish)
		var want := PackedStringArray()
		for found: RegExMatch in placeholder.search_all(spanish):
			want.append(found.get_string())
		var got := PackedStringArray()
		for found: RegExMatch in placeholder.search_all(english):
			got.append(found.get_string())
		assert_eq(got, want, "placeholders of: " + spanish)


func test_formatted_menu_lines_read_in_english() -> void:
	Habla.set_locale("en")
	assert_eq(SummaryScreen.format_companions(2, 1), "2 safe, 1 never got there")
	assert_eq(SummaryScreen.format_texts(0), "none")
	assert_eq(DeathCause.label(DeathCause.THIRST, GameState.content), "thirst")
	assert_eq(Habla.t("A bordo (%d/%d)") % [2, 4], "Aboard (2/4)")


func test_data_reads_its_english_field_and_falls_back_to_spanish() -> void:
	var pescador := GameState.content.get_entry(&"backgrounds", &"pescador") as BackgroundData
	assert_eq(Habla.field(pescador, "name"), "Pescador")
	Habla.set_locale("en")
	assert_eq(Habla.field(pescador, "name"), "Pescador (fisher)")
	var bare := BackgroundData.new()
	bare.name_es = "Pescador"
	assert_eq(Habla.field(bare, "name"), "Pescador", "no English: the Spanish")
	assert_eq(Habla.field(null, "name"), "")


func test_every_cause_of_death_has_english() -> void:
	var catalog := _catalog()
	for cause: StringName in DeathCause.FIXED:
		assert_true(DeathCause.LABELS.has(cause), "%s has a label" % cause)
		assert_ne(String(catalog.get_message(DeathCause.LABELS[cause])), "", "%s has English" % cause)


func test_the_setting_is_spanish_on_a_fresh_install_and_is_kept() -> void:
	var fresh := GameSettings.load_from(settings_path)
	assert_eq(fresh.language, "es")
	fresh.language = "en"
	fresh.save()
	assert_eq(GameSettings.load_from(settings_path).language, "en")
	var config := ConfigFile.new()
	config.set_value("text", "language", "fr")
	config.save(settings_path)
	assert_eq(GameSettings.load_from(settings_path).language, "es", "a language Ajustes does not offer")


func test_the_idioma_row_names_each_language_in_itself_and_saves() -> void:
	var screen := (load("res://scenes/shell/settings_screen.tscn") as PackedScene).instantiate() as SettingsScreen
	add_child_autofree(screen)
	var settings := GameSettings.new(settings_path)
	screen.bind(settings)
	watch_signals(screen)
	assert_eq(screen.language_picker.item_count, 2)
	assert_eq(screen.language_picker.get_item_text(1), "Language: English")
	assert_eq(screen.language_picker.selected, 0)
	screen.language_picker.select(1)
	screen.language_picker.item_selected.emit(1)
	assert_signal_emitted(screen, "language_changed")
	assert_eq(GameSettings.load_from(settings_path).language, "en")

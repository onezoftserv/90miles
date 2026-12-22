extends GutTest
## las-malas-palabras (specs/ui-shell "Sin malas palabras", specs/npcs-dialogue "Clean variants"):
## every swearing line has a clean variant, no other shipped text swears, and the setting picks the
## clean variants on this install only.

const WORDS: String = "co[ñn]o|carajo|cojones?|cabr[oó]n|cabrones|cabrona|mierda|comemierdas?|pinga|singao|sing[aá]|puta|puto|joder|jodid[oa]|jod[ií]o|fuck|fucking|shit|damn|bastard|maric[oó]n|hijoeputa|culo|pendejo|cago|cag[aá]|hell"
## The fields that carry a clean variant beside them (the variant is the field plus "_soft").
const SOFTENED: PackedStringArray = ["text_es", "text_en", "body_es", "body_en"]

var settings_path: String = UserTmp.path("test_las_malas_palabras.cfg")
var soft_was: bool = false
var swear := RegEx.new()
var field := RegEx.new()


func before_all() -> void:
	swear.compile("(?i)(?<![\\wñáéíóú])(" + WORDS + ")(?![\\wñáéíóú])")
	field.compile("(?m)^(\\w+) = (.*)$")


func before_each() -> void:
	soft_was = Habla.soft
	Habla.soft = false


func after_each() -> void:
	Habla.soft = soft_was
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func _tres_under(dir: String, found: PackedStringArray) -> void:
	for sub: String in DirAccess.get_directories_at(dir):
		_tres_under(dir.path_join(sub), found)
	for file: String in DirAccess.get_files_at(dir):
		if file.ends_with(".tres"):
			found.append(dir.path_join(file))


# Each problem as "file key: text"; empty when the shipped data keeps the rule.
func _problems() -> PackedStringArray:
	var files := PackedStringArray()
	_tres_under("res://resources", files)
	var problems := PackedStringArray()
	for path: String in files:
		var text: String = FileAccess.get_file_as_string(path)
		for block: String in text.split("\n["):
			var values: Dictionary[String, String] = {}
			for found: RegExMatch in field.search_all(block):
				values[found.get_string(1)] = found.get_string(2)
			for key: String in values:
				if swear.search(values[key]) == null:
					continue
				if SOFTENED.has(key):
					var clean: String = values.get(key + "_soft", "")
					if clean.length() <= 2 or swear.search(clean) != null:
						problems.append("%s %s: %s" % [path, key, values[key].left(80)])
				elif not key.ends_with("_soft"):
					problems.append("%s %s: %s" % [path, key, values[key].left(80)])
	return problems


func test_every_swearing_line_has_a_clean_variant_and_nothing_else_swears() -> void:
	var problems := _problems()
	assert_eq(problems.size(), 0, "\n".join(problems))


func test_the_word_list_catches_the_cuban_swears_and_spares_lookalikes() -> void:
	for bad: String in ["¡Arrancó, coño!", "Shark, cojones!", "el cabrón del cura", "Oh, shit.", "Damn it", "tanta cagá de pájaro", "a hell of a thirst"]:
		assert_not_null(swear.search(bad), bad)
	for fine: String in ["Cojímar", "conoce", "desconocido", "CrossingArt", "caballero", "Ay, qué dolor.", "shell", "Hello"]:
		assert_null(swear.search(fine), fine)


func test_a_line_shows_its_clean_variant_only_with_soft_speech() -> void:
	var line := DialogueLineData.new()
	line.text_es = "¡Arrancó, coño!"
	line.text_en = "It started, coño!"
	line.text_es_soft = "¡Arrancó!"
	line.text_en_soft = "It started!"
	assert_eq(line.text_in("es"), "¡Arrancó, coño!")
	assert_eq(DeathLines.text(line, "en"), "It started, coño!")
	Habla.soft = true
	assert_eq(line.text_in("es"), "¡Arrancó!")
	assert_eq(DeathLines.text(line, "en"), "It started!")
	var clean := DialogueLineData.new()
	clean.text_es = "Buenas."
	assert_eq(clean.text_in("en"), "Buenas.", "no English and no variant: the Spanish line")


func test_a_solo_player_who_drowns_reads_no_swearing_with_the_setting_on() -> void:
	NetManager.start_solo()
	assert_false(NetManager.is_online(), "one player, offline")
	Habla.soft = true
	var lines := DeathLines.from_catalog(GameState.content)
	var seen: Dictionary[StringName, bool] = {}
	for run_seed: int in 12:
		var line: DialogueLineData = lines.line_for(&"drowning", run_seed, 0)
		seen[line.id] = true
		for language: String in ["es", "en"]:
			assert_null(swear.search(DeathLines.text(line, language)), "%s in %s" % [line.id, language])
	assert_eq(seen.size(), lines.pool(&"drowning").size(), "every drowning line was read")
	NetManager.leave()


func test_a_found_text_and_a_libreta_entry_follow_the_setting() -> void:
	var page := TextEntryData.new()
	page.body_es = "Me cago en la mar."
	page.body_es_soft = "Maldita sea la mar."
	page.body_en = "Damn the sea."
	page.body_en_soft = "Curse the sea."
	var entry := {"es": "coño", "en": "damn", "es_soft": "ay", "en_soft": "oh"}
	assert_eq(page.body_in("es"), "Me cago en la mar.")
	assert_eq(Libreta.text(entry, "en"), "damn")
	Habla.soft = true
	assert_eq(page.body_in("es"), "Maldita sea la mar.")
	assert_eq(page.body_in("en"), "Curse the sea.")
	assert_eq(Libreta.text(entry, "es"), "ay")
	assert_eq(Libreta.text({"es": "hola"}, "es"), "hola", "an old entry with no variant")


func test_the_setting_is_off_on_a_fresh_install_and_is_kept() -> void:
	var fresh := GameSettings.load_from(settings_path)
	assert_false(fresh.soft_speech, "the Cuban voice swears by default")
	fresh.soft_speech = true
	assert_eq(fresh.save(), OK)
	assert_true(GameSettings.load_from(settings_path).soft_speech)


func test_the_ajustes_row_saves_and_announces_the_change() -> void:
	var screen := (load("res://scenes/shell/settings_screen.tscn") as PackedScene).instantiate() as SettingsScreen
	add_child_autofree(screen)
	var settings := GameSettings.new(settings_path)
	screen.bind(settings)
	watch_signals(screen)
	assert_false(screen.soft_speech_box.button_pressed)
	screen.soft_speech_box.button_pressed = true
	assert_signal_emitted(screen, "speech_changed")
	assert_true(settings.soft_speech)
	assert_true(GameSettings.load_from(settings_path).soft_speech, "saved at once")

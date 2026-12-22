extends GutTest
## el-espanol-parejo (specs/ui-shell "Un solo español"): the game's Spanish is written one way. The
## data's texts and the menus are read from the files: a dropped d leaves no mark ("mojao"), speech
## goes in «», a thing has one name, and a recipe's words count the materials it takes. With exactly 1
## player, offline, the screens around a run show no English line.

const RESOURCE_ROOT: String = "res://resources"
const CREDITS: String = "res://assets/art/credits.tres"
const CATALOG_PATH: String = "res://locale/en.po"
const HUD_WORDS: String = "res://resources/hud_text.tres"
const RECUERDOS: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const SUMMARY: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
## What the Spanish never writes, with why.
const NEVER: Dictionary[String, String] = {
	"(?i)\\p{L}a'[oa]s?\\b(?<!to'a)(?<!to'as)|\\p{L}[ií]'os?\\b|[áéíóú]'(?!\\p{L})": "a dropped d leaves no mark: mojao, podrío, mojá",
	"\"|[.!?]'(?=\\s|$)|: '(?![Tt])": "speech goes in «»",
	"(?i)\\btoa'?s?\\b|\\bto'avía\\b": "toda is to'a, and todavía stays whole",
	"\\b[ÉéÁá]s[aeo]s?\\b|\\b[Éé]st[aeo]s?\\b|\\b[Ss]ólo\\b": "no accent on ese, este and solo",
	"(?i)\\bturbi[oó]n\\b|\\bchubascos?\\b": "the squall is la turbonada",
	"(?i)\\bcayo del ciclón\\b|\\bhurac[aá]n\\b": "the storm is el ciclón, and its island el cayo de la tormenta",
	"(?i)\\bantorchas?\\b": "the torch is el mechón",
	"(?i)\\bgafas\\b": "glasses are espejuelos",
	"(?i)(?<!de )\\bla radio\\b": "the set is el radio",
	"(?i)\\bpull?over\\b|\\buvas caletas\\b": "el pulóver, las uvas caleta",
	"(?i)\\b(vosotros|coches?|móvil|ordenador|zumo|autobús|aparcar|mechero|cerillas?)\\b": "Cuban words, not Spain's",
}
const COUNTS: Dictionary[String, int] = {"un": 1, "una": 1, "dos": 2, "tres": 3, "cuatro": 4, "cinco": 5, "seis": 6}
## What a recipe's words call its materials.
const MATERIALS: Dictionary[String, StringName] = {
	"palo": &"driftwood", "madera": &"driftwood", "soga": &"rope", "cámara": &"inner_tube", "trapo": &"cloth",
	"clavo": &"nails", "lona": &"tarp", "goma": &"tire", "tanque": &"wreck_drum",
}

var perfil_path: String = UserTmp.path("test_el_espanol_parejo_perfil.cfg")


func after_each() -> void:
	Habla.set_locale("es")
	if FileAccess.file_exists(perfil_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(perfil_path))


func _files(folder: String, into: PackedStringArray) -> PackedStringArray:
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tres"):
			into.append(folder.path_join(file))
	for child: String in DirAccess.get_directories_at(folder):
		_files(folder.path_join(child), into)
	return into


## Every Spanish text of the data and the menus: the text, with the file it is in.
func _spanish() -> Dictionary[String, String]:
	var found: Dictionary[String, String] = {}
	var field := RegEx.create_from_string("(?ms)^[a-z_0-9]+_es(?:_soft)? = ((?:\"(?:[^\"\\\\]|\\\\.)*\"|[A-Za-z]+(?:\\[[^\\]]*\\])?\\(.*?\\)$|\\{.*?^\\}))")
	var pair := RegEx.create_from_string("PackedStringArray\\((\"(?:[^\"\\\\]|\\\\.)*\"), \"(?:[^\"\\\\]|\\\\.)*\"\\)")
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	for path: String in _files(RESOURCE_ROOT, PackedStringArray([CREDITS])):
		var source: String = FileAccess.get_file_as_string(path)
		for hit: RegExMatch in field.search_all(source):
			for text: RegExMatch in quoted.search_all(hit.get_string(1)):
				found[text.get_string(1).c_unescape()] = path
		for line: String in source.split("\n"):
			if line.contains("_en = ") or line.contains("_en_soft = ") or line.contains("_es = ") or line.contains("_es_soft = "):
				continue
			for hit: RegExMatch in pair.search_all(line):
				found[hit.get_string(1).trim_prefix("\"").trim_suffix("\"").c_unescape()] = path
	var catalog := load(CATALOG_PATH) as Translation
	for text: String in catalog.get_message_list():
		found[text] = CATALOG_PATH
	return found


func test_the_spanish_is_written_one_way() -> void:
	var texts := _spanish()
	assert_gt(texts.size(), 3000, "the data's Spanish was read")
	for words: String in ["Los cayos", "La libreta", "Lata de carne rusa", "Pescao salao"]:
		assert_true(texts.has(words), "the reading finds \"%s\"" % words)
	for pattern: String in NEVER:
		var rule := RegEx.create_from_string(pattern)
		assert_true(rule.is_valid(), pattern)
		var broken := PackedStringArray()
		for text: String in texts:
			if rule.search(text) != null:
				broken.append("%s: %s" % [texts[text].get_file(), text])
		assert_eq(broken.size(), 0, "%s: %s" % [NEVER[pattern], " | ".join(broken)])


## The HUD speaks as the player does: "pa'l pozo". Menus and notices keep "para".
func test_the_huds_words_are_spoken() -> void:
	var texts := _spanish()
	var broken := PackedStringArray()
	var read: int = 0
	for text: String in texts:
		if texts[text] != HUD_WORDS:
			continue
		read += 1
		if RegEx.create_from_string("\\b[Pp]ara\\b").search(text) != null:
			broken.append(text)
	assert_gt(read, 300, "the HUD's words were read")
	assert_eq(broken.size(), 0, " | ".join(broken))


## "Dos palos, una soga y la lona": the count a recipe's words give is the count it takes.
func test_a_recipes_words_count_its_materials() -> void:
	var said := RegEx.create_from_string("(?i)\\b(%s) (%s)s?\\b" % ["|".join(PackedStringArray(COUNTS.keys())), "|".join(PackedStringArray(MATERIALS.keys()))])
	var checked: int = 0
	for path: String in _files("res://resources/recipes", PackedStringArray()):
		var recipe := load(path) as RecipeData
		if recipe == null:
			continue
		for hit: RegExMatch in said.search_all(recipe.description_es):
			var id: StringName = MATERIALS[hit.get_string(2).to_lower()]
			if not recipe.inputs.has(id):
				continue
			checked += 1
			assert_eq(COUNTS[hit.get_string(1).to_lower()], recipe.inputs[id], "%s says \"%s\"" % [recipe.id, hit.get_string()])
	assert_gt(checked, 20, "recipes that name their materials")


## Solo: what one offline player reads around a run, in the game's own language.
func test_one_player_reads_the_screens_around_a_run_in_spanish() -> void:
	var perfil := Perfil.load_from(perfil_path)
	for i: int in 5:
		perfil.keep_run(i == 3, 3)
		perfil.log_run(3, 2, i == 3, "" if i == 3 else "thirst")
	perfil.keepsakes = PackedStringArray(["casete_son", "medalla_caridad"])
	perfil.puntos = 7
	var watch := LanguageWatch.made("es")
	var page := RECUERDOS.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(perfil)
	watch.look(page)
	page.turn_page(true)
	watch.look(page)
	var made := RunSummary.new()
	made.islands_reached = 6
	made.days = 9
	made.ending_name = Finales.title(Finales.ids()[1])
	made.closest = Recuerdos.closest_text(perfil)
	made.add_survivor("Yuni", 1, &"raft", 0, DeathLines.from_catalog(GameState.content, &"survivor_one_liners"), GameState.content)
	var screen := SUMMARY.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(made, "Otra vez", 1)
	watch.look(screen)
	assert_gt(watch.seen.size(), 10, "the screens have words")
	assert_eq(" | ".join(PackedStringArray(watch.wrong.keys())), "", "no English")
	watch.free()

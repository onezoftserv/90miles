extends GutTest
## el-ingles-parejo (specs/ui-shell "Un solo inglés"): the game's English is one English. The data's
## texts are read from the files: US spelling, "cay" for the islands, straight quotes, fresh water, and
## no Spanish text without its English. With exactly 1 player, offline, the screens around a run
## (Recuerdos with its log, the oficio window, the credits) show no Spanish line and stay on the view.
## el-ingles-al-dia: words of the Spanish that no player was taught, and second names of one thing, are
## in the shared rules too, and what a lone player reads to talk to anyone is a sentence.

const RESOURCE_ROOT: String = "res://resources"
const CREDITS: String = "res://assets/art/credits.tres"
const CATALOG_PATH: String = "res://locale/en.po"
const RECUERDOS: PackedScene = preload("res://scenes/shell/recuerdos_screen.tscn")
const OFICIO: PackedScene = preload("res://scenes/shell/oficio_screen.tscn")
const SUMMARY: PackedScene = preload("res://scenes/shell/summary_screen.tscn")
const CREDITS_SCREEN: PackedScene = preload("res://scenes/shell/credits_screen.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
## What the English never says, with why.
const NEVER: Dictionary[String, String] = {
	"[‘’“”«»]": "quotes are straight, and double around speech",
	"(?i)\\b(metre|litre|neighbour|grey|organis|honour|colour|flavour|tyre|licence|defence|paralys(ed|ing)|pedalling|mould|distils?\\b|fulfil\\b|petrol|burnt|authoris|recognis|labour|rumour|harbour|storey|maths|instalment|(fuel|travel|cancel|signal)led)": "US spelling",
	"(?i)\\b(lighthouse|mangrove|rocky|storm|reef|coast|far|next|last|this|on the|off the|around the|whole) keys?\\b": "an island is a cay (a key opens a door, or is on a keyboard)",
	"(?i)\\bcayos?\\b": "an island is a cay",
	"(?i)\\bsweet water\\b": "agua dulce is fresh water",
	"(?i)\\bqueues?\\b": "people stand in line",
	"(?i)\\b(nailon|jejen(es)?|erizos?|mangle|candelas?|apag[oó]n(es)?|carn[eé](?![a-zé])|actas?|planillas?|noticieros?|reguero|boh[ií]os?|per[ií]odo especial|carne rusa)\\b": "a word no player was taught: plastic sheet, sand flies, sea urchins, mangrove, fire, blackout, ID, report, form, news, mess, hut, the Special Period, Russian meat",
	"(?i)\\b(fuel jug|jug of fuel)\\b": "bidón is the Fuel drum (a jug is for water)",
	"(?i)\\b(at the|the last|the twin|off the|only the) bars?\\b": "a sandbar (a bar serves drinks)",
	"(?i)\\bbar's (shrinking|wrack|ridge)": "a sandbar (a bar serves drinks)",
	"(?i)\\blanchas?\\b": "the patrol boat, or a launch",
	"^—": "speech goes in double quotes, not after a dash",
	"(?i)\\b(go|goes|way|all|look) round\\b": "US: around",
	"(?i)\\bthe guard's boat\\b": "la lancha is the patrol boat (the dinghy is the guard's)",
	"(?i)\\bthe guard (caught|asked|came|goes|has|is|left|gets|can)\\b|\\b(bring|brings|dodged) the guard\\b": "la guardia is the guards (one guard is a guard)",
	"(?i)\\b(abandon|start|end of) the trip\\b": "a whole game is a run",
	"(?i)\\bsticks ahead\\b": "what floats in the raft's way is debris",
	"(?i)\\bthe launch (got|came|went|coughed|has|is)\\b|\\bis the launch\\b": "the guards' boat is the patrol boat (the launch is the wreck the player mends)",
}
## The dialogue files' own names, which no screen shows.
const UNSHOWN_NAMES: String = "res://resources/dialogue"

var perfil_path: String = UserTmp.path("test_el_ingles_parejo_perfil.cfg")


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


## Every English text of the data and the menus: the text, with the file it is in.
func _english() -> Dictionary[String, String]:
	var found: Dictionary[String, String] = {}
	var field := RegEx.create_from_string("(?ms)^[a-z_0-9]+_en(?:_soft)? = ((?:\"(?:[^\"\\\\]|\\\\.)*\"|[A-Za-z]+(?:\\[[^\\]]*\\])?\\(.*?\\)$|\\{.*?^\\}))")
	var pair := RegEx.create_from_string("PackedStringArray\\(\"(?:[^\"\\\\]|\\\\.)*\", (\"(?:[^\"\\\\]|\\\\.)*\")\\)")
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	# A crossing's calls keep several pairs in one array: Spanish, English, Spanish, English.
	var pairs := RegEx.create_from_string("PackedStringArray\\(((?:\"(?:[^\"\\\\]|\\\\.)*\"(?:, )?){4,})\\)")
	# la-clave: the 256 words are names, the same in both languages, and not pairs of Spanish and English.
	var paths := _files(RESOURCE_ROOT, PackedStringArray([CREDITS]))
	paths.remove_at(paths.find(ClaveWords.PATH))
	for path: String in paths:
		var source: String = FileAccess.get_file_as_string(path)
		for hit: RegExMatch in field.search_all(source):
			for text: RegExMatch in quoted.search_all(hit.get_string(1)):
				found[text.get_string(1).c_unescape()] = path
		for line: String in source.split("\n"):
			if line.contains("_es = ") or line.contains("_es_soft = "):
				continue
			for hit: RegExMatch in pair.search_all(line):
				found[hit.get_string(1).trim_prefix("\"").trim_suffix("\"").c_unescape()] = path
			if line.contains("_en = ") or line.contains("_en_soft = "):
				continue
			for hit: RegExMatch in pairs.search_all(line):
				var both: Array[RegExMatch] = quoted.search_all(hit.get_string(1))
				for i: int in range(1, both.size(), 2):
					found[both[i].get_string(1).c_unescape()] = path
	var catalog := load(CATALOG_PATH) as Translation
	for spanish: String in catalog.get_message_list():
		if not spanish.is_empty():
			found[String(catalog.get_message(spanish))] = CATALOG_PATH
	return found


func test_the_english_is_one_english() -> void:
	var texts := _english()
	assert_gt(texts.size(), 3000, "the data's English was read")
	for words: String in ["The cays", "The libreta", "Can of Russian meat", "WOOF!",
			"Before the reef the last patrol passes, rain or shine. Florida is on the other side."]:
		assert_true(texts.has(words), "the reading finds \"%s\"" % words)
	for pattern: String in NEVER:
		var rule := RegEx.create_from_string(pattern)
		var broken := PackedStringArray()
		for text: String in texts:
			if rule.search(text) != null:
				broken.append("%s: %s" % [texts[text].get_file(), text])
		assert_eq(broken.size(), 0, "%s: %s" % [NEVER[pattern], " | ".join(broken)])


func test_every_spanish_text_of_the_data_has_its_english() -> void:
	var spanish := RegEx.create_from_string("(?m)^([a-z_0-9]+)_es(_soft)? = .*\"[^\"]")
	var missing := PackedStringArray()
	var read: int = 0
	for path: String in _files(RESOURCE_ROOT, PackedStringArray([CREDITS])):
		for block: String in FileAccess.get_file_as_string(path).split("\n["):
			for hit: RegExMatch in spanish.search_all(block):
				read += 1
				if path.begins_with(UNSHOWN_NAMES) and hit.get_string(1) == "name":
					continue
				var english := RegEx.create_from_string("(?m)^%s_en%s = .*\"[^\"]" % [hit.get_string(1), hit.get_string(2)])
				if english.search(block) == null:
					missing.append("%s: %s" % [path.get_file(), hit.get_string().left(60)])
	assert_gt(read, 1500, "the data's Spanish was read")
	assert_eq(missing.size(), 0, "no English for: " + " | ".join(missing))


func _played() -> Perfil:
	var perfil := Perfil.load_from(perfil_path)
	for i: int in 5:
		perfil.keep_run(i == 3, 3)
		perfil.log_run(3, 2, i == 3, "" if i == 3 else "thirst")
	perfil.experiencia_level = 3
	perfil.keepsakes = PackedStringArray(["casete_son", "medalla_caridad"])
	perfil.carried_xp = {2: 30, 1: 12} as Dictionary[int, int]
	perfil.taught_recipes = PackedStringArray(["raft_calafateo"])
	perfil.puntos = 7
	return perfil


func _wrong_on(screen: Node) -> String:
	var watch := LanguageWatch.made("en")
	watch.look(screen)
	assert_gt(watch.seen.size(), 3, "the screen has words")
	var wrong: String = " | ".join(PackedStringArray(watch.wrong.keys()))
	watch.free()
	return wrong


## Solo: what one offline player reads between runs, after a few of them.
func test_one_player_reads_recuerdos_and_its_log_in_english() -> void:
	Habla.set_locale("en")
	var page := RECUERDOS.instantiate() as RecuerdosScreen
	add_child_autofree(page)
	page.show_profile(_played())
	assert_eq(_wrong_on(page), "", "no Spanish on Recuerdos")
	assert_string_contains(page.level.text, "Lose: up one level.")
	assert_string_contains(page.record.text, "What you learned: ")
	assert_eq(page.log_label.text.split("\n")[0], "Logbook")
	assert_eq(page.log_label.text.split("\n")[2], "4 · Made it in 2 days")
	assert_string_contains(RecuerdosScreen.easing_text(0), "The sea isn't going easy on you yet.")
	page.turn_page(true)
	page.describe_ending(Finales.ids()[1])
	assert_eq(_wrong_on(page), "", "no Spanish on the endings")


## el-premio-en-la-mano: a prize of each kind.
func _one_of_each_prize() -> Array[RunPrize]:
	return [
		RunPrize.ending(Finales.ids()[1], Finales.title(Finales.ids()[1]), 1, Finales.ids().size()),
		RunPrize.oficio(GameState.content.get_entry(&"backgrounds", &"el_recomendado") as BackgroundData),
		RunPrize.keepsake(Recuerdos.data(&"pluma_galleguito"), true),
		RunPrize.look(Pinta.won_parts()[0]),
		RunPrize.plants(PackedStringArray(["noni"])),
		RunPrize.recipes(PackedStringArray(["nasa"])),
		RunPrize.sights([LoVisto.isles()[0]] as Array[Sight], Vector2i(1, 17)),
		RunPrize.ways([LoVisto.ways()[0]] as Array[Sight], Vector2i(2, 15)),
		RunPrize.people([&"ramon"] as Array[StringName], Vector2i(1, 25)),
		RunPrize.landed_as(GameState.content.get_entry(&"backgrounds", &"pescador") as BackgroundData, 6),
	] as Array[RunPrize]


## Solo: the end of a run with everything there is to say about it.
func test_one_player_reads_the_end_of_a_run_in_english() -> void:
	Habla.set_locale("en")
	var perfil := _played()
	var made := RunSummary.new()
	made.islands_reached = 6
	made.days = 9
	made.length_s = 3366.0
	made.experiencia_before = 3
	made.experiencia_after = 1
	made.ending_name = Finales.title(Finales.ids()[1])
	made.ending_new = true
	made.endings_seen = 1
	made.endings_total = Finales.ids().size()
	made.prizes = _one_of_each_prize()
	made.points_earned = 4
	made.points_banked = 11
	made.closest = Recuerdos.closest_text(perfil)
	made.add_survivor("Yuni", 1, &"raft", 0, DeathLines.from_catalog(GameState.content, &"survivor_one_liners"), GameState.content)
	var screen := SUMMARY.instantiate() as SummaryScreen
	add_child_autofree(screen)
	screen.show_summary(made, "Otra vez", 1)
	assert_eq(_wrong_on(screen), "", "no Spanish at the end of a run")
	assert_eq(screen.prize_lines().size(), RunPrize.Kind.size(), "what was won is on it")
	assert_gt(screen.experiencia_lines().size(), 1, "and what the next run is like")
	assert_ne(screen.goal.text, "", "and what to try in it")
	assert_ne(made.closest, "", "and what is closest")


## Solo: the first window of a run holds its longest names, in either language.
func test_the_oficio_window_stays_on_the_view_in_both_languages() -> void:
	for locale: String in ["es", "en"]:
		Habla.set_locale(locale)
		var window := OFICIO.instantiate() as OficioScreen
		add_child_autofree(window)
		window.ask(null)
		for id: StringName in window.ids:
			window.describe(id)
			await wait_process_frames(2)
			var panel := window.get_node(^"%Panel") as Control
			assert_true(VIEW.encloses(panel.get_global_rect()), "%s, %s: the window is on the view: %s" % [locale, id, panel.get_global_rect()])


func test_the_credits_read_in_english() -> void:
	Habla.set_locale("en")
	var screen := CREDITS_SCREEN.instantiate() as CreditsScreen
	add_child_autofree(screen)
	screen.show_credits(load(CREDITS) as ArtCredits)
	assert_eq(_wrong_on(screen), "", "no Spanish on the credits")
	assert_true(screen.list_texts()[1].begins_with("Licensed under CC BY 4.0"), screen.list_texts()[1])
	var marked: int = 0
	for text: String in screen.entry_texts():
		assert_false(text.contains(", de ") or text.contains("(modificado)"), text)
		marked += 1 if text.ends_with("(modified)") else 0
	assert_gt(marked, 0, "the changed packs are marked")


## el-ingles-al-dia, solo: "Talk to the tourist", never "Talk to The tourist": a name that starts with an
## article is written into its prompt, in both languages. El Loco and El Chino are names and keep theirs.
func test_one_player_reads_every_talk_prompt_as_a_sentence() -> void:
	var article := RegEx.create_from_string(" (The|Los|Las|El (?!Loco|Chino)|La) ")
	var read: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		var talk := NpcTalk.create(npc, GameState.content, 1)
		if talk == null or talk.dialogue == null:
			continue
		for locale: String in ["es", "en"]:
			for favour: QuestData in talk.favours + ([null] as Array[QuestData]):
				var prompt: String = talk.prompt_text(locale, favour != null, favour)
				read += 1
				if prompt != npc.get_display_name(locale):
					assert_null(article.search(prompt), "%s, %s: %s" % [id, locale, prompt])
	assert_gt(read, 30, "the prompts were read")

extends GutTest
## mijo-y-mija: how a text reads for a woman and for a man (text-and-language "Words for a woman and for a
## man"), and the guards over everything the game says: every mark is whole, no bar ever reaches the screen,
## and nobody tells a player "estás cansado" with one word for both.

const HER: String = "body_woman:1:hair_6"
const HIM: String = "body_man:1:hair_0"
const ROOTS: PackedStringArray = ["res://resources", "res://scenes", "res://scripts"]
## Written like marks and no texts of the game's.
const NOT_TEXT: PackedStringArray = ["res://scripts/text/habla.gd", "res://scripts/levels/generation/paraje_dresser.gd"]

var was_her: bool


func before_each() -> void:
	was_her = Habla.woman
	Habla.woman = false


func after_each() -> void:
	Habla.woman = was_her


# --- how a text is read -----------------------------------------------------------------------------

func test_what_people_call_the_player_goes_with_who_they_are() -> void:
	for pair: Array in [
		["Agua, socio.", "Agua, socia."], ["¡Hermano, corre!", "¡Mi hermana, corre!"], ["Oye, mi hermano, mira.", "Oye, mi hermana, mira."],
		["Mijo, come.", "Mija, come."], ["Ay mijo qué hambre", "Ay mija qué hambre"], ["Compadre, dale.", "Muchacha, dale."],
		["—Ciudadano: su carné.", "—Ciudadana: su carné."], ["Bien hecho, campeón.", "Bien hecho, campeona."],
	]:
		assert_eq(Habla.said(pair[0], false), pair[0], "to a man as it is written")
		assert_eq(Habla.said(pair[0], true), pair[1])


func test_talk_of_somebody_else_stays() -> void:
	for text: String in ["Mi socio duerme.", "Un compadre de Regla", "El ciudadano no aparece", "Asere, corre.", "Tu hermano llamó.", "Los mijos del barrio"]:
		assert_eq(Habla.said(text, true), text)
	assert_eq(Habla.said("Oye, {socio|socio}, cállate.", true), "Oye, socio, cállate.", "a call to another man says so")
	var talk := load("res://resources/dialogue/otros_balseros_talk.tres") as DialogueData
	for state: DialogueStateData in talk.states:
		for line: DialogueLineData in state.lines:
			if line.id == &"otros_balseros_chat_3":
				assert_string_contains(Habla.both(line.text_es, line.text_en, "es", true), "Mi socio, por educación,", "the rafter's partner is a man to everybody")
	assert_eq(Habla.said("Hacia {rumbo}, con {n}.", true), "Hacia {rumbo}, con {n}.", "a mark with no bar is somebody else's")


func test_a_mark_holds_both_forms() -> void:
	var text: String = "'Tás {mojao|mojá}, {mi socio|mi socia}: %d grados."
	assert_eq(Habla.said(text, false), "'Tás mojao, mi socio: %d grados.")
	assert_eq(Habla.said(text, true) % 9, "'Tás mojá, mi socia: 9 grados.")
	assert_eq(Habla.said("Llegó sol{o|a}.", true), "Llegó sola.")
	assert_eq(Habla.said("{|Y tú, }qué", true), "Y tú, qué", "one of the forms can be nothing")


func test_the_reader_is_this_installs_own_player_unless_told() -> void:
	assert_eq(Habla.both("{Solo|Sola}", ""), "Solo")
	Habla.woman = true
	assert_eq(Habla.both("{Solo|Sola}", ""), "Sola")
	assert_eq(Habla.both("{Solo|Sola}", "", "es", false), "Solo", "about a man, on a woman's screen")
	assert_eq(Habla.raw("{Solo|Sola}", "", "es"), "{Solo|Sola}", "what is kept keeps both")
	assert_eq(Habla.both("Mijo.", "Kid.", "en"), "Kid.")


# --- names, nicknames, titles ------------------------------------------------------------------------

func test_whoever_gives_no_name_is_a_balsera() -> void:
	assert_eq(GameSettings.called("Balsero", true), "Balsera")
	assert_eq(GameSettings.called("Balsero 3", true), "Balsera 3")
	assert_eq(GameSettings.called("Balsera 3", false), "Balsero 3")
	for own: String in ["Yuni", "Balserón", "Balsero Mayor", "El Balsero"]:
		assert_eq(GameSettings.called(own, true), own, "a name somebody wrote stays")
	var kept := GameSettings.new(UserTmp.path("test_mijo_y_mija.cfg"))
	kept.player_name = "Balsera"
	assert_eq(kept.player_name, "Balsero", "one name is kept, so both programs know it")
	assert_eq(CoopSession.free_name("Balsera", {1: "Balsero"} as Dictionary[int, String]), "Balsero 2")


func test_the_nickname_and_the_lone_survivor_are_hers() -> void:
	var table := Nombretes.standard()
	for nickname: NombreteData in table.rows:
		for locale: String in Habla.LOCALES:
			for times: int in [1, 3]:
				for her: bool in [false, true]:
					assert_false(nickname.text(times, locale, her).contains("|"), String(nickname.id))
	var made := NombreteData.new()
	made.name_es = "{Rey|Reina} del Coco"
	made.why_es = "bajó %d veces, {solo|sola}."
	assert_eq(made.text(1, "es", true), "Reina del Coco: bajó una vez, sola.")
	assert_eq(made.text(2, "es", false), "Rey del Coco: bajó 2 veces, solo.")
	var solo: StringName = EndingScene.IDS[DataEnums.Ending.SOLO]
	assert_eq(Finales.title(solo, GameState.content, false), "Solo")
	assert_eq(Finales.title(solo, GameState.content, true), "Sola")
	var summary := RunSummary.new()
	summary.ending_id = DataEnums.Ending.SOLO
	summary.looks = {1: {"slot": 0, "pinta": HIM}, 2: {"slot": 1, "pinta": HER}}
	summary.entries = [{"peer": 1, "dead": true}, {"peer": 2, "dead": false}] as Array[Dictionary]
	assert_true(summary.told_to_a_woman(), "the one who arrived is a woman, whoever reads it")
	summary.entries[0]["dead"] = false
	summary.entries[1]["dead"] = true
	Habla.woman = true
	assert_false(summary.told_to_a_woman(), "and a man here")


func test_a_womans_voice_is_higher_than_a_mans_in_the_same_seat() -> void:
	for slot: int in NetPeers.MAX_PLAYERS:
		var him: HablaVoice = HablaVoice.of_player(slot, false)
		var her: HablaVoice = HablaVoice.of_player(slot, true)
		assert_eq(him.id, her.id, "the seat keeps its instrument")
		assert_gt(her.pitch, him.pitch * 1.2, "seat %d" % (slot + 1))
		assert_almost_eq(HablaVoice.of_player(slot).pitch, (her if Pinta.is_woman("", slot) else him).pitch, 0.0001, "the seat's own person as before")


func test_the_trades_keep_their_order_and_have_both_names() -> void:
	var order: Array[StringName] = OficioScreen.background_ids(GameState.content)
	var names: PackedStringArray = []
	for id: StringName in order:
		names.append(Habla.said((GameState.content.get_entry(OficioScreen.CONTENT_TYPE, id) as BackgroundData).name_es, false))
	var own: PackedStringArray = names.slice(0, -1)
	var sorted: PackedStringArray = own.duplicate()
	sorted.sort()
	assert_eq(own, sorted, "by the name a man reads, the one a landed run opens last")
	assert_true(names.has("Pescador"))
	var fisher := GameState.content.get_entry(OficioScreen.CONTENT_TYPE, &"pescador") as BackgroundData
	if fisher != null:
		Habla.woman = true
		assert_eq(fisher.get_display_name("es"), "Pescadora")


# --- guards over everything the game says -----------------------------------------------------------

func test_every_mark_is_whole_in_both_languages() -> void:
	var mark := RegEx.create_from_string("\\{[^{}\"\n]*[^{}\"\n ]*\\|(?! )[^{}\"\n]*\\}")
	var seen: int = 0
	for path: String in _files():
		var text: String = FileAccess.get_file_as_string(path)
		if not text.contains("|"):
			continue
		for found: RegExMatch in mark.search_all(text):
			var whole: String = found.get_string()
			seen += 1
			assert_eq(whole.count("|"), 1, "%s: %s has a man's form and a woman's" % [path, whole])
			assert_false(whole.contains("%"), "%s: %s: a value goes outside of the mark" % [path, whole])
			assert_ne(whole.length(), 3, "%s: an empty mark" % path)
	assert_gt(seen, 100, "the guard reads the game's texts")
	for entry: PackedStringArray in _catalog():
		for shown: String in entry:
			for her: bool in [false, true]:
				assert_false(Habla.said(shown, her).contains("|"), "a bar would reach the screen: %s" % shown)


func test_no_text_of_the_content_shows_a_bar() -> void:
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	for path: String in _files("tres"):
		var text: String = FileAccess.get_file_as_string(path)
		if not text.contains("|"):
			continue
		for found: RegExMatch in quoted.search_all(text):
			var line: String = found.get_string(1)
			if line.contains("|"):
				assert_false(Habla.said(line, false).contains("|") or Habla.said(line, true).contains("|"), "%s: %s" % [path, line])


## What is said to a player, or by one, with an ending that is a man's alone: "estás cansao", "me quedé solo".
## Not a fault when it is somebody else's: a man who talks of himself (HE_SAYS), or a thing (A_THING).
func test_nobody_takes_the_player_for_a_man() -> void:
	var to_you := RegEx.create_from_string("(?i)(?<![\\w'])(estás|'tás|estés|estabas|eres|eras|seas|serás|quedaste|te quedas|te quede|te quedaste|andas|vienes|viniste|te ves|te veo|te vi|te creo|sigues|llegas|llegaste|sales|saliste|te pones|te pusiste)\\s+(?:(?:muy|más|bien|medio|tan|ya|todo|to'|un|el|casi)\\s+){0,2}(\\w+(?:ado|ido|ao|ío|oso|ento|ito)|solo|loco|flaco|vivo|listo|muerto|bruto|bobo|tonto|quieto|dueño|primero|último|mismo|nuevo|viejo|guapo)(?!\\w)")
	var found: PackedStringArray = []
	for path: String in _files("tres"):
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if not (line.contains("_es") or line.contains("PackedStringArray")):
				continue
			var hers: String = Habla.said(line, true)
			for hit: RegExMatch in to_you.search_all(hers):
				if not THIRD.has(hit.get_string().to_lower()):
					found.append("%s: %s" % [path.get_file(), hit.get_string()])
	assert_eq(found, PackedStringArray(), "said to a woman too")


## Alfredo's English: "You again, man." is said to the player. "Man, ..." that opens a sentence is nobody.
func test_nobody_calls_her_man() -> void:
	var man := RegEx.create_from_string("(?<=, )man(?=[,.!?])")
	var found: PackedStringArray = []
	for path: String in _files("tres"):
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if man.search(Habla.said(line, true)) != null:
				found.append("%s: %s" % [path.get_file(), line.left(120)])
	assert_eq(found, PackedStringArray(), "said to a woman too")


## Whoever hosts, plays alone or waits in the water may be a woman, and a menu has no joke to keep.
func test_the_menus_name_nobody_a_man() -> void:
	var old := RegEx.create_from_string("(?i)(anfitrión|(el|al|del) que hospeda|hospede otro|(jugar|jugando) solo|tu balsero|zurdos)")
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var found: PackedStringArray = []
	for path: String in _files():
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if line.strip_edges().begins_with("#"):
				continue
			for words: RegExMatch in quoted.search_all(line):
				if old.search(words.get_string(1)) != null:
					found.append("%s: %s" % [path.get_file(), words.get_string(1).left(120)])
	assert_eq(found, PackedStringArray(), "quien hospeda, a solas, tu cuerpo")


## Said to somebody who is a man: Nano, in his sister's letter.
const THIRD: PackedStringArray = ["vienes solo"]


# --- helpers -----------------------------------------------------------------------------------------

func _files(only: String = "") -> PackedStringArray:
	var found: PackedStringArray = []
	for root: String in ROOTS:
		_walk(root, only, found)
	return found


func _walk(folder: String, only: String, found: PackedStringArray) -> void:
	for named: String in DirAccess.get_files_at(folder):
		var kind: String = named.get_extension()
		if kind == only or (only.is_empty() and ["tres", "gd", "tscn"].has(kind)):
			if not NOT_TEXT.has(folder.path_join(named)):
				found.append(folder.path_join(named))
	for inner: String in DirAccess.get_directories_at(folder):
		_walk(folder.path_join(inner), only, found)


# The menus, as [Spanish, English].
func _catalog() -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	var english := load("res://locale/en.po") as Translation
	for id: StringName in english.get_message_list():
		rows.append(PackedStringArray([String(id), String(english.get_message(id))]))
	return rows

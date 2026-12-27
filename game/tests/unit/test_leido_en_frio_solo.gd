extends GutTest
## leido-en-frio (specs/npcs-dialogue "A joke has one owner"), with exactly 1 player, offline.
## A machine cannot tell whether two jokes are the same, but it can hear two people end on the same
## words. When this test names a line you wrote, look who else says it: design.md of the change has the
## list of who keeps which joke. If the words are an order or a plain request, list them below.

const DIALOGUE: String = "res://resources/dialogue"
## How many words at the end of a line make an ending.
const TAIL: int = 4
## Voices that are one: the narrator, the player's own thoughts and what the game says of a fall.
const HOUSE: Array[StringName] = [&"narrator", &"player", &""]
## Two crews of one trade who say the same business in the same words.
const ONE_TRADE: Dictionary[StringName, StringName] = {&"lancheros_del_fardo": &"lancheros"}
## Endings that two people may share, with the reason.
const SHARED: Dictionary[String, String] = {
	"will you take me": "a plain request",
	"dame algo de comer": "a plain request",
	"me something to eat": "a plain request",
	"queda algo de comer": "a plain request",
	"anything left to eat": "a plain request",
	"el pomo a s": "the name of a key's action",
	"you never saw us": "what anybody outside the law asks",
	"hueco en la duna": "the way to live through a hurricane, one wording",
	"pit in the dune": "the way to live through a hurricane, one wording",
	"you in the water": "a warning",
	"keep your head down": "an order",
	"el noventa y cuatro": "a year",
	"on the ration book": "a thing everybody has",
	"la cola del pan": "a place everybody knows",
	"in the bread line": "a place everybody knows",
	"que no se mueve": "a star and the land, both true",
	"to' el que llega": "plain words",
	"mirando pa'l otro lao": "the officer says it, the player laughs at it",
	"looking the other way": "the officer says it, the player laughs at it",
	"hora es el show": "Yamilé tells what Gary keeps asking",
}

## un-chiste-un-dueno: jokes of docs/JOKES.md that have words of their own, and the files that tell them.
## Anywhere else in the game's texts the same words are a second telling. The pattern reads small letters.
const TOLD_IN: Dictionary[String, Array] = {
	"(por|for) inventar(io|y)": ["patrol_boat"],
	"(esa|esta) cara\\b[^.?!]*conozco|conozco (esa|esta) cara|know th(at|is) face": ["beat_la_captura"],
	"segundo ?tomo|second volume|volume ?two": ["beat_la_captura"],
	"cliente frecuente|frequent (guest|customer)|(carné|tarjeta) de (pasajero|cliente)": ["beat_la_captura"],
	"sartén|frying pan": ["otros_balseros_talk"],
	"este la(d)?o ya|this side('s| is) (well )?done": ["turista_talk"],
	"(en|de) reunión|in a meeting": ["recomendado_lemas"],
	"diagnóstico:|diagnosis:": ["dayana_talk"],
	"extra ?inning": ["yusnavy_talk"],
	"suspende la reunión|meeting('s| is) (off|adjourned|suspended)": ["fefa_talk"],
	"no pide carné|(doesn't|does not) ask for (your |an? )?id\\b": ["death_one_liners", "libreta_lines"],
	"se me fue la corriente|the current's been cut": ["meter_voices"],
}


func test_two_people_never_end_on_the_same_words() -> void:
	var ends: Dictionary[String, Dictionary] = {}
	var read: int = 0
	for file: String in DirAccess.get_files_at(DIALOGUE):
		var talk := load(DIALOGUE.path_join(file)) as DialogueData if file.ends_with(".tres") else null
		if talk == null:
			continue
		for state: DialogueStateData in talk.states:
			if state.state == NpcTalk.PROMPT:
				continue
			for line: DialogueLineData in state.lines:
				read += 1
				for text: String in [line.text_es, line.text_en]:
					var end: String = _end(text)
					if end.is_empty():
						continue
					var who: Dictionary = ends.get_or_add(end, {})
					who.get_or_add(_voice(line.speaker_id), line.id)
	assert_gt(read, 2000, "the talks were read")
	var twice := PackedStringArray()
	for end: String in ends:
		if ends[end].size() > 1 and not SHARED.has(end):
			twice.append("\"%s\": %s" % [end, ", ".join(PackedStringArray(ends[end].values()))])
	assert_eq(twice.size(), 0, "two people end on the same words:\n" + "\n".join(twice))
	for end: String in SHARED:
		assert_true(ends.has(end) and ends[end].size() > 1, "\"%s\" is shared no longer: take it off the list" % end)


## Whoever tells it, in a talk, on a sign, on an item or in a notice.
func test_solo_an_owned_joke_is_told_by_its_owner_alone() -> void:
	var texts: Dictionary[String, String] = {}
	_read_texts("res://resources", texts)
	assert_gt(texts.size(), 300, "the game's texts were read")
	for joke: String in TOLD_IN:
		var words := RegEx.create_from_string(joke)
		var tellers := PackedStringArray()
		for file: String in texts:
			if words.search(texts[file]) != null:
				tellers.append(file)
		tellers.sort()
		assert_eq(tellers, PackedStringArray(TOLD_IN[joke]), "\"%s\": docs/JOKES.md says whose joke it is" % joke)


## What is said by a lone player's own thoughts in the squall, and by Ramón and Gary to whoever comes back.
func test_solo_the_ones_who_told_it_second_have_a_line_of_their_own() -> void:
	var wanted: Dictionary[StringName, String] = {
		&"ramon_greet_otra_vez_1": "langosta", &"turista_greet_otra_vez_c_1": "reseña", &"tania_greet_otra_vez_2": "techo",
		&"heat_50_nublao_no_shade_1": "al agua", &"heat_50_no_shade_4": "al agua", &"yunior_mar_turbonada_1": "tarea",
	}
	var found: int = 0
	for file: String in ["ramon_talk", "turista_talk", "tania_talk", "meter_voices", "yunior_talk"]:
		for state: DialogueStateData in (load(DIALOGUE.path_join(file + ".tres")) as DialogueData).states:
			for line: DialogueLineData in state.lines:
				if wanted.has(line.id):
					found += 1
					assert_true(line.text_es.to_lower().contains(wanted[line.id]), "%s: %s" % [line.id, line.text_es])
	assert_eq(found, wanted.size(), "each is still said")


## The lines with a text in them of every .tres under [param dir], in small letters, by the file's name.
func _read_texts(dir: String, into: Dictionary[String, String]) -> void:
	for sub: String in DirAccess.get_directories_at(dir):
		_read_texts(dir.path_join(sub), into)
	for file: String in DirAccess.get_files_at(dir):
		if file.ends_with(".tres"):
			var told: String = into.get(file.get_basename(), "")
			into[file.get_basename()] = told + FileAccess.get_file_as_string(dir.path_join(file)).to_lower()


## The last words of [param text] in small letters, without a hashtag said out loud; empty when the line
## is as short as an ending.
func _end(text: String) -> String:
	var words := PackedStringArray()
	for found: RegExMatch in RegEx.create_from_string("[\\p{L}\\p{N}']+").search_all(RegEx.create_from_string("Hashtag \\S+").sub(text, "", true).to_lower()):
		words.append(found.get_string())
	return "" if words.size() <= TAIL else " ".join(words.slice(-TAIL))


func _voice(speaker: StringName) -> StringName:
	return &"" if HOUSE.has(speaker) else ONE_TRADE.get(speaker, speaker)


## Caught twice in one run, a run being an hour or two: nobody speaks of last week.
func test_solo_the_second_capture_is_of_today() -> void:
	var capture := load(DIALOGUE.path_join("beat_la_captura.tres")) as DialogueData
	var ways: int = 0
	for state: DialogueStateData in capture.states:
		for line: DialogueLineData in state.lines:
			if not String(line.id).begins_with("captura_open_again"):
				continue
			ways += 1
			for word: String in ["semana", "mes ", "ayer"]:
				assert_false(line.text_es.contains(word), "%s: %s" % [line.id, line.text_es])
			for word: String in ["week", "month", "yesterday"]:
				assert_false(line.text_en.contains(word), "%s: %s" % [line.id, line.text_en])
	assert_gt(ways, 2, "in more than two ways")


## She stands beside a coconut palm, and a palm gives no shade: what she says of the sun sends a lone
## player under a roof.
func test_solo_the_lady_of_the_cay_sends_you_under_a_roof() -> void:
	var talk := load(DIALOGUE.path_join("senora_del_cayo_talk.tres")) as DialogueData
	var sun: int = 0
	for state: DialogueStateData in talk.states:
		for line: DialogueLineData in state.lines:
			assert_false(line.text_es.contains("en la sombra") or line.text_es.contains("esa sombra"), "%s: %s" % [line.id, line.text_es])
			if line.text_es.contains("el sol ") or String(line.id).begins_with("senora_del_cayo_noticias_caloron"):
				sun += 1
				assert_true(line.text_es.contains("techo") and line.text_en.contains("roof"), "%s: %s" % [line.id, line.text_es])
	assert_gt(sun, 2, "the greeting and both ways of the news")


## Doctor Alfredo swears in English and prays in Spanish; "man" is seasoning.
func test_alfredo_does_not_say_man_in_every_line() -> void:
	var said: int = 0
	var lines: int = 0
	var man := RegEx.create_from_string("(?i)\\bman\\b")
	for state: DialogueStateData in (load(DIALOGUE.path_join("alfredo_talk.tres")) as DialogueData).states:
		for line: DialogueLineData in state.lines:
			lines += 1
			said += int(man.search(line.text_en) != null)
	assert_between(said, 1, lines / 8, "%d of %d lines" % [said, lines])

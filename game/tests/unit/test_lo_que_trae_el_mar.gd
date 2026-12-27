extends GutTest
## lo-que-trae-el-mar (crossing "What the sea brings, in other words"): what is said of what floats by and
## of whoever is met at sea has several ways. Every one fits where it shows, in both languages, is spoken in
## Cuban, and still tells what happened. test_lo_que_trae_el_mar_solo plays it with one player.

const ENCOUNTERS: Array[String] = ["naufrago", "otra_balsa", "cardumen", "tortuga_enredada"]
const LISTS: Array[String] = ["sight_line", "taken_line", "lost_line"]
## What each way names, by list: Spanish, English (any of the words).
const NAMES: Dictionary[String, Array] = {
	"naufrago sight_line": [["Arrímate y súbelo"], ["Get close and pull him up"]],
	"tortuga_enredada sight_line": [["Arrímate y suéltala"], ["Get close and cut her loose"]],
	"cardumen sight_line": [["Arrímate"], ["Get close"]],
	"tortuga_enredada taken_line": [["atarraya"], ["net"]],
	"tortuga_enredada lost_line": [["enredá", "enredo"], ["tangle"]],
	"otra_balsa sight_line": [["balsa"], ["raft"]],
	"balseros_robados sight_line": [["robaste"], ["robbed"]],
	"balseros_ayudados sight_line": [["soga"], ["rope"]],
	"balseros_ayudados taken_line": [["tiran algo pa'cá"], ["toss something over"]],
	"cardumen taken_line": [["elfines"], ["olphins"]],
	"cardumen lost_line": [["delfines"], ["dolphins"]],
	"fardo sight_line": [["fardo"], ["bale"]],
	"fardo taken_line": [["fardo"], ["bale"]],
}

var strait: EstrechoTuning = EstrechoTuning.standard()


# Every list of the crossing's line row, pairs flattened, by a name for it.
func _rows() -> Dictionary[String, PackedStringArray]:
	var out: Dictionary[String, PackedStringArray] = {}
	for id: String in ENCOUNTERS:
		var met := load("res://resources/encounter_%s.tres" % id) as EncounterTuning
		var from: Array[Resource] = [met]
		from.append_array(met.moods)
		for one: Resource in from:
			for list: String in LISTS:
				var pairs: PackedStringArray = one.get(list)
				if not pairs.is_empty():
					out["%s %s" % [id if one == met else String((one as EncounterMood).flag), list]] = pairs
	for list: String in ["sight_line", "taken_line"]:
		out["fardo %s" % list] = FardoTuning.standard().get(list)
	return out


func test_each_thing_has_three_ways_in_both_languages_and_no_two_are_the_same() -> void:
	var lists: Dictionary[String, PackedStringArray] = _rows()
	assert_eq(lists.size(), 19)
	for sight: SeaSightData in SeaSightTable.standard().sights:
		lists["sight %s" % sight.id] = sight.line
	for what: String in lists:
		assert_eq(lists[what].size() % 2, 0, what)
		assert_gte(LineWays.count(lists[what]), 3, what)
		for words: String in lists[what]:
			assert_eq(lists[what].count(words), 1, words)
			assert_false(words.is_empty(), what)


func test_every_way_fits_where_it_shows() -> void:
	var lists: Dictionary[String, PackedStringArray] = _rows()
	for what: String in lists:
		for words: String in lists[what]:
			assert_lte(HudStyle.wrap(words, CrossingHud.line_width()).size(), CrossingHud.LINE_ROWS, words)
	for sight: SeaSightData in SeaSightTable.standard().sights:
		for words: String in sight.line:
			assert_lte(words.length(), 120, words)


func test_every_way_tells_the_same_thing() -> void:
	var lists: Dictionary[String, PackedStringArray] = _rows()
	for what: String in NAMES:
		for i: int in lists[what].size():
			var named: bool = (NAMES[what][i % 2] as Array).any(func(word: String) -> bool: return lists[what][i].contains(word))
			assert_true(named, "%s: %s" % [what, lists[what][i]])


func test_the_fisherman_has_as_many_pages_in_every_way() -> void:
	assert_gte(strait.fisherman_more.size(), 2)
	for pages: PackedStringArray in strait.fisherman_more:
		assert_eq(pages.size(), strait.fisherman_pages.size())
		assert_string_contains(pages[0], "sin luces")
		assert_string_contains(pages[0], "Tiren el cabo")
		assert_string_contains(pages[1], "line")
		assert_false(pages[2].contains("cabo"), "by the last one he has let go")
	assert_eq(strait.fisherman_line(1.0, "es", 1), strait.fisherman_more[0][0])
	assert_eq(strait.fisherman_line(5.0, "en", 2), strait.fisherman_more[1][3])
	assert_eq(strait.fisherman_line(1.0, "es", 9), strait.fisherman_pages[0], "a way there is not: the plain one")


func test_every_note_says_where_to_look() -> void:
	var tuning: BottleTuning = BottleTuning.standard()
	assert_gte(tuning.notes_es.size(), 6)
	for note: String in tuning.notes_es:
		assert_string_contains(note, "un palo con un trapo")
		assert_true(note.contains("isla") or note.contains("cayo"), note)
	for note: String in tuning.notes_en:
		assert_string_contains(note, "pole with a rag")
		assert_string_contains(note, "next cay")


func test_they_are_said_in_cuban() -> void:
	var spoken: Array[String] = []
	var lists: Dictionary[String, PackedStringArray] = _rows()
	for sight: SeaSightData in SeaSightTable.standard().sights:
		lists[String(sight.id)] = sight.line
	for i: int in strait.fisherman_more.size():
		lists["fisherman %d" % i] = strait.fisherman_more[i]
	for what: String in lists:
		for i: int in range(0, lists[what].size(), 2):
			spoken.append(lists[what][i])
	spoken.append_array(Array(BottleTuning.standard().notes_es))
	for line: String in spoken:
		for word: String in PeopleRig.TEXTBOOK:
			assert_false(line.contains(word), "%s in %s" % [word, line])


func test_the_ways_of_a_list_wrap_and_an_empty_one_says_nothing() -> void:
	var pairs := PackedStringArray(["uno", "one", "dos", "two"])
	assert_eq(LineWays.count(pairs), 2)
	assert_eq(LineWays.way(pairs, 1, "en"), "two")
	assert_eq(LineWays.way(pairs, 2, "es"), "uno")
	assert_eq(LineWays.way(PackedStringArray(), 0, "es"), "")
	assert_eq(LineWays.new().line(null, "x", pairs, "es"), "uno", "with no session, the plain one")

extends GutTest
## atencion-atencion (guardacostas-stealth "The loudhailer in other words", crossing "The cutter in other
## words"): the coast guard has several ways to say each thing. Every one fits where it shows, in both
## languages, keeps the voice of whoever speaks (formal over the loudhailer, Cuban on the jet ski and the
## raft) and still says what it is about. test_atencion_atencion_solo plays it with one player.

const BOAT: CreatureData = preload("res://resources/creatures/patrol_boat.tres")
const SKI: CreatureData = preload("res://resources/creatures/jet_ski.tres")
const LAUNCH: CreatureData = preload("res://resources/creatures/lancha_de_las_seis.tres")
const CUTTERS: Array[CutterTuning] = [preload("res://resources/cutter_tuning.tres"), preload("res://resources/cutter_us_tuning.tres")]
## What every way of a cause names, in Spanish and in English (any of the words).
const NAMES: Dictionary[StringName, Array] = {
	&"sight": [["¡Alto!"], ["Halt!"]],
	&"water": [["agua"], ["water"]],
	&"launch": [["mbarcación", "flota", "salida"], ["essel", "floating", "departure"]],
	&"smoke": [["umo"], ["moke"]],
	&"noise": [["uido"], ["oise"]],
	&"flare": [["engala", "uegos artificiales"], ["lare", "fireworks"]],
	&"sweep": [["egistr"], ["earch"]],
}
## Said by the riders themselves, who talk Cuban.
const RIDERS: Array[String] = ["passed", "lost", "in_port"]
const HAILS: Array[String] = ["loudhailer", "chase_hail", "caught"]


# Every way the coast guard has on land, [Spanish, English] by a name for it.
func _on_land() -> Dictionary[String, Array]:
	var out: Dictionary[String, Array] = {}
	# lo-nunca-leido: the men on the water bike have words of their own for what they hear.
	for creature: CreatureData in [BOAT, SKI]:
		for cause: int in PatrolData.ALERT_CAUSES.size():
			if not creature.patrol.cause_line(cause, "es").is_empty():
				out["%s %s" % [creature.id, PatrolData.ALERT_CAUSES[cause]]] = [creature.patrol.cause_ways(cause, "es"), creature.patrol.cause_ways(cause, "en")]
	for level: int in range(1, BOAT.patrol.vigil_lines_es.size() + 1):
		out["boat level %d" % level] = [BOAT.patrol.vigil_ways(level, "es"), BOAT.patrol.vigil_ways(level, "en")]
	for creature: CreatureData in [BOAT, SKI, LAUNCH]:
		for list: String in ["alert_lines", "give_up_lines", "taken_lines", "squad_land_lines", "squad_spot_lines", "squad_leave_lines"]:
			var es: PackedStringArray = creature.patrol.get("%s_es" % list)
			if not es.is_empty():
				out["%s %s" % [creature.id, list]] = [es, creature.patrol.get("%s_en" % list)]
	return out


func test_each_thing_is_said_in_several_ways_in_both_languages_and_no_two_are_the_same() -> void:
	var land := _on_land()
	assert_gte(land.size(), 18)
	for what: String in land:
		var es: PackedStringArray = land[what][0]
		var en: PackedStringArray = land[what][1]
		assert_eq(es.size(), en.size(), what)
		if what != "patrol_boat alert_lines":
			assert_gte(es.size(), 3, what)
		for ways: PackedStringArray in [es, en]:
			for way: String in ways:
				assert_eq(ways.count(way), 1, way)
	for tuning: CutterTuning in CUTTERS:
		for list: String in RIDERS + HAILS:
			var pairs: PackedStringArray = tuning.get(list)
			assert_eq(pairs.size() % 2, 0, list)
			assert_gte(LineWays.count(pairs), 8 if list == "loudhailer" else 3, list)
			for way: String in pairs:
				assert_eq(pairs.count(way), 1, way)


func test_every_call_on_land_fits_its_window() -> void:
	var land := _on_land()
	for what: String in land:
		for ways: PackedStringArray in land[what]:
			for way: String in ways:
				assert_lte(CallWindows.rows(way).size(), 3, "%s: %s" % [what, way])


func test_each_way_of_an_alert_says_what_it_is_about() -> void:
	for cause: StringName in NAMES:
		var index: int = PatrolData.ALERT_CAUSES.find(cause)
		for at: int in 2:
			for way: String in BOAT.patrol.cause_ways(index, ["es", "en"][at]):
				var named: bool = (NAMES[cause][at] as Array).any(func(word: String) -> bool: return way.contains(word))
				assert_true(named, "%s: %s" % [cause, way])
	for way: String in BOAT.patrol.vigil_ways(2, "es"):
		assert_string_contains(way, "registrar la costa")
	for way: String in BOAT.patrol.vigil_ways(2, "en"):
		assert_string_contains(way, "searched")
	for way: String in LAUNCH.patrol.give_up_lines_es:
		assert_string_contains(way, "cayo del faro")
	assert_true(BOAT.patrol.cause_ways(0, "es").is_empty(), "nothing, for no cause")
	assert_true(BOAT.patrol.vigil_ways(0, "es").is_empty())
	assert_true(BOAT.patrol.vigil_ways(9, "en").is_empty())


func test_a_boat_with_somebody_aboard_does_not_say_that_nobody_was_there() -> void:
	for creature: CreatureData in [BOAT, SKI]:
		for locale: String in ["es", "en"]:
			var taken: PackedStringArray = PatrolLook.ways_for(creature.patrol, locale, false, PatrolData.TAKEN)
			assert_eq(taken, creature.patrol.get("taken_lines_%s" % locale))
			for way: String in taken:
				assert_false((creature.patrol.get("give_up_lines_%s" % locale) as PackedStringArray).has(way), way)
	for way: String in BOAT.patrol.taken_lines_es:
		assert_string_contains(way, "Detención")
	assert_eq(PatrolLook.ways_for(LAUNCH.patrol, "es", false, PatrolData.TAKEN), LAUNCH.patrol.give_up_lines_es, "the launch takes nobody")


func test_on_duty_they_speak_by_the_book_and_the_jet_ski_and_the_riders_do_not() -> void:
	var formal: Array[String] = []
	var land := _on_land()
	for what: String in land:
		if not what.begins_with("jet_ski"):
			formal.append_array(Array(land[what][0]))
	for tuning: CutterTuning in CUTTERS:
		for list: String in HAILS:
			var pairs: PackedStringArray = tuning.get(list)
			for n: int in LineWays.count(pairs):
				formal.append(LineWays.way(pairs, n, "es"))
	for line: String in formal:
		for word: String in ["pa'", "na'", "to'", "'tá", "'toy", "asere"]:
			assert_false(line.contains(word), line)
	# "Nadie nada así" swims, so it stays whole.
	var ski: String = " ".join(SKI.patrol.cause_ways(PatrolData.ALERT_CAUSES.find(&"noise"), "es") + SKI.patrol.alert_lines_es + SKI.patrol.give_up_lines_es + SKI.patrol.taken_lines_es).replace("Nadie nada así", "")
	assert_string_contains(ski, "na'")
	for word: String in PeopleRig.TEXTBOOK:
		assert_false(ski.contains(word), "%s in %s" % [word, ski])
		for tuning: CutterTuning in CUTTERS:
			for list: String in RIDERS:
				assert_false(" ".join(tuning.get(list) as PackedStringArray).contains(word), "%s in %s" % [word, list])


func test_the_content_check_wants_as_many_ways_in_one_language_as_in_the_other() -> void:
	assert_eq(ContentValidator._check_other_ways("boat", BOAT.patrol), PackedStringArray())
	var broken := BOAT.patrol.duplicate(true) as PatrolData
	broken.cause_more_en = {&"smoke": PackedStringArray(["Smoke!"])}
	broken.vigil_more_en = [PackedStringArray(["More!"])]
	broken.taken_lines_en = PackedStringArray()
	var errors: String = "\n".join(ContentValidator._check_other_ways("boat", broken))
	assert_string_contains(errors, "cause_more_en")
	assert_string_contains(errors, "smoke")
	assert_string_contains(errors, "vigil_more_en")
	assert_string_contains(errors, "taken_lines_en")

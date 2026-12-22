extends GutTest
## otro-cartel (island-generation "Another sign on the next island"): a run's first two islands share the
## scenes that carry words (the camp, the stranded boat, the raft for sale), and on the second the sign is
## another one's. Pure, and then with exactly 1 player offline, reading the signs that stand.

const SANDBAR: StringName = &"sandbar"
const COAST: StringName = &"coast_cay"
const SCENES: Array[StringName] = [&"campamento", &"bote_varado", &"se_vende_balsa"]
## Run seeds whose sandbar and coast cay both stand a camp or a stranded boat (four in five do).
const RUNS: Array[int] = [1, 2, 3, 4, 5, 6]


func _scene(id: StringName) -> ParajeData:
	return GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, id) as ParajeData


# The sign texts standing on `id`, island `index` of the run `run_seed`, as that run's player finds it.
func _signs(id: StringName, index: int, run_seed: int) -> PackedStringArray:
	var base := GameState.content.get_entry(&"islands", id) as IslandLayoutData
	var built := IslandLayout.build(ParajeDresser.island(base, run_seed, index, GameState.content).layout)
	var said := PackedStringArray()
	for sign_entry: Dictionary in built.signs:
		said.append((sign_entry["sign"] as IslandSignData).text_es)
	return said


func test_every_scene_with_words_has_a_sign_for_each_of_the_islands_that_share_it() -> void:
	for id: StringName in GameState.content.list_ids(ParajeDresser.CATALOG_TYPE):
		var scene: ParajeData = _scene(id)
		assert_eq(scene.more_signs_es.size(), scene.more_signs_en.size(), "%s: each Spanish sign has its English" % id)
		if scene.sign_es.is_empty():
			assert_true(scene.more_signs_es.is_empty(), "%s: no sign, no others" % id)
		elif not scene.once_per_run:
			assert_gte(1 + scene.more_signs_es.size(), scene.layout_ids.size(), "%s: a sign for each island that may stand it" % id)


func test_two_islands_in_a_row_never_say_the_same_and_every_sign_is_read() -> void:
	for id: StringName in SCENES:
		var scene: ParajeData = _scene(id)
		var read: Dictionary[String, bool] = {}
		for run_seed: int in range(1, 41):
			for index: int in [1, 2]:
				read[scene.sign_on(run_seed, index, "es")] = true
			assert_ne(scene.sign_on(run_seed, 1, "es"), scene.sign_on(run_seed, 2, "es"), "%s, run %d" % [id, run_seed])
			assert_ne(scene.sign_on(run_seed, 1, "en"), scene.sign_on(run_seed, 2, "en"), "%s, run %d, in English" % [id, run_seed])
			assert_eq(scene.sign_on(run_seed, 1, "es"), scene.sign_on(run_seed, 1, "es"), "the same on every peer")
		assert_eq(read.size(), 1 + scene.more_signs_es.size(), "%s: all its signs come up" % id)
		for said: String in read.keys() + Array(scene.more_signs_en):
			assert_lte(SignNote.wrap_count(said), SignNote.MAX_LINES, "it fits the sign note: %s" % said)


func test_a_scene_with_one_sign_says_it_everywhere() -> void:
	var stop: ParajeData = _scene(&"parada")
	for index: int in [3, 4, 5]:
		assert_eq(stop.sign_on(7, index, "es"), stop.sign_es)
		assert_eq(stop.sign_on(7, index, "en"), stop.sign_en)


func test_solo_reads_no_sign_twice_on_the_first_two_islands() -> void:
	var shared: int = 0
	for run_seed: int in RUNS:
		var first: PackedStringArray = _signs(SANDBAR, 1, run_seed)
		var second: PackedStringArray = _signs(COAST, 2, run_seed)
		for said: String in second:
			assert_false(first.has(said), "run %d reads twice: %s" % [run_seed, said])
		for id: StringName in SCENES:
			var scene: ParajeData = _scene(id)
			if first.has(scene.sign_on(run_seed, 1, "es")) and second.has(scene.sign_on(run_seed, 2, "es")):
				shared += 1
	assert_gt(shared, 0, "some run of these stands the same scene on both")

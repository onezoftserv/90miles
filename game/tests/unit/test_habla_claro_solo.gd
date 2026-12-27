extends GutTest
## habla-claro (ui-shell "An order says who and what", "Spoken water know-how"; crossing "The cutter in other
## words"), with exactly 1 player, offline (no hosting, no port, no second peer): the orders at sea say who
## ties down; the fishing boat's hint tells what to light; the bag's name for a jug is everybody's; the
## cutter says who it is before anything else, run after run; and nobody plans a solar still at sea.

const FISHING_HINTS: Array[String] = ["lighthouse_caridad", "mangrove_maze", "reef_traps", "rock_colony", "wreck_freighter"]
const RAIN: Array[StringName] = [&"turbonada", &"cielo"]


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func test_the_orders_at_sea_say_who_ties_down() -> void:
	var said := CrossingText.standard()
	assert_eq(CrossingText.pick(said.squall_near, "en"), "Tie yourself down, here it comes!")
	for tuning: CutterTuning in [CutterTuning.standard(), load("res://resources/cutter_us_tuning.tres") as CutterTuning]:
		for call: PackedStringArray in [tuning.called_west, tuning.called_east]:
			assert_string_contains(CrossingText.pick(call, "en"), "Tie yourself down")
			assert_string_contains(CrossingText.pick(call, "es"), "márrate")
	var words := load("res://resources/hud_text.tres") as HudText
	assert_eq(words.prompt_verb(&"tie_down", "en"), "Tie yourself down")


func test_the_fishing_boats_hint_tells_what_to_do() -> void:
	for id: String in FISHING_HINTS:
		var text: String = _text("res://resources/chains/%s.tres" % id)
		assert_string_contains(text, "Prende candela en la ", id)
		assert_string_contains(text, "hazle señas con un espejo", id)
		assert_string_contains(text, "Light a fire on the ", id)
		assert_string_contains(text, "flash it with a mirror", id)
	for path: String in ["res://resources/islands/sandbar.tres", "res://resources/islands/variants/sandbar_gemelos.tres"]:
		assert_string_contains(_text(path), "te ve si prendes candela en la orilla", path)
		assert_string_contains(_text(path), "Al mediodía, sin un espejo, ni te mira", path)
		assert_string_contains(_text(path), "if you light a fire on the shore", path)
		assert_string_contains(_text(path), "At noon, without a mirror", path)


func test_when_it_rains_everybody_asks_for_what_catches_it() -> void:
	var asked: int = 0
	for id: StringName in GameState.content.list_ids(&"dialogue"):
		var talk := GameState.content.get_entry(&"dialogue", id) as DialogueData
		if talk == null:
			continue
		for state: DialogueStateData in talk.states:
			for line: DialogueLineData in state.lines:
				if line.slot in RAIN:
					assert_false(line.text_en.to_lower().contains("bottle"), "%s: %s" % [line.id, line.text_en])
					assert_false(line.text_en.to_lower().contains("jug"), "la-ultima-lectura: no jug fills in the rain: %s" % line.id)
					asked += 1 if line.text_en.to_lower().contains("tarp") else 0
	assert_gt(asked, 5, "and several do ask")


func test_the_player_quotes_their_mother_and_not_an_old_lady() -> void:
	var voices := load("res://resources/dialogue/meter_voices.tres") as DialogueData
	var quoted: int = 0
	for state: DialogueStateData in voices.states:
		for line: DialogueLineData in state.lines:
			if line.text_es.contains("diría la vieja"):
				assert_string_contains(line.text_en, "my vieja", String(line.id))
				quoted += 1
	assert_gt(quoted, 3)


func test_yoyos_hurry_holds_at_any_hour() -> void:
	var yoyo := load("res://resources/dialogue/yoyo_talk.tres") as DialogueData
	for state: DialogueStateData in yoyo.states:
		if not state.state in [&"greet", &"call_hurry"]:
			continue
		for line: DialogueLineData in state.lines:
			assert_false(line.text_es.contains("el sol toque"), "%s: %s" % [line.id, line.text_es])
			assert_false(line.text_es.contains("sol ya 'tá bajando"), String(line.id))


func test_solo_the_heat_at_sea_sends_nobody_under_a_palm_or_into_the_water() -> void:
	NetManager.start_solo()
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	for key: StringName in [&"heat_50", &"heat_25"] as Array[StringName]:
		var afloat := StringName(key + MeterVoices.AT_SEA_SUFFIX)
		assert_gte(lines.count(afloat), 4, "%s has its own words" % afloat)
		for nth: int in lines.count(afloat):
			var line := lines.line_for(afloat, 0, nth)
			for word: String in ["techo", "al agua", "chapuz", "mata "]:
				assert_false(line.text_es.to_lower().contains(word), line.text_es)
			for word: String in ["roof", "into the water", "a dip", "palm"]:
				assert_false(line.text_en.to_lower().contains(word), line.text_en)
	NetManager.leave()


func test_the_report_says_the_raft_was_taken() -> void:
	var beat := load("res://resources/dialogue/beat_la_captura.tres") as DialogueData
	var ways: Dictionary[StringName, bool] = {}
	for state: DialogueStateData in beat.states:
		for line: DialogueLineData in state.lines:
			if String(line.id).begins_with("captura_return_") and String(line.id).ends_with("_acta"):
				ways[line.id] = true
				assert_true(line.text_es.contains("balsa") or line.text_es.contains("que flote"), line.text_es)
				assert_true(line.text_en.contains("raft") or line.text_en.contains("that floats"), line.text_en)
	assert_gte(ways.size(), 3)

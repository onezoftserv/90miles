extends GutTest
## pies-secos (content-data "Who talks about a POI's sign", npcs-dialogue "Talk about a sign that was
## read"): the rules with no shell. The piling names Tomás and then Ramón, each with three lines in
## their own talk, the middle one the player's, short enough for a call window; and what the content
## check reports of a POI that names someone with nothing to say. The exchange itself is
## test_pies_secos_solo.gd's, the network test_pies_secos_net.gd's.

const PILING: StringName = &"el_pilote"
const TOMAS: StringName = &"tomas"
const RAMON: StringName = &"ramon"


func _poi() -> PoiData:
	return GameState.content.get_entry(&"pois", PILING) as PoiData


func _npc(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


func test_the_piling_names_tomas_then_ramon_and_no_other_poi_names_anyone() -> void:
	assert_eq(_poi().sign_talk_npcs, [TOMAS, RAMON] as Array[StringName])
	for id: StringName in GameState.content.list_ids(&"pois"):
		if id != PILING:
			assert_eq((GameState.content.get_entry(&"pois", id) as PoiData).sign_talk_npcs.size(), 0, "%s names nobody" % id)


func test_each_has_three_lines_with_the_players_in_the_middle() -> void:
	for id: StringName in [TOMAS, RAMON] as Array[StringName]:
		var lines := SignTalkKeeper.lines_of(_npc(id), PILING, GameState.content)
		assert_eq(lines.size(), 3, "%s: three lines" % id)
		if lines.size() != 3:
			continue
		assert_eq([lines[0].speaker_id, lines[1].speaker_id, lines[2].speaker_id], [id, SignTalkKeeper.PLAYER_SPEAKER, id])
		for line: DialogueLineData in lines:
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.strip_edges().is_empty(), "%s in both languages" % line.id)
				assert_lte(CallWindows.rows(text).size(), CallWindows.MAX_ROWS, "%s fits a call window" % line.id)
	assert_string_starts_with(SignTalkKeeper.lines_of(_npc(TOMAS), PILING, GameState.content)[0].text_es, "En el noventa y cinco", "his stories start with a year")
	assert_eq(SignTalkKeeper.lines_of(_npc(&"papo"), PILING, GameState.content).size(), 0, "Papo has nothing to say of it")


func test_the_check_passes_the_piling_and_reports_what_is_missing() -> void:
	var catalog: ContentCatalog = GameState.content
	assert_eq(ContentValidator.check_sign_talk(catalog, "el_pilote", _poi()).size(), 0, "the piling is fine")
	assert_eq(ContentValidator.check_sign_talk(catalog, "vacio", PoiData.new()).size(), 0, "a POI that names nobody is fine")
	var bad := _poi().duplicate(true) as PoiData
	bad.sign_talk_npcs = [&"papo"] as Array[StringName]
	var errors := ContentValidator.check_sign_talk(catalog, "tablon", bad)
	assert_eq(errors.size(), 1, "no lines")
	assert_string_contains(errors[0], "papo talks about its sign but has no lines in call_sign_el_pilote")
	bad.sign_talk_npcs = [TOMAS] as Array[StringName]
	bad.sign_read_effects = [] as Array[EffectData]
	errors = ContentValidator.check_sign_talk(catalog, "tablon", bad)
	assert_eq(errors.size(), 1, "no read effects")
	assert_string_contains(errors[0], "no sign read effects")


func test_the_check_reports_a_line_without_english_or_with_another_speaker() -> void:
	var key: String = "dialogue/tomas_talk"
	var kept: Variant = GameState.content._cache.get(key)
	var copy := (GameState.content.get_entry(&"dialogue", &"tomas_talk") as DialogueData).duplicate_deep(Resource.DEEP_DUPLICATE_ALL) as DialogueData
	for state: DialogueStateData in copy.states:
		if state.state == &"call_sign_el_pilote":
			state.lines[0].text_en = ""
			state.lines[1].speaker_id = &"papo"
	GameState.content._cache[key] = copy
	var errors := ContentValidator.check_sign_talk(GameState.content, "el_pilote", _poi())
	if kept == null:
		GameState.content._cache.erase(key)
	else:
		GameState.content._cache[key] = kept
	assert_eq(errors.size(), 2, "one each: %s" % [errors])
	assert_eq(ContentValidator.check_sign_talk(GameState.content, "el_pilote", _poi()).size(), 0, "the shipped file is untouched")

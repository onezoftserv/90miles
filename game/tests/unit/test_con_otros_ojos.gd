extends GutTest
## con-otros-ojos (ui-shell "The same news in other words"): the other ways a player has to say what they say
## on every run are of things that are really said, two at least for each, in both languages, short enough for
## a bubble, with the way to the place wherever the first way gives it, and none twice.

const PATH: String = "res://resources/dialogue/voz_propia.tres"
const MOST_CHARS: int = 120
## The longest word {rumbo} becomes.
const LONGEST_WAY: String = "noroeste"
const WEATHERS: Array[StringName] = [&"start_line", &"ashore_line", &"launch_line", &"guard_away_line", &"guard_ashore_line", &"sail_line"]

var data: DialogueData = load(PATH) as DialogueData


# Every thing a player says on their own that has a first way, by its name -> that way in Spanish.
func _first_ways() -> Dictionary[StringName, String]:
	var out: Dictionary[StringName, String] = {}
	var content := GameState.content
	for type: StringName in [&"chains", &"islands"]:
		for id: StringName in content.list_ids(type):
			var entry: ContentData = content.get_entry(type, id)
			if entry is ChainData:
				out[StringName("llegada_%s" % id)] = (entry as ChainData).landing_line_es
			for variant: ChainVariantData in entry.get(&"variants"):
				out[StringName("llegada_%s_%s" % [id, variant.id])] = variant.landing_line_es
				for step: int in range(1, variant.flood_lines_es.size() + 1):
					out[StringName("marea_%s_%d" % [variant.id, step])] = variant.flood_text(step, "es")
				if not variant.flood_off_es.is_empty():
					out[StringName("marea_%s_a_bordo" % variant.id)] = variant.flood_off_es
	for row: IslandShapeRow in (load("res://resources/island_shapes.tres") as Resource).get(&"rows"):
		out[StringName("llegada_%s" % row.id)] = row.landing_line_es
	var norte := NorteTuning.standard()
	for level: int in range(1, norte.levels() + 1):
		out[StringName("norte_%d" % level)] = norte.line(level, "es")
	out[StringName("norte_%d_noche" % norte.cloud_from_level)] = norte.night_line("es")
	var tide := load("res://resources/tide_tuning.tres") as TideTuning
	for step: int in range(1, tide.flood_lines_es.size() + 1):
		out[StringName("marea_%d" % step)] = tide.flood_line(step, "es")
	out[&"marea_a_bordo"] = tide.flood_off_es
	for id: StringName in content.list_ids(&"weather"):
		for field: StringName in WEATHERS:
			var line: PackedStringArray = content.get_entry(&"weather", id).get(field)
			out[StringName("clima_%s_%s" % [id, field])] = line[0] if not line.is_empty() else ""
	var storm := load("res://resources/hurricane_tuning.tres") as HurricaneTuning
	for moment: StringName in [HurricaneWatch.WARNED, HurricaneWatch.TIED, HurricaneWatch.NO_RAFT, HurricaneWatch.STARTED, HurricaneWatch.COVERED, HurricaneWatch.PASSED]:
		out[StringName("ciclon_%s" % moment)] = storm.line(moment, "es")
	out[&"rayo"] = (load("res://resources/lightning_tuning.tres") as LightningTuning).near_line("es")
	out[&"rayo_al_agua"] = (load("res://resources/lightning_tuning.tres") as LightningTuning).water_line("es")
	for key: StringName in [&"marea_roja_smell", &"marea_viva_coming", &"marea_viva_again", &"smoke_sign", &"inland_rag", &"cave_shut", &"cave_open", &"hollow_shut", &"hollow_open"]:
		out[key] = HudText.load_default().line(key, "es")
	# con-mas-cuento: the crabs' raid and the gull that rides a head.
	var threat := load("res://resources/threat_tuning.tres") as ThreatTuning
	out[&"cangrejos"] = threat.raid_line("es")
	# la-ultima-lectura: the same raid in the rain and in the hurricane.
	out[&"cangrejos_lluvia"] = Habla.of_pair(threat.raid_rain_line, "es")
	out[&"cangrejos_ciclon"] = Habla.of_pair(threat.raid_storm_line, "es")
	var gull := content.get_entry(&"creatures", &"galleguito") as CreatureData
	for line: DialogueLineData in [gull.perch_rider_line, gull.perch_seen_line, gull.perch_theft_line, gull.perch_dropping_line]:
		out[line.id] = line.text_es
	return out


func test_every_thing_said_on_each_run_has_two_other_ways() -> void:
	var first: Dictionary[StringName, String] = _first_ways()
	var others: Dictionary[StringName, int] = {}
	for state: DialogueStateData in data.states:
		assert_false(others.has(state.state), "%s once" % state.state)
		others[state.state] = state.lines.size()
		assert_false(String(first.get(state.state, "")).is_empty(), "%s is something a player says" % state.state)
	for key: StringName in first:
		if not first[key].is_empty():
			assert_gte(int(others.get(key, 0)), 2, "%s: other ways" % key)


func test_each_way_fits_and_points_where_the_first_does() -> void:
	var first: Dictionary[StringName, String] = _first_ways()
	var seen: Dictionary[String, bool] = {}
	for state: DialogueStateData in data.states:
		for line: DialogueLineData in state.lines:
			assert_eq(line.speaker_id, &"player")
			for text: String in [line.text_es, line.text_en]:
				assert_false(text.is_empty(), "%s in both languages" % line.id)
				assert_false(seen.has(text), "%s twice" % text)
				seen[text] = true
				var shown: String = text.replace(VariantWatch.HEADING, LONGEST_WAY)
				assert_lte(shown.length(), MOST_CHARS, "%s: %d characters" % [line.id, shown.length()])
				assert_eq(text.contains(VariantWatch.HEADING), first[state.state].contains(VariantWatch.HEADING), "%s: the way to the place, as the first way" % line.id)


func test_the_words_are_spoken_ones() -> void:
	for state: DialogueStateData in data.states:
		for line: DialogueLineData in state.lines:
			for textbook: String in PeopleRig.TEXTBOOK:
				assert_false((" %s " % line.text_es).to_lower().contains(textbook), "%s says%s" % [line.id, textbook])


func test_the_squall_has_nine_ways_in_both_languages() -> void:
	var tuning := load("res://resources/squall_pressure.tres") as SquallPressureTuning
	assert_gte(tuning.line_count(), 9)
	assert_eq(tuning.lines_en.size(), tuning.lines_es.size())

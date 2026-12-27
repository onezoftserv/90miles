extends GutTest
## habla-por-uno with exactly 1 player, offline: what the player's own body says, and what it writes of what it
## did, is said by one. "Mientras más esperemos, peor" speaks for a party that a lone player does not have. Each
## line here has one wording for one and for four, so none of them says "nosotros".
## Aboard, "¡Nos vamos pa'l este!" is the player and the raft, and stays (`crossing_text.tres`, the encounters).

const AL_BATE: String = "res://resources/al_bate_tuning.tres"
const NORTE: String = "res://resources/norte_tuning.tres"
## en-primera-persona: the player's own lines that live in dialogue files.
const OWN_DIALOGUE: Array[String] = ["voz_propia", "meter_voices", "duelo_lines"]
const DIALOGUE: String = "res://resources/dialogue/"
const SQUALL: String = "res://resources/squall_pressure.tres"
## How each language speaks for several: the words, and Spanish verbs that end in -mos.
const WE_ES: String = "(?i)(?<!\\p{L})(nosotros|nosotras|nos|nuestr[oa]s?|vámonos|somos|\\p{L}*[aeiáéí]mos)(?!\\p{L})"
const WE_EN: String = "(?i)\\b(we|us|our|ours|we're|we've|we'll|let's)\\b"
## Words that end like such a verb and are none.
const NO_VERB: Array[String] = ["remos", "primos", "últimos", "mínimos", "próximos", "tramos", "ramos"]
## Lines that do speak of two, with why.
const OF_TWO: Dictionary[String, String] = {
	"One moray fewer in the rocks. I counted its teeth, and then I counted my fingers. We're both all there.": "the moray and the player",
	"I left something on the shore, for the road. Tomorrow I row for both of us, so they owe me one.": "the dead friend and the player",
	"Leave it be: that bird sleeps ashore and won't waste a flap. We're close.": "said aboard, of the raft",
	"Ese pájaro es de costa y ya sacó la cuenta: 'tamos cerca.": "said aboard, of the raft",
	"That's a shore bird, and it did the math: we're close.": "said aboard, of the raft",
	"Vamos a ver el lao bueno. 'Tá demorao, como la guagua, pero viene.": "a turn of phrase, to oneself",
	"Let's look on the bright side. It's running late, like the guagua, but it's coming.": "a turn of phrase, to oneself",
	"I can't go yet, I've still got lines to stand in. Let's get this fixed!": "a turn of phrase, to oneself",
	"Los guardias se mojan y yo también: lo primero que hacemos juntos. Mejor que ni se enteren.": "the guards and the player",
	"The guards are getting wet and so am I: the first thing we've ever done together. Better if they never find out.": "the guards and the player",
	"I'm so thirsty everything that floats looks like a jug. Are we there yet?": "a turn of phrase, to oneself",
	"Sin techo y goteando. Cierro la herida, y después hablamos del chapuzón.": "a turn of phrase, to oneself",
	"No roof, and I'm dripping. I close the cut, and then we can talk about a dip.": "a turn of phrase, to oneself",
}

## The libreta's lines that speak of the writer and somebody who is there, or of more people than any party: by id.
const WITH_SOMEBODY: Dictionary[StringName, String] = {
	&"dayana_libreta_known_3": "Dayana and the writer",
	&"el_chino_libreta_known_1": "El Chino and the writer",
	&"marisol_libreta_known_2": "Marisol, hers and the writer",
	&"otros_balseros_libreta_1": "the other crew and the writer",
	&"otros_balseros_libreta_known_2": "the other crew and the writer",
	&"yunior_libreta_known_2": "Yunior and the writer",
	&"libreta_promise_7": "the friend who stayed and the writer, in the friend's own words",
	&"libreta_stop_2_5": "a turn of phrase, to oneself",
	&"libreta_stop_3_7": "the writer and the writer, who talk to each other",
	&"libreta_stop_5_6": "the trees and the writer",
	&"libreta_stop_6_7": "the sea and the writer",
	&"libreta_isle_coast_cay_3": "everybody that delegate ever answered",
	&"libreta_isle_mangrove_maze_2": "the guard and the writer",
	&"libreta_other_3": "the knots and the writer",
	&"libreta_worn_3": "the raft and the writer",
	&"libreta_worn_7": "the whole school",
	&"libreta_wrecked_2": "the raft and the writer",
	&"libreta_captured_1": "the guard with the form and the writer",
	&"libreta_landing_3": "the sea and the writer",
}

var es: RegEx = RegEx.create_from_string(WE_ES)
var en: RegEx = RegEx.create_from_string(WE_EN)


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _for_several(text: String) -> bool:
	if OF_TWO.has(text):
		return false
	if en.search(text) != null:
		return true
	for found: RegExMatch in es.search_all(text):
		if not NO_VERB.has(found.get_string().to_lower()):
			return true
	return false


# Every line of the player's own that is read or said ashore, with where it lives.
func _own_lines() -> Dictionary[String, String]:
	var lines: Dictionary[String, String] = {}
	for key: StringName in FeatLines.standard().lines:
		for text: String in FeatLines.standard().lines[key]:
			lines[text] = "feat_lines, %s" % key
	var bate := load(AL_BATE) as AlBateTuning
	for text: String in bate.homer_es + bate.homer_en + bate.hit_es + bate.hit_en + bate.foul_es + bate.foul_en:
		lines[text] = "al_bate_tuning"
	var norte := load(NORTE) as NorteTuning
	for text: String in norte.lines_es + norte.lines_en:
		lines[text] = "norte_tuning"
	for id: StringName in GameState.content.list_ids(&"weather"):
		var weather := GameState.content.get_entry(&"weather", id) as WeatherData
		for text: String in weather.start_line + weather.ashore_line + weather.guard_away_line + weather.launch_line:
			lines[text] = "weather, %s" % id
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var creature := GameState.content.get_entry(&"creatures", id) as CreatureData
		for text: String in [creature.sight_line_es, creature.sight_line_en, creature.night_sight_line_es, creature.night_sight_line_en, creature.bleeding_sight_line_es, creature.bleeding_sight_line_en, creature.worn_sight_line_es, creature.worn_sight_line_en, creature.rain_sight_line_es, creature.rain_sight_line_en]:
			lines[text] = "creatures, %s" % id
	for id: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		lines[chain.landing_line_es] = "chains, %s" % id
		lines[chain.landing_line_en] = "chains, %s" % id
		for variant: ChainVariantData in chain.variants:
			lines[variant.landing_line_es] = "chains, %s, %s" % [id, variant.id]
			lines[variant.landing_line_en] = "chains, %s, %s" % [id, variant.id]
	for id: StringName in GameState.content.list_ids(&"set_pieces"):
		var piece := GameState.content.get_entry(&"set_pieces", id) as SetPieceData
		for choice: ChoiceData in piece.choices:
			lines[choice.outcome_es] = "set_pieces, %s" % id
			lines[choice.outcome_en] = "set_pieces, %s" % id
	for id: String in OWN_DIALOGUE:
		for state: DialogueStateData in (load("res://resources/dialogue/%s.tres" % id) as DialogueData).states:
			for line: DialogueLineData in state.lines:
				if line.speaker_id == &"player":
					for text: String in [line.text_es, line.text_en, line.text_es_soft, line.text_en_soft]:
						lines[text] = "%s, %s" % [id, line.id]
	var bottle := BottleTuning.standard()
	for text: String in bottle.libreta_found + bottle.libreta_wreck + bottle.libreta_wreck_friend:
		lines[text] = "bottle_tuning"
	var hurricane := HurricaneTuning.standard()
	for text: String in [hurricane.warned_es, hurricane.warned_en, hurricane.warned_no_raft_es, hurricane.warned_no_raft_en, hurricane.started_es, hurricane.started_en, hurricane.passed_es, hurricane.passed_en]:
		lines[text] = "hurricane_tuning"
	var lightning := LightningTuning.standard()
	for text: String in [lightning.near_line_es, lightning.near_line_en]:
		lines[text] = "lightning_tuning"
	var tide := TideTuning.standard()
	for text: String in tide.flood_lines_es + tide.flood_lines_en:
		lines[text] = "tide_tuning"
	var squall := load(SQUALL) as SquallPressureTuning
	for text: String in squall.lines_es + squall.lines_en + squall.sunshower_es + squall.sunshower_en:
		lines[text] = "squall_pressure"
	return lines


func test_solo_nobody_speaks_for_a_party_that_is_not_there() -> void:
	assert_eq(multiplayer.get_peers().size(), 0, "exactly one player")
	var lines: Dictionary[String, String] = _own_lines()
	assert_gt(lines.size(), 700, "the lines were read")
	for text: String in OF_TWO:
		assert_true(lines.has(text), "still said: %s" % text)
	for text: String in lines:
		assert_false(_for_several(text), "%s: %s" % [lines[text], text])


## What is written in the libreta is the writer's own too, and may say "we" of the two who were there.
func test_solo_the_libreta_never_writes_of_a_party_that_is_not_there() -> void:
	assert_eq(multiplayer.get_peers().size(), 0, "exactly one player")
	var read: Dictionary[StringName, bool] = {}
	for file: String in ResourceLoader.list_directory(DIALOGUE):
		if not file.trim_suffix(".tres").ends_with("_libreta") and file != "libreta_lines.tres":
			continue
		for state: DialogueStateData in (load(DIALOGUE + file) as DialogueData).states:
			for line: DialogueLineData in state.lines:
				if line.speaker_id != &"player":
					continue
				read[line.id] = true
				for text: String in [line.text_es, line.text_en, line.text_es_soft, line.text_en_soft]:
					assert_false(not WITH_SOMEBODY.has(line.id) and _for_several(text), "%s, %s: %s" % [file, line.id, text])
	assert_gt(read.size(), 200, "the libreta's lines were read")
	for id: StringName in WITH_SOMEBODY:
		assert_true(read.has(id), "still written: %s" % id)


func test_the_rule_knows_a_party_when_it_hears_one() -> void:
	assert_true(_for_several("Mientras más esperemos, peor."))
	assert_true(_for_several("Se fue nadando y nos dejó la atarraya."))
	assert_true(_for_several("Aquí no somos más que dos."))
	assert_true(_for_several("The longer we wait, the worse."))
	assert_false(_for_several("Remos y primos, los últimos."), "words that only end like it")
	assert_false(_for_several("Mientras más se espera, peor."))

extends GutTest
## habla-por-uno with exactly 1 player, offline: what the player's own body says, and what it writes of what it
## did, is said by one. "Mientras más esperemos, peor" speaks for a party that a lone player does not have. Each
## line here has one wording for one and for four, so none of them says "nosotros".
## Aboard, "¡Nos vamos pa'l este!" is the player and the raft, and stays (`crossing_text.tres`, the encounters).

const AL_BATE: String = "res://resources/al_bate_tuning.tres"
const NORTE: String = "res://resources/norte_tuning.tres"
const SQUALL: String = "res://resources/squall_pressure.tres"
## How each language speaks for several: the words, and Spanish verbs that end in -mos.
const WE_ES: String = "(?i)(?<!\\p{L})(nosotros|nosotras|nos|nuestr[oa]s?|vámonos|\\p{L}*[aeiáéí]mos)(?!\\p{L})"
const WE_EN: String = "(?i)\\b(we|us|our|ours|we're|we've|we'll|let's)\\b"
## Words that end like such a verb and are none.
const NO_VERB: Array[String] = ["remos", "primos", "últimos", "mínimos", "próximos", "tramos", "ramos"]
## Lines that do speak of two, with why.
const OF_TWO: Dictionary[String, String] = {
	"One moray fewer in the rocks. I counted its teeth, and then I counted my fingers. We're both all there.": "the moray and the player",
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
	var squall := load(SQUALL) as SquallPressureTuning
	for text: String in squall.lines_es + squall.lines_en:
		lines[text] = "squall_pressure"
	for id: StringName in GameState.content.list_ids(&"weather"):
		var weather := GameState.content.get_entry(&"weather", id) as WeatherData
		for text: String in weather.start_line + weather.ashore_line + weather.guard_away_line + weather.launch_line:
			lines[text] = "weather, %s" % id
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var creature := GameState.content.get_entry(&"creatures", id) as CreatureData
		for text: String in [creature.sight_line_es, creature.sight_line_en, creature.night_sight_line_es, creature.night_sight_line_en, creature.bleeding_sight_line_es, creature.bleeding_sight_line_en]:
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
	return lines


func test_solo_nobody_speaks_for_a_party_that_is_not_there() -> void:
	assert_eq(multiplayer.get_peers().size(), 0, "exactly one player")
	var lines: Dictionary[String, String] = _own_lines()
	assert_gt(lines.size(), 200, "the lines were read")
	for text: String in lines:
		assert_false(_for_several(text), "%s: %s" % [lines[text], text])


func test_the_rule_knows_a_party_when_it_hears_one() -> void:
	assert_true(_for_several("Mientras más esperemos, peor."))
	assert_true(_for_several("Se fue nadando y nos dejó la atarraya."))
	assert_true(_for_several("The longer we wait, the worse."))
	assert_false(_for_several("Remos y primos, los últimos."), "words that only end like it")
	assert_false(_for_several("Mientras más se espera, peor."))

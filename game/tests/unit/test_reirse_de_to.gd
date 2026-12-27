extends GutTest
## reirse-de-to (specs/npcs-dialogue "Reírse de to'"): "make sure the dialogs are not too depressing,
## lets try to keep it a bit fun. like the cubans that laugh of their problems" (owner, 2026-12-22).
## A machine cannot tell whether a line is funny, but it can stop one from arriving unread: every line a
## lone player can hear that speaks of a death or of weeping, and every line of mourning, is listed here
## with its laugh or its way on. When this test names a line you wrote, read it out loud: if it only
## hurts, give it a last word; then list it.

const DIALOGUE: String = "res://resources/dialogue"
const MOURNING_LINES: String = "duelo_lines"
const LIBRETA_LINES: String = "libreta_lines"
## en-la-cosa: the word that a companion died.
const GONE_LINES: String = "se_nos_fue"
## The words of a death, of weeping and of nobody answering. "Ni muerto" is only a stubborn no. A letter
## with an accent ends no word for `\b` ("cruzó"), so the ends are told by hand.
const HEAVY: String = "(?i)(?<!\\p{L})((?<!ni )muert|muri|morir|llor|lápida|tumba(?!\\p{L})|enterr|entierro|ahogad|ahogó|cruz(?!\\p{L})|callad|silenci|nadie (dice|dijo|habl)|no dije(?!\\p{L})|luto(?!\\p{L}))"
## What the player reads about their own fall is a joke by its kind (death-one-liners), tips included.
const BY_KIND: Array[DialogueData.Kind] = [DialogueData.Kind.DEATH_LINES, DialogueData.Kind.DEATH_TIPS]
## Each heavy line, with what it laughs at or how it goes on.
const LAUGHS: Dictionary[StringName, String] = {
	&"alfredo_noticias_avioneta": "he is not crying, it is the sodium",
	&"papo_mar_lancha_3": "he nearly cries for envy of an engine",
	&"papo_noticias_yates": "a minute of silence, and it is for six engines",
	&"papo_noticias_chapuzon": "the patrol boat had better not come crying about its mirror",
	&"alfredo_greet_1": "he came back for his mother's funeral and got stuck: the next line laughs at it",
	&"alfredo_greet_dark_2": "he buried her good and straight, or she would scold him",
	&"alfredo_greet_dark_otra_vez_2": "Caridad is capable of asking whether the letter arrived",
	&"alfredo_greet_dark_otra_vez_b_2": "she never took an excuse, and being dead is no exception",
	&"alfredo_greet_dark_otra_vez_b_1": "he dug it with a string: nobody hands that teacher crooked work",
	&"alfredo_greet_dark_3": "it goes on: somebody still has to read him his letter",
	&"caridad_la_carta_done_alfredo_2": "a full house, and croquetas",
	&"caridad_la_carta_told_1": "four clean copies, and he did not find one mistake",
	&"caridad_leccion_ask_2": "the one who sank is the Big Dipper",
	&"caridad_ending_letter_told": "twenty years late is on time for the Cuban mail",
	&"caridad_ending_letter_found": "she is already correcting his reply",
	&"caridad_ending_letter_found_b": "the post office is still looking for it in the system",
	&"dayana_ending_phone": "don't cry, señora, the gentleman is running out of credit",
	&"el_ahogado_ending_buried_1": "Oda laughs too: he said he would put it in her hand",
	&"el_ahogado_ending_buried_1_b": "Oda irons the letter: he always turned up wrinkled",
	&"el_ahogado_ending_searched_1": "Oda laughs too, and makes coffee anyway",
	&"ending_el_nino_call": "he made it: the weeping is for joy",
	&"libreta_promise_5": "she did not cry, she corrected two knots",
	&"libreta_mourning_4": "their song, wrong notes included",
	&"libreta_mourning_5": "they would have laughed just to annoy",
	&"libreta_mourning_6": "the bag does not snore or complain: what a bore",
	&"los_del_motor_ending_robbed_1": "the two who never stop arguing went quiet, and that scared the family",
	&"los_del_motor_libreta_known_3": "three men vote on whose fault it is, and only the washing machine knows",
	&"meter_morale_25_3": "the old lady's scolding",
	&"meter_morale_25_8": "crying costs water, and water is dear: a fire is cheaper",
	&"morale_25_at_sea_3": "nobody can tell, it is one more drop of salt water: singing is better",
	&"morale_25_lloviendo_1": "the sky does the crying for free, so theirs can be saved",
	&"arrival_esperanza_ii_2": "nobody mentions the first one",
	&"arrival_wreck_repair_1": "what died was the boat, and it rose again",
	&"se_nos_fue_1": "they still tell you off for not eating, from up there",
	&"se_nos_fue_2": "tell their stories wrong, and they will come down to correct you",
	&"se_nos_fue_arriba_1": "make room up there: they bring stories",
	&"se_nos_fue_arriba_2": "the domino table up there, and no hurry to fill it",
	&"se_nos_fue_arriba_3": "once you are gone they only speak well of you",
	&"se_nos_fue_3": "the name goes along on the raft: it takes no seat and pays no fare",
	&"turista_el_coco_done_2": "he cried without understanding a word",
	&"turista_el_coco_after_3": "what died was the signal: his sister asks who is crying on his phone",
	&"turista_el_coco_met_after_1": "what died was the phone's battery",
	&"yunior_greet_2": "Santa Cruz del Norte is a town",
	&"duelo_epitaph_1": "the meetings weighed enough",
	&"duelo_epitaph_2": "complained the whole way",
	&"duelo_epitaph_3": "left without asking permission, which counts double",
	&"duelo_epitaph_4": "shared the water, not the rum",
	&"duelo_epitaph_5": "loved gossip",
	&"duelo_epitaph_6": "left enough stories for a good while",
	&"duelo_rite_cross_1": "a hotel view, and no wristband",
	&"duelo_luto_rite_1": "they ended up telling the stories",
	&"duelo_luto_rite_2": "the reception up there is no better",
	&"duelo_luto_rite_3": "rowing for two: they owe me one",
	&"duelo_luto_rite_4": "how they cheated at dominoes",
	&"duelo_memorial_rite_1": "what a knot",
	&"duelo_memorial_rite_2": "pulled the vest off over their head because of the heat",
	&"duelo_memorial_rite_3": "empty hands and tremendous optimism",
	&"duelo_cruz_visit_1": "pauses left for the one who always interrupted",
	&"duelo_cruz_visit_2": "would say the other way was shorter",
	&"duelo_cruz_visit_3": "left in charge of the cay, and no credit",
	&"duelo_cruz_before_1": "a sea view for one, where Havana would have moved four families in",
	&"duelo_cruz_before_2": "was also told it was right over there",
	&"duelo_cruz_before_3": "a hard head and an open hand",
	&"libreta_landed_often_3": "she does not cry any more: she has the shopping list ready",
	&"libreta_mourning_1": "even the fights over who got up first are missed",
	&"libreta_mourning_2": "their water, drunk in their name: wasting it is a sin",
	&"libreta_mourning_3": "shouted on landing: they never could arrive quietly",
	&"lema_morale_25_3": "crying is frowned upon, and there is a form",
	&"tomas_guardia_en_tierra_2": "nobody died: he played the part in a drill, and he snored",
}

var heavy: RegEx = RegEx.create_from_string(HEAVY)


# A variant only a party of two or more hears.
func _needs_a_party(conditions: Array[ConditionData]) -> bool:
	for condition: ConditionData in conditions:
		if condition.kind == ConditionData.Kind.PLAYERS_AT_LEAST and condition.amount >= 2.0 and not condition.negate:
			return true
	return false


func _is_heavy(line: DialogueLineData) -> bool:
	return heavy.search(line.text_es) != null or heavy.search(line.text_es_soft) != null


func test_the_words_of_a_death_are_known() -> void:
	for words: String in ["Se murió en el dos mil tres.", "Lloré lo que había que llorar.", "Me senté al lao de su cruz.", "Nadie dice na'.", "Un muerto."]:
		assert_not_null(heavy.search(words), words)
	for words: String in ["¿En balsa? Ni muerto.", "Cruzó en una balsa.", "La cruzada es larga.", "No me digas na'."]:
		assert_null(heavy.search(words), words)


## With exactly 1 player, offline: every line of every talk, rite and ending that player can hear.
func test_a_lone_player_hears_no_heavy_line_that_nobody_looked_at() -> void:
	var heard: int = 0
	var unread := PackedStringArray()
	var found: Dictionary[StringName, bool] = {}
	for file: String in DirAccess.get_files_at(DIALOGUE):
		var talk := load(DIALOGUE.path_join(file)) as DialogueData if file.ends_with(".tres") else null
		if talk == null or BY_KIND.has(talk.kind):
			continue
		for state: DialogueStateData in talk.states:
			var mourns: bool = [MOURNING_LINES, GONE_LINES].has(file.get_basename()) \
					or (file.get_basename() == LIBRETA_LINES and state.state == Libreta.MOURNING)
			for line: DialogueLineData in state.lines:
				if _needs_a_party(state.conditions) or _needs_a_party(line.conditions):
					continue
				heard += 1
				if not mourns and not _is_heavy(line):
					continue
				found[line.id] = true
				if not LAUGHS.has(line.id):
					unread.append("%s: %s" % [line.id, line.text_es])
	assert_gt(heard, 1000, "the talks were read")
	assert_eq(unread.size(), 0, "read these out loud, then list each with its laugh: " + " | ".join(unread))
	for id: StringName in LAUGHS:
		assert_true(found.has(id), "%s is listed and no longer speaks of a death: take it off the list" % id)
		assert_false(LAUGHS[id].is_empty(), "%s says what it laughs at" % id)


## With exactly 1 player, offline: Marisol tells about the raft that flipped, and nobody says her husband
## drowned: he must be looking for parking.
func test_solo_marisol_laughs_first() -> void:
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", &"marisol") as NpcData, GameState.content)
	var said := PackedStringArray()
	for id: StringName in talk.state_lines(NpcTalk.GREET, 1):
		said.append(talk.line(id).text_es)
	assert_string_contains(" ".join(said), "desde entonces no lo he visto")
	assert_string_contains(" ".join(said), "buscando parqueo")

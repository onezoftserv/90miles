extends GutTest
## el-trato (npcs-dialogue "El trato del capitán" and "The captain's favour is once", endings-progression
## "Rodríguez's favour in the ending"): the data. Two plea entries in `la_captura`: the favour, which a
## standing carrier of Caridad's letter triggers once a run and which closes the scene as a release, and
## the line that says it is spent; both wait for a Maestro or Médico plea that would pass (the same check
## as the release, negated). Their lines in both numbers and languages, the act formal. The five ending
## scenes carry one line each, gated on `captura_trato`, after the other epilogue lines and before the
## credits, and a card shows it only after the favour.

const LETTER: StringName = &"carta_de_caridad"
const FLAG: StringName = &"captura_trato"
const CONTRACTIONS: Array[String] = ["pa'", "'tá", "'toy", "na'", "to'", "sacao", "pasao", "pagao"]
const STAR_ES: String = "Esa noche, en su puente, Rodríguez abre el libro viejo de la maestra y dibuja una estrellita en el margen, como las que ella les ponía a los que aprendían."
const STAR_EN: String = "That night on his bridge, Rodríguez opens his teacher's old book and draws a little star in the margin, like the ones she gave the students who learned."
const BOAT_ES: String = "Esta vez no hay letra que valga: en este barco nadie estudió con la maestra Caridad."
const PILOTE_ES: String = "Pisamos arena. Ahora faltan los papeles, que nadan más despacio que nosotros."
## letra-fresca: whoever lands alone is told so.
const PILOTE_SOLO_ES: String = "Pisas arena. Ahora faltan los papeles, que nadan más despacio que tú."
const NEXT_TIME_ES: String = "La próxima vez."
const LANDINGS: Array[int] = [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO, DataEnums.Ending.EL_NINO]
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")


func _scene() -> DialogueData:
	return GameState.content.get_entry(&"dialogue", &"beat_la_captura") as DialogueData


# The plea entry whose conditions read `captura_trato` negated (`spent` false) or set (`spent` true).
func _entry(spent: bool) -> DialogueStateData:
	for entry: DialogueStateData in _scene().states:
		for condition: ConditionData in entry.conditions:
			if condition.kind == ConditionData.Kind.FLAG_SET and condition.ref_id == FLAG and condition.negate != spent:
				return entry
	return null


func _release() -> DialogueStateData:
	for entry: DialogueStateData in _scene().states:
		if entry.state == &"outcome" and CaptureScene.goes_on(entry):
			return entry
	return null


func _any_player(entry: DialogueStateData, negate: bool) -> ConditionData:
	for condition: ConditionData in entry.conditions:
		if condition.scope == ConditionData.Scope.ANY_PLAYER and condition.negate == negate:
			return condition
	return null


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var texts: Array[String] = []
	for page: Dictionary in pages:
		texts.append(String(page["text"]))
	return texts


func _pages(ending: int, flags: Dictionary[StringName, bool], locale: String = "es") -> Array[String]:
	return _texts(EndingScene.pages(ending, GameState.content, locale, {}, DataEnums.Vessel.RAFT, 0, flags))


func _flags(on: bool) -> Dictionary[StringName, bool]:
	var flags: Dictionary[StringName, bool] = {}
	if on:
		flags[FLAG] = true
	return flags


# --- the favour ------------------------------------------------------------------------------------

func test_the_favour_is_a_plea_that_closes_the_scene_as_a_release_once_a_run() -> void:
	var favour := _entry(false)
	assert_not_null(favour, "an entry for the unspent favour")
	if favour == null:
		return
	assert_eq(favour.state, &"plea")
	assert_eq(favour.priority, 3, "above the Médico's 2 and the Maestro's 1")
	assert_eq(favour.next_state, &"", "it closes the scene itself, its own outcome")
	# The carrier speaks: the first ANY_PLAYER condition picks the plea's speaker.
	var first := favour.conditions[0]
	assert_eq(first.kind, ConditionData.Kind.HAS_ITEM)
	assert_eq(first.ref_id, LETTER)
	assert_eq(first.scope, ConditionData.Scope.ANY_PLAYER)
	assert_false(first.negate)
	# Its effects: the party was caught, the favour is spent, and the party goes on.
	var kinds: Array[int] = []
	var flags: Array[StringName] = []
	for effect: EffectData in favour.on_enter_effects:
		kinds.append(effect.kind)
		if effect.kind == EffectData.Kind.SET_FLAG:
			flags.append(effect.ref_id)
	assert_eq(kinds, [EffectData.Kind.SET_FLAG, EffectData.Kind.SET_FLAG, EffectData.Kind.TRAVEL_NEXT_ISLAND] as Array[int])
	assert_eq(flags, [&"captura_previa", FLAG] as Array[StringName])
	assert_true(CaptureScene.goes_on(favour))
	assert_false(kinds.has(EffectData.Kind.TAKE_ITEMS_WITH_CAPABILITY), "nothing is taken")


func test_the_favour_and_the_spent_line_wait_for_a_plea_that_passes() -> void:
	var release := _release()
	assert_not_null(release)
	if release == null:
		return
	var check := _any_player(release, false)
	assert_not_null(check, "the release's check")
	for entry: DialogueStateData in [_entry(false), _entry(true)]:
		assert_not_null(entry)
		if entry == null:
			continue
		var waits := _any_player(entry, true)
		assert_not_null(waits, "a negated copy of the release's check")
		if waits == null or check == null:
			continue
		assert_eq(waits.kind, check.kind, "the same check")
		assert_eq(waits.children, check.children, "with the same parts, so a change to one fails here")
	# Marisol's softening opens the scene before any plea.
	var marisol: DialogueStateData = null
	for entry: DialogueStateData in _scene().states:
		if entry.state == &"open" and entry.priority == 10:
			marisol = entry
	assert_not_null(marisol)
	if marisol != null:
		assert_eq(marisol.next_state, &"", "her release closes the scene")


func test_the_spent_line_goes_on_to_the_outcome_with_no_effect() -> void:
	var spent := _entry(true)
	assert_not_null(spent)
	if spent == null:
		return
	assert_eq(spent.state, &"plea")
	assert_eq(spent.priority, 3)
	assert_eq(spent.next_state, &"outcome", "the outcome is decided as without the letter")
	assert_true(spent.on_enter_effects.is_empty())
	assert_eq(spent.conditions[0].ref_id, LETTER, "only for a party that still carries it")
	var ids: Array[StringName] = []
	for line: DialogueLineData in spent.lines:
		ids.append(line.id)
	assert_eq(ids, [&"captura_trato_pagado_singular", &"captura_trato_pagado_plural"] as Array[StringName])


func test_every_favour_line_is_written_in_both_numbers_and_languages() -> void:
	var favour := _entry(false)
	var spent := _entry(true)
	assert_not_null(favour)
	assert_not_null(spent)
	if favour == null or spent == null:
		return
	var ids: Array[StringName] = []
	for line: DialogueLineData in favour.lines:
		ids.append(line.id)
	assert_eq(ids, [&"captura_trato_sobre", &"captura_trato_libro", &"captura_trato_carta_singular",
		&"captura_trato_carta_plural", &"captura_trato_hallada", &"captura_trato_gorra", &"captura_trato_singular", &"captura_trato_plural", &"captura_puerto",
		&"captura_trato_acta"] as Array[StringName], "the envelope, the book, the carrier (la-luz-de-caridad: or, with a letter found on the dark lighthouse, what the house was like and his cap), his answer, off to port, the act")
	var cuban: int = 0
	for line: DialogueLineData in favour.lines + spent.lines:
		assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
		var digits := RegEx.create_from_string("[0-9]")
		assert_null(digits.search(line.text_es), "%s spells its numbers" % line.id)
		assert_lte(ScenePanel.wrap_count(line.text_es), ScenePanel.MAX_LINES, "%s fits" % line.id)
		assert_lte(ScenePanel.wrap_count(line.text_en), ScenePanel.MAX_LINES, "%s fits in English" % line.id)
		var contracted: bool = false
		for contraction: String in CONTRACTIONS:
			contracted = contracted or line.text_es.contains(contraction)
		if String(line.id).ends_with("_acta"):
			assert_false(contracted, "the act is formal: %s" % line.text_es)
		elif contracted:
			cuban += 1
		var name := String(line.id)
		if name.ends_with("_singular") or name.ends_with("_plural"):
			# la-luz-de-caridad: the answer about a letter she gave also waits for one that was not found.
			assert_eq(line.conditions.size(), 2 if name.begins_with("captura_trato_carta") else 1, "%s is one number" % name)
			if not line.conditions.is_empty():
				assert_eq(line.conditions[0].kind, ConditionData.Kind.PLAYERS_AT_LEAST)
				assert_eq(line.conditions[0].negate, name.ends_with("_singular"), "%s: singular is fewer than two" % name)
		assert_eq(line.speaker_id, CaptureScene.PLAYER_SPEAKER if name.begins_with("captura_trato_carta") or name == "captura_trato_hallada" else &"rodriguez", "%s's speaker" % name)
	assert_gte(cuban, 3, "in person he speaks Baracoa Spanish")
	assert_true(favour.lines[0].text_es.contains("Octavio Valdés"), "he reads the envelope")
	assert_true(favour.lines[1].text_es.contains("Caridad"), "and knows the hand")


func test_a_downed_carrier_cannot_show_the_letter() -> void:
	var favour := _entry(false)
	assert_not_null(favour)
	if favour == null:
		return
	var carrier := PLAYER_SCENE.instantiate() as PlayerBody
	var other := PLAYER_SCENE.instantiate() as PlayerBody
	add_child_autofree(carrier)
	add_child_autofree(other)
	carrier.inventory.add(LETTER, 1)
	var party: Array[PlayerBody] = [other, carrier]
	assert_eq(ConditionCheck.passing_players(favour.conditions[0], party), [carrier] as Array[PlayerBody], "the carrier answers")
	carrier.meters.downed = true
	assert_eq(ConditionCheck.passing_players(favour.conditions[0], party), [] as Array[PlayerBody], "not from the ground")
	assert_false(ConditionCheck.holds(favour.conditions[0], other, party))


# --- the endings -----------------------------------------------------------------------------------

func test_each_scene_carries_the_line_after_its_epilogue_and_before_its_credits() -> void:
	var landing_text: Array[String] = []
	for ending: int in LANDINGS + [DataEnums.Ending.DEVUELTO]:
		var id: StringName = EndingScene.IDS[ending]
		var lines: Array[DialogueLineData] = EndingScene.own_lines(GameState.content.get_entry(&"dialogue", id) as DialogueData, EndingScene.STATE)
		var at: int = -1
		var last_other: int = -1
		var credits: int = -1
		var inning: int = -1
		for index: int in lines.size():
			var name := String(lines[index].id)
			if name == "%s_epilogue_trato" % id:
				at = index
			elif name.contains("_epilogue_"):
				last_other = index
			if lines[index].slot == &"credits":
				credits = index
			if lines[index].slot == &"inning":
				inning = index
		assert_gte(at, 0, "%s has the line" % id)
		if at < 0:
			continue
		var line := lines[at]
		assert_eq(line.speaker_id, &"narrator")
		assert_eq(line.conditions.size(), 1)
		assert_eq(line.conditions[0].kind, ConditionData.Kind.FLAG_SET)
		assert_eq(line.conditions[0].ref_id, FLAG)
		assert_false(line.conditions[0].negate)
		assert_eq(at, last_other + 1, "%s: right after the other epilogue lines" % id)
		assert_lt(at, credits, "%s: before the credits" % id)
		if inning >= 0:
			assert_lt(at, inning, "%s: before Yusnavy's inning" % id)
		assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
		if ending == DataEnums.Ending.DEVUELTO:
			assert_eq(line.text_es, BOAT_ES)
		else:
			landing_text.append(line.text_es)
	assert_eq(landing_text, [STAR_ES, STAR_ES, STAR_ES, STAR_ES] as Array[String], "the four landings share one line")


func test_a_card_shows_the_line_only_after_the_favour() -> void:
	for ending: int in LANDINGS:
		var plain := _pages(ending, _flags(false))
		var marked := _pages(ending, _flags(true))
		assert_false(plain.has(STAR_ES), "%s: no favour, no line" % EndingScene.IDS[ending])
		assert_eq(marked.size(), plain.size() + 1, "%s: one more page" % EndingScene.IDS[ending])
		assert_eq(marked.find(STAR_ES), marked.find(PILOTE_SOLO_ES if ending == DataEnums.Ending.SOLO else PILOTE_ES) + 1, "%s: after the piling" % EndingScene.IDS[ending])
		assert_false(marked.has(BOAT_ES))
	var returned := _pages(DataEnums.Ending.DEVUELTO, _flags(true))
	assert_eq(returned.slice(-2), [BOAT_ES, NEXT_TIME_ES] as Array[String], "the boat's line, then La próxima vez")
	assert_false(returned.has(STAR_ES), "no star for a returned party")
	assert_false(_pages(DataEnums.Ending.DEVUELTO, _flags(false)).has(BOAT_ES))
	assert_true(_pages(DataEnums.Ending.SOLO, _flags(true), "en").has(STAR_EN), "in English")

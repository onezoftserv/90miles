extends GutTest
## los-finales (endings-progression "Ending selection", "The ending scene", "Epilogue lines",
## "Companions in the ending", "El Niño"; coop-networking "Run flags on every peer"), pure: El Niño
## comes right after Devuelto when a companion whose NPC names it arrives; lines and roles that name
## conditions read the run's flags and nothing else; the epilogue one-liners sit before the pages a
## companion owns at each scene's end; every scene has a credits slot; an NPC never met fills a role
## by flags alone; a run flag that changes says so once. Fixtures in the content cache stand in for
## Yunior (Papo naming El Niño) and for someone remembered by a flag (Rodríguez with a credits role).

const PAPO: StringName = &"papo"
const CHINO: StringName = &"el_chino"
const MARISOL: StringName = &"marisol"
const TANIA: StringName = &"tania"
const RODRIGUEZ: StringName = &"rodriguez"
const CREDIT_DIALOGUE: StringName = &"test_los_finales_credit"
const CREDIT_ES: String = "Arriba, en el faro, alguien dejó la lámpara encendida."
const CREDIT_EN: String = "Up at the lighthouse, someone left the lamp lit."
## A flag of this test only: Caridad's own `caridad_lamp` fills her real roles (test_la_farera.gd).
const LAMP: StringName = &"test_los_finales_lamp"
const GULL: StringName = &"galleguito_a_bordo"
const CAR: StringName = &"almendron_a_bordo"
const SUNK: StringName = &"almendron_hundido"
const GULL_ES: String = "El galleguito ni saluda: sube la playa caminando, como si fuera suya."
const CAR_ES: String = "Del almendrón quedan la llave en el bolsillo y el olor a gasolina en la ropa."
const PILOTE_ES: String = "Pisamos arena. Ahora faltan los papeles, que nadan más despacio que nosotros."
## letra-fresca: whoever lands alone is told so.
const PILOTE_SOLO_ES: String = "Pisas arena. Ahora faltan los papeles, que nadan más despacio que tú."
const GULL_RETURNED_ES: String = "Al galleguito nadie lo devuelve: se va volando pa'l norte, sin papeles y sin acta."
const CAR_RETURNED_ES: String = "Del almendrón te queda la llave en el bolsillo. En el guardacostas nadie te la pide."
const SUNK_ES: String = "El almendrón se queda en el fondo, con la llave puesta y las ventanillas abiertas, como en la cuadra."
const CHINO_LAST_ES: String = "Esta travesía fue posible gracias a... nadie, socio. A nadie. Bueno, a ustedes. Fin de la transmisión."
const MARISOL_LAST_ES: String = "Al final de los créditos, en letra chiquita: Esteban, como su papá. Nacido en tierra firme. Polizón de la balsa."
const NEXT_TIME_ES: String = "La próxima vez."
const SCENES: Array[int] = [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO, DataEnums.Ending.DEVUELTO, DataEnums.Ending.EL_NINO]
const LANDINGS: Array[int] = [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO, DataEnums.Ending.EL_NINO]
const VESSEL_KINDS: Array[int] = [DataEnums.Vessel.RAFT, DataEnums.Vessel.BOAT, DataEnums.Vessel.TURTLE, DataEnums.Vessel.SWIMMERS, DataEnums.Vessel.DOLPHIN_POD]


func after_each() -> void:
	for key: String in ["npcs/%s" % PAPO, "npcs/%s" % RODRIGUEZ, "dialogue/%s" % CREDIT_DIALOGUE]:
		GameState.content._cache.erase(key)


static func _flag(id: StringName, negate: bool = false) -> ConditionData:
	var condition := ConditionData.new()
	condition.kind = ConditionData.Kind.FLAG_SET
	condition.ref_id = id
	condition.negate = negate
	return condition


static func _of(kind: ConditionData.Kind, children: Array[ConditionData], negate: bool = false) -> ConditionData:
	var condition := ConditionData.new()
	condition.kind = kind
	condition.negate = negate
	for child: ConditionData in children:
		condition.children.append(child)
	return condition


static func _flags(ids: Array[StringName]) -> Dictionary[StringName, bool]:
	var made: Dictionary[StringName, bool] = {}
	for id: StringName in ids:
		made[id] = true
	return made


static func _texts(pages: Array[Dictionary]) -> Array[String]:
	var texts: Array[String] = []
	for page: Dictionary in pages:
		texts.append(page["text"])
	return texts


func _pages(ending: int, fates: Dictionary[StringName, int] = {}, flags: Array[StringName] = [], vessel: int = DataEnums.Vessel.RAFT, dead: int = 0, locale: String = "es") -> Array[String]:
	return _texts(EndingScene.pages(ending, GameState.content, locale, fates, vessel, dead, _flags(flags)))


func _scene(ending: int) -> DialogueData:
	return GameState.content.get_entry(&"dialogue", EndingScene.IDS[ending]) as DialogueData


# Papo, standing in for Yunior: his NPC names `ending` as the one his arrival picks.
func _kid(ending: int = DataEnums.Ending.EL_NINO) -> NpcData:
	var npc := (GameState.content.get_entry(&"npcs", PAPO) as NpcData).duplicate(true) as NpcData
	npc.arrival_ending = ending
	GameState.content._cache["npcs/%s" % PAPO] = npc
	return npc


# Rodríguez, standing in for someone remembered by a flag: a role in every ending's credits slot for
# `state`, needing `conditions`, read from a dialogue of the test's own.
func _remembered(state: EndingRoleData.NpcEndState, conditions: Array[ConditionData]) -> NpcData:
	var npc := (GameState.content.get_entry(&"npcs", RODRIGUEZ) as NpcData).duplicate(true) as NpcData
	npc.dialogue_id = CREDIT_DIALOGUE
	var role := EndingRoleData.new()
	role.npc_state = state
	role.slot = &"credits"
	role.dialogue_state = &"ending_credits"
	role.conditions = conditions
	npc.ending_roles = [role] as Array[EndingRoleData]
	GameState.content._cache["npcs/%s" % RODRIGUEZ] = npc
	var line := DialogueLineData.new()
	line.id = &"test_los_finales_credit_1"
	line.speaker_id = &"narrator"
	line.text_es = CREDIT_ES
	line.text_en = CREDIT_EN
	var own := DialogueStateData.new()
	own.state = &"ending_credits"
	own.lines = [line] as Array[DialogueLineData]
	var dialogue := DialogueData.new()
	dialogue.id = CREDIT_DIALOGUE
	dialogue.states = [own] as Array[DialogueStateData]
	GameState.content._cache["dialogue/%s" % CREDIT_DIALOGUE] = dialogue
	return npc


func test_el_nino_comes_right_after_devuelto() -> void:
	var kid: int = DataEnums.Ending.EL_NINO
	# The spec's case: one player lands with Yunior and Papo after Dayana died.
	assert_eq(EndingScene.pick(true, false, 3, 3, 1, 0, kid), kid, "not Los que llegamos")
	assert_eq(EndingScene.pick(true, false, 2, 1, 0, 0, kid), kid, "not Todos")
	assert_eq(EndingScene.pick(true, false, 2, 1, 0, 3, kid), kid, "whoever else drowned")
	assert_eq(EndingScene.pick(true, true, 2, 1, 0, 0, kid), DataEnums.Ending.DEVUELTO, "caught with the kid: Devuelto")
	assert_eq(EndingScene.pick(false, false, 0, 1, 0, 1, kid), EndingScene.NONE, "nobody landed")
	assert_eq(EndingScene.pick(true, false, 1, 1, 1, 0), DataEnums.Ending.SOLO, "the kid died: Solo")
	assert_eq(EndingScene.pick(true, false, 2, 1, 0, 0, DataEnums.Ending.DEVUELTO), DataEnums.Ending.TODOS, "an arrival never picks Devuelto")
	assert_eq(EndingScene.pick(true, false, 2, 1, 0, 0, 99), DataEnums.Ending.TODOS, "nor an ending that does not exist")
	assert_eq(EndingScene.pick(true, false, 2, 1, 0, 0), DataEnums.Ending.TODOS, "no arrival: the old order")


func test_only_an_arrived_companion_whose_npc_names_an_ending_picks_it() -> void:
	assert_eq((GameState.content.get_entry(&"npcs", &"dayana") as NpcData).arrival_ending, EndingScene.NONE, "a companion names none by default")
	assert_eq(EndingScene.arrival_of({PAPO: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int], GameState.content), EndingScene.NONE, "Papo picks nothing")
	_kid()
	var arrived: Dictionary[StringName, int] = {PAPO: EndingRoleData.NpcEndState.ARRIVED, &"dayana": EndingRoleData.NpcEndState.ARRIVED}
	assert_eq(EndingScene.arrival_of(arrived, GameState.content), DataEnums.Ending.EL_NINO, "the kid arrived")
	for fate: int in [EndingRoleData.NpcEndState.DIED, EndingRoleData.NpcEndState.LEFT_BEHIND, EndingRoleData.NpcEndState.LOST, EndingRoleData.NpcEndState.STAYED]:
		var fates: Dictionary[StringName, int] = {PAPO: fate, &"dayana": EndingRoleData.NpcEndState.ARRIVED}
		assert_eq(EndingScene.arrival_of(fates, GameState.content), EndingScene.NONE, "not arrived (%d): nothing" % fate)
	assert_eq(EndingScene.arrival_of(arrived, null), EndingScene.NONE, "no catalog, nothing")
	_kid(DataEnums.Ending.DEVUELTO)
	assert_eq(EndingScene.arrival_of(arrived, GameState.content), EndingScene.NONE, "an NPC naming Devuelto picks nothing")


func test_conditions_read_the_runs_flags() -> void:
	var nothing: Dictionary[StringName, bool] = {}
	var lamp := _flags([LAMP])
	assert_true(EndingScene.holds([] as Array[ConditionData], nothing), "no conditions always hold")
	assert_true(EndingScene.holds([null] as Array[ConditionData], nothing), "a missing entry is skipped")
	assert_true(EndingScene.holds_one(_flag(LAMP), lamp))
	assert_false(EndingScene.holds_one(_flag(LAMP), nothing))
	assert_true(EndingScene.holds_one(_flag(LAMP, true), nothing), "negated: the flag is not set")
	assert_false(EndingScene.holds_one(_flag(LAMP, true), lamp))
	assert_false(EndingScene.holds_one(_flag(&""), _flags([&""])), "a flag with no name never holds")
	var unset: Dictionary[StringName, bool] = {LAMP: false}
	assert_false(EndingScene.holds_one(_flag(LAMP), unset), "a flag kept as false is not set")
	# A quest done is its done flag.
	var quest := ConditionData.new()
	quest.kind = ConditionData.Kind.QUEST_DONE
	quest.ref_id = &"ramon_la_nasa"
	assert_eq(StringName(NpcTalk.DONE_FLAG % "ramon_la_nasa"), &"ramon_la_nasa_done")
	assert_true(EndingScene.holds_one(quest, _flags([&"ramon_la_nasa_done"])), "the favour was done")
	assert_false(EndingScene.holds_one(quest, _flags([&"ramon_la_nasa"])))
	# All of, any of, and none of.
	var both := _of(ConditionData.Kind.ALL_OF, [_flag(LAMP), _flag(GULL)])
	assert_true(EndingScene.holds_one(both, _flags([LAMP, GULL])))
	assert_false(EndingScene.holds_one(both, lamp))
	var either := _of(ConditionData.Kind.ANY_OF, [_flag(LAMP), _flag(GULL)])
	assert_true(EndingScene.holds_one(either, lamp))
	assert_false(EndingScene.holds_one(either, nothing))
	var neither := _of(ConditionData.Kind.ANY_OF, [_flag(LAMP), _flag(GULL)], true)
	assert_true(EndingScene.holds_one(neither, nothing), "none of them")
	assert_false(EndingScene.holds_one(neither, _flags([GULL])))
	assert_true(EndingScene.holds_one(_of(ConditionData.Kind.ALL_OF, []), nothing), "all of nothing holds")
	assert_false(EndingScene.holds_one(_of(ConditionData.Kind.ANY_OF, []), nothing), "any of nothing does not")
	assert_false(EndingScene.holds([_flag(LAMP), _flag(GULL)] as Array[ConditionData], lamp), "a list is all of its entries")


func test_a_condition_an_ending_cannot_read_never_holds() -> void:
	var item := ConditionData.new()
	item.kind = ConditionData.Kind.HAS_ITEM
	item.ref_id = &"rope"
	assert_false(EndingScene.holds_one(item, _flags([&"rope"])), "nobody is tested at an ending")
	item.negate = true
	assert_false(EndingScene.holds_one(item, {} as Dictionary[StringName, bool]), "negated or not")


static func _pilote(ending: int) -> String:
	return PILOTE_ALONE_ES if ending == DataEnums.Ending.SOLO else PILOTE_ES


func test_the_epilogue_lines_wait_for_their_flags() -> void:
	for ending: int in LANDINGS:
		var plain := _pages(ending)
		var piling: String = PILOTE_SOLO_ES if ending == DataEnums.Ending.SOLO else PILOTE_ES
		assert_true(plain.has(piling), "%s: the piling line needs no flag" % EndingScene.IDS[ending])
		assert_false(plain.has(GULL_ES) or plain.has(CAR_ES), "and nothing else without a flag")
		var gull := _pages(ending, {}, [GULL])
		assert_eq(gull.size(), plain.size() + 1, "the gull adds one line")
		assert_eq(gull.find(GULL_ES), gull.find(piling) - 1, "right before the piling")
		var both := _pages(ending, {}, [GULL, CAR])
		assert_eq(both.size(), plain.size() + 2)
		assert_eq(both.slice(both.find(GULL_ES), both.find(GULL_ES) + 3), [GULL_ES, CAR_ES, piling] as Array[String], "the gull, the car, the piling")
		assert_false(_pages(ending, {}, [SUNK]).has(CAR_ES), "a sunk car alone says nothing on land")


func test_the_epilogue_comes_before_the_pages_a_companion_owns() -> void:
	# El Chino keeps the last word of Todos.
	var chino := _pages(DataEnums.Ending.TODOS, {CHINO: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int], [GULL])
	assert_eq(chino[-1], CHINO_LAST_ES, "his Fin de la transmisión is still last")
	assert_true(chino[-2].begins_with("Y el Chino"))
	assert_eq(chino.find(PILOTE_ES), chino.size() - 3, "the piling right before his narration")
	assert_eq(chino.find(GULL_ES), chino.size() - 4, "the gull before it")
	# Marisol's baby closes the credits.
	var baby := _pages(DataEnums.Ending.TODOS, {CHINO: EndingRoleData.NpcEndState.ARRIVED, MARISOL: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int], [GULL, CAR])
	assert_eq(baby[-1], MARISOL_LAST_ES, "Esteban's line is the last")
	assert_lt(baby.find(PILOTE_ES), baby.find(CHINO_LAST_ES))
	# Yusnavy's ninth inning still closes a Todos with no credits after it.
	var inning := _pages(DataEnums.Ending.TODOS, {&"yusnavy": EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int], [GULL, CAR])
	assert_eq(inning[-1], "Fin del noveno, compadre. Ganamos. Ganamos por una.", "his game ends the card")
	assert_eq(inning.find(PILOTE_ES), inning.size() - 3, "the piling before his two lines")
	# Tania's last wall stays last where she was lost.
	var lost: Dictionary[StringName, int] = {TANIA: EndingRoleData.NpcEndState.LEFT_BEHIND}
	for ending: int in [DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO]:
		var wall := _pages(ending, lost, [GULL])
		assert_true(wall[-1].begins_with("En una pared de la garita"), "%s: her wall is last" % EndingScene.IDS[ending])
		assert_eq(wall.find(PILOTE_SOLO_ES if ending == DataEnums.Ending.SOLO else PILOTE_ES), wall.size() - 2, "the piling right before it")
	# Yunior has the last word of El Niño.
	var kid := _pages(DataEnums.Ending.EL_NINO, {}, [GULL])
	assert_true(kid[-1].begins_with("—Y ahora los créditos"), "his own credits close the scene")
	assert_eq(kid.find(PILOTE_ES), kid.size() - 2)


func test_devuelto_keeps_its_last_line_and_sinks_the_car() -> void:
	var plain := _pages(DataEnums.Ending.DEVUELTO, {}, [], EndingScene.NO_VESSEL)
	assert_eq(plain[-1], NEXT_TIME_ES, "La próxima vez, last")
	assert_false(plain.has(PILOTE_ES), "no sand under a returned party")
	var gull := _pages(DataEnums.Ending.DEVUELTO, {}, [GULL], EndingScene.NO_VESSEL)
	assert_true(gull.has(GULL_RETURNED_ES), "the gull flies north")
	assert_false(gull.has(GULL_ES), "the landing's gull line is not the returned one")
	var car := _pages(DataEnums.Ending.DEVUELTO, {}, [CAR], EndingScene.NO_VESSEL)
	assert_true(car.has(CAR_RETURNED_ES), "the key in the pocket")
	assert_false(car.has(SUNK_ES))
	var sunk := _pages(DataEnums.Ending.DEVUELTO, {}, [GULL, CAR, SUNK], EndingScene.NO_VESSEL)
	assert_true(sunk.has(SUNK_ES), "the car on the bottom")
	assert_false(sunk.has(CAR_RETURNED_ES), "and not the key line")
	assert_eq(sunk.size(), plain.size() + 2)
	assert_eq(sunk[-1], NEXT_TIME_ES)
	assert_eq(sunk.slice(-3), [GULL_RETURNED_ES, SUNK_ES, NEXT_TIME_ES] as Array[String])


func test_every_epilogue_line_is_written_in_both_languages() -> void:
	for ending: int in SCENES:
		var scene := _scene(ending)
		assert_not_null(scene, String(EndingScene.IDS[ending]))
		if scene == null:
			continue
		var epilogue: int = 0
		for line: DialogueLineData in EndingScene.own_lines(scene, EndingScene.STATE):
			if not String(line.id).begins_with("%s_epilogue_" % EndingScene.IDS[ending]):
				continue
			epilogue += 1
			assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
			assert_true(line.slot.is_empty(), "%s is a page, not a slot" % line.id)
		# Re-pinned 2026-12-14 (el-trato): Rodríguez's favour (`captura_trato`) adds a fourth.
		assert_eq(epilogue, 4, "%s: four epilogue lines" % EndingScene.IDS[ending])
	var english := _pages(DataEnums.Ending.SOLO, {}, [GULL, CAR], DataEnums.Vessel.RAFT, 0, "en")
	assert_true(english.has("You're on the sand. Now for the papers: they swim slower than you do."), "the piling in English")
	assert_true(english.has("The gull doesn't even say hello: he strolls up the beach like he owns it."))


func test_every_scene_has_a_credits_slot_before_its_last_page() -> void:
	for ending: int in SCENES:
		var lines: Array[DialogueLineData] = EndingScene.own_lines(_scene(ending), EndingScene.STATE)
		var at: int = -1
		var epilogue_at: int = -1
		for index: int in lines.size():
			if lines[index].slot == &"credits":
				at = index
			if String(lines[index].id).contains("_epilogue_"):
				epilogue_at = index
		assert_gt(at, epilogue_at, "%s: the credits after the epilogue" % EndingScene.IDS[ending])
		assert_lt(at, lines.size(), "%s has a credits slot" % EndingScene.IDS[ending])
		assert_gte(at, 0, "%s has a credits slot" % EndingScene.IDS[ending])


func test_el_nino_reads_like_the_other_landings() -> void:
	var scene := _scene(DataEnums.Ending.EL_NINO)
	assert_not_null(scene, "the fifth scene is content")
	if scene == null:
		return
	assert_eq(scene.kind, DialogueData.Kind.ENDING)
	assert_eq(scene.ending, DataEnums.Ending.EL_NINO)
	var pages := _pages(DataEnums.Ending.EL_NINO)
	assert_eq(pages[0], "El Niño.", "the title first")
	assert_eq(pages[1], "—¡La balsa tocó fondo, asere! ¡Fondo de verdad, con arena y to'!", "the raft in his voice")
	assert_eq(_pages(DataEnums.Ending.EL_NINO, {}, [], DataEnums.Vessel.RAFT, 0, "en")[0], "El Niño (the kid).", "the title stays Spanish, with what it means beside it")
	# A line for each vessel and one that names none; only the raft's says "balsa".
	var seen: Dictionary[String, bool] = {}
	for vessel: int in VESSEL_KINDS:
		var own: Array[DialogueLineData] = EndingScene.own_lines(scene, EndingScene.vessel_state(vessel))
		assert_eq(own.size(), 1, EndingScene.vessel_state(vessel))
		seen[own[0].text_es] = true
		assert_eq(own[0].text_es.to_lower().contains("balsa"), vessel == DataEnums.Vessel.RAFT, "%s: the raft only where there was one" % EndingScene.vessel_state(vessel))
	var any: Array[DialogueLineData] = EndingScene.own_lines(scene, EndingScene.ANY_VESSEL_STATE)
	assert_eq(any.size(), 1)
	seen[any[0].text_es] = true
	assert_eq(seen.size(), VESSEL_KINDS.size() + 1, "a different line for each")
	assert_false(any[0].text_es_soft.is_empty() or any[0].text_en_soft.is_empty(), "his swearing has a soft version")
	assert_false(any[0].text_es_soft.contains("coño") or any[0].text_en_soft.contains("coño"))
	# The count stops only over someone lost.
	var lost := _pages(DataEnums.Ending.EL_NINO, {}, [], DataEnums.Vessel.RAFT, 1)
	assert_eq(lost.size(), pages.size() + 1, "a drowned teammate stops his count")
	assert_true(lost[3].begins_with("Cuando llega a los que faltan"))
	# Every page in both languages; no real person named.
	for state: DialogueStateData in scene.states:
		for line: DialogueLineData in state.lines:
			if line.slot.is_empty():
				assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
				assert_false(line.text_es.contains("Messi") or line.text_en.contains("Messi"), "%s names no real player" % line.id)


func test_someone_never_met_is_remembered_by_a_flag() -> void:
	_remembered(EndingRoleData.NpcEndState.ANY, [_flag(LAMP)] as Array[ConditionData])
	var papo: Dictionary[StringName, int] = {PAPO: EndingRoleData.NpcEndState.ARRIVED}
	var lit := _pages(DataEnums.Ending.TODOS, papo, [LAMP])
	assert_true(lit.has(CREDIT_ES), "the lamp was lit: the credit line")
	assert_eq(lit.find(CREDIT_ES), lit.find(PILOTE_ES) + 1, "in the credits, after the epilogue")
	assert_true(lit.any(func(text: String) -> bool: return text.begins_with("Papo vira pa'trás")), "Papo's line still shows")
	assert_false(_pages(DataEnums.Ending.TODOS, papo).has(CREDIT_ES), "unlit: nothing")
	for ending: int in SCENES:
		var with_lamp := _pages(ending, {}, [LAMP], DataEnums.Vessel.RAFT, 1)
		assert_true(with_lamp.has(CREDIT_ES), "%s carries it too" % EndingScene.IDS[ending])
	assert_true(_pages(DataEnums.Ending.SOLO, {}, [LAMP], DataEnums.Vessel.RAFT, 0, "en").has(CREDIT_EN), "in English")


func test_a_role_needs_conditions_and_any_fate_to_fill_for_someone_never_met() -> void:
	var papo: Dictionary[StringName, int] = {PAPO: EndingRoleData.NpcEndState.ARRIVED}
	var before := _pages(DataEnums.Ending.TODOS, papo, [LAMP])
	_remembered(EndingRoleData.NpcEndState.ANY, [] as Array[ConditionData])
	var open := _pages(DataEnums.Ending.TODOS, papo, [LAMP])
	assert_false(open.has(CREDIT_ES), "a role with no conditions is for those met")
	assert_eq(open, before, "nothing added")
	assert_true(open.any(func(text: String) -> bool: return text.begins_with("Papo vira pa'trás")), "and Papo's line still shows")
	_remembered(EndingRoleData.NpcEndState.ARRIVED, [_flag(LAMP)] as Array[ConditionData])
	assert_false(_pages(DataEnums.Ending.TODOS, papo, [LAMP]).has(CREDIT_ES), "nor one for a fate, which needs someone met")
	# Met, the same role fills by the fate and the flag together.
	_remembered(EndingRoleData.NpcEndState.ARRIVED, [_flag(LAMP)] as Array[ConditionData])
	var met: Dictionary[StringName, int] = {PAPO: EndingRoleData.NpcEndState.ARRIVED, RODRIGUEZ: EndingRoleData.NpcEndState.ARRIVED}
	assert_true(_pages(DataEnums.Ending.TODOS, met, [LAMP]).has(CREDIT_ES), "arrived and the flag set")
	assert_false(_pages(DataEnums.Ending.TODOS, met).has(CREDIT_ES), "arrived, no flag")


func test_a_companions_role_can_wait_for_a_flag() -> void:
	var npc := (GameState.content.get_entry(&"npcs", PAPO) as NpcData).duplicate(true) as NpcData
	var extra := EndingRoleData.new()
	extra.endings = [DataEnums.Ending.TODOS] as Array[DataEnums.Ending]
	extra.npc_state = EndingRoleData.NpcEndState.ARRIVED
	extra.slot = &"credits"
	extra.dialogue_state = &"ending_beach"
	extra.conditions = [_flag(&"ramon_photo")] as Array[ConditionData]
	npc.ending_roles.append(extra)
	GameState.content._cache["npcs/%s" % PAPO] = npc
	var papo: Dictionary[StringName, int] = {PAPO: EndingRoleData.NpcEndState.ARRIVED}
	var plain := _pages(DataEnums.Ending.TODOS, papo)
	var flagged := _pages(DataEnums.Ending.TODOS, papo, [&"ramon_photo"])
	assert_eq(flagged.size(), plain.size() + 1, "the gated role adds his line once more")
	assert_true(flagged[flagged.find(PILOTE_ES) + 1].begins_with("Papo vira pa'trás"), "in the credits slot")


func test_fill_reads_the_summarys_flags_and_the_kids_arrival() -> void:
	_kid()
	var made := RunSummary.new()
	made.landed = true
	made.entries.append({"name": "Yuni", "dead": false, "cause": &"", "line": "", "line_id": &"", "peer": 1})
	made.set_companions({PAPO: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int])
	made.flags = _flags([CAR])
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.EL_NINO, "a lone balsero who brings the kid ashore")
	assert_eq(made.companions_saved, 1)
	var texts := _texts(made.ending_pages)
	assert_eq(texts[0], "El Niño.")
	assert_true(texts.has(CAR_ES), "the summary's flags reach the scene")
	var caught := RunSummary.new()
	caught.landed = false
	caught.entries.append({"name": "Yuni", "dead": false, "cause": &"", "line": "", "line_id": &"", "peer": 1})
	caught.set_companions({PAPO: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int])
	EndingScene.fill(caught, true, GameState.content, "es")
	assert_eq(caught.ending_id, DataEnums.Ending.DEVUELTO, "caught with the kid: Devuelto")


func test_a_run_flag_that_changes_says_so_once() -> void:
	var record := RunRecord.new()
	watch_signals(record)
	record.set_flag(CAR)
	assert_signal_emit_count(record, "flag_changed", 1)
	assert_signal_emitted_with_parameters(record, "flag_changed", [CAR, true])
	record.set_flag(CAR)
	assert_signal_emit_count(record, "flag_changed", 1, "set again: no change, no word")
	record.clear_flag(CAR)
	assert_signal_emit_count(record, "flag_changed", 2)
	assert_signal_emitted_with_parameters(record, "flag_changed", [CAR, false])
	record.clear_flag(CAR)
	record.clear_flag(GULL)
	assert_signal_emit_count(record, "flag_changed", 2, "clearing what is not set says nothing")
	assert_false(record.has_flag(CAR))


func test_a_flag_name_in_a_message_is_bounded() -> void:
	assert_false(CoopSession.is_flag_name(""))
	assert_true(CoopSession.is_flag_name("almendron_a_bordo"))
	assert_true(CoopSession.is_flag_name("x".repeat(CoopSession.MAX_FLAG_LENGTH)))
	assert_false(CoopSession.is_flag_name("x".repeat(CoopSession.MAX_FLAG_LENGTH + 1)))

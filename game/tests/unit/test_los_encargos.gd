extends GutTest
## los-encargos: the pure rules of Yunior's two errands. The hand condition (ITEM_IN_HAND reads the
## selected slot only; the kinds before it keep their numbers); a found page that waits for a run flag
## and the two rows that wait for him; the items and his data (three favours in order, the truth's
## cost, the call fields, his ending roles); which favour is payable by what the player holds (the
## charger first, the watch held out is the truth, carried it is the lie, the truth after the lie,
## never the lie after the truth) and the prompts that name each; his errands in the endings' pages;
## and his new lines. test_los_encargos_solo.gd plays them through the shell with one offline player,
## test_los_encargos_net.gd with a host and a client.

const YUNIOR: StringName = &"yunior"
const CHARGER: StringName = &"cargador_solar"
const WATCH: StringName = &"reloj_del_tio"
const PHONE_DONE: StringName = &"yunior_el_telefono_done"
const TOLD: StringName = &"yunior_tio_done"
const LIED: StringName = &"yunior_tio_callado_done"
const ALIVE: StringName = &"companion_yunior_alive"
const BEACH_PHONE: String = "En la arena, el teléfono de Yunior coge señal. Entra un mensaje de su mamá: «Vi el timbrazo. Avísame cuando llegues»."
const BEACH_WATCH: String = "En la muñeca lleva el reloj de su tío, con dos vueltas de correa. Le da cuerda: todavía camina."
const BEACH_CAP: String = "Antes de subir la playa, Yunior le deja un recao a la orilla: si llega uno con una gorra azul, que él va alante, y que traiga la pizza."
const DECK_CALL: String = "Frente a la Florida, el teléfono de Yunior coge una rayita y suena. Es su mamá."
const DECK_VOICE: String = "—Mami, nos viraron. Pero 'toy vivo, mami. Y aquí dan galletas."
const CHAIR: String = "En la silla vacía hay un teléfono con la pantalla rajada, puesto al sol pa' que cargue. No carga. «Bueno, pero el sol hay que aprovecharlo», diría Yunior."
const CHAIR_CHARGED: String = "En la silla vacía, un teléfono rajado con su cargador solar al sol. Cien por ciento. Lo que hubiera hablao ese muchacho con cien por ciento."

var npc: NpcData
var rig: PeopleRig = PeopleRig.new(self, "test_los_encargos")


func before_each() -> void:
	npc = GameState.content.get_entry(&"npcs", YUNIOR) as NpcData


# The one player of a fresh offline session, the bag empty.
func _body() -> PlayerBody:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(1)
	PeopleRig.empty_hands(body)
	body.held_slot = -1
	return body


func _condition(kind: ConditionData.Kind, ref_id: StringName, negate: bool = false) -> ConditionData:
	var condition := ConditionData.new()
	condition.kind = kind
	condition.ref_id = ref_id
	condition.amount = 1.0
	condition.negate = negate
	return condition


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var found: Array[String] = []
	for page: Dictionary in pages:
		found.append(page["text"])
	return found


func _flags(names: Array[StringName]) -> Dictionary[StringName, bool]:
	var flags: Dictionary[StringName, bool] = {}
	for name: StringName in names:
		flags[name] = true
	return flags


func _row(item_id: StringName) -> FoundPage:
	for page: FoundPage in FoundPageTable.standard().pages:
		if page.item_id == item_id:
			return page
	return null


func test_the_hand_condition_reads_the_selected_slot_only() -> void:
	assert_eq(ConditionData.Kind.BINOCULARS_SEE, 38, "the kinds before keep their numbers")
	assert_eq(ConditionData.Kind.ITEM_IN_HAND, 39, "the new kind goes after them")
	var body := _body()
	body.inventory.add(WATCH, 1)
	body.inventory.add(&"driftwood", 1)
	var in_hand := _condition(ConditionData.Kind.ITEM_IN_HAND, WATCH)
	var not_in_hand := _condition(ConditionData.Kind.ITEM_IN_HAND, WATCH, true)
	var carried := _condition(ConditionData.Kind.HAS_ITEM, WATCH)
	body.held_slot = _slot_of(body, WATCH)
	assert_true(ConditionCheck.holds(in_hand, body), "held out: it holds")
	assert_false(ConditionCheck.holds(not_in_hand, body), "and negated it does not")
	body.held_slot = _slot_of(body, &"driftwood")
	assert_false(ConditionCheck.holds(in_hand, body), "packed in another slot: it does not")
	assert_true(ConditionCheck.holds(not_in_hand, body))
	assert_true(ConditionCheck.holds(carried, body), "while HAS_ITEM does")
	body.held_slot = -1
	assert_false(ConditionCheck.holds(in_hand, body), "nothing selected: nothing in hand")
	var two := _condition(ConditionData.Kind.ITEM_IN_HAND, WATCH)
	two.amount = 2.0
	body.held_slot = _slot_of(body, WATCH)
	assert_false(ConditionCheck.holds(two, body), "at least `amount` of it")


func test_a_page_waits_for_its_flag() -> void:
	var body := _body()
	var session := CoopSession.of(body)
	var pages := FoundPages.new()
	pages.session = session
	add_child_autofree(pages)
	var waiting := FoundPage.new()
	waiting.item_id = CHARGER
	waiting.while_flag = ALIVE
	var plain := FoundPage.new()
	plain.item_id = &"receta_calafateo"
	assert_true(pages.waits_over(plain), "a page with no flag is laid as before")
	assert_false(pages.waits_over(waiting), "no flag, no page")
	session.run_record.set_flag(ALIVE)
	assert_true(pages.waits_over(waiting), "the flag set: it may be laid")
	session.run_record.clear_flag(ALIVE)
	assert_false(pages.waits_over(waiting), "the flag gone: none again")
	# The two rows that wait for him.
	var charger := _row(CHARGER)
	var watch := _row(WATCH)
	assert_not_null(charger, "the charger's row")
	assert_not_null(watch, "the watch's row")
	if charger == null or watch == null:
		return
	assert_eq([charger.poi_id, charger.from_island, charger.islands_per_run, charger.scaled_by_finds, charger.while_flag], [&"flotsam_line", 3, 1, false, ALIVE], "the charger by the flotsam line from island 3")
	assert_eq([watch.poi_id, watch.from_island, watch.islands_per_run, watch.scaled_by_finds, watch.while_flag], [&"balsa_vacia", 4, 1, false, ALIVE], "the watch by an empty raft from island 4")
	var reef := GameState.content.get_entry(&"chains", &"reef_traps") as ChainData
	for poi: StringName in [&"flotsam_line", &"balsa_vacia"]:
		assert_true(reef.guaranteed_poi_ids.has(poi), "every reef has its %s" % poi)


func test_his_errands_are_content() -> void:
	for id: StringName in [CHARGER, WATCH]:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		assert_not_null(item, "%s.tres loads" % id)
		if item == null:
			continue
		assert_eq(item.category, ItemData.Category.ODDITY, "%s is an oddity" % id)
		assert_eq(item.spawn_weight, 0.0, "%s is never random loot" % id)
		assert_true(item.kept_overboard, "%s stays with its carrier overboard" % id)
		assert_not_null(item.sprite, "%s has its icon" % id)
		assert_false(item.description_es.is_empty() or item.description_en.is_empty(), "%s is described in both languages" % id)
	assert_eq(TradeValues.standard().value_of(GameState.content.get_entry(&"items", CHARGER) as ItemData), 3, "the charger is worth 3")
	assert_eq(TradeValues.standard().value_of(GameState.content.get_entry(&"items", WATCH) as ItemData), 4, "the watch is worth 4: the lie can be traded for water")
	assert_not_null(npc)
	if npc == null:
		return
	var ids: Array[StringName] = []
	for quest: QuestData in npc.quests:
		ids.append(quest.id)
	assert_eq(ids, [&"yunior_el_telefono", &"yunior_tio", &"yunior_tio_callado"] as Array[StringName], "his three favours, in order")
	var truth: QuestStepData = npc.quests[1].steps[0]
	var morale: EffectData = null
	for effect: EffectData in truth.on_complete:
		if effect.kind == EffectData.Kind.METER_ADD:
			morale = effect
	assert_not_null(morale, "the truth costs morale")
	if morale != null:
		assert_eq([morale.meter, morale.amount, morale.target], [DataEnums.Meter.MORALE, -15.0, EffectData.Target.ACTOR], "15, to the teller")
	assert_true(npc.quests[2].steps[0].on_complete.is_empty(), "the lie takes nothing")
	assert_eq(npc.companion.last_island_call, &"phone_call")
	assert_eq(npc.companion.last_island_call_flag, PHONE_DONE)
	for line: String in ContentValidator.validate(GameState.content):
		assert_false(line.contains("yunior") or line.contains(CHARGER) or line.contains(WATCH), line)


func test_what_is_held_picks_the_truth_or_the_lie() -> void:
	var body := _body()
	var session := CoopSession.of(body)
	var talk := NpcTalk.create(npc, GameState.content)
	assert_null(talk.payable(body), "empty hands: no favour")
	assert_eq(talk.prompt_text("es", talk.payable(body) != null, talk.payable(body)), "Hablar con Yunior")
	# The charger, carried anywhere.
	body.inventory.add(CHARGER, 1)
	assert_eq(talk.payable(body).id, &"yunior_el_telefono")
	assert_eq(talk.prompt_text("es", true, talk.payable(body)), "Darle el cargador a Yunior")
	assert_eq(talk.prompt_text("en", true, talk.payable(body)), "Give Yunior the charger")
	# With the watch held out too, the charger comes first.
	PeopleRig.hold(body, WATCH)
	assert_eq(talk.payable(body).id, &"yunior_el_telefono", "the charger first")
	talk.set_done(&"yunior_el_telefono", true)
	body.inventory.remove_id(CHARGER, 1)
	# The watch held out: the truth.
	body.held_slot = _slot_of(body, WATCH)
	assert_eq(talk.payable(body).id, &"yunior_tio", "held out: the truth")
	assert_eq(talk.prompt_text("es", true, talk.payable(body)), "Darle el reloj del tío a Yunior")
	assert_eq(talk.prompt_text("en", true, talk.payable(body)), "Give Yunior his uncle's watch")
	# Carried, something else in hand: the lie.
	PeopleRig.hold(body, &"driftwood")
	assert_eq(talk.payable(body).id, &"yunior_tio_callado", "carried: the lie")
	assert_eq(talk.prompt_text("es", true, talk.payable(body)), "Decirle a Yunior que no lo has visto")
	assert_eq(talk.prompt_text("en", true, talk.payable(body)), "Tell Yunior you haven't seen him")
	body.held_slot = -1
	assert_eq(talk.payable(body).id, &"yunior_tio_callado", "carried, empty hand: the lie too")
	# The lie told: the truth is still there to tell.
	talk.set_done(&"yunior_tio_callado", true)
	assert_null(talk.payable(body), "the lie told once")
	body.held_slot = _slot_of(body, WATCH)
	assert_eq(talk.payable(body).id, &"yunior_tio", "the truth after the lie")
	# Told first, a second watch in the bag never makes the lie.
	var told := NpcTalk.create(npc, GameState.content)
	told.set_done(&"yunior_tio", true)
	session.run_record.set_flag(TOLD)
	body.held_slot = -1
	assert_null(told.payable(body), "no lie after the truth")
	assert_eq(told.prompt_text("es", told.payable(body) != null, told.payable(body)), "Hablar con Yunior")


func test_his_errands_in_the_endings() -> void:
	var arrived: Dictionary[StringName, int] = {YUNIOR: EndingRoleData.NpcEndState.ARRIVED}
	var both: Array[String] = _texts(EndingScene.pages(DataEnums.Ending.EL_NINO, GameState.content, "es", arrived, EndingScene.NO_VESSEL, 0, _flags([PHONE_DONE, TOLD])))
	assert_has(both, BEACH_PHONE, "the phone finds signal")
	assert_has(both, BEACH_WATCH, "the watch on his wrist")
	assert_does_not_have(both, BEACH_CAP)
	assert_lt(both.find(BEACH_PHONE), both.find(BEACH_WATCH), "the phone, then the watch")
	var lied: Array[String] = _texts(EndingScene.pages(DataEnums.Ending.EL_NINO, GameState.content, "es", arrived, EndingScene.NO_VESSEL, 0, _flags([LIED])))
	assert_has(lied, BEACH_CAP, "lied to, he looks out to sea")
	assert_does_not_have(lied, BEACH_PHONE)
	assert_does_not_have(lied, BEACH_WATCH)
	var lied_then_told: Array[String] = _texts(EndingScene.pages(DataEnums.Ending.EL_NINO, GameState.content, "es", arrived, EndingScene.NO_VESSEL, 0, _flags([LIED, TOLD])))
	assert_has(lied_then_told, BEACH_WATCH, "told in the end: the watch")
	assert_does_not_have(lied_then_told, BEACH_CAP, "and no blue cap")
	var plain: Array[String] = _texts(EndingScene.pages(DataEnums.Ending.EL_NINO, GameState.content, "es", arrived))
	for text: String in [BEACH_PHONE, BEACH_WATCH, BEACH_CAP]:
		assert_does_not_have(plain, text, "no errand, no line")
	# Devuelto: his mother's call reaches the deck while he lives and has the charger.
	var aboard: Dictionary[StringName, int] = {YUNIOR: EndingRoleData.NpcEndState.ANY}
	var deck: Array[String] = _texts(EndingScene.pages(DataEnums.Ending.DEVUELTO, GameState.content, "es", aboard, EndingScene.NO_VESSEL, 0, _flags([ALIVE, PHONE_DONE])))
	assert_has(deck, DECK_CALL, "the phone rings on the deck")
	assert_has(deck, DECK_VOICE, "and he answers")
	assert_does_not_have(_texts(EndingScene.pages(DataEnums.Ending.DEVUELTO, GameState.content, "es", aboard, EndingScene.NO_VESSEL, 0, _flags([ALIVE]))), DECK_CALL, "no charger, no call")
	var dead: Dictionary[StringName, int] = {YUNIOR: EndingRoleData.NpcEndState.DIED}
	assert_does_not_have(_texts(EndingScene.pages(DataEnums.Ending.DEVUELTO, GameState.content, "es", dead, EndingScene.NO_VESSEL, 0, _flags([PHONE_DONE]))), DECK_CALL, "dead, no call")
	# Los que llegamos: the empty chair's phone, charged or not.
	var charged: Array[String] = _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", dead, EndingScene.NO_VESSEL, 0, _flags([PHONE_DONE])))
	assert_has(charged, CHAIR_CHARGED, "the charger plugged in")
	assert_does_not_have(charged, CHAIR, "in place of the plain line")
	var uncharged: Array[String] = _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", dead))
	assert_has(uncharged, CHAIR)
	assert_does_not_have(uncharged, CHAIR_CHARGED)


func test_his_errand_lines() -> void:
	var dialogue := GameState.content.get_entry(&"dialogue", &"yunior_talk") as DialogueData
	assert_not_null(dialogue)
	if dialogue == null:
		return
	var states: Array[StringName] = []
	var chats: Array[int] = []
	for state: DialogueStateData in dialogue.states:
		states.append(state.state)
		if state.state == &"chat":
			chats.append(state.priority)
		for line: DialogueLineData in state.lines:
			if state.state != &"greet" and state.state != NpcTalk.CHAT and not String(state.state).begins_with("ending_"):
				assert_lte(line.text_es.length(), 120, "%s fits a bubble" % line.id)
				assert_lte(line.text_en.length(), 120, "%s fits a bubble" % line.id)
	for wanted: StringName in [&"yunior_el_telefono_prompt", &"yunior_el_telefono_done", &"yunior_tio_prompt", &"yunior_tio_done", &"yunior_tio_callado_prompt", &"yunior_tio_callado_done", &"phone_call", &"ending_chair_charged", &"ending_beach_phone", &"ending_beach_watch", &"ending_beach_cap", &"ending_deck_call"]:
		assert_true(states.has(wanted), String(wanted))
	chats.sort()
	# en-la-cosa: and each again for whoever travels with him.
	assert_eq(chats, [0, 1, 2, 2, 3, 4, 5, 5], "his chat: the plain one, after the charger, after the truth, after the lie")
	assert_gt(rig.check_dialogue(&"yunior_talk", YUNIOR), 0, "his talk passes the dialogue checks")
